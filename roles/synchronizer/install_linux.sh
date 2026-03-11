#!/bin/bash
# Synchronizer: установка cron-заданий центрального диспетчера (Linux)
# 10 точек запуска в сутки (совпадают с launchd-расписанием)
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SCHEDULER_SCRIPT="$SCRIPT_DIR/scripts/scheduler.sh"
LOG_DIR="$HOME/logs/synchronizer"
MORNING_HOUR="{{TIMEZONE_HOUR}}"

chmod +x "$SCHEDULER_SCRIPT"
mkdir -p "$LOG_DIR"
mkdir -p "$HOME/.local/state/exocortex"

echo "Installing Synchronizer cron jobs..."

# Remove old entries (idempotent)
crontab -l 2>/dev/null | grep -v "exocortex.scheduler\|synchronizer" > /tmp/synchronizer_cron || true

LOG="$LOG_DIR/scheduler.log"

# 10 dispatch points matching launchd schedule:
# 00:00 — week-review (Mon) + code-scan
echo "0 0  * * * \"$SCHEDULER_SCRIPT\" dispatch >> \"$LOG\" 2>&1" >> /tmp/synchronizer_cron
# 03:00 — extractor inbox-check
echo "0 3  * * * \"$SCHEDULER_SCRIPT\" dispatch >> \"$LOG\" 2>&1" >> /tmp/synchronizer_cron
# MORNING_HOUR — strategist morning
echo "0 $MORNING_HOUR * * * \"$SCHEDULER_SCRIPT\" dispatch >> \"$LOG\" 2>&1" >> /tmp/synchronizer_cron
# 06:00 — extractor + daily-report
echo "0 6  * * * \"$SCHEDULER_SCRIPT\" dispatch >> \"$LOG\" 2>&1" >> /tmp/synchronizer_cron
# 09:00 — extractor
echo "0 9  * * * \"$SCHEDULER_SCRIPT\" dispatch >> \"$LOG\" 2>&1" >> /tmp/synchronizer_cron
# 12:00 — extractor
echo "0 12 * * * \"$SCHEDULER_SCRIPT\" dispatch >> \"$LOG\" 2>&1" >> /tmp/synchronizer_cron
# 15:00 — extractor
echo "0 15 * * * \"$SCHEDULER_SCRIPT\" dispatch >> \"$LOG\" 2>&1" >> /tmp/synchronizer_cron
# 18:00 — extractor
echo "0 18 * * * \"$SCHEDULER_SCRIPT\" dispatch >> \"$LOG\" 2>&1" >> /tmp/synchronizer_cron
# 21:00 — extractor
echo "0 21 * * * \"$SCHEDULER_SCRIPT\" dispatch >> \"$LOG\" 2>&1" >> /tmp/synchronizer_cron
# 23:00 — strategist note-review
echo "0 23 * * * \"$SCHEDULER_SCRIPT\" dispatch >> \"$LOG\" 2>&1" >> /tmp/synchronizer_cron

crontab /tmp/synchronizer_cron
rm /tmp/synchronizer_cron

echo "  ✓ Installed: 10 dispatch points per day"
echo "  ✓ State: ~/.local/state/exocortex/"
echo "  ✓ Logs: $LOG_DIR/"
echo ""
echo "Verify: crontab -l | grep scheduler"
echo "Status: bash $SCHEDULER_SCRIPT status"
echo "Uninstall: crontab -l | grep -v 'exocortex.scheduler\|synchronizer' | crontab -"
