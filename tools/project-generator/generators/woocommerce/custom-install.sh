# @function ensure_woocommerce
# @purpose ensure woocommerce.
# @params Sin posiciones detectadas; puede usar $@ o contexto.
# @return Estado Bash; errores segun contrato del cuerpo.
# @context Contexto Bash heredado del orquestador; revisar variables locales y globales.
# @related custom_app, custom_orders_table_usage_is_enabled, custom_wp
# @principles SRP: objetivo de separacion; cumplimiento sujeto a pruebas.
ensure_woocommerce() {
        printf "Instalando WooCommerce...\n"
        if ! custom_wp plugin is-installed woocommerce; then custom_wp plugin install woocommerce || fail 'Descarga WooCommerce fallida'; fi
        if ! custom_wp plugin is-active woocommerce; then
            custom_wp plugin activate woocommerce || fail 'Activacion WooCommerce fallida'
        fi
        custom_wp plugin is-active woocommerce || fail 'WooCommerce inactivo' 
        printf 'Verificando esquema WooCommerce antes de generar datos...\n'
        custom_wp eval 'if (!is_callable(["WC_Install","get_missing_base_tables"])) WP_CLI::error("Required WooCommerce schema API unavailable"); $missing=WC_Install::get_missing_base_tables(); if ($missing) { WC_Install::create_tables(); $missing=WC_Install::get_missing_base_tables(); } if ($missing) WP_CLI::error("Missing required tables: ".implode(", ",$missing)); WP_CLI::success("WooCommerce base schema verified");' || fail 'No se pudo inicializar el esquema WooCommerce'
        # Woo may record its install version during activation. Keep its normal compatibility and sync guards.
        if [[ $(custom_wp option get woocommerce_custom_orders_table_enabled 2>/dev/null || true) != yes ]]; then custom_wp wc hpos enable || fail 'No se pudo habilitar HPOS'; fi
        custom_wp eval 'global $wpdb; foreach (["woocommerce_attribute_taxonomies","woocommerce_order_items","woocommerce_order_itemmeta","wc_product_meta_lookup","wc_orders","wc_order_addresses","wc_order_operational_data","wc_orders_meta"] as $s) { $t=$wpdb->prefix.$s; if ($wpdb->get_var($wpdb->prepare("SHOW TABLES LIKE %s",$wpdb->esc_like($t)))!==$t) WP_CLI::error("Missing ".$t); } if (!\Automattic\WooCommerce\Utilities\OrderUtil::custom_orders_table_usage_is_enabled()) WP_CLI::error("HPOS inactive");' || fail 'Esquema WooCommerce o HPOS incompleto'
        printf "Configurando HPOS y Redis...\n"
        custom_wp option update woocommerce_hpos_datastore_caching_enabled yes || fail 'HPOS cache no configurada'
        custom_wp config set WP_REDIS_HOST redis
        custom_wp config set WP_REDIS_CLIENT predis
        if ! custom_wp plugin is-installed redis-cache; then custom_wp plugin install redis-cache; fi
        # Do not load Woo onboarding callbacks in the two Redis setup commands.
        custom_wp --skip-plugins=woocommerce plugin activate redis-cache || fail 'No se pudo activar Redis Object Cache'
        custom_wp --skip-plugins=woocommerce redis enable || fail 'Redis no habilitado'
        custom_wp eval 'if (!wp_using_ext_object_cache()) WP_CLI::error("Object cache inactive"); $k="jpef_probe"; wp_cache_set($k,"ok","jpef",60); if (wp_cache_get($k,"jpef")!=="ok") WP_CLI::error("Cache probe failed");' 
        printf 'Configurando tienda publica de demostracion...\n'
        custom_wp option update woocommerce_coming_soon no || fail 'No se pudo publicar la tienda'
        custom_wp option update woocommerce_store_pages_only no || fail 'No se pudo configurar visibilidad'
        custom_wp cache flush || fail 'No se pudo limpiar cache'
        jpef_demo_accounts 2
        printf "Importando fixture SQL por lotes...\n"
        custom_app sh -c 'set -e; f=$(mktemp); trap '\''rm -f "$f"'\'' EXIT; cat > "$f"; wp --allow-root --path=/var/www/html eval-file "$f"' < "$FRAMEWORK_ROOT/tools/project-generator/woocommerce-demo-seed.php" || fail 'Seed WooCommerce fallido'
        custom_wp eval 'global $wpdb; foreach (["wc_orders","wc_order_addresses","wc_order_operational_data","wc_orders_meta"] as $s) { $t=$wpdb->prefix.$s; if ($wpdb->get_var($wpdb->prepare("SHOW TABLES LIKE %s",$wpdb->esc_like($t)))!==$t) WP_CLI::error("Missing ".$t); } if (!\Automattic\WooCommerce\Utilities\OrderUtil::custom_orders_table_usage_is_enabled()) WP_CLI::error("HPOS inactive");'
        custom_app sh -c 'set -e; f=$(mktemp); trap '\''rm -f "$f"'\'' EXIT; cat > "$f"; wp --allow-root --path=/var/www/html eval-file "$f"' < "$FRAMEWORK_ROOT/tools/project-generator/generators/woocommerce/storefront.php" || fail 'Configuracion comercial fallida'
        custom_app sh -c 'set -e; f=$(mktemp); trap '\''rm -f "$f"'\'' EXIT; cat > "$f"; wp --allow-root --path=/var/www/html eval-file "$f"' < "$FRAMEWORK_ROOT/tools/project-generator/generators/woocommerce/transaction-scenarios.php" || fail 'Escenarios transaccionales incompletos'
        custom_wp plugin get woocommerce --field=version
        custom_app sh -c 'chown -R www-data:www-data /var/www/html' || fail "Permisos WooCommerce fallidos"
}
