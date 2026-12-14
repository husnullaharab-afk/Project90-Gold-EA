
#property strict
#property version   "0.20"
#property description "Project 90 - Gold Intelligence"

input string InpSymbol = "GOLD#";
input int InpFastEMA = 50;
input int InpSlowEMA = 200;
input int InpATRPeriod = 14;
input int InpSwingLookback = 80;
input int InpTimerSeconds = 60;

int h4Fast = INVALID_HANDLE;
int h4Slow = INVALID_HANDLE;
int h1Fast = INVALID_HANDLE;
int h1Slow = INVALID_HANDLE;
int h1ATR  = INVALID_HANDLE;

bool GetValue(int handle, double &value)
{
   double buffer[1];

   if(CopyBuffer(handle, 0, 1, 1, buffer) != 1)
      return false;

   value = buffer[0];
   return true;
}

string GetTrend(double close, double fast, double slow)
{
   if(close > fast && fast > slow)
      return "BULLISH";

   if(close < fast && fast < slow)
      return "BEARISH";

   return "NEUTRAL";
}

bool FindSwings(double &swingHigh, double &swingLow)
{
   MqlRates rates[];

   ArraySetAsSeries(rates, true);

   int copied = CopyRates(
      InpSymbol,
      PERIOD_H1,
      2,
      InpSwingLookback,
      rates
   );

   if(copied < 10)
      return false;

   swingHigh = 0.0;
   swingLow = 0.0;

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

      if(swingHigh == 0.0 && isHigh)
         swingHigh = rates[i].high;

      if(swingLow == 0.0 && isLow)
         swingLow = rates[i].low;

      if(swingHigh > 0.0 && swingLow > 0.0)
         return true;
   }

   return (swingHigh > 0.0 && swingLow > 0.0);
}

string CheckLiquiditySweep(double swingHigh, double swingLow)
{
   MqlRates candle[];

   ArraySetAsSeries(candle, true);

   if(CopyRates(InpSymbol, PERIOD_M15, 1, 1, candle) != 1)
      return "DATA UNAVAILABLE";

   if(candle[0].low < swingLow &&
      candle[0].close > swingLow)
      return "POTENTIAL BULLISH SWEEP";

   if(candle[0].high > swingHigh &&
      candle[0].close < swingHigh)
      return "POTENTIAL BEARISH SWEEP";

   return "NO SWEEP DETECTED";
}

int OnInit()
{
   if(!SymbolSelect(InpSymbol, true))
   {
      Print("Project 90: Symbol unavailable: ", InpSymbol);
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

   EventSetTimer(InpTimerSeconds);

   Print("PROJECT 90 v0.20 INITIALIZED");
   Print("Monitoring only. Automatic trading disabled.");

   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
   EventKillTimer();

   if(h4Fast != INVALID_HANDLE) IndicatorRelease(h4Fast);
   if(h4Slow != INVALID_HANDLE) IndicatorRelease(h4Slow);
   if(h1Fast != INVALID_HANDLE) IndicatorRelease(h1Fast);
   if(h1Slow != INVALID_HANDLE) IndicatorRelease(h1Slow);
   if(h1ATR != INVALID_HANDLE) IndicatorRelease(h1ATR);

   Print("PROJECT 90 STOPPED");
}

void OnTimer()
{
   double h4FastValue, h4SlowValue;
   double h1FastValue, h1SlowValue, atrValue;

   if(!GetValue(h4Fast, h4FastValue) ||
      !GetValue(h4Slow, h4SlowValue) ||
      !GetValue(h1Fast, h1FastValue) ||
      !GetValue(h1Slow, h1SlowValue) ||
      !GetValue(h1ATR, atrValue))
   {
      Print("Project 90: Waiting for indicator data.");
      return;
   }

   double h4Close = iClose(InpSymbol, PERIOD_H4, 1);
   double h1Close = iClose(InpSymbol, PERIOD_H1, 1);

   if(h4Close <= 0 || h1Close <= 0)
   {
      Print("Project 90: Waiting for candle data.");
      return;
   }

   double point = SymbolInfoDouble(InpSymbol, SYMBOL_POINT);
   double bid = SymbolInfoDouble(InpSymbol, SYMBOL_BID);
   double ask = SymbolInfoDouble(InpSymbol, SYMBOL_ASK);

   if(point <= 0 || bid <= 0 || ask <= 0)
   {
      Print("Project 90: Invalid market prices.");
      return;
   }

   double spread = (ask - bid) / point;

   double swingHigh, swingLow;

   if(!FindSwings(swingHigh, swingLow))
   {
      Print("Project 90: Waiting for confirmed H1 swings.");
      return;
   }

   string h4Trend = GetTrend(
      h4Close, h4FastValue, h4SlowValue
   );

   string h1Trend = GetTrend(
      h1Close, h1FastValue, h1SlowValue
   );

   string liquidity = CheckLiquiditySweep(
      swingHigh, swingLow
   );

   int digits = (int)SymbolInfoInteger(
      InpSymbol, SYMBOL_DIGITS
   );

   Print("========== PROJECT 90 v0.20 ==========");
   Print("Symbol: ", InpSymbol);
   Print("H4 Trend: ", h4Trend);
   Print("H1 Trend: ", h1Trend);
   Print("H1 Swing High: ",
         DoubleToString(swingHigh, digits));
   Print("H1 Swing Low: ",
         DoubleToString(swingLow, digits));
   Print("M15 Liquidity: ", liquidity);
   Print("H1 ATR: ", DoubleToString(atrValue, digits));
   Print("Spread Points: ", DoubleToString(spread, 1));
   Print("Bid: ", DoubleToString(bid, digits));
   Print("Ask: ", DoubleToString(ask, digits));
   Print("TRADING: DISABLED");
   Print("======================================");
}
