<!-- follows docs/GETTING_STARTED.md sha256:unknown behind -->
# Primeros pasos con FactorIA

[English](../../GETTING_STARTED.md) | **Español**

> La versión en inglés es la referencia: si esta traducción difiere de ella, prevalece la versión en inglés.

> **Esta traducción va por detrás del texto inglés** ([GETTING_STARTED.md](../../GETTING_STARTED.md)): no recoge
> los cambios posteriores a su última revisión. Lo que falta aquí: cómo comprobar a mano una descarga (`SHA256SUMS`, su firma Ed25519 con la clave de
> publicación y `gh attestation verify`: sección "Check your download"), los roles `artist` y `audio` y `factoria ai review` (los
> críticos de arte y los revisores de juego), `factoria setup launcher` (la app que abre el editor), el aviso de
> **Restart** del editor y el reinicio de `factoria mcp` cuando el motor se actualiza en disco, que las
> descargas de Windows aún no están firmadas (el flujo de publicación no tiene certificado de Windows; lo de macOS ya está
> en este texto), NDK r27 o posterior para Android y los presets
> `linux-sniper`, `web-debug` y `web-release`. Lee el texto inglés para esos puntos; esta traducción no se ha puesto al
> día.

> AI agents: read [AI_GUIDE.md](../../AI_GUIDE.md) first, the complete English guide for building a game (also available as `factoria docs read ai-guide`).

FactorIA es un motor de juegos 2D y 3D en C++20 pensado para que una IA cree juegos sin depender de un editor gráfico. Las escenas son JSON, la lógica va en JavaScript y cada capacidad del motor es un comando que la IA puede invocar. Esta guía explica cómo instalar el motor (descargarlo o compilarlo), crear un juego y conectar una IA.

> **Estado del proyecto.** Está en desarrollo temprano. En Linux funciona el flujo completo: crear un proyecto, validarlo, probarlo, simularlo sin ventana con capturas, exportarlo y conectar una IA por MCP. La CI compila y prueba el motor en Windows (MSVC) y macOS (Metal, editor incluido), y ejecuta la app de iOS en el simulador de iOS y un APK de Android exportado en un emulador x86_64 en cada push; las builds móviles aún no se han ejecutado en un dispositivo real (ver `docs/MOBILE.md`). La sección 8 resume lo que funciona y lo que falta.

## 1. Requisitos e instalación

### Descarga (sin compilar nada)

