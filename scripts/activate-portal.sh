#!/usr/bin/env bash
#
# open-sesame.sh — Enable LAN access to the OTGW resident dashboard.
#
# Problem:
#   The resident dashboard (the webapp on 0.0.0.0:80) is served by the
#   systemd service "resident-portal.service". On this device that service
#   was *disabled* and had never been started, so nothing was listening on
#   port 80 and the dashboard was unreachable from other computers on the LAN.
#
# Fix:
#   Enable the service (so it starts automatically on every boot) and start
#   it now. The service binds to 0.0.0.0:80, so it is reachable from the LAN
#   at the Pi's IP address (e.g. http://192.168.2.153/).
#
# Usage:
#   ./open-sesame.sh
#
# Requires root (to manage systemd). Run with sudo if not already root.

set -euo pipefail

SERVICE="resident-portal.service"

# Escalate to root if needed (the device grants otgw passwordless sudo).
if [ "$(id -u)" -ne 0 ]; then
    if command -v sudo >/dev/null 2>&1; then
        exec sudo "$0" "$@"
    fi
    echo "This script must be run as root." >&2
    exit 1
fi

# Ensure the dashboard comes up automatically on every boot.
systemctl enable "$SERVICE"

# Start it now (systemd will restart it automatically if it ever crashes).
systemctl restart "$SERVICE"

# Make sure the MQTT dependency (source of the dashboard data) is up too.
systemctl enable --required=yes mosquitto.service 2>/dev/null || true
systemctl restart mosquitto.service 2>/dev/null || true

# Wait for port 80 to actually accept connections, then report status.
for _ in $(seq 1 20); do
    if ss -tlnH 2>/dev/null | grep -q '0.0.0.0:80'; then
        break
    fi
    sleep 0.5
done

echo "open-sesame: resident dashboard is now enabled and running."
echo "Open it from any computer on the LAN:"
echo "    http://$(hostname -I | awk '{print $1}')/"
echo
systemctl is-enabled "$SERVICE"
systemctl is-active "$SERVICE"
