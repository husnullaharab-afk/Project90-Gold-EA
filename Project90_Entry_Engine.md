
# PROJECT 90 — ENTRY ENGINE
## Version 0.40

### 1. Purpose
Identify high-quality Gold trading opportunities using multi-timeframe confirmation.

Symbol: GOLD#
Broker: XM Global
Execution platform: MetaTrader 5

### 2. Timeframe Responsibilities

- H4: Primary market direction.
- H1: Trend and market structure.
- M15: Setup confirmation.
- M5: Entry confirmation.

### 3. Trend Alignment

BUY conditions:
- H4 trend bullish.
- H1 trend bullish.
- Price structure supports higher highs and higher lows.

SELL conditions:
- H4 trend bearish.
- H1 trend bearish.
- Price structure supports lower highs and lower lows.

If H4 and H1 disagree, no trade.

### 4. M15 Setup

BUY setup:
- Price approaches a meaningful support or demand area.
- Bullish liquidity sweep or confirmed bullish structure break.
- M15 candle closes with bullish confirmation.

SELL setup:
- Price approaches a meaningful resistance or supply area.
- Bearish liquidity sweep or confirmed bearish structure break.
- M15 candle closes with bearish confirmation.

### 5. M5 Entry Confirmation

BUY:
- Bullish break of short-term structure.
- Candle closes above the relevant swing high.
- Entry only after confirmation.

SELL:
- Bearish break of short-term structure.
- Candle closes below the relevant swing low.
- Entry only after confirmation.

No entry based on an unfinished candle.

### 6. Signal Scoring

Maximum score: 100 points.

- H4 trend alignment: 20
- H1 trend alignment: 20
- Market structure: 20
- M15 setup: 15
- Liquidity confirmation: 10
- M5 entry confirmation: 15

Minimum research threshold: 80/100.

A score does not guarantee a profitable trade.

### 7. No-Trade Conditions

- H4/H1 trend disagreement.
- Missing or unreliable market data.
- Excessive spread.
- Abnormally high volatility.
- No confirmed M15 setup.
- No confirmed M5 entry.
- Stop-loss cannot be placed logically.
- Risk limits reached.

### 8. Entry Rules

- One entry per confirmed setup.
- No repeated entries on the same signal.
- No martingale.
- No grid trading.
- No averaging down.
- No chasing missed entries.

### 9. Risk Integration

Initial research settings:
- Risk per trade: 0.5%.
- Maximum daily loss: 2%.
- Maximum weekly loss: 5%.
- Maximum simultaneous positions: 2.

These settings require backtesting and broker contract validation.

### 10. Execution Status

Version 0.40 specification only.

No live order execution is authorized by this document.

All signals must be tested and validated before deployment.
