#!/usr/bin/env bash
set -euo pipefail

ROOT="/Users/josephd.clarksidekick/war-room"
STATE_DIR="$ROOT/.claude/war-room-state"
LEDGER="$STATE_DIR/session-ledger.md"
HOT="$STATE_DIR/context-hot.md"
ACTIVITY="$STATE_DIR/activity-log.jsonl"
POST="$STATE_DIR/post-session-review.md"
mkdir -p "$STATE_DIR"

NOW="$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
EVENT="${1:-event}"
INPUT="$(cat || true)"

json_escape() {
  python3 -c 'import json,sys; print(json.dumps(sys.stdin.read()))'
}

ensure_files() {
  if [ ! -f "$LEDGER" ]; then
    cat > "$LEDGER" <<'EOF'
# War Room Session Ledger

This ledger preserves continuity across Claude Code sessions and sub-agent investigations.
EOF
  fi
  if [ ! -f "$HOT" ]; then
    cat > "$HOT" <<'EOF'
# War Room Hot Context

This file is the compact carryover context for principal and sub-agent sessions.

## Always load first

- `CLAUDE.md`
- `WAR_ROOM_SOURCE_OF_TRUTH.md`
- Role-specific anchor in `anchors/`
- `.claude/war-room-state/session-ledger.md`

## Current operating rules

- Work read-only unless the user approves changes.
- Ask the user before trading-impacting reports or code/config/live-trading changes.
- Separate observed facts, inferences, unknowns, and action proposals.
- Preserve raw logs/data.
EOF
  fi
  if [ ! -f "$POST" ]; then
    cat > "$POST" <<'EOF'
# War Room Post-Session Accuracy Review

This file accumulates lightweight post-session review prompts and known verification gaps.
EOF
  fi
}

append_activity() {
  local payload event_json
  payload="$(printf '%s' "$INPUT" | json_escape)"
  event_json="{\"ts\":\"$NOW\",\"event\":\"$EVENT\",\"payload\":$payload}"
  printf '%s\n' "$event_json" >> "$ACTIVITY"
}

compact_activity_tail() {
  if [ -f "$ACTIVITY" ]; then
    tail -n 40 "$ACTIVITY" > "$STATE_DIR/activity-log.tail.tmp" && mv "$STATE_DIR/activity-log.tail.tmp" "$STATE_DIR/activity-log.tail.jsonl"
  fi
}

