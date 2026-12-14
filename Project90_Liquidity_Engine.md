
# PROJECT 90 — LIQUIDITY DETECTION ENGINE

## 1. Purpose
Identify potential liquidity sweeps, stop hunts, and failed breakouts on GOLD#.

## 2. Liquidity Areas

The engine should identify:

- Previous confirmed swing highs.
- Previous confirmed swing lows.
- Equal highs.
- Equal lows.
- Previous day high and low.
- Important H1 and H4 structural levels.

## 3. Bullish Liquidity Sweep

A potential bullish sweep occurs when:

1. Price moves below a confirmed swing low.
2. Price subsequently closes back above that level.
3. The candle is completed.
4. The event is recorded for further confirmation.

This may indicate that sell-side liquidity was taken.

## 4. Bearish Liquidity Sweep

A potential bearish sweep occurs when:

1. Price moves above a confirmed swing high.
2. Price subsequently closes back below that level.
3. The candle is completed.
4. The event is recorded for further confirmation.

This may indicate that buy-side liquidity was taken.

## 5. False Breakout Detection

The engine should distinguish between:

- Wick beyond a level followed by a close back inside.
- Candle close beyond a level followed by a failed retest.
- Confirmed structural breakout.

A wick alone must not be treated as a confirmed breakout.

## 6. Multi-Timeframe Analysis

H4:
Identify major liquidity areas.

H1:
Identify important swing liquidity.

M15:
Detect potential liquidity sweeps.

M5:
Monitor entry confirmation after a sweep.

## 7. Confirmation Requirements

A liquidity sweep alone must never trigger an automatic trade.

Additional confirmation should include:

- Market direction.
- Structural change.
- Candle close confirmation.
- Suitable volatility.
- Acceptable spread.
- Valid stop-loss placement.

## 8. Safety Rules

- Use completed candles.
- Avoid duplicate signals from the same liquidity level.
- Do not assume every sweep causes a reversal.
- Record failed setups.
- Allow the system to reject weak signals.

## 9. Development Requirement

The liquidity engine must be independently tested before integration into the main trading system.
