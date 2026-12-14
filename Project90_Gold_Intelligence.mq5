
#property strict
#property version "0.60"
#property description "Project 90 - Gold Risk Management Engine"

input string InpSymbol = "GOLD#";

input int InpFastEMA = 50;
input int InpSlowEMA = 200;
input int InpATRPeriod = 14;
input int InpSwingLookback = 150;
input int InpTimerSeconds = 30;
input int InpMinSignalScore = 80;

input double InpRiskPercent = 0.5;
input double InpDailyLossLimit = 2.0;
input double InpWeeklyLossLimit = 5.0;
input double InpMaxSpreadPoints = 80.0;
input int InpMaxPositions = 2;

int h4Fast = INVALID_HANDLE;
int h4Slow = INVALID_HANDLE;
int h1Fast = INVALID_HANDLE;
int h1Slow = INVALID_HANDLE;
int h1ATR = INVALID_HANDLE;

datetime lastM5Bar = 0;
int pendingSweepDirection = 0;
datetime pendingSweepCloseTime = 0;
datetime lastSignalM15Bar = 0;

double dayStartEquity = 0;
double weekStartEquity = 0;

bool dailyRiskLocked = false;
bool weeklyRiskLocked = false;

string riskStoragePrefix = "P90_GOLD_";

int currentDay = -1;
int currentWeek = -1;

bool riskReady = false;

//+------------------------------------------------------------------+
//| Indicator value                                                  |
//+------------------------------------------------------------------+
bool GetIndicatorValue(int handle, int shift, double &value)
{
   double buffer[];
   ArraySetAsSeries(buffer, true);

   if(CopyBuffer(handle, 0, shift, 1, buffer) != 1)
      return false;

   value = buffer[0];
   return true;
}

//+------------------------------------------------------------------+
//| Trend detection                                                  |
//+------------------------------------------------------------------+
string GetTrend(int fastHandle,
                int slowHandle,
                ENUM_TIMEFRAMES timeframe)
{
   double fast, slow;

   if(!GetIndicatorValue(fastHandle, 1, fast))
      return "DATA ERROR";

   if(!GetIndicatorValue(slowHandle, 1, slow))
      return "DATA ERROR";

   double closePrice = iClose(InpSymbol, timeframe, 1);

   if(closePrice == 0)
      return "NO DATA";

   if(closePrice > fast && fast > slow)
      return "BULLISH";

   if(closePrice < fast && fast < slow)
      return "BEARISH";

   return "NEUTRAL";
}

//+------------------------------------------------------------------+
//| Find H1 swing levels                                             |
//+------------------------------------------------------------------+
bool FindSwings(double &latestHigh,
                double &previousHigh,
                double &latestLow,
                double &previousLow)
{
   MqlRates rates[];
   ArraySetAsSeries(rates, true);

   int copied = CopyRates(
      InpSymbol, PERIOD_H1, 1,
      InpSwingLookback, rates
   );

   if(copied < 10)
      return false;

   int highCount = 0;
   int lowCount = 0;

   latestHigh = 0;
   previousHigh = 0;
   latestLow = 0;
   previousLow = 0;

   for(int i = 2; i < copied - 2; i++)
   {
      bool isHigh =
         rates[i].high > rates[i-1].high &&
         rates[i].high > rates[i-2].high &&
         rates[i].high > rates[i+1].high &&
         rates[i].high > rates[i+2].high;

      bool isLow =
         rates[i].low < rates[i-1].low &&
         rates[i].low < rates[i-2].low &&
         rates[i].low < rates[i+1].low &&
         rates[i].low < rates[i+2].low;

      if(isHigh && highCount < 2)
      {
         if(highCount == 0)
            latestHigh = rates[i].high;
         else
            previousHigh = rates[i].high;

         highCount++;
      }

      if(isLow && lowCount < 2)
      {
         if(lowCount == 0)
            latestLow = rates[i].low;
         else
            previousLow = rates[i].low;

         lowCount++;
      }

      if(highCount == 2 && lowCount == 2)
         break;
   }

   return (highCount == 2 && lowCount == 2);
}

