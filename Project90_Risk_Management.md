
# PROJECT 90 — RISK MANAGEMENT ENGINE
## Version 0.50

### 1. Core Principle
Capital preservation comes before profit.

The system must reject trades that exceed risk limits.

### 2. Initial Risk Settings

- Risk per trade: 0.5% of equity.
- Maximum daily loss: 2%.
- Maximum weekly loss: 5%.
- Maximum simultaneous positions: 2.
- Maximum one open position per symbol: 1.

These are initial research settings, not approved live-trading settings.

### 3. Position Sizing

Position size must be calculated using:

Risk Amount = Account Equity × Risk Percentage

Lot Size = Risk Amount / Estimated Loss Per Lot at Stop Loss

The calculation must account for:
- Contract size.
- Tick size.
- Tick value.
- Account currency.
- Stop-loss distance.
- Broker volume minimum.
- Broker volume maximum.
- Broker volume step.

Always round volume down to a valid broker volume step.

Never increase volume to compensate for a previous loss.

### 4. Stop-Loss Rules

BUY:
- Stop loss below the confirmed structural invalidation level.

SELL:
- Stop loss above the confirmed structural invalidation level.

Additional requirements:
- Consider current volatility using ATR.
- Respect broker minimum stop distance.
- Reject trades with invalid stop-loss placement.
- Never open a trade without a protective stop loss.

### 5. Daily Protection

The system must:
- Track daily realized losses.
- Track floating losses.
- Include trading costs when calculating results.
- Stop accepting new entries after the daily loss limit.
- Reset the daily counter at the broker trading-day boundary.

### 6. Weekly Protection

The system must:
- Track weekly trading performance.
- Include realized and floating losses.
- Block new entries after the weekly loss limit.
- Reset only at the defined weekly boundary.

### 7. Exposure Protection

- Maximum two simultaneous positions.
- No duplicate entries for the same setup.
- No martingale.
- No grid.
- No averaging down.
- No uncontrolled correlation exposure.

### 8. Trade Management

Every trade must have:
- Valid entry.
- Protective stop loss.
- Defined risk amount.
- Defined exit conditions.

Break-even and trailing-stop functions must be tested before deployment.

### 9. Emergency Protection

The EA must reject new entries when:
- Market data is unreliable.
- Spread exceeds the configured maximum.
- Trading is disabled.
- Broker execution conditions are invalid.
- Daily or weekly limits are reached.
- Position sizing cannot be verified.

### 10. Testing Requirements

Before live deployment:
- Verify GOLD# contract specifications.
- Test position sizing.
- Test stop-loss calculations.
- Test daily and weekly limits.
- Test gap and slippage scenarios.
- Backtest different market conditions.
- Run forward testing on a demo account.

### 11. Safety Status

Version 0.50 specification only.

No live order execution is authorized.

All risk controls must be implemented and independently tested before real-money trading.
