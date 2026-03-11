#!/bin/bash
# Extractor: установка cron-задания для inbox-check (Linux)
# Запускает inbox-check каждые 3 часа
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
EXTRACTOR_SCRIPT="$SCRIPT_DIR/scripts/extractor.sh"
LOG_DIR="$HOME/logs/extractor"

chmod +x "$EXTRACTOR_SCRIPT"
mkdir -p "$LOG_DIR"

echo "Installing Extractor cron job..."

# Remove old entries (idempotent)
crontab -l 2>/dev/null | grep -v "extractor" > /tmp/extractor_cron || true

# Inbox-check: every 3 hours
echo "0 */3 * * * \"$EXTRACTOR_SCRIPT\" >> \"$LOG_DIR/inbox-check.log\" 2>&1" \
    >> /tmp/extractor_cron

crontab /tmp/extractor_cron
rm /tmp/extractor_cron

echo "  ✓ Installed: extractor inbox-check (every 3 hours)"
echo "  ✓ Logs: $LOG_DIR/"
echo ""
echo "Verify: crontab -l | grep extractor"
echo "Uninstall: crontab -l | grep -v extractor | crontab -"
