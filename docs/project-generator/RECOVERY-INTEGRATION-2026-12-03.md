# Recovery Patch Integration — 2026-12-03

## Inspección del ZIP recibido
- Archivo: `JP-Engineering-Framework-Project-Generator-v1.0.20-Windows-Recovery-Patch-2026-12-02.zip`
- SHA-256: `9163bed09688c928e3acc08a54e771933edb300aef36ac5c58a444cfa16c2171`
- ZIP integrity: PASS.
- El propio registro `RECOVERY-2026-12-02.md` declara que el parche parte de v1.0.20 y que Universal Docker Environment Manager no está presente.

## Problemas encontrados al intentar usarlo como reemplazo
1. El ejecutable `tools/project-generator/bin/jp` está basado en v1.0.20: carece de generación/verificación WooCommerce incorporada en v1.0.23+.
2. Su `require_docker()` no conserva la selección `DOCKER_CONTEXT=desktop-linux` que sí existe en v1.0.23+.
3. Su `jp.ps1` usa `Get-Command bash`; puede resolver el `bash.exe` de WSL en vez del Git Bash de Git for Windows. La versión v1.0.23+ ya contiene el resolvedor estricto y se conserva.
4. Su menú CLI no ofrece WooCommerce; su `INICIAR.bat` no conserva el menú más completo de la v1.0.23+.
5. El parche no incorpora Universal Docker Environment Manager; lo reconoce expresamente como trabajo pendiente.

## Integración aplicada
Se usó v1.0.24 (construida sobre v1.0.23) como base. Se portaron solo el diagnóstico `doctor`/`diagnose` y el menú CLI, adaptándolos para conservar WooCommerce y los destinos existentes. Se agregó el acceso de diagnóstico al BAT sin reemplazar el `jp.ps1` seguro ni el mecanismo de contexto Docker Desktop.

## Seguridad de datos
No se ejecutó `reset`, `cleanup`, `docker volume rm`, ni se eliminó información del usuario. El comando `down` sigue siendo el apagado no destructivo existente.