//+------------------------------------------------------------------+
//| Market structure                                                 |
//+------------------------------------------------------------------+
string GetMarketStructure(double latestHigh,
                          double previousHigh,
                          double latestLow,
                          double previousLow)
{
   bool hh = latestHigh > previousHigh;
   bool hl = latestLow > previousLow;
   bool lh = latestHigh < previousHigh;
   bool ll = latestLow < previousLow;

   if(hh && hl)
      return "BULLISH";

   if(lh && ll)
      return "BEARISH";

   return "MIXED";
}

//+------------------------------------------------------------------+
//| M15 liquidity sweep                                              |
//+------------------------------------------------------------------+
int CheckLiquiditySweep(double swingHigh,
                        double swingLow,
                        datetime &sweepCloseTime)
{
   sweepCloseTime = 0;

   MqlRates candle[];
   ArraySetAsSeries(candle, true);

   if(CopyRates(InpSymbol, PERIOD_M15, 1, 1, candle) != 1)
      return 0;

   if(candle[0].high > swingHigh &&
      candle[0].close < swingHigh)
   {
      sweepCloseTime = candle[0].time + PeriodSeconds(PERIOD_M15);
      return -1;
   }

   if(candle[0].low < swingLow &&
      candle[0].close > swingLow)
   {
      sweepCloseTime = candle[0].time + PeriodSeconds(PERIOD_M15);
      return 1;
   }

   return 0;
}

//+------------------------------------------------------------------+
//| M5 breakout confirmation                                         |
//+------------------------------------------------------------------+

int CheckM5Confirmation(datetime sweepCloseTime)
{
   if(sweepCloseTime <= 0)
      return 0;

   MqlRates candles[];
   ArraySetAsSeries(candles, true);

   int copied = CopyRates(
      InpSymbol, PERIOD_M5, 1, 100, candles
   );

   if(copied < 10)
      return 0;

   // Latest closed M5 candle must be after the sweep.
   if(candles[0].time < sweepCloseTime)
      return 0;

   double swingHigh = 0;
   double swingLow = 0;

   bool foundHigh = false;
   bool foundLow = false;

   // Find confirmed swings formed after the M15 sweep.
   for(int i = 3; i < copied - 2; i++)
   {
      // Stop when older candles are before the sweep.
      if(candles[i].time < sweepCloseTime)
         break;

      bool isHigh =
         candles[i].high > candles[i-1].high &&
         candles[i].high > candles[i-2].high &&
         candles[i].high > candles[i+1].high &&
         candles[i].high > candles[i+2].high;

      bool isLow =
         candles[i].low < candles[i-1].low &&
         candles[i].low < candles[i-2].low &&
         candles[i].low < candles[i+1].low &&
         candles[i].low < candles[i+2].low;

      if(isHigh && !foundHigh)
      {
         swingHigh = candles[i].high;
         foundHigh = true;
      }

      if(isLow && !foundLow)
      {
         swingLow = candles[i].low;
         foundLow = true;
      }

      if(foundHigh && foundLow)
         break;
   }

   if(!foundHigh || !foundLow)
      return 0;

   // Confirm only with a closed M5 candle.
   if(candles[0].close > swingHigh)
      return 1;

   if(candles[0].close < swingLow)
      return -1;

   return 0;
}


//+------------------------------------------------------------------+
//| Calendar keys                                                    |
//+------------------------------------------------------------------+
int GetDayKey(datetime value)
{
   MqlDateTime dt;
   TimeToStruct(value, dt);

   return dt.year * 1000 + dt.day_of_year;
}

int GetWeekKey(datetime value)
{
   MqlDateTime dt;
   TimeToStruct(value, dt);

   int isoDay = (dt.day_of_week == 0)
      ? 7
      : dt.day_of_week;

   datetime thursday = value +
      (4 - isoDay) * 86400;

   MqlDateTime thursdayDate;
   TimeToStruct(thursday, thursdayDate);

   int weekNumber =
      (thursdayDate.day_of_year - 1) / 7 + 1;

   return thursdayDate.year * 100 + weekNumber;
}




//+------------------------------------------------------------------+
//| Initialize risk tracking                                         |
//+------------------------------------------------------------------+

