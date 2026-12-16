#!/usr/bin/env bash
# Active custom-engine installer. Expects custom_compose from environments/custom.sh.
custom_bagisto_install() {
    local bagisto_version=v2.3.19
    custom_compose exec -T app sh -s -- "$bagisto_version" <<'BAGISTO_INSTALL'
set -eu
version=$1
app=/var/www/html
cd "$app"

php -r '
    $modules = ["bcmath","calendar","ctype","curl","dom","exif","fileinfo","gd","intl","mbstring","openssl","pdo","pdo_mysql","tokenizer","xml","zip"];
    $missing = array_filter($modules, static fn($m) => !extension_loaded($m));
    if (PHP_VERSION_ID < 80300 || PHP_VERSION_ID >= 80500 || $missing) {
        fwrite(STDERR, "Bagisto requiere PHP 8.3 u 8.4 en esta candidata. PHP detectado: ".PHP_VERSION.". Extensiones faltantes: ".(implode(", ", $missing) ?: "ninguna").PHP_EOL);
        exit(1);
    }
'

if [ -n "$(find "$app" -mindepth 1 -maxdepth 1 -name '.jpef-bagisto-publish.*' -print -quit)" ]; then
    echo 'Hay una publicacion Bagisto interrumpida; archivos conservados. Use un entorno nuevo.' >&2
    exit 1
fi

# Refuse unknown or old applications rather than overwriting them or silently downgrading.
if [ -f composer.json ]; then
    php -r '
        $config = json_decode(file_get_contents("composer.json"), true, flags: JSON_THROW_ON_ERROR);
        if (($config["name"] ?? "") !== "bagisto/bagisto" || !is_file("artisan") || !is_file("vendor/composer/installed.php") || !is_file("vendor/autoload.php") || !is_file("public/index.php")) {
            fwrite(STDERR, "El directorio ya contiene una aplicacion distinta o incompleta; conservado sin cambios.".PHP_EOL);
            exit(1);
        }
        $installed = require "vendor/composer/installed.php";
        $found = $installed["root"]["pretty_version"] ?? "";
        $marker = is_file(".jpef-bagisto-version") ? trim(file_get_contents(".jpef-bagisto-version")) : "";
        if (ltrim($found,"v") !== ltrim($argv[1],"v") && $marker !== $argv[1]) {
            fwrite(STDERR, "Bagisto existente de version distinta o desconocida ($found); conservado sin cambios.".PHP_EOL);
            exit(1);
        }
    ' "$version"
    timeout -k 15s 120s composer --no-interaction check-platform-reqs --no-dev
    exit 0
fi

if [ -n "$(find . -mindepth 1 -maxdepth 1 -print -quit)" ]; then
    echo 'El directorio de la aplicacion no esta vacio; no se sobrescribira.' >&2
    exit 1
fi

# Composer unpacking stays on the container filesystem, off the Windows app mount.
stage=$(mktemp -d /tmp/jpef-bagisto.XXXXXX)
publish=
promoting=0
cleanup() {
    rm -rf -- "$stage"
    if [ -n "$publish" ] && [ "$promoting" = 0 ]; then rm -rf -- "$publish"; fi
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
export COMPOSER_CACHE_DIR="${COMPOSER_CACHE_DIR:-/tmp/jpef-composer-cache}"
export COMPOSER_PROCESS_TIMEOUT=300
printf 'Instalando Bagisto %s en el sistema Linux del contenedor (Composer: limite total de 15 minutos)\n' "$version"
if timeout -k 20s 900s composer --no-interaction create-project \
    --prefer-dist --no-progress --no-dev bagisto/bagisto "$stage/project" "$version" &&
    (cd "$stage/project" &&
        timeout -k 15s 120s composer --no-interaction check-platform-reqs --no-dev); then
    :
else
    rc=$?
    printf 'Composer no termino para Bagisto %s (codigo %s); la aplicacion no se publico.\n' "$version" "$rc" >&2
    exit "$rc"
fi
test -f "$stage/project/artisan"
test -f "$stage/project/public/index.php"
test -f "$stage/project/vendor/autoload.php"
if [ -n "$(find "$app" -mindepth 1 -maxdepth 1 -print -quit)" ]; then
    echo 'El directorio cambio durante la instalacion; contenido ajeno conservado.' >&2
    exit 1
fi
publish=$(mktemp -d "$app/.jpef-bagisto-publish.XXXXXX")
printf 'Copiando el paquete Bagisto verificado al directorio de la aplicacion.\n'
if ! timeout -k 20s 900s cp -a -- "$stage/project/." "$publish/"; then
    echo 'No se pudo copiar el paquete Bagisto; la aplicacion no se publico.' >&2
    exit 1
fi
if [ -n "$(find "$app" -mindepth 1 -maxdepth 1 ! -name "${publish##*/}" -print -quit)" ]; then
    echo 'El directorio cambio durante la copia; contenido ajeno conservado.' >&2
    exit 1
fi
# Keep staging if promotion is interrupted; a retry must not treat it as ready.
promoting=1
set --
rollback_publish() {
    for name do
        mv -T -n -- "$app/$name" "$publish/$name" || :
        if [ -e "$app/$name" ] || [ -L "$app/$name" ]; then
            printf 'No se pudo revertir %s; la preparacion queda en %s.\n' "$name" "$publish" >&2
            return 1
        fi
    done
    promoting=0
}
# Publish the public document root last.
for item in "$publish/"* "$publish/".[!.]* "$publish/"..?* "$publish/public"; do
    [ -e "$item" ] || [ -L "$item" ] || continue
    name=${item##*/}
    if [ "$name" = public ] && [ "${public_deferred:-0}" = 0 ]; then
        public_deferred=1
        continue
    fi
    if ! mv -T -n -- "$item" "$app/$name" || [ -e "$item" ] || [ -L "$item" ]; then
        rollback_publish "$@" || exit 1
        echo 'No se pudo publicar Bagisto; contenido ajeno conservado.' >&2
        exit 1
    fi
    set -- "$@" "$name"
done
if ! (set -C; printf '%s\n' "$version" > "$app/.jpef-bagisto-version"); then
    rollback_publish "$@" || exit 1
    echo 'No se pudo registrar Bagisto; contenido ajeno conservado.' >&2
    exit 1
fi
promoting=0
printf 'Bagisto %s preparado; no se aplicaron migraciones ni datos de ejemplo.\n' "$version"
BAGISTO_INSTALL
}

# Initialize only a fresh DB created by the custom engine. Never call the upstream
# interactive installer: v2.3.19 invokes db:wipe and migrate:fresh unconditionally.
custom_bagisto_initialize() {
    local origin=${1:?Falta el origen local de Bagisto}
    local file="$custom_dir/bagisto-admin.credentials" password
    [[ $origin =~ ^http://127[.]0[.]0[.]1:[0-9]+$ ]] || { printf 'Origen local Bagisto invalido.\n' >&2; return 1; }
    if [[ -d "$custom_dir/initdb" ]] && [[ -n $(find "$custom_dir/initdb" -mindepth 1 -maxdepth 1 -print -quit) ]]; then
        printf 'Hay archivos de importacion en initdb; no se inicializa la base.\n' >&2
        return 1
    fi
    if [[ ! -f "$file" ]]; then
        if [[ -f "$custom_dir/app/.jpef-bagisto-initialized" ]]; then
            printf 'Falta el archivo de credenciales del Bagisto instalado; no se generara otro sin modificar la base.\n' >&2
            return 1
        fi
        password=$(od -An -N24 -tx1 /dev/urandom | tr -d ' \n') || return 1
        [[ $password =~ ^[[:xdigit:]]{48}$ ]] || return 1
        (umask 077; set -o noclobber; printf 'Usuario: admin@example.test\nContrasena: %s\n' "$password" > "$file") || return 1
    fi
    chmod 600 "$file" || return 1
    password=$(sed -n 's/^Contrasena: //p' "$file")
    [[ $password =~ ^[[:xdigit:]]{48}$ ]] || return 1
    {
        printf '%s\n' "$password"
        cat <<'BAGISTO_INIT_PHP'
<?php
declare(strict_types=1);
chdir('/var/www/html');
try {
    if (!is_file('.jpef-bagisto-version') || trim(file_get_contents('.jpef-bagisto-version')) !== 'v2.3.19') {
        throw new RuntimeException('No hay una instalacion Bagisto nueva gestionada por JPEF.');
    }
    // Bagisto 2.3.19 hardcodes storage/framework/views.
    if (getenv('JPEF_BAGISTO_COMPILED_VIEWS') === '/var/cache/jpef-bagisto-views') {
        $viewPath = 'config/view.php';
        $viewConfig = file_get_contents($viewPath);
        if ($viewConfig === false) throw new RuntimeException('No se pudo leer la configuracion de vistas de Bagisto.');
        $stock = "realpath(storage_path('framework/views'))";
        $wired = "env('JPEF_BAGISTO_COMPILED_VIEWS', ".$stock.")";
        if (!str_contains($viewConfig, $wired)) {
            if (substr_count($viewConfig, $stock) !== 1) throw new RuntimeException('Configuracion de vistas no reconocida; se conserva sin cambios.');
            if (file_put_contents($viewPath, str_replace($stock, $wired, $viewConfig), LOCK_EX) === false) {
                throw new RuntimeException('No se pudo habilitar el volumen de vistas de Bagisto.');
            }
        }
    }
    foreach (['DB_HOST'=>'db','DB_DATABASE'=>'app','DB_USERNAME'=>'app'] as $key => $value) {
        if (getenv($key) !== $value) throw new RuntimeException('La base no corresponde al entorno local nuevo de JPEF.');
    }
    $dbpass = getenv('DB_PASSWORD');
    $admin = getenv('JPEF_BAGISTO_ADMIN');
    $origin = getenv('JPEF_BAGISTO_ORIGIN');
    if (!preg_match('/^[0-9a-f]{32}$/D', $dbpass ?: '') || !preg_match('/^[0-9a-f]{48}$/D', $admin ?: '')) {
        throw new RuntimeException('Credenciales del entorno no validas.');
    }
    $pdo = null;
    for ($i=0; $i<12; $i++) {
        try {
            $pdo = new PDO('mysql:host=db;port=3306;dbname=app;charset=utf8mb4', 'app', $dbpass, [
                PDO::ATTR_TIMEOUT => 4, PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            ]);
            break;
        } catch (PDOException $e) {
            if ($i === 11) throw new RuntimeException('MySQL/MariaDB no quedo disponible a tiempo.');
            sleep(4);
        }
    }
    if ((int)$pdo->query("SELECT GET_LOCK('jpef-bagisto-initialize-app', 0)")->fetchColumn() !== 1) {
        throw new RuntimeException('Ya se esta inicializando Bagisto.');
    }
    // Existing installs are only checked; an unrecognized nonempty DB is never changed.
    if (is_file('.jpef-bagisto-initialized')) {
        if (!password_verify($admin, (string)$pdo->query("SELECT password FROM admins WHERE email='admin@example.test' AND status=1")->fetchColumn())) {
            throw new RuntimeException('El marcador existente no coincide con la base.');
        }
        exit(0);
    }
    $objects = (int)$pdo->query("SELECT (SELECT COUNT(*) FROM information_schema.tables WHERE TABLE_SCHEMA=DATABASE()) + (SELECT COUNT(*) FROM information_schema.routines WHERE ROUTINE_SCHEMA=DATABASE()) + (SELECT COUNT(*) FROM information_schema.events WHERE EVENT_SCHEMA=DATABASE())")->fetchColumn();
    if ($objects !== 0) throw new RuntimeException('Base no vacia; no se ejecutaron migraciones ni seeders.');

    $current = file_get_contents('.env');
    if (!$current || !preg_match('~^APP_KEY="?base64:[A-Za-z0-9+/=]+"?\r?$~m', $current)) {
        throw new RuntimeException('No se encontro la APP_KEY generada por Composer.');
    }
    $overrides = [
        'APP_ENV'=>'local', 'APP_DEBUG'=>'false', 'APP_URL'=>$origin, 'ASSET_URL'=>$origin,
        'APP_ADMIN_URL'=>'admin', 'APP_LOCALE'=>'en', 'APP_FALLBACK_LOCALE'=>'en',
        'APP_CURRENCY'=>'USD', 'APP_ALLOWED_LOCALES'=>'en', 'APP_ALLOWED_CURRENCIES'=>'USD',
        'DB_CONNECTION'=>'mysql', 'DB_HOST'=>'db', 'DB_PORT'=>'3306', 'DB_DATABASE'=>'app',
        'DB_USERNAME'=>'app', 'DB_PASSWORD'=>$dbpass, 'DB_PREFIX'=>'',
        'SESSION_DRIVER'=>'file', 'CACHE_STORE'=>'file', 'QUEUE_CONNECTION'=>'sync',
        'FILESYSTEM_DISK'=>'public',
    ];
    foreach ($overrides as $name=>$value) {
        $regex = '/^'.preg_quote($name, '/').'=.*$/m';
        $current = preg_match($regex, $current)
            ? preg_replace($regex, $name.'='.$value, $current)
            : rtrim($current)."\n".$name.'='.$value."\n";
    }
    if (file_put_contents('.env', $current, LOCK_EX) === false) throw new RuntimeException('No se pudo escribir la configuracion de Bagisto.');
    require 'vendor/autoload.php';
    $app = require 'bootstrap/app.php';
    $kernel = $app->make(Illuminate\Contracts\Console\Kernel::class);
    $kernel->bootstrap();
    $connection = $app['db']->connection();
    if ($connection->getDatabaseName() !== 'app' || $connection->getConfig('host') !== 'db' || $connection->getDriverName() !== 'mysql' || $connection->getTablePrefix() !== '') {
        throw new RuntimeException('La configuracion efectiva de Laravel no coincide con la base verificada.');
    }
    if ($kernel->call('migrate', ['--force'=>true]) !== 0) throw new RuntimeException('Fallo migrate; no se reintentara sobre tablas parciales.');
    $connection->transaction(function () use ($app, $connection, $admin): void {
        $app->make(Webkul\Installer\Database\Seeders\DatabaseSeeder::class)->run([
            'default_locale'=>'en', 'allowed_locales'=>['en'],
            'default_currency'=>'USD', 'allowed_currencies'=>['USD'],
        ]);
        $connection->table('admins')->updateOrInsert(['id'=>1], [
            'name'=>'JPEF Admin', 'email'=>'admin@example.test',
            'password'=>password_hash($admin, PASSWORD_BCRYPT), 'role_id'=>1, 'status'=>1,
        ]);
        $hash = $connection->table('admins')->where('id', 1)->value('password');
        if (!is_string($hash) || !password_verify($admin, $hash)) throw new RuntimeException('No se pudo verificar el administrador local.');
    });
    if (!is_link('public/storage') && $kernel->call('storage:link') !== 0) throw new RuntimeException('No se pudo crear el enlace de almacenamiento.');
    if (file_put_contents('.jpef-bagisto-initialized', "v2.3.19\n", LOCK_EX) === false) throw new RuntimeException('No se pudo registrar la inicializacion.');
    echo "Base de Bagisto inicializada y usuario administrador verificado.\n";
} catch (Throwable $e) {
    // Unexpected exception traces can embed connection secrets. Show only controlled diagnostics.
    fwrite(STDERR, $e::class === RuntimeException::class ? $e->getMessage().PHP_EOL : "Fallo interno de Bagisto (".$e::class."). Base conservada; no se ejecutara un borrado.\n");
    exit(1);
}
BAGISTO_INIT_PHP
    } | custom_compose exec -T app sh -c '
        set -eu
        JPEF_BAGISTO_ORIGIN=$1
        IFS= read -r JPEF_BAGISTO_ADMIN
        export JPEF_BAGISTO_ORIGIN JPEF_BAGISTO_ADMIN
        if [ "${JPEF_BAGISTO_COMPILED_VIEWS:-}" = /var/cache/jpef-bagisto-views ]; then
            install -d -m 0775 -o www-data -g www-data "$JPEF_BAGISTO_COMPILED_VIEWS"
        fi
        timeout -k 15s 480s php
        chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache
        chmod -R u+rwX,g+rwX /var/www/html/storage /var/www/html/bootstrap/cache
    ' sh "$origin" || return 1

    custom_bagisto_wait_http "$origin" || return 1
    printf 'Bagisto verificado por HTTP: %s/ y %s/admin/login\n' "$origin" "$origin"
    printf 'Credenciales de administrador (archivo privado): %s\n' "$file"
}

# A cold site may compile views on first request. Require a complete HTTP response.
custom_bagisto_wait_http() {
    local origin=$1 route http attempt
    for route in '/' '/admin/login'; do
        printf 'Comprobando Bagisto HTTP: %s%s\n' "$origin" "$route"
        for attempt in 1 2 3 4; do
            if ! http=$(curl --noproxy '*' -sS --connect-timeout 4 --max-time 30 \
                -o /dev/null -w '%{http_code}' "$origin$route" 2>/dev/null); then
                http=000
            fi
            [[ $http != 200 ]] || break
            printf 'Bagisto %s: intento %s/4, HTTP %s.\n' "$route" "$attempt" "${http:-000}"
            case "${http:-000}" in 000|502|503|504) ;; *) break ;; esac
            [[ $attempt == 4 ]] || sleep 3
        done
        if [[ $http != 200 ]]; then
            printf 'Bagisto no supero HTTP en %s (HTTP %s); aplicacion y base conservadas.\n' "$route" "${http:-000}" >&2
            custom_bagisto_http_diagnostics
            return 1
        fi
    done
}

custom_bagisto_http_diagnostics() {
    local -a services
    printf 'Diagnostico automatico de Bagisto (ultimas 60 lineas por servicio):\n' >&2
    custom_compose ps --all --format '{{.Service}} {{.State}}' 2>/dev/null || :
    services=(app)
    if custom_compose config --services 2>/dev/null | grep -qx web; then services+=(web); fi
    custom_compose logs --no-color --tail 60 "${services[@]}" 2>&1 | custom_bagisto_log_categories 'Apache/PHP o Nginx' || :
    custom_compose exec -T app sh -c '
        for file in /var/www/html/storage/logs/laravel*.log; do
            [ -f "$file" ] || continue
            tail -n 60 -- "$file"
        done
    ' 2>&1 | custom_bagisto_log_categories 'Laravel' || :
}

custom_bagisto_log_categories() {
    LC_ALL=C awk -v source="$1" '
        { s = tolower($0) }
        s ~ /permission denied|operation not permitted|not writable/ { perm++ }
        s ~ /sqlstate|connection refused|connection reset/ { db++ }
        s ~ /timed out|timeout|maximum execution time/ { tm++ }
        s ~ /fatal error|uncaught|exception|memory size/ { fatal++ }
        s ~ /upstream|fastcgi|proxy_fcgi/ { gateway++ }
        END { printf "%s: permisos=%d, conexion=%d, timeout=%d, errores PHP=%d, proxy=%d\n", source, perm, db, tm, fatal, gateway }
    ' >&2
}
