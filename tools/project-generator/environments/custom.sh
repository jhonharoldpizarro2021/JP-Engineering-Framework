# Motor comun de entornos Compose independientes.
# @function custom_prompt
# @purpose custom prompt.
# @params $1, $2
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Contexto Bash heredado del orquestador; revisar variables locales y globales.
# @related Ver llamadas en el cuerpo.
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
custom_prompt() {
    local label="$1" default="$2" value
    printf '%s [%s]: ' "$label" "$default" >&2
    IFS= read -r value || return 1
    printf '%s' "${value:-$default}"
}
# @function custom_compose
# @purpose custom compose.
# @params Sin posiciones detectadas; puede usar $@ o contexto.
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Contexto Bash heredado del orquestador; revisar variables locales y globales.
# @related custom_dir, custom_name
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
custom_compose() { (cd "$custom_dir" && JPEF_APP_IMAGE="${JPEF_APP_IMAGE:-$(cat image-tag 2>/dev/null || printf "jpef-local-php:pending")}" MSYS_NO_PATHCONV=1 docker compose -p "jp-custom-$custom_name" "$@"); }
# @function custom_select
# @purpose custom select.
# @params Sin posiciones detectadas; puede usar $@ o contexto.
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Contexto Bash heredado del orquestador; revisar variables locales y globales.
# @related custom_dir, custom_name, custom_prompt
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
custom_select() {
    custom_name=$(custom_prompt 'Nombre del entorno' 'cliente')
    [[ $custom_name =~ ^[a-z][a-z0-9-]{0,39}$ ]] || fail 'Nombre invalido (minusculas, numeros, guiones).'
    custom_dir="$PROJECTS_ROOT/custom/$custom_name"
}
# @function custom_environment
# @purpose Coordinar seleccion, configuracion y despacho del entorno.
# @params $1 opcional: target CLI; sin argumento abre menu de proyectos.
# @return Estado de la operacion delegada.
# @context Lee stdin, consulta Docker y conserva entornos existentes.
# @related custom_select, custom_prompt, validate_profile, custom_target, project_menu
# @principles KISS, DRY: una sola ruta; SRP parcial por contexto dinamico heredado.
custom_environment() {
    local os web php db dbver port memory timeout extensions target sql mode node password image ext base appcmd dbimage dbport dbvars dbhealth
    local requested_target="${1:-}"
    require_docker
    custom_select
    if [[ -f "$custom_dir/compose.yml" && -f "$custom_dir/.env" && -f "$custom_dir/project-target" ]]; then
        [[ $(custom_prompt 'Entorno existente: reutilizar configuracion y datos (s/n)' s) == s ]] || return 0
        custom_start; return
    fi
    [[ ! -e "$custom_dir" ]] || fail 'Directorio incompleto; no se sobrescribe.'
    local volumes
    volumes=$(docker volume ls --format '{{.Name}}') || fail 'No se pudieron consultar volumenes'
    if grep -Fxq "jp-custom-${custom_name}_dbdata" <<< "$volumes"; then
        local original="$custom_name" n=2
        while [[ -e "$PROJECTS_ROOT/custom/${original}-${n}" ]] || grep -Fxq "jp-custom-${original}-${n}_dbdata" <<< "$volumes"; do n=$((n+1)); done
        custom_name="${original}-${n}"
        custom_dir="$PROJECTS_ROOT/custom/$custom_name"
        printf 'Volumen anterior conservado. Nuevo entorno: %s\n' "$custom_name"
    fi
    printf 'Pulse Enter para aceptar cada valor propuesto o escriba uno nuevo.\n'
    os=$(custom_prompt 'Distribucion base PHP (trixie/bookworm/bullseye/alpine)' trixie)
    web=$(custom_prompt 'Servidor web (apache/nginx)' apache)
    php=$(custom_prompt 'Version PHP (latest o version exacta)' latest)
    db=$(custom_prompt 'Motor BD (mysql/mariadb/postgres/none)' mariadb)
    case "$db" in mysql) dbver=latest;; mariadb) dbver=latest;; postgres) dbver=17;; none) dbver=none;; *) fail 'Motor no soportado';; esac
    dbver=$(custom_prompt 'Version BD' "$dbver")
    port=$(prompt_http_port 8088) || fail 'No se pudo seleccionar puerto HTTP'
    memory=$(custom_prompt 'PHP memory_limit (MB)' 256)
    timeout=$(custom_prompt 'PHP max_execution_time (segundos)' 60)
    extensions=$(custom_prompt 'Extensiones PHP compilables (separadas por espacios; none para ninguna)' 'mysqli pdo_mysql')
    mode=$(custom_prompt 'BD: 1 vacia, 2 importar SQL, 3 escribir SQL de tablas/datos' 1)
    sql=''
    case "$mode" in 1) ;; 2) sql=$(custom_prompt 'Ruta SQL (Git Bash: /c/... o C:/...)' ''); [[ -f "$sql" ]] || fail 'SQL no encontrado';; 3) ;; *) fail 'Modo BD invalido';; esac
    validate_profile
    if [[ -n $requested_target ]]; then custom_target "$requested_target"; else project_menu; fi
}
# @function custom_target
# @purpose custom target.
# @params $1
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Contexto Bash heredado del orquestador; revisar variables locales y globales.
# @related custom_available_port, custom_dir, custom_prompt, custom_start, render_nginx_config, render_php_image, render_project_compose
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
custom_target() {
    local target
    case "$1" in wordpress) target=1;; woocommerce) target=2;; laravel) target=3;; bagisto|service-store) target=4;; php) target=5;; node) target=6;; environment) target=7;; existing) target=8;; *) fail 'Proyecto no soportado por motor unificado.';; esac
    jp_start_attempt_log "$target" "$custom_name"
    if [[ $target =~ ^[12]$ && $mode != 1 ]]; then fail 'El instalador demo WP/Woo requiere una BD nueva. No se modificará el SQL de una instalación existente.'; fi
    if [[ $target =~ ^[124]$ && ! $db =~ ^(mysql|mariadb)$ ]]; then fail 'Este proyecto requiere MySQL/MariaDB'; fi
    if [[ $target == 3 && $mode != 1 ]]; then fail 'Laravel nuevo requiere una BD vacia. Importar datos existentes se reserva para la siguiente fase; no se modifica el SQL.'; fi
    if [[ $target == 6 ]]; then node=$(custom_prompt 'Version Node.js' 22); [[ $node =~ ^[0-9]+(\.[0-9]+)*$ ]] || fail 'Version Node invalida'; fi
    if [[ $target == 8 ]]; then base=$(custom_prompt 'Directorio del codigo existente' ''); [[ -d $base ]] || fail 'Directorio no encontrado'; fi
    if [[ $target == 4 ]]; then
        [[ $php != latest ]] || php=8.3
        [[ $php =~ ^8\.(3|4)(\.[0-9]+)?$ ]] || fail 'Bagisto requiere PHP 8.3 o 8.4 en esta candidata.'
        [[ $mode == 1 ]] || fail 'La instalación demo de Bagisto requiere una BD nueva. Se conserva el SQL seleccionado.'
        printf 'Bagisto v2.3.19 usará PHP %s y calendar.\n' "$php"
    fi
    if [[ $target != 6 && $php == latest ]]; then php=$(resolve_php_version); printf 'PHP automatico: imagen oficial estable de la rama %s; Docker resolvera la version.\n' "$php"; fi
    port_check_now "$port" || fail 'Puerto HTTP ya no disponible; vuelva a crear el entorno.'
    printf 'Puerto HTTP asignado: %s\n' "$port"
    prepare_project_files
    create_project_credentials
    render_php_image
    prepare_application_files
    render_project_compose
    render_nginx_config
    printf '%s\n' "$target" > "$custom_dir/project-target"
    if [[ $target =~ ^[12]$ ]]; then
        : > "$custom_dir/.jpef-custom-wp"
        [[ $mode != 1 ]] || : > "$custom_dir/.jpef-demo-requested"
    fi
    printf 'Entorno generado: %s\n' "$custom_dir"
    if [[ $(custom_prompt 'Construir e iniciar ahora (s/n)' s) == s ]]; then custom_start; fi
}
# @function custom_laravel_install
# @purpose Prepare or recognize Laravel before publishing an HTTP port.
# @params None; uses the app service and project directory from custom_compose.
# @return 0 when artisan, autoload and the public entry point are present; nonzero otherwise.
# @context A temporary container uses the real project mount without starting Apache or Nginx.
# @related custom_compose, custom_start, custom_laravel_verify_http
custom_laravel_install() {
    printf '[Laravel 1/3] Preparando la aplicación sin abrir el puerto web...\n'
    custom_compose run --rm --no-deps -T --pull never --entrypoint sh app -ec '
        app=$1
        ready() {
            test -f "$1/composer.json" && test -f "$1/artisan" &&
                test -f "$1/vendor/autoload.php" && test -f "$1/public/index.php"
        }
        if ready "$app"; then
            printf "%s\n" "Laravel ya preparado; Composer no se ejecuta."
            exit 0
        fi
        if [ -n "$(find "$app" -mindepth 1 -maxdepth 1 -print -quit)" ]; then
            printf "%s\n" "Laravel incompleto o carpeta no vacia; archivos conservados. Use un nuevo entorno." >&2
            exit 1
        fi
        work=$(mktemp -d /tmp/jpef-laravel.XXXXXX)
        publish= copy_pid=
        trap '\''if [ -n "$copy_pid" ]; then kill "$copy_pid" 2>/dev/null || :; wait "$copy_pid" 2>/dev/null || :; fi; rm -rf -- "$work"; if [ -n "$publish" ]; then rm -rf -- "$publish"; fi'\'' EXIT
        trap "exit 1" HUP INT TERM
        printf "%s\n" "Laravel: Composer extrae en Linux; maximo 4 procesos y 900 s por proceso."
        cd "$work"
        if ! COMPOSER_PROCESS_TIMEOUT=900 COMPOSER_MAX_PARALLEL_PROCESSES=4 \
            composer create-project --no-interaction --prefer-dist laravel/laravel project; then
            printf "%s\n" "Laravel: Composer no termino; no se publicaron archivos. Revise el error anterior." >&2
            exit 1
        fi
        if ! ready "$work/project"; then
            printf "%s\n" "Laravel incompleto tras Composer; no se publicaron archivos." >&2
            exit 1
        fi
        cd "$work/project"
        # The Composer skeleton creates SQLite by default. Only for NEW projects
        # generated with a database selector, write the selected connection
        # into the application .env before running mandatory migrations.
        # Existing installs return above and keep their database unchanged.
        selected=${JPEF_LARAVEL_DB:-none}
        case "$selected" in
          none)
            printf "%s\n" "Laravel: BD local SQLite (sin servicio de BD externo)."
            ;;
          mysql|mariadb|postgres)
            driver=$selected
            dbport=3306
            if [ "$selected" = postgres ]; then driver=pgsql; dbport=5432; fi
            # MariaDB uses its dedicated Laravel connection when supported.
            # The pinned skeleton may expose only the MySQL connection in older versions.
            if [ "$driver" = mariadb ] && ! grep -q "mariadb" config/database.php; then driver=mysql; fi
            test -n "${JPEF_LARAVEL_PASSWORD:-}"
            test -f .env
            sed -i -E "/^[[:space:]#]*(DB_CONNECTION|DB_HOST|DB_PORT|DB_DATABASE|DB_USERNAME|DB_PASSWORD|DB_URL)=/d" .env
            printf "\nDB_CONNECTION=%s\nDB_HOST=db\nDB_PORT=%s\nDB_DATABASE=app\nDB_USERNAME=app\nDB_PASSWORD=%s\n" "$driver" "$dbport" "$JPEF_LARAVEL_PASSWORD" >> .env
            printf "Laravel: preparando BD seleccionada (%s).\n" "$selected"
            # Wait for the actual application credential and database, not just
            # the container status. Do not show connection credentials/errors.
            i=0
            until timeout 5s php -r "try { new PDO(\"$([ "$driver" = pgsql ] && printf pgsql || printf mysql):host=db;port=$dbport;dbname=app\", \"app\", getenv(\"JPEF_LARAVEL_PASSWORD\")); } catch (Throwable \$error) { exit(1); }"; do
              i=$((i+1))
              if [ "$i" -ge 30 ]; then printf "%s\n" "Laravel: la BD seleccionada no responde; no se publicaron archivos." >&2; exit 1; fi
              printf "Laravel: esperando BD (%s/30).\n" "$i"
              sleep 2
            done
            ;;
          *) printf "%s\n" "Laravel: motor de BD no reconocido." >&2; exit 1;;
        esac
        php artisan migrate --force --no-interaction
        # The only SQLite file removed is the starter copy in this disposable
        # NEW staging directory, after the selected server migration succeeds.
        if [ "$selected" != none ]; then rm -f database/database.sqlite; fi
        printf "Laravel: migraciones verificadas en %s.\n" "$selected"
        cd "$work"
        publish=$(mktemp -d "$app/.jpef-laravel.XXXXXX")
        printf "%s\n" "Laravel: publicando archivos en la carpeta del proyecto; puede tardar en Windows."
        # Copy across the host mount with a bounded wait and elapsed time, not an invented percent.
        timeout 900s cp -R "$work/project/." "$publish/" &
        copy_pid=$!
        copy_started=$(date +%s)
        next_report=10
        while kill -0 "$copy_pid" 2>/dev/null; do
            sleep 1
            elapsed=$(($(date +%s)-copy_started))
            if [ "$elapsed" -ge "$next_report" ] && kill -0 "$copy_pid" 2>/dev/null; then
                printf "Laravel: copiando archivos; %s s transcurridos.\n" "$elapsed"
                next_report=$((elapsed+10))
            fi
        done
        copy_rc=0
        wait "$copy_pid" || copy_rc=$?
        copy_pid=
        if [ "$copy_rc" -ne 0 ]; then
            printf "Laravel: no se completó la copia al proyecto (código %s).\n" "$copy_rc" >&2
            exit "$copy_rc"
        fi
        printf "%s\n" "Laravel: copia completa; verificando archivos y permisos antes de publicar."
        ready "$publish"
        chown -R www-data:www-data "$publish/storage" "$publish/bootstrap/cache"
        chown www-data:www-data "$publish/database"
        if [ -f "$publish/database/database.sqlite" ]; then chown www-data:www-data "$publish/database/database.sqlite"; fi
        chmod -R u+rwX,g+rwX "$publish/storage" "$publish/bootstrap/cache"
        chmod u+rwX,g+rwX "$publish/database"
        if [ -f "$publish/database/database.sqlite" ]; then chmod u+rwX,g+rwX "$publish/database/database.sqlite"; fi
        # Publish the HTTP entry point last; do not overwrite any existing files.
        promote() {
            source=$1
            destination=$app/${source##*/}
            mv -nT -- "$source" "$destination"
            if [ -e "$source" ] || [ -L "$source" ]; then
                printf "%s\n" "Laravel: archivo preexistente conservado; no se completo la publicacion." >&2
                return 1
            fi
        }
        for source in "$publish"/* "$publish"/.[!.]* "$publish"/..?*; do
            [ -e "$source" ] || [ -L "$source" ] || continue
            [ "$source" != "$publish/public" ] || continue
            promote "$source"
        done
        promote "$publish/public"
        ready "$app"
        printf "%s\n" "Laravel preparado: artisan, autoload y entrada web verificados."
    ' sh /var/www/html
}

# @function custom_laravel_verify_http
# @purpose Confirm the public Laravel entry point after the real web service starts.
# @params None; reads the local port from the project's compose.yml.
# @return 0 only for a successful curl request with HTTP 200; 1 with diagnostics otherwise.
# @context No data changes; a slow first response is allowed without hiding persistent app errors.
# @related custom_start, custom_compose, custom_laravel_install
custom_laravel_verify_http() {
    local port origin code attempt rc started limit
    port=$(sed -n 's/.*127\.0\.0\.1:\([0-9]*\):80.*/\1/p' "$custom_dir/compose.yml" | head -1)
    [[ $port =~ ^[0-9]+$ ]] || { printf 'Laravel: no se encontró el puerto HTTP local.\n' >&2; return 1; }
    command -v curl >/dev/null || { printf 'Laravel: falta curl para verificar HTTP.\n' >&2; return 1; }
    origin="http://127.0.0.1:$port"
    started=$SECONDS
    for ((attempt=1; attempt<=3; attempt++)); do
        limit=30; [[ $attempt != 1 ]] || limit=90
        printf '[Laravel 3/3] Comprobando portada (intento %s/3, hasta %s s)...\n' "$attempt" "$limit"
        rc=0
        code=$(curl --noproxy '*' -sS --connect-timeout 5 --max-time "$limit" -o /dev/null -w '%{http_code}' "$origin/") || rc=$?
        if [[ $rc == 0 && $code == 200 ]]; then
            printf 'Laravel verificado por HTTP: %s/ (HTTP 200)\n' "$origin"
            return 0
        fi
        printf 'Laravel: intento %s, HTTP %s, curl %s, %s s transcurridos.\n' "$attempt" "${code:-000}" "$rc" "$((SECONDS-started))" >&2
        # Retry startup/transport only; a real 404 or PHP 500 must stay a visible failure.
        case "${code:-000}" in
            000|502|503|504) ;;
            200) [[ $rc == 28 ]] || break;;
            *) break;;
        esac
        [[ $attempt == 3 ]] || sleep 2
    done
    printf 'Laravel no responde correctamente en %s/ (HTTP %s, curl %s). Datos conservados.\n' "$origin" "${code:-000}" "$rc" >&2
    custom_compose logs --no-color --tail=35 app >&2 || true
    if custom_compose config --services | grep -qx web; then
        custom_compose logs --no-color --tail=20 web >&2 || true
    fi
    return 1
}

