FROM pasarguard/panel:latest

# نصب پیش‌نیازها
RUN apt-get update && apt-get install -y nginx wget curl tmux iputils-ping && rm -rf /var/lib/apt/lists/*

# کپی کردن تنظیمات
COPY nginx.conf /etc/nginx/nginx.conf
COPY start.sh /start.sh
RUN chmod +x /start.sh

# تنظیم مسیر پایه
ENV UVICORN_ROOT_PATH=/api/v1/auth
ENV UVICORN_PORT=8000
ENV UVICORN_HOST=127.0.0.1

EXPOSE 3000
CMD ["/start.sh"]
