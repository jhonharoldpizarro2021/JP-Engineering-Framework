#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
export XDG_RUNTIME_DIR="$work"
unset LOCALAPPDATA
source tools/project-generator/core/session-lock.sh
jp_session_lock_acquire
while IFS= read -r entry; do
    if bash "$entry" menu > "$work/refused" 2>&1; then exit 1; fi
    grep -Fq 'El generador ya esta abierto' "$work/refused"
done <<< $'jp\ntools/project-generator/bin/jp'
bash ./jp help > "$work/help"
grep -Fq 'Project Generator' "$work/help"
jp_session_lock_release
# Invalid command fails through the real entry point and must release the lock.
if bash ./jp no-existe > "$work/failed" 2>&1; then exit 1; fi
grep -Fq 'Comando no disponible' "$work/failed"
[[ ! -d $jp_session_lock ]]
jp_session_lock_acquire
jp_session_lock_release
echo 'PASS: rechazo de segunda sesión y liberación tras fallo.'
