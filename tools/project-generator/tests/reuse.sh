#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../infrastructure/docker/reuse.sh"
RUNTIME_ROOT=$(mktemp -d); trap 'rm -rf "$RUNTIME_ROOT"' EXIT
docker() {
 case "$1 $2" in
    'image inspect') test -e "$RUNTIME_ROOT/exists";;
    *) if [[ $1 == pull && $2 == mariadb:latest ]]; then
        echo pull >> "$RUNTIME_ROOT/calls"
        touch "$RUNTIME_ROOT/exists"
    else return 1; fi;;
 esac
}
fail() { echo "$*" >&2; exit 1; }
jpef_refresh_image mariadb:latest
jpef_refresh_image mariadb:latest
jpef_refresh_image mariadb:latest
[[ $(wc -l < "$RUNTIME_ROOT/calls") == 1 ]]
rm "$RUNTIME_ROOT/exists"
jpef_refresh_image mariadb:latest
[[ $(wc -l < "$RUNTIME_ROOT/calls") == 2 ]]
printf 'PASS: reutilización de tres solicitudes y redescarga si falta la imagen (simulado).\n'
