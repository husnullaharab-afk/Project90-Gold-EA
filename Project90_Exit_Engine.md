
# PROJECT 90 — TRADE EXIT ENGINE

## 1. Purpose
Manage open GOLD# positions and protect trading capital.

## 2. Stop-Loss Management

- Every position must have a protective stop loss.
- Stop loss must be based on market structure.
- Stop loss must be placed beyond trade invalidation.
- Never widen a stop loss to avoid a loss.
- Exit when the original trade conditions are invalidated.

## 3. Take-Profit Management

Evaluate:

- Previous structural highs and lows.
- Important support and resistance.
- Liquidity targets.
- Risk-to-reward ratio.
- Current market structure.

Do not use arbitrary profit targets without testing.

## 4. Break-Even Protection

Move stop loss to break-even only when:

- Price reaches a predefined profit threshold.
- Market conditions support the adjustment.
- Trading costs are considered.

## 5. Trailing Stop

A trailing stop may be used to protect profits.

Possible methods:

- Confirmed swing highs and lows.
- ATR-based trailing distance.
- Structural trend invalidation.

The method must be tested before activation.

## 6. Emergency Exit Conditions

Close or manage positions when:

- Market structure invalidates the setup.
- Daily loss limits are reached.
- Weekly loss limits are reached.
- Abnormal execution conditions occur.
- The position cannot be managed safely.

## 7. Execution Safety

- Avoid duplicate close orders.
- Verify broker responses.
- Record every exit reason.
- Never assume an order was closed without confirmation.

## 8. Performance Records

Record:

- Entry price.
- Exit price.
- Stop-loss distance.
- Profit or loss.
- Spread and commission.
- Exit reason.
- Holding duration.

## 9. Development Requirement

Test every exit method independently.

Do not activate untested trailing-stop or break-even logic in live trading.
