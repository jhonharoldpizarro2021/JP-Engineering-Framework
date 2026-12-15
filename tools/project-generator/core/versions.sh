# Use the official PHP Docker stable major alias, not a release API or a
# numerical sort of tags (which can select prereleases). Docker resolves it.
# @function resolve_php_version
# @purpose resolve php version.
# @params Sin posiciones detectadas; puede usar $@ o contexto.
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Consultar cuerpo para estado y efectos; no se presume pureza.
# @related Ver llamadas en el cuerpo.
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
resolve_php_version() {
    printf '%s\n' 8
}
