#!/bin/sh
set -eu

APP="ASTRA HUB.app"
LEGACY_APP="CODIX HUB.app"

if [ "$(uname -s)" != "Darwin" ]; then
  echo "Этот установщик только для macOS" >&2
  exit 1
fi

MODULES="${ASTRA_MODULES:-}"
SOURCE_CHECKOUT=""
while [ "$#" -gt 0 ]; do
  case "$1" in
    --modules=*) MODULES="${1#*=}" ;;
    --modules) shift; MODULES="${1:?Укажите модули после --modules}" ;;
    --source=*) SOURCE_CHECKOUT="${1#*=}" ;;
    --source) shift; SOURCE_CHECKOUT="${1:?Укажите путь после --source}" ;;
    *) echo "Неизвестный параметр: $1" >&2; exit 1 ;;
  esac
  shift
done

IDS="$(printf '%s' "$MODULES" | tr ',+[:space:]' '\n' | sed -e '/^$/d' -e 's/^codex$/agent/' | LC_ALL=C sort -u)"
if [ -n "$IDS" ] && printf '%s\n' "$IDS" | grep -Eqv '^[a-z][a-z0-9]*$'; then
  echo "Укажите идентификаторы модулей через запятую." >&2
  exit 1
fi
SLUG="$(printf '%s' "$IDS" | paste -sd - -)"
if printf '%s\n' "$IDS" | grep -qx full; then
  SLUG=full
elif printf '%s\n' "$IDS" | grep -qx zapret; then
  echo "Запрет доступен только на Windows." >&2
  exit 1
fi
ASSET="ASTRA-HUB-${SLUG:-base}-macos.zip"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

if [ -n "$SOURCE_CHECKOUT" ]; then
  echo "Собираю ASTRA HUB с модулями: ${MODULES:-базовая сборка}"
  (
    cd "$SOURCE_CHECKOUT/client"
    [ -x node_modules/.bin/tauri ] || npm ci
    npm run installer -- "--modules=$MODULES" "--output=$TMP"
  )
else
  DOWNLOAD_URL="${ASTRA_RELEASE_DOWNLOAD_URL:-https://github.com/KUZURAKI/ASTRA-HUB-RELEASES/releases/latest/download}"
  case "$DOWNLOAD_URL" in
    https://*) ;;
    *)
      CONFIG="$(dirname "$0")/../client/.env"
      [ -r "$CONFIG" ] || { echo "Не задан ASTRA_RELEASE_DOWNLOAD_URL" >&2; exit 1; }
      DOWNLOAD_URL="$(sed -n 's/^ASTRA_RELEASE_DOWNLOAD_URL=//p' "$CONFIG")"
      ;;
  esac
  echo "Скачиваю $ASSET..."
  if ! curl -fL --progress-bar "${DOWNLOAD_URL%/}/$ASSET" -o "$TMP/$ASSET"; then
    echo "Не удалось скачать $ASSET. Доступные наборы перечислены в README релиза. Для своего набора укажите --source ПУТЬ." >&2
    exit 1
  fi
fi
ditto -x -k "$TMP/$ASSET" "$TMP"
SOURCE="$TMP/$APP"
if [ ! -d "$SOURCE" ]; then
  SOURCE="$TMP/$LEGACY_APP"
fi
[ -d "$SOURCE" ]

TARGET="/Applications"
if [ ! -w "$TARGET" ]; then
  TARGET="$HOME/Applications"
  mkdir -p "$TARGET"
fi
DESTINATION="$TARGET/$APP"
PREVIOUS="$DESTINATION"
for location in /Applications "$HOME/Applications"; do
  if [ -w "$location" ] && [ -d "$location/$APP" ]; then
    DESTINATION="$location/$APP"
    PREVIOUS="$DESTINATION"
    break
  fi
  if [ -w "$location" ] && [ -d "$location/$LEGACY_APP" ]; then
    DESTINATION="$location/$APP"
    PREVIOUS="$location/$LEGACY_APP"
    break
  fi
done

STAGE="$(mktemp -d "$(dirname "$DESTINATION")/.astra-install.XXXXXXXX")"
trap 'rm -rf "$TMP"; if [ ! -d "$STAGE/previous.app" ]; then rm -rf "$STAGE"; fi' EXIT
ditto "$SOURCE" "$STAGE/next.app"
xattr -dr com.apple.quarantine "$STAGE/next.app" 2>/dev/null || true

pkill -f "$PREVIOUS/Contents/MacOS/" 2>/dev/null || true
if [ -d "$PREVIOUS" ]; then
  mv "$PREVIOUS" "$STAGE/previous.app"
fi
if ! mv "$STAGE/next.app" "$DESTINATION"; then
  if [ -d "$STAGE/previous.app" ]; then
    mv "$STAGE/previous.app" "$PREVIOUS"
  fi
  exit 1
fi
rm -rf "$STAGE/previous.app"

echo "ASTRA HUB установлен в $(dirname "$DESTINATION")"
open "$DESTINATION"
