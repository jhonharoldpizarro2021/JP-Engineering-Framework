# Project Generator 1.1.0 — candidato parcial

INICIAR.bat (Batch) → jp.ps1 (PowerShell) → bin/jp (Bash).
menus/projects.sh contiene el menú compartido. environments/default.sh conserva la infraestructura histórica; environments/custom.sh recoge el perfil y renderiza Compose. generators/ contiene las funciones históricas extraídas por tecnología. core/versions.sh consulta PHP.net para PHP personalizado automático.

## Límites
El menú es compartido, pero los instaladores personalizados todavía son distintos. La combinación WordPress + Bagisto personalizada se rechaza explícitamente. Las etiquetas oficiales de WordPress predeterminado son flotantes, no garantizan la última versión PHP. Bagisto y PostgreSQL conservan restricciones de versiones. No se certifica Docker, Windows, HPOS, Redis ni checkout. No se cambia el repositorio remoto.
