# Bagisto Magic AI — Capability Note

Bagisto v2.3.19 incluye el paquete `Webkul/MagicAI` y permite configurar desde
el panel administrativo capacidades de generación de contenido, imágenes,
traducción de reseñas y mensajes de checkout.

## Decisión del MVP

Magic AI queda identificado como capacidad disponible, pero fuera del alcance
del generador y del cierre del sprint actual.

Las API keys:

- no se incluyen en el ZIP;
- no se agregan al contrato público;
- no se guardan en evidencias;
- deben administrarse como secretos.

Su incorporación futura requerirá un ADR, análisis de costos, privacidad,
proveedor, modelos permitidos y controles de publicación humana.
