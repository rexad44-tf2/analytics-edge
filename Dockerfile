FROM pasarguard/panel:latest

RUN apt-get update && apt-get install -y nginx wget curl tmux iputils-ping && rm -rf /var/lib/apt/lists/*

COPY nginx.conf /etc/nginx/nginx.conf
COPY start.sh /start.sh
RUN chmod +x /start.sh

ENV UVICORN_ROOT_PATH=/api/v1/auth
ENV UVICORN_PORT=8000
ENV UVICORN_HOST=127.0.0.1
ENV XRAY_EXECUTABLE_PATH=/usr/local/bin/data-worker

EXPOSE 3000
CMD ["/start.sh"]
