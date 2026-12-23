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

# Git Bash (MSYS) yo'l konvertatsiyasidan himoya
export MSYS_NO_PATHCONV=1
export MSYS2_ARG_CONV_EXCL='*'

KONTEYNER="proxy-manager"
BACKUP_DIR="$PWD/backups"
SANA="$(date +%Y%m%d-%H%M%S)"
FAYL="npm-backup-${SANA}.tar.gz"
YOL="${BACKUP_DIR}/${FAYL}"

mkdir -p "$BACKUP_DIR"

# Volumelar mavjudligini tekshirish
for v in npm_data npm_letsencrypt; do
  docker volume inspect "$v" >/dev/null 2>&1 \
    || xato "Volume topilmadi: ${v}. Avval ./scripts/start.sh bilan ishga tushiring."
done

# Konteyner avval ishlab turganmi?
ishlagan="$(docker inspect -f '{{.State.Running}}' "$KONTEYNER" 2>/dev/null || echo false)"
TOXTATILDI=0

# Xato bo'lsa ham (yoki to'xtatilsa) konteynerni albatta qayta ishga tushirish
tozala() {
  kod=$?
  trap - EXIT
  if [ "$TOXTATILDI" = "1" ]; then
    echo "${KONTEYNER} qayta ishga tushirilmoqda..."
    docker start "$KONTEYNER" >/dev/null \
      || echo "OGOHLANTIRISH: ${KONTEYNER} ni qayta ishga tushirib bo'lmadi. ./scripts/start.sh ni ishga tushiring." >&2
  fi
  # Xato bo'lsa chala qolgan zaxira faylini o'chirish
  if [ "$kod" -ne 0 ] && [ -f "$YOL" ]; then
    rm -f "$YOL"
  fi
  exit "$kod"
}
trap tozala EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

if [ "$ishlagan" = "true" ]; then
  echo "Izchil zaxira uchun ${KONTEYNER} vaqtincha to'xtatilmoqda..."
  TOXTATILDI=1
  docker stop "$KONTEYNER" >/dev/null
else
  echo "${KONTEYNER} ishlamayapti, unga tegilmaydi."
fi

echo "Zaxira olinmoqda: ${FAYL}"
docker run --rm \
  -v npm_data:/data:ro \
  -v npm_letsencrypt:/letsencrypt:ro \
  -v "${BACKUP_DIR}":/backup \
  alpine tar czf "/backup/${FAYL}" -C / data letsencrypt

# Maxfiy ma'lumotlar bo'lgani uchun ruxsatni 600 qilish (Windows'da ishlamasligi mumkin)
chmod 600 "$YOL" 2>/dev/null \
  || echo "Eslatma: fayl ruxsatlarini 600 qilib bo'lmadi (Windows fayl tizimi bo'lishi mumkin)."

# Natija
hajm="$(du -h "$YOL" | cut -f1)"
echo
echo "Zaxira tayyor:"
echo "  Fayl:  ${YOL}"
echo "  Hajmi: ${hajm}"
# Konteyner qayta ishga tushirilishi trap (tozala) orqali bajariladi
