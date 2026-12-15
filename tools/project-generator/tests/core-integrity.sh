#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../environments/custom.sh"
# Simulate the WP-CLI gate, not Docker or WordPress.
custom_dir=$(mktemp -d); trap 'rm -rf "$custom_dir"' EXIT
printf 'DB_PASSWORD=test\n' > "$custom_dir/.env"
printf 'ports: ["127.0.0.1:8088:80"]\n' > "$custom_dir/compose.yml"
custom_name=test
custom_wp(){ printf '%s\n' "$*" >> "$custom_dir/calls"; if [[ $* == 'core verify-checksums' ]]; then return 1; fi; }
custom_app(){ return 0; }
docker(){ echo 'BD conectada'; }; export -f docker
timeout(){ shift; "$@"; }
fail(){ exit 71; }
set +e
( custom_install_wordpress 1 ) >/dev/null 2>&1
rc=$?
set -e
[[ $rc == 71 ]]
! grep -Eq 'config create|core install' "$custom_dir/calls"
echo 'PASS: checksum failure blocks installation'
