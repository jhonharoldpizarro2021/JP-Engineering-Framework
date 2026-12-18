#!/usr/bin/env bash
set -Eeuo pipefail
SRCDIR=$(cd "$(dirname "$0")/.." && pwd)
SCRIPT_DIR="$SRCDIR/bin"
source "$SRCDIR/infrastructure/docker/project-files.sh"
dest=$(mktemp -d); trap 'rm -rf "$dest"' EXIT
os=trixie; web=apache; php=8.3; db=mariadb; dbver=latest; port=8090; memory=256; timeout=60
extensions='mysqli pdo_mysql'; mode=1; sql=
for target in 1 2 3 4; do
 custom_dir="$dest/$target"
 prepare_project_files; create_project_credentials; render_php_image; render_project_compose
done
grep -q 'calendar' "$dest/4/Dockerfile"
grep -q 'composer:2' "$dest/4/Dockerfile"
grep -q 'wordpress:cli' "$dest/1/Dockerfile"
! grep -q 'composer:2' "$dest/1/Dockerfile"
python - "$dest" <<'PY'
import sys,yaml
from pathlib import Path
d=Path(sys.argv[1])
for t in ('1','2','3','4'):
 x=yaml.safe_load((d/t/'compose.yml').read_text())
 assert x['services']['app']['ports']==['127.0.0.1:8090:80']
 assert x['volumes']['jpef-downloads']['external'] is True
 assert x['volumes']['dbdata']=={}
 assert ('redis' in x['services'])==(t=='2')
 assert ('wpdata' in x['volumes'])==(t in ('1','2'))
 if t=='3':
  assert not any(key.startswith('DB_') for key in x['services']['app']['environment'])
  assert x['services']['app']['environment']['JPEF_LARAVEL_DB']=='mariadb'
  assert x['services']['app']['environment']['JPEF_LARAVEL_PASSWORD']=='${DB_PASSWORD}'
 else:
  assert x['services']['app']['environment']['DB_PASSWORD']=='${DB_PASSWORD}'
PY
printf 'PASS: Compose YAML para WP, Woo y Bagisto; estructura, caché, redes y secretos locales.\n'
