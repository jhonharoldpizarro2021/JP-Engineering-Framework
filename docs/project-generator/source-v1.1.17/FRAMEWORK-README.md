# README

**Framework:** JP Engineering Framework  
**Version:** 1.0.0  
**Release:** Foundation  
**Status:** Stable  
**Owner:** Jhon Harold Pizarro  
**Project Director:** JP Engineering Framework  

---

# Road to Software Architect 2030 - JP Engineering Framework
Repositorio oficial para estándares, guías, plantillas y decisiones de ingeniería del **JP Engineering Framework**.

---

## Bienvenido

Bienvenido al **JP Engineering Framework**.

Este repositorio representa un camino de evolución profesional enfocado en transformar experiencia práctica de desarrollo de software en conocimiento estructurado, aplicable y reutilizable.

El objetivo es construir un ecosistema personal de ingeniería que documente procesos, arquitecturas, estándares y aprendizajes obtenidos durante la evolución hacia el rol de **Software Architect**.

---

# ¿Qué es el JP Engineering Framework?

El **JP Engineering Framework** es un sistema de conocimiento y prácticas de ingeniería de software diseñado para organizar:

- Arquitectura de software.
- Desarrollo profesional.
- Estándares técnicos.
- Automatización.
- Calidad de software.
- Gestión de proyectos.
- Aprendizaje continuo.

No es únicamente un repositorio de código.

Es un framework de ingeniería que integra experiencia, documentación, procesos y proyectos reales.

---

# ¿Quién soy?

Soy **Jhon Harold Pizarro**.

Tengo más de diez años de experiencia desarrollando soluciones de software, con especialización en tecnologías como **WordPress y PHP**, además de experiencia trabajando con diferentes ecosistemas backend, frontend, bases de datos, infraestructura y herramientas modernas de desarrollo.

Durante años mi aprendizaje fue principalmente autodidacta mediante:

- Libros.
- Documentación técnica.
- Cursos.
- Proyectos reales.
- Experiencia profesional.

Este proyecto representa la evolución de esa experiencia hacia un conocimiento organizado y orientado a arquitectura de software.

---

# ¿Por qué existe este proyecto?

Durante muchos años adquirí conocimientos técnicos de manera independiente, resolviendo problemas reales y construyendo soluciones para diferentes necesidades.

El propósito de este framework es convertir esa experiencia acumulada en:

- Conocimiento estructurado.
- Procesos repetibles.
- Documentación profesional.
- Mejores prácticas.
- Proyectos demostrables.

La meta es construir una base sólida para la transición desde **Senior Software Developer** hacia **Software Architect**.

---

# Objetivo

Construir un framework personal de ingeniería que permita:

- Diseñar software con visión arquitectónica.
- Aplicar buenas prácticas de desarrollo.
- Mejorar procesos técnicos.
- Documentar decisiones importantes.
- Crear soluciones escalables y mantenibles.

Proporcionar una arquitectura documental escalable, modular y trazable para definir prácticas de ingeniería de software, arquitectura, operaciones, gobernanza e inteligencia artificial.

---

# Filosofía de aprendizaje

El aprendizaje dentro del JP Engineering Framework se basa en:

- Aprender construyendo.
- Documentar lo aprendido.
- Aplicar teoría en proyectos reales.
- Mejorar continuamente.
- Convertir experiencia en conocimiento reutilizable.

---

## Estructura

- `standards/software-development/`: prácticas de desarrollo, revisión, calidad y seguridad.
- `standards/architecture/`: arquitectura de software, diseño de sistemas y modelado.
- `standards/operations/`: DevOps, despliegues, incidentes y liberaciones.
- `standards/artificial-intelligence/`: colaboración, prompts y gobernanza de IA.
- `standards/project-management/`: planificación y gestión de proyectos.
- `standards/governance/`: ciclo de vida documental, riesgos y conocimiento.
- `standards/templates/`: plantillas reutilizables para nuevos estándares.
- `docs/`: documentación transversal del Framework.
- `assets/`: recursos compartidos.

## Estados documentales

- Backlog
- Knowledge Extraction
- Architecture
- Draft
- CEO Review
- Approved
- Published
- Maintenance
- Deprecated

## Niveles de cumplimiento

- 🔴 **Mandatory**
- 🟡 **Recommended**
- 🔵 **Optional**

## Primer estándar

El primer estándar aprobado es:

[Git Workflow Standard](./standards/software-development/git-workflow/Git-Workflow-Standard.md)

## Gobierno documental

Todo estándar debe incluir como mínimo:

- `README.md` como portada y navegación.
- Documento normativo con nombre explícito.
- `CHANGELOG.md`.
- `METADATA.yaml`.
- `REVIEW.md`.
- `DECISIONS.md`.

## Licencia

La licencia definitiva del repositorio debe ser aprobada por el propietario antes de su publicación pública.


---

# Project Generator MVP

El Framework incorpora su primer punto de ejecución para generar proyectos
oficiales:

- sitio personal WordPress;
- JP Service Store.

PowerShell:

`.\jp.ps1 generate all`

Git Bash:

`./jp generate all`

La documentación completa está en:

`docs/project-generator/`

## Complete Implementation Protocol

El Framework incorpora el estándar físico para el comando:

`Ejecuta implementación completa.`

Ruta:

`standards/artificial-intelligence/ai-collaboration-protocol/`

El protocolo obliga a verificar GitHub, usar el ZIP aprobado más reciente
cuando corresponda, ejecutar o clasificar pruebas, sincronizar documentación,
generar artefactos físicos y emitir un estado verificable.


## Inicio del generador en Windows

Ejecute `INICIAR.bat` mediante doble clic y seleccione WordPress, WooCommerce, JP Service Store (Bagisto) o WordPress + Bagisto. Requiere Docker Desktop con el contexto `desktop-linux` y Git for Windows (Git Bash).

### Entornos personalizados (v1.0.26, candidato parcial)

Ejecute INICIAR.bat y seleccione 2. Consulte [alcance y pruebas](docs/project-generator/RELEASE-1.0.26.md).
