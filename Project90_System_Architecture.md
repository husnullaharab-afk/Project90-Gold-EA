
# PROJECT 90 — SYSTEM ARCHITECTURE

## 1. System Objective

Build a modular automated trading system for GOLD# on XM MT5.

The system must prioritize capital protection, reliable execution, and measurable performance.

## 2. Main Modules

### Module A — Market Intelligence
- Read H4 and H1 market conditions.
- Calculate EMA and ATR.
- Monitor spread and available market data.
- Identify trading conditions.

### Module B — Market Structure
- Detect confirmed swing highs and lows.
- Identify HH, HL, LH, and LL.
- Detect BOS and CHoCH.

### Module C — Liquidity Detection
- Identify important liquidity levels.
- Detect potential liquidity sweeps.
- Identify failed breakouts.
- Record liquidity events.

### Module D — Entry Engine
- Evaluate multi-timeframe conditions.
- Confirm M15 structural changes.
- Identify M5 entry triggers.
- Score potential setups.

### Module E — Risk Management
- Calculate position size.
- Validate stop-loss distance.
- Enforce daily and weekly loss limits.
- Prevent excessive exposure.

### Module F — Execution Engine
- Submit trade requests.
- Validate broker responses.
- Prevent duplicate orders.
- Track open positions.

### Module G — Exit Engine
- Manage stop losses.
- Evaluate take-profit targets.
- Manage break-even and trailing stops.
- Record exit reasons.

### Module H — Performance Monitoring
- Record trades and rejected setups.
- Calculate win rate and expectancy.
- Monitor drawdown and profit factor.
- Generate performance reports.

## 3. Signal Processing Sequence

1. Read market data.
2. Determine H4 direction.
3. Analyze H1 structure.
4. Detect liquidity conditions.
5. Confirm M15 setup.
6. Evaluate M5 entry.
7. Calculate setup score.
8. Validate risk.
9. Execute only if every required condition passes.
10. Manage and record the position.

## 4. Global Safety Rules

- No trade without a protective stop loss.
- No martingale.
- No grid trading.
- No averaging down.
- Respect daily and weekly loss limits.
- Reject incomplete or unreliable market data.
- Never trade simply to increase trade frequency.

## 5. Development Stages

Stage 1: Market intelligence.

Stage 2: Market structure and liquidity detection.

Stage 3: Entry and exit engines.

Stage 4: Risk and execution integration.

Stage 5: Compilation and debugging.

Stage 6: Historical backtesting.

Stage 7: Demo forward testing.

Stage 8: Performance evaluation.

## 6. Important Principle

The system must be modular, testable, and evidence-driven.

No performance target, including a 90% win rate, is guaranteed.
