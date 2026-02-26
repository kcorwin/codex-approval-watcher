#!/usr/bin/env bash
set -euo pipefail

CODEX_HOME_DIR="${CODEX_HOME:-$HOME/.codex}"
LOG_FILE="$CODEX_HOME_DIR/log/codex-tui.log"
COOLDOWN_SEC="${CODEX_APPROVAL_NOTIFY_COOLDOWN_SEC:-3}"

mkdir -p "$(dirname "$LOG_FILE")"
touch "$LOG_FILE"

last_notify_epoch=0

send_notification() {
  local message="$1"

  if command -v osascript >/dev/null 2>&1; then
    osascript -e "display notification \"$message\" with title \"Codex\" sound name \"Ping\"" >/dev/null 2>&1 || true
  elif command -v notify-send >/dev/null 2>&1; then
    notify-send "Codex" "$message" >/dev/null 2>&1 || true
  else
    printf '\aCodex: %s\n' "$message" >/dev/null 2>&1 || true
  fi
}

tail -n 0 -F "$LOG_FILE" 2>/dev/null | while IFS= read -r line; do
  should_notify=false

  if [[ "$line" == *'"sandbox_permissions":"require_escalated"'* ]]; then
    should_notify=true
  elif [[ "$line" == *"commandExecution approval requested"* ]]; then
    should_notify=true
  elif [[ "$line" == *"exec-approval"* ]]; then
    should_notify=true
  fi

  if [[ "$should_notify" != "true" ]]; then
    continue
  fi

  now_epoch="$(date +%s)"
  if (( now_epoch - last_notify_epoch < COOLDOWN_SEC )); then
    continue
  fi
  last_notify_epoch="$now_epoch"

  send_notification "Codex needs sandbox approval"
done
