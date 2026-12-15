#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")/.."
source core/ports.sh
source environments/custom.sh
PROJECTS_ROOT=$(mktemp -d); trap 'rm -rf "$PROJECTS_ROOT"' EXIT
mkdir -p "$PROJECTS_ROOT/stopped"
printf '    ports: ["127.0.0.1:8090:80"]\n' > "$PROJECTS_ROOT/stopped/compose.yml"
printf '    ports: ["127.0.0.1:8091:80"]\n' > "$PROJECTS_ROOT/stopped/admin-tools.yml"
docker() { printf '0.0.0.0:8088->80/tcp\n'; }
port_host_free() { [[ $1 != 8089 ]]; }
[[ $(custom_available_port 8088) == 8092 ]]
[[ $(printf '\n' | prompt_http_port 8088) == 8092 ]]
[[ $(printf '8088\n8090\ninvalid\n8095\n' | prompt_http_port 8088) == 8095 ]]
! port_check_now 8091
! port_valid 65536
! port_valid 0
port_valid 65535
[[ $(printf '08095\n' | prompt_http_port 8088) == 8095 ]]
docker() { return 1; }
! custom_available_port 8088
printf 'PASS: Docker, host, stopped environment, sidecar, default, manual retry, range and discovery failure (mocked).\n'
