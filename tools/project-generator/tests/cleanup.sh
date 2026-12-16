#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../environments/custom.sh"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
PROJECTS_ROOT="$work"
local_dummy="$work/custom/fixture"
foreign="$work/custom/untouched"
mkdir -p "$local_dummy" "$foreign"
for file in compose.yml .env; do touch "$local_dummy/$file"; done
echo 2 > "$local_dummy/project-target"
touch "$foreign/keep"
require_docker() { :; }
fail() { printf '%s\n' "$1" >&2; exit 1; }
docker() {
    local project=jp-custom-fixture id=123456789abc nid=abcdef0123456789abc
    case "$*" in
        'ps -aq '*) echo "$id";;
        'volume ls -q '*) echo "${project}_dbdata";;
        'network ls -q '*) echo "$nid";;
        'inspect --type container '*) printf '/%s-app-1|%s|app|%s|%s/compose.yml\n' "$project" "$project" "${reported_dir:-$local_dummy}" "${reported_dir:-$local_dummy}";;
        'volume inspect '*) printf '%s|dbdata\n' "$project";;
        'network inspect '*) printf '%s_default|%s|default\n' "$project" "$project";;
        'rm -f '*|'volume rm '*|'network rm '*) printf '%s\n' "$*" >> "$work/mutations";;
        *) return 99;;
    esac
}
if (printf 'jhonpizarro\n' | custom_cleanup) > "$work/protected" 2>&1; then exit 1; fi
grep -Fq 'Entorno permanente protegido' "$work/protected"
reported_dir=$foreign
if (printf 'fixture\nBORRAR PRUEBA fixture\n' | custom_cleanup) > "$work/foreign" 2>&1; then exit 1; fi
grep -Fq 'Contenedor ajeno' "$work/foreign"
unset reported_dir
ln -s "$foreign" "$local_dummy/link"
if (printf 'fixture\nBORRAR PRUEBA fixture\n' | custom_cleanup) > "$work/link" 2>&1; then exit 1; fi
grep -Fq 'Carpeta con enlaces' "$work/link"
rm "$local_dummy/link"
printf 'fixture\nno\n' | custom_cleanup > "$work/cancel" 2>&1
test ! -e "$work/mutations"
grep -Fq 'Cancelado' "$work/cancel"
printf 'fixture\nBORRAR PRUEBA fixture\n' | custom_cleanup > "$work/valid" 2>&1
printf 'rm -f 123456789abc\nvolume rm jp-custom-fixture_dbdata\nnetwork rm abcdef0123456789abc\n' > "$work/expected"
cmp "$work/expected" "$work/mutations"
[[ ! -e $local_dummy && -f "$foreign/keep" ]]
printf 'PASS: limpieza limitada al proyecto confirmado, protege el permanente y rechaza enlaces/recursos ajenos.\n'
