#!/bin/bash
# Install the auto-rebuild hook system-wide. Run with: sudo ./install.sh
set -euo pipefail
cd "$(dirname "$0")"
install -Dm755 better-blur-rebuild          /usr/local/bin/better-blur-rebuild
install -Dm644 better-blur-rebuild.service  /etc/systemd/system/better-blur-rebuild.service
install -Dm644 95-better-blur-rebuild.hook  /etc/pacman.d/hooks/95-better-blur-rebuild.hook
systemctl daemon-reload
echo "Installed. Run 'sudo systemctl start better-blur-rebuild' to rebuild now."
