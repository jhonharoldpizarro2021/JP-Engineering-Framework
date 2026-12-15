# v1.1.4 — 2026-12-09
- Conserva .env y configuración al reutilizar un entorno existente.
- Si existe volumen huérfano, asigna nombre alternativo sin borrar datos.
- Busca puerto disponible desde el solicitado (Docker y comprobación TCP local).
- Error 1045/1044 termina inmediatamente; no cambia contraseñas de bases existentes.
- No modifica generadores predeterminados ni instalador PHP.
- Un entorno previamente dañado requiere recuperar su .env original o crear otro nombre.
- Pruebas: sintaxis Bash y simulación de puertos Docker; Docker/Windows reales no disponibles. La comprobación de puerto no constituye una reserva atómica.
