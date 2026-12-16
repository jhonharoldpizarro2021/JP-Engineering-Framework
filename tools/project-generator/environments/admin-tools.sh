# Optional sidecars in the existing Compose project; no application recreation.
# @function custom_tools_compose
# @purpose custom tools compose.
# @params Sin posiciones detectadas; puede usar $@ o contexto.
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Consultar cuerpo para estado y efectos; no se presume pureza.
# @related custom_compose
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
custom_tools_compose() { custom_compose -f compose.yml -f admin-tools.yml "$@"; }
# @function custom_tools_show
# @purpose custom tools show.
# @params Sin posiciones detectadas; puede usar $@ o contexto.
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Consultar cuerpo para estado y efectos; no se presume pureza.
# @related custom_dir, custom_tools_compose
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
custom_tools_show() {
    printf 'Credenciales BD: %s/.env (DB_PASSWORD); usuario app, host db\n' "$custom_dir"
    [[ ! -f "$custom_dir/admin-credentials.txt" ]] || printf 'WordPress: %s/admin-credentials.txt\n' "$custom_dir"
    [[ ! -f "$custom_dir/pgadmin-credentials.txt" ]] || printf 'pgAdmin: %s/pgadmin-credentials.txt\n' "$custom_dir"
    [[ ! -f "$custom_dir/admin-tools.yml" ]] || { custom_tools_compose ps; sed -n 's/.*127.0.0.1:\([0-9]*\):[0-9]*.*/http:\/\/127.0.0.1:\1\//p' "$custom_dir/admin-tools.yml"; }
}
# An optional UI is not evidence that the underlying service is down.
custom_tools_offer() {
    local answer
    while :; do
        printf 'Iniciar herramientas gráficas de BD/Redis (s/n) [s]: ' >&2
        if ! IFS= read -r answer; then
            printf 'Herramientas gráficas omitidas: no se recibió respuesta. El entorno sigue activo.\n'
            return 0
        fi
        answer=${answer//[[:space:]]/}
        case "${answer,,}" in
            ''|s|si|sí)
                if ! custom_tools_start; then
                    printf 'No todas las herramientas gráficas quedaron disponibles. El entorno sigue activo.\n' >&2
                    jp_print_error_log
                fi
                return 0;;
            n|no)
                printf 'Herramientas gráficas omitidas. El entorno sigue activo.\n'
                return 0;;
            *) printf 'Respuesta no reconocida. Escribe s o n.\n' >&2;;
        esac
    done
}

custom_tool_wait_http() {
    local url="$1" attempt code
    for ((attempt=1;attempt<=15;attempt++)); do
        code=$(curl -s --max-time 2 -o /dev/null -w '%{http_code}' "$url") || code=000
        [[ $code == 2[0-9][0-9] || $code == 3[0-9][0-9] ]] && return 0
        [[ $attempt == 15 ]] || sleep 2
    done
    printf 'Último HTTP: %s\n' "$code" >&2
    return 1
}

