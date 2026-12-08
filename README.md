IELTS Learning Platform 🎓

A modern platform for IELTS preparation, practice, and progress tracking.

This project built in fastapi+Django

## Деплой на VPS (bandup.nsrtv.uz)

Сайт и API работают на `https://bandup.nsrtv.uz`, Django-админка — на `https://admin.bandup.nsrtv.uz`.
HTTPS-сертификаты Caddy получает сам.

1. **DNS** (панель ahost.uz → домен nsrtv.uz → DNS-записи): две A-записи на IP сервера:
   `bandup` → `<IP>` и `admin.bandup` → `<IP>`.
2. **Сервер** (Ubuntu): установить Docker — `curl -fsSL https://get.docker.com | sh`. Открыть порты 80 и 443.
3. **Код и настройки:**
   ```bash
   git clone <репозиторий> bandup && cd bandup
   cp .env.production.example .env   # заполнить DB_PASSWORD, SECRET_KEY, ADMIN_SECRET_KEY, SMTP_*
   docker compose up -d --build
   ```
4. **Администратор админки:** `docker compose exec admin python admin_panel/manage.py createsuperuser`

Обновление: `git pull && docker compose up -d --build`.
Логи: `docker compose logs -f api`. Резервная копия БД:
`docker compose exec db pg_dump -U bandup bandup > backup.sql`.
