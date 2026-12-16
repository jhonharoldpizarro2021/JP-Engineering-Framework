#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
source tools/project-generator/generators/bagisto/custom-install.sh
d=$(mktemp -d)
trap 'rm -rf "$d"' EXIT
sleep() { :; }
curl() {
    local route="${*: -1}"
    printf '%s\n' "$route" >> "$d/calls"
    if [[ $mock == flaky && $route == */ && $(wc -l < "$d/calls") == 1 ]]; then
        # A parsed 200 with a body timeout must not be treated as ready.
        printf 200
        return 28
    elif [[ $mock == hard ]]; then
        printf 500
    else
        printf 200
    fi
}
custom_compose() {
    case "$*" in
        *'logs --no-color'*) printf 'Fatal error db password=DO-NOT-PRINT\n';;
        *'ps --all'*) printf 'app running\n';;
        *'config --services'*) printf 'app\n';;
        *'exec -T'*) printf 'SQLSTATE connection refused API_SECRET=DO-NOT-PRINT\n';;
    esac
}
mock=flaky
custom_bagisto_wait_http http://127.0.0.1:8098 > "$d/result" 2>&1
[[ $(wc -l < "$d/calls") == 3 ]]
grep -Fq 'intento 1/4, HTTP 000' "$d/result"
grep -Fxq 'http://127.0.0.1:8098/admin/login' "$d/calls"
mock=hard
if custom_bagisto_wait_http http://127.0.0.1:8098 > "$d/failure" 2>&1; then exit 1; fi
grep -Fq 'HTTP 500' "$d/failure"
grep -Fq 'Diagnostico automatico' "$d/failure"
grep -Fq 'errores PHP=1' "$d/failure"
! grep -Fq 'DO-NOT-PRINT' "$d/failure"
printf 'PASS: Bagisto recupera timeout real, comprueba ambas rutas y diagnostica fallo sin secretos.\n'
