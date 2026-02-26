# codex-approval-watcher

Lightweight shell scripts that add approval notifications to the Codex CLI workflow.

When Codex requests sandbox escalation approval, the watcher monitors the Codex log and triggers a desktop notification (or fallback alert) so you do not miss it.

## Files

- `codex-approval-watcher.sh`: Watches the Codex TUI log for approval-request events and sends notifications.
- `codex-with-alerts`: Starts the watcher in the background, runs `codex`, and stops the watcher when Codex exits.

## Requirements

- `bash`
- `codex` available on your `PATH`
- `tail` (standard on macOS/Linux)
- Optional notification backend:
  - macOS: `osascript` (built-in)
  - Linux: `notify-send` (`libnotify` package)
  - Fallback: terminal bell + message

## Installation

1. Clone this repository:

```bash
git clone https://github.com/kcorwin/codex-approval-watcher.git
cd codex-approval-watcher
```

2. Make scripts executable:

```bash
chmod +x codex-with-alerts codex-approval-watcher.sh
```

3. Put them on your `PATH` (choose one method):

Method A: symlink into `~/.local/bin`

```bash
mkdir -p ~/.local/bin
ln -sf "$(pwd)/codex-with-alerts" ~/.local/bin/codex-with-alerts
ln -sf "$(pwd)/codex-approval-watcher.sh" ~/.local/bin/codex-approval-watcher.sh
```

Method B: copy into your existing bin directory

```bash
cp codex-with-alerts codex-approval-watcher.sh ~/.local/bin/
```

4. Run Codex through wrapper:

```bash
codex-with-alerts
```

## Configuration

- `CODEX_HOME`: Override Codex home directory. Default: `~/.codex`
- `CODEX_APPROVAL_NOTIFY_COOLDOWN_SEC`: Notification cooldown in seconds. Default: `3`

Examples:

```bash
CODEX_APPROVAL_NOTIFY_COOLDOWN_SEC=1 codex-with-alerts
CODEX_HOME="$HOME/.codex" codex-with-alerts
```

## Notes

- The watcher reads: `$CODEX_HOME/log/codex-tui.log`
- Notifications are best-effort and never block Codex execution.
- If no desktop notification backend is available, a terminal alert fallback is used.