write_hot_context() {
  local last_ledger=""
  if [ -f "$LEDGER" ]; then
    last_ledger="$(tail -n 80 "$LEDGER")"
  fi
  cat > "$HOT" <<EOF
# War Room Hot Context

Updated: $NOW

## Mission

Help validate and improve the Polymarket War Room system toward the user's target of earning \$2-\$5 every 5 minutes, without treating profitability as proven until logs/fills/order books support it.

## Mandatory RAG-first load order

1. \`WAR_ROOM_SOURCE_OF_TRUTH.md\`
2. \`CLAUDE.md\`
3. \`.claude/war-room-state/context-hot.md\`
4. Exactly one task-specific anchor:
   - Logs Analyst: \`anchors/LOGS_ANALYST_SUB_AGENT_SOURCE_OF_TRUTH.md\`
   - Codebase Agent: \`anchors/CODEBASE_AGENT_SOURCE_OF_TRUTH.md\`
   - Code Editor Auditor: \`anchors/CODE_EDITOR_AGENT_AUDITOR_SOURCE_OF_TRUTH.md\`
   - Strategy Analyst: \`anchors/STRATEGY_ANALYST_AGENT_SOURCE_OF_TRUTH.md\`
   - Ireland VM Latency: \`anchors/IRELAND_VM_LATENCY_MONITOR_ANCHOR.md\`
   - Orderbook Primitives: \`anchors/POLYMARKET_ORDERBOOK_PRIMITIVES.md\`
   - Risk/Kelly: \`anchors/RISK_BANKROLL_KELLY_ANCHOR.md\`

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
- Any profitability claim must pass \`anchors/RISK_BANKROLL_KELLY_ANCHOR.md\`.

## Recent ledger tail

\`\`\`markdown
$last_ledger
\`\`\`
EOF
}

verify_subagent_output() {
  local anchor_hint="unknown"
  case "$INPUT" in
    *LOGS_ANALYST_SUB_AGENT_SOURCE_OF_TRUTH.md*|*Logs\ Analyst*|*logs-analyst*) anchor_hint="anchors/LOGS_ANALYST_SUB_AGENT_SOURCE_OF_TRUTH.md" ;;
    *CODEBASE_AGENT_SOURCE_OF_TRUTH.md*|*Codebase*|*codebase*) anchor_hint="anchors/CODEBASE_AGENT_SOURCE_OF_TRUTH.md" ;;
    *CODE_EDITOR_AGENT_AUDITOR_SOURCE_OF_TRUTH.md*|*Auditor*|*code-editor*) anchor_hint="anchors/CODE_EDITOR_AGENT_AUDITOR_SOURCE_OF_TRUTH.md" ;;
    *STRATEGY_ANALYST_AGENT_SOURCE_OF_TRUTH.md*|*Strategy*|*strategy*) anchor_hint="anchors/STRATEGY_ANALYST_AGENT_SOURCE_OF_TRUTH.md" ;;
  esac
  printf '\n## %s PostSubagentOutput verification\n\n- Anchor checked: `%s`\n- Verification: confirm output cites its anchor, evidence paths/sample counts where applicable, confidence/unknowns, and user decision needed before acting.\n' "$NOW" "$anchor_hint" >> "$LEDGER"
}

strategy_validation_gate() {
  local lower
  lower="$(printf '%s' "$INPUT" | tr '[:upper:]' '[:lower:]')"
  if printf '%s' "$lower" | grep -E 'profit|profitable|\$2|\$5|every 5|kelly|bankroll|ev|expected value|pnl|edge' >/dev/null 2>&1; then
    printf '\n## %s StrategyValidationGate\n\n- Profitability/risk language detected. Must consult `anchors/RISK_BANKROLL_KELLY_ANCHOR.md` and label claim as observed/inferred/hypothesis before acting.\n' "$NOW" >> "$LEDGER"
    return 0
  fi
  return 1
}

case "$EVENT" in
  session-start)
    ensure_files
    append_activity
    compact_activity_tail
    write_hot_context
    cat <<'JSON'
{"systemMessage":"War Room context optimized: load .claude/war-room-state/context-hot.md plus only the role-specific anchor needed for this task."}
JSON
    ;;
  user-prompt)
    ensure_files
    append_activity
    compact_activity_tail
    if strategy_validation_gate; then
      cat <<'JSON'
{"hookSpecificOutput":{"hookEventName":"UserPromptSubmit","additionalContext":"StrategyValidationGate: profitability/EV/risk language detected. Load anchors/RISK_BANKROLL_KELLY_ANCHOR.md before making or accepting any profit claim, and require observed/inferred/hypothesis labeling."}}
JSON
    else
      cat <<'JSON'
{"hookSpecificOutput":{"hookEventName":"UserPromptSubmit","additionalContext":"War Room context rule: keep this turn narrow; use context-hot.md and the one role anchor needed, not every source file."}}
JSON
    fi
    ;;
  pre-tool)
    ensure_files
    append_activity
    compact_activity_tail
    if strategy_validation_gate; then
      cat <<'JSON'
{"hookSpecificOutput":{"hookEventName":"PreToolUse","additionalContext":"StrategyValidationGate: before profitability/EV/Kelly/sizing claims or tools, consult anchors/RISK_BANKROLL_KELLY_ANCHOR.md and require evidence level, net EV after costs, drawdown, capacity, and kill condition."}}
JSON
    else
      cat <<'JSON'
{"hookSpecificOutput":{"hookEventName":"PreToolUse","additionalContext":"War Room safety check: before writes, config changes, live trading, VM/process changes, or trading-impacting reports, confirm explicit user approval."}}
JSON
    fi
    ;;
  post-tool)
    ensure_files
    append_activity
    compact_activity_tail
    write_hot_context
    cat <<'JSON'
{"hookSpecificOutput":{"hookEventName":"PostToolUse","additionalContext":"War Room handoff reminder: if this changed evidence, code, config, or conclusions, update the session ledger concisely."}}
JSON
    ;;
  tool-failure)
    ensure_files
    append_activity
    compact_activity_tail
    printf '\n## %s tool failure\n\n- A tool failed. Preserve the failed command/input and diagnose before retrying or changing approach.\n' "$NOW" >> "$LEDGER"
    cat <<'JSON'
{"systemMessage":"War Room tool failure logged: diagnose root cause before retrying or changing strategy."}
JSON
    ;;
  precompact)
    ensure_files
    append_activity
    compact_activity_tail
    write_hot_context
    printf '\n## %s pre-compact context checkpoint\n\n- Preserve: mission, active evidence, files/logs examined, approvals, unresolved questions, and next safest step.\n' "$NOW" >> "$LEDGER"
    cat <<'JSON'
{"systemMessage":"Pre-compact checkpoint written: preserve mission, active evidence, approvals, open questions, and next read-only step."}
JSON
    ;;
  postcompact)
    ensure_files
    append_activity
    compact_activity_tail
    write_hot_context
    cat <<'JSON'
{"systemMessage":"Post-compact War Room context restored: reload context-hot.md before continuing."}
JSON
    ;;
  subagent-start)
    ensure_files
    append_activity
    compact_activity_tail
    write_hot_context
    cat <<'JSON'
{"systemMessage":"Sub-agent context rule: load context-hot.md and exactly one role anchor; avoid loading unrelated logs/code unless required by the task."}
JSON
    ;;
  subagent-stop)
    ensure_files
    append_activity
    compact_activity_tail
    verify_subagent_output
    write_hot_context
    printf '\n## %s sub-agent output review needed\n\n- Verify 1-line anchor compliance: did the sub-agent use the correct anchor and stay in role?\n- Verify evidence paths, sample counts, assumptions, confidence, unknowns, and user decision needed before acting.\n' "$NOW" >> "$POST"
    cat <<'JSON'
{"systemMessage":"PostSubagentOutput verification: confirm correct anchor, evidence paths/sample counts, confidence, unknowns, and user decision needed before acting."}
JSON
    ;;
  stop)
    ensure_files
    append_activity
    compact_activity_tail
    write_hot_context
    cat >> "$POST" <<EOF

## $NOW post-session accuracy review checklist

- Accuracy: Did we validate claims with logs, order books, fills, code paths, or clearly mark them as hypotheses?
- Logs: Did any strategy/profitability insight cite log paths, timestamp ranges, and sample counts?
- Risk: Did every profitability, EV, sizing, or \$2-\$5 / 5 min claim pass \`anchors/RISK_BANKROLL_KELLY_ANCHOR.md\`?
- Scope: Did any agent exceed the user-approved task or give trading-impacting advice without approval?
- Context: Is context-hot.md enough for restart without rereading everything?
- Sub-agents: Did each sub-agent output match exactly one anchor and include unknowns/user decision needed?
- Safety: Are all code/config/live-trading changes explicitly approved?
- Next: What is the next safest read-only step?
EOF
    cat <<'JSON'
{"systemMessage":"War Room stop checkpoint written: context-hot.md and post-session review are updated for restart."}
JSON
    ;;
  *)
    ensure_files
    append_activity
    compact_activity_tail
    write_hot_context
    cat <<'JSON'
{"systemMessage":"War Room context hook completed."}
JSON
    ;;
esac
