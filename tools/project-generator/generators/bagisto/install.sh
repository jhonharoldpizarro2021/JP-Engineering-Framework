wait_for_service_store() {
    local attempts=0
    local health=""
    local container

    container="$(
        require_env_value "${RUNTIME_ENV}" "SERVICE_STORE_CONTAINER_NAME"
    )"

    until [[ "${health}" == "healthy" ]]; do
        attempts=$((attempts + 1))

        if [[ "${attempts}" -gt 360 ]]; then
            project_compose "${SERVICE_STORE_DIR}" logs app
            fail "JP Service Store no completó su instalación."
        fi

        health="$(
            docker inspect \
                --format '{{if .State.Health}}{{.State.Health.Status}}{{else}}starting{{end}}' \
                "${container}" 2>/dev/null || true
        )"

        sleep 5
    done
}

generate_service_store_after_database_ready() {
    copy_template_once \
        "${SERVICE_STORE_TEMPLATE}" \
        "${SERVICE_STORE_DIR}" \
        ".jpef-generated"

    if [[ ! -f "${SERVICE_STORE_DIR}/compose.yml" ]]; then
        render_service_store_compose
    fi

    log "Iniciando JP Service Store después de DATABASE_READY..."
    project_compose "${SERVICE_STORE_DIR}" up -d --build app
    wait_for_service_store

    log "JP Service Store disponible en http://localhost:8082"
    log "Admin disponible en http://localhost:8082/admin"
}
