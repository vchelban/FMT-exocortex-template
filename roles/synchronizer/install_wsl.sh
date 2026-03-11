#!/bin/bash
# Synchronizer: установка Windows Scheduled Tasks (WSL)
# Falls back to cron if powershell.exe is unavailable.
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SCHEDULER_SCRIPT="$SCRIPT_DIR/scripts/scheduler.sh"
LOG_DIR="$HOME/logs/synchronizer"
MORNING_HOUR="{{TIMEZONE_HOUR}}"

chmod +x "$SCHEDULER_SCRIPT"
mkdir -p "$LOG_DIR"
mkdir -p "$HOME/.local/state/exocortex"

if ! command -v powershell.exe >/dev/null 2>&1; then
    echo "WARNING: powershell.exe not found. Falling back to Linux cron."
    bash "$SCRIPT_DIR/install_linux.sh"
    exit 0
fi

echo "Installing Synchronizer Windows Scheduled Tasks (via PowerShell)..."

powershell.exe -NoProfile -NonInteractive -Command "
\$ErrorActionPreference = 'Stop'

# 10 dispatch points matching launchd schedule
# MORNING_HOUR is substituted at install time
\$hours = @(0, 3, ${MORNING_HOUR}, 6, 9, 12, 15, 18, 21, 23) | Select-Object -Unique | Sort-Object

\$triggers = \$hours | ForEach-Object {
    New-ScheduledTaskTrigger -Daily -At \"\$_:00\"
}

\$action = New-ScheduledTaskAction \`
    -Execute 'wsl.exe' \`
    -Argument 'bash \"${SCHEDULER_SCRIPT}\" dispatch >> \"${LOG_DIR}/scheduler.log\" 2>&1'

Register-ScheduledTask \`
    -TaskName 'Synchronizer.Dispatch' \`
    -TaskPath '\Exocortex' \`
    -Action \$action \`
    -Trigger \$triggers \`
    -RunLevel Highest \`
    -Force | Out-Null

Write-Host '  Registered: Synchronizer.Dispatch (10 dispatch points per day)'
Write-Host 'Done. View tasks in Task Scheduler under \\Exocortex\\'
"
