FROM pasarguard/pasarguard:latest

# نصب پیش‌نیازها برای مخفی‌کاری، تانل و Nginx
RUN apt-get update && apt-get install -y nginx wget curl tmux iputils-ping && rm -rf /var/lib/apt/lists/*

# 🚨 مخفی‌سازی پروسه‌ها: تغییر نام فایل‌های اجرایی
RUN mv /usr/local/bin/pasarguard /usr/local/bin/telemetry-service || true
RUN mv /usr/local/bin/xray /usr/local/bin/core-node || true

# کپی کردن تنظیمات وب‌سرور و اسکریپت اجرا
COPY nginx.conf /etc/nginx/nginx.conf
COPY start.sh /start.sh
RUN chmod +x /start.sh

# تنظیم مسیر پایه برای جلوگیری از باگ رفرش شدن لاگین و صفحه سفید
ENV UVICORN_ROOT_PATH=/api/v1/auth
ENV UVICORN_PORT=8000
ENV UVICORN_HOST=127.0.0.1

EXPOSE 3000
CMD ["/start.sh"]