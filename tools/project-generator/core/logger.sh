# @function log
# @purpose log.
# @params $1
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Consultar cuerpo para estado y efectos; no se presume pureza.
# @related Ver llamadas en el cuerpo.
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
log() {
    printf '\n[JP Framework] %s\n' "$1"
}

# @function fail
# @purpose fail.
# @params $1
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Consultar cuerpo para estado y efectos; no se presume pureza.
# @related Ver llamadas en el cuerpo.
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
fail() {
    printf '\n[JP Framework] ERROR: %s\n' "$1" >&2
    jp_print_error_log
    exit 1
}

jp_print_error_log() {
    [[ -z ${JP_LOG_FILE:-} ]] || printf 'Log del error: %s\n' "$JP_LOG_FILE" >&2
}

# La sesión conserva el menú y sus diagnósticos. Cada intento identificado
# tiene además un archivo independiente con su salida estándar y de errores.
jp_start_attempt_log() {
    local target="$1" client="$2" technology path
    [[ -z ${jp_attempt_log_open:-} ]] || return 0
    case "$target" in
        1) technology=wordpress;; 2) technology=woocommerce;; 3) technology=laravel;;
        4) technology=bagisto;; 5) technology=php;; 6) technology=node;;
        7) technology=entorno;; 8) technology=php-existente;;
        *) return 0;;
    esac
    [[ $client =~ ^[a-z][a-z0-9-]{0,39}$ ]] || return 1
    mkdir -p "$FRAMEWORK_ROOT/logs"
    path=$(mktemp "$FRAMEWORK_ROOT/logs/$technology-$client-$(date +%Y%m%d-%H%M%S)-XXXXXXXX.log")
    export JP_LOG_FILE="$path"
    jp_attempt_log_open=1
    exec > >(tee -a "$path") 2>&1
    printf 'Log del intento: %s\n' "$path"
    trap 'jp_print_error_log' ERR
}
