#!/bin/bash
set -e
echo "[application_start] start"
systemctl enable --now nginx
systemctl restart bookapp-backend
systemctl restart bookapp-frontend
systemctl restart nginx
echo "[application_start] done"
