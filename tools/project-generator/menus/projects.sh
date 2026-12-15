interactive_menu() {
    local choice
    printf "\nCONFIGURACION DEL ENTORNO\n1) Entorno predeterminado\n2) Entorno Docker personalizado\n3) Administrar entorno existente\n4) Generadores clasicos (compatibilidad)\n0) Salir\n"
    read -r -p "Seleccione: " choice || return 0
    case "$choice" in 2) custom_environment custom; return;; 3) read -r -p "Accion (up/status/down/tools-up/tools-down/access): " choice; custom_manage "$choice"; return;; 1) custom_environment default; return;; 4) legacy_menu; return;; 0) return;; *) fail "Opcion invalida";; esac
}

legacy_menu() {
    local profile=default choice
    while true; do
        printf '\nJP ENGINEERING FRAMEWORK — PROJECT GENERATOR v%s\n' "${GENERATOR_VERSION}"
        printf '%s\n' '1) Diagnosticar requisitos (doctor)'
        printf '%s\n' '2) Validar configuración de entorno'
        printf '%s\n' '3) Generar WordPress'
        printf '%s\n' '4) Generar WooCommerce con datos demo'
        printf '%s\n' '5) Generar JP Service Store / Bagisto'
        printf '%s\n' '6) Generar WordPress + Bagisto'
        printf '%s\n' '7) Consultar estado'
        printf '%s\n' '8) Detener entornos (conserva datos)'
        printf '%s\n' '9) Ayuda CLI'
        if [[ $profile == custom ]]; then printf '%s\n' '10) Laravel' '11) PHP' '12) Node.js' '13) Solo entorno' '14) Codigo PHP existente'; fi
        printf '%s\n' '0) Salir'
        read -r -p 'Seleccione una opción: ' choice || return 0
        case "${choice}" in
            1) doctor || true ;;
            2) if [[ $profile == custom ]]; then printf "Perfil personalizado: validacion al generar.\n"; else validate_all_environment_files; fi ;;
            3) if [[ $profile == custom ]]; then custom_target wordpress; return; else require_docker; generate_target wordpress; fi ;;
            4) if [[ $profile == custom ]]; then custom_target woocommerce; return; else require_docker; generate_target woocommerce; fi ;;
            5) if [[ $profile == custom ]]; then custom_target bagisto; return; else require_docker; generate_target bagisto; fi ;;
            6) if [[ $profile == custom ]]; then custom_target all; return; else require_docker; generate_target all; fi ;;
            7) if [[ $profile == custom ]]; then custom_manage status; else show_status; fi ;;
            8) if [[ $profile == custom ]]; then custom_manage down; else stop_all; fi ;;
            9) usage ;;
            10|11|12|13|14) if [[ $profile == custom ]]; then case $choice in 10) custom_target laravel;; 11) custom_target php;; 12) custom_target node;; 13) custom_target environment;; 14) custom_target existing;; esac; return; fi ;;
            0) return 0 ;;
            *) printf '%s\n' 'Opción no válida.' ;;
        esac
    done
}


# Both profiles enter this exact menu and dispatch the same target functions.
project_menu() {
    local choice target
    while true; do
        printf '\nJP ENGINEERING FRAMEWORK — PROJECT GENERATOR v%s\n' "$GENERATOR_VERSION"
        printf '%s\n' '1) Diagnosticar requisitos (doctor)' '2) Validar configuración de entorno' '3) Generar WordPress' '4) Generar WooCommerce con datos demo' '5) Generar JP Service Store / Bagisto' '6) WordPress + Bagisto (solo generador clasico por ahora)' '7) Consultar estado' '8) Detener entorno (conserva datos)' '9) Ayuda CLI' '10) Laravel' '11) PHP' '12) Node.js' '13) Solo entorno' '14) Codigo PHP existente' '0) Salir'
        read -r -p 'Seleccione una opción: ' choice || return 0
        case "$choice" in
            1) doctor || true; continue;;
            2) validate_profile; continue;;
            3) target=wordpress;; 4) target=woocommerce;; 5) target=bagisto;;
            6) printf 'Combinacion no disponible en el motor comun; use generadores clasicos.\n'; continue;;
            7) custom_manage status; continue;; 8) custom_manage down; continue;;
            9) usage; continue;; 10) target=laravel;; 11) target=php;; 12) target=node;; 13) target=environment;; 14) target=existing;;
            0) return 0;; *) printf 'Opción no válida.\n'; continue;;
        esac
        validate_profile
        custom_target "$target"
        return
    done
}