# @function custom_start
# @purpose custom start.
# @params Sin posiciones detectadas; puede usar $@ o contexto.
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Contexto Bash heredado del orquestador; revisar variables locales y globales.
# @related custom_bootstrap, custom_compose, custom_dir, custom_install_wordpress, custom_name, custom_normalize_wp_permissions, custom_prompt, custom_tools_start, custom_verify_http, require_docker
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
custom_start() {
    local target
    target=$(cat "$custom_dir/project-target")
    jp_start_attempt_log "$target" "$custom_name"
    require_docker
    command -v timeout >/dev/null || fail "Falta timeout de Git Bash"
    unset JPEF_APP_IMAGE
    custom_compose config -q
    jpef_prepare_images "$target"
    if [[ -n ${JPEF_APP_IMAGE:-} ]]; then printf '%s\n' "$JPEF_APP_IMAGE" > "$custom_dir/image-tag"; fi
    if grep -q 'jpef-package-cache-v2' "$custom_dir/compose.yml"; then
        docker volume inspect jpef-package-cache-v2 >/dev/null 2>&1 || docker volume create --label org.jpef.scope=download-cache jpef-package-cache-v2 >/dev/null
    fi
    if [[ $target =~ ^[12]$ && ( -f "$custom_dir/.jpef-setup-ready" || ! -f "$custom_dir/.jpef-custom-wp" ) ]]; then
        custom_compose up -d --no-build --pull never
    elif [[ $target =~ ^[12]$ ]]; then
        printf '[2/4] Iniciando BD y servicios de instalacion...\n'
        custom_compose up -d --no-build --pull never db
        if [[ $target == 2 ]]; then custom_compose up -d --no-build --pull never redis; fi
        custom_bootstrap=1
        # A single persistent bootstrap container avoids repeated Compose run overhead.
        custom_compose stop app
        MSYS_NO_PATHCONV=1 docker rm -f "jp-custom-$custom_name-bootstrap" >/dev/null 2>&1 || true
        custom_compose run -d --no-deps --name "jp-custom-$custom_name-bootstrap" --entrypoint sleep app infinity || fail 'No se pudo iniciar instalador; revise si existe un bootstrap anterior'
        trap 'MSYS_NO_PATHCONV=1 docker rm -f "jp-custom-$custom_name-bootstrap" >/dev/null 2>&1 || true' EXIT
        printf '[3/4] Instalando WordPress y componentes...\n'
        custom_install_wordpress "$target"
        custom_normalize_wp_permissions
        MSYS_NO_PATHCONV=1 docker rm -f "jp-custom-$custom_name-bootstrap"
        trap - EXIT
        custom_bootstrap=0
        custom_compose up -d --no-build --pull never
        if custom_compose config --services | grep -qx web; then
            custom_compose exec -T -u nginx web sh -c 'test -x /var/www/html && test -r /var/www/html/index.php && test -r /var/www/html/wp-includes/js/jquery/jquery.min.js' || fail 'Nginx no puede leer el volumen WordPress; revise permisos. Datos conservados.'
        fi
        : > "$custom_dir/.jpef-setup-ready"
        printf '[4/4] Verificando HTTP...\n'
    elif [[ $target == 3 ]]; then
        if grep -Eq '^      JPEF_LARAVEL_DB: (mysql|mariadb|postgres)$' "$custom_dir/compose.yml"; then
            printf '[Laravel] Iniciando solamente la BD seleccionada...\n'
            custom_compose up -d --no-build --pull never db || fail 'No se pudo iniciar la BD de Laravel.'
        fi
        custom_laravel_install || fail 'No se pudo preparar Laravel; no se inició el servidor web.'
        printf '[Laravel 2/3] Iniciando el servidor web...\n'
        custom_compose up -d --no-build --pull never || fail 'No se pudo iniciar el servidor de Laravel.'
    else
        custom_compose up -d --no-build --pull never
    fi
    case "$target" in
      1|2) custom_verify_http;;
      3) custom_laravel_verify_http || fail 'Laravel no superó la comprobación HTTP; revise el log.';;
      4) local bagisto_port bagisto_origin
         bagisto_port=$(sed -n 's/.*127\.0\.0\.1:\([0-9]*\):80.*/\1/p' "$custom_dir/compose.yml" | head -1)
         bagisto_origin="http://127.0.0.1:$bagisto_port"
         custom_bagisto_preflight_http "$bagisto_origin" || fail 'Bagisto: puerto local no disponible; no se inició la instalación.'
         custom_bagisto_install || fail 'No se pudo preparar el paquete Bagisto.'
         custom_bagisto_initialize "$bagisto_origin" || fail 'Bagisto no superó la inicialización; datos conservados.';;
    esac
    custom_compose ps
    printf 'Servicios iniciados.\n'
    custom_tools_offer
}
# Read exact Compose ownership before deleting anything. Unverifiable orphans are inventory-only.
custom_cleanup_list() {
    require_docker
    printf '%s\n' 'Candidatos por etiqueta (solo inventario; no verifica propiedad):'
    docker ps -a --filter 'label=com.docker.compose.project' \
        --format '{{.Names}}|{{.Label "com.docker.compose.project"}}|{{.Label "com.docker.compose.project.working_dir"}}' |
        awk -F '|' '$2 ~ /^jp-custom-/'
    docker volume ls --filter 'label=com.docker.compose.project' \
        --format '{{.Name}}|{{.Label "com.docker.compose.project"}}' |
        awk -F '|' '$2 ~ /^jp-custom-/'
}

