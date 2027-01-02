<!-- follows README.md sha256:eba81b3d6e846d2d -->
# FactorIA

[English](README.md) | **Español**

> La versión en inglés es la referencia: si esta traducción difiere de ella, prevalece la versión en inglés. Traducción
> del [README en inglés](README.md), al día en la versión 0.86.

Motor de juegos 2D/3D en C++20, hecho para que las IAs puedan crear juegos.

## Qué es

FactorIA está pensado para que un agente de IA (Claude, ChatGPT u otro) pueda crear,
probar y ajustar un juego sin depender de un editor gráfico:

- **Todo es texto.** Los proyectos, las escenas, los prefabs y los mapas de entrada son archivos JSON
  con esquema. La lógica del juego se escribe en JavaScript (QuickJS), sin paso de
  compilación.
- **Las herramientas son comandos.** Cada capacidad del motor se registra una vez y queda
  disponible como herramienta MCP, comando de la CLI, comando del editor y función de
  JavaScript. La documentación va dentro del binario.
- **Modo sin ventana (headless).** Ejecuciones deterministas sin ventana, con capturas de pantalla,
  volcados del estado en JSON y tests en JavaScript.
- **Las cuentas de IA que ya tienes.** Puedes usar tu suscripción de Claude o de ChatGPT a través
  de sus CLI oficiales (Claude Code y Codex), o claves de API. Las claves se guardan en la
  configuración del usuario, nunca en los proyectos.
- **El motor aprende con el uso.** Cada juego tiene un `ENGINE_FEEDBACK.json` donde la IA
  apunta lo que le faltaba al motor y cómo lo sorteó. Las herramientas de desarrollo
  reúnen esos archivos para decidir qué mejorar.

Se compila para Windows, macOS, Linux, iOS y Android desde un único código fuente.

## Estado

Versión 0.86 (CHANGELOG.md dice qué añadió cada versión). Los módulos del motor, la CLI `factoria`, el servidor MCP, el
centro de IA y el editor funcionan, y los 13 juegos de ejemplo de `examples/` (contados el 2026-12-25) los crearon agentes
de IA a través de la interfaz pública; sus tests se ejecutan con la batería de tests en una compilación Release
(`ctest -L example`). Seis son juegos de referencia: Lantern Keep (un plataformas 2D con menús, ranuras de guardado,
servicios de tienda, opciones de accesibilidad y cuatro idiomas), Clockwork Courier (un juego 3D pensado primero para el
móvil), Burrow Brigade (cooperativo 2D en el mismo sofá para hasta cuatro jugadores, para escritorio y Steam), Tidewater
Market (un juego de gestión isométrico para web y escritorio), Larkspur Lodge (una aventura narrativa en 3D) y
Kindlewatch (un pequeño juego 3D cuyos recursos se hicieron todos con los comandos del propio motor). Los demás son más
pequeños: Block Push, Ember Descent, Gem Roller, Neon Swarm y Sky Hopper, y dos para la red: Gem Scrum (un servidor y sus
jugadores) y Push Duel (rollback). El README de cada ejemplo dice qué enseña.

La integración continua compila y prueba cada pull request y cada push a `main` en Linux, Windows (MSVC) y macOS, compila
la app para el simulador de iOS y la biblioteca y el APK de Android, y las ejecuta en el simulador de iOS y en un emulador
de Android (no en dispositivos reales; consulta [docs/MOBILE.md](docs/MOBILE.md)). Lo que se ha publicado está en
[CHANGELOG.md](CHANGELOG.md); los mantenedores guardan la hoja de ruta fuera de este repositorio.

## Pruébalo

### Descarga

