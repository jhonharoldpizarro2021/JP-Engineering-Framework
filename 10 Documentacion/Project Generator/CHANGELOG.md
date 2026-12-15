## 1.1.3
- Arranque permanente antes de WP-CLI; diagnostico BD visible y acotado.

# 1.1.0
- Extracción de módulos del CLI.
- Menú común y selección explícita por identificador de proyecto.
- PHP personalizado automático mediante API oficial; versión manual conservada.
- Renombrado de carpeta documental sin tilde.
- WordPress predeterminado usa etiquetas oficiales sin fijar PHP 8.2.

## 1.1.1
- Corrección de compilación PHP personalizada y diagnóstico por extensión. Véase INCIDENTE-v1.1.1.md.

## 1.1.2
- Elimina consulta obligatoria a PHP.net; latest usa alias oficial PHP 8 por variante y distribución, con build --pull. Versiones explícitas se conservan.
- Prueba real del menú Bash con valores por defecto, opción 4 y generación sin iniciar: PASS, FROM php:8-apache-trixie, target 2.
- Docker/Windows y disponibilidad remota de tags no verificados. No garantiza compatibilidad de todas las aplicaciones ni completa unificación de instaladores.

# v1.1.4 — 2026-12-09
- Conserva .env y configuración al reutilizar un entorno existente.
- Si existe volumen huérfano, asigna nombre alternativo sin borrar datos.
- Busca puerto disponible desde el solicitado (Docker y comprobación TCP local).
- Error 1045/1044 termina inmediatamente; no cambia contraseñas de bases existentes.
- No modifica generadores predeterminados ni instalador PHP.
- Un entorno previamente dañado requiere recuperar su .env original o crear otro nombre.
- Pruebas: sintaxis Bash y simulación de puertos Docker; Docker/Windows reales no disponibles. La comprobación de puerto no constituye una reserva atómica.

# v1.1.5 — instalación WordPress personalizada
- Comparada v1.0.23: volumen nativo y WordPress oficial; la versión antigua inicia WordPress antes de WP-CLI.
- Nuevos proyectos WP/WC: volumen nativo wpdata, instalador temporal único, descarga en /tmp, copia sin sobrescribir archivos existentes, inicio web al finalizar.
- Proyectos existentes mantienen su montaje y credenciales; no se migran ni borran datos.
- PHP, puertos, credenciales, seed y otros generadores sin cambios.
- Validación: sintaxis Bash, integridad ZIP y manifiesto; Docker/Windows no disponibles.

## 1.1.6
- Reparacion y verificacion del nucleo WordPress.

## 1.1.7
- Menú y contrato de perfil comunes; motor clásico conservado explícitamente. Véase INCIDENTE-v1.1.7.md.

## 1.1.8
- Esquema WooCommerce y HPOS verificados antes del seed; correo demo suprimido y progreso visible.

## 1.1.9
- Tema activo validado e instalado si falta; Storefront para WC. Diagnostico WP y comprobacion HTTP publica. Instalacion y activacion WC separadas; esquema comprobado antes de HPOS y seed.

## 1.1.10
- Sustituye get_tables (inventario de desinstalacion) por get_missing_base_tables; wc_email_unsubscribes retirada en WC 11.2.0. Reparacion nativa solo si faltan tablas obligatorias.
- HPOS verificado por OrderUtil; fallo explicito del seed; comprobacion HTTP adicional de checkout (no prueba de compra).
- Referencia: https://woocommerce.github.io/code-reference/files/woocommerce-includes-class-wc-install.html
- Sin prueba Docker/Windows en este entorno.

## 1.1.11
- Canonical loopback URL for WordPress configuration and output; catalog archive probe; local CSS/JS origin, HTTP and MIME checks. No Docker runtime test available.

## Project Generator 1.1.14
- Normalize WordPress volume permissions after all installation steps; directories 755, public files 644, configuration and debug log 640. Verify access as nginx user before HTTP checks. Bulk fixture unchanged. Docker runtime not tested.

## 1.1.17-RC — 2026-12-15
- Integración Git de fuentes v1.1.17; herramientas administrativas opcionales. Manual integral v2.0 incorporado.
- Ver notas y registro de verificación; estado RC, no estable.