Descarga una sola vez el paquete de tu sistema de escritorio; el editor lo mantiene al día (ver
[Actualizaciones](#actualizaciones)). Estos enlaces siempre dan la última versión; la
[página de Releases](https://github.com/OxtailGames/FactorIA/releases) tiene todas.

| Sistema | Descarga | Qué es |
|---|---|---|
| Windows | [FactorIA-windows-x64-setup.exe](https://github.com/OxtailGames/FactorIA/releases/latest/download/FactorIA-windows-x64-setup.exe) | Instalador: solo para tu usuario (sin contraseña de administrador), añade una entrada al menú Inicio y pone `factoria` en el PATH. |
| Windows | [FactorIA-windows-x64.zip](https://github.com/OxtailGames/FactorIA/releases/latest/download/FactorIA-windows-x64.zip) | Los mismos archivos para descomprimir donde quieras. |
| macOS | [FactorIA-macos-universal.tar.gz](https://github.com/OxtailGames/FactorIA/releases/latest/download/FactorIA-macos-universal.tar.gz) | Macs con Apple Silicon e Intel. |
| Linux | [FactorIA-linux-x64.tar.gz](https://github.com/OxtailGames/FactorIA/releases/latest/download/FactorIA-linux-x64.tar.gz) | Los archivos para descomprimir donde quieras. |
| Linux | [FactorIA-linux-x64.AppImage](https://github.com/OxtailGames/FactorIA/releases/latest/download/FactorIA-linux-x64.AppImage) | Los mismos archivos en un único ejecutable. |

El paquete contiene una carpeta, `FactorIA`, con `factoria` (CLI, editor, servidor MCP e IA), `factoria_player` (el
runtime que `factoria export` copia en tu juego), `mobile/` (el runtime de Android ya compilado en todos los paquetes,
las librerías de iOS en el de macOS; ver el punto 5), `web/` (el runtime web), `sokol-shdc` (el compilador de shaders de
los materiales propios, [SHADERS.md](../../SHADERS.md)), `LICENSE` y `THIRD_PARTY_NOTICES.txt` (FactorIA tiene licencia
MIT; tus juegos son tuyos, ver el README, "Licencia") y, en Windows, `FactorIA-Editor.exe`. La documentación, las plantillas
y los esquemas van dentro de `factoria`, y en Windows también el runtime de C++, así que un PC recién formateado no
necesita nada más.

1. Instálalo:
   - **Instalador de Windows:** ejecuta `FactorIA-windows-x64-setup.exe`. Instala en
     `%LOCALAPPDATA%\Programs\FactorIA` (una carpeta en la que puedes escribir, como necesita el actualizador), añade
     **FactorIA Editor** al menú Inicio y añade la carpeta al PATH de tu usuario. Se desinstala desde
     Configuración > Aplicaciones.
   - **Zip o tar.gz:** descomprime el paquete en la carpeta que quieras, por ejemplo `C:\FactorIA` o `~/FactorIA`.
   - **AppImage:** `chmod +x FactorIA-linux-x64.AppImage`. Funciona donde funciona el tar.gz.
2. Abre el editor:
   - **Windows:** menú Inicio > **FactorIA Editor** (instalador), o doble clic en `FactorIA-Editor.exe`. Windows
     SmartScreen puede mostrar "Windows protegió su PC": siempre lo hace con una versión sin firmar, y con una firmada
     hasta que la han descargado suficientes personas. Pulsa **Más información** y después **Ejecutar de todas formas**.
   - **macOS:** abre Terminal en la carpeta y ejecuta `./factoria editor`. Las versiones posteriores a la 0.1.3 están
     firmadas y notarizadas por Apple y se abren sin avisos (la primera ejecución necesita internet: Gatekeeper consulta
     la notarización). La 0.1.3 y anteriores no están notarizadas: el navegador pone la descarga en cuarentena
     (descomprimirla en Finder o con `tar` la mantiene), así que Gatekeeper frena cada uno de sus programas la primera
     vez. Lo más rápido: quita la cuarentena de toda la carpeta
     una vez, antes de abrirla: `xattr -dr com.apple.quarantine ~/FactorIA`. O permite solo `factoria`: cuando macOS
     diga que no pudo verificarlo, pulsa **Hecho**, abre Ajustes del Sistema > Privacidad y seguridad, pulsa **Abrir
     igualmente** junto al mensaje sobre `factoria`, vuelve a ejecutarlo y confirma **Abrir igualmente** (macOS 14 y
     anteriores: clic derecho en `factoria` en Finder > **Abrir**). Los juegos que exporta `factoria` se abren después
     sin preguntar; `factoria_player` necesitaría el mismo permiso, pero nunca lo ejecutas directamente.
   - **Linux:** ejecuta `./factoria editor` en la carpeta. Necesita X11 y OpenGL, que las distribuciones de escritorio
     ya incluyen, y glibc 2.31 o posterior: Ubuntu 20.04 y posteriores, Debian 11 y posteriores, Fedora, Arch... y el Steam
     Linux Runtime «sniper» (los programas se compilan en él, así que los juegos que exportes también funcionan en Steam,
     incluida la Steam Deck). El asistente de IA y la generación de assets con IA necesitan además el programa `curl`,
     que la mayoría de distribuciones instala.
   - **AppImage de Linux:** ejecuta `./FactorIA-linux-x64.AppImage`. Sin argumentos abre el editor; con argumentos es
     el comando `factoria` (`./FactorIA-linux-x64.AppImage new mi-juego`; `editor mi-juego` abre ese proyecto). Si no
     puede montarse sola (sin FUSE), ejecútala como `./FactorIA-linux-x64.AppImage --appimage-extract-and-run`. No se
     actualiza sola: descarga la nueva.
3. El asistente de IA necesita Claude Code (o Codex) instalado y con la sesión iniciada, o una clave de API: ver la
   [sección 6](#6-conectar-una-ia). Dentro del editor no hace falta nada más, porque el propio editor sirve las
   herramientas MCP.
4. Para usar Claude Code desde un terminal fuera del editor, pon `factoria` en el PATH. El `.mcp.json` que escribe
   `factoria new` arranca el comando `factoria` sin ruta, así que el terminal tiene que encontrarlo. El instalador de
   Windows ya lo hace. Si no, añade la carpeta y después abre un terminal nuevo:
   - Windows (PowerShell):
     `[Environment]::SetEnvironmentVariable('Path', [Environment]::GetEnvironmentVariable('Path', 'User') + ';C:\FactorIA', 'User')`
   - macOS (zsh) o Linux (bash): `echo 'export PATH="$HOME/FactorIA:$PATH"' >> ~/.zshrc` (Linux: `~/.bashrc`)
   - AppImage: un enlace llamado `factoria` es el propio comando:
     `ln -s ~/Descargas/FactorIA-linux-x64.AppImage ~/.local/bin/factoria`
5. La exportación (`factoria export`) funciona desde la descarga para escritorio y móvil. Android necesita el JDK 17 y el
   SDK de Android (sin NDK ni CMake): la carpeta `mobile/` junto a `factoria` trae el runtime de Android del motor, y el
   proyecto Gradle exportado solo lo empaqueta. iOS (en un Mac, con Xcode y CMake) usa igual las librerías de iOS del
   paquete de macOS. No hace falta el código fuente del motor ([EXPORTING.md](../../exporting/EXPORTING_MOBILE.md#mobile-exports-prebuilt-or-source)
   y [MOBILE.md](../../MOBILE.md), en inglés). Compila desde el código fuente si quieres cambiar el motor.

#### Actualizaciones

Al abrirse, el editor pregunta a GitHub si hay una versión más nueva. Si la hay, una ventana muestra las notas de
cada versión posterior a la tuya, y el editor espera a que respondas:

- **Update** descarga el paquete de tu sistema, reemplaza los archivos de la carpeta FactorIA y vuelve a abrir el
  editor con el proyecto que tenías abierto (si la escena tiene cambios sin guardar, primero pregunta). Los archivos
  reemplazados quedan como `<nombre>.old` hasta el siguiente arranque, que los borra.
- **Not now** mantiene tu versión. El editor vuelve a preguntar la próxima vez que se abra.

**Qué comprueba Update antes de tocar un archivo.** Todas las direcciones (el paquete, `SHA256SUMS`, `SHA256SUMS.sig` y `RELEASE_VERSION`) deben
ser `https` en una carpeta de releases de `github.com/OxtailGames/FactorIA` (tras las redirecciones, `github.com`,
`objects.githubusercontent.com` o `release-assets.githubusercontent.com`); `SHA256SUMS` debe llevar la firma válida
de una clave de publicación de FactorIA; `RELEASE_VERSION` (su hash va en esa lista) debe nombrar la versión que se instala y ser
más nueva que la que corre; el paquete debe tener el tamaño que lista GitHub y el SHA-256 que da la lista firmada
para su nombre; y en macOS cada programa del paquete (ejecutables, bibliotecas dinámicas y bundles; las bibliotecas estáticas
del player de iOS no van firmadas y se omiten) debe pasar `codesign --verify --strict` con el mismo Team ID que el
factoria en marcha. Si algo falla, la actualización se detiene, borra lo descargado y no cambia nada; la ventana dice qué
comprobación, qué archivo, qué se esperaba y qué llegó, con un enlace a la página de Releases. Una versión sin la lista firmada
no se instala nunca: las anteriores a 0.40.0 no la tienen, y una más nueva sin ella está incompleta o la alteraron. Las firmas Authenticode de Windows aún no se
comprueban. El menú Help > **Check for Updates When the Editor Opens** (activado por defecto) apaga la búsqueda al abrir;
**Check for Updates...** busca cuando lo pides.

Sin conexión, o si GitHub no responde, el editor se abre como siempre y la consola dice por qué. La carpeta FactorIA
tiene que ser una en la que puedas escribir (no `C:\Program Files`). Para volver a una versión anterior, descárgala de
la página de Releases. Las builds compiladas desde el código fuente nunca se actualizan: haz pull y vuelve a compilar.

- Una copia hecha por el instalador de Windows se actualiza como una descomprimida, en su propia carpeta. El
  desinstalador sigue funcionando (la actualización solo reemplaza los archivos del paquete), pero Configuración >
  Aplicaciones sigue mostrando la versión que instalaste. Ejecutar un instalador más nuevo encima también funciona.
- El AppImage de Linux nunca busca actualizaciones: sus archivos son un montaje de solo lectura que no se puede
  reemplazar. Descarga el AppImage nuevo.
- En macOS el paquete es `FactorIA-macos-universal.tar.gz` (Apple Silicon e Intel). La página de Releases también tiene
  el mismo archivo como `FactorIA-macos-arm64.tar.gz`, el nombre que buscan los editores hasta la 0.1.2, para que
  puedan seguir actualizándose.

### Compilar desde el código fuente

Necesitas CMake 3.24 o superior y un compilador de C++20. En Linux y macOS los presets usan Ninja. Las librerías de terceros vienen incluidas en `external/`, así que no hay que descargar dependencias aparte, salvo los SDK de cada plataforma.

### Linux (Debian o Ubuntu)

```bash
./scripts/bootstrap-linux.sh      # instala compilador, CMake, Ninja y las librerías necesarias (se puede repetir)
./scripts/build.sh debug --test   # configura, compila y ejecuta los tests
```

El script funciona solo en sistemas con `apt` (Debian y Ubuntu) y usa `sudo` si no eres root. En otras distribuciones se detiene e imprime los paquetes equivalentes para Fedora y Arch; instala esos mismos componentes con tu gestor de paquetes y después ejecuta `./scripts/build.sh debug --test`.

### macOS

```bash
./scripts/bootstrap-macos.sh
./scripts/build.sh debug --test
```

Necesitas las herramientas de línea de comandos de Xcode (`xcode-select --install`). Para iOS hace falta Xcode completo.

### Windows

1. Instala Visual Studio 2022 con la carga de trabajo «Desarrollo para escritorio con C++» (en inglés, *Desktop development with C++*). Community sirve, y también las Build Tools. CMake viene incluido: el script lo encuentra aunque no esté en tu PATH.
   Clona el repositorio en una carpeta corta, como `C:\src\FactorIA`: Windows se detiene en 259 caracteres por ruta, y el script avisa cuando la carpeta es demasiado profunda para que quepa una compilación.
2. Desde la raíz del repositorio, en PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\build.ps1 -Test
```

Para compilar con Ninja (`windows-ninja-debug`), instala Ninja y ejecuta el script desde «Developer PowerShell for VS 2022», que pone `cl.exe` en el PATH:

```powershell
winget install Ninja-build.Ninja
powershell -ExecutionPolicy Bypass -File .\scripts\build.ps1 -Preset windows-ninja-debug -Test
```

### iOS y Android

```bash
./scripts/build-ios.sh --simulator    # iOS Simulator; requiere Xcode completo
./scripts/build-android.sh            # Android arm64; requiere el NDK r26 o superior y ANDROID_NDK_HOME
```

### Presets

Cada compilación va a `build/<preset>/`. Para ver los presets que funcionan en tu equipo, ejecuta `cmake --list-presets`.

| Preset | Sistema | Uso |
|---|---|---|
| `linux-debug`, `linux-release` | Linux | Desarrollo y publicación |
| `macos-debug`, `macos-release` | macOS | Desarrollo y publicación |
| `windows-debug`, `windows-release` | Windows (Visual Studio 2022) | Desarrollo y publicación |
| `windows-ninja-debug` | Windows (Ninja con `cl`) | Desde Developer PowerShell |
| `ios`, `ios-simulator` | macOS con Xcode | Dispositivo y simulador |
| `android-arm64`, `android-x86_64` | Cualquier equipo con el NDK | Dispositivo y emulador |

Para compilar sin los scripts:

```bash
cmake --preset linux-debug
cmake --build --preset linux-debug
ctest --preset linux-debug
```

Si el equipo se queda sin memoria, limita los procesos: `cmake --build --preset linux-debug -- -j 2`.

### Problemas frecuentes

- **`Could not use disabled preset`**: el preset es de otro sistema operativo. Usa `cmake --list-presets`.
- **`Does not match the generator used previously: Ninja`**: borra `build/<preset>` y vuelve a configurar.
- **CMake demasiado antiguo**: instala CMake 3.24 o superior desde cmake.org.
- **`Could NOT find X11` u `OpenGL` (Linux)**: ejecuta `./scripts/bootstrap-linux.sh`.
- **Los tests headless fallan sin pantalla (Linux)**: ejecútalos con un servidor virtual: `xvfb-run -a -s "-screen 0 1280x720x24" ctest --preset linux-debug`.
- **`cl.exe not found`**: usa «Developer PowerShell for VS 2022».
- **`running scripts is disabled on this system`**: ejecuta el script con `-ExecutionPolicy Bypass`.

Más detalles en `docs/design/BUILDING.md`.

## 2. Crear tu primer juego

Con la CLI `factoria` crearás un proyecto a partir de una plantilla:

```bash
factoria new mi-juego --template 2d-platformer
cd mi-juego
```

Plantillas disponibles:

- `2d-empty`: una escena 2D vacía, solo con una cámara. Para empezar desde cero.
- `2d-platformer`: plataformas con física, monedas, marcador y una cámara que sigue al jugador.
- `3d-empty`: una escena 3D vacía, solo con una cámara en perspectiva.
- `3d-racing`: un juego de carreras: un circuito corto, tu coche contra tres rivales, semáforo de salida, vueltas que no se pueden atajar, tiempos por vuelta y récord guardado, con teclado, mando y pantalla táctil (su README dice dónde está cada cosa).
- `retro-2d`: un proyecto 2D con aspecto de consola: imagen de 320x240 en píxeles enteros, paleta de 16 colores y sprites de pixel art; una pantalla CRT está a una línea.
- `retro-3d`: un proyecto 3D con el aspecto de las primeras consolas 3D: imagen de 320x240, vértices ajustados a la cuadrícula, texturas afines, filtro nearest, color de 15 bits y niebla lineal.
- `diorama`: una escena 3D vista desde arriba en ángulo con lente estrecha, desenfoque tilt-shift, un sol con sombras que se mueve a lo largo del día y sprites 2D de pie en ella como billboards que proyectan sombra (su README explica cada pieza).

`factoria templates` muestra las plantillas disponibles con su descripción.

El proyecto contiene:

- `factoria.json`: ajustes de pantalla, física y controles.
- `scenes/`: niveles en JSON.
- `scripts/`: comportamientos en JavaScript.
- `tools/`: herramientas de proyecto que la IA puede invocar.
- `tests/`: pruebas headless.
- `types/factoria.d.ts`: tipos de la API de scripts, generados por el motor.
- `AGENTS.md`: guía corta para la IA.
- `ENGINE_FEEDBACK.json`: lo que le faltó al motor (sección 7).
- `.mcp.json`: conexión con Claude Code.
- `jsconfig.json`: comprobación de tipos para el JavaScript.

## 3. Ejecutar el juego

```bash
factoria run
```

Se abre una ventana con el juego. Los controles están definidos en `factoria.json`, dentro de `input.actions`:

- `2d-empty`: todavía no se mueve nada; las acciones `move_left/right/up/down` (A, D, W, S o las flechas) y `action` ya están definidas.
- `2d-platformer`: A y D o las flechas para moverte; Espacio, W o la flecha arriba para saltar.
- `3d-racing`: W o la flecha arriba para acelerar, S o abajo para frenar y dar marcha atrás, A y D o las flechas para girar, Espacio para el freno de mano, R para volver a la pista, Esc para pausar.
- `3d-empty`: todavía no se mueve nada; las acciones para W/S, A/D, E/Espacio y Q/LeftShift (`move_forward`, `move_back`, `move_left`, `move_right`, `move_up`, `move_down`) ya están definidas.

## 4. Modo sin ventana y capturas

Sin ventana, el juego avanza sin abrir ninguna ventana. Solo dibuja las capturas que pides y el último fotograma, así que es rápido. El resultado es determinista: con la misma semilla y las mismas entradas se obtienen los mismos fotogramas.

```bash
factoria run --headless --frames 120 --screenshot-at 119
```

- Simula 120 fotogramas, es decir, 2 segundos de juego a 60 por segundo.
- Guarda una captura en `.factoria/screenshots/`, por defecto `frame_119.png`. Ábrela y comprueba que muestra lo que esperabas.
- Los fotogramas empiezan en 0 y la captura del fotograma N se toma después de simularlo. Por eso, con 120 fotogramas, la captura es la 119.
- `--state-out out.json` guarda el estado del mundo en JSON: entidades, componentes, registros y errores.
- `--record-audio out.wav` guarda el sonido mezclado, para comprobar que el juego suena.
- `--input replay.json` aplica una secuencia de pulsaciones fotograma a fotograma (acciones, teclas, ratón, mando y toques), por ejemplo `{"frames": {"0": {"press": ["jump"]}, "30": {"release": ["jump"]}}}`.
- Para una sola captura, `factoria screenshot --frames 120 --out shot.png` simula los fotogramas indicados y guarda la imagen.
- `--json` imprime el informe en JSON, con las rutas de las capturas.

## 5. Validación y tests

```bash
factoria validate    # comprueba el proyecto: JSON, escenas, recursos, controles y scripts
factoria test        # ejecuta tests/*.test.js sin ventana
```

`factoria validate --fix-types` regenera `types/factoria.d.ts` a partir de la API del motor.

Un test tiene este aspecto (supone una escena con una entidad `player` que se mueve con `move_right`):

```js
import { test, expect, game } from "factoria:test";

test("player moves right while move_right is held", () => {
  game.load("scenes/main.scene.json");
  const player = game.find("player");
  const x0 = player.position.x;
  game.press("move_right");
  game.step(30); // 0.5 s at 60 Hz
  game.release("move_right");
  expect(player.position.x).toBeGreaterThan(x0 + 100);
});
```

Cada archivo de test se ejecuta en un motor nuevo y con la semilla del proyecto, así que los resultados son reproducibles.

## 6. Conectar una IA

Hay dos formas de trabajar con una IA dentro de FactorIA. Puedes combinarlas.

| | Suscripción con la CLI oficial | Clave de API |
|---|---|---|
| Qué usas | Claude Code (Claude) o Codex (ChatGPT) | La IA integrada de `factoria ai` (Anthropic u otros proveedores) |
| Quién ejecuta el bucle del agente | La propia CLI | FactorIA |
| Qué pagas | Tu plan actual de Claude o ChatGPT | Tokens, al proveedor |
| Dónde están las credenciales | En la CLI, con tu inicio de sesión | En una variable de entorno o en `~/.factoria/ai.json` |

FactorIA nunca lee, guarda ni reenvía las credenciales de tu suscripción. Solo arranca la CLI oficial que tú instalas y le conecta su servidor MCP.

### Opción A: Claude Code o Codex con tu suscripción (MCP)

**Claude Code**

1. Instala la CLI e inicia sesión una vez:

```bash
npm i -g @anthropic-ai/claude-code
claude
```

2. `factoria new` crea en el proyecto un archivo `.mcp.json` con esta configuración:

```json
{ "mcpServers": { "factoria": { "command": "factoria", "args": ["mcp", "--project", "."] } } }
```

Si tu proyecto no tiene `.mcp.json`, el mismo servidor se añade con:

```bash
claude mcp add factoria -- factoria mcp --project .
```

3. Abre `claude` dentro de la carpeta del juego. La primera vez, es posible que te pida aprobar el servidor `factoria`.
4. Pide el trabajo en lenguaje natural, por ejemplo: "Lee AGENTS.md y añade un enemigo que persiga al jugador."

**Codex**

1. Instala la CLI e inicia sesión con tu cuenta de ChatGPT:

```bash
npm i -g @openai/codex
codex login
```

2. Añade el servidor a `~/.codex/config.toml`:

```toml
[mcp_servers.factoria]
command = "factoria"
args = ["mcp", "--project", "/ruta/a/mi-juego"]
```

El servidor MCP expone cada comando como herramienta, la documentación como recursos `factoria://docs/...` y las capturas de pantalla como imágenes. Incluye también los prompts `make-game`, `add-feature`, `fix-bug` y `report-engine-gap`, que guían a la IA paso a paso. Normalmente el cliente lo arranca por ti. Para depurarlo, puedes arrancarlo a mano con `factoria mcp --project mi-juego`.

### Opción B: IA integrada con clave de API

`factoria ai doctor` y `factoria ai providers` no necesitan clave: muestran qué proveedores están listos en tu equipo.

1. Guarda tu clave en una variable de entorno. Nunca la pongas dentro de un proyecto:

```bash
export ANTHROPIC_API_KEY=sk-ant-...
```

Si tienes instalada la CLI `ant` y has iniciado sesión con `ant auth login`, FactorIA también puede usarla.

2. Opcional: crea `~/.factoria/ai.json` para fijar los límites de cada ejecución. En Windows, la ruta es `%APPDATA%\factoria\ai.json`:

```json
{
  "limits": { "maxTurns": 40, "maxCostUsd": 5 }
}
```

Sin este archivo se usan los valores por defecto de Anthropic.

3. Comprueba qué está disponible. El comando muestra las CLI y las claves que encuentra, sin imprimir ninguna clave:

```bash
factoria ai doctor
```

4. Pide una tarea:

```bash
factoria ai run "Añade un marcador de monedas en pantalla"
```

Cada tarea usa un rol. En `~/.factoria/ai.json` puedes asignar un proveedor y un modelo a cada uno (en el editor: el
botón **Roles...** del panel de IA). Tus peticiones van al orquestador, que reparte el trabajo a los otros dos por sí solo:

| Rol (clave en el archivo) | Para qué sirve | Valor por defecto (Anthropic) |
|---|---|---|
| Orquestador (`orchestrator`) | Planifica, revisa y delega | `claude-opus-5-5`, esfuerzo `xhigh` |
| Trabajador (`worker`) | Implementa funciones y arreglos | `claude-sonnet-5-5`, esfuerzo `medium` |
| Rápido (`fast`) | Cambios mecánicos y pequeños | `claude-haiku-5-5`, esfuerzo `max` |

`factoria ai run` usa el rol orquestador, salvo que indiques otro con `--role orchestrator|worker|fast`. También puedes elegir proveedor y modelo con `--provider` y `--model`, y limitar la ejecución con `--max-turns` y `--max-cost` (en dólares).

Los límites `maxTurns` (número de pasos) y `maxCostUsd` (coste máximo en dólares) detienen una ejecución cuando se alcanzan. Las cifras de coste son estimaciones: manda la factura del proveedor.

FactorIA solo lee claves de variables de entorno o de `~/.factoria/ai.json`. Si encuentra algo que parece una clave dentro de un proyecto, avisa. Para usar un modelo local, como Ollama o LM Studio, configura un proveedor compatible con OpenAI (ver `docs/AI_PROVIDERS.md`). Así el contenido no sale de tu equipo.

## 7. ENGINE_FEEDBACK.json en palabras sencillas

Cada juego tiene un archivo `ENGINE_FEEDBACK.json` en su raíz. En él, la IA anota lo que le faltó al motor (una función, un comando o un dato de la documentación) y cómo lo resolvió.

- **Para qué sirve.** El equipo de FactorIA junta estos archivos de muchos juegos. Lo que aparece una y otra vez sube en la lista de lo que hay que construir. Así el motor mejora con el uso real.
- **Qué hace la IA.** En cuanto le falta algo, llama a la herramienta `feedback_report` (MCP). Sin MCP, usa `factoria feedback add` o edita el archivo a mano. Si el mismo hueco aparece otra vez, no se duplica la entrada: se suma un caso.
- **Qué tienes que hacer tú.** Nada. Puedes leerlo cuando quieras. Es texto normal y puedes editarlo o borrar entradas.
- **Privacidad.** El archivo no se envía a ningún sitio por sí solo. Cuando usas la IA integrada con una API, los títulos de estas entradas forman parte de lo que se envía al proveedor (ver `docs/AI_PROVIDERS.md`).

Ejemplo de entrada:

```json
{
  "category": "input",
  "severity": "minor",
  "title": "No adaptive triggers",
  "missing": "The game wants the DualSense triggers to resist when the bow is drawn, but scripts have no trigger-effect API.",
  "workaround": "none: feature dropped. The draw is shown with a camera zoom only.",
  "workaroundFiles": [],
  "suggestion": "Add input.gamepad(i).setTriggerResistance(side, start, strength) that stiffens one trigger.",
  "effort": "small"
}
```

Qué significa cada campo:

- `category`: el área del motor afectada, por ejemplo `physics`, `audio` o `scene`.
- `severity`: `blocker` (no se pudo construir), `major` (una solución grande o frágil), `minor` (una solución pequeña) o `nice-to-have` (sería más cómodo).
- `title`: un nombre corto del hueco. Usa siempre las mismas palabras para el mismo hueco.
- `missing`: qué faltaba.
- `workaround`: cómo se resolvió y en qué archivos.
- `suggestion`: qué debería hacer el motor.

Las claves y los valores fijos (`category`, `severity`) van en inglés, como en el ejemplo. El texto libre puede escribirse en el idioma que quieras. `factoria validate` falla si el archivo falta o no cumple el esquema `schemas/engine-feedback.schema.json`.

## 8. Qué funciona y qué falta

| Parte | Estado |
|---|---|
| Compilación en Linux (`./scripts/build.sh`) | Probada |
| Compilación en Windows, macOS, iOS y Android | La CI compila en cada push. Windows (MSVC) y macOS ejecutan los tests (macOS incluye las pruebas de GPU en Metal y los autotests del editor); la app de iOS se ejecuta en el simulador de iOS y el APK de Android en un emulador x86_64, y ambas deben renderizar el juego; sin ejecutar aún en un dispositivo real (`docs/MOBILE.md`) |
| Motor: escenas, scripts de JavaScript, render 2D y 3D, física (incluidas plataformas de un sentido y tilemaps), partículas y capturas | Funciona en Linux, Windows (Direct3D 11) y macOS (Metal). El texto dibuja latín, griego, cirílico, hebreo y árabe con la fuente integrada, con shaping y de derecha a izquierda donde hace falta; otras escrituras necesitan una fuente que incluya el juego (`docs/TEXT.md`). Los juegos se pueden traducir a varios idiomas (`docs/LOCALIZATION.md`). El audio no se ha probado en el entorno de documentación |
| CLI `factoria`: `new`, `templates`, `run`, `screenshot`, `test`, `validate`, `call`, `session`, `commands`, `api`, `mcp`, `ai`, `feedback`, `docs`, `export`, `setup` | Funciona en Linux, Windows y macOS |
| `factoria editor` (editor visual) | Incluido en las builds de escritorio (`docs/EDITOR.md`, en inglés). Necesita pantalla. Las pruebas `editor_autotest_*` de ctest lo ejercitan de punta a punta en Linux (con `xvfb-run`) y macOS |
| Plantillas de proyecto (`factoria new`): `2d-empty`, `2d-platformer`, `3d-empty`, `3d-racing`, `retro-2d`, `retro-3d`, `diorama`, `xr-room` | Funciona |
| Servidor MCP para Claude Code y Codex (`factoria mcp`) | Funciona |
| IA integrada con clave de API (`factoria ai`) | `doctor`, `providers` y `config` funcionan. `ai run` necesita una clave de API o una CLI instalada (Claude Code o Codex) |
| Exportar juegos (`factoria export`) | Linux probado (`--platform linux`); la CI exporta un juego de Android y compila su APK. Windows, macOS, Android e iOS: ver `docs/EXPORTING.md` y `docs/MOBILE.md` |
| Documentación para IA | En inglés: `docs/AI_GUIDE.md`, `factoria docs read ai-guide` |
| Mandos (gamepad) | Bindings (`GamepadA`, `GamepadLeftStickLeft`, ...), `input.gamepad(i)` y `game.gamepad(i)` en los tests. Mandos reales: Windows (XInput), Linux (API joystick; incluye las líneas de Linux de la GameControllerDB de SDL, y se añaden más en `SDL_GAMECONTROLLERCONFIG` o en un `gamecontrollerdb.txt` junto a `factoria.json`), macOS/iOS (GameController) y Android; la CI los compila todos, pero aún no se han probado con un mando físico. La build web no tiene soporte (`docs/MOBILE.md`, `docs/SCRIPTING.md`) |

## 9. Dónde seguir leyendo

- `factoria help <comando>` muestra la ayuda y ejemplos de cada comando. `docs/CLI.md` describe todos los comandos y opciones.
- `docs/AI_GUIDE.md` (en inglés): la guía completa para una IA que construye un juego. Si eres una IA, léela antes de tocar un juego. Está disponible también con `factoria docs read ai-guide`.
- `docs/design/ARCHITECTURE.md`: diseño, módulos y convenciones.
- `docs/SCRIPTING.md`: la API de JavaScript: comportamientos, herramientas y tests.
- `docs/EXTENDING.md`: cómo añadir herramientas de proyecto y comandos del motor.
- `docs/MCP.md`, `docs/AI_PROVIDERS.md` y `docs/ENGINE_FEEDBACK.md`: conexión con IA y registro de lo que le falta al motor.
- `docs/design/BUILDING.md`: requisitos y compilación por plataforma.
- `docs/EXPORTING.md` y `docs/MOBILE.md`: exportar juegos y compilarlos para móvil.
