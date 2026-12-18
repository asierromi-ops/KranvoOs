# KranvoOs

KranvoOs es una distribución Linux para programar con Claude.

- Base: **Debian 13 (trixie)**, 64 bits.
- Escritorio **KDE Plasma** en español (idioma `es_ES`, hora de `Europe/Madrid`, teclado español).
- Instalador gráfico **Calamares**: la ISO arranca en modo Live (sin tocar tu disco) y desde ahí se puede instalar.
- Arranca en equipos con **UEFI** y con **BIOS**. Incluye firmware *non-free* para hardware real.
- Trae herramientas de desarrollo: `git`, `curl`, `build-essential`, `python3`, `pipx`, `nodejs`, `npm`, `docker.io`, `gh` y Firefox ESR.
- Claude Code y VS Code **no vienen dentro de la ISO**. Sus repositorios oficiales ya están configurados y el icono
  **"Configurar KranvoOs"** del escritorio los instala con un clic (necesita internet).

## Cómo se construye la ISO

No hace falta Linux en tu PC. La ISO la construye **GitHub Actions** (un ordenador de GitHub):

1. Cada vez que se suben cambios a la rama `main`, GitHub construye la ISO automáticamente (unos 30–60 minutos).
2. También puedes lanzarlo a mano: pestaña **Actions** → **Construir ISO** → botón **Run workflow**.
3. Cuando se crea una etiqueta de versión (por ejemplo `v0.1.0`), además se publica la ISO en **Releases**.

Archivos importantes:

| Archivo | Para qué sirve |
|---|---|
| `build.sh` | Descarga las claves de Claude Code y VS Code, configura live-build y construye la ISO. |
| `config/package-lists/kranvoos.list.chroot` | Lista de programas que lleva el sistema. |
| `config/package-lists/*.list.binary` | Paquetes del gestor de arranque que el instalador copia al disco sin internet. |
| `config/includes.chroot/` | Archivos que se copian tal cual al sistema (repositorios, icono, script). |
| `.github/workflows/build-iso.yml` | Las instrucciones que sigue GitHub Actions. |

## Cómo descargar la ISO

**Versión publicada (recomendado):** en la página del repositorio, a la derecha, pulsa **Releases** y descarga
el archivo `.iso`.

**Último build (sin versión):**

1. Abre la pestaña **Actions** del repositorio.
2. Pulsa en la ejecución más reciente con el círculo verde ✅.
3. Abajo, en **Artifacts**, pulsa **kranvoos-iso**. Se descarga un `.zip` (necesitas haber iniciado sesión en GitHub).
4. Descomprime el `.zip`: dentro está la ISO.

## Cómo probarla en VirtualBox (paso a paso)

1. Instala VirtualBox desde <https://www.virtualbox.org/> si no lo tienes.
2. Pulsa **Nueva** (New).
   - Nombre: `KranvoOs`
   - Imagen ISO: elige el archivo `.iso` que descargaste.
   - Tipo: **Linux**. Versión: **Debian (64-bit)**.
   - Marca **Omitir instalación desatendida** (Skip Unattended Installation).
3. Hardware:
   - Memoria (RAM): **4096 MB** como mínimo; **8192 MB** si tu PC tiene 16 GB o más.
   - Procesadores: **2** o más.
   - Marca **Habilitar EFI** (Enable EFI).
4. Disco duro: crea un disco virtual de **40 GB** (con 25 GB funciona, pero Docker y los proyectos ocupan).
5. Pulsa **Terminar** y luego **Iniciar**.

> Si ya habías creado la máquina sin EFI: **Configuración → Sistema → Placa base → Habilitar EFI**.

### Qué deberías ver

1. Un menú de arranque. Elige la primera opción (o espera unos segundos).
2. El **escritorio KDE en español**, sin pedir contraseña (usuario `user`).
3. En el escritorio, el icono **"Configurar KranvoOs"**. Si KDE pregunta si confías en él, pulsa **Ejecutar**.
4. El instalador: icono **"Install Debian"** en el escritorio, o búscalo en el menú de inicio escribiendo
   `instalar`. (De momento usa la marca de Debian; el logo propio llegará en otra fase.)

### Instalar en el disco virtual

1. Abre el instalador y sigue los pasos: idioma **Español**, zona **Europe/Madrid**, teclado **Español**.
2. En "Particiones" elige **Borrar disco** (es el disco virtual, no el de tu PC).
3. Crea tu usuario y contraseña. Al terminar, reinicia.
4. Antes de que vuelva a arrancar, quita la ISO: **Dispositivos → Unidades ópticas → Eliminar disco**.

### Instalar Claude Code y VS Code

1. Doble clic en **"Configurar KranvoOs"** del escritorio (o un clic para seleccionarlo y **Enter**). Se abre una terminal.
2. Si te pide contraseña, escribe la de tu usuario (en el modo Live no la pide).
3. Si no hay internet, lo dirá claramente: conéctate y pulsa **Enter** para reintentar.
4. Al terminar verás las versiones. Compruébalo en una terminal:

   ```
   claude --version
   code --version
   ```

5. Escribe `claude` para empezar. La primera vez te pedirá iniciar sesión con tu cuenta de Claude.

En el modo Live todo se borra al apagar; para conservarlo, instala KranvoOs en el disco.
Además, en modo Live lo que instalas se guarda en la RAM: con 4 GB puede quedarse corto para
Claude Code + VS Code (ocupan unos 1,7 GB). Usa 8 GB de RAM o ejecútalo en el sistema ya instalado.

## Próximas fases (todavía no incluidas)

Logo, fondos, tema y pantalla de arranque propios; IA local (Ollama); asistente de bienvenida; asistente Jarvis.
