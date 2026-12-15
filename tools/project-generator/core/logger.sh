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
    exit 1
}
