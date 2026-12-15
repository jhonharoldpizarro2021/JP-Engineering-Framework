# Shared contract for the single configuration flow. No secrets are printed.
# @function validate_profile
# @purpose validate profile.
# @params Sin posiciones detectadas; puede usar $@ o contexto.
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Consultar cuerpo para estado y efectos; no se presume pureza.
# @related Ver llamadas en el cuerpo.
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
validate_profile() {
    [[ $os =~ ^(trixie|bookworm|bullseye|alpine)$ && $web =~ ^(apache|nginx)$ && $php =~ ^(latest|[0-9]+\.[0-9]+(\.[0-9]+)?)$ && $dbver =~ ^[a-zA-Z0-9.]+$ && $port =~ ^[0-9]{1,5}$ && $memory =~ ^[0-9]{1,6}$ && $timeout =~ ^[0-9]{1,6}$ && $extensions =~ ^[a-zA-Z0-9_\ ]+$ ]] || fail 'Configuracion invalida'
    ((10#$port > 0 && 10#$port <= 65535)) || fail 'Puerto invalido'
    [[ $web != apache || $os != alpine ]] || fail 'PHP Apache oficial no ofrece Alpine; seleccione Nginx.'
    [[ $db != none || $mode == 1 ]] || fail 'No se puede importar SQL sin motor BD'
    [[ $db =~ ^(mysql|mariadb|postgres|none)$ ]] || fail 'Motor BD invalido'
    [[ $mode =~ ^[123]$ ]] || fail 'Modo SQL invalido'
    ((10#$memory > 0)) || fail 'memory_limit invalido'
    if [[ $mode == 2 ]]; then [[ -f $sql ]] || fail 'SQL no encontrado'; fi
    printf 'Contrato de perfil validado: PHP=%s, web=%s, BD=%s, puerto solicitado=%s\n' "$php" "$web" "$db" "$port"
}
