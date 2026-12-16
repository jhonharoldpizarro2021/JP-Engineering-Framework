#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../generators/wordpress/custom-install.sh"
package=$'[Paquete WordPress] versión oficial 7.2\nDownloading WordPress 7.2 (en_US)...\nSuccess: WordPress downloaded.\nPaquete verificado; núcleo copiado'
out=$(jpef_report_wordpress_package "$package"$'\nUsing cached file /cache/wp.zip...')
[[ $out == *'Reutilizando WordPress 7.2 desde el caché local.'* && $out == *'Paquete verificado'* ]]
[[ $out != *Downloading* && $out != *Internet* ]]
out=$(jpef_report_wordpress_package "$package")
[[ $out == *'WordPress 7.2 descargado por Internet.'* && $out != *Downloading* ]]
echo 'PASS: mensajes de caché y descarga real diferenciados.'
