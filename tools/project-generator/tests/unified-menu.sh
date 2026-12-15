#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
log=$(mktemp); work=$(mktemp -d); trap 'rm -rf "$work" "$log"' EXIT
cat > "$work/docker" <<'DOCKER'
#!/usr/bin/env bash
case "$*" in
 'info') [[ ${JPEF_FAKE_ENGINE:-off} == on ]];;
 'context ls --format {{.Name}}') printf 'desktop-linux\n';;
 'ps --format {{.Ports}}'|'volume ls --format {{.Name}}') exit 0;;
 'compose version') printf 'Docker Compose v2 (simulado)\n';;
 *) exit 99;;
esac
DOCKER
chmod +x "$work/docker"
export PATH="$work:$PATH"
printf '1\n0\n' | bash ./jp menu > "$log" 2>&1
grep -Fq 'Docker no responde' "$log"
grep -Fq 'Operación fallida' "$log"
[[ $(grep -c 'CONFIGURACION DEL ENTORNO' "$log") == 2 ]]
printf '0\n' | bash ./jp menu > "$log" 2>&1
grep -q 'CONFIGURACION DEL ENTORNO' "$log"
grep -Fq "v$(tr -d '\r\n' < VERSION)" <<< "$(bash ./jp help)"
test ! -f tools/project-generator/environments/default.sh
printf 'PASS: menú real de Bash, Docker simulado apagado; retorna al menú y sale.\n'