void UpdateRiskPeriods()
{
   datetime now = TimeCurrent();
   int dayKey = GetDayKey(now);
   int weekKey = GetWeekKey(now);

   double equity = AccountInfoDouble(ACCOUNT_EQUITY);

   if(equity <= 0)
   {
      riskReady = false;
      Print("RISK ERROR: Invalid account equity.");
      return;
   }

   string base = riskStoragePrefix +
      IntegerToString((int)AccountInfoInteger(ACCOUNT_LOGIN)) +
      "_" + InpSymbol + "_";

   string dayKeyName = base + "DAY_KEY";
   string dayEquityName = base + "DAY_EQUITY";
   string dayLockName = base + "DAY_LOCK";

   string weekKeyName = base + "WEEK_KEY";
   string weekEquityName = base + "WEEK_EQUITY";
   string weekLockName = base + "WEEK_LOCK";

   // DAILY STATE
   if(GlobalVariableCheck(dayKeyName))
   {
      double savedKey;

      if(!GlobalVariableGet(dayKeyName, savedKey))
      {
         riskReady = false;
         Print("RISK ERROR: Cannot read daily key.");
         return;
      }

      if((int)savedKey == dayKey)
      {
         double savedEquity, savedLock;

         if(!GlobalVariableGet(dayEquityName, savedEquity) ||
            !GlobalVariableGet(dayLockName, savedLock) ||
            savedEquity <= 0)
         {
            riskReady = false;
            Print("RISK ERROR: Invalid daily state.");
            return;
         }

         dayStartEquity = savedEquity;
         dailyRiskLocked = (savedLock >= 1);
      }
      else
      {
         dayStartEquity = equity;
         dailyRiskLocked = false;

         if(GlobalVariableSet(dayEquityName, equity) == 0 ||
            GlobalVariableSet(dayLockName, 0) == 0 ||
            GlobalVariableSet(dayKeyName, dayKey) == 0)
         {
            riskReady = false;
            Print("RISK ERROR: Cannot save daily state.");
            return;
         }
      }
   }
   else
   {
      dayStartEquity = equity;
      dailyRiskLocked = false;

      if(GlobalVariableSet(dayEquityName, equity) == 0 ||
         GlobalVariableSet(dayLockName, 0) == 0 ||
         GlobalVariableSet(dayKeyName, dayKey) == 0)
      {
         riskReady = false;
         Print("RISK ERROR: Daily initialization failed.");
         return;
      }
   }

   // WEEKLY STATE
   if(GlobalVariableCheck(weekKeyName))
   {
      double savedKey;

      if(!GlobalVariableGet(weekKeyName, savedKey))
      {
         riskReady = false;
         Print("RISK ERROR: Cannot read weekly key.");
         return;
      }

      if((int)savedKey == weekKey)
      {
         double savedEquity, savedLock;

         if(!GlobalVariableGet(weekEquityName, savedEquity) ||
            !GlobalVariableGet(weekLockName, savedLock) ||
            savedEquity <= 0)
         {
            riskReady = false;
            Print("RISK ERROR: Invalid weekly state.");
            return;
         }

         weekStartEquity = savedEquity;
         weeklyRiskLocked = (savedLock >= 1);
      }
      else
      {
         weekStartEquity = equity;
         weeklyRiskLocked = false;

         if(GlobalVariableSet(weekEquityName, equity) == 0 ||
            GlobalVariableSet(weekLockName, 0) == 0 ||
            GlobalVariableSet(weekKeyName, weekKey) == 0)
         {
            riskReady = false;
            Print("RISK ERROR: Cannot save weekly state.");
            return;
         }
      }
   }
   else
   {
      weekStartEquity = equity;
      weeklyRiskLocked = false;

      if(GlobalVariableSet(weekEquityName, equity) == 0 ||
         GlobalVariableSet(weekLockName, 0) == 0 ||
         GlobalVariableSet(weekKeyName, weekKey) == 0)
      {
         riskReady = false;
         Print("RISK ERROR: Weekly initialization failed.");
         return;
      }
   }

   currentDay = dayKey;
   currentWeek = weekKey;
   riskReady = true;

   GlobalVariablesFlush();

   Print("Project 90: Persistent risk state loaded.");
}



//+------------------------------------------------------------------+
//| Daily drawdown percentage                                        |
//+------------------------------------------------------------------+
double GetDailyDrawdown()
{
   if(dayStartEquity <= 0)
      return 0;

   double equity = AccountInfoDouble(ACCOUNT_EQUITY);

   return MathMax(
      0,
      (dayStartEquity - equity) / dayStartEquity * 100.0
   );
}

