# War Room Hot Context

Updated: 2026-05-10T20:50:37Z

## Mission

Help validate and improve the Polymarket War Room system toward the user's target of earning $2-$5 every 5 minutes, without treating profitability as proven until logs/fills/order books support it.

## Mandatory RAG-first load order

1. `WAR_ROOM_SOURCE_OF_TRUTH.md`
2. `CLAUDE.md`
3. `.claude/war-room-state/context-hot.md`
4. Exactly one task-specific anchor:
   - Logs Analyst: `anchors/LOGS_ANALYST_SUB_AGENT_SOURCE_OF_TRUTH.md`
   - Codebase Agent: `anchors/CODEBASE_AGENT_SOURCE_OF_TRUTH.md`
   - Code Editor Auditor: `anchors/CODE_EDITOR_AGENT_AUDITOR_SOURCE_OF_TRUTH.md`
   - Strategy Analyst: `anchors/STRATEGY_ANALYST_AGENT_SOURCE_OF_TRUTH.md`
   - Ireland VM Latency: `anchors/IRELAND_VM_LATENCY_MONITOR_ANCHOR.md`
   - Orderbook Primitives: `anchors/POLYMARKET_ORDERBOOK_PRIMITIVES.md`
   - Risk/Kelly: `anchors/RISK_BANKROLL_KELLY_ANCHOR.md`

## Context-window rules

- Keep active context limited to mission, current evidence, current files/logs, open questions, approvals, and next step.
- Do not paste large logs or full files; summarize with paths, timestamp ranges, sample counts, and commands/queries.
- Sub-agents should receive only their role anchor plus the exact question and relevant paths.
- Principal agent verifies key sub-agent claims before acting.
- Responses should stay under 800 tokens unless the user explicitly asks for detail.

## Current hard constraints

- Ask user before code/config/live-trading changes.
- Ask user before trading-impacting insight reports.
- Preserve raw data/logs.
- Label observed facts vs inferences vs proposed actions.
- Any profitability claim must pass `anchors/RISK_BANKROLL_KELLY_ANCHOR.md`.

## Recent ledger tail

```markdown
# War Room Session Ledger

This ledger preserves continuity across Claude Code sessions and sub-agent investigations.

## 2026-05-10 initial setup

- Created War Room operating constitution in `CLAUDE.md`.
- Created RAG-optimized source of truth in `WAR_ROOM_SOURCE_OF_TRUTH.md`.
- Created custom agent constitutions for codebase analyst, strategy expert, and logs analyst.
- User objective: help make $2-$5 every 5 minutes on Polymarket through pair arbitrage, micro signals, and sweeper bots.
- User-provided claims still need evidence verification: Ireland VM latency reports, 87 ms window, full logs/order books/trade history.
- Next safest step: inventory files, code, data, and logs in `/Users/josephd.clarksidekick/war-room` and any VM paths the user provides.

## 2026-05-10T19:03:10Z session start

- Hook reminder: read `CLAUDE.md`, `WAR_ROOM_SOURCE_OF_TRUTH.md`, and this ledger before substantive work.
- Consultation rule: ask the user before code/config/live-trading changes or trading-impacting insight reports.

## 2026-05-10T19:46:00Z StrategyValidationGate

- Profitability/risk language detected. Must consult `anchors/RISK_BANKROLL_KELLY_ANCHOR.md` and label claim as observed/inferred/hypothesis before acting.

## 2026-05-10T19:46:02Z PostSubagentOutput verification

- Anchor checked: `anchors/STRATEGY_ANALYST_AGENT_SOURCE_OF_TRUTH.md`
- Verification: confirm output cites its anchor, evidence paths/sample counts where applicable, confidence/unknowns, and user decision needed before acting.

## 2026-05-10T20:49:11Z StrategyValidationGate

- Profitability/risk language detected. Must consult `anchors/RISK_BANKROLL_KELLY_ANCHOR.md` and label claim as observed/inferred/hypothesis before acting.

## 2026-05-10T20:50:37Z tool failure

- A tool failed. Preserve the failed command/input and diagnose before retrying or changing approach.

## 2026-05-10T20:50:37Z pre-compact context checkpoint

- Preserve: mission, active evidence, files/logs examined, approvals, unresolved questions, and next safest step.

## 2026-05-10T20:50:37Z PostSubagentOutput verification

- Anchor checked: `anchors/LOGS_ANALYST_SUB_AGENT_SOURCE_OF_TRUTH.md`
- Verification: confirm output cites its anchor, evidence paths/sample counts where applicable, confidence/unknowns, and user decision needed before acting.
```
