#!/usr/bin/env bash
# Run the actual container shell scripts against disposable paths and a fake Composer.
set -euo pipefail
cd "$(dirname "$0")/../../.."
source tools/project-generator/environments/custom.sh
source tools/project-generator/generators/bagisto/custom-install.sh
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/mock" "$work/cache"
export COMPOSER_CACHE_DIR="$work/cache" JPEF_COMPOSER_TRACE="$work/trace"
cat > "$work/mock/composer" <<'MOCK'
#!/usr/bin/env sh
set -eu
test -d "$COMPOSER_CACHE_DIR"
case " $* " in
    *' check-platform-reqs '*) exit 0;;
    *' laravel/laravel project '*)
        test "${COMPOSER_PROCESS_TIMEOUT:-}" = 900
        test "${COMPOSER_MAX_PARALLEL_PROCESSES:-}" = 4
        project="$PWD/project"; case "$project" in /tmp/jpef-laravel.*/project) ;; *) exit 97;; esac;;
    *' bagisto/bagisto '*) while [ "$1" != bagisto/bagisto ]; do shift; done
        project=$2; test "$3" = v2.3.19; case "$project" in /tmp/jpef-bagisto.*/project) ;; *) exit 97;; esac;;
    *) exit 97;;
esac
printf '%s\n' "$project" >> "$JPEF_COMPOSER_TRACE"
mkdir -p "$project/public" "$project/vendor/composer" "$project/storage" "$project/bootstrap/cache" "$project/database" "$project/config"
printf "mariadb\n" > "$project/config/database.php"
touch "$project/database/database.sqlite"
printf 'example\n' > "$project/.env"
touch "$project/artisan" "$project/composer.json" "$project/public/index.php" "$project/vendor/composer/installed.php"
case "$JPEF_MOCK_COMPOSER" in
    fail) exit 1;;
    incomplete) exit 0;;
    ok) touch "$project/vendor/autoload.php";;
esac
MOCK
printf '#!/bin/sh\nexit 0\n' > "$work/mock/php"
printf '#!/bin/sh\nexit 0\n' > "$work/mock/chown"
chmod +x "$work/mock/"*
export PATH="$work/mock:$PATH"
custom_app() { sh -ec "$3" sh "$app"; }
custom_compose() {
    local script
    if [[ $* == 'run --rm --no-deps -T --pull never --entrypoint sh app -ec '* ]]; then
        [[ ${10} == -ec && ${12} == sh ]] || return 97
        sh -ec "${11}" sh "$app"
        return
    fi
    script=$(sed "s|^app=/var/www/html\$|app=$app|" )
    sh -s -- v2.3.19 <<< "$script"
}
for target in laravel bagisto; do
    app="$work/$target"
    mkdir "$app"
    for mode in fail incomplete ok; do
        export JPEF_MOCK_COMPOSER="$mode"
        rc=0
        ( "custom_${target}_install" ) > "$work/output" 2>&1 || rc=$?
        if [[ $mode != ok ]]; then
            [[ $rc != 0 && -z $(ls -A "$app") ]] || { cat "$work/output"; exit 1; }
        else
            [[ $rc == 0 ]] || { cat "$work/output"; exit 1; }
            test -f "$app/.env"
            test -f "$app/artisan"
            test -f "$app/vendor/autoload.php"
            test -f "$app/public/index.php"
            ! find "$app" -mindepth 1 -maxdepth 1 -type d -name '.jpef-*' | grep -q .
        fi
    done
    before=$(wc -l < "$JPEF_COMPOSER_TRACE")
    ( "custom_${target}_install" ) > "$work/output" 2>&1
    [[ $(wc -l < "$JPEF_COMPOSER_TRACE") == "$before" ]]
    rm "$app/vendor/autoload.php"
    # Laravel must recognize an incomplete existing app. Bagisto validates via
    # PHP, mocked in this harness, so check its interrupted staging guard instead.
    if [[ $target == bagisto ]]; then mkdir "$app/.jpef-bagisto-publish.interrupted"; fi
    rc=0; ( "custom_${target}_install" ) > "$work/output" 2>&1 || rc=$?
    [[ $rc != 0 && -f "$app/.env" && ! -f "$app/vendor/autoload.php" ]]
    [[ $(wc -l < "$JPEF_COMPOSER_TRACE") == "$before" ]]
done
# Validate fresh configuration for every supported service without contacting one.
export JPEF_MOCK_COMPOSER=ok JPEF_LARAVEL_PASSWORD=fixture
for engine in mysql mariadb postgres none; do
    export JPEF_LARAVEL_DB="$engine"
    app="$work/db-$engine"; mkdir "$app"
    custom_laravel_install > "$work/engine-output" 2>&1
    if [[ $engine != none ]]; then
        expected="$engine"; [[ $engine != postgres ]] || expected=pgsql
        grep -Fxq "DB_CONNECTION=$expected" "$app/.env"
        grep -Fxq "DB_HOST=db" "$app/.env"
        grep -Fxq "DB_DATABASE=app" "$app/.env"
        grep -Fxq "DB_PASSWORD=fixture" "$app/.env"
        ! grep -Fq fixture "$work/engine-output"
    fi
done
printf 'PASS: selección BD para Laravel nuevo (simulada).\n'
printf 'PASS: extracción Linux, caché compartida, publicación validada y rechazo de instalación incompleta (Composer simulado).\n'
