<?php
// Fresh demo store presentation; never overwrite an existing customer homepage.
if (!defined('ABSPATH') || !class_exists('WooCommerce')) exit(1);
if (get_option('jpef_demo_storefront_ready') === 'yes') return;
if (get_option('jpef_bulk_fixture_complete') !== 'yes') WP_CLI::error('Fixture demo no disponible');
require_once ABSPATH.'wp-admin/includes/image.php';
require_once ABSPATH.'wp-admin/includes/file.php';
require_once ABSPATH.'wp-admin/includes/media.php';
$categories=['accesorios'=>'Accesorios','computacion'=>'Computación','hogar'=>'Hogar','movilidad'=>'Movilidad'];
function jpef_store_photo($slug,$label) {
    $photo=get_page_by_path('jpef-tienda-foto-'.$slug,OBJECT,'attachment');
    if ($photo && wp_attachment_is_image($photo->ID)) return $photo->ID;
    $data=file_get_contents('/tmp/jpef-demo-assets/'.$slug.'.jpg');
    if (!$data) WP_CLI::error('Fotografía local ausente: '.$slug);
    $upload=wp_upload_bits('jpef-tienda-'.$slug.'.jpg',null,$data);
    if ($upload['error']) WP_CLI::error($upload['error']);
    $id=wp_insert_attachment(['post_name'=>'jpef-tienda-foto-'.$slug,'post_mime_type'=>'image/jpeg','post_title'=>$label,'post_status'=>'inherit'],$upload['file'],0,true);
    if (is_wp_error($id)) WP_CLI::error($id->get_error_message());
    wp_update_attachment_metadata($id,wp_generate_attachment_metadata($id,$upload['file']));
    update_post_meta($id,'_wp_attachment_image_alt',$label.' – imagen ilustrativa');
    return $id;
}
foreach ($categories as $slug=>$label) {
    $term=get_term_by('slug',$slug,'product_cat');
    if (!$term) WP_CLI::error('Categoria ausente: '.$slug);
    $attachment=(int)get_term_meta($term->term_id,'thumbnail_id',true);
    if (!$attachment || !wp_attachment_is_image($attachment)) {
        $attachment=jpef_store_photo($slug,$label);
        update_term_meta($term->term_id,'thumbnail_id',$attachment);
    }
    $ids=get_posts(['post_type'=>'product','post_status'=>'publish','numberposts'=>-1,'fields'=>'ids','meta_key'=>'_jpef_demo_product','meta_value'=>'1','tax_query'=>[['taxonomy'=>'product_cat','field'=>'term_id','terms'=>[$term->term_id]]]]);
    foreach ($ids as $id) if (!get_post_thumbnail_id($id)) set_post_thumbnail($id,$attachment);
}
$page=get_page_by_path('jpef-inicio');
if (!$page) {
    $hero=wp_get_attachment_image(jpef_store_photo('portada','Estudio Norte'),'large',false,['style'=>'display:block;width:100%;aspect-ratio:21/9;object-fit:cover;border-radius:1rem']);
    $shop=esc_url(get_permalink(wc_get_page_id('shop')));
    $intro='<p><strong>ESTUDIO NORTE · TIENDA DEMO</strong></p><h2>Elige herramientas para tu próximo proyecto</h2><p>Prueba el catálogo, el carrito y la compra con datos ficticios. Las fotografías son ilustrativas.</p><p><a class="button" href="'.$shop.'">Explorar el catálogo</a></p>'.$hero;
    $id=wp_insert_post(['post_type'=>'page','post_status'=>'publish','post_name'=>'jpef-inicio','post_title'=>'Inicio','post_content'=>$intro.'<h2>Explora por colección</h2>[product_categories number="4" columns="4" hide_empty="0"]<h2>Selección del catálogo</h2>[products limit="8" columns="4" orderby="date" order="DESC"]'],true);
    if (is_wp_error($id)) WP_CLI::error($id->get_error_message());
} else $id=$page->ID;
if (get_option('show_on_front')==='posts' || !(int)get_option('page_on_front')) { update_option('page_on_front',$id); update_option('show_on_front','page'); }
// Only remove known untouched starter content, using Trash rather than permanent deletion.
foreach (['hello-world'=>'post','sample-page'=>'page'] as $slug=>$type) {
    $p=get_page_by_path($slug,OBJECT,$type);
    if ($p && (int)$p->ID<=2 && strpos($p->post_content,$type==='post'?'Welcome to WordPress':'This is an example page')!==false) wp_trash_post($p->ID);
}
$menu=wp_get_nav_menu_object('JP Demo');
if (!$menu) { $mid=wp_create_nav_menu('JP Demo'); if(is_wp_error($mid)) WP_CLI::error($mid->get_error_message()); } else $mid=$menu->term_id;
$existing=wp_get_nav_menu_items($mid) ?: []; $assigned=array_map(fn($item)=>(int)$item->object_id,$existing);
foreach ([$id,wc_get_page_id('shop'),wc_get_page_id('cart'),wc_get_page_id('checkout'),wc_get_page_id('myaccount')] as $page_id) {
    if ($page_id<1 || get_post_status($page_id)!=='publish') WP_CLI::error('Pagina comercial ausente');
    if (!in_array($page_id,$assigned,true)) { $item=wp_update_nav_menu_item($mid,0,['menu-item-object-id'=>$page_id,'menu-item-object'=>'page','menu-item-type'=>'post_type','menu-item-status'=>'publish']); if(is_wp_error($item)) WP_CLI::error($item->get_error_message()); }
}
$locations=get_theme_mod('nav_menu_locations',[]); if (empty($locations['primary'])) { $locations['primary']=$mid; set_theme_mod('nav_menu_locations',$locations); }
wp_cache_flush(); wc_delete_product_transients();
$missing=get_posts(['post_type'=>'product','post_status'=>'publish','numberposts'=>1,'fields'=>'ids','meta_query'=>[['key'=>'_jpef_demo_product','value'=>'1'],['key'=>'_thumbnail_id','compare'=>'NOT EXISTS']]]);
if ($missing) WP_CLI::error('Productos demo sin imagen');
update_option('jpef_demo_storefront_ready','yes'); WP_CLI::success('Portada, menu e imagenes demo configurados');
