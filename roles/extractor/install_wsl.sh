#!/bin/bash
# Extractor: установка Windows Scheduled Task (WSL)
# Falls back to cron if powershell.exe is unavailable.
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
EXTRACTOR_SCRIPT="$SCRIPT_DIR/scripts/extractor.sh"
LOG_DIR="$HOME/logs/extractor"

chmod +x "$EXTRACTOR_SCRIPT"
mkdir -p "$LOG_DIR"

if ! command -v powershell.exe >/dev/null 2>&1; then
    echo "WARNING: powershell.exe not found. Falling back to Linux cron."
    bash "$SCRIPT_DIR/install_linux.sh"
    exit 0
fi

echo "Installing Extractor Windows Scheduled Task (via PowerShell)..."

powershell.exe -NoProfile -NonInteractive -Command "
\$ErrorActionPreference = 'Stop'

# Inbox-check — every 3 hours (8 times a day: 0,3,6,9,12,15,18,21)
\$hours = @(0, 3, 6, 9, 12, 15, 18, 21)
\$triggers = \$hours | ForEach-Object {
    New-ScheduledTaskTrigger -Daily -At \"\$_:00\"
}

\$action = New-ScheduledTaskAction \`
    -Execute 'wsl.exe' \`
    -Argument 'bash \"${EXTRACTOR_SCRIPT}\" >> \"${LOG_DIR}/inbox-check.log\" 2>&1'

Register-ScheduledTask \`
    -TaskName 'Extractor.InboxCheck' \`
    -TaskPath '\Extractor' \`
    -Action \$action \`
    -Trigger \$triggers \`
    -RunLevel Highest \`
    -Force | Out-Null

Write-Host '  Registered: Extractor.InboxCheck (every 3 hours)'
Write-Host 'Done. View tasks in Task Scheduler under \\Extractor\\'
"
