#!/bin/bash
# Strategist Agent installer — detects platform and delegates to the right script
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

if [[ "$OSTYPE" == "darwin"* ]]; then
    bash "$SCRIPT_DIR/install.sh"
elif [ -n "$WSL_DISTRO_NAME" ] || grep -qiE "microsoft|wsl" /proc/version 2>/dev/null; then
    bash "$SCRIPT_DIR/install_wsl.sh"
elif [[ "$OSTYPE" == "linux"* ]]; then
    bash "$SCRIPT_DIR/install_linux.sh"
else
    echo "WARNING: Unknown platform. Scheduler not installed."
    echo "  Run manually: install.sh (macOS), install_linux.sh, or install_wsl.sh"
    exit 1
fi
