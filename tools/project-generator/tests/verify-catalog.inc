$html = stream_get_contents(STDIN);
if (preg_match('~(?:add-to-cart(?:=|&#61;)[1-9][0-9]*\b|data-product_id=["\x27][1-9][0-9]*["\x27]|class=["\x27][^"\x27]*\bpost-[1-9][0-9]*\b[^"\x27]*\btype-product\b)~i', $html)) exit(0);
fwrite(STDERR, "Catalogo sin enlaces o identificadores de productos renderizados\n"); exit(1);
