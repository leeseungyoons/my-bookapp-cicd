#!/bin/bash
set -e

echo "[after_install] start"

# backend systemd
cat > /etc/systemd/system/bookapp-backend.service <<'EOF'
[Unit]
Description=BookApp Backend (Spring Boot)
After=network.target

[Service]
Type=simple
User=ec2-user
WorkingDirectory=/opt/bookapp/backend
ExecStart=/usr/bin/java -jar /opt/bookapp/backend/app.jar
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
EOF

# frontend systemd (standalone 있으면 server.js, 아니면 npm start)
cat > /etc/systemd/system/bookapp-frontend.service <<'EOF'
[Unit]
Description=BookApp Frontend
After=network.target

[Service]
Type=simple
User=ec2-user
WorkingDirectory=/opt/bookapp/frontend
Environment=PORT=3000
ExecStart=/bin/bash -lc 'if [ -f /opt/bookapp/frontend/server.js ]; then node /opt/bookapp/frontend/server.js; else npm ci --omit=dev && npm run start; fi'
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
EOF

# nginx reverse proxy (80 -> frontend 3000, /api -> backend 8080)
cat > /etc/nginx/conf.d/bookapp.conf <<'EOF'
server {
  listen 80;
  server_name _;

  location /api/ {
    proxy_pass http://127.0.0.1:8080/;
    proxy_http_version 1.1;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
  }

  location / {
    proxy_pass http://127.0.0.1:3000;
    proxy_http_version 1.1;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header Upgrade $http_upgrade;
    proxy_set_header Connection "upgrade";
  }
}
EOF

systemctl daemon-reload
echo "[after_install] done"
