ensure_runtime_config() {
    mkdir -p "${RUNTIME_ROOT}" "${SHARED_RUNTIME}" "${SHARED_INITDB}"

    if [[ ! -f "${RUNTIME_ENV}" ]]; then
        local instance_id mysql_root_password
        local wordpress_db_password wordpress_admin_password
        local service_store_db_password service_store_admin_password
        local app_key

        instance_id="$(random_hex 4)"
        mysql_root_password="$(random_hex 20)"
        wordpress_db_password="$(random_hex 18)"
        wordpress_admin_password="$(random_hex 12)"
        service_store_db_password="$(random_hex 18)"
        service_store_admin_password="$(random_hex 12)"
        app_key="$(random_laravel_key)"

        cat > "${RUNTIME_ENV}" <<EOF
JPEF_GENERATOR_VERSION=${GENERATOR_VERSION}
JPEF_INSTANCE_ID=${instance_id}

SHARED_COMPOSE_PROJECT=jpef-${instance_id}-shared
SHARED_NETWORK_NAME=jpef_${instance_id}_shared_network
MYSQL_CONTAINER_NAME=jpef_${instance_id}_mysql
MYSQL_VOLUME_NAME=jpef_${instance_id}_mysql_data
PHPMYADMIN_CONTAINER_NAME=jpef_${instance_id}_phpmyadmin
MAILPIT_CONTAINER_NAME=jpef_${instance_id}_mailpit

MYSQL_ROOT_PASSWORD=${mysql_root_password}

WORDPRESS_COMPOSE_PROJECT=jpef-${instance_id}-wordpress
WORDPRESS_CONTAINER_NAME=jpef_${instance_id}_wordpress
WORDPRESS_VOLUME_NAME=jpef_${instance_id}_wordpress_data
WORDPRESS_PORT=8080
WORDPRESS_URL=http://localhost:8080
WORDPRESS_TITLE="Jhon Pizarro"
WORDPRESS_LOCALE=es_CO
WORDPRESS_DB_HOST=mysql:3306
WORDPRESS_DB_NAME=jpef_wordpress
WORDPRESS_DB_USER=jpef_wordpress
WORDPRESS_DB_PASSWORD=${wordpress_db_password}
WORDPRESS_ADMIN_USER=jhonadmin
WORDPRESS_ADMIN_PASSWORD=${wordpress_admin_password}
WORDPRESS_ADMIN_EMAIL=admin@example.test

SERVICE_STORE_COMPOSE_PROJECT=jpef-${instance_id}-service-store
SERVICE_STORE_CONTAINER_NAME=jpef_${instance_id}_service_store_app
SERVICE_STORE_VENDOR_VOLUME=jpef_${instance_id}_service_store_vendor
SERVICE_STORE_NODE_VOLUME=jpef_${instance_id}_service_store_node_modules
SERVICE_STORE_SHOP_NODE_VOLUME=jpef_${instance_id}_service_store_shop_node_modules
SERVICE_STORE_ADMIN_NODE_VOLUME=jpef_${instance_id}_service_store_admin_node_modules
SERVICE_STORE_STORAGE_VOLUME=jpef_${instance_id}_service_store_storage
SERVICE_STORE_CACHE_VOLUME=jpef_${instance_id}_service_store_cache
SERVICE_STORE_PORT=8082

APP_NAME="JP Service Store"
APP_ENV=local
APP_KEY=${app_key}
APP_DEBUG=false
BOOST_BROWSER_LOGS_WATCHER=false
APP_URL=http://localhost:8082
ASSET_URL=http://localhost:8082
APP_ADMIN_URL=admin
APP_TIMEZONE=America/Bogota
APP_LOCALE=es
APP_FALLBACK_LOCALE=es
APP_FAKER_LOCALE=es_CO
APP_CURRENCY=COP
APP_ALLOWED_LOCALES=es
APP_ALLOWED_CURRENCIES=COP
APP_MAINTENANCE_DRIVER=file

DB_CONNECTION=mysql
DB_HOST=mysql
DB_PORT=3306
DB_DATABASE=jpef_service_store
DB_USERNAME=jpef_service_store
DB_PASSWORD=${service_store_db_password}
DB_PREFIX=

SESSION_DRIVER=file
QUEUE_CONNECTION=sync
CACHE_STORE=file
FILESYSTEM_DISK=public

MAIL_MAILER=smtp
MAIL_HOST=mailpit
MAIL_PORT=1025
MAIL_USERNAME=null
MAIL_PASSWORD=null
MAIL_FROM_ADDRESS=no-reply@example.test
MAIL_FROM_NAME="JP Service Store"

ADMIN_NAME="JP Service Store Admin"
ADMIN_EMAIL=admin@example.test
ADMIN_PASSWORD=${service_store_admin_password}

VITE_APP_NAME="JP Service Store"

PHPMYADMIN_PORT=8081
MAILPIT_UI_PORT=8025
MAILPIT_SMTP_PORT=1025
EOF

        chmod 600 "${RUNTIME_ENV}"
    fi

    local stored_version
    stored_version="$(
        require_env_value "${RUNTIME_ENV}" "JPEF_GENERATOR_VERSION"
    )"

    [[ "${stored_version}" == "${GENERATOR_VERSION}" ]] \
        || fail "El runtime pertenece a la versión ${stored_version}. Use una copia limpia o ejecute reset conscientemente."

    validate_env_file_contract "${RUNTIME_ENV}" "canonical" true
    validate_canonical_semantics "${RUNTIME_ENV}"
}

