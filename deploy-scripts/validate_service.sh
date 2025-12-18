#!/bin/bash
set -e
echo "[validate_service] start"
systemctl --no-pager status bookapp-backend | head -n 20
systemctl --no-pager status bookapp-frontend | head -n 20
curl -I http://127.0.0.1/ | head -n 5 || true
echo "[validate_service] done"
