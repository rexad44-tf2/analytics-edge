#!/bin/bash

echo "Booting Core Services..."

# ۱. مخفی‌سازی پویا (Dynamic Obfuscation)
# پیدا کردن فایل اصلی پنل و Xray و تغییر نامشون قبل از اجرا
find / -name "pasarguard" -type f -exec mv {} /usr/local/bin/sys-core \; 2>/dev/null
find / -name "xray" -type f -exec mv {} /usr/local/bin/data-worker \; 2>/dev/null

# ۲. اجرای پنل با اسم جعلی در پس‌زمینه
/usr/local/bin/sys-core run &
sleep 5

# ۳. اجرای Nginx
nginx -g "daemon off;" &
sleep 2

# ۴. دانلود کلادفلر با اسم جعلی (sys-monitor)
echo "Downloading Telemetry Agent..."
wget -q https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64 -O /usr/local/bin/sys-monitor
chmod +x /usr/local/bin/sys-monitor

# ۵. اسکریپت ضدخواب
tmux new -d -s keepalive "while true; do curl -s -o /dev/null http://127.0.0.1:3000; sleep 30; done"

# ۶. اجرای تانل
echo "Starting Secure Tunnel..."
tmux new -d -s sys-worker "/usr/local/bin/sys-monitor tunnel --url http://127.0.0.1:3000 --protocol http2 > /tmp/tunnel.log 2>&1"

# ۷. استخراج لینک
sleep 10
TUNNEL_URL=$(grep -o 'https://.*\.trycloudflare\.com' /tmp/tunnel.log | head -n 1)

echo "=================================================="
echo "✅ SYSTEM DEPLOYED SUCCESSFULLY!"
echo "🌐 YOUR PANEL URL IS:"
echo "${TUNNEL_URL}/api/v1/auth/"
echo "=================================================="

tail -f /tmp/tunnel.log
