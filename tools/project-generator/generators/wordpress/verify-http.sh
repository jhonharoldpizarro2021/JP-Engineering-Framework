# @function custom_verify_http
# @purpose custom verify http.
# @params Sin posiciones detectadas; puede usar $@ o contexto.
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Consultar cuerpo para estado y efectos; no se presume pureza.
# @related custom_app, custom_compose, custom_dir, custom_wp
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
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
                        grep -Eqi 'ESTUDIO NORTE|Bienvenido a nuestra tienda demo' "$body" && break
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
        local asset_status
        actual=$(curl --noproxy '*' -sS --max-time 20 -o /dev/null -w '%{http_code} %{content_type}' "$asset") || fail "Recurso inaccesible: $asset"
        asset_status=${actual%% *}; actual=${actual#* }
        printf '[Recurso %s] %s HTTP %s %s\n' "$mime" "$asset" "$asset_status" "$actual"
        [[ $asset_status == 200 ]] || fail "HTTP inesperado para $asset: $asset_status"

        case "$mime:$actual" in css:text/css*|js:*javascript*|js:*ecmascript*) ;; *) fail "MIME invalido: $asset ($actual)";; esac
    done <<< "$assets"
    rm -f "$body"
    printf 'HTTP WordPress verificado: %s\n' "$url"
}
# @function custom_normalize_wp_permissions
# @purpose custom normalize wp permissions.
# @params Sin posiciones detectadas; puede usar $@ o contexto.
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Consultar cuerpo para estado y efectos; no se presume pureza.
# @related custom_app
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
custom_normalize_wp_permissions() {
    printf 'Normalizando permisos del volumen WordPress...\n'
    custom_app sh -c 'set -eu; root=/var/www/html; chown -R www-data:www-data "$root"; find "$root" -type d -exec chmod 755 {} +; find "$root" -type f ! -name wp-config.php ! -name debug.log -exec chmod 644 {} +; chmod 640 "$root/wp-config.php"; if [ -f "$root/wp-content/debug.log" ]; then chmod 640 "$root/wp-content/debug.log"; fi' || fail 'No se pudieron normalizar permisos WordPress'
}
