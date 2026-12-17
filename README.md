# RHP - Entorno de trabajo

Repositorio raíz que agrupa todos los repositorios del proyecto RHP en un único directorio de trabajo.

Este repositorio **no contiene el código** de los proyectos: solo el maestro de repositorios y los scripts para clonarlos y mantenerlos actualizados. Cada repositorio se clona en su propio subdirectorio y está excluido mediante `.gitignore`, de modo que cada uno conserva su propio historial y remoto.

## Contenido

| Fichero | Descripción |
|---|---|
| [`repos.txt`](repos.txt) | Maestro de repositorios del proyecto (directorio + URL de GitHub en formato SSH). |
| [`sync-repos.sh`](sync-repos.sh) | Script de sincronización para Linux, macOS y WSL. |
| [`sync-repos.ps1`](sync-repos.ps1) | Script de sincronización para Windows (PowerShell). |
| [`launchpad/`](launchpad/) | Launchpad Fiori local con todas las aplicaciones `rhp-ui-*`; ver su [`README.md`](launchpad/README.md). |
| [`vidal-docs/`](vidal-docs/) | Documentación de las APIs de ViDAL Vademecum en PDF; ver [Documentación de ViDAL Vademecum](#documentación-de-vidal-vademecum). |
| [`AGENTS.md`](AGENTS.md) | Instrucciones para agentes de IA al trabajar en el workspace. |
| [`.mcp.json`](.mcp.json) | Servidores MCP del proyecto para agentes de IA: `sap-docs`, para consultar documentación de SAP (ABAP y UI5). |
| [`.gitignore`](.gitignore) | Excluye los repositorios clonados y el fichero `.env`. |

## Requisitos

| Herramienta | Para qué | Obligatoria |
|---|---|---|
| `git` | Clonar y sincronizar los repositorios. | Sí |
| Acceso a GitHub por SSH o por HTTPS | Autenticarse contra los repositorios privados; ver [Acceso a GitHub](#acceso-a-github). | Sí |
| Node.js 22.15 o superior | Arrancar el [`launchpad/`](launchpad/) y trabajar en las aplicaciones `rhp-ui-*`. | Para desarrollo UI |
| Poppler (`pdftotext`, `pdftoppm`) | Que los agentes de IA puedan leer los PDF de [`vidal-docs/`](vidal-docs/). | Para agentes |
| Bruno | Abrir la colección de peticiones de `bruno-vidal-api`. | Opcional |

### Acceso a GitHub

Necesitas acceso a los repositorios de la organización `RESULTO-CONSULTORIA-SL` en GitHub. Puedes
trabajar por **SSH** o por **HTTPS**; basta con uno de los dos:

- **SSH**: necesitas una clave SSH dada de alta en tu cuenta de GitHub (ver cómo generarla en las
  secciones de [Linux / WSL](#linux--wsl) y [Windows](#windows)). Comprueba el acceso con:

  ```bash
  ssh -T git@github.com
  ```

- **HTTPS**: no necesitas clave SSH. Git pide las credenciales la primera vez y las guarda con
  su gestor de credenciales: Git for Windows incluye Git Credential Manager, que abre el login de
  GitHub en el navegador; en Linux puedes usar `gh auth login` de la
  [CLI de GitHub](https://cli.github.com/) o un token personal.

Los scripts de sincronización clonan los repositorios que falten con el mismo protocolo con el
que clonaste este workspace (ver [Protocolo de clonado](#protocolo-de-clonado)), y los que ya
existen se actualizan con su propio remoto. Por eso SSH solo hace falta si este workspace o algún
repositorio se ha clonado por SSH.

### Linux / WSL

Con Debian o Ubuntu (también dentro de WSL):

```bash
sudo apt-get update
sudo apt-get install git poppler-utils
```

Para Node.js, instala la versión LTS con [nvm](https://github.com/nvm-sh/nvm) (las versiones de
`apt` suelen ser antiguas):

```bash
nvm install --lts
```

Bruno se instala con `snap` o con el paquete `.deb` de [usebruno.com](https://www.usebruno.com/downloads):

```bash
sudo snap install bruno
```

Si trabajas por SSH y no tienes clave, genérala y añade la pública (`~/.ssh/id_ed25519.pub`) a
tu cuenta de GitHub:

```bash
ssh-keygen -t ed25519 -C "tu-email@resultoconsultoria.com"
```

### Windows

Desde PowerShell, con `winget`:

```powershell
winget install --id Git.Git -e
winget install --id OpenJS.NodeJS.LTS -e
winget install --id oschwartz10612.Poppler -e
winget install --id Bruno.Bruno -e
```

Abre una terminal nueva tras instalarlos para que se actualice el `PATH`, y comprueba que
`git --version`, `node --version` y `pdftotext -v` responden.

Si trabajas por SSH y no tienes clave, genérala desde PowerShell y añade la pública
(`%USERPROFILE%\.ssh\id_ed25519.pub`) a tu cuenta de GitHub:

```powershell
ssh-keygen -t ed25519 -C "tu-email@resultoconsultoria.com"
```

## Puesta en marcha

1. Clona este repositorio, por SSH o por HTTPS.
2. Ejecuta el script de sincronización para clonar todos los repositorios del proyecto.

**Linux / macOS / WSL**

```bash
./sync-repos.sh
```

**Windows (PowerShell)**

```powershell
.\sync-repos.ps1
```

Si PowerShell bloquea la ejecución de scripts:

```powershell
powershell -ExecutionPolicy Bypass -File .\sync-repos.ps1
```

## Qué hacen los scripts

Para cada repositorio listado en `repos.txt`:

- **Si no existe**, lo clona en un directorio con su nombre.
- **Si ya existe**, lo actualiza con `git pull --ff-only`. Nunca crea merges ni sobrescribe trabajo local.
- **Si tiene cambios sin commitear**, lo salta y lo indica en el resumen.
- **Si no está en el `.gitignore`**, lo añade.

Durante la ejecución solo se muestran los repositorios en los que pasa algo (clonado, actualizado, saltado o con error); los que ya estaban al día no generan salida. Al terminar muestra un resumen con el recuento de clonados, actualizados, al día, saltados y fallidos, seguido del detalle de cada uno. Para los actualizados indica la rama, el rango de commits y cuántos ha traído:

```
Clonados: 0  Actualizados: 1  Al día: 36  Saltados: 0  Fallidos: 0
  actualizado: rhp-abap-core (main): 75094e3..b76313c, 1 commit(s)
```

Si algún repositorio falla, el script devuelve un código de error.

Para clonar solo los repositorios que falten, sin actualizar los existentes:

```bash
./sync-repos.sh --clone-only
```

```powershell
.\sync-repos.ps1 -CloneOnly
```

### Protocolo de clonado

Las URL de `repos.txt` están en formato SSH, pero los scripts clonan los repositorios que falten
con el mismo protocolo que el remoto `origin` de este workspace: si lo clonaste por HTTPS,
convierten cada `git@github.com:<ruta>` en `https://github.com/<ruta>`. Para forzar un protocolo:

```bash
./sync-repos.sh --https
./sync-repos.sh --ssh
```

```powershell
.\sync-repos.ps1 -Https
.\sync-repos.ps1 -Ssh
```

El protocolo solo afecta al clonado: los repositorios ya clonados se actualizan con su propio
remoto. Para cambiar el de uno ya clonado, usa `git -C <repositorio> remote set-url origin <url>`.

## Maestro de repositorios

`repos.txt` es la fuente de verdad de los repositorios del proyecto. Cada línea tiene el formato:

```
<directorio> <url-ssh>
```

Las URL se escriben siempre en formato SSH (`git@github.com:<organización>/<repositorio>.git`); los
scripts las convierten a HTTPS cuando hace falta.

Las líneas vacías y las que empiezan por `#` se ignoran, por lo que se pueden usar para agrupar y comentar.

Los repositorios están agrupados en:

- **Documentación** — `rhp-docs-*`
- **Backend ABAP** — `rhp-abap-*`
- **Aplicaciones UI** — `rhp-ui-*`

### Añadir un repositorio

1. Añade una línea a `repos.txt` en el grupo que corresponda:

   ```
   rhp-ui-nuevo                     git@github.com:RESULTO-CONSULTORIA-SL/rhp-ui-nuevo.git
   ```

2. Ejecuta el script de sincronización. Clonará el repositorio y lo añadirá al `.gitignore`.
3. Haz commit de `repos.txt` y `.gitignore`.

### Quitar un repositorio

1. Elimina su línea de `repos.txt` y su entrada del `.gitignore`.
2. Borra el directorio local si ya no lo necesitas.
3. Haz commit de los cambios.

## Documentación de ViDAL Vademecum

[`vidal-docs/`](vidal-docs/) recoge la documentación de los servicios web y APIs de ViDAL
Vademecum que usa RHP. **No es un repositorio independiente**: se versiona directamente en este
repositorio raíz y no figura en `repos.txt`.

| Fichero | Idioma y versión | Contenido |
|---|---|---|
| [`VIDALIntegrated-RESTIntegrationGuide.pdf`](vidal-docs/VIDALIntegrated-RESTIntegrationGuide.pdf) | Español, 18/06/2025 | **Guía de referencia.** Guía de integración de los servicios web REST de ViDAL Vademecum Integrated: conceptos (VMP, producto, presentación, UCD), búsqueda de medicamentos, documentación e información estructurada, codificación de patologías y alergias, Módulo de Apoyo a la Decisión (alertas XML/HTML), alternativas por VMP y ATC, WADL/XSD y anexos de actualización incremental y carga del catálogo hospitalario. |
| [`VIDAL Integrated - REST Integration Guide.pdf`](<vidal-docs/VIDAL Integrated - REST Integration Guide.pdf>) | Inglés, 03/06/2024 | Versión original e internacional de la guía anterior, con el mismo contenido salvo los recursos y anexos. |
| [`Vidal_Vademecum_WebServices_documentacion_ws_custom.pdf`](vidal-docs/Vidal_Vademecum_WebServices_documentacion_ws_custom.pdf) | Español, 21/11/2022 | Datos locales de España de precios, financiación y prescripción: modelo de datos de las tablas `efects`, `financing_data` y `prices`, y los servicios web para consultarlas y obtener actualizaciones incrementales (`getTableData_new`, `SearchUpdatesTable`, `getLastDataByDate` y sus variantes `*All`). |
| [`Vidal_Vademecum_WebServices_documentacion_es.pdf`](vidal-docs/Vidal_Vademecum_WebServices_documentacion_es.pdf) | Español, 06/11/2023 | Extracciones XML/JSON/CSV de la base de conocimiento completa de ViDAL Vademecum por país: modelo de datos y descripción de todas sus tablas, y los mismos servicios web que la guía anterior. |

Los servicios web de las dos guías `Vidal_Vademecum_WebServices_*` se sirven desde subdominios
distintos, y el parámetro `c` debe ir con el suyo: `wsdata.vademecum.es` con `c=es` para la base
de conocimiento, y `wsvademecum.vademecum.es` con `c=ws_custom` para los datos locales de precios,
financiación y prescripción.

La colección de Bruno para probar estas APIs está en el repositorio `bruno-vidal-api`.

## Configuración local

El fichero `.env` es para configuración local y secretos. Está en el `.gitignore` y **no debe subirse nunca** al repositorio.
