# v1.1.5 — instalación WordPress personalizada
- Comparada v1.0.23: volumen nativo y WordPress oficial; la versión antigua inicia WordPress antes de WP-CLI.
- Nuevos proyectos WP/WC: volumen nativo wpdata, instalador temporal único, descarga en /tmp, copia sin sobrescribir archivos existentes, inicio web al finalizar.
- Proyectos existentes mantienen su montaje y credenciales; no se migran ni borran datos.
- PHP, puertos, credenciales, seed y otros generadores sin cambios.
- Validación: sintaxis Bash, integridad ZIP y manifiesto; Docker/Windows no disponibles.