custom_cleanup_path() {
    local p=$1
    if command -v cygpath >/dev/null 2>&1; then p=$(cygpath -am "$p") || return 1; p=${p,,}; fi
    printf '%s\n' "$p"
}

custom_cleanup_plan() {
    local ids volumes networks id row service config cwd name own kind v
    local expected_dir expected_config links
    [[ -d "$custom_dir" && -f "$custom_dir/compose.yml" && -f "$custom_dir/.env" && -f "$custom_dir/project-target" ]] ||
        fail 'No hay entorno generado en este clon. Use listar-pruebas; los huérfanos no se borran.'
    [[ $(cd -P -- "$custom_dir" && pwd -P) == "$custom_dir" ]] ||
        fail 'Ruta de entorno no canónica; no se borra.'
    # Bagisto creates one known internal application link. rm -rf removes
    # the link itself; do not accept arbitrary symlinks or Windows junctions.
    local expected_link="$custom_dir/app/public/storage" approved_link='' link_target
    if [[ $(<"$custom_dir/project-target") == 4 && -L "$expected_link" ]]; then
        link_target=$(readlink -- "$expected_link") || return 1
        case "$link_target" in
            /var/www/html/storage/app/public|../storage/app/public) approved_link="$expected_link";;
        esac
    fi
    links=$(find -P "$custom_dir" \
        \( \( -type l ! -path "$approved_link" \) -o -name .git -o -name .gitmodules \) -print -quit) ||
        fail 'No se pudo verificar la carpeta.'
    [[ -z "$links" ]] || fail 'Carpeta con enlaces o repositorio; no se borra.'
    if command -v cygpath >/dev/null 2>&1; then
        command -v powershell.exe >/dev/null 2>&1 || fail 'No se pudo verificar enlaces de Windows.'
        local windows_approved=''
        if [[ -n "$approved_link" ]]; then windows_approved=$(cygpath -aw "$approved_link") || return 1; fi
        JPEF_CLEANUP_PATH="$(cygpath -aw "$custom_dir")" JPEF_CLEANUP_LINK="$windows_approved" powershell.exe -NoProfile -NonInteractive -Command \
            '$ErrorActionPreference="Stop"; $root=Get-Item -Force -LiteralPath $env:JPEF_CLEANUP_PATH; if ($root.Attributes -band [IO.FileAttributes]::ReparsePoint) {exit 1}; $links=Get-ChildItem -Force -LiteralPath $root.FullName -Recurse -Attributes ReparsePoint | Where-Object { $_.FullName -ne $env:JPEF_CLEANUP_LINK -or $_.LinkType -ne "SymbolicLink" }; if ($links) {exit 1}' ||
            fail 'Carpeta con puntos de reanálisis o verificación incompleta; no se borra.'
    fi
    expected_dir=$(custom_cleanup_path "$custom_dir") || return 1
    expected_config=$(custom_cleanup_path "$custom_dir/compose.yml") || return 1
    ids=$(docker ps -aq --filter "label=com.docker.compose.project=$project") || return 1
    volumes=$(docker volume ls -q --filter "label=com.docker.compose.project=$project") || return 1
    networks=$(docker network ls -q --no-trunc --filter "label=com.docker.compose.project=$project") || return 1
    [[ -n "$ids" || ( -z "$volumes" && -z "$networks" ) ]] ||
        fail 'No hay contenedores que vinculen los recursos con este clon; no se borran.'
    cleanup_ids=() cleanup_volumes=() cleanup_networks=()
    for id in $ids; do
        [[ $id =~ ^[a-f0-9]{12,64}$ ]] || fail 'Identificador de contenedor inesperado.'
        row=$(docker inspect --type container --format '{{.Name}}|{{index .Config.Labels "com.docker.compose.project"}}|{{index .Config.Labels "com.docker.compose.service"}}|{{index .Config.Labels "com.docker.compose.project.working_dir"}}|{{index .Config.Labels "com.docker.compose.project.config_files"}}' "$id") || return 1
        IFS='|' read -r name own service cwd config <<< "$row"
        [[ -n "$cwd" && -n "$config" && "$config" != *,* && $own == "$project" &&
           $service =~ ^(app|db|web|redis)$ && $name == "/$project-$service-1" &&
           $(custom_cleanup_path "$cwd") == "$expected_dir" &&
           $(custom_cleanup_path "$config") == "$expected_config" ]] ||
            fail 'Contenedor ajeno o Compose ambiguo; no se borra nada.'
        cleanup_ids+=("$id")
    done
    for v in $volumes; do
        row=$(docker volume inspect --format '{{index .Labels "com.docker.compose.project"}}|{{index .Labels "com.docker.compose.volume"}}' "$v") || return 1
        IFS='|' read -r own kind <<< "$row"
        [[ $own == "$project" && $kind =~ ^(dbdata|wpdata|bagisto-views)$ && $v == "${project}_$kind" ]] ||
            fail 'Volumen no reconocido; no se borra nada.'
        cleanup_volumes+=("$v")
    done
    for id in $networks; do
        [[ $id =~ ^[a-f0-9]{12,64}$ ]] || fail 'Identificador de red inesperado.'
        row=$(docker network inspect --format '{{.Name}}|{{index .Labels "com.docker.compose.project"}}|{{index .Labels "com.docker.compose.network"}}' "$id") || return 1
        [[ "$row" == "${project}_default|$project|default" ]] || fail 'Red no reconocida; no se borra nada.'
        cleanup_networks+=("$id")
    done
}

