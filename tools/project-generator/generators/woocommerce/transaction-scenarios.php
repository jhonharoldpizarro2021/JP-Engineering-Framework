<?php
// Only invoked by the fresh-local-demo path; no gateway or notification is used.
if (!defined('ABSPATH') || !class_exists('WooCommerce')) exit(1);
if (get_option('jpef_transactions_demo_ready') === 'yes') return;
add_filter('pre_wp_mail', '__return_true', PHP_INT_MAX);
if (get_option('jpef_bulk_fixture_complete') !== 'yes') WP_CLI::error('Falta el fixture de tienda');
if (!\Automattic\WooCommerce\Utilities\OrderUtil::custom_orders_table_usage_is_enabled()) WP_CLI::error('HPOS no activo');

$customer=get_user_by('login','jpef_prueba_customer');
if (!$customer || !in_array('customer',$customer->roles,true) ||
    get_user_meta($customer->ID,'_jpef_demo_role',true)!=='customer') WP_CLI::error('Falta el cliente demo con acceso.');

// A local synthetic downloadable file deliberately contains no sensitive data.
$uploads=wp_upload_dir();
$target=trailingslashit($uploads['basedir']).'woocommerce_uploads';
if (!wp_mkdir_p($target)) WP_CLI::error('No se pudo crear el directorio de archivos demo');
if (false===file_put_contents($target.'/jpef-guia-demo.txt',"Estudio Norte. Archivo de prueba sin contenido personal.\n")) {
    WP_CLI::error('No se pudo escribir el archivo de muestra');
}
$id=wc_get_product_id_by_sku('JPEF-DEMO-DOWNLOAD');
$product=$id ? wc_get_product($id) : new WC_Product_Simple();
if (!$id) {
    $photo=get_page_by_path('jpef-tienda-foto-accesorios',OBJECT,'attachment');
    $file=new WC_Product_Download();
    $file->set_id(md5('jpef-guia-demo'));
    $file->set_name('Guía de muestra');
    // Full approved local WooCommerce uploads URL for default Woo downloads handling.
    $file->set_file(trailingslashit($uploads['baseurl']).'woocommerce_uploads/jpef-guia-demo.txt');
    $product->set_name('Guía digital de muestra');
    $product->set_status('publish');
    $product->set_sku('JPEF-DEMO-DOWNLOAD');
    $product->set_description('Archivo ficticio para verificar el flujo de descarga de WooCommerce.');
    $product->set_regular_price('12.00');
    $product->set_virtual(true);
    $product->set_downloadable(true);
    $product->set_downloads([$file]);
    if ($photo) $product->set_image_id($photo->ID);
    $product->save();
}

function jpef_demo_scenario_order($key, $kind, $customer, $product) {
    $id=(int)get_option($key);
    $order=$id ? wc_get_order($id) : false;
    if ($id && (!$order || $order->get_created_via()!=='jpef-demo' ||
        $order->get_meta('_jpef_demo_scenario')!==$kind ||
        (int)$order->get_customer_id()!==(int)$customer->ID)) {
        WP_CLI::error("Pedido demo no identificable: $kind. No se altera ni se reemplaza.");
    }
    if (!$order) {
        $order=new WC_Order();
        $order->set_status('pending');
        $order->set_created_via('jpef-demo');
        $order->set_customer_id($customer->ID);
        $order->set_billing_email($customer->user_email);
        $order->set_billing_first_name('Cliente');
        $order->set_billing_last_name('Demo');
        $order->update_meta_data('_jpef_demo_scenario',$kind);
        $order->save();
        update_option($key,$order->get_id(),false);
    }
    if (!$order->get_items()) {
        $order->add_product($product,1);
        $order->calculate_totals(false);
        $order->save();
    }
    return $order;
}

$download=jpef_demo_scenario_order('jpef_demo_download_order_id','descarga',$customer,$product);
if (!$download->has_status('completed')) $download->update_status('completed','Compra de práctica JPEF');
wc_downloadable_product_permissions($download->get_id());
$permitted=array_filter(wc_get_customer_available_downloads($customer->ID),static fn($entry) =>
    (int)$entry['order_id']===$download->get_id() && (int)$entry['product_id']===$product->get_id()
);
if (!$permitted) WP_CLI::error('La descarga demo no está disponible para el cliente.');

$refunded=jpef_demo_scenario_order('jpef_demo_refund_order_id','reembolso',$customer,$product);
if (!$refunded->get_refunds()) {
    $refund=wc_create_refund([
       'amount'=>$refunded->get_total(), 'reason'=>'Reembolso de práctica JPEF',
       'order_id'=>$refunded->get_id(), 'refund_payment'=>false, 'restock_items'=>false,
    ]);
    if (is_wp_error($refund)) WP_CLI::error($refund->get_error_message());
}
// wc_create_refund() loads and updates its own order instance. Re-read persistent state.
$refunded=wc_get_order($refunded->get_id());
if (!$refunded || !$refunded->has_status('refunded') || !$refunded->get_refunds()) {
    WP_CLI::error('El reembolso demo no quedó registrado.');
}
update_option('jpef_transactions_demo_ready','yes',false);
WP_CLI::success('Cliente demo con descarga disponible y pedido reembolsado separado; sin pasarela.');
