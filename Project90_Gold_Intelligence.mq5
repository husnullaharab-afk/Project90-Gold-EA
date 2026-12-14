
#property strict
#property version "0.40"
#property description "Project 90 - Gold Entry Signal Engine"

input string InpSymbol = "GOLD#";
input int InpFastEMA = 50;
input int InpSlowEMA = 200;
input int InpATRPeriod = 14;
input int InpSwingLookback = 150;
input int InpTimerSeconds = 30;
input int InpMinSignalScore = 80;

int h4Fast, h4Slow;
int h1Fast, h1Slow;
int h1ATR;

datetime lastM5Bar = 0;
datetime lastSignalM15Bar = 0;

//+------------------------------------------------------------------+
//| Read indicator value                                             |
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
//| Detect trend                                                     |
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
//| Find confirmed H1 swing points                                   |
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
//| Detect M15 liquidity sweep                                       |
//| 1 = bullish, -1 = bearish, 0 = none                               |
//+------------------------------------------------------------------+
int CheckLiquiditySweep(double swingHigh, double swingLow)
{
   MqlRates candle[];
   ArraySetAsSeries(candle, true);

   if(CopyRates(InpSymbol, PERIOD_M15, 1, 1, candle) != 1)
      return 0;

   if(candle[0].high > swingHigh &&
      candle[0].close < swingHigh)
      return -1;

   if(candle[0].low < swingLow &&
      candle[0].close > swingLow)
      return 1;

   return 0;
}

//+------------------------------------------------------------------+
//| M5 breakout confirmation                                         |
//| 1 = bullish, -1 = bearish, 0 = none                               |
//+------------------------------------------------------------------+
int CheckM5Confirmation()
{
   MqlRates candles[];
   ArraySetAsSeries(candles, true);

   if(CopyRates(InpSymbol, PERIOD_M5, 1, 2, candles) != 2)
      return 0;

   if(candles[0].close > candles[1].high)
      return 1;

   if(candles[0].close < candles[1].low)
      return -1;

   return 0;
}

//+------------------------------------------------------------------+
//| Initialization                                                   |
//+------------------------------------------------------------------+
int OnInit()
{
   if(InpTimerSeconds < 1 ||
      InpSwingLookback < 10 ||
      InpMinSignalScore < 1 ||
      InpMinSignalScore > 100)
      return INIT_PARAMETERS_INCORRECT;

   if(!SymbolSelect(InpSymbol, true))
   {
      Print("Project 90: Symbol selection failed.");
      return INIT_FAILED;
   }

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
      return INIT_FAILED;
   }

   if(!EventSetTimer(InpTimerSeconds))
   {
      Print("Project 90: Timer initialization failed.");
      return INIT_FAILED;
   }

   Print("PROJECT 90 v0.40 INITIALIZED");
   Print("Entry Signal Engine active.");
   Print("Symbol: ", InpSymbol);
   Print("Monitoring only - NO LIVE ORDERS.");

   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Shutdown                                                         |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   EventKillTimer();

   if(h4Fast != INVALID_HANDLE) IndicatorRelease(h4Fast);
   if(h4Slow != INVALID_HANDLE) IndicatorRelease(h4Slow);
   if(h1Fast != INVALID_HANDLE) IndicatorRelease(h1Fast);
   if(h1Slow != INVALID_HANDLE) IndicatorRelease(h1Slow);
   if(h1ATR != INVALID_HANDLE) IndicatorRelease(h1ATR);

   Print("Project 90 stopped.");
}

//+------------------------------------------------------------------+
//| Main signal engine                                               |
//+------------------------------------------------------------------+
void OnTimer()
{
   datetime currentM5Bar = iTime(InpSymbol, PERIOD_M5, 1);

   if(currentM5Bar == 0 || currentM5Bar == lastM5Bar)
      return;

   lastM5Bar = currentM5Bar;

   string h4Trend = GetTrend(h4Fast, h4Slow, PERIOD_H4);
   string h1Trend = GetTrend(h1Fast, h1Slow, PERIOD_H1);

   if(h4Trend == "DATA ERROR" ||
      h1Trend == "DATA ERROR" ||
      h4Trend == "NO DATA" ||
      h1Trend == "NO DATA")
   {
      Print("Project 90: Waiting for trend data.");
      return;
   }

   if(h4Trend != h1Trend ||
      h4Trend == "NEUTRAL")
   {
      Print("Project 90: No trade - trend disagreement.");
      return;
   }

   double latestHigh, previousHigh;
   double latestLow, previousLow;

   if(!FindSwings(latestHigh, previousHigh,
                  latestLow, previousLow))
   {
      Print("Project 90: Insufficient swing data.");
      return;
   }

   string structure = GetMarketStructure(
      latestHigh, previousHigh,
      latestLow, previousLow
   );

   int sweep = CheckLiquiditySweep(latestHigh, latestLow);
   int confirmation = CheckM5Confirmation();

   int direction = 0;

   if(h4Trend == "BULLISH")
      direction = 1;

   if(h4Trend == "BEARISH")
      direction = -1;

   int score = 0;

   score += 20; // H4 trend
   score += 20; // H1 trend

   if((direction == 1 && structure == "BULLISH") ||
      (direction == -1 && structure == "BEARISH"))
      score += 20;

   if(sweep == direction)
      score += 20;

   if(confirmation == direction)
      score += 20;

   datetime setupBar = iTime(InpSymbol, PERIOD_M15, 1);

   if(setupBar == 0)
      return;

   Print("========== PROJECT 90 v0.40 ==========");
   Print("H4 Trend: ", h4Trend);
   Print("H1 Trend: ", h1Trend);
   Print("Structure: ", structure);
   Print("M15 Sweep: ", sweep);
   Print("M5 Confirmation: ", confirmation);
   Print("Signal Score: ", score, "/100");

   if(sweep == direction &&
      confirmation == direction &&
      score >= InpMinSignalScore &&
      setupBar != lastSignalM15Bar)
   {
      string signal = direction == 1 ? "BUY SIGNAL" : "SELL SIGNAL";

      Print("PROJECT 90: ", signal);
      Print("Research signal only - NO ORDER PLACED.");

      lastSignalM15Bar = setupBar;
   }
   else
   {
      Print("PROJECT 90: NO VALID ENTRY.");
   }

   double atr = 0;
   GetIndicatorValue(h1ATR, 1, atr);

   Print("H1 ATR: ", atr);
   Print("======================================");
}