render_shared_runtime() {
    ensure_runtime_config

    local shared_project shared_network mysql_container mysql_volume
    local phpmyadmin_container mailpit_container

    shared_project="$(
        require_env_value "${RUNTIME_ENV}" "SHARED_COMPOSE_PROJECT"
    )"
    shared_network="$(
        require_env_value "${RUNTIME_ENV}" "SHARED_NETWORK_NAME"
    )"
    mysql_container="$(
        require_env_value "${RUNTIME_ENV}" "MYSQL_CONTAINER_NAME"
    )"
    mysql_volume="$(
        require_env_value "${RUNTIME_ENV}" "MYSQL_VOLUME_NAME"
    )"
    phpmyadmin_container="$(
        require_env_value "${RUNTIME_ENV}" "PHPMYADMIN_CONTAINER_NAME"
    )"
    mailpit_container="$(
        require_env_value "${RUNTIME_ENV}" "MAILPIT_CONTAINER_NAME"
    )"

    sed \
        -e "s|__SHARED_COMPOSE_PROJECT__|${shared_project}|g" \
        -e "s|__SHARED_NETWORK_NAME__|${shared_network}|g" \
        -e "s|__MYSQL_CONTAINER_NAME__|${mysql_container}|g" \
        -e "s|__MYSQL_VOLUME_NAME__|${mysql_volume}|g" \
        -e "s|__PHPMYADMIN_CONTAINER_NAME__|${phpmyadmin_container}|g" \
        -e "s|__MAILPIT_CONTAINER_NAME__|${mailpit_container}|g" \
        "${SHARED_TEMPLATE}" > "${SHARED_COMPOSE}"

    write_env_projection \
        "${RUNTIME_ENV}" \
        "${SHARED_MYSQL_ENV}" \
        "mysql"

    render_database_init_sql
    render_project_runtime_envs
    validate_all_environment_files
}

render_database_init_sql() {
    local wordpress_db wordpress_user wordpress_password
    local service_db service_user service_password

    wordpress_db="$(
        require_env_value "${RUNTIME_ENV}" "WORDPRESS_DB_NAME"
    )"
    wordpress_user="$(
        require_env_value "${RUNTIME_ENV}" "WORDPRESS_DB_USER"
    )"
    wordpress_password="$(
        require_env_value "${RUNTIME_ENV}" "WORDPRESS_DB_PASSWORD"
    )"

    service_db="$(
        require_env_value "${RUNTIME_ENV}" "DB_DATABASE"
    )"
    service_user="$(
        require_env_value "${RUNTIME_ENV}" "DB_USERNAME"
    )"
    service_password="$(
        require_env_value "${RUNTIME_ENV}" "DB_PASSWORD"
    )"

    [[ "${wordpress_db}" =~ ^[a-z0-9_]+$ ]] \
        || fail "Nombre WordPress DB inválido."
    [[ "${wordpress_user}" =~ ^[a-z0-9_]+$ ]] \
        || fail "Usuario WordPress DB inválido."
    [[ "${service_db}" =~ ^[a-z0-9_]+$ ]] \
        || fail "Nombre Service Store DB inválido."
    [[ "${service_user}" =~ ^[a-z0-9_]+$ ]] \
        || fail "Usuario Service Store DB inválido."
    [[ "${wordpress_password}" =~ ^[a-f0-9]+$ ]] \
        || fail "Contraseña WordPress DB fuera del formato seguro."
    [[ "${service_password}" =~ ^[a-f0-9]+$ ]] \
        || fail "Contraseña Service Store DB fuera del formato seguro."

    cat > "${SHARED_INIT_SQL}" <<EOF
CREATE DATABASE IF NOT EXISTS \`${wordpress_db}\`
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

CREATE USER IF NOT EXISTS '${wordpress_user}'@'%'
    IDENTIFIED BY '${wordpress_password}';

ALTER USER '${wordpress_user}'@'%'
    IDENTIFIED BY '${wordpress_password}';

GRANT ALL PRIVILEGES
    ON \`${wordpress_db}\`.*
    TO '${wordpress_user}'@'%';

CREATE DATABASE IF NOT EXISTS \`${service_db}\`
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

CREATE USER IF NOT EXISTS '${service_user}'@'%'
    IDENTIFIED BY '${service_password}';

ALTER USER '${service_user}'@'%'
    IDENTIFIED BY '${service_password}';

GRANT ALL PRIVILEGES
    ON \`${service_db}\`.*
    TO '${service_user}'@'%';

FLUSH PRIVILEGES;
EOF

    chmod 600 "${SHARED_INIT_SQL}"
}

render_project_runtime_envs() {
    write_env_projection \
        "${RUNTIME_ENV}" \
        "${WORDPRESS_RUNTIME_ENV}" \
        "wordpress"

    write_env_projection \
        "${RUNTIME_ENV}" \
        "${SERVICE_STORE_RUNTIME_ENV}" \
        "service-store"
}

start_database_layer() {
    render_shared_runtime
    validate_ports

    log "Iniciando exclusivamente MySQL..."
    shared_compose up -d mysql

    wait_for_mysql_container_health
    verify_database_contracts

    log "Estado DATABASE_READY confirmado."
}

start_auxiliary_services() {
    log "Iniciando phpMyAdmin y Mailpit..."
    shared_compose up -d phpmyadmin mailpit
}

generate_target() {
    local target="$1"

    start_database_layer
    start_auxiliary_services

    case "${target}" in
        wordpress)
            generate_wordpress_after_database_ready
            ;;
        woocommerce)
            generate_wordpress_after_database_ready
            generate_woocommerce_demo
            ;;
        bagisto|service-store)
            generate_service_store_after_database_ready
            ;;
        all)
            generate_wordpress_after_database_ready
            generate_service_store_after_database_ready
            ;;
        *)
            fail "Proyecto inválido. Use wordpress, woocommerce, bagisto, service-store o all."
            ;;
    esac
}
