#!/usr/bin/env bash
set -euo pipefail

# Loyiha ildiz papkasiga o'tish (skript istalgan joydan ishlashi uchun)
cd "$(dirname "${BASH_SOURCE[0]}")/.."

xato() { echo "XATO: $*" >&2; exit 1; }

# Docker va Compose mavjudligini tekshirish
command -v docker >/dev/null 2>&1 \
  || xato "Docker o'rnatilmagan yoki PATH da topilmadi. Docker Desktop'ni o'rnating."
docker compose version >/dev/null 2>&1 \
  || xato "\"docker compose\" (Compose v2) topilmadi. Docker Desktop'ni yangilang."
docker info >/dev/null 2>&1 \
  || xato "Docker daemon ishlamayapti. Docker Desktop'ni ishga tushiring va qayta urinib ko'ring."
[ -f docker-compose.yml ] \
  || xato "docker-compose.yml topilmadi: $(pwd)"

ADMIN_URL="http://127.0.0.1:81"

echo "Compose sozlamalari tekshirilmoqda..."
docker compose config -q || xato "docker-compose.yml noto'g'ri. Yuqoridagi xatolarni tuzating."

echo "Konteynerlar ishga tushirilmoqda..."
docker compose up -d

echo
echo "Konteynerlar holati:"
docker compose ps
echo
echo "Admin panel: ${ADMIN_URL}"
echo "Tayyor."
