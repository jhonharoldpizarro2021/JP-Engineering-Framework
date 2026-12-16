#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
source tools/project-generator/environments/admin-tools.sh
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
custom_dir="$work"
custom_compose() { printf '%s\n' db redis; }
custom_tools_show() { :; }
jp_print_error_log() { echo 'log del intento'; }
custom_tools_compose() {
    case "$*" in
        'config -q') return 0;;
        'up -d --no-deps --no-build phpmyadmin') return 0;;
        'up -d --no-deps --no-build redisinsight') return 1;;
        'port phpmyadmin 80') echo '127.0.0.1:8101';;
        *) return 97;;
    esac
}
custom_tool_wait_http() { [[ $1 == 'http://127.0.0.1:8101/' ]]; }
printf 'services:\n  phpmyadmin:\n  redisinsight:\n' > "$work/admin-tools.yml"
custom_tools_offer < /dev/null > "$work/eof" 2>&1
grep -Fq 'no se recibió respuesta' "$work/eof"
custom_tools_offer <<< no > "$work/no" 2>&1
grep -Fq 'Herramientas gráficas omitidas' "$work/no"
custom_tools_offer <<< $'error\n  S  ' > "$work/yes" 2>&1
grep -Fq 'Respuesta no reconocida' "$work/yes"
grep -Fq 'phpMyAdmin listo: http://127.0.0.1:8101/' "$work/yes"
grep -Fq 'Redis Insight: no se pudo iniciar el contenedor' "$work/yes"
grep -Fq 'El entorno sigue activo' "$work/yes"
grep -Fq 'log del intento' "$work/yes"
echo 'PASS: omisión explícita, error aislado y enlace de herramienta lista.'
