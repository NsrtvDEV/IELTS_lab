# Образ бэкенда: FastAPI (сервис api) и Django-админка (сервис admin) — один образ, разные команды.
FROM python:3.13-slim

COPY --from=ghcr.io/astral-sh/uv:0.9.5 /uv /usr/local/bin/uv

ENV UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    UV_PROJECT_ENVIRONMENT=/opt/venv \
    PATH="/opt/venv/bin:$PATH" \
    PYTHONUNBUFFERED=1

WORKDIR /app

# сначала только зависимости — при правке кода этот слой берётся из кэша
COPY pyproject.toml uv.lock ./
RUN uv sync --frozen --no-dev --no-install-project

COPY alembic.ini ./
COPY alembic ./alembic
COPY app ./app
COPY admin_panel ./admin_panel

# MEDIA_ROOT=media считается от /app — сюда подключается том с загруженными файлами
RUN mkdir -p media
