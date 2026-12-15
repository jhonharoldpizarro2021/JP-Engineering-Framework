#!/usr/bin/env bash
set -Eeuo pipefail

umask 0002

readonly APP_DIR="/var/www/html"
readonly BOOTSTRAP_DIR="/opt/jpef-bootstrap"
readonly INSTALL_MARKER="${APP_DIR}/storage/.jpef-service-store-installed"

log() {
    printf '\n[JP Service Store] %s\n' "$1"
}

require_variable() {
    local key="$1"

    [[ -n "${!key:-}" ]] \
        || {
            echo "Falta la variable ${key}." >&2
            exit 1
        }
}

validate_environment() {
    local keys=(
        APP_NAME
        APP_ENV
        APP_KEY
        APP_DEBUG
        BOOST_BROWSER_LOGS_WATCHER
        APP_URL
        ASSET_URL
        APP_ADMIN_URL
        APP_TIMEZONE
        APP_LOCALE
        APP_CURRENCY
        DB_HOST
        DB_PORT
        DB_DATABASE
        DB_USERNAME
        DB_PASSWORD
        MAIL_HOST
        MAIL_PORT
        ADMIN_NAME
        ADMIN_EMAIL
        ADMIN_PASSWORD
    )

    local key
    for key in "${keys[@]}"; do
        require_variable "${key}"
    done
}

materialize_bagisto() {
    if [[ -f "${APP_DIR}/artisan" ]]; then
        return
    fi

    log "Materializando Bagisto ${BAGISTO_VERSION}..."

    rm -rf /tmp/bagisto

    composer create-project \
        bagisto/bagisto \
        /tmp/bagisto \
        "${BAGISTO_VERSION}" \
        --no-interaction \
        --prefer-dist \
        --no-progress \
        --no-scripts

    cp -a /tmp/bagisto/. "${APP_DIR}/"
    rm -rf /tmp/bagisto
    rm -f "${APP_DIR}/docker-compose.yml"
}

apply_project_overlay() {
    log "Aplicando extensiones de JP Service Store..."
    cp -a "${BOOTSTRAP_DIR}/overlay/." "${APP_DIR}/"
}


configure_public_origin() {
    log "Configurando origen público y origen de assets..."

    php "${BOOTSTRAP_DIR}/configure-public-origin.php" "${APP_DIR}"
}

write_application_env() {
    log "Sincronizando .env desde la configuración canónica..."

    cat > "${APP_DIR}/.env" <<EOF
APP_NAME="${APP_NAME}"
APP_ENV=${APP_ENV}
APP_KEY=${APP_KEY}
APP_DEBUG=${APP_DEBUG}
APP_DEBUG_ALLOWED_IPS=
BOOST_BROWSER_LOGS_WATCHER=${BOOST_BROWSER_LOGS_WATCHER}
APP_URL=${APP_URL}
ASSET_URL=${ASSET_URL}
APP_ADMIN_URL=${APP_ADMIN_URL}
APP_TIMEZONE=${APP_TIMEZONE}
APP_LOCALE=${APP_LOCALE}
APP_FALLBACK_LOCALE=${APP_FALLBACK_LOCALE:-es}
APP_FAKER_LOCALE=${APP_FAKER_LOCALE:-es_CO}
APP_CURRENCY=${APP_CURRENCY}
APP_ALLOWED_LOCALES=${APP_ALLOWED_LOCALES:-es}
APP_ALLOWED_CURRENCIES=${APP_ALLOWED_CURRENCIES:-COP}
APP_MAINTENANCE_DRIVER=${APP_MAINTENANCE_DRIVER:-file}

BCRYPT_ROUNDS=12

LOG_CHANNEL=stack
LOG_STACK=single
LOG_DEPRECATIONS_CHANNEL=null
LOG_LEVEL=info

DB_CONNECTION=${DB_CONNECTION:-mysql}
DB_HOST=${DB_HOST}
DB_PORT=${DB_PORT}
DB_DATABASE=${DB_DATABASE}
DB_USERNAME=${DB_USERNAME}
DB_PASSWORD=${DB_PASSWORD}
DB_PREFIX=${DB_PREFIX:-}

SESSION_DRIVER=${SESSION_DRIVER:-file}
SESSION_LIFETIME=120
SESSION_ENCRYPT=false
SESSION_PATH=/
SESSION_DOMAIN=null

BROADCAST_CONNECTION=log
FILESYSTEM_DISK=${FILESYSTEM_DISK:-public}
QUEUE_CONNECTION=${QUEUE_CONNECTION:-sync}
CACHE_STORE=${CACHE_STORE:-file}
CACHE_PREFIX=

RESPONSE_CACHE_ENABLED=true

MAIL_MAILER=${MAIL_MAILER:-smtp}
MAIL_SCHEME=null
MAIL_HOST=${MAIL_HOST}
MAIL_PORT=${MAIL_PORT}
MAIL_USERNAME=${MAIL_USERNAME:-null}
MAIL_PASSWORD=${MAIL_PASSWORD:-null}
MAIL_FROM_ADDRESS=${MAIL_FROM_ADDRESS:-no-reply@example.test}
MAIL_FROM_NAME="${MAIL_FROM_NAME:-JP Service Store}"

ADMIN_MAIL_ADDRESS=${ADMIN_EMAIL}
ADMIN_MAIL_NAME="${ADMIN_NAME}"
CONTACT_MAIL_ADDRESS=contact@example.test
CONTACT_MAIL_NAME="JP Service Store"

VITE_APP_NAME="${VITE_APP_NAME:-JP Service Store}"
EOF
}

