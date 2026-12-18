# @function prepare_project_files
# @purpose prepare project files.
# @params Sin posiciones detectadas; puede usar $@ o contexto.
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Contexto Bash heredado del orquestador; revisar variables locales y globales.
# @related custom_dir
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
prepare_project_files() {
    mkdir -p "$custom_dir/app" "$custom_dir/initdb"
    if [[ $mode == 2 ]]; then cp -- "$sql" "$custom_dir/initdb/01-user.sql"; fi
    if [[ $mode == 3 ]]; then printf 'Escriba SQL; termine con una linea END_SQL\n'; while IFS= read -r sql && [[ $sql != END_SQL ]]; do printf '%s\n' "$sql"; done > "$custom_dir/initdb/01-user.sql"; fi
}

# @function create_project_credentials
# @purpose create project credentials.
# @params Sin posiciones detectadas; puede usar $@ o contexto.
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Contexto Bash heredado del orquestador; revisar variables locales y globales.
# @related custom_dir
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
create_project_credentials() {
    umask 077
    password=$(od -An -N16 -tx1 /dev/urandom | tr -d ' \n')
    (set -o noclobber; printf 'DB_PASSWORD=%s\n' "$password" > "$custom_dir/.env") || fail 'Credenciales existentes; no se sobrescriben'
}

# @function render_php_image
# @purpose render php image.
# @params Sin posiciones detectadas; puede usar $@ o contexto.
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Contexto Bash heredado del orquestador; revisar variables locales y globales.
# @related custom_dir
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
render_php_image() {
    printf 'memory_limit=%sM\nmax_execution_time=%s\nopcache.enable=1\n' "$memory" "$timeout" > "$custom_dir/php.ini"
    if [[ $web == apache ]]; then image="php:$php-apache-$os"; else image="php:$php-fpm-$os"; fi
    [[ $extensions != none ]] || extensions=''
    if [[ $db == postgres && $target == 3 ]]; then extensions="$extensions pdo_pgsql"; fi
    if [[ $target =~ ^[1234]$ ]]; then extensions="$extensions zip intl mbstring bcmath gd mysqli pdo_mysql opcache"; fi
    if [[ $target == 4 ]]; then extensions="$extensions calendar exif"; fi
    if [[ $db == postgres ]]; then extensions="$extensions pdo_pgsql"; fi
    extensions=$(printf '%s\n' $extensions | sort -u | xargs)
    # The Docker payload must use LF even if the Windows checkout used CRLF.
    tr -d '\015' < "$SCRIPT_DIR/../infrastructure/php/install-extensions.sh" > "$custom_dir/install-extensions.sh" ||
        fail 'No se pudo preparar el script de extensiones PHP en formato LF.'
    {
      printf 'FROM %s\n' "$image"
      if [[ $os == alpine ]]; then printf 'RUN apk add --no-cache git unzip libzip-dev icu-dev oniguruma-dev libpng-dev libjpeg-turbo-dev freetype-dev postgresql-dev $PHPIZE_DEPS\n'; else printf 'RUN apt-get update && apt-get install -y --no-install-recommends git unzip libzip-dev libicu-dev libonig-dev libpng-dev libjpeg-dev libfreetype6-dev libpq-dev && rm -rf /var/lib/apt/lists/*\n'; fi
      [[ -z $extensions ]] || printf 'COPY install-extensions.sh /usr/local/bin/jp-install-extensions\nRUN sh /usr/local/bin/jp-install-extensions %s\n' "$extensions"
      if [[ $target =~ ^[12]$ ]]; then printf 'COPY --from=wordpress:cli /usr/local/bin/wp /usr/local/bin/wp\n'; fi
      if [[ $target =~ ^[34]$ ]]; then printf 'COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer\n'; fi
      printf 'COPY php.ini /usr/local/etc/php/conf.d/jp.ini\n'
      if [[ $web == apache ]]; then printf 'RUN a2enmod rewrite\n'; if [[ $target =~ ^[34]$ ]]; then printf "RUN sed -i 's!/var/www/html!/var/www/html/public!g' /etc/apache2/sites-available/000-default.conf\n"; fi; fi
    } > "$custom_dir/Dockerfile"
}

# @function prepare_application_files
# @purpose prepare application files.
# @params Sin posiciones detectadas; puede usar $@ o contexto.
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Contexto Bash heredado del orquestador; revisar variables locales y globales.
# @related custom_dir
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
prepare_application_files() {
    if [[ $target == 8 ]]; then cp -a "$base/." "$custom_dir/app/"; fi
    if [[ $target =~ ^[57]$ ]]; then printf '<?php echo "JP custom environment";\n' > "$custom_dir/app/index.php"; fi
    if [[ $target == 6 ]]; then printf 'require("http").createServer((q,s)=>s.end("JP Node environment")).listen(3000,"0.0.0.0");\n' > "$custom_dir/app/server.js"; fi
}

