<?php
// Only invoked by the fresh-local-demo path; no gateway or notification is used.
if (!defined('ABSPATH') || !class_exists('WooCommerce')) exit(1);
if (get_option('jpef_transactions_demo_ready') === 'yes') return;
if (get_option('jpef_bulk_fixture_complete') !== 'yes') WP_CLI::error('Falta el fixture de tienda');
if (!\Automattic\WooCommerce\Utilities\OrderUtil::custom_orders_table_usage_is_enabled()) WP_CLI::error('HPOS no activo');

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
$orderId=(int)get_option('jpef_demo_refund_order_id');
$order=$orderId ? wc_get_order($orderId) : false;
if ($orderId && !$order) WP_CLI::error('El pedido de reembolso registrado no existe; no se reemplazará.');
if (!$order) {
    $order=wc_create_order(['status'=>'pending','created_via'=>'jpef-demo']);
    if (is_wp_error($order)) WP_CLI::error($order->get_error_message());
    update_option('jpef_demo_refund_order_id',$order->get_id(),false);
}
if (!$order->get_items()) {
    $order->set_billing_first_name('Cliente');
    $order->set_billing_last_name('Demo');
    $order->add_product($product,1);
    $order->calculate_totals(false);
    $order->save();
}
if (!$order->get_refunds()) {
    $refund=wc_create_refund([
       'amount'=>$order->get_total(), 'reason'=>'Reembolso de práctica JPEF',
       'order_id'=>$order->get_id(), 'refund_payment'=>false, 'restock_items'=>false,
    ]);
    if (is_wp_error($refund)) WP_CLI::error($refund->get_error_message());
}
update_option('jpef_transactions_demo_ready','yes',false);
WP_CLI::success('Descargable y reembolso local preparados; no se usó pasarela.');
