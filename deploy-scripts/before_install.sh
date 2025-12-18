#!/bin/bash
set -e

echo "[before_install] start"

# 패키지 매니저 감지
if command -v dnf >/dev/null 2>&1; then PM=dnf
elif command -v yum >/dev/null 2>&1; then PM=yum
elif command -v apt-get >/dev/null 2>&1; then PM=apt
else
  echo "No supported package manager found"; exit 1
fi

# 필수 패키지
if [ "$PM" = "apt" ]; then
  apt-get update -y
  apt-get install -y nginx curl
else
  $PM -y update || true
  $PM -y install nginx curl || true
fi

# Java 17
if ! command -v java >/dev/null 2>&1; then
  if [ "$PM" = "apt" ]; then
    apt-get install -y openjdk-17-jre-headless
  else
    $PM -y install java-17-amazon-corretto-headless || $PM -y install java-17-openjdk-headless
  fi
fi

# Node (프론트가 Next 서버로 돌 수도 있어서)
if ! command -v node >/dev/null 2>&1; then
  if [ "$PM" = "apt" ]; then
    apt-get install -y nodejs npm
  else
    # nodesource로 18 설치 시도 (실패해도 기본 repo로 한번 더)
    curl -fsSL https://rpm.nodesource.com/setup_18.x | bash - || true
    $PM -y install nodejs || true
  fi
fi

mkdir -p /opt/bookapp/backend /opt/bookapp/frontend
chown -R ec2-user:ec2-user /opt/bookapp || true

echo "[before_install] done"
