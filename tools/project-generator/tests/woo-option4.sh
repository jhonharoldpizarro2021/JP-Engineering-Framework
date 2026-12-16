#!/usr/bin/env bash
# Exercise the actual option 4 menu, generator, and HTTP checks with external services mocked.
set -euo pipefail
repo=${1:-$(cd "$(dirname "$0")/../../.." && pwd)}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/mock" "$work/repo"
(cd "$repo"; tar -cf - jp VERSION tools/project-generator) | tar -xf - -C "$work/repo"
export JPEF_TEST_STATE="$work"
cat > "$work/mock/docker" <<'DOCKER'
#!/usr/bin/env bash
set -euo pipefail
if [[ $1 == compose && ${2:-} == -p ]]; then
    shift 3
    case "$1 ${2:-}" in
        'config --images') printf '%s\n' mariadb:latest redis:alpine; exit;;
        'config --services') printf '%s\n' app db redis; exit;;
    esac
fi
case "$1 ${2:-}" in
    'exec -i') shift 3;;
    'exec -T') shift 3;;
    '--version ') echo 'Docker version simulated'; exit;;
    'compose version') echo 'Docker Compose version simulated'; exit;;
    'context ls') echo desktop-linux; exit;;
    'info '| 'ps --format'| 'volume ls'| 'volume inspect'| 'volume create'| 'config -q'| 'pull '*| 'up '*| 'stop app'| 'run '*| 'build app'| 'ps '| 'rm -f') exit 0;;
    'image inspect') echo sha256:test; exit;;
esac
case "$1" in
    wp)
        shift 3
        if [[ $1 == --skip-plugins=woocommerce ]]; then shift; fi
        case "$1 $2" in
            'option get')
                case "$3" in
                    stylesheet) echo storefront;;
                    woocommerce_shop_page_id) echo 22;;
                    woocommerce_checkout_page_id) echo 23;;
                    woocommerce_myaccount_page_id) echo 24;;
                esac;;
            'core verify-checksums') [[ -e "$JPEF_TEST_STATE/core" ]];;
            'config set'|'core is-installed'|'option update'|'plugin is-installed'|'plugin is-active'|'cache flush'|'redis enable'|'plugin activate'|'wc hpos')
                if [[ "$1 $2" == 'wc hpos' ]]; then : > "$JPEF_TEST_STATE/hpos"; fi
                ;;
            'plugin get') echo '11.3.2-simulado';;
            'user get') returncode=1; exit "$returncode";;
            'user create') cat >/dev/null;;
            'eval '*)
                case "$2" in
                    *'wc_get_products'*) echo 25;;
                    *'Object cache inactive'*) : > "$JPEF_TEST_STATE/redis";;
                esac;;
            *) printf 'Mock WP inesperado: %s %s\n' "$1" "$2" >&2; exit 98;;
        esac;;
    sh)
        case "$2 ${3:-}" in
            '-s ') cat >/dev/null; : > "$JPEF_TEST_STATE/core";;
            *'tar -xf'*) tar -tf - > "$JPEF_TEST_STATE/photos";;
            *'eval-file'*)
                if [[ ${5:-} == 2 ]]; then
                    cat > "$JPEF_TEST_STATE/accounts-input"
                    grep -Fq 'jpef_prueba_customer' "$JPEF_TEST_STATE/accounts-input"
                    printf 'Rol: shop_manager\nRol: customer\n'
                else
                    cat >> "$JPEF_TEST_STATE/seed-input"
                fi;;
            *'chown'*) ;;
            *) printf 'Mock sh inesperado\n' >&2; exit 98;;
        esac;;
    php)
        case "$2 $3" in
            *'mysqli_init'*) echo 'BD conectada';;
            *'echo PHP_VERSION'*) echo '8.3';;
            *)
                cat >/dev/null
                if [[ "${4:-}" == http:* ]]; then
                    printf 'css\t%s/style.css\njs\t%s/main.js\n' "$4" "$4"
                fi;;
        esac;;
    test) exit 0;;
    *) printf 'Mock Docker inesperado: %s %s\n' "$1" "${2:-}" >&2; exit 99;;
esac
DOCKER
cat > "$work/mock/curl" <<'CURL'
#!/usr/bin/env bash
set -euo pipefail
url= out=/dev/null fmt=
while (($#)); do
    case "$1" in
        -o) out=$2; shift;;
        -w) fmt=$2; shift;;
        http://*) url=$1;;
    esac
    shift
done
test -n "$url"
type=text/html
case "$url" in
    */wp-login.php) body='<form id="loginform"></form>';;
    *'&p=25') body='<main id="product-25">producto</main>';;
    *'add-to-cart=25') : > "$JPEF_TEST_STATE/cart"; body='<main>Carrito</main>';;
    *'page_id=23') test -f "$JPEF_TEST_STATE/cart"; body='<form class="woocommerce-checkout"></form>';;
    */style.css) type=text/css; body='main {}';;
    */main.js) type=application/javascript; body='void 0';;
    */|*'post_type=product') body='<main>ESTUDIO NORTE</main>';;
    *) exit 98;;
esac
printf '<html>%s</html>\n' "$body" > "$out"
case "$fmt" in
    '%{http_code} %{content_type}') printf '200 %s' "$type";;
    '%{http_code}') printf 200;;
    '%{url_effective}') printf '%s' "$url";;
esac
CURL
chmod +x "$work/mock/"*
cd "$work/repo"
export PATH="$work/mock:$PATH"
{ printf '1\nwoo-regresion\n'; for ((i=0;i<10;i++)); do printf '\n'; done; printf '4\ns\nn\n0\n'; } |
    bash ./jp menu > "$work/menu" 2>&1
if ! grep -Fq 'HTTP WordPress verificado:' "$work/menu"; then cat "$work/menu"; exit 1; fi
grep -Fq '4) Generar WooCommerce con datos demo' "$work/menu"
! grep -Fq 'Operación fallida' "$work/menu"
p="$work/repo/03 Proyectos/generated/custom/woo-regresion"
[[ $(cat "$p/project-target") == 2 ]]
test -f "$p/.jpef-setup-ready"
test -f "$work/hpos" && test -f "$work/redis" && test -f "$work/cart"
grep -Fq 'Rol: shop_manager' "$p/ACCESOS-DEMO.local.txt"
grep -Fq 'Rol: customer' "$p/ACCESOS-DEMO.local.txt"
grep -Fxq 'portada.jpg' "$work/photos"
test -s "$work/seed-input"
test -s "$work/accounts-input"
grep -Fq 'name: jpef-package-cache-v2' "$p/compose.yml"
grep -Fq '[Recurso css]' "$work/menu"; grep -Fq '[Recurso js]' "$work/menu"
printf 'PASS: opción 4 via menú real, demo, roles, HPOS, Redis, carrito y checkout (Docker/WP-CLI/HTTP simulados).\n'