custom_cleanup() {
    local project answer before after id
    local -a cleanup_ids cleanup_volumes cleanup_networks
    custom_select || return 1
    [[ $custom_name != jhonpizarro && $custom_name != jhonpizarro-* ]] ||
        fail 'Entorno permanente protegido; no se borra.'
    require_docker
    project="jp-custom-$custom_name"
    custom_cleanup_plan || return 1
    before=$(declare -p cleanup_ids cleanup_volumes cleanup_networks)
    printf '%s\n' 'El borrado elimina los datos de este entorno de prueba.'
    printf 'Proyecto Compose: %s\nCarpeta: %s\nContenedores: %s\nVolúmenes: %s\nRedes: %s\n' \
        "$project" "$custom_dir" "${cleanup_ids[*]}" "${cleanup_volumes[*]}" "${cleanup_networks[*]}"
    printf 'Escriba exactamente BORRAR PRUEBA %s para confirmar: ' "$custom_name" >&2
    IFS= read -r answer || return 0
    [[ $answer == "BORRAR PRUEBA $custom_name" ]] || { printf '%s\n' 'Cancelado. No se borró nada.'; return 0; }
    custom_cleanup_plan || return 1
    after=$(declare -p cleanup_ids cleanup_volumes cleanup_networks)
    [[ "$before" == "$after" ]] || fail 'Los recursos cambiaron; vuelva a revisar el plan.'
    for id in "${cleanup_ids[@]}"; do docker rm -f "$id" || return 1; done
    for id in "${cleanup_volumes[@]}"; do docker volume rm "$id" || return 1; done
    for id in "${cleanup_networks[@]}"; do docker network rm "$id" || return 1; done
    rm -rf -- "$custom_dir" || return 1
    printf 'Entorno de prueba eliminado: %s. Imágenes, caché y logs conservados.\n' "$custom_name"
}

