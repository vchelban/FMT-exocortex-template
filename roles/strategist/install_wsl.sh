#!/bin/bash
# Install Strategist Agent as Windows Scheduled Tasks (WSL)
# Falls back to cron if powershell.exe is unavailable.
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
STRATEGIST_SCRIPT="$SCRIPT_DIR/scripts/strategist.sh"
LOG_DIR="$HOME/logs/strategist"
MORNING_HOUR="{{TIMEZONE_HOUR}}"

chmod +x "$STRATEGIST_SCRIPT"
mkdir -p "$LOG_DIR"

if ! command -v powershell.exe >/dev/null 2>&1; then
    echo "WARNING: powershell.exe not found. Falling back to Linux cron."
    bash "$SCRIPT_DIR/install_linux.sh"
    exit 0
fi

echo "Installing Strategist Windows Scheduled Tasks (via PowerShell)..."

powershell.exe -NoProfile -NonInteractive -Command "
\$ErrorActionPreference = 'Stop'

# Morning — daily at ${MORNING_HOUR}:00
\$morningAction = New-ScheduledTaskAction \`
    -Execute 'wsl.exe' \`
    -Argument 'bash \"${STRATEGIST_SCRIPT}\" morning >> \"${LOG_DIR}/morning.log\" 2>&1'

\$morningTrigger = New-ScheduledTaskTrigger -Daily -At '${MORNING_HOUR}:00'

Register-ScheduledTask \`
    -TaskName 'Strategist.Morning' \`
    -TaskPath '\Strategist' \`
    -Action \$morningAction \`
    -Trigger \$morningTrigger \`
    -RunLevel Highest \`
    -Force | Out-Null

Write-Host '  Registered: Strategist.Morning (daily at ${MORNING_HOUR}:00)'

# Week review — every Monday at 00:00
\$reviewAction = New-ScheduledTaskAction \`
    -Execute 'wsl.exe' \`
    -Argument 'bash \"${STRATEGIST_SCRIPT}\" week-review >> \"${LOG_DIR}/weekreview.log\" 2>&1'

\$reviewTrigger = New-ScheduledTaskTrigger -Weekly -DaysOfWeek Monday -At '00:00'

Register-ScheduledTask \`
    -TaskName 'Strategist.WeekReview' \`
    -TaskPath '\Strategist' \`
    -Action \$reviewAction \`
    -Trigger \$reviewTrigger \`
    -RunLevel Highest \`
    -Force | Out-Null

Write-Host '  Registered: Strategist.WeekReview (every Monday 00:00)'
Write-Host 'Done. View tasks in Task Scheduler under \\Strategist\\'
"
