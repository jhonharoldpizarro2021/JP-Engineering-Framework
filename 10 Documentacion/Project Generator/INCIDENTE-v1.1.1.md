# v1.1.1 — Corrección de construcción PHP

Base: v1.1.0 Partial RC. El log del usuario muestra compilación de intl exitosa y fallo en install-modules tras configurar OPcache en PHP 8.6. La hipótesis es recompilación de una extensión integrada; no se ha reproducido con Docker.

Cambios: módulo infrastructure/php/install-extensions.sh detecta extensiones cargadas, compila individualmente las ausentes y comprueba su carga. GD se configura con JPEG y FreeType. OPcache se habilita en php.ini. El resolvedor consulta el feed PHP 8 y rechaza sufijos prerelease; no certifica compatibilidad de aplicaciones ni disponibilidad de tags. Se resuelve antes de crear directorios. Se conserva contenido de WordPress al descargar y se evita una segunda construcción tras bootstrap. Se añade comprobación básica de caché. No se modifican plantillas predeterminadas ni Bagisto.

Pruebas: sintaxis Bash, ayuda CLI, simulación del instalador con OPcache presente y mysqli ausente, menú personalizado opción 4 y generación de Dockerfile con PHP 8.4 explícito sin iniciar Docker. No se ha probado Docker, Windows, API PHP en vivo, instalación WordPress/WooCommerce, HPOS, Redis real ni checkout. Usar un entorno nuevo; no borrar volúmenes anteriores. La unificación de instaladores sigue pendiente.
