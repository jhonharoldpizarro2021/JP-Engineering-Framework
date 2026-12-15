# Project Generator 2.0.0-rc.1

**Estado:** candidato para pruebas en la rama release/v2.0.0-rc.1, sin aprobación estable.

## Propósito

JPEF codifica la forma de trabajar de Jhon: conservar un proceso repetible aun bajo presión, para dedicar el esfuerzo a construir y corregir, no a recordar comandos ni reconstruir decisiones. El generador convierte ese enfoque en una secuencia comprobable: configuración, creación, diagnóstico y evidencia.

## Alcance de esta revisión

| Flujo | Evidencia que se debe recoger |
| --- | --- |
| Docker Custom y WordPress | El perfil elegido se conserva, el entorno arranca, WordPress termina de instalarse y el panel abre sin volver a pedir la configuración inicial. |
| Docker Custom y WooCommerce demo | La tienda abre, muestra datos de demostración, HPOS está activo y un pedido de prueba puede completarse. Tras un reinicio, catálogo y pedido siguen presentes. |
| Docker Custom y Bagisto | La aplicación y la administración responden; verificar base de datos, recursos y persistencia en el entorno elegido. |
| Opciones 10–14 | Fuera de la certificación de este RC. Su presencia en un menú no implica que pasaron pruebas. |

La matriz indica **qué se debe probar**, no qué ya pasó. No se certifican Windows, Docker Desktop ni los casos de extremo a extremo por haber superado un chequeo estático.

## Prueba rápida y recuperación

1. Usa la rama candidata en una carpeta independiente del sitio activo. En Windows, inicia con `INICIAR.bat`; usa Docker Desktop con el motor activo. Si el diagnóstico falla, corrige primero Docker/Compose y registra lo que devolvió.
2. Elige Crear nuevo entorno (motor Custom), revisa los valores y elige el tipo de proyecto. Usa un nombre nuevo para distinguir la prueba de entornos previos.
3. Primero registra el resultado del arranque; después comprueba la aplicación y las validaciones de la tabla. Anota el nombre del entorno, el perfil, el puerto real y el resultado observado.
4. Si falla, identifica la fase y conserva la primera línea de error y su contexto. Antes de reintentar, revisa el estado y los logs del mismo entorno. No borres volúmenes ni reinicies todos los proyectos por defecto. Tras corregir la causa, reintenta el paso indicado y registra si cambió el resultado.
5. Solo deben reutilizarse descargas terminadas y verificadas. Una instalación interrumpida o un archivo incompleto no es un resultado de caché válido: no equivale a una descarga limpia ni a una aplicación instalada.

Para los comandos de diagnóstico y operación, consulta el [manual del generador](README.md). La evidencia específica de esta candidata debe conservarse separada de los resultados de versiones anteriores.

## Evidencia de la preparación

Realizado en Linux: sintaxis Bash y análisis sintáctico PHP 8.3; pruebas simuladas de ocupación de puertos, regreso al menú tras error de Docker, bloqueo de instalación con checksum inválido y reutilización de imágenes; análisis YAML de tres composiciones generadas. No hubo Docker Engine, PHP en ejecución ni Windows en esa revisión. El checkout, la persistencia, las descargas por archivo en contenedor, la inicialización completa y el login de Bagisto están pendientes de ejecución real. La candidata contiene la demostración de WordPress y WooCommerce, no un marketplace ni un catálogo completo de Bagisto.
