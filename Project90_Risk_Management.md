
# PROJECT 90 — RISK MANAGEMENT ENGINE
## Version 0.60 — Persistent Risk Protection

### 1. Objective

Build a reliable risk-management engine that protects account equity, controls exposure, and prevents new trades when risk limits are reached.

Risk protection must operate independently of whether an entry signal exists.

### 2. Initial Risk Parameters

| Parameter | Initial Value |
|---|---:|
| Risk per trade | 0.5% |
| Daily loss limit | 2.0% |
| Weekly loss limit | 5.0% |
| Maximum open positions | 2 |
| Martingale | Disabled |
| Grid trading | Disabled |
| Averaging down | Disabled |

These are research defaults, not approved live-trading settings.

### 3. Persistent Daily and Weekly Tracking

The EA must maintain:

- Daily starting equity.
- Weekly starting equity.
- Current daily period identifier.
- Current weekly period identifier.
- Daily trading-lock status.
- Weekly trading-lock status.

Use persistent terminal storage, such as carefully namespaced terminal global variables.

Requirements:

1. Save each baseline when a new risk period begins.
2. Recover existing baselines after EA or terminal restart.
3. Do not replace a valid baseline with current equity on restart.
4. Reset daily tracking only when the broker's calendar day changes.
5. Reset weekly tracking only when the broker's calendar week changes.
6. Use a consistent broker-server-time calendar definition.
7. Validate stored values before using them.
8. Handle missing, invalid, or corrupted stored data safely.

If risk state cannot be recovered reliably, block new entries until the state is safely initialized or manually reviewed.

### 4. Daily Loss Protection

Initial daily limit: 2% of daily starting equity.

Calculate:

Daily Drawdown (%) =
(Max(0, Daily Starting Equity - Current Equity)
 / Daily Starting Equity) × 100

When daily drawdown reaches or exceeds the limit:

- Activate the daily trading lock.
- Prevent all new entries.
- Persist the lock status.
- Keep the lock active after EA restart.
- Release the lock only when a new broker-server trading day begins.

### 5. Weekly Loss Protection

Initial weekly limit: 5% of weekly starting equity.

Calculate:

Weekly Drawdown (%) =
(Max(0, Weekly Starting Equity - Current Equity)
 / Weekly Starting Equity) × 100

When weekly drawdown reaches or exceeds the limit:

- Activate the weekly trading lock.
- Prevent all new entries.
- Persist the lock status.
- Preserve the lock after restart.
- Release it only when a new broker-server trading week begins.

### 6. Risk Calculation and Position Sizing

Calculate risk from:

- Current account equity.
- Configured risk percentage.
- Proposed entry price.
- Valid stop-loss price.
- Symbol tick size and tick value.
- Broker volume minimum, maximum, and step.

Use OrderCalcProfit or an equivalent broker-aware calculation to estimate the monetary loss at the stop-loss.

Requirements:

- Round volume down to the permitted volume step.
- Never exceed the configured risk amount.
- Reject volume below the broker's minimum.
- Reject invalid or unavailable contract information.
- Reject a trade if its actual estimated risk cannot be calculated.
- Recalculate risk after any entry-price adjustment.

### 7. Stop-Loss Requirements

Every new position must have a valid protective stop-loss.

Before order submission:

- Validate stop direction.
- Validate tick-size alignment.
- Validate minimum stop distance.
- Validate price precision.
- Validate estimated monetary loss.
- Confirm the broker accepts the protection parameters.

If a protective stop cannot be established and verified, reject the entry.

Never silently open an unprotected position.

### 8. Exposure and Position Limits

The engine must:

- Enforce the maximum position limit.
- Check existing positions on the selected symbol.
- Identify Project 90 positions using a dedicated magic number.
- Avoid duplicate entries from repeated signals.
- Check pending orders before submitting new orders.
- Consider account-wide exposure and available margin.
- Avoid conflicting positions when account or symbol rules prohibit them.

Position counting and exposure controls must account for the broker's account mode, including netting or hedging.

### 9. Spread and Execution Protection

Before an order is submitted:

- Confirm the symbol is available.
- Confirm market prices are valid.
- Check current spread.
- Check available margin.
- Check trading permissions.
- Check trading session availability.
- Validate volume and stop-loss parameters.

Reject orders when conditions are invalid.

A rejected order must not trigger uncontrolled repeated submissions.

### 10. Emergency Trading Lock

Provide a persistent emergency lock.

When activated:

- Block new entries.
- Preserve the lock after restart.
- Record the reason and activation time.
- Require an explicit authorized reset.

The emergency lock must not automatically close existing positions unless a separately tested emergency-exit procedure is enabled.

### 11. Logging and Monitoring

Record:

- Current account equity.
- Daily starting equity.
- Weekly starting equity.
- Daily drawdown.
- Weekly drawdown.
- Open positions.
- Estimated risk per trade.
- Current spread.
- Trading permission status.
- Trading-lock reason.
- Order submission and rejection results.

Trading status must clearly show:

- ALLOWED
- BLOCKED
- EMERGENCY LOCK
- RISK STATE ERROR

### 12. Restart Recovery Tests

The following tests are mandatory:

1. Restart EA during an active daily period.
2. Restart terminal during an active weekly period.
3. Confirm daily baseline remains unchanged.
4. Confirm weekly baseline remains unchanged.
5. Confirm daily lock survives restart.
6. Confirm weekly lock survives restart.
7. Confirm emergency lock survives restart.
8. Test missing or corrupted persistent data.
9. Test transitions to a new day and new week.
10. Confirm that no new trade is permitted during an active lock.

### 13. Failure-Safe Rules

When any critical risk calculation, persistent-state recovery, symbol validation, or account check fails:

- Do not submit a new order.
- Record the failure.
- Display the blocking reason.
- Require safe recovery before entries resume.

Never assume that missing information means zero risk.

### 14. Development and Verification

Before live deployment:

- Compile in Windows MetaEditor.
- Resolve compilation errors and warnings.
- Test persistent storage and recovery.
- Validate GOLD# contract specifications with XM.
- Test position sizing against broker calculations.
- Backtest using realistic spread and execution assumptions.
- Forward-test on a demo account.
- Audit all risk controls before enabling live execution.

MT5 Android cannot compile or run Expert Advisors. Android may be used to edit and organize the source code, but compilation and execution require a compatible Windows MT5 environment.

### 15. Version 0.60 Completion Criteria

Version 0.60 is complete only when:

- Daily and weekly baselines persist correctly.
- Daily and weekly locks survive restarts.
- Risk calculations are validated.
- Invalid risk states block entries.
- Position and exposure limits work.
- Stop-loss validation works.
- Emergency lock works.
- All required tests pass.

**Project 90 principle: Capital protection comes before trade execution.**
