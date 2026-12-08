# Сайт: собираем фронтенд и кладём его в Caddy. Caddy сам получает HTTPS-сертификаты (Let's Encrypt).
FROM node:22-slim AS build
WORKDIR /frontend
COPY frontend/package.json frontend/package-lock.json ./
# в образе node задано NODE_ENV=production — сборщику (vite) нужны dev-зависимости
RUN npm ci --include=dev
COPY frontend ./
# API на том же домене, что и сайт: https://<домен>/api/v1
ARG VITE_ADMIN_URL
ARG VITE_TELEGRAM_URL=
ENV VITE_API_BASE_URL=/api/v1 \
    VITE_ADMIN_URL=$VITE_ADMIN_URL \
    VITE_TELEGRAM_URL=$VITE_TELEGRAM_URL
RUN npx vite build

FROM caddy:2.10-alpine
COPY deploy/Caddyfile /etc/caddy/Caddyfile
COPY --from=build /frontend/dist /srv/site
