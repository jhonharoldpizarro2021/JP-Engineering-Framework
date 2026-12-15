#!/bin/sh
set -eu
for extension in "$@"; do
    case "$extension" in opcache) module='Zend OPcache';; *) module="$extension";; esac
    if php -r 'exit(extension_loaded($argv[1]) ? 0 : 1);' "$module"; then
        echo "PHP extension already available: $extension"
        continue
    fi
    echo "Installing PHP extension: $extension"
    if [ "$extension" = gd ]; then docker-php-ext-configure gd --with-freetype --with-jpeg; fi
    docker-php-ext-install "$extension"
    php -r 'exit(extension_loaded($argv[1]) ? 0 : 1);' "$module" || { echo "PHP extension unavailable: $extension" >&2; exit 1; }
done