# @function render_project_compose
# @purpose render project compose.
# @params Sin posiciones detectadas; puede usar $@ o contexto.
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Contexto Bash heredado del orquestador; revisar variables locales y globales.
# @related custom_dir
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
render_project_compose() {
    {
      printf 'services:\n  app:\n'
      if [[ $target == 6 ]]; then printf '    image: node:%s\n    working_dir: /app\n    command: [node, server.js]\n    volumes: ["./app:/app"]\n    ports: ["127.0.0.1:%s:3000"]\n' "$node" "$port"; else
        printf '    image: ${JPEF_APP_IMAGE:-jpef-local-php:pending}\n    build: .\n    volumes: ["%s:/var/www/html", "jpef-downloads:/var/cache/jpef"%s]\n    environment:\n      WP_CLI_CACHE_DIR: /var/cache/jpef/wp-cli\n      COMPOSER_CACHE_DIR: /var/cache/jpef/composer\n' "$(if [[ $target =~ ^[12]$ ]]; then echo wpdata; else echo ./app; fi)" "$(if [[ $target == 4 ]]; then printf ', "bagisto-views:/var/cache/jpef-bagisto-views"'; fi)"
        # Laravel configures its own project .env during a new installation. The
        # selector is separate from DB_* so it never overrides developer edits.
        if [[ $target == 3 ]]; then
          printf '      JPEF_LARAVEL_DB: %s\n' "$db"
          if [[ $db != none ]]; then printf '      JPEF_LARAVEL_PASSWORD: ${DB_PASSWORD}\n'; fi
        else printf '      DB_HOST: db\n      DB_DATABASE: app\n      DB_USERNAME: app\n      DB_PASSWORD: ${DB_PASSWORD}\n'; fi
        printf '      COMPOSER_ALLOW_SUPERUSER: "1"\n'
        if [[ $target == 4 ]]; then printf '      JPEF_BAGISTO_COMPILED_VIEWS: /var/cache/jpef-bagisto-views\n'; fi
        if [[ $web == apache ]]; then printf '    ports: ["127.0.0.1:%s:80"]\n' "$port"; else printf '  web:\n    image: nginx:alpine\n    ports: ["127.0.0.1:%s:80"]\n    volumes: ["%s:/var/www/html:ro", "./nginx.conf:/etc/nginx/conf.d/default.conf:ro"]\n    depends_on: [app]\n' "$port" "$(if [[ $target =~ ^[12]$ ]]; then echo wpdata; else echo ./app; fi)"; fi
      fi
      if [[ $db != none ]]; then
        printf '  db:\n    image: %s:%s\n    environment:\n' "$db" "$dbver"
        if [[ $db == postgres ]]; then printf '      POSTGRES_DB: app\n      POSTGRES_USER: app\n      POSTGRES_PASSWORD: ${DB_PASSWORD}\n    volumes: ["dbdata:/var/lib/postgresql/data", "./initdb:/docker-entrypoint-initdb.d:ro"]\n'; else printf '      MYSQL_DATABASE: app\n      MYSQL_USER: app\n      MYSQL_PASSWORD: ${DB_PASSWORD}\n      MYSQL_ROOT_PASSWORD: ${DB_PASSWORD}\n    volumes: ["dbdata:/var/lib/mysql", "./initdb:/docker-entrypoint-initdb.d:ro"]\n'; fi
        if [[ $target == 2 ]]; then printf '  redis:\n    image: redis:alpine\n'; fi
      fi
      if [[ $db != none || $target != 6 ]]; then
        printf 'volumes:\n'; [[ $db == none ]] || printf '  dbdata: {}\n'; [[ ! $target =~ ^[12]$ ]] || printf '  wpdata: {}\n';
        [[ $target != 4 ]] || printf '  bagisto-views: {}\n';
        [[ $target == 6 ]] || printf '  jpef-downloads:\n    external: true\n    name: jpef-package-cache-v2\n';
      fi
    } > "$custom_dir/compose.yml"
}

# @function render_nginx_config
# @purpose render nginx config.
# @params Sin posiciones detectadas; puede usar $@ o contexto.
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Contexto Bash heredado del orquestador; revisar variables locales y globales.
# @related custom_dir
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
render_nginx_config() {
    base=/var/www/html; [[ ! $target =~ ^[34]$ ]] || base=/var/www/html/public
    printf 'server { listen 80; root %s; index index.php index.html; location / { try_files $uri $uri/ /index.php?$query_string; } location ~ \\.php$ { include fastcgi_params; fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name; fastcgi_pass app:9000; } }\n' "$base" > "$custom_dir/nginx.conf"
}
