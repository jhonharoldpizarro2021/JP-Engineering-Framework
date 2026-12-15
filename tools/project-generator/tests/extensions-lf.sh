#!/usr/bin/env bash
set -Eeuo pipefail
generator=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
source "$generator/infrastructure/docker/project-files.sh"
mkdir -p "$tmp/infrastructure/php" "$tmp/bin" "$tmp/app" "$tmp/mock"
SCRIPT_DIR="$tmp/bin"
awk '{printf "%s\r\n",$0}' "$generator/infrastructure/php/install-extensions.sh" > "$tmp/infrastructure/php/install-extensions.sh"
if sh "$tmp/infrastructure/php/install-extensions.sh" 2>"$tmp/error"; then
    echo 'La muestra CRLF debería fallar bajo el sh POSIX de CI' >&2; exit 1
fi
grep -qi 'illegal option' "$tmp/error"
fail() { printf '%s\n' "$*" >&2; exit 1; }
custom_dir="$tmp/app"; target=1; db=mariadb; memory=256; timeout=60
os=trixie; web=apache; php=8; extensions='mysqli pdo_mysql'
render_php_image
cmp "$generator/infrastructure/php/install-extensions.sh" "$tmp/app/install-extensions.sh"
printf '#!/bin/sh\nexit 0\n' > "$tmp/mock/php"
chmod +x "$tmp/mock/php"
PATH="$tmp/mock:$PATH" sh "$tmp/app/install-extensions.sh" mysqli
echo 'PASS: el script copiado desde CRLF conserva exactamente los bytes LF originales y ejecuta bajo sh.'
