
#property strict
#property version "0.10"
#property description "Project 90 - Gold Market Intelligence"

input string InpSymbol = "GOLD#";
input int InpFastEMA = 50;
input int InpSlowEMA = 200;
input int InpATRPeriod = 14;

int h4FastHandle = INVALID_HANDLE;
int h4SlowHandle = INVALID_HANDLE;
int h1FastHandle = INVALID_HANDLE;
int h1SlowHandle = INVALID_HANDLE;
int h1ATRHandle  = INVALID_HANDLE;

int OnInit()
{
   if(!SymbolSelect(InpSymbol, true))
   {
      Print("Project 90: Cannot select symbol ", InpSymbol);
      return INIT_FAILED;
   }

   h4FastHandle = iMA(InpSymbol, PERIOD_H4, InpFastEMA, 0, MODE_EMA, PRICE_CLOSE);
   h4SlowHandle = iMA(InpSymbol, PERIOD_H4, InpSlowEMA, 0, MODE_EMA, PRICE_CLOSE);

   h1FastHandle = iMA(InpSymbol, PERIOD_H1, InpFastEMA, 0, MODE_EMA, PRICE_CLOSE);
   h1SlowHandle = iMA(InpSymbol, PERIOD_H1, InpSlowEMA, 0, MODE_EMA, PRICE_CLOSE);

   h1ATRHandle = iATR(InpSymbol, PERIOD_H1, InpATRPeriod);

   if(h4FastHandle == INVALID_HANDLE ||
      h4SlowHandle == INVALID_HANDLE ||
      h1FastHandle == INVALID_HANDLE ||
      h1SlowHandle == INVALID_HANDLE ||
      h1ATRHandle == INVALID_HANDLE)
   {
      Print("Project 90: Indicator initialization failed.");
      return INIT_FAILED;
   }

   EventSetTimer(60);

   Print("Project 90 GOLD Intelligence started. Monitoring only.");
   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
   EventKillTimer();

   if(h4FastHandle != INVALID_HANDLE) IndicatorRelease(h4FastHandle);
   if(h4SlowHandle != INVALID_HANDLE) IndicatorRelease(h4SlowHandle);
   if(h1FastHandle != INVALID_HANDLE) IndicatorRelease(h1FastHandle);
   if(h1SlowHandle != INVALID_HANDLE) IndicatorRelease(h1SlowHandle);
   if(h1ATRHandle  != INVALID_HANDLE) IndicatorRelease(h1ATRHandle);

   Print("Project 90 stopped.");
}

void OnTimer()
{
   double h4Fast[1], h4Slow[1];
   double h1Fast[1], h1Slow[1];
   double atr[1];

   if(CopyBuffer(h4FastHandle, 0, 1, 1, h4Fast) != 1 ||
      CopyBuffer(h4SlowHandle, 0, 1, 1, h4Slow) != 1 ||
      CopyBuffer(h1FastHandle, 0, 1, 1, h1Fast) != 1 ||
      CopyBuffer(h1SlowHandle, 0, 1, 1, h1Slow) != 1 ||
      CopyBuffer(h1ATRHandle,  0, 1, 1, atr) != 1)
   {
      Print("Project 90: Waiting for market data...");
      return;
   }

   double h4Close = iClose(InpSymbol, PERIOD_H4, 1);
   double h1Close = iClose(InpSymbol, PERIOD_H1, 1);

   double point = 0.0;
   MqlTick tick;

   if(!SymbolInfoDouble(InpSymbol, SYMBOL_POINT, point) ||
      point <= 0 ||
      !SymbolInfoTick(InpSymbol, tick))
   {
      Print("Project 90: Market price unavailable.");
      return;
   }

   double spreadPoints = (tick.ask - tick.bid) / point;

   string h4Trend = "NEUTRAL";
   string h1Trend = "NEUTRAL";

   if(h4Close > h4Fast[0] && h4Fast[0] > h4Slow[0])
      h4Trend = "BULLISH";
   else if(h4Close < h4Fast[0] && h4Fast[0] < h4Slow[0])
      h4Trend = "BEARISH";

   if(h1Close > h1Fast[0] && h1Fast[0] > h1Slow[0])
      h1Trend = "BULLISH";
   else if(h1Close < h1Fast[0] && h1Fast[0] < h1Slow[0])
      h1Trend = "BEARISH";

   Print("===== PROJECT 90 GOLD INTELLIGENCE =====");
   Print("Symbol: ", InpSymbol);
   Print("H4 Trend: ", h4Trend);
   Print("H1 Trend: ", h1Trend);
   Print("H1 ATR: ", DoubleToString(atr[0], 3));
   Print("Spread (points): ", DoubleToString(spreadPoints, 1));
   Print("Bid: ", DoubleToString(tick.bid, _Digits));
   Print("Ask: ", DoubleToString(tick.ask, _Digits));
   Print("Status: MONITORING ONLY - NO TRADES");
   Print("========================================");
}
