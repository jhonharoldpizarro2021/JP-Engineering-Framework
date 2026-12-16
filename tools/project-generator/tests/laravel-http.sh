#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
source tools/project-generator/environments/custom.sh
source tools/project-generator/environments/admin-tools.sh
custom_dir=$(mktemp -d)
trap 'rm -rf "$custom_dir"' EXIT
custom_name=laravel-mock
printf '3\n' > "$custom_dir/project-target"
printf '    ports: ["127.0.0.1:8090:80"]\n' > "$custom_dir/compose.yml"
custom_laravel_install() { printf 'Laravel preparado\n'; }
jp_start_attempt_log() { printf 'Log para %s / %s\n' "$1" "$2"; }
require_docker() { :; }
jpef_prepare_images() { :; }
custom_prompt() { printf n; }
sleep() { :; }
fail() { printf '%s\n' "$*" >&2; exit 1; }
curl() { [[ ${*: -1} == http://127.0.0.1:8090/ ]]; printf '%s' "$mock_http"; }
custom_compose() {
    case "$*" in
        'logs --no-color --tail=35 app') printf 'Diagnóstico simulado de app\n';;
        'logs --no-color --tail=20 web') printf 'Diagnóstico simulado de web\n';;
        'config --services') printf 'app\nweb\n';;
    esac
    return 0
}
mock_http=200
(custom_start) <<< n > "$custom_dir/ok" 2>&1
grep -Fq 'Laravel verificado por HTTP: http://127.0.0.1:8090/ (HTTP 200)' "$custom_dir/ok"
grep -Fq 'Servicios iniciados.' "$custom_dir/ok"
mock_http=500
if (custom_start) > "$custom_dir/error" 2>&1; then exit 1; fi
grep -Fq 'HTTP 500' "$custom_dir/error"
grep -Fq 'Diagnóstico simulado de app' "$custom_dir/error"
grep -Fq 'Diagnóstico simulado de web' "$custom_dir/error"
if grep -Fq 'Servicios iniciados.' "$custom_dir/error"; then exit 1; fi
printf 'PASS: Laravel anuncia inicio solo con HTTP 200; HTTP 500 deja diagnóstico.\n'
