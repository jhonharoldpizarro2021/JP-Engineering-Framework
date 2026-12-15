# Independent Compose projects; existing generators remain unchanged.
custom_prompt() {
    local label="$1" default="$2" value
    printf '%s [%s]: ' "$label" "$default" >&2
    IFS= read -r value || return 1
    printf '%s' "${value:-$default}"
}
custom_compose() { (cd "$custom_dir" && MSYS_NO_PATHCONV=1 docker compose -p "jp-custom-$custom_name" "$@"); }
custom_select() {
    custom_name=$(custom_prompt 'Nombre del entorno' 'cliente')
    [[ $custom_name =~ ^[a-z][a-z0-9-]{0,39}$ ]] || fail 'Nombre invalido (minusculas, numeros, guiones).'
    custom_dir="$PROJECTS_ROOT/custom/$custom_name"
}
custom_available_port() {
    local candidate="$1" published busy rc
    published=$(docker ps --format '{{.Ports}}') || return 1
    while ((candidate <= 65535)); do
        busy=0
        if grep -Eq "(^|[^0-9])${candidate}->" <<< "$published"; then busy=1; fi
        if (( ! busy )); then
            if command -v powershell.exe >/dev/null 2>&1; then
                rc=0
                powershell.exe -NoProfile -NonInteractive -Command "try { \$l=[System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback,$candidate); \$l.Start(); \$l.Stop(); exit 0 } catch { exit 1 }" >/dev/null 2>&1 || rc=$?
                ((rc == 0)) || busy=1
            else
                if (echo >/dev/tcp/127.0.0.1/"$candidate") 2>/dev/null; then busy=1; fi
            fi
        fi
        if (( ! busy )); then printf '%s\n' "$candidate"; return 0; fi
        candidate=$((candidate+1))
    done
    return 1
}
custom_environment() {
    local os web php db dbver port memory timeout extensions target sql mode node password image ext base appcmd dbimage dbport dbvars dbhealth
    local profile="${1:-custom}"
    custom_select
    require_docker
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
    os=trixie; web=apache; php=latest; db=mariadb; dbver=latest
    port=8088; memory=256; timeout=60; extensions='mysqli pdo_mysql'; mode=1; sql=''
    if [[ $profile == custom ]]; then
    os=$(custom_prompt 'Distribucion base PHP (trixie/bookworm/bullseye/alpine)' trixie)
    web=$(custom_prompt 'Servidor web (apache/nginx)' apache)
    php=$(custom_prompt 'Version PHP (latest o version exacta)' latest)
    db=$(custom_prompt 'Motor BD (mysql/mariadb/postgres/none)' mariadb)
    case "$db" in mysql) dbver=latest;; mariadb) dbver=latest;; postgres) dbver=17;; none) dbver=none;; *) fail 'Motor no soportado';; esac
    dbver=$(custom_prompt 'Version BD' "$dbver")
    port=$(custom_prompt 'Puerto HTTP local' 8088)
    memory=$(custom_prompt 'PHP memory_limit (MB)' 256)
    timeout=$(custom_prompt 'PHP max_execution_time (segundos)' 60)
    extensions=$(custom_prompt 'Extensiones PHP compilables (separadas por espacios; none para ninguna)' 'mysqli pdo_mysql')
    mode=$(custom_prompt 'BD: 1 vacia, 2 importar SQL, 3 escribir SQL de tablas/datos' 1)
    sql=''
    case "$mode" in 1) ;; 2) sql=$(custom_prompt 'Ruta SQL (Git Bash: /c/... o C:/...)' ''); [[ -f "$sql" ]] || fail 'SQL no encontrado';; 3) ;; *) fail 'Modo BD invalido';; esac
    fi
    validate_profile
    project_menu
}
custom_target() {
    local target
    case "$1" in wordpress) target=1;; woocommerce) target=2;; laravel) target=3;; bagisto) target=4;; php) target=5;; node) target=6;; environment) target=7;; existing) target=8;; all) fail 'Combinacion personalizada aun no implementada; no se crea un proyecto incompleto.';; esac
    validate_profile
    if [[ $target =~ ^[124]$ && ! $db =~ ^(mysql|mariadb)$ ]]; then fail 'Este proyecto requiere MySQL/MariaDB'; fi
    if [[ $target == 6 ]]; then node=$(custom_prompt 'Version Node.js' 22); [[ $node =~ ^[0-9]+(\.[0-9]+)*$ ]] || fail 'Version Node invalida'; fi
    if [[ $target == 8 ]]; then base=$(custom_prompt 'Directorio del codigo existente' ''); [[ -d $base ]] || fail 'Directorio no encontrado'; fi
    if [[ $target != 6 && $php == latest ]]; then php=$(resolve_php_version); printf 'PHP automatico: imagen oficial estable de la rama %s; Docker resolvera la version.\n' "$php"; fi
    port=$(custom_available_port "$port") || fail 'No se encontro puerto disponible'
    printf 'Puerto HTTP asignado: %s\n' "$port"
    mkdir -p "$custom_dir/app" "$custom_dir/initdb"
    if [[ $mode == 2 ]]; then cp -- "$sql" "$custom_dir/initdb/01-user.sql"; fi
    if [[ $mode == 3 ]]; then printf 'Escriba SQL; termine con una linea END_SQL\n'; while IFS= read -r sql && [[ $sql != END_SQL ]]; do printf '%s\n' "$sql"; done > "$custom_dir/initdb/01-user.sql"; fi
    umask 077
    password=$(od -An -N16 -tx1 /dev/urandom | tr -d ' \n')
    (set -o noclobber; printf 'DB_PASSWORD=%s\n' "$password" > "$custom_dir/.env") || fail 'Credenciales existentes; no se sobrescriben'
    printf 'memory_limit=%sM\nmax_execution_time=%s\nopcache.enable=1\n' "$memory" "$timeout" > "$custom_dir/php.ini"
    if [[ $web == apache ]]; then image="php:$php-apache-$os"; else image="php:$php-fpm-$os"; fi
    [[ $extensions != none ]] || extensions=''
    if [[ $db == postgres && $target == 3 ]]; then extensions="$extensions pdo_pgsql"; fi
    if [[ $target =~ ^[1234]$ ]]; then extensions="$extensions zip intl mbstring bcmath gd mysqli pdo_mysql opcache"; fi
    if [[ $db == postgres ]]; then extensions="$extensions pdo_pgsql"; fi
    extensions=$(printf '%s\n' $extensions | sort -u | xargs)
    cp "$SCRIPT_DIR/../infrastructure/php/install-extensions.sh" "$custom_dir/install-extensions.sh"
    {
      printf 'FROM %s\n' "$image"
      if [[ $os == alpine ]]; then printf 'RUN apk add --no-cache git unzip libzip-dev icu-dev oniguruma-dev libpng-dev libjpeg-turbo-dev freetype-dev postgresql-dev $PHPIZE_DEPS\n'; else printf 'RUN apt-get update && apt-get install -y --no-install-recommends git unzip libzip-dev libicu-dev libonig-dev libpng-dev libjpeg-dev libfreetype6-dev libpq-dev && rm -rf /var/lib/apt/lists/*\n'; fi
      [[ -z $extensions ]] || printf 'COPY install-extensions.sh /usr/local/bin/jp-install-extensions\nRUN sh /usr/local/bin/jp-install-extensions %s\n' "$extensions"
      printf 'COPY --from=wordpress:cli /usr/local/bin/wp /usr/local/bin/wp\n'
      printf 'COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer\nCOPY php.ini /usr/local/etc/php/conf.d/jp.ini\n'
      if [[ $web == apache ]]; then printf 'RUN a2enmod rewrite\n'; if [[ $target =~ ^[34]$ ]]; then printf "RUN sed -i 's!/var/www/html!/var/www/html/public!g' /etc/apache2/sites-available/000-default.conf\n"; fi; fi
    } > "$custom_dir/Dockerfile"
    if [[ $target == 8 ]]; then cp -a "$base/." "$custom_dir/app/"; fi
    if [[ $target =~ ^[57]$ ]]; then printf '<?php echo "JP custom environment";\n' > "$custom_dir/app/index.php"; fi
    if [[ $target == 6 ]]; then printf 'require("http").createServer((q,s)=>s.end("JP Node environment")).listen(3000,"0.0.0.0");\n' > "$custom_dir/app/server.js"; fi
    {
      printf 'services:\n  app:\n'
      if [[ $target == 6 ]]; then printf '    image: node:%s\n    working_dir: /app\n    command: [node, server.js]\n    volumes: ["./app:/app"]\n    ports: ["127.0.0.1:%s:3000"]\n' "$node" "$port"; else
        printf '    build: .\n    volumes: ["%s:/var/www/html"]\n    environment:\n      DB_HOST: db\n      DB_DATABASE: app\n      DB_USERNAME: app\n      DB_PASSWORD: ${DB_PASSWORD}\n      COMPOSER_ALLOW_SUPERUSER: "1"\n' "$(if [[ $target =~ ^[12]$ ]]; then echo wpdata; else echo ./app; fi)"
        if [[ $web == apache ]]; then printf '    ports: ["127.0.0.1:%s:80"]\n' "$port"; else printf '  web:\n    image: nginx:alpine\n    ports: ["127.0.0.1:%s:80"]\n    volumes: ["%s:/var/www/html:ro", "./nginx.conf:/etc/nginx/conf.d/default.conf:ro"]\n    depends_on: [app]\n' "$port" "$(if [[ $target =~ ^[12]$ ]]; then echo wpdata; else echo ./app; fi)"; fi
      fi
      if [[ $db != none ]]; then
        printf '  db:\n    image: %s:%s\n    environment:\n' "$db" "$dbver"
        if [[ $db == postgres ]]; then printf '      POSTGRES_DB: app\n      POSTGRES_USER: app\n      POSTGRES_PASSWORD: ${DB_PASSWORD}\n    volumes: ["dbdata:/var/lib/postgresql/data", "./initdb:/docker-entrypoint-initdb.d:ro"]\n'; else printf '      MYSQL_DATABASE: app\n      MYSQL_USER: app\n      MYSQL_PASSWORD: ${DB_PASSWORD}\n      MYSQL_ROOT_PASSWORD: ${DB_PASSWORD}\n    volumes: ["dbdata:/var/lib/mysql", "./initdb:/docker-entrypoint-initdb.d:ro"]\n'; fi
        if [[ $target == 2 ]]; then printf '  redis:\n    image: redis:alpine\n'; fi
        printf 'volumes:\n  dbdata: {}\n'; if [[ $target =~ ^[12]$ ]]; then printf '  wpdata: {}\n'; fi
      fi
    } > "$custom_dir/compose.yml"
    base=/var/www/html; [[ ! $target =~ ^[34]$ ]] || base=/var/www/html/public
    printf 'server { listen 80; root %s; index index.php index.html; location / { try_files $uri $uri/ /index.php?$query_string; } location ~ \\.php$ { include fastcgi_params; fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name; fastcgi_pass app:9000; } }\n' "$base" > "$custom_dir/nginx.conf"
    printf '%s\n' "$target" > "$custom_dir/project-target"
    printf 'Entorno generado: %s\n' "$custom_dir"
    if [[ $(custom_prompt 'Construir e iniciar ahora (s/n)' s) == s ]]; then custom_start; fi
}
custom_start() {
    local target
    target=$(cat "$custom_dir/project-target")
    require_docker
    command -v timeout >/dev/null || fail "Falta timeout de Git Bash"
    custom_compose config -q
    if [[ $target =~ ^[12]$ ]]; then
        printf '[1/4] Construyendo imagen PHP...\n'
        custom_compose build --pull app
        printf '[2/4] Iniciando BD y servicios de instalacion...\n'
        custom_compose up -d --no-build db
        if [[ $target == 2 ]]; then custom_compose up -d --no-build redis; fi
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
        custom_compose up -d --no-build
        if custom_compose config --services | grep -qx web; then
            custom_compose exec -T -u nginx web sh -c 'test -x /var/www/html && test -r /var/www/html/index.php && test -r /var/www/html/wp-includes/js/jquery/jquery.min.js' || fail 'Nginx no puede leer el volumen WordPress; revise permisos. Datos conservados.'
        fi
        printf '[4/4] Verificando HTTP...\n'
    else
        if [[ $target != 6 ]]; then custom_compose build --pull app; fi
        custom_compose up -d --no-build
    fi
    case "$target" in
      1|2) custom_verify_http;;
      3|4) if [[ ! -f "$custom_dir/app/composer.json" ]]; then local package=laravel/laravel; [[ $target != 4 ]] || package=bagisto/bagisto; custom_compose exec -T app composer create-project "$package" .; fi;;
    esac
    custom_compose ps
    printf 'Servicios iniciados.\n'
    if [[ $(custom_prompt "Iniciar herramientas graficas BD/Redis (s/n)" s) == s ]]; then
        custom_tools_start || printf "Herramientas no iniciadas; aplicacion conservada.\n" >&2
    fi
}
custom_manage() {
    custom_select
    [[ -f "$custom_dir/compose.yml" ]] || fail 'Entorno no encontrado'
    case "$1" in up) custom_start;; status) require_docker; custom_compose ps;; down) require_docker; custom_tools_stop; custom_compose down;; tools-up) require_docker; custom_tools_start;; tools-down) require_docker; custom_tools_stop;; access) require_docker; custom_tools_show;; *) fail 'Use environment up/status/down';; esac
}