No hace falta compilador ni herramientas de desarrollo. Descarga una sola vez la última versión para tu sistema:
[instalador de Windows](https://github.com/OxtailGames/FactorIA/releases/latest/download/FactorIA-windows-x64-setup.exe)
(o el [zip](https://github.com/OxtailGames/FactorIA/releases/latest/download/FactorIA-windows-x64.zip)),
[macOS](https://github.com/OxtailGames/FactorIA/releases/latest/download/FactorIA-macos-universal.tar.gz)
(Apple Silicon e Intel) o Linux ([tar.gz](https://github.com/OxtailGames/FactorIA/releases/latest/download/FactorIA-linux-x64.tar.gz)
o [AppImage](https://github.com/OxtailGames/FactorIA/releases/latest/download/FactorIA-linux-x64.AppImage)). Ejecuta el
instalador, o descomprime el zip o el tar.gz en la carpeta que quieras, como `C:\FactorIA` o `~/FactorIA`, y abre el
editor:

- **Windows:** menú Inicio > **FactorIA Editor** (instalador), o haz doble clic en `FactorIA-Editor.exe`. Las descargas
  de Windows todavía no están firmadas (no hay certificado), así que SmartScreen puede detenerlas: pulsa
  **Más información > Ejecutar de todas formas**.
- **macOS:** ejecuta `./factoria editor` en Terminal desde la carpeta descomprimida. Las versiones posteriores a la 0.1.3
  están firmadas y notarizadas y se abren sin avisos. Gatekeeper bloquea la 0.1.3 y las anteriores la primera vez: quita
  una sola vez la cuarentena de la descarga, `xattr -dr com.apple.quarantine <carpeta>`, o permite
  `factoria` en Ajustes del Sistema > Privacidad y seguridad > **Abrir igualmente** (detalles en
  docs/GETTING_STARTED.md).
- **Linux:** ejecuta `./factoria editor` desde la carpeta descomprimida, o `./FactorIA-linux-x64.AppImage` (tras
  `chmod +x`; con argumentos es el comando `factoria`).

No hay que volver a descargarlo: cuando sale una versión nueva, el editor muestra sus notas al abrirse y pregunta si
quieres actualizar. **Update** la instala en la misma carpeta y vuelve a abrir el editor; **Not now** conserva tu versión.

El asistente de IA necesita [Claude Code](https://claude.com/claude-code) instalado y con la sesión iniciada, o una clave
de API. Para usar Claude Code desde una terminal fuera del editor, añade la carpeta a tu PATH (el instalador de Windows
lo hace). La exportación a escritorio, a Android (solo con un JDK y el Android SDK) y a iOS (paquete de macOS, Xcode)
funciona desde la descarga, sin el código fuente del motor. Detalles:
[Descarga en GETTING_STARTED](docs/i18n/es/GETTING_STARTED.md#descarga-sin-compilar-nada).

### Tu primer juego

Abre el editor, crea un proyecto y pide un juego a la IA: [docs/FIRST_GAME_WITH_AI.md](docs/FIRST_GAME_WITH_AI.md)
acompaña a una persona paso a paso, y [docs/MAKE_BY_HAND.md](docs/MAKE_BY_HAND.md) hace uno pequeño editando los
archivos a mano, para ver lo que la IA hace por ti. Desde una terminal: `factoria new my-game` y después `factoria run
my-game` ([docs/i18n/es/GETTING_STARTED.md](docs/i18n/es/GETTING_STARTED.md)).

### Compilar desde el código fuente (desarrollo del motor)

Linux (Debian o Ubuntu) y macOS, desde la raíz del repositorio:

```bash
./scripts/bootstrap-linux.sh      # en macOS: ./scripts/bootstrap-macos.sh
./scripts/build.sh debug --test   # configura, compila y ejecuta los tests
```

Windows, en PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\build.ps1 -Test
```

iOS (simulador) y Android (arm64):

```bash
./scripts/build-ios.sh --simulator
./scripts/build-android.sh
```

Requisitos de cada plataforma, presets y solución de problemas: [docs/design/BUILDING.md](docs/design/BUILDING.md).

Después crea y ejecuta un juego con la CLI `factoria` (se compila en `build/<preset>/tools/cli/`):

```bash
factoria new my-game --template 2d-platformer   # crea un proyecto a partir de una plantilla
factoria run my-game                             # ejecuta el juego en una ventana
factoria test my-game                            # ejecuta los tests JS del juego sin ventana
factoria mcp --project my-game                   # servidor MCP: ofrece los comandos a los agentes de IA
```

Recorrido completo: [docs/i18n/es/GETTING_STARTED.md](docs/i18n/es/GETTING_STARTED.md).

## Estructura del repositorio

```
engine/      módulos del motor: core, scene, platform, render, physics, audio, script, runtime
player/      factoria_player: el runtime mínimo con el que se distribuyen los juegos exportados
tools/       herramientas de desarrollo (escritorio): CLI, servidor MCP, agente de IA, editor
cmake/       funciones de CMake y selección de plataforma
external/    dependencias de terceros incluidas (no editar)
docs/        documentación en inglés (va dentro del binario; las IAs la leen por MCP); docs/design/ es para quien desarrolla el motor y se queda fuera
scripts/     scripts de compilación, pruebas, CI y empaquetado para cada sistema operativo
templates/   plantillas de proyecto para `factoria new`
skills/      las skills de IA del motor, incluidas en el binario
schemas/     esquemas JSON del proyecto, de ENGINE_FEEDBACK y de la configuración de IA
examples/    juegos de ejemplo creados por agentes de IA, usados también como tests de integración
feedback/    cómo llegan al motor los ENGINE_FEEDBACK.json de los ejemplos, y el feedback enviado (inbox/)
platforms/   empaquetado para Android (Gradle), iOS y web, los plugins de backend de tienda y anuncios,
             el instalador de Windows y los archivos del AppImage
```

## Documentación

Aquí están enlazadas todas las páginas de `docs/` y `docs/design/` (un test lo comprueba). Las de `docs/` van dentro del
binario, así que una IA las lee con `factoria docs list` / `docs read` o con las herramientas `docs_*` de MCP;
`docs/design/` es para quien trabaja en el motor y se queda fuera del binario. Las traducciones están en `docs/i18n/`; la
documentación enlazada está en inglés salvo la guía de primeros pasos en español.

### Hacer un juego con una IA

Empieza por las tres primeras; la guía para IAs es lo primero que lee un agente.

- [docs/GETTING_STARTED.md](docs/GETTING_STARTED.md) (en español: [docs/i18n/es/GETTING_STARTED.md](docs/i18n/es/GETTING_STARTED.md)): instalar, crear un juego, conectar una IA.
- [docs/FIRST_GAME_WITH_AI.md](docs/FIRST_GAME_WITH_AI.md): tutorial para una persona: tu primer juego con una IA en el editor, paso a paso.
- [docs/MAKE_BY_HAND.md](docs/MAKE_BY_HAND.md): tutorial: hacer un juego pequeño a mano (escena, script, test, exportación) para ver lo que la IA hace por ti.
- [docs/AI_GUIDE.md](docs/AI_GUIDE.md): cómo construir un juego con FactorIA (para agentes de IA): el ciclo de trabajo, la estructura del proyecto, recetas por género.
- [docs/SCRIPTING.md](docs/SCRIPTING.md): scripts en JavaScript: comportamientos, herramientas y tests.
- [docs/CLI.md](docs/CLI.md) y [docs/MCP.md](docs/MCP.md): la CLI `factoria` y el servidor MCP.
- [docs/reference/README.md](docs/reference/README.md): referencia navegable de la API, una página por componente y por categoría de comandos (generada).
- [docs/COMPONENTS.md](docs/COMPONENTS.md): todos los componentes y campos en un archivo (generado, 1,8 MB, no va en el binario: `docs.components` lo sirve componente a componente).
- [docs/DEBUGGING.md](docs/DEBUGGING.md): depurar scripts: puntos de interrupción y ejecución paso a paso en VS Code (F5), `script.trace` para las IAs.
- [docs/LIVE_EDITS.md](docs/LIVE_EDITS.md): cambiar un script, una escena o un recurso y verlo en un juego que ya está en marcha, y manejar ese juego desde tus herramientas (`project.live`, el player de desarrollo).
- [docs/ENGINE_FEEDBACK.md](docs/ENGINE_FEEDBACK.md): cómo anotan las IAs lo que le falta al motor.
- [docs/SKILLS.md](docs/SKILLS.md): Agent Skills: guías por tema que una IA carga cuando el trabajo las pide.
- [docs/HOOKS.md](docs/HOOKS.md): hooks: programas o módulos JavaScript que se ejecutan antes y después de las llamadas a herramientas de la IA y de los comandos del motor, con cualquier proveedor.
- [docs/EXTENDING.md](docs/EXTENDING.md): herramientas de proyecto (`tools/*.js`), plugins nativos y (para quien desarrolla el motor) comandos, componentes y sistemas.

Temas, una página cada uno:

- Arte 2D y 3D: [docs/ASSETS.md](docs/ASSETS.md) (generar, importar y distribuir arte, sonido y modelos; ajustes de importación y procedencia), [docs/IMAGES.md](docs/IMAGES.md) (imágenes por capas), [docs/VECTOR.md](docs/VECTOR.md) (ilustración vectorial e importación de SVG), [docs/MODELING.md](docs/MODELING.md) (modelos 3D como datos), [docs/RIGGING.md](docs/RIGGING.md) (esqueletos para modelos 3D), [docs/ANIMATION.md](docs/ANIMATION.md) (clips esqueléticos y 2D, máquinas de estados, tweens).
- Aspecto y sensación: [docs/PARTICLES.md](docs/PARTICLES.md) (efectos de partículas), [docs/EFFECTS.md](docs/EFFECTS.md) (efectos visuales y de audio), [docs/GAME_FEEL.md](docs/GAME_FEEL.md) (sacudida, parada de impacto, destello, retroceso, aplastar y estirar), [docs/GAME_DESIGN.md](docs/GAME_DESIGN.md) (principios de diseño de juegos para una IA y las cifras de play.auto que los comprueban), [docs/SHADERS.md](docs/SHADERS.md) (shaders propios por material), [docs/RENDERING.md](docs/RENDERING.md) (cámaras que dibujan en texturas, fotografías del mundo), [docs/rendering/RENDERING_VIRTUAL_SHADOWS.md](docs/rendering/RENDERING_VIRTUAL_SHADOWS.md) (sombras virtuales del sol), [docs/rendering/RENDERING_PROBE_VOLUMES.md](docs/rendering/RENDERING_PROBE_VOLUMES.md) (volúmenes de sondas: luz rebotada horneada con sondas que se colocan solas), [docs/UPSCALING.md](docs/UPSCALING.md) (ajustes del reescalado, antialiasing temporal, preajustes gráficos), [docs/LATENCY.md](docs/LATENCY.md) (baja latencia: AMD Anti-Lag 2, Intel XeLL, el control de ritmo del propio motor), [docs/FRAME_GENERATION.md](docs/FRAME_GENERATION.md) (generación de fotogramas: fotogramas de DLSS, FSR 3 y XeSS generados entre los renderizados), [docs/RAY_TRACING.md](docs/RAY_TRACING.md) (trazado de rayos: los ajustes, `render.supports` por backend y lo que existe hasta ahora), [docs/RAY_TRACING_HITS.md](docs/RAY_TRACING_HITS.md) (qué ve un rayo trazado donde impacta), [docs/RAY_TRACING_MANY_LIGHTS.md](docs/RAY_TRACING_MANY_LIGHTS.md) (sombras de cientos de luces), [docs/SOFTWARE_RAYS.md](docs/SOFTWARE_RAYS.md) (luz rebotada trazada en cómputo, para GPU sin trazado de rayos), [docs/GLOBAL_ILLUMINATION.md](docs/GLOBAL_ILLUMINATION.md) (un ajuste para la luz rebotada: la recogida y sus alternativas).
- Sonido: [docs/SOUND.md](docs/SOUND.md) (parches de sonido y documentos de audio), [docs/MUSIC.md](docs/MUSIC.md) (canciones como datos).
- Texto y menús: [docs/TEXT.md](docs/TEXT.md) (fuentes, fuentes de reserva, composición tipográfica, texto de derecha a izquierda, tamaño del texto), [docs/LOCALIZATION.md](docs/LOCALIZATION.md) (tablas de textos, campos `key`, la API `i18n`), [docs/MENUS.md](docs/MENUS.md) (menú principal, opciones, créditos, pantalla de carga, pausa), [docs/UI.md](docs/UI.md) (movimiento declarado de la interfaz: aparecer, irse, pasar el cursor, pulsar, sin código de tweens).
- Flotar en el agua: [docs/WATER_PHYSICS.md](docs/WATER_PHYSICS.md) (un RigidBody3D con un Buoyancy flota sobre Water: puntos de flotación, empuje, resistencia, la corriente).
- Vehículos: [docs/VEHICLES.md](docs/VEHICLES.md) (componentes `Vehicle` y `Wheel`, neumáticos y superficies del terreno).
- Visores (VR/AR): [docs/XR.md](docs/XR.md) (el runtime de OpenXR y `xr.info`; qué funciona en cada plataforma, por ahora solo probado con un runtime simulado; todavía no se dibuja nada en un visor). Realidad mixta: [docs/XR_MIXED_REALITY.md](docs/XR_MIXED_REALITY.md).
- Cuerpos blandos en 2D: [docs/SOFT_BODIES_2D.md](docs/SOFT_BODIES_2D.md) (`SoftBody2D`: gelatina, baba, globos y neumáticos que se aplastan, empujan y son empujados).
- Exteriores: [docs/OUTDOORS.md](docs/OUTDOORS.md) (la hora del día: sol, luna y estrellas según un reloj, curvas `*.daycycle.json` a lo largo de las horas, eventos por hora; un único viento de escena para follaje, sprites, partículas, pelo y nubes; estados del tiempo que se funden a lo largo del día: lluvia, tormenta, nieve, niebla).
- Diálogos y datos: [docs/DIALOGUE.md](docs/DIALOGUE.md) (conversaciones escritas como un guion: nodos, elecciones, condiciones, identificadores de línea, localización, voz; el lenguaje de expresiones), [docs/DATA_TABLES.md](docs/DATA_TABLES.md) (tablas tipadas de datos del juego en `*.table.json`, con columnas calculadas y CSV).
- Splines: [docs/SPLINES.md](docs/SPLINES.md) (curvas que pasan por puntos, con alabeo y anchura, `SplineFollower` para trenes, plataformas móviles, patrullas y cámaras sobre raíl, `spline.info`, `spline.sample` y `spline.nearest`).
- Mundo y servicios: [docs/NAVIGATION.md](docs/NAVIGATION.md) (navmeshes y agentes), [docs/REWIND.md](docs/REWIND.md) (instantáneas de una partida en marcha, volver atrás en el tiempo, `play.snapshot` y `play.restore`), [docs/BIG_WORLDS.md](docs/BIG_WORLDS.md) (M75; páginas: [niveles de detalle y oclusión](docs/BIG_WORLDS_LOD.md), [streaming y origen flotante](docs/BIG_WORLDS_STREAMING.md), [terreno y follaje](docs/BIG_WORLDS_TERRAIN.md), [relieve del terreno](docs/BIG_WORLDS_RELIEF.md), [mundos a partir de un mapa pintado](docs/BIG_WORLDS_WORLDMAP.md)), [docs/NETWORKING.md](docs/NETWORKING.md) (`http.fetch`), [docs/PLATFORM.md](docs/PLATFORM.md) (logros, estadísticas, clasificaciones, guardado en la nube, compras), [docs/ANALYTICS.md](docs/ANALYTICS.md) (eventos y configuración remota).

### Terminar y publicar un juego

- [docs/FINISHING.md](docs/FINISHING.md): termina tu juego: menús, opciones, partidas guardadas, idiomas, accesibilidad, servicios de tienda, créditos, tests y una lista de comprobación.
- [docs/PERFORMANCE.md](docs/PERFORMANCE.md): presupuestos de tiempo de fotograma, memoria y llamadas de dibujo: medir un juego, guardar una línea base por máquina, hacer fallar la CI ante una regresión.
- [docs/EXPORTING.md](docs/EXPORTING.md) y [docs/MOBILE.md](docs/MOBILE.md): exportar juegos, e iOS y Android.
- [docs/PUBLISHING.md](docs/PUBLISHING.md): guía de publicación con una lista de comprobación por tienda (Steam, Epic, GOG, Microsoft Store, Google Play, App Store, itch.io, web).
- [docs/LEGAL.md](docs/LEGAL.md): plantillas de política de privacidad y de licencia de usuario (EULA) para un juego publicado, y lo que envía el propio motor (nada).

### Usar el editor

- [docs/EDITOR.md](docs/EDITOR.md): el editor visual pensado para la IA: viewport, chat con la IA, selección, registro de audio.
- [docs/PROJECT_WINDOWS.md](docs/PROJECT_WINDOWS.md): ventanas del editor que un proyecto hace en JavaScript (`tools/windows/<id>.js`).
- [docs/EXTENDING_EDITOR.md](docs/EXTENDING_EDITOR.md): controles propios de un proyecto en el Inspector, acciones en los menús, dibujos y pinceles en la escena, y editores de sus propios tipos de archivo.
- [docs/AI_PROVIDERS.md](docs/AI_PROVIDERS.md): proveedores de IA (Claude Code, Codex, claves de API) y roles.
- [docs/AI_COSTS.md](docs/AI_COSTS.md): cuánto cuesta hacer un juego con IA (medido en un juego real), de qué depende, cómo ponerle tope y comprobarlo.
- Los tutoriales de arriba ([docs/FIRST_GAME_WITH_AI.md](docs/FIRST_GAME_WITH_AI.md)), [docs/HOOKS.md](docs/HOOKS.md) y [docs/SKILLS.md](docs/SKILLS.md) también sirven para quien usa el editor.

### Desarrollo del motor

Lee primero [CLAUDE.md](CLAUDE.md) y [docs/design/ARCHITECTURE.md](docs/design/ARCHITECTURE.md). Estas páginas no van en el binario.

- [docs/design/ARCHITECTURE.md](docs/design/ARCHITECTURE.md): diseño, módulos, convenciones, comandos, reflexión, hilos, carga, renderizado y pruebas (dividido en páginas: el archivo las enumera).
- [docs/design/BUILDING.md](docs/design/BUILDING.md): requisitos de cada plataforma, presets, CI, tests, publicación de versiones y solución de problemas (dividido en páginas: el archivo las enumera).
- [docs/EXTENDING.md](docs/EXTENDING.md): añadir comandos, componentes y sistemas (secciones B a F, en docs/design/EXTENDING_*.md; la A y la G son para juegos).
- [docs/ENGINE_FEEDBACK.md](docs/ENGINE_FEEDBACK.md): «Collecting» y «Triage loop» son para quien desarrolla el motor.
- [docs/design/CUSTOM_SHADERS.md](docs/design/CUSTOM_SHADERS.md), [docs/design/CUSTOM_SHADERS_KINDS.md](docs/design/CUSTOM_SHADERS_KINDS.md), [docs/design/CUSTOM_SHADERS_FULL.md](docs/design/CUSTOM_SHADERS_FULL.md) y [docs/design/CUSTOM_SHADERS_PACKAGES.md](docs/design/CUSTOM_SHADERS_PACKAGES.md): diseño de los shaders propios por material, de sus tipos de sprite y de cielo, de los shaders y pasadas completos para mallas, y sus paquetes de trabajo.
- [docs/design/FEEDBACK_SHARING.md](docs/design/FEEDBACK_SHARING.md): diseño del envío de feedback a quien desarrolla el motor.
- [docs/design/SCRIPT_DEBUGGER.md](docs/design/SCRIPT_DEBUGGER.md): diseño del depurador de scripts y de su extensión de VS Code.
- [docs/design/NETWORK_REPLICATION.md](docs/design/NETWORK_REPLICATION.md): diseño y mensajes de la replicación multijugador (cómo usarla: [docs/MULTIPLAYER.md](docs/MULTIPLAYER.md)).
- [docs/design/NETWORK_PREDICTION.md](docs/design/NETWORK_PREDICTION.md): diseño de la predicción en el cliente, la corrección y el juicio de impactos en el pasado (cómo usarla: [docs/MULTIPLAYER.md](docs/MULTIPLAYER.md)).
- [docs/design/NETWORK_MATCH.md](docs/design/NETWORK_MATCH.md): diseño de las partidas con rollback y lockstep, los espectadores y la prueba de sincronía (cómo usarlas: [docs/MULTIPLAYER.md](docs/MULTIPLAYER.md)).
- [docs/design/NETWORK_PROTOCOL.md](docs/design/NETWORK_PROTOCOL.md): formato en el cable y reglas del transporte en tiempo real sobre UDP (cómo usarlo: [docs/NETWORKING_REALTIME.md](docs/NETWORKING_REALTIME.md)).
- [docs/design/XR.md](docs/design/XR.md): cómo habla el motor con un runtime de OpenXR: detección, la sesión, los fotogramas y los enlaces gráficos (cómo usarlo: [docs/XR.md](docs/XR.md)).
- [docs/design/TOOLUI.md](docs/design/TOOLUI.md): cómo escribir un panel de la interfaz propia de las herramientas: el árbol de nodos, la disposición, los textos y el registro.
- [docs/design/TOOLUI_WIDGETS.md](docs/design/TOOLUI_WIDGETS.md): los widgets de esa interfaz: lo que todos hacen igual y las propiedades de cada uno.
- [docs/design/TOOLUI_PICKERS.md](docs/design/TOOLUI_PICKERS.md): su selector de color, su editor de degradados y sus gráficas.
- [docs/design/TOOLUI_DRAWING.md](docs/design/TOOLUI_DRAWING.md): la base de la interfaz propia de las herramientas: funciones de dibujo, el tema como datos y los iconos.
- [docs/design/TOOLUI_BASELINE.md](docs/design/TOOLUI_BASELINE.md): lo que cuesta la ventana del editor (procesador, memoria, arranque) y cómo medirlo.
- [CHANGELOG.md](CHANGELOG.md): lo que se publicó en cada versión (la hoja de ruta se guarda fuera de este repositorio).

## Licencia

FactorIA es código abierto bajo la [licencia MIT](LICENSE): úsalo, cámbialo y publica juegos con él, gratuitos o de pago,
siempre que el aviso de copyright y la licencia acompañen al código del motor.

- **Tus juegos son tuyos.** Los archivos que `factoria new` pone en un proyecto son [MIT-0](templates/LICENSE) (no exigen
  aviso). Un juego exportado contiene el runtime de FactorIA, así que `factoria export` escribe `FACTORIA_NOTICES.txt` con
  las licencias del motor y del código de terceros que lleva dentro; consérvalo en lo que publiques
  ([docs/EXPORTING.md](docs/exporting/EXPORTING_CONTENTS.md#license-notices)).
- **El código de terceros** de `external/` mantiene su propia licencia ([external/VERSIONS.md](external/VERSIONS.md) las
  enumera una a una): la mayoría es MIT, zlib o dominio público, y también hay Apache-2.0 (Basis Universal, SheenBidi,
  Manifold), BSL-1.0 (Clipper2) y BSD-3-Clause (V-HACD y los extras del codificador de Basis Universal).
  `factoria docs licenses` imprime todos los avisos; las descargas los incluyen en `THIRD_PARTY_NOTICES.txt`.
- **El nombre.** La licencia cubre el código, no el nombre ni el logotipo de FactorIA. Puedes decir que tu juego está
  «hecho con FactorIA»; un motor modificado o redistribuido no debe presentarse como FactorIA, ni como respaldado por él,
  sin permiso.
- **Seguridad.** Informa de una vulnerabilidad en privado, desde la pestaña Security del repositorio;
  [SECURITY.md](SECURITY.md) dice qué entra en el alcance y qué versiones reciben correcciones.
- **Conducta.** Las incidencias, las pull requests, las discusiones y el servidor de feedback siguen el
  [código de conducta](CODE_OF_CONDUCT.md).
