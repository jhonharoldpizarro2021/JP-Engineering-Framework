#!/usr/bin/env bash
set -Eeuo pipefail

readonly APP_DIR="/var/www/html"
readonly BOOTSTRAP_DIR="/opt/jpef-bootstrap"
readonly ADMIN_PATH="${APP_ADMIN_URL:-admin}"
readonly PUBLIC_ORIGIN="${APP_URL%/}"
readonly PUBLIC_HOST="$(
    php -r '
        $url = getenv("APP_URL");
        $parts = parse_url($url);

        if (! isset($parts["host"])) {
            exit(1);
        }

        echo $parts["host"];

        if (isset($parts["port"])) {
            echo ":".$parts["port"];
        }
    '
)"

readonly INTERNAL_ORIGIN="http://127.0.0.1"

homepage="$(
    curl -fsS \
        -H "Host: ${PUBLIC_HOST}" \
        "${INTERNAL_ORIGIN}/"
)"

curl -fsS \
    -H "Host: ${PUBLIC_HOST}" \
    "${INTERNAL_ORIGIN}/${ADMIN_PATH}/login" >/dev/null

grep -F \
    "${PUBLIC_ORIGIN}/themes/shop/default/build/" \
    <<< "${homepage}" >/dev/null \
    || {
        echo "La portada no referencia los assets Shop con el origen público esperado: ${PUBLIC_ORIGIN}" >&2
        exit 20
    }

if [[ "${PUBLIC_HOST}" == *:* ]] \
    && grep -Eq \
        'https?://[^/:" ]+/(themes|build)/' \
        <<< "${homepage}"; then

    echo "La portada contiene assets absolutos sin el puerto público configurado." >&2
    exit 21
fi

node "${BOOTSTRAP_DIR}/verify-vite-manifest.mjs" \
    "${APP_DIR}/public/build/manifest.json" \
    "${INTERNAL_ORIGIN}/build" \
    "javascript"

node "${BOOTSTRAP_DIR}/verify-vite-manifest.mjs" \
    "${APP_DIR}/public/themes/shop/default/build/manifest.json" \
    "${INTERNAL_ORIGIN}/themes/shop/default/build" \
    "javascript-and-css"

node "${BOOTSTRAP_DIR}/verify-vite-manifest.mjs" \
    "${APP_DIR}/public/themes/admin/default/build/manifest.json" \
    "${INTERNAL_ORIGIN}/themes/admin/default/build" \
    "javascript-and-css"

test -d "${APP_DIR}/storage/app/public"
test -L "${APP_DIR}/public/storage"

find "${APP_DIR}/storage/app/public" \
    -type f \
    -print \
    -quit \
    | grep -q .
