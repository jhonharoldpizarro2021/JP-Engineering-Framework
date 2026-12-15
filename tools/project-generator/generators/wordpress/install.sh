wp_cli() {
    # `docker compose run` reemplaza el CMD de la imagen. La imagen
    # `wordpress:cli` tiene un entrypoint que finalmente ejecuta los argumentos
    # recibidos; por ello el binario `wp` debe enviarse explícitamente.
    # Convertimos la ruta host para Docker (Windows en Git Bash, POSIX en
    # Linux/macOS) y desactivamos MSYS para conservar rutas internas Linux.
    local compose_file_host
    compose_file_host="$(host_path_for_docker "${WORDPRESS_DIR}/compose.yml")" \
        || fail "No se pudo resolver la ruta Compose de WordPress."
    MSYS_NO_PATHCONV=1 docker compose -f "${compose_file_host}" \
        run --rm wp-cli wp "$@"
}

wait_for_wordpress_files() {
    local attempts=0
    local wordpress_container
    local container_state

    wordpress_container="$(
        require_env_value "${RUNTIME_ENV}" "WORDPRESS_CONTAINER_NAME"
    )"

    # El entrypoint oficial copia primero WordPress y después genera
    # wp-config.php a partir de WORDPRESS_*.
    #
    # La comprobación se ejecuta dentro de sh para que Git Bash no convierta
    # /var/www/html en una ruta del host Windows.
    until docker_exec_linux "${wordpress_container}" \
        sh -ec '
            test -s /var/www/html/wp-includes/version.php
            test -s /var/www/html/wp-config.php
        ' >/dev/null 2>&1; do

        attempts=$((attempts + 1))

        container_state="$(
            docker inspect \
                --format '{{.State.Status}}' \
                "${wordpress_container}" 2>/dev/null || true
        )"

        if [[ "${container_state}" == "exited" ]] \
            || [[ "${container_state}" == "dead" ]]; then
            project_compose "${WORDPRESS_DIR}" logs wordpress
            fail "El contenedor WordPress se detuvo antes de completar su preparación."
        fi

        if [[ "${attempts}" -gt 120 ]]; then
            project_compose "${WORDPRESS_DIR}" logs wordpress
            fail "WordPress copió sus archivos, pero el generador no pudo confirmar wp-config.php."
        fi

        sleep 2
    done

    log "Archivos y configuración de WordPress verificados."
}

install_wordpress() {
    local url title locale admin_user admin_password admin_email

    url="$(require_env_value "${RUNTIME_ENV}" "WORDPRESS_URL")"
    title="$(require_env_value "${RUNTIME_ENV}" "WORDPRESS_TITLE")"
    locale="$(require_env_value "${RUNTIME_ENV}" "WORDPRESS_LOCALE")"
    admin_user="$(
        require_env_value "${RUNTIME_ENV}" "WORDPRESS_ADMIN_USER"
    )"
    admin_password="$(
        require_env_value "${RUNTIME_ENV}" "WORDPRESS_ADMIN_PASSWORD"
    )"
    admin_email="$(
        require_env_value "${RUNTIME_ENV}" "WORDPRESS_ADMIN_EMAIL"
    )"

    wait_for_wordpress_files

    log "Verificando configuración WP-CLI..."

    # `wp db check` no es un readiness probe apropiado para este flujo:
    # delega en el binario externo `mysqlcheck`, mientras que la capa de base de
    # datos ya fue verificada con el cliente oficial mysql:8.4 antes de
    # DATABASE_READY. Aquí validamos que WP-CLI cargue el wp-config real.
    wp_cli config get DB_HOST --type=constant >/dev/null

    wp_cli config get DB_NAME --type=constant >/dev/null

    if wp_cli core is-installed >/dev/null 2>&1; then

        log "WordPress ya estaba instalado. No se modifica la base de datos."
    else
        log "Instalando WordPress..."

        if ! wp_cli core install \
            --url="${url}" \
            --title="${title}" \
            --admin_user="${admin_user}" \
            --admin_password="${admin_password}" \
            --admin_email="${admin_email}" \
            --locale="${locale}" \
            --skip-email; then

            project_compose "${WORDPRESS_DIR}" logs wordpress
            fail "WP-CLI no pudo completar la instalación de WordPress."
        fi
    fi

    if ! wp_cli core is-installed >/dev/null 2>&1; then

        project_compose "${WORDPRESS_DIR}" logs wordpress
        fail "WordPress no quedó instalado después de ejecutar WP-CLI."
    fi

    if ! wp_cli language core is-installed "${locale}" >/dev/null 2>&1; then

        wp_cli language core install "${locale}" --activate
    fi

    wp_cli option get siteurl >/dev/null

    log "Instalación y acceso WordPress verificados."
}

generate_wordpress_after_database_ready() {
    copy_template_once \
        "${WORDPRESS_TEMPLATE}" \
        "${WORDPRESS_DIR}" \
        ".jpef-generated"

    if [[ ! -f "${WORDPRESS_DIR}/compose.yml" ]]; then
        render_wordpress_compose
    fi

    log "Iniciando WordPress después de DATABASE_READY..."
    project_compose "${WORDPRESS_DIR}" up -d wordpress
    install_wordpress

    log "WordPress disponible en http://localhost:8080"
}
