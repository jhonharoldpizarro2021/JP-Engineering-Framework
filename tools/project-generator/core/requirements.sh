# @function require_docker
# @purpose require docker.
# @params Sin posiciones detectadas; puede usar $@ o contexto.
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Consultar cuerpo para estado y efectos; no se presume pureza.
# @related Ver llamadas en el cuerpo.
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
require_docker() {
    command -v docker >/dev/null 2>&1 \
        || fail "Docker CLI no está disponible en el PATH de Git Bash."

    # En Windows, el launcher C:\Windows\System32\bash.exe abre WSL y
    # puede resolver otro Docker CLI/socket. Fijamos el contexto de Docker
    # Desktop para que todas las operaciones de este proceso usen el daemon
    # que el usuario ya tiene activo.
    if docker context ls --format '{{.Name}}' 2>/dev/null | grep -Fxq 'desktop-linux'; then
        export DOCKER_CONTEXT=desktop-linux
    fi

    local retry
    while ! docker info >/dev/null 2>&1; do
        printf 'Docker no responde. Abre Docker Desktop y espera a que inicie.\n' >&2
        [[ -t 0 ]] || fail 'Docker no responde y no hay terminal para reintentar.'
        printf 'Enter: reintentar; 0: volver al menú/salir: ' >&2
        IFS= read -r retry || exit 1
        [[ $retry != 0 ]] || exit 1
    done

    docker compose version >/dev/null 2>&1 \
        || fail "Docker Compose v2 no está disponible."
}

# @function docker_exec_linux
# @purpose docker exec linux.
# @params Sin posiciones detectadas; puede usar $@ o contexto.
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Consultar cuerpo para estado y efectos; no se presume pureza.
# @related Ver llamadas en el cuerpo.
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
docker_exec_linux() {
    # Git Bash/MSYS2 convierte argumentos que parecen rutas POSIX antes de
    # entregarlos a docker.exe. Esto puede transformar rutas internas como
    # /var/www/html en rutas del host Windows. La conversión se desactiva para
    # cualquier operación dentro de un contenedor Linux.
    MSYS_NO_PATHCONV=1 docker exec "$@"
}

# @function host_path_for_docker
# @purpose host path for docker.
# @params $1
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Consultar cuerpo para estado y efectos; no se presume pureza.
# @related Ver llamadas en el cuerpo.
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
host_path_for_docker() {
    # Docker CLI necesita una ruta del host: Windows en Git Bash y POSIX
    # nativa en Linux/macOS. No depender de cygpath fuera de Windows.
    local host_path="$1"
    if command -v cygpath >/dev/null 2>&1; then
        cygpath -w "${host_path}"
    else
        printf '%s\n' "${host_path}"
    fi
}

# @function doctor
# @purpose doctor.
# @params Sin posiciones detectadas; puede usar $@ o contexto.
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Consultar cuerpo para estado y efectos; no se presume pureza.
# @related Ver llamadas en el cuerpo.
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
doctor() {
    local failed=0
    printf '\nJP Project Generator — Diagnóstico del entorno\n'
    printf '%s\n' '----------------------------------------------'

    printf '[PASS] Bash: %s\n' "$(bash --version | head -n 1)"

    if ! command -v docker >/dev/null 2>&1; then
        printf '%s\n' '[BLOCKED] Docker CLI no está instalado o no está en PATH.'
        failed=1
    else
        printf '[PASS] Docker CLI: %s\n' "$(docker --version 2>&1)"
        if docker context ls --format '{{.Name}}' 2>/dev/null | grep -Fxq 'desktop-linux'; then
            export DOCKER_CONTEXT=desktop-linux
            printf '%s\n' '[INFO] Contexto Docker Desktop seleccionado: desktop-linux.'
        else
            printf '[INFO] Contexto Docker activo: %s\n' "$(docker context show 2>/dev/null || printf 'desconocido')"
        fi
        if docker info >/dev/null 2>&1; then
            printf '%s\n' '[PASS] Docker Engine responde.'
        else
            printf '%s\n' '[BLOCKED] Docker CLI existe, pero Docker Engine no responde. Revise Docker Desktop y WSL2.'
            failed=1
        fi
        if docker compose version >/dev/null 2>&1; then
            printf '[PASS] %s\n' "$(docker compose version 2>&1)"
        else
            printf '%s\n' '[FAIL] Docker Compose v2 no está disponible.'
            failed=1
        fi
    fi

    if [[ "${OSTYPE:-}" == msys* || "${OSTYPE:-}" == cygwin* ]]; then
        printf '%s\n' '[INFO] Shell Windows detectado (Git Bash/MSYS/Cygwin).'
        if command -v cygpath >/dev/null 2>&1; then
            printf '%s\n' '[PASS] cygpath disponible para convertir rutas del host.'
        else
            printf '%s\n' '[WARN] cygpath no disponible; se usará la ruta POSIX entregada al Docker CLI.'
        fi
        if command -v wsl.exe >/dev/null 2>&1; then
            printf '[INFO] %s\n' "$(wsl.exe --status 2>&1 | tr -d '\000\r' | sed -n '1p')"
        fi
    elif grep -qi microsoft /proc/version 2>/dev/null; then
        printf '%s\n' '[INFO] Entorno WSL detectado.'
    else
        printf '%s\n' '[INFO] Sistema POSIX detectado.'
    fi

    if [[ "${failed}" -eq 0 ]]; then
        printf '%s\n' '[PASS] Requisitos básicos disponibles.'
    else
        printf '%s\n' '[BLOCKED] Corrija los requisitos indicados antes de generar proyectos.'
    fi
    return "${failed}"
}