//+------------------------------------------------------------------+
//| Weekly drawdown percentage                                       |
//+------------------------------------------------------------------+
double GetWeeklyDrawdown()
{
   if(weekStartEquity <= 0)
      return 0;

   double equity = AccountInfoDouble(ACCOUNT_EQUITY);

   return MathMax(
      0,
      (weekStartEquity - equity) / weekStartEquity * 100.0
   );
}

//+------------------------------------------------------------------+
//| Count positions on selected symbol                               |
//+------------------------------------------------------------------+
int CountSymbolPositions()
{
   int count = 0;

   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      ulong ticket = PositionGetTicket(i);

      if(ticket == 0)
         continue;

      if(PositionGetString(POSITION_SYMBOL) == InpSymbol)
         count++;
   }

   return count;
}

//+------------------------------------------------------------------+
//| Calculate hypothetical lot size using stop-loss price           |
//+------------------------------------------------------------------+

double CalculateRiskVolume(ENUM_ORDER_TYPE orderType,
                           double entryPrice,
                           double stopLossPrice)
{
   if(entryPrice <= 0 || stopLossPrice <= 0)
      return 0;

   if(orderType != ORDER_TYPE_BUY &&
      orderType != ORDER_TYPE_SELL)
      return 0;

   if(orderType == ORDER_TYPE_BUY &&
      stopLossPrice >= entryPrice)
      return 0;

   if(orderType == ORDER_TYPE_SELL &&
      stopLossPrice <= entryPrice)
      return 0;

   double equity = AccountInfoDouble(ACCOUNT_EQUITY);

   if(equity <= 0 || InpRiskPercent <= 0)
      return 0;

   double riskMoney = equity * InpRiskPercent / 100.0;

   double lossForOneLot = 0;

   if(!OrderCalcProfit(
      orderType,
      InpSymbol,
      1.0,
      entryPrice,
      stopLossPrice,
      lossForOneLot))
      return 0;

   lossForOneLot = MathAbs(lossForOneLot);

   if(lossForOneLot <= 0)
      return 0;

   double rawVolume = riskMoney / lossForOneLot;

   double step = SymbolInfoDouble(
      InpSymbol, SYMBOL_VOLUME_STEP);

   double minVolume = SymbolInfoDouble(
      InpSymbol, SYMBOL_VOLUME_MIN);

   double maxVolume = SymbolInfoDouble(
      InpSymbol, SYMBOL_VOLUME_MAX);

   if(step <= 0 || minVolume <= 0 || maxVolume < minVolume)
      return 0;

   double volume = MathFloor(rawVolume / step) * step;

   volume = MathMin(volume, maxVolume);

   if(volume < minVolume)
      return 0;

   int volumeDigits = 0;
   double tempStep = step;

   while(volumeDigits < 8 &&
         MathAbs(tempStep - MathRound(tempStep)) > 0.00000001)
   {
      tempStep *= 10.0;
      volumeDigits++;
   }

   return NormalizeDouble(volume, volumeDigits);
}


//+------------------------------------------------------------------+
//| Risk permission                                                  |
//+------------------------------------------------------------------+

bool RiskPermission()
{
   if(!riskReady)
   {
      Print("RISK BLOCK: Risk state not ready.");
      return false;
   }

   double dailyDD = GetDailyDrawdown();
   double weeklyDD = GetWeeklyDrawdown();

   string base = riskStoragePrefix +
      IntegerToString((int)AccountInfoInteger(ACCOUNT_LOGIN)) +
      "_" + InpSymbol + "_";

   string dayLockName = base + "DAY_LOCK";
   string weekLockName = base + "WEEK_LOCK";

   if(dailyDD >= InpDailyLossLimit)
      dailyRiskLocked = true;

   if(weeklyDD >= InpWeeklyLossLimit)
      weeklyRiskLocked = true;

   if(dailyRiskLocked)
   {
      if(GlobalVariableSet(dayLockName, 1) == 0)
      {
         riskReady = false;
         return false;
      }
   }

   if(weeklyRiskLocked)
   {
      if(GlobalVariableSet(weekLockName, 1) == 0)
      {
         riskReady = false;
         return false;
      }
   }

   GlobalVariablesFlush();

   if(dailyRiskLocked || weeklyRiskLocked)
   {
      Print("RISK BLOCK: Daily or weekly loss limit reached.");
      return false;
   }

   if(CountSymbolPositions() >= InpMaxPositions)
   {
      Print("RISK BLOCK: Maximum symbol positions reached.");
      return false;
   }

   return true;


}


