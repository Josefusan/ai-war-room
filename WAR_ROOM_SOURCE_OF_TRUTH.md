# War Room Source of Truth

## Purpose

This file is the compact, RAG-optimized source of truth for the Polymarket trading war room. Every main agent and sub-agent should load it before analysis, report writing, or implementation.

## Objective

Help the user validate, operate, and improve a Polymarket trading system targeting **$2-$5 profit every 5 minutes** through evidence-backed strategy, code, and log analysis.

## Non-negotiables

- Ask the user before changes that affect code, configuration, live trading, bot behavior, sizing, risk limits, keys, deployments, or VM processes.
- Ask the user before presenting an insight report that could reasonably influence live trading behavior.
- Preserve raw evidence; never delete logs, order books, trade records, or latency reports.
- Separate observed facts from interpretations and action proposals.
- Treat profitability claims as hypotheses until supported by realized PnL and execution-quality evidence.

## Known user-provided claims to verify

| Claim | Status | Evidence needed |
|---|---:|---|
| Strategy includes pair-trade arbitrage | User claim | Code paths, configs, fills, PnL attribution |
| Strategy includes micro-signal execution entries | User claim | Signal code, timestamped signals, orders, fills |
| Strategy includes sweeper bots | User claim | Bot entry points, configs, order placement logs |
| Historical Polymarket trades and order book data exist | User claim | Data inventory, schema, timestamp coverage |
| Ireland VM collects Coinbase latency reports before Polymarket updates | User claim | VM paths, logs, host timestamps, clock sync evidence |
| There is an 87 ms latency window | User claim | Latency distribution, measurement method, sample count |
| Full latency reports and logs exist | User claim | Log index and retention inventory |

## RAG keywords

Polymarket, prediction markets, order book, CLOB, orderbook, best bid, best ask, spread, queue position, maker, taker, fill, partial fill, cancel, replacement order, Coinbase, BTC, ETH, SOL, crypto market, latency, Ireland VM, 87 ms, websocket, REST, timestamp, NTP, clock sync, arbitrage, pair trade, complementary markets, micro signal, sweeper bot, PnL, realized PnL, slippage, fees, adverse selection, inventory, exposure, risk limit, bankroll, Kelly, EV, expected value.

## Sub-agent anchor index

Use these anchor files as role-specific source-of-truth documents before, during, and after sub-agent output:

| Anchor file | Role | Required use |
|---|---|---|
| `anchors/LOGS_ANALYST_SUB_AGENT_SOURCE_OF_TRUTH.md` | Logs Analyst Sub-Agent | Ireland VM logs, latency reports, multi-format data corroboration, synthesized databases, strategy validation/falsification evidence |
| `anchors/CODEBASE_AGENT_SOURCE_OF_TRUTH.md` | Codebase Agent | Rust/Python/Polymarket architecture, performance, correctness, concurrency, and scoped code-change analysis |
| `anchors/CODE_EDITOR_AGENT_AUDITOR_SOURCE_OF_TRUTH.md` | Code Editor Agent / Auditor | Diff scope verification, code-quality audit, binary/runtime checks, anti-hallucination enforcement |
| `anchors/STRATEGY_ANALYST_AGENT_SOURCE_OF_TRUTH.md` | Strategy Analyst Agent | Ideation-only probability, Polymarket, hedge-fund research, micro-signal and profitability hypothesis counseling |

## Analysis hierarchy

1. **Inventory**: what code, logs, data, configs, and credentials surfaces exist?
2. **Attribution**: which trades came from which bot/strategy/signal?
3. **Execution quality**: fill rate, queue position, slippage, stale quote exposure, cancel latency.
4. **Signal quality**: lead/lag, precision/recall, decay curve, false positives.
5. **Profitability**: realized PnL after fees/costs, drawdown, variance, capacity.
6. **Operational risk**: process uptime, error rates, retries, API limits, clock drift, VM network reliability.
7. **Action gating**: propose changes only after evidence and user approval.

## Pair-trade arbitrage checklist

- Identify linked markets, complementary outcomes, or mutually exclusive baskets.
- Confirm settlement logic and market rules.
- Compute gross edge from executable prices, not midpoint prices.
- Include fees, spreads, slippage, partial fills, inventory risk, and stuck-leg risk.
- Verify both legs can fill inside the required time window.
- Track realized PnL by pair, not just theoretical convergence.

## Micro-signal checklist

- Define trigger source and timestamp source.
- Verify clock sync between Coinbase source, VM, local process, and Polymarket observation.
- Measure signal-to-Polymarket update delay distribution, not just best case.
- Measure entry fill probability and adverse selection after signal.
- Compare against a no-signal baseline.
- Report decay curve: EV by milliseconds after signal.

## Sweeper bot checklist

- Identify sweep conditions, target markets, max size, and price limits.
- Confirm safeguards: bankroll cap, per-market cap, cancel behavior, duplicate-order protection.
- Measure whether sweeps improve realized PnL or just increase exposure.
- Check API limits, stale order book reads, and partial-fill handling.

## Latency evidence checklist

- Source timestamps: exchange event time, receive time, processing time, order submission time, Polymarket update time.
- Clock discipline: NTP/chrony status, drift, timezone consistency.
- Network path: VM region, host, route stability, websocket reconnects.
- Distribution: p50, p90, p99, worst case, sample count, date range.
- Actionability: latency advantage must exceed execution latency plus safety margin.

## Report template

```markdown
## Finding

## Evidence
- Path/log/query:
- Time range:
- Sample count:
- Relevant markets:

## Observed facts

## Inferences

## Unknowns / validation gaps

## Risk if wrong

## User decision needed
```

## Session continuity protocol

At session end or major handoff, append to `.claude/war-room-state/session-ledger.md`:

- Timestamp.
- Agent/session name.
- Files/logs examined.
- Evidence-backed findings.
- Open questions.
- User approvals received or still needed.
- Next safest read-only step.

## Immediate next recommended work

1. Build a data inventory of the War Room folder and any referenced VM/log paths.
2. Locate bot entry points and strategy configs.
3. Locate trade/fill history and order book storage.
4. Locate latency reports and verify the claimed 87 ms window.
5. Build a reproducible PnL attribution view by strategy.
