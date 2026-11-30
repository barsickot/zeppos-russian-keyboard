#!/usr/bin/env bash
# Сборка и установка клавиатуры на часы через Developer Bridge — без QR: scripts/install.sh
# Нужно: вход в Zeus (zeus login) тем же аккаунтом, что в Zepp; в Zepp на телефоне открыт экран
# «Режим разработчика» → «+» → Bridge. Модель часов — Enter (Amazfit Bip 6 стоит первой).
# Пока ждём установку, логи телефонной части приходят сюда же; весь вывод — в $TMPDIR, путь в конце.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

TMP="$(mktemp -d)"
OUT="$TMP/bridge.log"
mkfifo "$TMP/in"
# через cat: script на macOS не принимает FIFO как stdin (tcgetattr), обычный канал — принимает
cat "$TMP/in" | script -q /dev/null npx --yes @zeppos/zeus-cli@1.10.3 bridge > "$OUT" 2>&1 &
PID=$!
exec 3> "$TMP/in"

kill_tree() {  # script → npm exec → node: гасим всё дерево, чужие сеансы bridge не трогаем
  local p
  for p in $(pgrep -P "$1" 2>/dev/null); do kill_tree "$p"; done
  kill "$1" 2>/dev/null || true
}
cleanup() {
  printf 'exit\r' >&3 2>/dev/null || true
  sleep 1
  exec 3>&- 2>/dev/null || true
  kill_tree "$PID"
  echo "Полный вывод: $OUT"
}
trap cleanup EXIT
trap '' PIPE  # bridge упал — запись в канал не должна молча убить скрипт

plain() { sed 's/\x1b\[[0-9;?]*[a-zA-Z]//g' "$OUT" | tr '\r' '\n'; }
wait_for() {  # wait_for <шаблон> <секунд>
  local i
  for ((i = 0; i < $2; i++)); do
    plain | grep -- "$1" > /dev/null && return 0  # без -q: ранний выход grep + pipefail = ложная ошибка
    kill -0 "$PID" 2>/dev/null || return 1
    sleep 1
  done
  return 1
}
fail() { echo "Ошибка: $1"; plain | grep -v '^[[:space:]]*$' | tail -20; exit 1; }

wait_for "Enter 'help'" 90 || fail "bridge не запустился"
printf 'connect\r' >&3
wait_for "successfully connected" 30 || fail "нет связи с Zepp — откройте в Zepp «Режим разработчика» → «+» → Bridge"
echo "Связь с Zepp есть, собираю клавиатуру…"
printf 'install\r' >&3
if wait_for "Which device" 60; then printf '\r' >&3; fi
wait_for "Install lite app result" 180 || fail "установка не закончилась за 3 минуты"
RESULT="$(plain | grep -o 'Install lite app result: [a-z]*' | tail -1)"
echo "$RESULT"
[ "$RESULT" = "Install lite app result: success" ] || fail "Zepp не поставил приложение"
