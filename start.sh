#!/bin/bash

echo "Booting Core Services..."

# ۱. اجرای پنل با نام جعلی در پس‌زمینه
/usr/local/bin/telemetry-service run &
sleep 5

# ۲. اجرای Nginx در پس‌زمینه
nginx -g "daemon off;" &
sleep 2

# ۳. دانلود کلادفلر با اسم جعلی (telemetry-agent)
echo "Downloading Telemetry Agent..."
wget -q https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64 -O /usr/local/bin/telemetry-agent
chmod +x /usr/local/bin/telemetry-agent

# ۴. اسکریپت ضدخواب (هر ۳۰ ثانیه یه درخواست کوچیک می‌فرسته)
tmux new -d -s keepalive "while true; do curl -s -o /dev/null http://127.0.0.1:3000; sleep 30; done"

# ۵. اجرای تانل کلادفلر در پس‌زمینه
echo "Starting Secure Tunnel..."
tmux new -d -s tunnel-worker "/usr/local/bin/telemetry-agent tunnel --url http://127.0.0.1:3000 --protocol http2 > /tmp/tunnel.log 2>&1"

# ۶. استخراج لینک نهایی
sleep 10
TUNNEL_URL=$(grep -o 'https://.*\.trycloudflare\.com' /tmp/tunnel.log | head -n 1)

echo "=================================================="
echo "✅ SYSTEM DEPLOYED SUCCESSFULLY!"
echo "🌐 YOUR PANEL URL IS:"
echo "${TUNNEL_URL}/api/v1/auth/"
echo "=================================================="

tail -f /tmp/tunnel.log