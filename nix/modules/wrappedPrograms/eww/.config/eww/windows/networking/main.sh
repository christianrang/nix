#!/usr/bin/env bash

# 1. Get active interface & Local IP
ACTIVE_IFACE=$(ip route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="dev") print $(i+1); exit}')
LOCAL_IP=$(ip -4 addr show "$ACTIVE_IFACE" 2>/dev/null | grep -oP '(?<=inet\s)\d+(\.\d+){3}' | head -n1)

# 2. Get Wi-Fi SSID and Signal (if using NetworkManager)
SSID=$(nmcli -t -f ACTIVE,SSID dev wifi 2>/dev/null | grep '^yes' | cut -d':' -f2)
SIGNAL=$(nmcli -t -f ACTIVE,SIGNAL dev wifi 2>/dev/null | grep '^yes' | cut -d':' -f2)

# Fallback for wired connections
if [ -z "$SSID" ]; then
    if [ -n "$ACTIVE_IFACE" ]; then
        SSID="Wired ($ACTIVE_IFACE)"
        SIGNAL="100"
    else
        SSID="Disconnected"
        SIGNAL="0"
    fi
fi

# 3. Check Gateway / Internet Latency (Ping)
PING_MS=$(ping -c 1 -W 1 1.1.1.1 2>/dev/null | grep 'time=' | awk -F'time=' '{print $2}' | awk '{print $1}')
if [ -z "$PING_MS" ]; then
    INTERNET="Offline"
    PING_MS="--"
else
    INTERNET="Online"
    PING_MS="${PING_MS} ms"
fi

# 4. Check DNS Resolution
if getent hosts google.com >/dev/null 2>&1; then
    DNS="OK"
else
    DNS="Failed"
fi

# 5. Get Public IP (with a short timeout so the script never hangs)
PUBLIC_IP=$(curl -s --max-time 2 https://ifconfig.me || echo "Unavailable")

TAILSCALE="false"

if tailscale status >/dev/null 2>&1; then
  TAILSCALE="true"
fi

# Output valid JSON
cat <<EOF
{
  "iface": "${ACTIVE_IFACE:-None}",
  "ssid": "$SSID",
  "signal": "${SIGNAL:-0}",
  "local_ip": "${LOCAL_IP:-N/A}",
  "public_ip": "$PUBLIC_IP",
  "internet": "$INTERNET",
  "ping": "$PING_MS",
  "dns": "$DNS",
  "tailscale": "$TAILSCALE"
}
EOF
