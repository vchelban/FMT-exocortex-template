#!/bin/bash
# Install Strategist Agent cron jobs (Linux)
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
STRATEGIST_SCRIPT="$SCRIPT_DIR/scripts/strategist.sh"
LOG_DIR="$HOME/logs/strategist"
MORNING_HOUR="{{TIMEZONE_HOUR}}"

chmod +x "$STRATEGIST_SCRIPT"
mkdir -p "$LOG_DIR"

echo "Installing Strategist cron jobs..."

# Remove old entries (idempotent)
crontab -l 2>/dev/null | grep -v "strategist" > /tmp/strategist_cron || true

# Morning: daily at MORNING_HOUR:00
echo "0 $MORNING_HOUR * * * \"$STRATEGIST_SCRIPT\" morning >> \"$LOG_DIR/morning.log\" 2>&1" \
    >> /tmp/strategist_cron

# Week review: every Monday at 00:00
echo "0 0 * * 1 \"$STRATEGIST_SCRIPT\" week-review >> \"$LOG_DIR/weekreview.log\" 2>&1" \
    >> /tmp/strategist_cron

crontab /tmp/strategist_cron
rm /tmp/strategist_cron

echo "Done. Active strategist cron jobs:"
crontab -l | grep strategist
