# codex-approval-watcher

Lightweight shell scripts that add approval notifications to the Codex CLI workflow.

When Codex requests sandbox escalation approval, the watcher monitors the Codex log and triggers a desktop notification (or fallback alert) so you do not miss it.

## Files

- `codex-approval-watcher.sh`: Watches the Codex TUI log for approval-request events and sends notifications.
- `codex-with-alerts`: Launcher wrapper. Starts the watcher in the background, runs the real `codex`, and stops the watcher when Codex exits.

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

3. Put them on your `PATH`.

If you want to keep typing `codex`, point `codex` at the launcher wrapper, not at the watcher script.

Method A: replace `codex` with the launcher wrapper

```bash
mkdir -p ~/.local/bin
ln -sf "$(pwd)/codex-with-alerts" ~/.local/bin/codex
ln -sf "$(pwd)/codex-approval-watcher.sh" ~/.local/bin/codex-approval-watcher.sh
```

Method B: keep the launcher under its own name

```bash
ln -sf "$(pwd)/codex-with-alerts" ~/.local/bin/codex-with-alerts
ln -sf "$(pwd)/codex-approval-watcher.sh" ~/.local/bin/codex-approval-watcher.sh
```

4. Run Codex through wrapper:

```bash
codex
```

Or, if you used Method B:

```bash
codex-with-alerts
```

## Configuration

- `CODEX_HOME`: Override Codex home directory. Default: `~/.codex`
- `CODEX_APPROVAL_NOTIFY_COOLDOWN_SEC`: Notification cooldown in seconds. Default: `3`
- `CODEX_REAL_BIN`: Absolute path to the real Codex executable if the launcher is shadowing it on `PATH`

Examples:

```bash
CODEX_APPROVAL_NOTIFY_COOLDOWN_SEC=1 codex
CODEX_HOME="$HOME/.codex" codex
CODEX_REAL_BIN=/opt/homebrew/bin/codex codex
```

## Notes

- The watcher reads: `$CODEX_HOME/log/codex-tui.log`
- Notifications are best-effort and never block Codex execution.
- If no desktop notification backend is available, a terminal alert fallback is used.
- Do not point `codex` at `codex-approval-watcher.sh`; that script is only the background watcher and does not launch the CLI.
