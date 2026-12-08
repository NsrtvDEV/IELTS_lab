#!/usr/bin/env bash
# Первичная настройка сервера для BandUp (Ubuntu с nginx, PostgreSQL и certbot).
# Запускается на сервере из /home/ubuntu/bandup — это делает scripts/deploy_vps.sh, если сервисов ещё нет.
# Повторный запуск безопасен: существующие база, .env и сертификат не трогаются.
set -euo pipefail

APP_DIR=/home/ubuntu/bandup
DOMAIN=bandup.nsrtv.uz
ADMIN_DOMAIN=admin.bandup.nsrtv.uz
cd "$APP_DIR"

rand() { python3 -c "import secrets; print(secrets.token_urlsafe(48))"; }

echo "== uv"
if ! command -v uv >/dev/null && [ ! -x "$HOME/.local/bin/uv" ]; then
  curl -LsSf https://astral.sh/uv/install.sh | sh
fi

echo "== база PostgreSQL и .env"
if [ ! -f .env ]; then
  DB_PASSWORD="$(rand)"
  if ! sudo -u postgres psql -Atc "select 1 from pg_roles where rolname='bandup'" | grep -q 1; then
    sudo -u postgres psql -c "create role bandup login password '$DB_PASSWORD'"
  else
    sudo -u postgres psql -c "alter role bandup password '$DB_PASSWORD'"
  fi
  sudo -u postgres psql -Atc "select 1 from pg_database where datname='bandup'" | grep -q 1 ||
    sudo -u postgres createdb -O bandup bandup

  umask 077
  cat > .env <<EOF
PROJECT_NAME=BandUp
DEBUG=0

DB_USER=bandup
DB_PASSWORD=$DB_PASSWORD
DB_HOST=127.0.0.1
DB_PORT=5432
DB_NAME=bandup

SECRET_KEY=$(rand)
ADMIN_SECRET_KEY=$(rand)

CORS_ORIGINS=["https://$DOMAIN"]
TRUSTED_PROXIES=["127.0.0.1"]
ADMIN_HOSTS=["$ADMIN_DOMAIN"]
ADMIN_CSRF_ORIGINS=["https://$ADMIN_DOMAIN"]
FRONTEND_URL=https://$DOMAIN

# письма о сбросе пароля; без SMTP_HOST не отправляются
SMTP_HOST=
SMTP_PORT=587
SMTP_USER=
SMTP_PASSWORD=
SMTP_FROM=BandUp <no-reply@nsrtv.uz>
SMTP_SSL=false
EOF
  echo "создан .env со случайными ключами"
fi

echo "== папки сайта"
sudo mkdir -p /var/www/bandup /var/www/bandup-admin-static
sudo chown ubuntu:ubuntu /var/www/bandup /var/www/bandup-admin-static
mkdir -p media

echo "== systemd"
sudo cp deploy/vps/bandup-api.service deploy/vps/bandup-admin.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable bandup-api bandup-admin

echo "== nginx"
sudo cp deploy/vps/bandup-headers.conf /etc/nginx/snippets/bandup-headers.conf
if [ ! -f /etc/nginx/sites-available/bandup ]; then
  sudo cp deploy/vps/nginx-bandup.conf /etc/nginx/sites-available/bandup
  sudo ln -sf /etc/nginx/sites-available/bandup /etc/nginx/sites-enabled/bandup
fi
sudo nginx -t
sudo systemctl reload nginx

echo "== HTTPS (certbot)"
if ! sudo test -d "/etc/letsencrypt/live/$DOMAIN"; then
  sudo certbot --nginx --non-interactive --redirect -d "$DOMAIN" -d "$ADMIN_DOMAIN"
fi
