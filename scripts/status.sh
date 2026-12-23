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
KONTEYNERLAR=(proxy-manager website application admin-demo)

echo "docker compose ps:"
docker compose ps -a
echo

echo "Har bir konteyner holati:"
for c in "${KONTEYNERLAR[@]}"; do
  holat="$(docker inspect -f '{{.State.Status}}' "$c" 2>/dev/null || true)"
  if [ -z "$holat" ]; then
    printf '  %-15s %s\n' "$c" "mavjud emas"
  else
    salomat="$(docker inspect -f '{{if .State.Health}}{{.State.Health.Status}}{{else}}-{{end}}' "$c" 2>/dev/null || echo -)"
    printf '  %-15s holat: %s, salomatlik: %s\n' "$c" "$holat" "$salomat"
  fi
done
echo

# Admin panelga localhost HTTP tekshiruvi
if command -v curl >/dev/null 2>&1; then
  kod="$(curl -s -o /dev/null -m 5 -w '%{http_code}' "$ADMIN_URL" || true)"
  if [ -n "$kod" ] && [ "$kod" != "000" ]; then
    echo "Admin panel (${ADMIN_URL}): javob beryapti (HTTP ${kod})"
  else
    echo "Admin panel (${ADMIN_URL}): javob bermayapti"
  fi
else
  echo "curl topilmadi, admin panel HTTP tekshiruvi o'tkazib yuborildi."
fi