normalize_runtime_permissions() {
    # `storage` y `bootstrap/cache` son volúmenes Linux independientes del
    # bind mount del proyecto. Composer, npm y Artisan se ejecutan como root
    # durante el bootstrap y pueden crear nuevos archivos después del primer
    # chown. Esta normalización se ejecuta antes y después de la instalación.
    chown -R www-data:www-data \
        "${APP_DIR}/storage" \
        "${APP_DIR}/bootstrap/cache"

    find "${APP_DIR}/storage" "${APP_DIR}/bootstrap/cache" \
        -type d -exec chmod 2775 {} +

    find "${APP_DIR}/storage" "${APP_DIR}/bootstrap/cache" \
        -type f -exec chmod 0664 {} +
}

prepare_directories() {
    mkdir -p \
        "${APP_DIR}/vendor" \
        "${APP_DIR}/node_modules" \
        "${APP_DIR}/storage/app/public" \
        "${APP_DIR}/storage/framework/cache/data" \
        "${APP_DIR}/storage/framework/sessions" \
        "${APP_DIR}/storage/framework/views" \
        "${APP_DIR}/storage/logs" \
        "${APP_DIR}/bootstrap/cache"

    normalize_runtime_permissions
}

verify_runtime_permissions() {
    log "Verificando permisos de ejecución de Laravel..."

    local check_command
    check_command="set -eu
        printf 'permission-check\\n' > '${APP_DIR}/storage/logs/.jpef-permission-check'
        printf 'permission-check\\n' > '${APP_DIR}/storage/framework/cache/.jpef-permission-check'
        printf 'permission-check\\n' > '${APP_DIR}/bootstrap/cache/.jpef-permission-check'
        rm -f \
            '${APP_DIR}/storage/logs/.jpef-permission-check' \
            '${APP_DIR}/storage/framework/cache/.jpef-permission-check' \
            '${APP_DIR}/bootstrap/cache/.jpef-permission-check'"

    runuser -u www-data -- sh -c "${check_command}" \
        || {
            echo "El usuario www-data no puede escribir en los directorios runtime de Laravel." >&2
            exit 1
        }

    log "Permisos runtime de Laravel verificados."
}

install_php_dependencies() {
    if [[ -f "${APP_DIR}/vendor/autoload.php" ]]; then
        return
    fi

    log "Instalando dependencias PHP..."

    composer install \
        --no-interaction \
        --prefer-dist \
        --no-progress
}

register_service_store_package() {
    if php artisan service-store:check >/dev/null 2>&1; then
        return
    fi

    log "Registrando paquete local JPEF/ServiceStore sin resolver dependencias..."

    php "${BOOTSTRAP_DIR}/register-local-package.php"

    # Regenera únicamente el autoloader. No ejecuta composer update, no cambia
    # versiones bloqueadas y no desactiva la política de advisories.
    composer dump-autoload \
        --no-interaction \
        --optimize

    php artisan service-store:check
}

verify_vite_manifest() {
    local manifest_path="$1"
    local label="$2"
    local policy="$3"

    node "${BOOTSTRAP_DIR}/verify-vite-manifest.mjs" \
        "${manifest_path}" \
        "" \
        "${policy}" \
        || {
            echo "Los assets Vite de ${label} no superaron la validación." >&2
            exit 1
        }
}

