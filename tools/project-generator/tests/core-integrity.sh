#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../environments/custom.sh"
source "$(dirname "$0")/../generators/wordpress/custom-install.sh"
# Simulate the WP-CLI gate, not Docker or WordPress.
custom_dir=$(mktemp -d); trap 'rm -rf "$custom_dir"' EXIT
printf 'DB_PASSWORD=test\n' > "$custom_dir/.env"
printf 'ports: ["127.0.0.1:8088:80"]\n' > "$custom_dir/compose.yml"
custom_name=test
# @function custom_wp
# @purpose custom wp.
# @params Sin posiciones detectadas; puede usar $@ o contexto.
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Consultar cuerpo para estado y efectos; no se presume pureza.
# @related custom_dir
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
custom_wp(){ printf '%s\n' "$*" >> "$custom_dir/calls"; if [[ $* == 'core verify-checksums' ]]; then return 1; fi; }
# @function custom_app
# @purpose custom app.
# @params Sin posiciones detectadas; puede usar $@ o contexto.
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Consultar cuerpo para estado y efectos; no se presume pureza.
# @related Ver llamadas en el cuerpo.
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
custom_app(){ return 0; }
# @function docker
# @purpose docker.
# @params Sin posiciones detectadas; puede usar $@ o contexto.
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Consultar cuerpo para estado y efectos; no se presume pureza.
# @related Ver llamadas en el cuerpo.
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
docker(){ echo 'BD conectada'; }; export -f docker
# @function timeout
# @purpose timeout.
# @params Sin posiciones detectadas; puede usar $@ o contexto.
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Consultar cuerpo para estado y efectos; no se presume pureza.
# @related Ver llamadas en el cuerpo.
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
timeout(){ shift; "$@"; }
# @function fail
# @purpose fail.
# @params Sin posiciones detectadas; puede usar $@ o contexto.
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Consultar cuerpo para estado y efectos; no se presume pureza.
# @related custom_dir, custom_install_wordpress
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
fail(){ exit 71; }
set +e
( custom_install_wordpress 1 ) >/dev/null 2>&1
rc=$?
set -e
[[ $rc == 71 ]]
! grep -Eq 'config create|core install' "$custom_dir/calls"
echo 'PASS: checksum failure blocks installation'
