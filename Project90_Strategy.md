# PROJECT 90 — GOLD TRADING STRATEGY

## 1. Project Objective
Develop an automated Expert Advisor for GOLD# on XM MT5.

Primary goals:
- Identify high-quality trading opportunities.
- Protect trading capital.
- Avoid unnecessary trades.
- Build consistent, measurable performance.

A 90% win rate is an aspiration, not a guaranteed result.

## 2. Trading Architecture

Market direction: H4
Market structure: H1
Setup confirmation: M15
Entry confirmation: M5

## 3. Bullish Setup

1. H4 confirms bullish conditions.
2. H1 confirms bullish market structure.
3. Price retraces into a relevant support area.
4. Liquidity sweep or false breakdown occurs.
5. M15 confirms bullish structural change.
6. M5 provides an entry trigger.
7. Stop loss is placed beyond trade invalidation.

## 4. Bearish Setup

Apply the reverse conditions for bearish opportunities.

## 5. Risk Management

Initial research parameters:

- Risk per trade: 0.5%
- Daily maximum loss: 2%
- Weekly maximum loss: 5%
- Maximum simultaneous positions: 2
- No martingale.
- No grid trading.
- No averaging down.

## 6. Trade Filtering

The EA must evaluate:

- Higher timeframe direction.
- Market structure.
- Liquidity conditions.
- Entry confirmation.
- Volatility.
- Spread and execution conditions.

No trade is also a valid decision.

## 7. Testing Requirements

Before live trading:

- Compile and debug.
- Backtest using historical data.
- Include spread and trading costs.
- Test on unseen data.
- Forward-test on demo.

## 8. Development Principle

Capital protection comes before profit.

Every strategy decision must be tested with evidence.
