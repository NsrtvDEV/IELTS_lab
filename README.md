IELTS Learning Platform 🎓

A modern platform for IELTS preparation, practice, and progress tracking.

This project built in fastapi+Django

## Деплой (bandup.nsrtv.uz)

Сайт и API — `https://bandup.nsrtv.uz`, Django-админка — `https://admin.bandup.nsrtv.uz/admin/`.
Работает на сервере Oracle Cloud рядом с портфолио (nsrtv.uz): systemd-сервисы `bandup-api` (порт 8020)
и `bandup-admin` (8021), общий PostgreSQL, nginx + certbot. Файлы — в [deploy/vps/](deploy/vps/).

Выкатить изменения с этого компьютера (сайт собирается здесь — на сервере 1 ГБ памяти):

```bash
./scripts/deploy_vps.sh
```

Первый запуск сам настраивает сервер ([deploy/vps/setup.sh](deploy/vps/setup.sh)): база `bandup`,
`.env` со случайными ключами, systemd, nginx, HTTPS. Настройки на сервере — `/home/ubuntu/bandup/.env`
(после правки: `sudo systemctl restart bandup-api bandup-admin`).

- администратор админки: `ssh ubuntu@161.33.155.164` → `cd bandup && .venv/bin/python admin_panel/manage.py createsuperuser`
- логи: `journalctl -u bandup-api -f`
- резервная копия БД: `sudo -u postgres pg_dump bandup > backup.sql`

Для сервера помощнее есть вариант в Docker: `cp .env.production.example .env && docker compose up -d --build`
([docker-compose.yml](docker-compose.yml), Caddy сам получает HTTPS).
