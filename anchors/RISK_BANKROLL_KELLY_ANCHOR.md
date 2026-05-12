# Risk / Bankroll / Kelly Anchor

<a id="risk-bankroll-kelly-anchor"></a>
<a id="strategy-validation-gate"></a>
<a id="profitability-claim-gate"></a>

## Purpose

This anchor is mandatory before any profitability claim, sizing claim, or claim that the War Room can earn **$2-$5 every 5 minutes**. It prevents unsupported strategy enthusiasm from becoming live trading risk.

## Hard rule

No profitability claim is valid unless it states:

- Evidence source: logs, fills, order books, backtest, forward test, or hypothesis only.
- Gross edge and net edge after fees/slippage.
- Fill probability and adverse-selection risk.
- Capital required and time-in-position.
- Drawdown, variance, and risk-of-ruin considerations.
- Capacity limit before edge decays.
- Kill condition.

## Kelly/risk checklist

- Estimate win probability and payoff ratio from realized data where possible.
- Use fractional Kelly or stricter sizing; never assume full Kelly is operationally safe.
- Account for correlated bets and unresolved inventory.
- Treat stuck-leg arbitrage exposure as directional risk.
- Treat latency edges as decaying assets requiring continuous validation.
- Do not scale until realized PnL, fill quality, and drawdown are stable.

## Required output for strategy claims

```markdown
## Strategy Validation Gate
- Claim:
- Evidence level: observed / inferred / hypothesis
- Data source:
- Net EV after costs:
- Fill probability:
- Slippage/adverse selection:
- Capital required:
- Drawdown/risk-of-ruin concern:
- Capacity limit:
- Kill condition:
- User approval needed:
```