# @function custom_tools_start
# @purpose custom tools start.
# @params Sin posiciones detectadas; puede usar $@ o contexto.
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Consultar cuerpo para estado y efectos; no se presume pureza.
# @related custom_available_port, custom_compose, custom_dir, custom_tools_compose, custom_tools_show
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
custom_tools_start() {
    local services engine port secret tool state=0 label internal endpoint url
    local -a selected=()
    services=$(custom_compose config --services) || return 1
    if [[ ! -f "$custom_dir/admin-tools.yml" ]]; then
        local tmp="$custom_dir/admin-tools.yml.tmp"
        printf 'services:\n' > "$tmp"
        if grep -qx db <<< "$services"; then
            engine=$(sed -n 's/^    image: \(mysql\|mariadb\|postgres\):.*/\1/p' "$custom_dir/compose.yml" | head -1)
            port=$(custom_available_port 8100) || return 1
            case "$engine" in
                mysql|mariadb) printf '  phpmyadmin:\n    image: phpmyadmin:latest\n    environment:\n      PMA_HOST: db\n      PMA_PORT: "3306"\n    ports: ["127.0.0.1:%s:80"]\n' "$port" >> "$tmp";;
                postgres) secret=$(od -An -N20 -tx1 /dev/urandom | tr -d ' \n'); (umask 077; printf 'Email: admin@example.test\nPassword: %s\n' "$secret" > "$custom_dir/pgadmin-credentials.txt"); printf '  pgadmin:\n    image: dpage/pgadmin4:latest\n    environment:\n      PGADMIN_DEFAULT_EMAIL: admin@example.test\n      PGADMIN_DEFAULT_PASSWORD: "%s"\n    ports: ["127.0.0.1:%s:80"]\n    volumes: ["pgadmin_data:/var/lib/pgadmin"]\n' "$secret" "$port" >> "$tmp";;
                *) printf 'Motor BD no reconocido.\n' >&2; rm -f "$tmp"; return 1;;
            esac
        fi
        if grep -qx redis <<< "$services"; then
            port=$(custom_available_port 8200) || return 1
            # Avoid a duplicate if the DB tool exhausted its initial range.
            while grep -q "127.0.0.1:$port:" "$tmp"; do port=$(custom_available_port "$((port+1))") || return 1; done
            printf '  redisinsight:\n    image: redis/redisinsight:latest\n    ports: ["127.0.0.1:%s:5540"]\n    volumes: ["redisinsight_data:/data"]\n' "$port" >> "$tmp"
        fi
        if ! grep -Eq '^  (phpmyadmin|pgadmin|redisinsight):' "$tmp"; then rm -f "$tmp"; printf 'No hay BD ni Redis para administrar.\n'; return 0; fi
        if grep -Eq '^  (pgadmin|redisinsight):' "$tmp"; then
            printf 'volumes:\n' >> "$tmp"
            if grep -q '^  pgadmin:' "$tmp"; then printf '  pgadmin_data: {}\n' >> "$tmp"; fi
            if grep -q '^  redisinsight:' "$tmp"; then printf '  redisinsight_data: {}\n' >> "$tmp"; fi
        fi
        mv "$tmp" "$custom_dir/admin-tools.yml"
    fi
    for tool in phpmyadmin pgadmin redisinsight; do if grep -q "^  $tool:" "$custom_dir/admin-tools.yml"; then selected+=("$tool"); fi; done
    if ! custom_tools_compose config -q; then
        printf 'Configuración de herramientas gráficas inválida; no se inició ninguna.\n' >&2
        return 1
    fi
    for tool in "${selected[@]}"; do
        case "$tool" in
            phpmyadmin) label=phpMyAdmin; internal=80;;
            pgadmin) label=pgAdmin; internal=80;;
            redisinsight) label='Redis Insight'; internal=5540;;
        esac
        printf 'Iniciando %s...\n' "$label"
        if ! custom_tools_compose up -d --no-deps --no-build "$tool"; then
            printf '%s: no se pudo iniciar el contenedor.\n' "$label" >&2
            state=1
            continue
        fi
        endpoint=$(custom_tools_compose port "$tool" "$internal") || endpoint=
        endpoint=${endpoint%$'\r'}
        if [[ ! $endpoint =~ ^127\.0\.0\.1:[0-9]+$ ]]; then
            printf '%s: contenedor iniciado, pero no se encontró el puerto local.\n' "$label" >&2
            state=1
            continue
        fi
        url="http://$endpoint/"
        if custom_tool_wait_http "$url"; then
            printf '%s listo: %s\n' "$label" "$url"
            if [[ $tool == redisinsight ]]; then printf 'Redis Insight: agregar conexión redis:6379.\n'; fi
        else
            printf '%s: contenedor iniciado, pero %s todavía no responde correctamente.\n' "$label" "$url" >&2
            state=1
        fi
    done
    custom_tools_show
    return "$state"
}
# @function custom_tools_stop
# @purpose custom tools stop.
# @params Sin posiciones detectadas; puede usar $@ o contexto.
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Consultar cuerpo para estado y efectos; no se presume pureza.
# @related custom_dir, custom_tools_compose
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
custom_tools_stop() {
    local tool; local -a selected=()
    [[ -f "$custom_dir/admin-tools.yml" ]] || return 0
    for tool in phpmyadmin pgadmin redisinsight; do if grep -q "^  $tool:" "$custom_dir/admin-tools.yml"; then selected+=("$tool"); fi; done
    ((${#selected[@]})) || return 0
    custom_tools_compose stop "${selected[@]}"
}
