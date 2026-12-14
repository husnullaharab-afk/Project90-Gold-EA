# PROJECT 90 — MARKET STRUCTURE ENGINE

## 1. Purpose
Identify market direction, structural changes, and potential trading opportunities on GOLD#.

## 2. Swing Highs and Swing Lows

Swing High:
A candle high greater than the highs of surrounding candles.

Swing Low:
A candle low lower than the lows of surrounding candles.

The engine must use confirmed swings, not unfinished candles.

## 3. Bullish Structure

- Higher High (HH)
- Higher Low (HL)
- Continued formation of HH and HL indicates bullish structure.

## 4. Bearish Structure

- Lower Low (LL)
- Lower High (LH)
- Continued formation of LL and LH indicates bearish structure.

## 5. Break of Structure (BOS)

Bullish BOS:
A completed candle closes above a confirmed previous swing high.

Bearish BOS:
A completed candle closes below a confirmed previous swing low.

## 6. Change of Character (CHoCH)

Bullish CHoCH:
Price breaks above a meaningful lower high during bearish structure.

Bearish CHoCH:
Price breaks below a meaningful higher low during bullish structure.

## 7. Multi-Timeframe Responsibilities

H4:
Determine the broader market direction.

H1:
Identify market structure and important swing levels.

M15:
Confirm structural changes and setups.

M5:
Identify precise entry opportunities.

## 8. Safety Rules

- Ignore unconfirmed swings.
- Use completed candles for structural confirmation.
- Avoid treating every wick as a structural break.
- Do not enter trades based on structure alone.
- Require additional confirmation from the strategy engine.

## 9. Development Requirement

The structure engine must be independently tested before integration into the trading engine.