custom_app() {
    if [[ ${custom_bootstrap:-0} == 1 ]]; then
        MSYS_NO_PATHCONV=1 docker exec -i "jp-custom-$custom_name-bootstrap" "$@"
    else
        custom_compose exec -T app "$@"
    fi
}
custom_wp() {
    printf "[WP-CLI] %s %s\n" "$1" "${2:-}" >&2
    if [[ ${custom_bootstrap:-0} == 1 ]]; then
        MSYS_NO_PATHCONV=1 timeout 900s docker exec -i "jp-custom-$custom_name-bootstrap" wp --allow-root --path=/var/www/html "$@"
    else
        (cd "$custom_dir" && MSYS_NO_PATHCONV=1 timeout 900s docker compose -p "jp-custom-$custom_name" exec -T app wp --allow-root --path=/var/www/html "$@")
    fi
}
custom_verify_http() {
    local port i url body route shop_id="" checkout_id="" target effective product_id="" status reason
    port=$(sed -n 's/.*127.0.0.1:\([0-9]*\):80.*/\1/p' "$custom_dir/compose.yml" | head -1)
    target=$(cat "$custom_dir/project-target")
    url="http://127.0.0.1:$port"
    body=$(mktemp)
    if [[ $target == 2 ]]; then
        shop_id=$(custom_wp option get woocommerce_shop_page_id) || fail 'No se pudo consultar tienda'
        [[ $shop_id =~ ^[1-9][0-9]*$ ]] || fail 'Pagina tienda no asignada'
        checkout_id=$(custom_wp option get woocommerce_checkout_page_id) || fail 'No se pudo consultar checkout'
        [[ $checkout_id =~ ^[1-9][0-9]*$ ]] || fail 'Pagina checkout no asignada' 
    fi
    if [[ $target == 2 ]]; then
        product_id=$(custom_wp eval ' $p=wc_get_products(["status"=>"publish","limit"=>1]); if (!$p || !$p[0]->is_visible()) WP_CLI::error("No visible product"); echo $p[0]->get_id();') || fail 'Catalogo sin productos visibles'
        [[ $product_id =~ ^[1-9][0-9]*$ ]] || fail 'ID producto invalido'
    fi
    for route in /wp-login.php / ${shop_id:+/?post_type=product} ${product_id:+/?post_type=product\&p=$product_id}; do
        printf 'Verificando HTTP %s%s\n' "$url" "$route"
        for ((i=0;i<6;i++)); do
            reason="Respuesta HTTP o transporte invalido"
            if status=$(curl --noproxy '*' -fsSL --max-time 20 --max-redirs 5 "$url$route" -o "$body" -w '%{http_code}') && [[ $status == 200 ]] &&
                grep -Eiq '<(html|body)([[:space:]>])' "$body" &&
                ! grep -Eiq 'Fatal error:|There has been a critical error|Ha habido un error critico' "$body"; then
                reason="HTTP 200: contenido esperado ausente"
                if [[ $route == /wp-login.php ]]; then
                    grep -qi 'loginform' "$body" && break
                elif [[ $route == / ]]; then
                    if [[ $target == 2 ]]; then
                        grep -Fq 'Bienvenido a nuestra tienda demo' "$body" && break
                    else
                        grep -Eiq '<(main|article|header|h1)([ >])' "$body" && break
                    fi
                elif [[ $route == *"&p="* ]]; then
                    grep -Eiq "(product-$product_id|postid-$product_id|post-$product_id)" "$body" && break
                else
                    custom_app php -r "$(cat "$FRAMEWORK_ROOT/tools/project-generator/tests/verify-catalog.inc")" "$product_id" < "$body" && break
                fi
            fi
            printf "Intento %s/6: %s (HTTP %s)\n" "$((i+1))" "$reason" "${status:-000}" >&2
            sleep 2
        done
        if ((i==6)); then
            cp "$body" "$custom_dir/http-failure.html"; rm -f "$body"
            custom_compose logs --tail=80 >&2
            custom_app sh -c 'test ! -f /var/www/html/wp-content/debug.log || tail -80 /var/www/html/wp-content/debug.log' >&2 || true
            fail "$reason en $url$route; consulte http-failure.html y logs. Datos conservados."
        fi
    done
    if [[ $target == 2 ]]; then
        local jar
        jar=$(mktemp)
        curl --noproxy '*' -fsSL --max-time 30 --max-redirs 5 -b "$jar" -c "$jar" "$url/?add-to-cart=$product_id" -o "$body" || fail 'No se pudo agregar producto de prueba'
        effective=$(curl --noproxy '*' -fsSL --max-time 30 --max-redirs 5 -b "$jar" -c "$jar" -w '%{url_effective}' "$url/?page_id=$checkout_id" -o "$body") || fail 'Checkout inaccesible'
        rm -f "$jar"
        if ! grep -Eiq 'woocommerce-checkout|wc-block-checkout|checkout-form' "$body"; then cp "$body" "$custom_dir/http-failure.html"; fail "Checkout sin formulario: $effective"; fi
    fi
    # Validate the actual enqueued local CSS/JS from the public catalog.
    local asset_script="$FRAMEWORK_ROOT/tools/project-generator/tests/verify-web-assets.inc"
    custom_app php -r 'echo PHP_VERSION;' >/dev/null || fail 'PHP no disponible'
    curl --noproxy '*' -fsSL --max-time 20 "$url${shop_id:+/?post_type=product}" -o "$body" || fail 'No se pudo obtener HTML para validar recursos'
    local assets asset mime
    assets=$(cat "$asset_script") || fail 'Validador de recursos no disponible'
    # Run parser locally in the app, using HTML via stdin and explicit canonical origin.
    assets=$(custom_app php -r "$assets" "$url" < "$body") || fail 'HTML o recursos invalidos'
    while IFS=$'\t' read -r mime asset; do
        [[ -n $asset ]] || continue
        local actual
        actual=$(curl --noproxy '*' -fsSL --max-time 20 --max-redirs 5 -o /dev/null -w '%{content_type}' "$asset") || fail "Recurso inaccesible: $asset"
        case "$mime:$actual" in css:text/css*|js:*javascript*|js:*ecmascript*) ;; *) fail "MIME invalido: $asset ($actual)";; esac
    done <<< "$assets"
    rm -f "$body"
    printf 'HTTP WordPress verificado: %s\n' "$url"
}
custom_normalize_wp_permissions() {
    printf 'Normalizando permisos del volumen WordPress...\n'
    custom_app sh -c 'set -eu; root=/var/www/html; chown -R www-data:www-data "$root"; find "$root" -type d -exec chmod 755 {} +; find "$root" -type f ! -name wp-config.php ! -name debug.log -exec chmod 644 {} +; chmod 640 "$root/wp-config.php"; if [ -f "$root/wp-content/debug.log" ]; then chmod 640 "$root/wp-content/debug.log"; fi' || fail 'No se pudieron normalizar permisos WordPress'
}
custom_install_wordpress() {
    local target="$1" port password i result rc base_url
    port=$(sed -n 's/.*127.0.0.1:\([0-9]*\):80.*/\1/p' "$custom_dir/compose.yml" | head -1)
    base_url="http://127.0.0.1:$port"
    password=$(sed -n 's/^DB_PASSWORD=//p' "$custom_dir/.env")
    [[ -n $port && -n $password ]] || fail 'Configuracion WP incompleta'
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
    printf 'Verificando integridad del nucleo WordPress...\n'
    if ! custom_wp core verify-checksums; then
        printf 'Descargando nucleo limpio en Linux; se conserva wp-content y wp-config.php...\n'
        custom_app sh -c 'set -eu; d=$(mktemp -d); trap "rm -rf \"$d\"" EXIT; timeout 900s wp --allow-root core download --path="$d" --skip-content; wp --allow-root --path="$d" core verify-checksums; echo "Paquete verificado; copiando nucleo..."; cp -a "$d/." /var/www/html/; echo "Copia finalizada"' || fail 'Descarga, verificacion o copia WordPress fallida'
    fi
    custom_wp core verify-checksums || fail 'Nucleo WordPress incompleto; no se ejecutara core install'
    custom_app test -r /var/www/html/wp-settings.php || fail 'wp-settings.php ausente'
    custom_app sh -c 'chown -R www-data:www-data /var/www/html' || fail 'No se pudieron ajustar permisos WordPress'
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
    if [[ $target == 2 ]]; then
        printf "Instalando WooCommerce...\n"
        if ! custom_wp plugin is-installed woocommerce; then custom_wp plugin install woocommerce || fail 'Descarga WooCommerce fallida'; fi
        if ! custom_wp plugin is-active woocommerce; then
            custom_wp plugin activate woocommerce || fail 'Activacion WooCommerce fallida'
        fi
        custom_wp plugin is-active woocommerce || fail 'WooCommerce inactivo' 
        printf 'Verificando esquema WooCommerce antes de generar datos...\n'
        custom_wp eval 'if (!is_callable(["WC_Install","get_missing_base_tables"])) WP_CLI::error("Required WooCommerce schema API unavailable"); $missing=WC_Install::get_missing_base_tables(); if ($missing) { WC_Install::create_tables(); $missing=WC_Install::get_missing_base_tables(); } if ($missing) WP_CLI::error("Missing required tables: ".implode(", ",$missing)); WP_CLI::success("WooCommerce base schema verified");' || fail 'No se pudo inicializar el esquema WooCommerce'
        if [[ $(custom_wp option get woocommerce_custom_orders_table_enabled 2>/dev/null || true) != yes ]]; then custom_wp wc hpos enable --for-new-shop || fail 'No se pudo habilitar HPOS'; fi
        custom_wp eval 'global $wpdb; foreach (["woocommerce_attribute_taxonomies","woocommerce_order_items","woocommerce_order_itemmeta","wc_product_meta_lookup","wc_orders","wc_order_addresses","wc_order_operational_data","wc_orders_meta"] as $s) { $t=$wpdb->prefix.$s; if ($wpdb->get_var($wpdb->prepare("SHOW TABLES LIKE %s",$wpdb->esc_like($t)))!==$t) WP_CLI::error("Missing ".$t); } if (!\Automattic\WooCommerce\Utilities\OrderUtil::custom_orders_table_usage_is_enabled()) WP_CLI::error("HPOS inactive");' || fail 'Esquema WooCommerce o HPOS incompleto'
        printf "Configurando HPOS y Redis...\n"
        custom_wp option update woocommerce_hpos_datastore_caching_enabled yes || fail 'HPOS cache no configurada'
        custom_wp config set WP_REDIS_HOST redis
        custom_wp config set WP_REDIS_CLIENT predis
        if ! custom_wp plugin is-installed redis-cache; then custom_wp plugin install redis-cache; fi
        custom_wp plugin activate redis-cache
        custom_wp redis enable || fail 'Redis no habilitado'
        custom_wp eval 'if (!wp_using_ext_object_cache()) WP_CLI::error("Object cache inactive"); $k="jpef_probe"; wp_cache_set($k,"ok","jpef",60); if (wp_cache_get($k,"jpef")!=="ok") WP_CLI::error("Cache probe failed");' 
        printf 'Configurando tienda publica de demostracion...\n'
        custom_wp option update woocommerce_coming_soon no || fail 'No se pudo publicar la tienda'
        custom_wp option update woocommerce_store_pages_only no || fail 'No se pudo configurar visibilidad'
        custom_wp cache flush || fail 'No se pudo limpiar cache'
        printf "Importando fixture SQL por lotes...\n"
        custom_app sh -c 'set -e; f=$(mktemp); trap '\''rm -f "$f"'\'' EXIT; cat > "$f"; wp --allow-root --path=/var/www/html eval-file "$f"' < "$FRAMEWORK_ROOT/tools/project-generator/woocommerce-demo-seed.php" || fail 'Seed WooCommerce fallido'
        custom_wp eval 'global $wpdb; foreach (["wc_orders","wc_order_addresses","wc_order_operational_data","wc_orders_meta"] as $s) { $t=$wpdb->prefix.$s; if ($wpdb->get_var($wpdb->prepare("SHOW TABLES LIKE %s",$wpdb->esc_like($t)))!==$t) WP_CLI::error("Missing ".$t); } if (!\Automattic\WooCommerce\Utilities\OrderUtil::custom_orders_table_usage_is_enabled()) WP_CLI::error("HPOS inactive");'
        custom_app sh -c 'set -e; f=$(mktemp); trap '\''rm -f "$f"'\'' EXIT; cat > "$f"; wp --allow-root --path=/var/www/html eval-file "$f"' < "$FRAMEWORK_ROOT/tools/project-generator/generators/woocommerce/storefront.php" || fail 'Configuracion comercial fallida'
        custom_wp plugin get woocommerce --field=version
        custom_app sh -c 'chown -R www-data:www-data /var/www/html' || fail "Permisos WooCommerce fallidos"
    fi
    printf 'WordPress preparado: %s\n' "$base_url"
}
