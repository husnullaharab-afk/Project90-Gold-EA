
#property strict
#property version   "0.30"
#property description "Project 90 - Gold Market Structure Engine"

input string InpSymbol = "GOLD#";
input int InpFastEMA = 50;
input int InpSlowEMA = 200;
input int InpATRPeriod = 14;
input int InpSwingLookback = 150;
input int InpTimerSeconds = 60;

int h4Fast, h4Slow;
int h1Fast, h1Slow;
int h1ATR;

datetime lastM15Bar = 0;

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
//| Trend detection for selected timeframe                           |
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
//| Find latest two confirmed swing highs and lows                    |
//+------------------------------------------------------------------+
bool FindSwings(double &latestHigh,
                double &previousHigh,
                double &latestLow,
                double &previousLow)
{
   MqlRates rates[];

   ArraySetAsSeries(rates, true);

   int copied = CopyRates(
      InpSymbol,
      PERIOD_H1,
      1,
      InpSwingLookback,
      rates
   );

   if(copied < 10)
      return false;

   int highCount = 0;
   int lowCount = 0;

   latestHigh = 0;
   previousHigh = 0;
   latestLow = 0;
   previousLow = 0;

   // Start at index 2 so two newer and two older candles exist.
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
//| Identify market structure                                        |
//+------------------------------------------------------------------+
string GetMarketStructure(double latestHigh,
                          double previousHigh,
                          double latestLow,
                          double previousLow)
{
   bool higherHigh = latestHigh > previousHigh;
   bool higherLow  = latestLow > previousLow;
   bool lowerHigh  = latestHigh < previousHigh;
   bool lowerLow   = latestLow < previousLow;

   if(higherHigh && higherLow)
      return "BULLISH STRUCTURE: HH + HL";

   if(lowerHigh && lowerLow)
      return "BEARISH STRUCTURE: LH + LL";

   if(higherHigh && lowerLow)
      return "EXPANDING STRUCTURE";

   if(lowerHigh && higherLow)
      return "CONTRACTING STRUCTURE";

   return "MIXED STRUCTURE";
}

//+------------------------------------------------------------------+
//| Detect liquidity sweep                                           |
//+------------------------------------------------------------------+
string CheckLiquiditySweep(double swingHigh,
                           double swingLow)
{
   MqlRates candle[];

   if(CopyRates(InpSymbol, PERIOD_M15, 1, 1, candle) != 1)
      return "NO M15 DATA";

   if(candle[0].high > swingHigh &&
      candle[0].close < swingHigh)
      return "BEARISH LIQUIDITY SWEEP";

   if(candle[0].low < swingLow &&
      candle[0].close > swingLow)
      return "BULLISH LIQUIDITY SWEEP";

   return "NO SWEEP";
}

//+------------------------------------------------------------------+
//| Initialization                                                   |
//+------------------------------------------------------------------+
int OnInit()
{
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

   if(InpTimerSeconds < 1)
   {
      Print("Project 90: Invalid timer setting.");
      return INIT_PARAMETERS_INCORRECT;
   }

   EventSetTimer(InpTimerSeconds);

   Print("PROJECT 90 v0.30 INITIALIZED");
   Print("Market Structure Engine active.");
   Print("Symbol: ", InpSymbol);
   Print("Monitoring only - no live orders.");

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
//| Main monitoring engine                                           |
//+------------------------------------------------------------------+
void OnTimer()
{
   datetime closedBar = iTime(InpSymbol, PERIOD_M15, 1);

   if(closedBar == 0 || closedBar == lastM15Bar)
      return;

   double latestHigh, previousHigh;
   double latestLow, previousLow;

   if(!FindSwings(latestHigh, previousHigh,
                  latestLow, previousLow))
   {
      Print("Project 90: Waiting for sufficient H1 swing data.");
      return;
   }

   lastM15Bar = closedBar;

   string h4Trend = GetTrend(h4Fast, h4Slow, PERIOD_H4);
   string h1Trend = GetTrend(h1Fast, h1Slow, PERIOD_H1);

   string structure = GetMarketStructure(
      latestHigh, previousHigh,
      latestLow, previousLow
   );

   string sweep = CheckLiquiditySweep(
      latestHigh, latestLow
   );

   double atr = 0;

   if(!GetIndicatorValue(h1ATR, 1, atr))
      atr = 0;

   MqlTick tick;

   if(!SymbolInfoTick(InpSymbol, tick))
      return;

   double point = SymbolInfoDouble(InpSymbol, SYMBOL_POINT);

   if(point <= 0)
      return;

   double spread = (tick.ask - tick.bid) / point;

   Print("========== PROJECT 90 v0.30 ==========");
   Print("H4 Trend: ", h4Trend);
   Print("H1 Trend: ", h1Trend);
   Print("Market Structure: ", structure);
   Print("Latest Swing High: ", latestHigh);
   Print("Previous Swing High: ", previousHigh);
   Print("Latest Swing Low: ", latestLow);
   Print("Previous Swing Low: ", previousLow);
   Print("Liquidity: ", sweep);
   Print("H1 ATR: ", atr);
   Print("Spread (points): ", spread);
   Print("Monitoring only - NO ORDERS.");
   Print("======================================");
}