//+------------------------------------------------------------------+
//| Initialization                                                   |
//+------------------------------------------------------------------+
int OnInit()
{
 
if(InpTimerSeconds < 1 ||
   InpSwingLookback < 10 ||
   InpMinSignalScore < 1 ||
   InpMinSignalScore > 100 ||
   InpRiskPercent <= 0 ||
   InpDailyLossLimit <= 0 ||
   InpWeeklyLossLimit <= 0 ||
   InpMaxPositions < 1 ||
   InpATRPeriod < 2 ||
   InpFastEMA < 2 ||
   InpSlowEMA <= InpFastEMA ||
   InpMaxSpreadPoints <= 0)
  return INIT_PARAMETERS_INCORRECT;

   if(!SymbolSelect(InpSymbol, true))
      return INIT_FAILED;

   h4Fast = iMA(InpSymbol, PERIOD_H4,
                InpFastEMA, 0, MODE_EMA, PRICE_CLOSE);

   h4Slow = iMA(InpSymbol, PERIOD_H4,
                InpSlowEMA, 0, MODE_EMA, PRICE_CLOSE);

   h1Fast = iMA(InpSymbol, PERIOD_H1,
                InpFastEMA, 0, MODE_EMA, PRICE_CLOSE);

   h1Slow = iMA(InpSymbol, PERIOD_H1,
                InpSlowEMA, 0, MODE_EMA, PRICE_CLOSE);

   h1ATR = iATR(InpSymbol, PERIOD_H1, InpATRPeriod);

   if(h4Fast == INVALID_HANDLE ||
   h4Slow == INVALID_HANDLE ||
   h1Fast == INVALID_HANDLE ||
   h1Slow == INVALID_HANDLE ||
   h1ATR == INVALID_HANDLE)
{
   Print("Project 90: Indicator initialization failed.");

   if(h4Fast != INVALID_HANDLE) IndicatorRelease(h4Fast);
   if(h4Slow != INVALID_HANDLE) IndicatorRelease(h4Slow);
   if(h1Fast != INVALID_HANDLE) IndicatorRelease(h1Fast);
   if(h1Slow != INVALID_HANDLE) IndicatorRelease(h1Slow);
   if(h1ATR != INVALID_HANDLE) IndicatorRelease(h1ATR);

   return INIT_FAILED;
}

   UpdateRiskPeriods();

if(!riskReady)
{
   Print("Project 90: Risk state initialization failed.");

   IndicatorRelease(h4Fast);
   IndicatorRelease(h4Slow);
   IndicatorRelease(h1Fast);
   IndicatorRelease(h1Slow);
   IndicatorRelease(h1ATR);

   return INIT_FAILED;
}
if(!EventSetTimer(InpTimerSeconds))
{
   Print("Project 90: Timer initialization failed.");

   IndicatorRelease(h4Fast);
   IndicatorRelease(h4Slow);
   IndicatorRelease(h1Fast);
   IndicatorRelease(h1Slow);
   IndicatorRelease(h1ATR);

   return INIT_FAILED;
}
   

   Print("PROJECT 90 v0.60 INITIALIZED");
   Print("Risk Management Engine active.");
   Print("Monitoring only - NO LIVE ORDERS.");

   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Shutdown                                                         |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   EventKillTimer();

   if(h4Fast != INVALID_HANDLE)
   {
      IndicatorRelease(h4Fast);
      h4Fast = INVALID_HANDLE;
   }

   if(h4Slow != INVALID_HANDLE)
   {
      IndicatorRelease(h4Slow);
      h4Slow = INVALID_HANDLE;
   }

   if(h1Fast != INVALID_HANDLE)
   {
      IndicatorRelease(h1Fast);
      h1Fast = INVALID_HANDLE;
   }

   if(h1Slow != INVALID_HANDLE)
   {
      IndicatorRelease(h1Slow);
      h1Slow = INVALID_HANDLE;
   }

   if(h1ATR != INVALID_HANDLE)
   {
      IndicatorRelease(h1ATR);
      h1ATR = INVALID_HANDLE;
   }

   Print("PROJECT 90: Shutdown complete.");
}


