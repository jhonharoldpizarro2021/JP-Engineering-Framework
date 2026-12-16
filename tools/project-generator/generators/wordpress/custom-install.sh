# @function wait_project_database
# @purpose wait project database.
# @params Sin posiciones detectadas; puede usar $@ o contexto.
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Contexto Bash heredado del orquestador; revisar variables locales y globales.
# @related custom_compose, custom_dir, custom_name
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
wait_project_database() {
    printf 'Comprobando conexion MariaDB/MySQL desde app...\n'
    for ((i=1;i<=20;i++)); do
        printf 'BD: intento %s/20\n' "$i"
        rc=0
        result=$( (cd "$custom_dir" && MSYS_NO_PATHCONV=1 timeout 15s docker exec -i "jp-custom-$custom_name-bootstrap" php -r 'mysqli_report(MYSQLI_REPORT_OFF); $c=mysqli_init(); $c->options(MYSQLI_OPT_CONNECT_TIMEOUT,5); if (!@$c->real_connect(getenv("DB_HOST"),getenv("DB_USERNAME"),getenv("DB_PASSWORD"),getenv("DB_DATABASE"))) { fwrite(STDERR,"MYSQL_ERRNO=".mysqli_connect_errno()." ".mysqli_connect_error().PHP_EOL); exit(1); } echo "BD conectada".PHP_EOL;') 2>&1) || rc=$?
        printf '%s\n' "$result"
        if ((rc == 0)); then break; fi
        if [[ $result == *MYSQL_ERRNO=1045* || $result == *MYSQL_ERRNO=1044* ]]; then
            fail 'Credenciales rechazadas. No se modifican usuarios ni volumenes. Recupere el .env original o cree otro entorno.'
        fi
        sleep 2
    done
    if ((i>20)); then custom_compose ps >&2; custom_compose logs --tail=60 db app >&2; fail 'BD no disponible; revise errores anteriores. Datos conservados.'; fi
}

# WP-CLI prints "Downloading" even when no archive is transferred.
jpef_report_wordpress_package() {
    local output="$1" line version=
    while IFS= read -r line; do
        case "$line" in
            "[Paquete WordPress] versión oficial "*) version=${line##* };;
        esac
    done <<< "$output"
    if [[ -n $version && $output == *"Using cached file "* ]]; then
        printf 'Reutilizando WordPress %s desde el caché local.\n' "$version"
    elif [[ -n $version && $output == *"Downloading WordPress "* ]]; then
        printf 'WordPress %s descargado por Internet.\n' "$version"
    else
        printf 'Paquete de WordPress preparado.\n'
    fi
    while IFS= read -r line; do
        case "$line" in
            "Downloading WordPress "*|"Using cached file "*|"Success: WordPress downloaded.") ;;
            *) printf '%s\n' "$line";;
        esac
    done <<< "$output"
}

