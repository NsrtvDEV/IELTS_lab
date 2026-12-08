#!/usr/bin/env bash
# Выкатить BandUp на сервер (https://bandup.nsrtv.uz) с этого компьютера:
#
#   ./scripts/deploy_vps.sh
#
# Собирает сайт здесь (на сервере мало памяти), копирует код и сборку по SSH,
# ставит зависимости, применяет миграции и перезапускает сервисы.
# Первый запуск ещё и настраивает сервер (deploy/vps/setup.sh): база, .env, systemd, nginx, HTTPS.
set -euo pipefail

cd "$(dirname "$0")/.."
SERVER="${BANDUP_SERVER:-ubuntu@161.33.155.164}"
APP_DIR=/home/ubuntu/bandup

echo "1/4 Сборка сайта…"
(cd frontend && VITE_API_BASE_URL=/api/v1 VITE_ADMIN_URL=https://admin.bandup.nsrtv.uz/admin/ \
  npx vite build --logLevel error)

echo "2/4 Копирую код…"
rsync -az --delete \
  --exclude .git --exclude .env --exclude '.env.*' --exclude .venv --exclude media \
  --exclude frontend --exclude tests --exclude scripts --exclude '__pycache__' \
  --exclude .pytest_cache --exclude .ruff_cache --exclude admin_panel/staticfiles \
  ./ "$SERVER:$APP_DIR/"

echo "3/4 Настройка сервера…"
# shellcheck disable=SC2087
ssh "$SERVER" bash -s <<EOF
set -euo pipefail
export PATH="\$HOME/.local/bin:\$PATH"
cd $APP_DIR
[ -f /etc/systemd/system/bandup-api.service ] && [ -f .env ] || bash deploy/vps/setup.sh
uv sync --frozen --no-dev --quiet
.venv/bin/alembic upgrade head
.venv/bin/python admin_panel/manage.py migrate --noinput -v 0
.venv/bin/python admin_panel/manage.py collectstatic --noinput -v 0
rsync -a --delete admin_panel/staticfiles/ /var/www/bandup-admin-static/
EOF

echo "4/4 Сайт и перезапуск…"
rsync -az --delete frontend/dist/ "$SERVER:/var/www/bandup/"
ssh "$SERVER" 'sudo systemctl restart bandup-api bandup-admin && sleep 3 &&
  systemctl is-active bandup-api bandup-admin'

echo
echo "Готово: https://bandup.nsrtv.uz   админка: https://admin.bandup.nsrtv.uz/admin/"
