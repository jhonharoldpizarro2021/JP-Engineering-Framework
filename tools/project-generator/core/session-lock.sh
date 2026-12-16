# One generator session per local account, shared by its different checkouts.
jp_session_lock_acquire() {
    local root
    if [[ -n ${LOCALAPPDATA:-} ]] && command -v cygpath >/dev/null 2>&1; then
        root=$(cygpath -u "$LOCALAPPDATA")/JPEF
    else
        root=${XDG_RUNTIME_DIR:-"${HOME:?No se encuentra la carpeta del usuario}/.cache"}/jpef
    fi
    mkdir -p -- "$root" || return 1
    jp_session_lock="$root/generador.activo"
    if ! mkdir -- "$jp_session_lock" 2>/dev/null; then
        if [[ -d $jp_session_lock ]]; then
            printf 'El generador ya esta abierto. Cierra la otra sesion para continuar.\n' >&2
            printf 'Si ya cerraste todas las sesiones tras un cierre forzado, revisa el bloqueo: %s\n' "$jp_session_lock" >&2
        else
            printf 'No se pudo crear el bloqueo del generador: %s\n' "$jp_session_lock" >&2
        fi
        return 1
    fi
}

jp_session_lock_release() {
    [[ -z ${jp_session_lock:-} ]] || rmdir -- "$jp_session_lock"
}
