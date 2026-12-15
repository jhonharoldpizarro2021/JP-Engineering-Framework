# JP Project Generator v1.0.25

## Objetivo
Integrar las mejoras útiles de recuperación de Windows del paquete del 2 de diciembre sin reemplazar la base funcional v1.0.23/v1.0.24 ni perder WooCommerce, Bagisto o el contexto Docker Desktop.

## Cambios
- `./jp doctor` y alias `./jp diagnose`.
- Menú interactivo `./jp menu` con WordPress, WooCommerce, Bagisto, generación conjunta, estado y apagado seguro.
- Opción 7 de diagnóstico en `INICIAR.bat`.
- Se conserva `jp.ps1` de la v1.0.23+, que localiza Git Bash de Git for Windows y rechaza `C:\Windows\System32\bash.exe` (WSL).
- Se conserva la selección de contexto `desktop-linux` del ejecutable base.

## Limitación de alcance
Este release integra recuperación y diagnóstico de Windows. No implementa todavía el Universal Docker Environment Manager ni la configuración libre de servidores de clientes. El paquete de recuperación original también declara esa funcionalidad como ausente.

## Pruebas
Ver `VALIDATION-REPORT-1.0.25.md`. La ejecución real de Docker y Windows debe completarse en el equipo destino.