# @function custom_manage
# @purpose custom manage.
# @params $1
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Contexto Bash heredado del orquestador; revisar variables locales y globales.
# @related custom_compose, custom_dir, custom_select, custom_start, custom_tools_show, custom_tools_start, custom_tools_stop, require_docker
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
custom_manage() {
    case "$1" in borrar-prueba) custom_cleanup; return;; listar-pruebas) custom_cleanup_list; return;; esac
    custom_select
    [[ -f "$custom_dir/compose.yml" ]] || fail 'Entorno no encontrado'
    case "$1" in up) custom_start;; status) require_docker; custom_compose ps;; down) require_docker; custom_tools_stop; custom_compose down;; tools-up) require_docker; custom_tools_start;; tools-down) require_docker; custom_tools_stop;; access) require_docker; custom_tools_show;; *) fail 'Use environment up/status/down';; esac
}

# @function custom_app
# @purpose custom app.
# @params Sin posiciones detectadas; puede usar $@ o contexto.
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Contexto Bash heredado del orquestador; revisar variables locales y globales.
# @related custom_bootstrap, custom_compose, custom_name
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
custom_app() {
    if [[ ${custom_bootstrap:-0} == 1 ]]; then
        MSYS_NO_PATHCONV=1 docker exec -i "jp-custom-$custom_name-bootstrap" "$@"
    else
        custom_compose exec -T app "$@"
    fi
}
# @function custom_wp
# @purpose custom wp.
# @params $1, $2
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Contexto Bash heredado del orquestador; revisar variables locales y globales.
# @related custom_bootstrap, custom_dir, custom_name
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
custom_wp() {
    printf "[WP-CLI] %s %s\n" "$1" "${2:-}" >&2
    if [[ ${custom_bootstrap:-0} == 1 ]]; then
        MSYS_NO_PATHCONV=1 timeout 900s docker exec -i "jp-custom-$custom_name-bootstrap" wp --allow-root --path=/var/www/html "$@"
    else
        (cd "$custom_dir" && MSYS_NO_PATHCONV=1 timeout 900s docker compose -p "jp-custom-$custom_name" exec -T app wp --allow-root --path=/var/www/html "$@")
    fi
}
