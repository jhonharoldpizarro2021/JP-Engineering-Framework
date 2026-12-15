generate_woocommerce_demo() {
    local wordpress_container seed_file

    log "Instalando WooCommerce sobre la instancia WordPress existente..."

    if ! wp_cli plugin is-installed woocommerce >/dev/null 2>&1; then
        wp_cli plugin install woocommerce --activate
    else
        wp_cli plugin update woocommerce
        wp_cli plugin activate woocommerce
    fi

    wp_cli plugin is-active woocommerce >/dev/null 2>&1 \
        || fail "WooCommerce no quedó activo."

    # Configuración regional y activación de HPOS mediante la CLI oficial de
    # WooCommerce. --for-new-shop evita forzar una migración en tiendas con
    # pedidos previos; este flujo crea una instancia WordPress nueva.
    wp_cli eval '
        update_option("woocommerce_currency", "COP");
        update_option("woocommerce_default_country", "CO:DC");
        update_option("woocommerce_store_address", "Calle 26");
        update_option("woocommerce_store_city", "Bogota");
        update_option("woocommerce_store_postcode", "110111");
    '
    if [[ "$(wp_cli option get woocommerce_custom_orders_table_enabled 2>/dev/null || true)" != "yes" ]]; then
        wp_cli wc hpos enable --for-new-shop
    fi

    wp_cli option update woocommerce_hpos_datastore_caching_enabled yes
    wordpress_container="$(require_env_value "${RUNTIME_ENV}" "WORDPRESS_CONTAINER_NAME")"
    seed_file="${FRAMEWORK_ROOT}/tools/project-generator/woocommerce-demo-seed.php"

    [[ -f "${seed_file}" ]] || fail "No existe el seeder de WooCommerce: ${seed_file}"

    # MSYS_NO_PATHCONV es imprescindible aquí: el destino después de ':' es
    # una ruta Linux del contenedor y no una ruta del host Windows.
    local seed_file_host
    seed_file_host="$(host_path_for_docker "${seed_file}")" \
        || fail "No se pudo resolver la ruta host del seeder de WooCommerce."
    MSYS_NO_PATHCONV=1 docker cp "${seed_file_host}" \
        "${wordpress_container}:/var/www/html/wp-content/jpef-woocommerce-demo-seed.php"

    if ! wp_cli eval-file /var/www/html/wp-content/jpef-woocommerce-demo-seed.php; then
        MSYS_NO_PATHCONV=1 docker exec "${wordpress_container}" \
            rm -f /var/www/html/wp-content/jpef-woocommerce-demo-seed.php || true
        fail "El seeder de WooCommerce no pudo completar la carga demo."
    fi

    [[ "$(wp_cli option get woocommerce_custom_orders_table_enabled)" == "yes" ]] \
        || fail "HPOS no quedó habilitado."
    wp_cli eval 'global $wpdb; if (!$wpdb->get_var($wpdb->prepare("SHOW TABLES LIKE %s", $wpdb->prefix . "wc_orders"))) { WP_CLI::error("No existe la tabla HPOS wc_orders."); }'

    MSYS_NO_PATHCONV=1 docker exec "${wordpress_container}" \
        rm -f /var/www/html/wp-content/jpef-woocommerce-demo-seed.php

    wp_cli plugin is-active woocommerce >/dev/null 2>&1 \
        || fail "La verificación final de WooCommerce falló."

    verify_woocommerce
    log "WooCommerce y datos demo verificados. Tienda: http://localhost:8080"
}

verify_woocommerce() {
    local wordpress_url product_count customer_count order_count

    require_curl
    [[ -f "${WORDPRESS_DIR}/compose.yml" ]] \
        || fail "WordPress no ha sido generado; no se puede verificar WooCommerce."

    wp_cli plugin is-active woocommerce >/dev/null \
        || fail "WooCommerce no está activo."

    [[ "$(wp_cli option get woocommerce_currency)" == "COP" ]] \
        || fail "La moneda de WooCommerce no es COP."

    [[ "$(wp_cli option get woocommerce_custom_orders_table_enabled)" == "yes" ]] \
        || fail "HPOS no está habilitado."

    wp_cli eval '
        global $wpdb;
        foreach (["wc_orders", "wc_order_addresses", "wc_order_operational_data", "wc_orders_meta"] as $suffix) {
            $table = $wpdb->prefix . $suffix;
            if (!$wpdb->get_var($wpdb->prepare("SHOW TABLES LIKE %s", $table))) {
                WP_CLI::error("Falta la tabla HPOS: " . $table);
            }
        }
        foreach (["shop", "cart", "checkout", "myaccount"] as $page) {
            $id = wc_get_page_id($page);
            if ($id < 1 || !get_post($id)) {
                WP_CLI::error("Falta la página WooCommerce: " . $page);
            }
        }
        foreach (["cod", "bacs", "cheque"] as $gateway) {
            $settings = get_option("woocommerce_" . $gateway . "_settings", []);
            if (!is_array($settings) || ($settings["enabled"] ?? "no") !== "yes") {
                WP_CLI::error("El método de pago demo no está habilitado: " . $gateway);
            }
        }
        foreach (["accesorios", "computacion", "hogar", "movilidad"] as $slug) {
            if (!term_exists($slug, "product_cat")) {
                WP_CLI::error("Falta la categoría demo: " . $slug);
            }
        }
        $coupon = new WC_Coupon("JPEFDEMO10");
        if (!$coupon->get_id()) {
            WP_CLI::error("Falta el cupón demo JPEFDEMO10.");
        }
    '

    product_count="$(wp_cli eval 'echo count(wc_get_products(["limit"=>-1,"return"=>"ids","meta_key"=>"_jpef_demo_product","meta_value"=>"1"]));')"
    customer_count="$(wp_cli eval 'echo count(get_users(["role"=>"customer","meta_key"=>"_jpef_demo_customer","meta_value"=>"1","fields"=>"ID","number"=>0]));')"
    order_count="$(wp_cli eval 'echo count(wc_get_orders(["limit"=>-1,"return"=>"ids","meta_key"=>"_jpef_demo_order","meta_value"=>"1"]));')"

    [[ "${product_count}" -ge 1000 ]] \
        || fail "Catálogo demo incompleto: ${product_count}/1000 productos."
    [[ "${customer_count}" -ge 300 ]] \
        || fail "Clientes demo incompletos: ${customer_count}/300."
    [[ "${order_count}" -ge 1000 ]] \
        || fail "Pedidos demo incompletos: ${order_count}/1000."

    wordpress_url="$(require_env_value "${RUNTIME_ENV}" "WORDPRESS_URL")"
    curl -fsS "${wordpress_url}" >/dev/null \
        || fail "La portada WordPress no responde: ${wordpress_url}"

    log "WOOCOMMERCE_VERIFIED — 1000 productos, 300 clientes, 1000 pedidos, páginas, pagos y las 4 tablas HPOS verificados."
}
