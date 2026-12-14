
# PROJECT 90 — ENTRY CONFIRMATION ENGINE

## 1. Purpose
Identify high-quality GOLD# entry opportunities using multi-timeframe confirmation.

## 2. Bullish Entry Conditions

All required conditions must be satisfied:

1. H4 market direction is bullish.
2. H1 market structure supports bullish continuation or reversal.
3. Price reaches a relevant support or liquidity area.
4. A bullish liquidity sweep or valid rejection is detected.
5. M15 confirms a bullish structural shift.
6. M5 provides a completed-candle entry trigger.
7. Stop-loss placement is technically valid.
8. Spread and execution conditions are acceptable.

## 3. Bearish Entry Conditions

Apply the reverse conditions:

1. H4 market direction is bearish.
2. H1 structure supports bearish continuation or reversal.
3. Price reaches a relevant resistance or liquidity area.
4. A bearish liquidity sweep or valid rejection is detected.
5. M15 confirms a bearish structural shift.
6. M5 provides a completed-candle entry trigger.
7. Stop-loss placement is technically valid.
8. Spread and execution conditions are acceptable.

## 4. Setup Scoring

Initial research scoring model:

- Higher timeframe direction: 20 points.
- Market structure: 20 points.
- Liquidity conditions: 20 points.
- Entry confirmation: 20 points.
- Volatility and execution: 20 points.

Maximum score: 100.

Initial research threshold: 80 points.

This threshold must be tested and optimized using historical and out-of-sample data.

## 5. Trade Rejection Conditions

Reject a setup when:

- Higher timeframe conditions conflict.
- Structural confirmation is missing.
- The entry signal is incomplete.
- Spread is excessive.
- Stop-loss placement is invalid.
- Risk limits prevent a new position.
- Market data is unavailable.

## 6. Execution Principle

Never enter based on a single indicator or isolated signal.

Every entry must pass the strategy, liquidity, structure, and risk checks.

## 7. Development Requirement

Log every accepted and rejected setup for later performance analysis.
