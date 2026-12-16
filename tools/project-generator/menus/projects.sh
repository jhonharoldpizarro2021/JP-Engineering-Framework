# @function interactive_menu
# @purpose Presentar un unico flujo de creacion y acceso a administracion.
# @params Ninguno; lee stdin.
# @return Estado de la operacion seleccionada; 0 al salir.
# @context Interfaz interactiva; no configura ni ejecuta Docker directamente.
# @related doctor, custom_environment, environment_management_menu
# @principles SRP, KISS, SoC: delega operaciones a sus responsables.
interactive_menu() {
    local choice
    while ! doctor; do
        printf 'Enter: reintentar diagnóstico; 0: salir: ' >&2
        IFS= read -r choice || return 1
        [[ $choice != 0 ]] || return 0
    done
    while true; do
        printf '\nCONFIGURACION DEL ENTORNO\n1) Crear nuevo entorno\n2) Administrar entorno existente\n0) Salir\n'
        read -r -p 'Seleccione: ' choice || return 0
        case "$choice" in
            1) JP_MENU_CHILD=1 bash "$SCRIPT_DIR/jp" --operation create || printf "Operación fallida; revisa el log. Puedes volver a intentar.\n";;
            2) JP_MENU_CHILD=1 bash "$SCRIPT_DIR/jp" --operation manage || printf "Operación fallida; revisa el log. Puedes volver a intentar.\n";;
            0) return 0;;
            *) printf 'Opcion invalida.\n';;
        esac
    done
}

# @function environment_management_menu
# @purpose Seleccionar una operacion de administracion.
# @params Ninguno; lee stdin.
# @return Estado de custom_manage o 0 al cancelar.
# @context No modifica archivos directamente.
# @related custom_manage
# @principles SRP, SoC: separa seleccion de ejecucion.
environment_management_menu() {
    local action
    read -r -p 'Accion (up/status/down/tools-up/tools-down/access/listar-pruebas/borrar-prueba; 0 cancelar): ' action || return 0
    case "$action" in
        0) return 0;;
        up|status|down|tools-up|tools-down|access|listar-pruebas|borrar-prueba) custom_manage "$action";;
        *) fail 'Accion invalida';;
    esac
}

# Unico menu de proyectos, posterior a la configuracion.
# @function project_menu
# @purpose project menu.
# @params Sin posiciones detectadas; puede usar $@ o contexto.
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Consultar cuerpo para estado y efectos; no se presume pureza.
# @related custom_manage, custom_target
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
project_menu() {
    local choice target
    while true; do
        printf '\nJP ENGINEERING FRAMEWORK — PROJECT GENERATOR v%s\n' "$GENERATOR_VERSION"
        printf '%s\n' '3) Generar WordPress' '4) Generar WooCommerce con datos demo' '5) Generar JP Service Store / Bagisto' '7) Consultar estado' '8) Detener entorno (conserva datos)' '9) Ayuda CLI' '10) Laravel [sin validar]' '11) PHP [sin validar]' '12) Node.js [sin validar]' '13) Solo entorno [sin validar]' '14) Código PHP existente [sin validar]' '0) Salir'
        read -r -p 'Seleccione una opción: ' choice || return 0
        case "$choice" in
            3) target=wordpress;; 4) target=woocommerce;; 5) target=bagisto;;
            7) custom_manage status; continue;; 8) custom_manage down; continue;;
            9) usage; continue;; 10) target=laravel;; 11) target=php;; 12) target=node;; 13) target=environment;; 14) target=existing;;
            0) return 0;; *) printf 'Opción no válida.\n'; continue;;
        esac
        custom_target "$target"
        return
    done
}
