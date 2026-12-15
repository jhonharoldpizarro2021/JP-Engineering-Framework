// PHP -r source: HTML arrives on stdin; argv[1] is the canonical origin.
$html = stream_get_contents(STDIN);
$base = $argv[1];
$found = [];
foreach (['css'=>'~<link\b[^>]*>~i','js'=>'~<script\b[^>]*>~i'] as $kind=>$pattern) {
    preg_match_all($pattern,$html,$tags);
    foreach ($tags[0] as $tag) {
        if ($kind==='css' && !preg_match('~\brel=["\x27]stylesheet["\x27]~i',$tag)) continue;
        if (!preg_match('~\b'.($kind==='css'?'href':'src').'=["\x27]([^"\x27]+)["\x27]~i',$tag,$m)) continue;
        $u=html_entity_decode($m[1],ENT_QUOTES|ENT_HTML5);
        if (str_starts_with($u,'/') && !str_starts_with($u,'//')) $u=$base.$u;
        if (str_starts_with($u,'//')) $u='http:'.$u;
        $host=parse_url($u,PHP_URL_HOST);
        if (!str_starts_with($u,$base.'/')) {
            if (in_array($host,['localhost','127.0.0.1'],true)) { fwrite(STDERR,"Origen local inconsistente: $u\n"); exit(1); }
            continue;
        }
        $found[$kind][$u]=true;
    }
}
if (empty($found['css']) && !preg_match('~<style\b[^>]*>[^<]*\{[^<]+~i',$html)) { fwrite(STDERR,"Sin CSS local referenciado ni estilos inline\n"); exit(1); }
if (empty($found['js'])) fwrite(STDERR,"Este HTML no referencia JS local; no se exige JavaScript si el tema no lo usa.\n");
foreach ($found as $kind=>$urls) foreach ($urls as $u=>$_) echo "$kind\t$u\n";
