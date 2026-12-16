#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
scratch=$(mktemp -d)
client="jp-log-test-$$"
trap 'rm -rf "$scratch"; rm -f logs/woocommerce-"$client"-*.log' EXIT
cat > "$scratch/docker" <<'DOCKER'
#!/usr/bin/env bash
case "$*" in
 'info'|'ps --format {{.Ports}}'|'volume ls --format {{.Name}}') exit 0;;
 '--version'|'version --format {{.Client.Version}}') printf 'Docker version 29.10.1\n';;
 'context ls --format {{.Name}}') printf 'desktop-linux\n';;
 'compose version') printf 'Docker Compose v5 (simulado)\n';;
 *) exit 99;;
esac
DOCKER
chmod +x "$scratch/docker"
export PATH="$scratch:$PATH"
# Two rejected WooCommerce attempts on PostgreSQL. Nothing is generated.
output=$(
    { for attempt in 1 2; do
          printf '1\n%s\n\n\n\npostgres\n\n\n\n\n\n\n4\n' "$client"
      done
      printf '0\n'; } | bash ./jp menu 2>&1
)
shopt -s nullglob
logs=(logs/woocommerce-"$client"-*.log)
[[ ${#logs[@]} == 2 ]]
for file in "${logs[@]}"; do
    grep -Fxq "Log del error: $PWD/$file" <<< "$output"
    grep -Fq 'Este proyecto requiere MySQL/MariaDB' "$file"
    ! grep -Fq 'CONFIGURACION DEL ENTORNO' "$file"
done
[[ ! -e "03 Proyectos/generated/custom/$client" ]]
printf 'PASS: dos intentos WooCommerce separados, logs absolutos y fallo registrado.\n'
