#!/usr/bin/env bash
# Regression: preparation precedes publication, a slow cold start can recover,
# and a true HTTP error still fails without presenting the app as ready.
set -euo pipefail
cd "$(dirname "$0")/../../.."
source tools/project-generator/environments/custom.sh
source tools/project-generator/environments/admin-tools.sh
custom_dir=$(mktemp -d)
trap 'rm -rf "$custom_dir"' EXIT
custom_name=laravel-mock
printf '3\n' > "$custom_dir/project-target"
printf '    ports: ["127.0.0.1:8090:80"]\n' > "$custom_dir/compose.yml"
trace="$custom_dir/trace"
custom_laravel_install() { echo prepare >> "$trace"; return "$mock_prepare_rc"; }
jp_start_attempt_log() { printf 'Log para %s / %s\n' "$1" "$2"; }
require_docker() { :; }
jpef_prepare_images() { :; }
sleep() { :; }
fail() { printf '%s\n' "$*" >&2; exit 1; }
curl() {
    [[ ${*: -1} == http://127.0.0.1:8090/ && ( " $* " == *" --max-time 30 "* || " $* " == *" --max-time 90 "* ) ]] || return 97
    if [[ $mock_http == cold && ! -e "$custom_dir/first-probe" ]]; then
        [[ " $* " == *" --max-time 90 "* ]] || return 97
        touch "$custom_dir/first-probe"; printf '000'; return 28
    fi
    echo http >> "$trace"
    if [[ $mock_http == cold ]]; then printf '200'; else printf '%s' "$mock_http"; fi
}
custom_compose() {
    case "$*" in
        'up -d --no-build --pull never') echo web >> "$trace";;
        'logs --no-color --tail=35 app') printf 'Diagnóstico simulado de app\n';;
        'logs --no-color --tail=20 web') printf 'Diagnóstico simulado de web\n';;
        'config --services') printf 'app\nweb\n';;
    esac
    return 0
}
mock_prepare_rc=0
mock_http=cold
(custom_start) <<< n > "$custom_dir/ok" 2>&1
[[ $(cat "$trace") == $'prepare\nweb\nhttp' ]]
grep -Fq 'intento 1, HTTP 000, curl 28' "$custom_dir/ok"
grep -Fq 'Laravel verificado por HTTP: http://127.0.0.1:8090/ (HTTP 200)' "$custom_dir/ok"
grep -Fq 'Servicios iniciados.' "$custom_dir/ok"
mock_http=500
if (custom_start) > "$custom_dir/error" 2>&1; then exit 1; fi
grep -Fq 'HTTP 500' "$custom_dir/error"
grep -Fq 'Diagnóstico simulado de app' "$custom_dir/error"
grep -Fq 'Diagnóstico simulado de web' "$custom_dir/error"
if grep -Fq 'Servicios iniciados.' "$custom_dir/error"; then exit 1; fi
mock_prepare_rc=1
: > "$trace"
if (custom_start) > "$custom_dir/preparation-error" 2>&1; then exit 1; fi
[[ $(cat "$trace") == prepare ]]
grep -Fq 'no se inició el servidor web' "$custom_dir/preparation-error"
printf 'PASS: preparación antes del puerto, recuperación de inicio lento, error HTTP y preparación fallida distinguibles.\n'
