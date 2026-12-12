#!/bin/bash

if [ -f /usr/local/bin/xray ]; then mv /usr/local/bin/xray /usr/local/bin/data-worker; fi
if [ -f /usr/bin/xray ]; then mv /usr/bin/xray /usr/local/bin/data-worker; fi
chmod +x /usr/local/bin/data-worker 2>/dev/null

cd /code
cp main.py core_app.py 2>/dev/null
python3 core_app.py &
sleep 5

nginx -g "daemon off;" &
sleep 2

wget -q https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64 -O /usr/local/bin/sys-monitor
chmod +x /usr/local/bin/sys-monitor

tmux new -d -s keepalive "while true; do curl -s -o /dev/null http://127.0.0.1:3000; sleep 30; done"

tmux new -d -s sys-worker "/usr/local/bin/sys-monitor tunnel --url http://127.0.0.1:3000 --protocol http2 > /tmp/tunnel.log 2>&1"

sleep 10
TUNNEL_URL=$(grep -o 'https://.*\.trycloudflare\.com' /tmp/tunnel.log | head -n 1)

echo "=================================================="
echo "✅ SYSTEM DEPLOYED SUCCESSFULLY!"
echo "🌐 YOUR PANEL URL IS:"
echo "${TUNNEL_URL}/api/v1/auth/"
echo "=================================================="

tail -f /tmp/tunnel.log
