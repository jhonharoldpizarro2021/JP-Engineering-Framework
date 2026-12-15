# Release Notes — Project Generator MVP v1.0.20

## Estado

`COMMIT BLOCKED — REPOSITORY SYNC REQUIRED`

## Origen

- GitHub: `jhonharoldpizarro2021/JP-Engineering-Framework`;
- rama: `main`;
- commit base: `719a468b3aca1ae8ca0dde4994c411c25f8157df`;
- versión GitHub: `1.0.0`;
- ZIP fuente: `JP-Engineering-Framework-Project-Generator-MVP-v1.0.19-Consolidated-Release-Candidate.zip`;
- SHA-256 fuente: `0cf531d1ff35a74425fd2caff0e41a5f304b604262ff67a8d93e123a78899bb8`.

## Incorporado

- validación GitHub inicial y final;
- trazabilidad artefacto/commit;
- automatización condicionada de rama, commits y PR;
- verificación remota;
- estados de sincronización;
- restricción de merge.

## Gate pendiente

`./jp verify release` debe producir `result=PASSED`.

## Plan Git posterior

- rama: `release/v1.0.20`;
- commits atómicos conforme a Commit Convention;
- Pull Request hacia `main` porque `develop` no está confirmado como rama disponible;
- merge requiere autorización adicional.
