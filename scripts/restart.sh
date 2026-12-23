#!/usr/bin/env bash
set -euo pipefail

# Loyiha ildiz papkasiga o'tish (skript istalgan joydan ishlashi uchun)
SKRIPTLAR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SKRIPTLAR/.."

# To'xtatib, qayta ishga tushirish (volumelar saqlanadi).
# Docker tekshiruvlari stop.sh va start.sh ichida bajariladi.
echo "Qayta ishga tushirish: avval to'xtatiladi..."
bash "$SKRIPTLAR/stop.sh"
echo
echo "Endi ishga tushiriladi..."
bash "$SKRIPTLAR/start.sh"
