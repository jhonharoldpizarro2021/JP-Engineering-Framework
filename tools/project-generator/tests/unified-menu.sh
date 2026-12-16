#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
log=$(mktemp); work=$(mktemp -d); trap 'rm -rf "$work" "$log"' EXIT
cat > "$work/docker" <<'DOCKER'
#!/usr/bin/env bash
case "$*" in
 'info')
   case "${JPEF_FAKE_ENGINE:-off}" in
     on) exit 0;;
     recover) if [[ -f "$JPEF_FAKE_DOCKER_MARK" ]]; then exit 0; fi
              touch "$JPEF_FAKE_DOCKER_MARK"; exit 1;;
     *) exit 1;;
   esac;;
 '--version') printf 'Docker CLI (simulado)\n';;
 'context show') printf 'desktop-linux\n';;
 'context ls --format {{.Name}}') printf 'desktop-linux\n';;
 'ps --format {{.Ports}}'|'volume ls --format {{.Name}}') exit 0;;
 'compose version') printf 'Docker Compose v2 (simulado)\n';;
 *) exit 99;;
esac
DOCKER
chmod +x "$work/docker"
export PATH="$work:$PATH"
printf '0\n' | bash ./jp menu > "$log" 2>&1
grep -Fq 'Docker Engine no responde' "$log"
grep -Fq '0: salir:' "$log"
! grep -Fq 'CONFIGURACION DEL ENTORNO' "$log"

printf '\n0\n' | JPEF_FAKE_ENGINE=recover JPEF_FAKE_DOCKER_MARK="$work/engine-started" bash ./jp menu > "$log" 2>&1
[[ $(grep -c 'Diagnóstico del entorno' "$log") == 2 ]]
grep -Fq '1) Crear nuevo entorno' "$log"
grep -Fq '2) Administrar entorno existente' "$log"

# Fresh profile, ten defaults, then cancel. Confirm that its contract was
# validated before the project choices and not exposed as a manual command.
{ printf '1\njpef-menu-smoke-%s\n' "$$"; for ((i=0; i<10; i++)); do printf '\n'; done; printf '0\n0\n'; } |
    JPEF_FAKE_ENGINE=on bash ./jp menu > "$log" 2>&1
[[ $(grep -c 'Contrato de perfil validado' "$log") == 1 ]]
validation=$(grep -nF 'Contrato de perfil validado' "$log" | cut -d: -f1)
submenu=$(grep -nF '3) Generar WordPress' "$log" | cut -d: -f1)
[[ $validation -lt $submenu ]]
grep -Fq '4) Generar WooCommerce con datos demo' "$log"
! grep -Eq 'Diagnosticar requisitos|Validar configuración de entorno' "$log"
JPEF_FAKE_ENGINE=on bash ./jp doctor > "$log" 2>&1
grep -Fq 'Requisitos básicos disponibles' "$log"
grep -Fq 'validate environment' <<< "$(bash ./jp help)"
grep -Fq "v$(tr -d '\r\n' < VERSION)" <<< "$(bash ./jp help)"
test ! -f tools/project-generator/environments/default.sh
printf 'PASS: diagnóstico automático (salida y reintento), perfil y menú Bash.\n'
