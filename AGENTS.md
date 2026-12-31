# RHP — Workspace

Directorio raíz que agrupa los repositorios de RHP (Resulto Healthcare Platform). Este
repositorio solo contiene el maestro de repositorios ([`repos.txt`](repos.txt)) y los scripts
para sincronizarlos; el código vive en los subdirectorios.

## Estructura

- **Cada subdirectorio `rhp-*` es un repositorio git independiente**, con su propio remoto e
  historial, y está excluido en el `.gitignore` del workspace. Los cambios en su código se
  commitean **dentro de ese repositorio**, nunca en el raíz.
- El repositorio raíz solo versiona `repos.txt`, los scripts `sync-repos.*`, el `README.md`,
  este fichero, el `.gitignore`, la configuración de servidores MCP ([`.mcp.json`](.mcp.json)), el
  launchpad local (`launchpad/`), las definiciones de recursos FHIR (`fhir-resources/`) y la
  documentación de ViDAL Vademecum (`vidal-docs/`).
- [`fhir-resources/`](fhir-resources/) **no es un repositorio**: es un directorio del raíz con las
  definiciones oficiales de los recursos FHIR. No figura en `repos.txt` y sus cambios se commitean
  en el repositorio raíz. Ver [Definiciones de recursos FHIR](#definiciones-de-recursos-fhir).
- [`vidal-docs/`](vidal-docs/) **no es un repositorio**: es un directorio del raíz con la
  documentación en PDF de las APIs de ViDAL Vademecum. No figura en `repos.txt` y sus cambios se
  commitean en el repositorio raíz. Ver [Integración con ViDAL Vademecum](#integración-con-vidal-vademecum).
- [`launchpad/`](launchpad/) no es un repositorio: es un sandbox de Fiori launchpad que sirve
  todas las aplicaciones `rhp-ui-*` desde su código local. Su configuración UI5 (`ui5*.yaml`) se
  genera con `generate.js` a partir de `repos.txt` y de los inbounds de cada `manifest.json`: no
  se edita a mano. Ver [`launchpad/README.md`](launchpad/README.md).
- Grupos de repositorios:
  - `rhp-docs-development-guide` — guías de desarrollo (Markdown, sin código).
  - `rhp-abap-core` — backend ABAP de `/RHP/CORE`, serializado con abapGit (`objects/`, `tabledata/`).
    **No se commitea código ABAP en este repositorio**: se actualiza únicamente al liberar una
    orden de transporte. Los cambios ABAP se hacen en el sistema SAP, dentro de una orden; al
    terminar, no hay nada que commitear ni que proponer commitear en `rhp-abap-core`.
  - `rhp-ui-*` — aplicaciones UI5/Fiori, una por recurso clínico.
- Para añadir o quitar un repositorio del proyecto, edita `repos.txt` y ejecuta
  `./sync-repos.sh` (o `sync-repos.ps1`); ver [`README.md`](README.md).

## Instrucciones para agentes

- Las instrucciones para agentes viven en ficheros **`AGENTS.md`**, tanto en el workspace como
  en cada repositorio que las tenga (hoy, `rhp-docs-development-guide`).
- **No se crean ficheros `CLAUDE.md`.** Claude Code carga `AGENTS.md` automáticamente solo si
  no hay ningún `CLAUDE.md` en el directorio de trabajo ni por encima: un `CLAUDE.md` en el
  workspace o en un repositorio impediría que se cargara su `AGENTS.md`.
- Al trabajar desde el raíz del workspace, el `AGENTS.md` de un repositorio no se carga por
  adelantado: solo llega cuando se lee un fichero de ese repositorio. Si la tarea cae en un
  repositorio con `AGENTS.md`, **léelo explícitamente antes de empezar** y aplica sus reglas
  dentro de ese repositorio.

## Documentación de SAP (MCP `sap-docs`)

[`.mcp.json`](.mcp.json) configura el servidor MCP `sap-docs`, que busca en la documentación de SAP.
**Úsalo para consultar dudas de ABAP y UI5** (sintaxis, RAP, CDS, APIs, controles, anotaciones de
Fiori elements) en lugar de responder de memoria:

| Herramienta | Úsala para |
|---|---|
| `search` → `fetch` | Punto de partida para ABAP y UI5: `search` localiza los documentos y `fetch` lee el contenido completo a partir de su `id`. |
| `sap_search_objects`, `sap_get_object_details` | Saber si un objeto SAP está liberado y cuál es su sucesor. |
| `abap_feature_matrix` | Saber desde qué release existe una característica de ABAP. |
| `ui5_version_diff` | Novedades, correcciones y deprecaciones entre dos versiones de UI5. |
| `sap_community_search` | Errores concretos y soluciones prácticas, si `search` no basta. |

- Escribe las consultas **en inglés**: la documentación indexada está casi toda en ese idioma.
- RHP es ABAP Cloud sobre S/4HANA 2025, Cloud Private Edition y on-premise: usa `abapFlavor: "cloud"`
  en las búsquedas de lenguaje ABAP y `system_type: "private_cloud"` en las de objetos (por defecto es
  `public_cloud`). Vale para las dos ediciones: SAP publica una sola lista de APIs liberadas para ambas.
- En UI5, comprueba que lo que encuentres existe en la `minUI5Version` del `manifest.json` de la
  aplicación; no todas usan la misma.
- Para ABAP, complementa a las guías de `rhp-docs-development-guide`, no las sustituye: ver
  [Desarrollo y análisis ABAP](#desarrollo-y-análisis-abap).
- Es un servidor público de terceros, no de SAP: no incluyas en las consultas código de RHP,
  credenciales ni datos de pacientes o clientes.

## Definiciones de recursos FHIR

Los recursos clínicos de RHP modelan recursos de HL7 FHIR. [`fhir-resources/`](fhir-resources/)
contiene las `StructureDefinition` oficiales de **FHIR R5 (5.0.0)**, un fichero
`<recurso>.profile.json` por recurso y tipo de dato (`careplan.profile.json`,
`address.profile.json`, `codeableconcept.profile.json`…).

**Antes de desarrollar, revisar o analizar un recurso o una entidad que lo represente** (tablas,
CDS, BDEF, entidades hijas, aplicaciones `rhp-ui-*`), toma como referencia su definición en
`fhir-resources/` en lugar de deducir la estructura de memoria:

- `snapshot.element` es la definición completa: cada elemento con su `path`, cardinalidad
  (`min`/`max`), tipo (`type`), descripción (`short`, `definition`) y, si es codificado, su
  `binding` (fuerza y `valueSet`). Usa ese orden de elementos como orden de los campos.
- Los tipos de dato (`Address`, `Identifier`, `Period`, `CodeableConcept`…) tienen su propio
  fichero: consúltalo al construir las entidades hijas que los representan.
- Los ficheros son grandes (hasta varios MB): no los leas enteros. Extrae solo lo necesario, por
  ejemplo los `path`, cardinalidades y tipos de `snapshot.element`:

  ```bash
  node -e 'require("./fhir-resources/careplan.profile.json").snapshot.element.forEach(e=>console.log(e.path,e.min+".."+e.max,(e.type||[]).map(t=>t.code).join("|")))'
  ```

- Si una entidad de RHP se aparta de la definición FHIR (elementos omitidos, cardinalidad
  distinta), debe ser una decisión explícita: señálala en lugar de darla por buena.

## Integración con ViDAL Vademecum

Antes de desarrollar, revisar o analizar cualquier integración con ViDAL Vademecum, consulta la
documentación de [`vidal-docs/`](vidal-docs/) en lugar de deducir el comportamiento de las APIs:

| Fichero | Úsalo para |
|---|---|
| `VIDALIntegrated-RESTIntegrationGuide.pdf` | **Referencia principal** (español, 18/06/2025). API REST: medicamentos (VMP, producto, presentación, UCD), documentación e información estructurada, codificación de patologías y alergias, Módulo de Apoyo a la Decisión (alertas), alternativas por VMP/ATC, WADL/XSD y actualizaciones incrementales. |
| `VIDAL Integrated - REST Integration Guide.pdf` | Original internacional en inglés (03/06/2024) de la guía anterior. Si las dos difieren, manda la más reciente (hoy, la española). |
| `Vidal_Vademecum_WebServices_documentacion_ws_custom.pdf` | Datos locales de España de precios, financiación y prescripción (tablas `efects`, `financing_data`, `prices`) y sus servicios web de consulta y actualización incremental (`getTableData_new`, `SearchUpdatesTable`, `getLastDataByDate` y variantes `*All`). |
| `Vidal_Vademecum_WebServices_documentacion_es.pdf` | Base de conocimiento completa por país en extracciones XML/JSON/CSV (06/11/2023): modelo de datos y descripción de todas sus tablas (`cim10`, `commonnamegroup`, `galenicform`, `indicationgroup`…) y los mismos servicios web que la guía `ws_custom`. |

- Los servicios web de las dos guías `Vidal_Vademecum_WebServices_*` son dos fuentes distintas, y
  cada valor del parámetro `c` solo funciona con su subdominio (verificado contra la API; las
  guías no lo dicen):
  - `https://wsdata.vademecum.es` con `c=es` (código de país): base de conocimiento clínica.
  - `https://wsvademecum.vademecum.es` con `c=ws_custom`: datos locales de precios, financiación
    y prescripción (`prices`, `financing_data`, `efects` y `bifimed`, esta última sin documentar).

  Si se cruzan `c` y subdominio, la API responde con un error del parámetro `c`. Si se pide una
  tabla del otro servicio, responde con un error de `tableName`.
- Son PDF: léelos con `pdftotext -layout <fichero> -` (de `poppler-utils`); el índice está en las
  primeras páginas, así que lee primero `-l 4` y luego solo las páginas de la sección necesaria
  (`-f <inicio> -l <fin>`).
- Las peticiones de ejemplo para probar las APIs están en la colección de Bruno de
  `bruno-vidal-api`.

## Desarrollo y análisis ABAP

**Antes de desarrollar, revisar, analizar o documentar cualquier objeto ABAP de RHP, lee la
documentación de [`rhp-docs-development-guide`](rhp-docs-development-guide/).** Aplica tanto al
código de `rhp-abap-core` como al trabajo directo contra el sistema SAP.

1. Empieza por [`rhp-docs-development-guide/AGENTS.md`](rhp-docs-development-guide/AGENTS.md):
   contiene el índice de guías con el alcance de cada una y las convenciones del repositorio.
2. Lee **completa** la guía de `how-to-abap/` que cubra la tarea, no solo su resumen en el
   índice. Las guías recogen reglas verificadas contra el sistema que no se deducen del código.
3. Si la tarea toca varios ámbitos, lee todas las guías implicadas. Como orientación:

   | Tarea | Guías |
   |---|---|
   | Cualquier desarrollo ABAP | `general-development.md` (namespace, paquetes, nomenclatura) y `abap-code-style.md` |
   | Mensajes, textos al usuario, excepciones | `messages-and-exceptions.md` |
   | Crear o modificar una entidad RAP | `build-entity-pattern.md`, y la de la entidad hija si aplica (`build-entity-address.md`, `build-entity-identifier.md`, `build-entity-timing.md`) |
   | Tests ABAP Unit | `unit-test.md` |
   | Documentación KTD (`SKTD`) de un BDEF | `generate-knowledge-transfer-document.md` |

   El índice autoritativo es el de `AGENTS.md`; si aparece una guía nueva allí, aplica aunque
   no figure en esta tabla.

4. Si el código existente contradice una guía, la guía describe el patrón objetivo: señala la
   desviación en lugar de copiarla.
5. Las guías usan marcas de confianza (`[V]`, `[E]`, `[I]`) definidas en
   [`rhp-docs-development-guide/README.md`](rhp-docs-development-guide/README.md). Una regla
   marcada `[I]` es una inferencia sin confirmar: no la trates como hecho.

Antes de leer las guías, asegúrate de que el repositorio está al día (`git -C
rhp-docs-development-guide pull --ff-only`, o `./sync-repos.sh`).

### Órdenes de transporte

El MCP `rhp` se conecta a SAP con el usuario `GOLIARDO`, así que la orden que crea y su tarea quedan
a nombre de ese usuario. **La orden debe quedar a nombre de `JRODRIGUEZ`**, para que pueda
localizarla, **y la tarea a nombre de `GOLIARDO`**. Justo después de crear una orden:

1. Reasigna solo la orden: `SAPTransport(action="reassign", id="<orden>", owner="JRODRIGUEZ")`, sin
   `recursive`, que cambiaría también el propietario de la tarea.
2. Comprueba con `SAPTransport(action="get", id="<orden>")` que la orden es de `JRODRIGUEZ` y la
   tarea de `GOLIARDO`. Si no es así, corrígelo antes de asignar objetos a la orden.

`SAPTransport(action="list")` solo muestra por defecto las órdenes del usuario del MCP: para
encontrar las ya reasignadas, usa `user="JRODRIGUEZ"`.
