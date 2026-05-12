#!/usr/bin/env bash
set -euo pipefail

ROOT="/Users/josephd.clarksidekick/war-room"
STATE_DIR="$ROOT/.claude/war-room-state"
LEDGER="$STATE_DIR/session-ledger.md"
mkdir -p "$STATE_DIR"

NOW="$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
EVENT="${1:-event}"

if [ ! -f "$LEDGER" ]; then
  cat > "$LEDGER" <<'EOF'
# War Room Session Ledger

This ledger preserves continuity across Claude Code sessions and sub-agent investigations.
EOF
fi

case "$EVENT" in
  session-start)
    printf '\n## %s session start\n\n- Hook reminder: read `CLAUDE.md`, `WAR_ROOM_SOURCE_OF_TRUTH.md`, and this ledger before substantive work.\n- Consultation rule: ask the user before code/config/live-trading changes or trading-impacting insight reports.\n' "$NOW" >> "$LEDGER"
    cat <<'JSON'
{"systemMessage":"War Room continuity loaded: consult CLAUDE.md, WAR_ROOM_SOURCE_OF_TRUTH.md, and session-ledger.md before substantive work."}
JSON
    ;;
  stop)
    printf '\n## %s session stop\n\n- Hook reminder: append handoff notes for files examined, evidence-backed findings, open questions, approvals, and next read-only step.\n' "$NOW" >> "$LEDGER"
    cat <<'JSON'
{"systemMessage":"War Room handoff reminder: update .claude/war-room-state/session-ledger.md with findings, open questions, approvals, and next step."}
JSON
    ;;
  subagent-start)
    printf '\n## %s subagent start\n\n- Hook reminder: sub-agent must consult constitutions and ask user before changes or trading-impacting reports.\n' "$NOW" >> "$LEDGER"
    cat <<'JSON'
{"systemMessage":"War Room sub-agent rule: consult source-of-truth files and ask the user before changes or trading-impacting insight reports."}
JSON
    ;;
  subagent-stop)
    printf '\n## %s subagent stop\n\n- Hook reminder: sub-agent should provide evidence paths, confidence, gaps, and user decision needed.\n' "$NOW" >> "$LEDGER"
    cat <<'JSON'
{"systemMessage":"War Room sub-agent handoff: include evidence, confidence, gaps, and user decision needed."}
JSON
    ;;
  precompact)
    printf '\n## %s pre-compact\n\n- Preserve mission, evidence status, user approvals, active file paths, and next read-only step.\n' "$NOW" >> "$LEDGER"
    cat <<'JSON'
{"systemMessage":"Before compacting War Room context, preserve mission, evidence status, approvals, key paths, and next read-only step."}
JSON
    ;;
  *)
    printf '\n## %s %s\n\n- Hook fired.\n' "$NOW" "$EVENT" >> "$LEDGER"
    cat <<'JSON'
{"systemMessage":"War Room hook fired."}
JSON
    ;;
esac
