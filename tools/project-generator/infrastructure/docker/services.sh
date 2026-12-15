shared_compose() {
    docker compose \
        -f "${SHARED_COMPOSE}" \
        "$@"
}

project_compose() {
    local directory="$1"
    shift

    docker compose \
        -f "${directory}/compose.yml" \
        "$@"
}

show_status() {
    require_docker

    if [[ -f "${SHARED_COMPOSE}" ]]; then
        printf '\n=== Infraestructura compartida ===\n'
        shared_compose ps
    else
        printf '\nInfraestructura compartida: no generada.\n'
    fi

    if [[ -f "${WORDPRESS_DIR}/compose.yml" ]]; then
        printf '\n=== WordPress ===\n'
        project_compose "${WORDPRESS_DIR}" ps
    else
        printf '\nWordPress: no generado.\n'
    fi

    if [[ -f "${SERVICE_STORE_DIR}/compose.yml" ]]; then
        printf '\n=== JP Service Store ===\n'
        project_compose "${SERVICE_STORE_DIR}" ps
    else
        printf '\nJP Service Store: no generado.\n'
    fi
}

stop_all() {
    require_docker

    if [[ -f "${WORDPRESS_DIR}/compose.yml" ]]; then
        project_compose "${WORDPRESS_DIR}" down
    fi

    if [[ -f "${SERVICE_STORE_DIR}/compose.yml" ]]; then
        project_compose "${SERVICE_STORE_DIR}" down
    fi

    if [[ -f "${SHARED_COMPOSE}" ]]; then
        shared_compose down
    fi

    log "Ecosistema detenido. Los datos se conservaron."
}
