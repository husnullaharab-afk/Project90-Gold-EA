# PROJECT 90 — RISK MANAGEMENT

## 1. Core Principle
Protect capital before pursuing profit.

## 2. Initial Risk Parameters

| Parameter | Initial Setting |
|---|---:|
| Risk per trade | 0.5% |
| Daily maximum loss | 2% |
| Weekly maximum loss | 5% |
| Maximum open positions | 2 |
| Martingale | Disabled |
| Grid trading | Disabled |
| Averaging down | Disabled |

These are proposed research settings, not final live-trading settings.

## 3. Position Sizing

The EA must calculate position size using:

- Account equity
- Risk percentage
- Stop-loss distance
- GOLD contract specifications
- Tick size and tick value

Never use a fixed lot size without checking account risk.

## 4. Stop Loss

Every trade must have a protective stop loss.

Stop-loss placement must be based on market structure and trade invalidation.

## 5. Trading Restrictions

The EA must avoid trading when:

- Spread is excessive.
- Market data is unavailable.
- Trading conditions are abnormal.
- Daily loss limit is reached.
- Weekly loss limit is reached.
- Position sizing cannot be calculated safely.

## 6. Safety Rules

- Never increase risk to recover losses.
- Never remove a stop loss to avoid closing a losing trade.
- Never open trades without a valid setup.
- Stop trading when risk limits are reached.

## 7. Validation

All risk calculations must be checked against XM GOLD# contract specifications before demo or live execution.
