<?php
if (!defined('ABSPATH')) exit(1);
if (get_option('jpef_editorial_demo') === 'yes') return;
// Keep any chosen homepage intact; only a new preview gets the demo layout.
if (get_option('show_on_front') === 'page' && (int)get_option('page_on_front') > 0) return;
require_once ABSPATH.'wp-admin/includes/image.php';
require_once ABSPATH.'wp-admin/includes/file.php';
require_once ABSPATH.'wp-admin/includes/media.php';
function jpef_demo_media($slug, $label) {
    $existing=get_page_by_path('jpef-foto-'.$slug,OBJECT,'attachment');
    if ($existing && wp_attachment_is_image($existing->ID)) return $existing->ID;
    $data=file_get_contents('/tmp/jpef-demo-assets/'.$slug.'.jpg');
    if (!$data) WP_CLI::error('Fotografía local ausente: '.$slug);
    $upload=wp_upload_bits('jpef-'.$slug.'.jpg',null,$data);
    if ($upload['error']) WP_CLI::error($upload['error']);
    $id=wp_insert_attachment(['post_name'=>'jpef-foto-'.$slug,'post_mime_type'=>'image/jpeg','post_title'=>$label,'post_status'=>'inherit'],$upload['file'],0,true);
    if (is_wp_error($id)) WP_CLI::error($id->get_error_message());
    wp_update_attachment_metadata($id,wp_generate_attachment_metadata($id,$upload['file']));
    update_post_meta($id,'_wp_attachment_image_alt',$label);
    return $id;
}
function jpef_demo_post($slug,$type,$title,$content,$extra=[]) {
    $existing=get_page_by_path($slug,OBJECT,$type);
    if ($existing) return $existing->ID;
    $id=wp_insert_post(array_merge(['post_name'=>$slug,'post_type'=>$type,'post_status'=>'publish','post_title'=>$title,'post_content'=>$content],$extra),true);
    if (is_wp_error($id)) WP_CLI::error($id->get_error_message());
    return $id;
}
$term=term_exists('cuaderno-de-proyectos','category') ?: wp_insert_term('Cuaderno de proyectos','category',['slug'=>'cuaderno-de-proyectos']);
if (is_wp_error($term)) WP_CLI::error($term->get_error_message());
$category=(int)$term['term_id'];
$about=jpef_demo_post('jpef-estudio','page','El estudio','<p>Bitácora de un estudio digital: ideas, herramientas y procesos de desarrollo. Contenido ficticio para probar este entorno local.</p>');
$journal=jpef_demo_post('jpef-cuaderno','page','Cuaderno','');
$cards='';
foreach ([
    'computacion'=>['Un espacio de trabajo reproducible','Cómo organizar herramientas, requisitos y pruebas para empezar con el pie derecho.'],
    'hogar'=>['Diseñar para leer mejor','El ritmo, la jerarquía y el espacio en una página también hacen parte de la experiencia.'],
    'movilidad'=>['Probar en distintos dispositivos','Tres preguntas para comprobar que la experiencia es clara fuera del escritorio.'],
] as $slug=>[$title,$copy]) {
    $aid=jpef_demo_media($slug,$title);
    $id=jpef_demo_post('jpef-'.$slug,'post',$title,'<p>'.esc_html($copy).'</p>',['post_category'=>[$category],'comment_status'=>'open']);
    if (!get_post_thumbnail_id($id)) set_post_thumbnail($id,$aid);
    if (!get_comments(['post_id'=>$id,'author_email'=>'demo-lectora@example.test','number'=>1])) {
        wp_insert_comment(['comment_post_ID'=>$id,'comment_author'=>'Lectora de prueba','comment_author_email'=>'demo-lectora@example.test','comment_content'=>'Gracias por compartir el proceso.','comment_approved'=>1]);
    }
    $cards.='<article>'.wp_get_attachment_image($aid,'large',false,['style'=>'width:100%;aspect-ratio:4/3;object-fit:cover;border-radius:1rem']).'<h3><a href="'.esc_url(get_permalink($id)).'">'.esc_html($title).'</a></h3><p>'.esc_html($copy).'</p></article>';
}
$hero=jpef_demo_media('portada','Equipo trabajando en un estudio');
$front=jpef_demo_post('jpef-inicio','page','Estudio abierto','<p><strong>ESTUDIO ABIERTO · BITÁCORA DIGITAL</strong></p><h2>Ideas que se convierten en proyectos</h2><p>Explora este sitio editorial de demostración y prueba una navegación con contenido realista.</p><p><a href="'.esc_url(get_permalink($about)).'">Conoce el estudio</a> · <a href="'.esc_url(get_permalink($journal)).'">Leer el cuaderno</a></p>'.wp_get_attachment_image($hero,'large',false,['style'=>'display:block;width:100%;aspect-ratio:21/9;object-fit:cover;border-radius:1rem']).'<h2>Últimas publicaciones</h2><div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,15rem),1fr));gap:1.5rem">'.$cards.'</div>');
update_option('page_for_posts',$journal);
update_option('page_on_front',$front);
update_option('show_on_front','page');
update_option('jpef_editorial_demo','yes');
WP_CLI::success('Portada editorial, entradas, comentarios e imágenes locales listos.');