install_and_build_vite_project() {
    local project_directory="$1"
    local manifest_path="$2"
    local label="$3"
    local policy="$4"

    if [[ -f "${manifest_path}" ]] \
        && node "${BOOTSTRAP_DIR}/verify-vite-manifest.mjs" \
            "${manifest_path}" \
            "" \
            "${policy}" >/dev/null 2>&1; then

        log "Assets ${label} existentes y verificados."
        return
    fi

    [[ -f "${project_directory}/package.json" ]] \
        || {
            echo "Falta package.json para ${label}: ${project_directory}" >&2
            exit 1
        }

    log "Instalando dependencias frontend de ${label}..."

    (
        cd "${project_directory}"
        npm install --no-audit --no-fund
    )

    log "Construyendo assets Vite de ${label}..."

    (
        cd "${project_directory}"
        npm run build
    )

    verify_vite_manifest "${manifest_path}" "${label}" "${policy}"
}

install_frontend_dependencies() {
    log "Preparando bundles frontend completos de Bagisto..."

    install_and_build_vite_project \
        "${APP_DIR}" \
        "${APP_DIR}/public/build/manifest.json" \
        "Laravel raíz" \
        "javascript"

    install_and_build_vite_project \
        "${APP_DIR}/packages/Webkul/Shop" \
        "${APP_DIR}/public/themes/shop/default/build/manifest.json" \
        "Bagisto Shop" \
        "javascript-and-css"

    install_and_build_vite_project \
        "${APP_DIR}/packages/Webkul/Admin" \
        "${APP_DIR}/public/themes/admin/default/build/manifest.json" \
        "Bagisto Admin" \
        "javascript-and-css"

    php artisan optimize:clear
    php artisan cache:clear

    log "Bundles frontend raíz, Shop y Admin verificados."
}

ensure_public_storage() {
    log "Verificando almacenamiento público y media piloto..."

    mkdir -p "${APP_DIR}/storage/app/public"

    if [[ -e "${APP_DIR}/public/storage" ]] \
        && [[ ! -L "${APP_DIR}/public/storage" ]]; then

        rm -rf "${APP_DIR}/public/storage"
    fi

    if [[ ! -L "${APP_DIR}/public/storage" ]]; then
        php artisan storage:link
    fi

    [[ -L "${APP_DIR}/public/storage" ]] \
        || {
            echo "public/storage no quedó enlazado a storage/app/public." >&2
            exit 1
        }

    local media_file
    media_file="$(
        find "${APP_DIR}/storage/app/public" \
            -type f \
            -print \
            -quit
    )"

    [[ -n "${media_file}" ]] \
        || {
            echo "Bagisto no generó media piloto en storage/app/public." >&2
            exit 1
        }

    log "Almacenamiento público y media piloto verificados."
}

verify_database_contract() {
    log "Verificando base de datos previamente aprovisionada..."

    local attempts=0

    until mysql \
        --protocol=TCP \
        --host="${DB_HOST}" \
        --port="${DB_PORT}" \
        --user="${DB_USERNAME}" \
        --password="${DB_PASSWORD}" \
        --database="${DB_DATABASE}" \
        --execute="SELECT DATABASE(), CURRENT_USER();" \
        --silent >/dev/null 2>&1; do

        attempts=$((attempts + 1))

        if [[ "${attempts}" -gt 90 ]]; then
            echo "La base de datos preparada no está disponible." >&2
            exit 1
        fi

        sleep 2
    done
}

install_application() {
    if [[ -f "${INSTALL_MARKER}" ]]; then
        return
    fi

    log "Instalando Bagisto sobre la base preparada..."

    php artisan bagisto:install \
        --skip-env-check \
        --skip-admin-creation \
        --skip-github-star \
        --no-interaction

    php "${BOOTSTRAP_DIR}/create-admin.php"

    printf 'Bagisto is successfully installed.\n' \
        > "${APP_DIR}/storage/installed"

    printf 'JP Service Store installed.\n' \
        > "${INSTALL_MARKER}"

    php artisan optimize:clear
    php artisan service-store:check
}

main() {
    cd "${APP_DIR}"

    validate_environment
    materialize_bagisto
    apply_project_overlay
    write_application_env
    configure_public_origin
    prepare_directories
    install_php_dependencies
    register_service_store_package
    verify_database_contract
    install_application
    ensure_public_storage
    install_frontend_dependencies

    # Artisan y los instaladores anteriores se ejecutan como root. Se corrigen
    # nuevamente propietarios y modos justo antes de entregar el proceso a
    # Apache, cuyos workers ejecutan como www-data.
    normalize_runtime_permissions
    verify_runtime_permissions

    log "JP Service Store listo en ${APP_URL}"
    log "Administración: ${APP_URL}/${APP_ADMIN_URL}"

    exec "$@"
}

main "$@"
