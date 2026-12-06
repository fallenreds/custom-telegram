#!/usr/bin/env bash
# Сборка и установка Custom Telegram (Flatpak, пользовательская установка).
# JOBS — число потоков компиляции. По умолчанию 3: на 16 ГБ ОЗУ этого
# хватает, чтобы сборка не упёрлась в память. Больше ОЗУ — можно поднять.
set -euo pipefail
cd "$(dirname "$0")/flatpak"
JOBS="${JOBS:-3}"
BUILD_ROOT="${BUILD_ROOT:-$HOME/.cache/custom-telegram-build}"
mkdir -p "$BUILD_ROOT"

# Сборка ставит SDK и саму программу в пользовательскую установку,
# поэтому нужен пользовательский remote flathub (без sudo).
flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

if ! flatpak info --user org.flatpak.Builder >/dev/null 2>&1 \
   && ! flatpak info --system org.flatpak.Builder >/dev/null 2>&1; then
  flatpak install --user -y --noninteractive flathub org.flatpak.Builder
fi

# --disable-rofiles-fuse: Qt ставит qtpaths и qtpaths6 жёсткой ссылкой, а
# rofiles-fuse не даёт strip менять такие файлы («Read-only file system»).
nice -n 10 flatpak run org.flatpak.Builder \
  --user --install --force-clean --ccache --disable-rofiles-fuse \
  --install-deps-from=flathub \
  --jobs="$JOBS" \
  --state-dir="$BUILD_ROOT/state" \
  "$BUILD_ROOT/build" \
  io.github.fallenreds.CustomTelegram.yml