//+------------------------------------------------------------------+
//| Main monitoring engine                                           |
//+------------------------------------------------------------------+
void OnTimer()
{
   UpdateRiskPeriods();
   if(!riskReady)
   {
      Print("Project 90: Monitoring stopped - risk state unavailable.");
      return;
   }
   datetime currentM5Bar = iTime(InpSymbol, PERIOD_M5, 1);

   if(currentM5Bar == 0 || currentM5Bar == lastM5Bar)
      return;

   lastM5Bar = currentM5Bar;

   string h4Trend = GetTrend(h4Fast, h4Slow, PERIOD_H4);
   string h1Trend = GetTrend(h1Fast, h1Slow, PERIOD_H1);

   double dailyDD = GetDailyDrawdown();
   double weeklyDD = GetWeeklyDrawdown();

   Print("========== PROJECT 90 v0.60 ==========");
   Print("H4 Trend: ", h4Trend);
   Print("H1 Trend: ", h1Trend);
   Print("Daily Drawdown: ", dailyDD, "%");
   Print("Weekly Drawdown: ", weeklyDD, "%");

   if(!RiskPermission())
   {
      Print("Risk permission: BLOCKED");
      return;
   }

   double latestHigh, previousHigh;
   double latestLow, previousLow;

   if(!FindSwings(latestHigh, previousHigh,
                  latestLow, previousLow))
   {
      Print("Insufficient swing data.");
      return;
   }

   string structure = GetMarketStructure(
      latestHigh, previousHigh,
      latestLow, previousLow
   );

datetime detectedSweepCloseTime = 0;

int detectedSweep = CheckLiquiditySweep(
   latestHigh, latestLow, detectedSweepCloseTime);

if(detectedSweep != 0 &&
   detectedSweepCloseTime > pendingSweepCloseTime)
{
   pendingSweepDirection = detectedSweep;
   pendingSweepCloseTime = detectedSweepCloseTime;
}

datetime latestClosedM5Time =
   iTime(InpSymbol, PERIOD_M5, 1);

if(pendingSweepCloseTime > 0 &&
   latestClosedM5Time >= pendingSweepCloseTime + 900)
{
   pendingSweepDirection = 0;
   pendingSweepCloseTime = 0;
}

int sweep = pendingSweepDirection;

int confirmation =
   CheckM5Confirmation(pendingSweepCloseTime);

   int direction = 0;

   if(h4Trend == "BULLISH" && h1Trend == "BULLISH")
      direction = 1;

   if(h4Trend == "BEARISH" && h1Trend == "BEARISH")
      direction = -1;

   int score = 0;

   if(direction != 0)
      score += 40;

   if((direction == 1 && structure == "BULLISH") ||
      (direction == -1 && structure == "BEARISH"))
      score += 20;

   if(sweep == direction && direction != 0)
      score += 20;

   if(confirmation == direction && direction != 0)
      score += 20;

   double atr = 0;

if(!GetIndicatorValue(h1ATR, 1, atr) || atr <= 0)
{
   Print("ATR data unavailable. Monitoring skipped.");
   return;
}

   MqlTick tick;

   if(!SymbolInfoTick(InpSymbol, tick))
      return;

   double point = SymbolInfoDouble(InpSymbol, SYMBOL_POINT);

   if(point <= 0)
      return;
if(tick.ask <= 0 || tick.bid <= 0 || tick.ask < tick.bid)
{
   Print("Invalid market prices. Monitoring skipped.");
   return;
}
   double spread = (tick.ask - tick.bid) / point;



   Print("Structure: ", structure);
   Print("Liquidity Sweep: ", sweep);
   Print("M5 Confirmation: ", confirmation);
   Print("Signal Score: ", score, "/100");
   Print("ATR: ", atr);
   Print("Spread: ", spread, " points");

   if(spread > InpMaxSpreadPoints)
   {
      Print("ENTRY BLOCKED: Spread too high.");
      return;
   }

   if(direction != 0 &&
      sweep == direction &&
      confirmation == direction &&
      score >= InpMinSignalScore)
   {
      Print("VALID RESEARCH SIGNAL DETECTED.");
      Print("No trade executed. Monitoring only.");
   }
   else
   {
      Print("NO VALID ENTRY.");
   }

   Print("======================================");
}
