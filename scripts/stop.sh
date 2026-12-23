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

echo "Konteynerlar va tarmoq to'xtatilmoqda (docker compose down)..."
# DIQQAT: "-v" ISHLATILMAYDI, shuning uchun volumelar (npm_data, npm_letsencrypt) o'chmaydi.
docker compose down

echo
echo "To'xtatildi. Ma'lumotlar saqlandi: volumelar (npm_data, npm_letsencrypt) o'chirilmadi."
