#!/bin/sh
# 오라클 서버에서 한 번 돌린다: apis-relay.projects.ai.kr의 nginx 사이트를 만들고 Let's Encrypt 인증서를 붙인다.
# 먼저 DNS에 A 레코드(apis-relay.projects.ai.kr → 이 서버의 IP)가 있어야 한다.
#   scp relay/setup-https.sh Oracle-Server: && ssh Oracle-Server 'sh setup-https.sh'
set -e
DOMAIN=${1:-apis-relay.projects.ai.kr}
SITE=/etc/nginx/sites-available/$DOMAIN
sudo tee "$SITE" > /dev/null <<CONF
# Apis 릴레이: /ws 웹소켓과 /health를 127.0.0.1:7781(apis-relay.service)로 넘긴다
server {
    listen 80;
    listen [::]:80;
    server_name $DOMAIN;

    location /ws {
        proxy_pass http://127.0.0.1:7781;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host \$host;
        proxy_read_timeout 3600s;
        proxy_send_timeout 3600s;
    }

    location /health {
        proxy_pass http://127.0.0.1:7781;
    }

    location / {
        return 404;
    }
}
CONF
sudo ln -sf "$SITE" /etc/nginx/sites-enabled/$DOMAIN
sudo nginx -t
sudo systemctl reload nginx
sudo certbot --nginx -d "$DOMAIN" --non-interactive --redirect
# 서버는 자기 공인 주소로 돌아오지 못하므로(헤어핀) 이 서버의 nginx에 직접 묻는다
curl -fsS --max-time 10 --resolve "$DOMAIN:443:127.0.0.1" "https://$DOMAIN/health" && echo " ← https ok"
