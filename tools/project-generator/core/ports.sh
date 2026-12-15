# Shared TCP port allocation. No writes or Docker mutations.
# @function port_valid
# @params $1 decimal port; @return 0 valid, 1 invalid; no side effects.
# @principles SRP, Design by Contract
port_valid() { [[ ${1:-} =~ ^[0-9]{1,5}$ ]] && ((10#$1 >= 1 && 10#$1 <= 65535)); }

# @function port_host_free
# @params $1 validated port; @return 0 free, 1 unavailable, 2 probe unavailable.
# @related port_available; binds temporarily on Windows; Linux uses ss or Python.
# @principles SRP, DIP (probe boundary)
port_host_free() {
    local p=$1
    if command -v powershell.exe >/dev/null 2>&1; then
        powershell.exe -NoProfile -NonInteractive -Command "try { \$l=[System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Any,$p); \$l.Start(); \$l.Stop(); exit 0 } catch { exit 1 }" >/dev/null 2>&1
    elif command -v python3 >/dev/null 2>&1; then
        python3 -c 'import socket,sys; s=socket.socket(); s.bind(("0.0.0.0",int(sys.argv[1]))); s.close()' "$p" 2>/dev/null
    else
        printf 'No hay comprobador TCP disponible.\n' >&2; return 2
    fi
}

# @function port_reservations
# @params $1 project root, $2 runtime root; @return stdout numeric ports, nonzero on read error.
# @related port_available; reads generated short-syntax Compose mappings, including stopped projects.
# @principles SRP, CRP, DRY
port_reservations() {
    local root file files
    for root in "$1" "$2"; do
        [[ -d $root ]] || continue
        files=$(find "$root" -type f \( -name compose.yml -o -name admin-tools.yml -o -name docker-compose.yml \) -print) || return 2
        while IFS= read -r file; do
            [[ -n $file ]] || continue
            sed -nE 's/.*(127\.0\.0\.1:|0\.0\.0\.0:)([0-9]+):[0-9]+.*/\2/p; s/^[[:space:]]*-[[:space:]]*["\x27]?([0-9]+):[0-9]+.*/\1/p' "$file" || return 2
        done <<< "$files"
    done
}

# @function port_available
# @params $1 port, $2 published Docker mappings, $3 reserved ports (newline separated).
# @return 0 free, 1 busy/invalid, 2 probe failure; @related port_valid, port_host_free.
# @principles SRP, ISP, DRY
port_available() {
    port_valid "$1" || return 1
    grep -Eq "(^|[^0-9])${1}->" <<< "$2" && return 1
    grep -Fxq "$1" <<< "$3" && return 1
    port_host_free "$1"
}

# @function port_inventory
# @params none; reads PROJECTS_ROOT/RUNTIME_ROOT; @return 0 or 2 on discovery failure.
# @context sets caller-local published and reserved; no filesystem writes.
# @principles SRP, DRY
port_inventory() {
    published=$(docker ps --format '{{.Ports}}') || return 2
    reserved=$(port_reservations "$PROJECTS_ROOT" "${RUNTIME_ROOT:-}") || return 2
}

# @function custom_available_port
# @params $1 starting port; @return stdout first available port, 1 exhausted, 2 discovery error.
# @related port_inventory, port_available; shared by application and admin tools.
# @principles SRP, DRY, CRP
custom_available_port() {
    local candidate=$1 published reserved rc
    port_valid "$candidate" || return 1
    candidate=$((10#$candidate))
    port_inventory || return 2
    while ((candidate <= 65535)); do
        if port_available "$candidate" "$published" "$reserved"; then printf '%s\n' "$candidate"; return 0; else rc=$?; fi
        ((rc == 1)) || return "$rc"
        candidate=$((candidate+1))
    done
    return 1
}

# @function port_check_now
# @params $1 normalized port; @return same as port_available; refreshes inventory.
# @principles SRP, Fail Fast
port_check_now() {
    local published reserved
    port_inventory || return 2
    port_available "$1" "$published" "$reserved"
}

# @function prompt_http_port
# @params $1 initial search port; @return stdout selected normalized port or nonzero on EOF/error.
# @related custom_prompt, custom_available_port, port_check_now; interactive stderr prompts.
# @principles SRP, KISS, Fail Fast
prompt_http_port() {
    local suggested chosen rc
    while :; do
        suggested=$(custom_available_port "$1") || return 1
        chosen=$(custom_prompt 'Puerto HTTP local' "$suggested") || return 1
        if ! port_valid "$chosen"; then printf 'Puerto invalido.\n' >&2; continue; fi
        chosen=$((10#$chosen))
        if port_check_now "$chosen"; then printf '%s\n' "$chosen"; return 0; else rc=$?; fi
        ((rc == 1)) || return "$rc"
        printf 'Puerto %s ocupado o reservado; seleccione otro.\n' "$chosen" >&2
    done
}