# @function ensure_wordpress_core
# @purpose ensure wordpress core.
# @params Sin posiciones detectadas; puede usar $@ o contexto.
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Contexto Bash heredado del orquestador; revisar variables locales y globales.
# @related custom_app, custom_wp
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
ensure_wordpress_core() {
    printf 'Verificando integridad del nucleo WordPress...\n'
    if ! custom_wp core verify-checksums; then
        local package_output
        printf 'Preparando el núcleo de WordPress; se conservan wp-content y wp-config.php...\n'
        if ! package_output=$(custom_app sh -s 2>&1 <<'JPEF_CORE'
set -eu
d=$(mktemp -d)
trap 'rm -rf "$d"' EXIT
v=$(php -d default_socket_timeout=20 -r '
    $j=json_decode(file_get_contents("https://api.wordpress.org/core/version-check/1.7/"),true);
    foreach (($j["offers"]??[]) as $o) {
        if (($o["response"]??"")==="upgrade" && ($o["locale"]??"")==="en_US"
            && preg_match("/^[0-9]+[.][0-9]+([.][0-9]+)?$/D",$o["current"]??"")) {
            echo $o["current"]; exit(0);
        }
    }
    exit(1);
')
echo "[Paquete WordPress] versión oficial $v"
timeout 900s wp --allow-root core download --version="$v" --locale=en_US --path="$d" --skip-content
wp --allow-root --path="$d" core verify-checksums --version="$v" --locale=en_US
cp -a "$d/." /var/www/html/
echo 'Paquete verificado; núcleo copiado'
JPEF_CORE
        ); then
            printf '%s\n' "$package_output" >&2
            fail 'No se pudo preparar o verificar el paquete de WordPress'
        fi
        if [[ -n ${JP_LOG_FILE:-} && -f $JP_LOG_FILE ]]; then
            { printf '\n[WP-CLI: salida original del paquete]\n%s\n' "$package_output"; } >> "$JP_LOG_FILE"
        fi
        jpef_report_wordpress_package "$package_output"
        custom_wp core verify-checksums || fail 'Nucleo WordPress incompleto; no se ejecutara core install'
    fi
    custom_app test -r /var/www/html/wp-settings.php || fail 'wp-settings.php ausente'
    custom_app sh -c 'chown -R www-data:www-data /var/www/html' || fail 'No se pudieron ajustar permisos WordPress'
}

# @function ensure_wordpress_configuration
# @purpose ensure wordpress configuration.
# @params Sin posiciones detectadas; puede usar $@ o contexto.
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Contexto Bash heredado del orquestador; revisar variables locales y globales.
# @related custom_app, custom_dir, custom_name, custom_wp
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
ensure_wordpress_configuration() {
    if ! custom_app test -f /var/www/html/wp-config.php; then
        printf "Configurando WordPress...\n"
        custom_wp config create --dbname=app --dbuser=app --dbpass="$password" --dbhost=db || fail "Configuracion WordPress fallida"
    fi
    if ! custom_wp core is-installed; then
        local adminpass
        adminpass=$(od -An -N16 -tx1 /dev/urandom | tr -d ' \n')
        printf 'Usuario: admin\nClave: %s\n' "$adminpass" > "$custom_dir/admin-credentials.txt"
        printf "Instalando WordPress...\n"
        custom_wp core install --url="$base_url" --title="JP $custom_name" --admin_user=admin --admin_password="$adminpass" --admin_email=admin@example.test --skip-email || fail "Instalacion WordPress fallida"
    fi
    custom_app sh -c 'chown -R www-data:www-data /var/www/html' || fail "Permisos WordPress fallidos"
    custom_app test -r /var/www/html/index.php || fail 'index.php ausente o ilegible'
    custom_wp core is-installed || fail 'WordPress no instalado'
    custom_wp eval 'global $wpdb; if (!$wpdb->get_var("SELECT 1")) WP_CLI::error("DB unavailable");'
    custom_wp option update home "$base_url" || fail 'No se pudo configurar home'
    custom_wp option update siteurl "$base_url" || fail 'No se pudo configurar siteurl'
    custom_wp config set WP_HOME "$base_url" || fail 'No se pudo configurar WP_HOME'
    custom_wp config set WP_SITEURL "$base_url" || fail 'No se pudo configurar WP_SITEURL'
}

# @function ensure_wordpress_theme
# @purpose ensure wordpress theme.
# @params Sin posiciones detectadas; puede usar $@ o contexto.
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Contexto Bash heredado del orquestador; revisar variables locales y globales.
# @related custom_app, custom_wp
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
ensure_wordpress_theme() {
    printf 'Verificando tema activo y registro PHP...\n'
    custom_wp config set WP_DEBUG true --raw || fail 'No se pudo habilitar diagnostico'
    custom_wp config set WP_DEBUG_LOG true --raw || fail 'No se pudo habilitar log'
    custom_wp config set WP_DEBUG_DISPLAY false --raw || fail 'No se pudo configurar diagnostico'
    if [[ $target == 2 && $(custom_wp option get stylesheet) != storefront && $(custom_wp option get jpef_bulk_fixture_complete 2>/dev/null || true) != yes ]]; then
        if ! custom_wp theme is-installed storefront; then custom_wp theme install storefront || fail 'No se pudo instalar Storefront'; fi
        custom_wp theme activate storefront || fail 'No se pudo activar Storefront'
    fi
    if ! custom_wp eval 'if (!wp_get_theme()->exists() || wp_get_theme()->errors()) WP_CLI::error("Tema activo ausente o invalido");'; then
        local theme=twentytwentyfive
        [[ $target != 2 ]] || theme=storefront
        if ! custom_wp theme is-installed "$theme"; then custom_wp theme install "$theme" || fail 'No se pudo instalar tema'; fi
        custom_wp theme activate "$theme" || fail 'No se pudo activar tema'
    fi
    custom_wp eval 'if (!wp_get_theme()->exists() || wp_get_theme()->errors()) WP_CLI::error("Tema activo invalido"); WP_CLI::success("Tema activo: ".get_stylesheet());' || fail 'Tema no disponible'
    custom_app sh -c 'chown -R www-data:www-data /var/www/html/wp-content' || fail 'Permisos tema fallidos'
}
# @function custom_install_wordpress
# @purpose custom install wordpress.
# @params $1
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Contexto Bash heredado del orquestador; revisar variables locales y globales.
# @related custom_dir, ensure_woocommerce, ensure_wordpress_configuration, ensure_wordpress_core, ensure_wordpress_theme
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
custom_install_wordpress() {
    local target="$1" port password i result rc base_url
    port=$(sed -n 's/.*127.0.0.1:\([0-9]*\):80.*/\1/p' "$custom_dir/compose.yml" | head -1)
    base_url="http://127.0.0.1:$port"
    password=$(sed -n 's/^DB_PASSWORD=//p' "$custom_dir/.env")
    [[ -n $port && -n $password ]] || fail 'Configuracion WP incompleta'
    wait_project_database
    ensure_wordpress_core
    ensure_wordpress_configuration
    ensure_wordpress_theme
    if declare -F jpef_demo_prepare >/dev/null; then jpef_demo_prepare "$target"; fi
    if [[ $target == 2 ]]; then ensure_woocommerce; fi
    if declare -F jpef_demo_finish >/dev/null; then jpef_demo_finish "$target"; fi
    printf 'WordPress preparado: %s\n' "$base_url"
}
