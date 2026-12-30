# Creating tools and extending the engine

This guide has two readers. Game-making AIs read section A to add a repeatable tool to a game project, and section G to add native code (C/C++) to a game without changing the engine. Engine developers read sections B to F, which are in [docs/design/EXTENDING_*.md](design/EXTENDING_COMMANDS.md) (repository only, not in the binary) to add commands, components, systems and feedback processing to FactorIA itself.

The examples use the APIs of this build and were checked against it. The reference for the JavaScript side is `docs/SCRIPTING.md`. The reference for the frame and the built-in commands is `engine/runtime/include/fa/runtime/engine.h`.

## Where things go

| You want to add | Put it in | It becomes |
|---|---|---|
| A tool for one game | `tools/<name>.js` in the game project | command `project.<name>`, MCP tool `project_<name>` |
| The editor's own handling of one game (an Inspector control, a menu action) | `tools/inspector/<name>.js`, `tools/actions/<name>.js` ([EXTENDING_EDITOR.md](EXTENDING_EDITOR.md)) | a drawer in the Inspector, a menu entry |
| Native code for one game (an SDK, a platform service) | a native plugin: `factoria call project.new_plugin` (section G) | `plugins.<name>.<function>()` in scripts, commands `<name>.<verb>` |
| A command for the running game | C++ `CommandRegistry::add`, in `engine/runtime/src/` | MCP tool, `factoria call`, editor command, `fa.call` |
| A command for project tooling | C++ `CommandRegistry::add`, in `tools/common/src/` | the same surfaces |
| A new component | a struct in `engine/scene/include/fa/scene/components.h`, registered in `components.cpp` | scene JSON, script views, typings, docs, MCP |
| A per-frame behaviour of the engine | a system called from the frame loop in `engine/runtime/src/` | runs in every game |
| Documentation for AIs | `docs/*.md` | embedded in the binary; MCP resources `factoria://docs/...` |

Every capability is registered once as a command. The same registry feeds MCP, the built-in agent, the CLI, the editor console and scripts. Do not add a one-off CLI flag for a capability that tools or AIs should use.

## A. Project tools (`tools/*.js`)

The files under `tools/windows/` are not command tools: each one is a window of the editor made by the project
([Windows of the project](PROJECT_WINDOWS.md), `factoria docs project-windows`).

A project tool is a JavaScript module in the game's `tools/` folder. The file name is the tool name, so `tools/spawn_wave.js` becomes `project.spawn_wave` (CLI and `fa.call`) and MCP tool `project_spawn_wave`. This is the contract in `docs/SCRIPTING.md`.

```js
// tools/<name>.js
import { world, fa } from "factoria";

export default {
  name: "<name>",                 // keep it equal to the file name
  summary: "One line, imperative.",
  description: "What it does, its caveats, and one example call as JSON.",
  input: {                        // JSON Schema for the arguments
    type: "object",
    required: [],
    properties: {},
  },
  readOnly: false,                // true when the tool only reads
  capabilities: ["read", "state"], // optional: what the tool can do, see "Capabilities" below
  run(args) {                     // args are validated; defaults from `input` are filled in
    return { /* any JSON-serializable value */ };
  },
};
```

- **Schema keywords** the validator checks: `type`, `properties`, `required`, `additionalProperties`, `default`, `enum`, `const`, `minimum`, `maximum`, `multipleOf`, `minLength`, `maxLength`, `pattern`, `items`, `minItems`, `maxItems`, `anyOf`, `oneOf`. Invalid arguments are refused before `run` is called. The error names the field and gives a hint, such as the allowed values.
- **Closed by default.** A key that `input` (or a nested object with `properties`) does not declare is an error, not an ignored extra: `invalid_arguments`, `/crates: unknown property 'crates'`, with a "did you mean" and the accepted keys in the hint. So declare every key `run` reads, with a `description`. A tool without `input`, or with `properties: {}`, takes no arguments. If the keys really are open-ended (a free-form map), say so: `additionalProperties: true` on that object accepts any key, and `additionalProperties: { type: "number" }` accepts any key whose value matches the schema. A project from before 0.13.0 whose tools or scripts pass extra keys now gets this error: add the missing properties to `input` (or drop the key from the call).
- **Capabilities.** `capabilities` is an optional array of names saying what the tool can do outside the engine's memory: `read`, `state` (changes the running game in memory), `writeProject`, `writeAnywhere`, `network`, `process`, `spend`, `publish` (docs/design/ARCHITECTURE_COMMANDS.md, "Commands", "Capabilities"; repository only, not in the binary). A caller that was not granted all of them (a game script gets `read` and `state`) is refused with `capability_denied`. Without the key the set follows `readOnly`: `["read"]` when it is true, `["read", "state", "writeProject"]` otherwise, so a tool that only changes the world in memory should declare `["read", "state"]` and one that talks to a server `["read", "network"]`. A tool with `capabilities` also gets `readOnly: true` only when the set is exactly `["read"]`. A tool that declares more than `["read", "state"]` (or nothing, without `readOnly: true`) is evaluated only in a project the user trusted (see G.5, "Project trust"): in any other project its file is not run and the tool is listed as skipped. A name that does not exist (`"writeProjct"`) is a script error with the file, the position in the array and a "did you mean"; the tool is not registered until it is fixed.
- **Hot reload.** Saving the file reloads the tool. MCP clients receive `notifications/tools/list_changed`.
- **Errors.** Two kinds, and the caller sees them differently.
  - An *expected* failure, such as a check that found bad level data, is `throw new ToolError(message, hint, data?)` (import it from `"factoria"`). The caller gets code `tool_error`, the message, and your `hint`, which says how to fix the data or the call. `data` is an optional object with details. It appears in the JSON error of `factoria session` and `factoria call --batch`, and as `e.data` on the Error that `fa.call` throws in a script or test; MCP shows only the code, message and hint, so put what a fixer needs into the hint.
  - Any other exception is a script bug. The caller gets code `failed`, the message with `file:line`, and the error is also recorded as a script error.
  - Arguments that break the `input` schema are refused before `run` is called, with a message that names the field.
- **Calling.** MCP: `project_<name>`. CLI: `factoria call project.<name> '<json>'`. Scripts: `fa.call("project.<name>", {...})`.
- **In the editor** every tool has a panel with a form made from `input`, with nothing to write ([Windows of the project](PROJECT_WINDOWS.md), "A panel for every tool").
- **Progress.** A long tool says how far it is with `fa.progress("120 of 400 scenes")`: `factoria call` prints it to stderr, MCP sends it to a client that asked for progress, and the tool's panel lists the last ones with the result.

### A.1 Level generator: writes a scene file

It builds a scene from parameters and writes it with the `fs.write` command. It is read-write, so the description says that it overwrites the file.

```js
// tools/gen_arena.js
import { fa, rng } from "factoria";

export default {
  name: "gen_arena",
  summary: "Generate a scene with random crates and write it to a .scene.json file.",
  description: 'Example: {"path":"scenes/arena.scene.json","crates":12,"width":800,"height":480,"seed":7}. Overwrites the file; the same seed gives the same arena. Run project_validate afterwards.',
  input: {
    type: "object",
    required: ["path"],
    properties: {
      path: { type: "string", pattern: "\\.scene\\.json$", description: "Project-relative path ending in .scene.json." },
      crates: { type: "integer", minimum: 0, maximum: 200, default: 12, description: "How many crates to place." },
      width: { type: "number", minimum: 100, default: 800, description: "Width of the area, in pixels." },
      height: { type: "number", minimum: 100, default: 480, description: "Height of the area, in pixels." },
      seed: { type: "integer", default: 1, description: "Seed; the same seed gives the same arena." },
    },
  },
  readOnly: false,
  run({ path, crates, width, height, seed }) {
    const r = rng.create(seed); // own generator: rng.seed() would reseed the one RNG the running game draws from
    const entities = [
      { id: "camera", components: { Camera: { projection: "orthographic", clearColor: [0.1, 0.1, 0.15, 1], primary: true } } },
    ];
    for (let i = 0; i < crates; i++) {
      entities.push({
        id: `crate_${i}`,
        tags: ["crate"],
        components: {
          Transform: { position: [r.range(-width / 2, width / 2), r.range(-height / 2, height / 2), 0] },
          Shape2D: { shape: "rectangle", size: [40, 40], color: [0.6, 0.4, 0.2, 1] },
        },
      });
    }
    const scene = { format: "factoria.scene/1", settings: { gravity2D: [0, 0] }, entities };
    const written = fa.call("fs.write", { path, content: JSON.stringify(scene, null, 2) + "\n" });
    return { path: written.path, entities: entities.length };
  },
};
```

`rng.create(seed)` returns an independent generator (`float`, `range`, `int`, `chance`, `pick`, `shuffle`, `seed`) that never touches the world RNG, so the tool does not change the random sequence of the game that is running. Its algorithm (mulberry32) is stable across engine versions, so a seed you store keeps giving the same arena. `rng.seed(n)` would reseed the game's own RNG instead.

To write the state of the live world instead, call `scene.save` with `fa.call` (its arguments are in `docs_commands`).

### A.2 Balancing tool: reads `game.state`

It is read-only. It reads the running game through `game.state` and reports the enemies that are too fast.

```js
// tools/balance_report.js
import { fa } from "factoria";

export default {
  name: "balance_report",
  summary: "Report the speed of every enemy in the running game and flag the fast ones.",
  description: 'Example: {"maxSpeed": 400}. Read-only. Reads game.state, so load the level first (scene_load or game_step).',
  input: {
    type: "object",
    properties: {
      maxSpeed: { type: "number", minimum: 0, default: 400, description: "Enemies faster than this are flagged." },
    },
  },
  readOnly: true,
  run({ maxSpeed }) {
    // Ask only for the Script component, and raise the default cap of 200 entities.
    const state = fa.call("game.state", { components: ["Script"], maxEntities: 1000 });
    // Entities have the scene-file shape (id, name, tags, components).
    const enemies = state.entities.filter((e) => (e.tags ?? []).includes("enemy"));
    if (enemies.length === 0) {
      throw new Error("No entity tagged 'enemy' in the running game. Load the level, or check the tags in its scene file.");
    }
    const flagged = [];
    for (const e of enemies) {
      const speed = e.components?.Script?.props?.speed;
      if (typeof speed === "number" && speed > maxSpeed) flagged.push({ id: e.id, speed });
    }
    // game.state sets "truncated" when some entities were left out.
    return { enemies: enemies.length, truncated: state.truncated === true, flagged };
  },
};
```

### A.3 Asset checker: finds unused and oversized files

It uses `fs.list` and `fs.read`. A file counts as used when its project-relative path appears in a scene, a prefab or a script. This is a heuristic, so check the list before you delete anything.

```js
// tools/check_assets.js
import { fa } from "factoria";

// Files under a project folder. A missing folder is treated as empty.
// fs.list returns at most 500 entries unless a limit is given, so ask for more.
function filesUnder(dir) {
  try {
    return fa.call("fs.list", { path: dir, recursive: true, limit: 10000 }).entries.filter((e) => e.type === "file");
  } catch (_) {
    return [];
  }
}

export default {
  name: "check_assets",
  summary: "List assets that no scene, prefab or script mentions, and assets over a size limit.",
  description: 'Example: {"maxKb": 512}. Read-only. Paths are project-relative, for example "assets/sfx/jump.wav".',
  input: {
    type: "object",
    properties: {
      maxKb: { type: "number", minimum: 1, default: 512, description: "Files larger than this are reported." },
    },
  },
  readOnly: true,
  run({ maxKb }) {
    const assets = filesUnder("assets");
    const sources = [];
    for (const dir of ["scenes", "prefabs", "scripts"]) {
      for (const f of filesUnder(dir)) sources.push(fa.call("fs.read", { path: f.path }).content);
    }
    const text = sources.join("\n");
    return {
      assets: assets.length,
      unused: assets.filter((a) => !text.includes(a.path)).map((a) => a.path),
      tooBig: assets
        .filter((a) => a.size > maxKb * 1024)
        .map((a) => ({ path: a.path, kb: Math.round(a.size / 1024) })),
    };
  },
};
```

### A.4 Rules for good project tools

- Keep one job per tool. Return ids and counts rather than large dumps.
- Set `readOnly: true` for queries. Agents use the flag to decide what is safe to call.
- Say in `description` whether the tool overwrites files or changes the running game.
- A tool does not step the simulation unless its description says so.
- Tools can use everything in `"factoria"` and every command through `fa.call`.
- A check that can find several problems reports all of them in one result (section A.5), not one error per run.

### A.5 A check that reports every problem

A `ToolError` names one failure. When the caller needs the whole list (every coin out of bounds, every broken reference), return the list as a normal result instead. Every surface shows a normal result in full, while MCP shows a thrown error only as its message and hint. Let the caller read `ok`:

```js
// tools/check_coins.js
import { world } from "factoria";

export default {
  name: "check_coins",
  summary: "List every coin below a height, so one run shows all of them.",
  description: 'Example: {"minY": -300}. Read-only. Returns every coin below minY, not just the first one.',
  input: {
    type: "object",
    properties: { minY: { type: "number", default: -300, description: "Coins below this height are reported." } },
  },
  readOnly: true,
  run({ minY }) {
    const coins = world.findByTag("coin");
    const low = coins.filter((c) => c.position.y < minY).map((c) => ({ id: c.id, y: c.position.y }));
    return { ok: low.length === 0, coins: coins.length, low };
  },
};
```

Use `throw new ToolError(...)` when the failure is a single fact and the hint can carry the whole fix, for example a missing scene file.

### A.6 Validating the cross references of your data tables

Tables with a schema (`*.table.json`, [DATA_TABLES.md](DATA_TABLES.md)) are checked by the engine itself when they are read, and
a tool or a script reads them with `data.table("items")` or the commands `data.list`, `data.get` and `data.query`, so
prefer them for new data. What follows is for plain JSON files that have no schema.

A game's `data/*.json` tables name each other (a recipe names goods, a ship names a port). A typo there is found at play
time by the game's own code, unless a project tool checks it. `didYouMean(word, choices)` from `"factoria"` returns the
closest choice (or `""`), so the tool can say what was meant. Report every problem in one result (A.5), with the file, the
JSON pointer and a hint; throw a `ToolError` when the tables cannot even be read:

```js
// tools/validate_data.js
import { ToolError, didYouMean } from "factoria";
import goods from "../data/goods.json";
import recipes from "../data/recipes.json";

export default {
  name: "validate_data",
  summary: "Check that every recipe names goods that exist.",
  description: "Read-only. Returns ok and a list of problems, each with file, pointer, message and hint.",
  input: { type: "object", properties: {} },
  readOnly: true,
  run() {
    if (!Array.isArray(recipes)) {
      throw new ToolError("data/recipes.json must be an array of recipes", 'Start the file with [ { "id": "plank", "needs": ["wood"] } ]');
    }
    const ids = Object.keys(goods);
    const problems = [];
    recipes.forEach((recipe, i) => {
      (recipe.needs ?? []).forEach((good, j) => {
        if (ids.includes(good)) return;
        const near = didYouMean(good, ids);
        problems.push({
          file: "data/recipes.json",
          pointer: `/${i}/needs/${j}`,
          message: `recipe '${recipe.id}' needs '${good}', which is not in data/goods.json`,
          hint: near ? `Did you mean '${near}'?` : `Goods: ${ids.join(", ")}.`,
        });
      });
    });
    return { ok: problems.length === 0, problems };
  },
};
```

Call it with `factoria call project.validate_data`, or from a test with `fa.call("project.validate_data")`.

## B to F. Engine development (commands, components, systems, checklists, feedback)

These sections are for engine developers and live in the engine's source docs (`docs/design/`), which are not embedded in
the binary: `docs.read` does not serve them, read them in a checkout of the repository.

- **B. C++ commands in the engine** (where to register one, the full example `scene.count_by_tag`, its test): [EXTENDING_COMMANDS.md](design/EXTENDING_COMMANDS.md) (repository only, not in the binary).
- **C. Adding a component** (reflection cheat-sheet, the full example `Wobble`, what you get without extra code) and **D. Adding a system to the frame loop** (the phase, the full example `update_wobble`, the rules for systems): [EXTENDING_COMPONENTS.md](design/EXTENDING_COMPONENTS.md) (repository only, not in the binary).
- **E. Checklists** (naming, doc strings, errors that teach, tests, documentation, the rules of `CLAUDE.md`): [EXTENDING_CHECKLISTS.md](design/EXTENDING_CHECKLISTS.md) (repository only, not in the binary).
- **F. Processing `ENGINE_FEEDBACK.json`** (clusters, feedback from every installation, `feedback fixed`): [EXTENDING_FEEDBACK.md](design/EXTENDING_FEEDBACK.md) (repository only, not in the binary).

## G. Native plugins (C/C++ for one game)

A native plugin is C code (or C++, Rust, anything that exports a C function) that one game ships with: a store or
platform SDK, a library with no JavaScript version, code that must be native. It adds script functions
(`plugins.<name>.<function>(...args)`) and commands (`<name>.<verb>`: MCP tools, `factoria call`, `fa.call`) to that
game only, without changing or rebuilding the engine. Its whole interface is one C header,
`engine/runtime/include/fa/runtime/fa_plugin.h`, which every new plugin gets a copy of.

### G.1 Create, build, run

```bash
factoria call project.new_plugin '{"name": "example"}'
cmake -S plugins/example -B plugins/example/build -DCMAKE_BUILD_TYPE=Release
cmake --build plugins/example/build --config Release
factoria run
```

`project.new_plugin` writes `plugins/example/` (`src/plugin.c`, `include/fa_plugin.h`, `CMakeLists.txt`, `README.md`,
and `android/`, the Gradle module of the Android build) and a `.gitignore` for its build output, and declares the plugin in `factoria.json` (only `plugins.<name>` is added: the file is patched, not rewritten; `"dryRun": true` lists the `files` and `keys` it would write and writes nothing). Its `CMakeLists.txt`
copies the library into the plugin's folder for this computer: `windows/example.dll`, `macos/libexample.dylib` or
`linux/libexample.so` (for Android, [MOBILE.md](mobile/MOBILE_ANDROID.md#native-plugins-on-android) builds it once per ABI). The plugin it writes
is complete (`"template"` picks another starting point: the folders of `platforms/plugins/` in the engine, ready-made
store backends: `"steam"` is the Steamworks plugin ([PLATFORM.md](platform/PLATFORM_BACKENDS.md#steam-steamworks)), `"googleplay"` the
Google Play one, a C bridge plus a Java module with Billing, Play Games and Play Integrity: the example to copy for an
Android SDK ([PLATFORM.md](platform/PLATFORM_APPLE_GOOGLE.md#7-google-play-billing-play-games-services-and-play-integrity)), and `"admob"` the ads backend for
Android and iOS (Google's consent form and rewarded ads, Apple's tracking sheet on iOS; it offers only the `ads` service, so it works next to a store backend,
[PLATFORM.md](platform/PLATFORM_ADS.md#8-ads-google-admob-and-consent-on-android-and-ios)); `factoria call
platform.add_backend` sets one up in a single step; an unknown name lists the ones there are):

```js
plugins.example.add(1, 2)       // 3, computed in C (in its Java class on Android)
fa.call("example.info", {})     // {plugin: "example", platform: "windows", apiVersion: 4}
```

### G.2 The declaration

```json
"plugins": {
  "example": { "path": "plugins/example", "platforms": ["windows", "macos", "linux"] },
  "steam":   { "path": "${STEAMWORKS_PLUGIN}", "platforms": ["windows"] }
}
```

- **Name.** Lower-case letters, digits and underscores, starting with a letter. Not an engine area (`scene`, `game`,
  `project`, ...): the plugin's commands are `<name>.<verb>`.
- **`path`.** The plugin's folder: relative to the project, absolute, or with `${VARIABLE}` parts read from the
  environment. A variable keeps a private SDK outside the repository: each developer sets it to their own copy.
- **`platforms`.** The platforms it is built for. Without it, the game's `platforms`, or all five. On a platform it is
  not built for, `plugins.<name>` is `undefined`, so scripts can test for it.
- **`optional`.** `true` when the game runs without the plugin (default `false`). A missing build for this computer is then
  a warning in `factoria validate`, not an error. Without the build, `plugins.<name>` still exists but throws "the native
  plugin is not loaded" when a function is used, and the runtime logs a warning and goes on, so wrap calls in
  `try`/`catch` or rely on what the plugin provides (a store backend falls back to the development fake store).
  `project.new_plugin` and `platform.add_backend` write `"optional": true` (pass `optional: false` to `project.new_plugin` for a
  plugin the game cannot do without). `factoria export` still fails without the build for the target platform (optional or
  not), so a store build cannot ship without it by accident; `--allow-missing-plugins` (the `project.export` argument
  `allowMissingPlugins`) is the deliberate way around it: the export leaves out every plugin whose build is missing, names
  each in a warning and lists them in `pluginsLeftOut`. It works for a plugin that is not `optional` too, and says in
  the warning that scripts calling it will fail. A plugin is built only for the computer it is built on, so for the other
  platforms take its build from CI or the other computer ([EXPORTING.md](exporting/EXPORTING_DESKTOP.md#desktop-linux-windows-macos)).

The folder holds one build per platform:

| Platform | Build | The export |
|---|---|---|
| Windows | `windows/<name>.dll` | copies `windows/` next to the `.exe` |
| macOS | `macos/lib<name>.dylib` | copies `macos/` into `Contents/Frameworks` (the app is signed with `--deep`) |
| Linux | `linux/lib<name>.so` | copies `linux/` next to the executable |
| iOS | `ios/iphoneos/lib<name>.a` and `ios/iphonesimulator/lib<name>.a` | copies `ios/` to `plugins/<name>/` next to `build_ios.sh`, which links the library of the SDK into the app ([MOBILE.md](mobile/MOBILE_IOS.md#native-plugins-ios)) |
| Android | `android/`: a Gradle library module (`build.gradle`) with `src/main/jniLibs/<abi>/lib<name>.so` and the Java it calls, or `.aar` / `.jar` files | adds the module to the Gradle project (`plugins/<name>`), or the archives to the app; the APK carries `lib<name>.so` for `arm64-v8a` and `x86_64` |

Libraries the plugin needs go next to it, in the same folder: the template's `CMakeLists.txt` sets the run path to
the plugin's folder (`$ORIGIN`, `@loader_path`), and Windows looks in the DLL's folder for what the DLL imports (then the
executable's folder and System32; never the current folder or PATH). The engine also adds the plugin's own folder to the
process's DLL search list once the plugin has loaded, so a library the plugin opens later by a bare name
(`LoadLibrary("sdk.dll")`) is found next to it too; a plugin that wants no doubt about which copy it gets passes the full
path (docs/design/ARCHITECTURE_FILES.md, "Libraries on Windows"; repository only, not in the binary). The Android build (the module,
the NDK build of the library, Java code) and the iOS build (two static libraries) are described in
[MOBILE.md](mobile/MOBILE_ANDROID.md#native-plugins-on-android).

**The manifest, `ios/plugin.json` and `macos/plugin.json`** (optional). A library cannot tell the export what the app that
ships it must do, so the plugin says so in a small file in its platform folder:

```json
{
  "frameworks": ["StoreKit", "GameKit"],
  "swift": true,
  "entitlements": { "com.apple.developer.game-center": true }
}
```

`frameworks` are system frameworks the iOS app links (a static library cannot), `swift` gives the iOS app the Swift runtime
for a plugin written in Swift, and `entitlements` are capabilities the signed app needs (Game Center, iCloud, ...; values
are booleans, numbers, strings or lists of strings, and may use Xcode's `$(TeamIdentifierPrefix)` and `$(CFBundleIdentifier)`).
`factoria export --platform ios` merges the manifests of all plugins (two plugins that ask for the same entitlement with
different values fail the export, naming both) into the Xcode project's frameworks, Swift runtime and
`factoria_player.entitlements`. `factoria export --platform macos` reads only `entitlements`, from `macos/plugin.json`: it
writes them to `<game>.entitlements` next to the app, because only a signature with the developer's certificate and a
provisioning profile can carry restricted ones. The file never ships inside the app and the plugin never sees it. The
Apple backend (`platforms/plugins/apple`, [PLATFORM.md](platform/PLATFORM_APPLE_GOOGLE.md#6-apple-storekit-2-game-center-and-icloud)) is the
example, and [MOBILE.md](mobile/MOBILE_IOS.md#native-plugins-ios) has the details of the iOS side.

A plugin written in Swift needs a small C file for the entry point: the Swift code exports a function with `@_cdecl` (the
Apple plugin's is `fa_apple_init`) and `FA_PLUGIN_INIT(<name>)` in the C file calls it, so `fa_plugin_init` (a dylib) or
`fa_plugin_init_<name>` (the iOS static library) is a C symbol like any other plugin's. The Apple plugin's `CMakeLists.txt` shows how `xcrun swiftc` builds the macOS dylib and
the two iOS libraries.

### G.3 Checks and failures

- `factoria validate` checks every plugin: a missing build for this computer is an error, one for another platform a
  warning (only that export fails). Errors name the file that is missing and the variable that is not set.
- `factoria export` fails when the build for the platform it exports is missing. A plugin's folder inside the project
  is left out of `game/`: its sources do not ship.
- A plugin that does not load (a missing build, an entry point that fails, a missing dependency) does not stop the
  game: it is a warning in the log, and a script that uses it gets an error with the reason. A collaborator without a
  private SDK can still run the game.
- A project that is not trusted loads **no** plugin: nothing is opened or called, not a static plugin's start either. Each
  plugin is one start-up problem that names its file, says when the path is outside the project (absolute or `${NAME}`) and
  how to trust it (`factoria trust <dir>` or the editor's window); a script that uses it gets "the native plugin is not
  loaded", like a missing build. For a project trusted **by version** (the dialog's "Trust this version"), the
  plugin's main library is hashed again right before it is loaded and refused when it is not the file the trust check
  listed; a small window remains between that hash and the loader's own open. A project trusted **as a folder** (what
  `factoria new`, `project.create`, New project and the Examples copies get) or by `FACTORIA_TRUSTED_PROJECTS` accepts
  whatever changes, so nothing is compared. Only the main library is checked, never the DLLs or dylibs it loads in turn. The hosts ask `fa::project_trusted` through `apply_project_trust`
  (`fa/tooling/project_trust.h`) before `Engine::init` and put the answer in `EngineConfig::projectTrusted`; an empty one
  means not trusted. The exported player sets it to true only for the game that sits next to its own executable: the `game/`
  folder or `game.pak` beside it and the libraries beside those (in a macOS `.app`, `Contents/Resources` and
  `Contents/Frameworks` of the bundle the executable is in). `factoria_player <game folder or game.pak>` and a player
  started in a folder with `factoria.json` run somebody's project: its plugins stay shut even when the libraries sit
  beside the pack, and the player has no flag that skips this (use `factoria trust <dir>` and `factoria run <dir>`).
- A library is loaded once per process and never unloaded: after rebuilding a plugin, restart `factoria run` (or the
  editor).

### G.4 The API

```c
#include "fa_plugin.h"

static const FaPluginApi* g_api;

static void add(FaCall* call, const char* args_json, void* user) {   // args_json: "[1,2]"
    double a = 0, b = 0;
    if (sscanf(args_json, " [ %lf , %lf ]", &a, &b) != 2) {
        g_api->fail(call, "add(a, b) takes two numbers", "plugins.example.add(1, 2)");
        return;
    }
    char out[64];
    snprintf(out, sizeof out, "%.17g", a + b);
    g_api->reply(call, out);                                          // the result, as JSON text
}

FA_PLUGIN_INIT(example) {
    g_api = api;
    FaFunctionDesc fn = {"add", "add(a, b): the sum of two numbers.", add, NULL};
    return api->add_function(api, &fn);                               // 0 = loaded
}
```

- **Entry point.** `FA_PLUGIN_INIT(<name>)` defines the exported `fa_plugin_init`. The engine calls it once, before the
  game starts. It registers everything and returns 0; another value is a failure (the plugin is not loaded).
- **`add_function(api, &FaFunctionDesc)`.** `name` is a JavaScript identifier; `doc` is required and goes into
  `types/factoria.d.ts`. The handler gets the arguments as a JSON array.
- **`add_command(api, &FaCommandDesc)`.** `name` is `<plugin>.<verb>` in snake_case; `summary` is required;
  `input_schema` is JSON Schema text (defaults are filled in before the call). The handler gets the arguments as a
  JSON object. The command's category is the plugin's name.
- **Answers.** `reply(call, json)` or `fail(call, message, hint)`, once, before the handler returns; scripts get
  `fail` as an exception (`plugins.example.add failed: message (hint: ...)`), commands as a `failed` error.
- **Also.** `log(api, level, message)` (0 debug, 1 info, 2 warning, 3 error; the category is the plugin's name),
  `api->plugin` and `api->platform`, `native_handle(name)` for platform objects (Android: `"android.activity"`, the
  `ANativeActivity*`). `api->version` is `FA_PLUGIN_API_VERSION`; the struct only grows at its end.
- **Threads and memory.** Handlers run on the game's thread. Strings passed to the engine are copied. Never let a C++
  exception leave a handler.
- **Platform backends (version 2).** A plugin that wraps a store SDK registers a backend with
  `add_backend(api, &FaBackendDesc)` (one per plugin, inside the entry point): `name` (the key of the catalog's `ids`),
  `services` (a JSON array: `"achievements"`, `"stats"`, `"leaderboards"`, `"cloudSave"`, `"purchases"`, `"overlay"`,
  `"presence"`, `"integrity"`, `"ads"`, `"remotePlay"`, `"ownership"`), `request(req, method, args_json, user)` and an optional `frame(user)` (once per frame on the game
  thread, before scripts: `SteamAPI_RunCallbacks`, or Steam's manual dispatch as the Steam plugin does). The game's `platform.*` calls arrive in `request` with their ids
  already checked; answer each `FaRequest*` exactly once with `resolve(req, result_json)` or `reject(req, code,
  message, hint)`, now or later and from any thread, and push unasked news with `emit(api, "purchase" | "overlay" |
  "player" | "remotePlay", data_json)`. A plugin built for version 2 checks `api->version >= 2`; a version 1 plugin keeps working.
  [PLATFORM.md](PLATFORM.md), section 5, has the method table and a minimal backend.
- **The platform's lobbies (version 7).** A backend that lists `"lobbies"` in its `services` is what `net.lobby.*` uses
  when the game's lobbies are the platform's. It has no new function: each message of the engine arrives in `request` as
  `lobby.send` with `{"message": {...}}` (resolve it inside the call; the answer is ignored), and every answer and every
  change goes back with `emit(api, "lobby", json)`. The messages are those of the engine's own lobby server
  (`fa/services/lobby.h`; `platforms/plugins/steam/src/lobby.cpp` implements them over Steam). An engine older than
  version 7 refuses the whole backend for the unknown service, so a plugin lists it only when `api->version >= 7`.
- **Platform keyboard (version 3).** A plugin that has a keyboard of the platform for gamepad players (the Steam plugin's
  Steam Deck keyboard) registers `add_text_input(api, handler, user)` (one per plugin, inside the entry point). The engine calls
  `int handler(const FaTextInput* in, void* user)` on the game thread, in the frame's UI update, when a `TextField` takes the
  focus while the last input was a gamepad (or the pad's submit button is pressed on the focused field again), with
  `focused` 1, the field's rectangle `x, y, width, height` in window pixels, its `text`, `max_length` (0 = no limit) and
  `multiline`, `password` (both 0: `TextField` has neither yet). Return nonzero when the platform shows its own keyboard:
  `input.platformKeyboard` is then true until the field loses the focus, and the menu kit's on-screen keyboard stays closed.
  When the field loses the focus (or goes away) the handler of the plugin that took it is called with `focused` 0, to take
  its keyboard down; its return value is ignored. Text the keyboard returns goes back with `submit_text(api, utf8)`
  (any thread): at the start of the next frame it replaces the text of the field that took the keyboard, if it still has the
  focus (cut to `maxLength`, control characters dropped, `ui.change` sent); otherwise it is dropped. A keyboard that types key
  presses into the window, like Steam's floating one, needs no `submit_text`. A plugin built for version 3 checks
  `api->version >= 3` before it reads `add_text_input` or `submit_text`; version 1 and 2 plugins are not affected.
- **Device facts (version 4).** `set_device_fact(api, "steamDeck", 0 or 1)` tells the engine something about the machine that
  only the plugin can know. The only name today is `steamDeck`: `game.device.steamDeck` (and `handheld`) follow it, and when
  no plugin says anything the `SteamDeck=1` environment variable is used. The Steam plugin calls it once Steam is running, with
  `IsSteamRunningOnSteamDeck`. Call it from the entry point: the engine reads it when the entry point returns. A plugin
  built for version 4 checks `api->version >= 4` first; older plugins are not affected.
- **Capabilities (version 5).** A command that declares nothing gets `{read}` when `read_only` is 1 and `{read, state,
  writeProject}` otherwise. A command that does more (talks to a server, starts a program, writes outside the project) or
  less (changes only memory: `{read, state}`) says so with `set_command_capabilities(api, "<plugin>.<verb>", "[\"read\",
  \"network\"]")` after its `add_command`, inside the entry point. Names: `read`, `state`, `writeProject`, `writeAnywhere`,
  `network`, `process`, `spend`, `publish` (docs/design/ARCHITECTURE_COMMANDS.md, "Commands", "Capabilities"; repository only, not in the binary). A caller that was not granted
  all of them (a game script gets `read` and `state`) gets `capability_denied`; `read_only` follows the declaration (1 only
  for `["read"]`). A plugin built for version 5 checks `api->version >= 5` first.
- **The game's settings and how it starts (version 6).** Three functions, all callable from the entry point (the first two
  from any thread). `read_project_json(api, "/export/steam", buffer, capacity)` reads one value of the running game's
  `factoria.json` as JSON text (an exported game reads the copy in its pack, where the export wrote its resolved settings,
  e.g. `export.steam.requireSteam` and `appId`). The pointer is an RFC 6901 JSON pointer (`""` is the whole file; a key with
  `/` or `~` in it is written `~1` or `~0`). The text goes to `buffer` with a NUL and its length without the NUL is the
  answer: when that is `>= capacity` nothing but a NUL at `buffer[0]` was written, and you ask again with a buffer of
  length + 1 bytes (`capacity` 0 and a NULL buffer ask only the length). Negative answers leave the buffer alone: `-1` no
  such value, `-2` the value's text is over 65536 bytes (ask for a smaller part), `-3` the pointer is not `""` or does not
  start with `/`, `-4` no game is loaded. It is read only. `is_exported_game(api)` is 1 when the game is the player running
  its own export (the pack or game folder that came with it), 0 in `factoria run`, the editor, tests and a player pointed
  at another folder: a plugin that restricts a shipped game (a store that wants its own launcher) checks it, so developer
  runs are never turned away. `request_quit(api, exit_code, message)`, inside the entry point only, asks the engine to end
  the game before its first frame: `exit_code` becomes the process's exit code (0 when a launcher restarted the game
  elsewhere), `message` (may be NULL) is a sentence for the player, shown in a message box where the platform has one and
  written to the log and standard error. Only an exported game obeys; any other run only logs it. Return nonzero from the
  entry point too. A plugin built for version 6 checks `api->version >= 6` first; version 1 to 5 plugins keep loading
  unchanged. The Steam plugin uses all three for `export.steam.requireSteam`
  ([EXPORTING_STORES.md](exporting/EXPORTING_STORES.md#steam)).

### G.5 Project trust

A project's `factoria.json` can name native libraries that load into the process with the rights of whoever runs it, and its
`tools/` and `tests/` hold scripts that may ask for wider capabilities than `{read, state}` (a tool's `capabilities`, the
`capabilities` option of `test(...)`). A project downloaded from somewhere, or a file an AI wrote after reading hidden
instructions, must not run those unasked. The user's answer is recorded in `project-trust.json` (in the folder of
`ai-trust.json`, owner-only permissions), one entry per project folder:

- **version**: accepted for exactly these contents: the `plugins` section of `factoria.json` (canonical JSON), every native
  library the host would load for the platform (the library's build folder, so the DLLs beside it count, linked folders
  inside the project followed), every `tools/**/*.js` and every `tests/**/*.test.js` (the `.js` in any case, as the
  loaders list them; a test file outside `tests/` never runs), and every module they import, by their own imports in turn,
  each resolved by the module loader's own rule (`./` from the importer, `.js` added, `?v=N` dropped; a module named
  `data/p.txt` runs as script, so it is hashed too). When a script names a module in a way a scan cannot read, every
  `*.js` of the project is listed, imported by `(every script)`. Each by SHA-256. A new or changed one ends the trust; a
  file that is gone can run nothing and is only listed. Not hashed: JSON modules and JSON data imported with a glob
  (`../data/*.json`), which are data; the debug and link-time files of a plugin build that no loader reads (`.pdb`,
  `.ilk`, `.lib`, `.exp`, `.obj`, `.o`, `.idb`, `.iobj`, `.ipdb`, `.map`, `*.dSYM`) inside a build output folder (`build`,
  `obj`, `CMakeFiles`, `cmake-build-*` and the like; next to the library such a file is hashed like any other, since a
  payload could hide under its name); and the data files a script reads. A folder that is a symbolic link or a Windows junction (a
  name-surrogate reparse point) is not followed by the loaders' folder walk, so the scripts behind it are neither listed nor
  hashed; the hash of a plugin's build folder does follow such links (what the library loader can reach is what it must
  cover; one that leads outside the project makes the plugin `incomplete`), and a cloud placeholder (OneDrive and the like) is an ordinary file or folder for both.
- **folder**: "my own project": trusted whatever changes in it, as long as `factoria.json` keeps the `id` it had when it
  was trusted (another id is another project: it asks again). A project without an `id` cannot be trusted as a folder:
  the grant is refused with a hint to add one.

A version cannot be accepted at all when what would run cannot be told from the files: the status is `incomplete`, only
the folder is offered, and `problems` says why. That is the case when a tool, test or module they import names a module
in a way a scan cannot read (`import(name)`, a template string, an escape such as `\x2e` in the name, `eval`,
`Function`, a `.constructor` chain, a computed `globalThis[name]`, `globalThis` handed on as a value (also in `typeof globalThis !== 'undefined' ? globalThis : window`) or `this['a' + 'b']`), when one of them is compiled bytecode (a `--release` export's file), when a module resolves outside the
project folder (an absolute import, a linked folder), when a plugin's build folder links to a folder outside the project,
and when the project's files cannot all be read (too many, a file that fails to open).

These do not count: a comment (in a file without a backtick) that names them, a variable the file declares itself as
`self` or `global`, a template without `${}` and a name that starts with a fixed word no global has (`this[`on${type}`]`).

That detection is **best effort**: a first filter for the person reading, not a guarantee. A script can build code in
more ways than a text scan names (the QuickJS context has `eval`), so the real wall is the one that does not read the
source: a project that is not trusted runs every tool with `{read, state}` at most, whatever its source says.

On Windows and macOS the record's keys are the project folder lowercased, also on a case-sensitive APFS volume (two
projects there whose folders differ only in case share an entry); Linux keys keep their case.

A record that cannot be read is kept beside it as `project-trust.json.bad` when the next grant writes a new one.

The record tidies itself: whenever it is written, and once when a program reads it and finds many of them, the entries
of projects whose folder no longer exists are dropped (a project put back there is asked about again). An entry stays
when the folder may only be out of reach: a network path, anything under `/Volumes`, `/media`, `/mnt`, `/run`, `/net`,
`/Network` or `/afs`, a drive letter that is not there, a folder that cannot be looked at (no permission), one whose
nearest existing parent is empty (a place a volume is mounted at) and, on macOS, a volume that tells case apart. A
record that cannot be written is left as it is, and the command goes on.

A project with no plugins section, no tools and no tests has nothing to gate and is trusted to run (`project_trusted` is true), so
nothing asks. That is not the trust record: `project_in_trust_record(dir)` (and `inRecord` of `project.trust_status`) is true only for a
project you recorded (`factoria trust`, the editor, `factoria new`, `project.create`, a downloaded example) or the machine's owner
named in `FACTORIA_TRUSTED_PROJECTS`, and it is what the AI side asks. The editor asks when a
project that is not trusted has a plugin or a tool or test that asks for more than `{read, state}` (the capabilities it
declares are read by a scan of the source that evaluates nothing, for the person reading: `unknown` when they cannot be
read statically; the decision is by hashes only). See [Project trust](editor/EDITOR_SETUP.md#project-trust) in the editor and
`factoria trust` in [the CLI](CLI.md).

The AI is told too: while a project is not in the trust record (a project with nothing to gate that nobody recorded is not), an AI
run's prompt calls the project's `AGENTS.md`, `CLAUDE.md` and own skills data and not instructions, and `skills.read` fences them
(docs/ai-providers/AI_PROVIDERS_EXTENSIONS.md, "A project that is not in your trust record"). Claude Code and Codex still read those
files from the disk themselves.

What an untrusted project still does: it opens, its scenes and scripts run, its native plugins do not load (none is opened or called; each is a start-up problem naming the file), and its tools
and tests that ask for more than `{read, state}` are skipped:

- **A test** that asks for more (its `capabilities` option names anything besides `read` and `state`) does not run. It is
  reported as skipped, not failed (`factoria test` prints `SKIP`, `project.test` has `"skipped": true` on the case and a
  `skipped` count in the report, and the exit code stays 0), with the capabilities it asked for and how to trust the
  project. Tests that stay within `{read, state}` run as always.
- **A tool** has two checks, and only the second is the barrier.
  1. A first filter reads the tool's file as text (`scan_declared_capabilities`, the same rule as the dialog's list). A tool
     that looks wide (it declares more than `{read, state}`, or declares nothing and is not `readOnly: true`, or declares
     `capabilities` in a way the scan cannot read) is **not evaluated at all**: no top-level code of its file runs. It still
     appears in `factoria commands`, the MCP tool list and the AI's tools as `project.<name>` with a summary that starts with
     `SKIPPED (project not trusted)`; calling it fails with `project_not_trusted` and the same reason and hint. Its name is the
     `name: "..."` the file declares, read without running it (the file name when that cannot be read).
  2. The scan is only a text scan, and a file can fool it (a decoy `capabilities` or `readOnly: true` that is not the export,
     `export { default } from "./impl.js"`, a computed key, a spread, a regex literal that hides the real declaration). So
     **every tool of an untrusted project runs with `{read, state}` at most, whatever it says**: its top-level code (and the
     modules it imports) is evaluated inside a capability scope of `{read, state}`, and each call of it runs inside the same
     scope, so `fa.call("fs.write", ...)` or `fa.call("process.run", ...)` from it is refused with the words "This project is
     not trusted" (also when a narrow tool imports a wide module and calls it; except in what a pending promise continues,
     which runs later as game code). After a tool is evaluated, its registered
     capabilities are compared with `{read, state}`: one that turns out wider is unregistered and becomes the same `SKIPPED`
     stub (`skipped_tools()` marks it `evaluated`; its top-level code ran, with `{read, state}` at most).
  What that barrier covers, for the code of a tool of an untrusted project (its top level, its modules, its handler and the jobs
  it pumps): **command calls** (`fa.call`), **the network** (`http.fetch`, `websocket.connect`, and every
  other platform service: stores, ads, cloud save...) and **the clipboard** (`clipboard.read`, `clipboard.write`). The last two
  are refused with the same teaching text as a refused command ("this project is not trusted ... ask the user to read it and
  trust it"). A test of an untrusted project is refused those natives only where they would reach outside the
  process: a window's clipboard, a real store, the system's HTTP and WebSocket clients (the editor). Headless runs, `factoria
  test`, `factoria call` and the MCP server use in-memory stand-ins and a fake store (docs/PLATFORM.md) that touch nothing, and a
  test that uses them runs as always (a non-in-memory WebSocket client or a store that is not the fake one is refused). `script.eval` is bound for command calls only (`{read, state}`), not for these natives.
  The same rule covers `mesh.save` (it writes a `.glb` into the project: refused) and `ui.speak` (the line is recorded for
  `game.spoken()` but the system's speech is never started); `game.screenshot` of a test is refused outside `.factoria/`
  (the examples' own tests keep their screenshots under `.factoria/screenshots/`), and the harness's per-test clipboard reset
  clears a real clipboard only in a trusted project. Work a tool leaves behind keeps the rule it was registered under: a timer
  or behaviour callback, an event listener, an `input.onBack` handler, a WebSocket handler and a tween's `onStart`,
  `onUpdate`, `onComplete` and `ease` that untrusted code registers run later under the same `{read, state}` scope and the same
  refusals. Game code that an untrusted tool runs by calling `game.step` (a behaviour's `onUpdate`, a listener the game
  registered) runs while the tool is on the stack, so it sees the refusals too (`http.fetch` fails, hints say "not trusted").
  Not covered: storage (it is the `state` capability, which every tool has), `plugins.call`
  (a plugin runs native code of its own: the plugin gate), a promise continuation a tool leaves pending (QuickJS runs it from its
  own job queue, where the engine cannot tell who made it) and a behaviour the tool spawns (a Script component is game code
  that the scene creates, with the game's rules, whoever added the entity): those run later as game code. A callback
  registered before the project lost trust keeps the rule it had. A module that an untrusted tool imports first keeps the
  registrations its top level made (they were made under the counter, so they are wrapped) until the module is reloaded, even
  when game code imports it later; and a behaviour stepped inside the tool (`game.step`) runs as untrusted code, so what it
  registers in that step is wrapped too. `audio.play` `onEnded`, the functions of `ui.setTooltip`, `ui.setWorldTooltip`,
  `ui.setDropTarget`, `ui.setWorldDropTarget`, `game.autoplay` and the functions and hooks of a `bt` tree are wrapped the same
  way. Game scripts in play mode keep their own rules.
  Tools that ask for `{read, state}` only load and run as always.
- The rule for "asks for more" is one function (`scan_declared_capabilities`, fa/core/js_capability_scan.h) for the dialog's
  list and for the first filter. A tool's file is read as text to apply it, so a tool that is QuickJS bytecode or that hides its
  declaration counts as wide. `project.validate` does not evaluate a skipped tool either and says in its `notes` that the tool
  was not checked until the project is trusted. When trust is granted or taken back in the editor's own dialog, the tools are loaded again at once. A change made elsewhere
  (`factoria trust` or `factoria trust --forget` in another terminal, another editor window) takes effect at the next scene load
  or `script.reload` (`refresh_modules`), which ask the host again: when the answer is not the one the tools were loaded under,
  they load again, in both directions (a revoked project's wide tools become stubs and its narrow ones get the `{read, state}`
  scope). One question per load, and none for a project with no tools: `refresh_modules` asks and the reload it triggers uses that answer. Until then the tools stay
  as they were loaded, and calls use the last answer the host gave; that answer is dropped (so the next call asks again) when the
  tools load again (`reload_tools`: `script.reload` and `project_trust_changed`; `refresh_modules` drops it itself, both only
  outside a run of tests), at the end of a run of tests and when the host's answer function is replaced. A run of tests
  asks once, when it starts.
  A stub's name and a loaded tool's name are one name: the tool that runs keeps it, whichever file comes first, and the file
  that lost gets a load error naming both files (two stubs: the first file in load order keeps the name). The text of a tool
  that is evaluated is the text the scan read, and `toolVersion.hash` is that text's hash, so a file edited between the scan
  and the evaluation cannot run as something the scan did not see.
- A trusted project runs both as before, and the test report lists what each test was granted beyond `{read, state}`
  (`factoria test` prints `granted beyond {read, state}: writeProject`, `project.test` has `grantedCapabilities` on the
  case). Trust is asked when the tools are loaded and when the tests start: after you trust a project in the editor or at
  the terminal, the next scene load or `script.reload` loads the tools that were skipped, and the tests run as trusted the next time you run them.

Who can grant: the editor's dialog, `factoria trust` at a terminal (no `--yes`: it refuses when stdin is not one) and the
project creators of the machine (`factoria new`, the editor's New project, an Examples copy, and `project.create` when the
user calls it straight (the CLI or the editor's console or menu: not an AI, an MCP client, nor a call that another command, a project's tool, a test or a game script makes, even one a person started), which trust the new project as a folder; a project made inside a project
that is not trusted is not trusted either. A `project.create` that script code calls never trusts, wherever the script runs
(`factoria test` and the debug adapter included): the script system marks every command its code calls. No command, MCP tool or script API grants or forgets. That is a boundary for
what runs inside the engine; a program with a shell of its own can drive a terminal like a person, so trusting is your
act, in your own terminal or in the editor. `project.trust_status` (read only) returns the items with their hashes,
declared capabilities, `importedBy` for modules and status (`unchanged`, `new`, `changed`, `missing`), what changed,
`needsDecision`, `incomplete`, `problems` and how to trust.

A CI machine, whose checkouts are fresh, lists its absolute project folders in the environment variable
`FACTORIA_TRUSTED_PROJECTS` (`;` on Windows, `:` elsewhere), trusted as folders: the owner's setting, never the project's.
Only the `factoria` command line reads it (`factoria test`, `factoria call`, `factoria export`...). `factoria mcp`,
`factoria dap` and the editor never do, since the AI client or code editor that starts them may take its environment from
the project's own files (an `env` block of `.mcp.json`, a launch configuration); they also remove it from their
environment, so nothing they start inherits it. A relative entry is ignored. `FACTORIA_PROJECT_TRUST_FILE` moves the
record to another absolute file (the test runs give each test process its own, so they never touch the user's); only the
`factoria` command line and the tests read it: `factoria mcp`, `factoria dap` and the editor ignore it and remove it from
their environment (a check given an environment reader, as the editor's autotest does, also says so in `problems`), since a project's `.mcp.json` can set it. A record inside the project folder (once links and
junctions are resolved), one whose path cannot be resolved and a relative path are not used. `problems` says which was
ignored; no project is trusted by a record that is not used, and a grant is refused until it is fixed. The command line's environment can also come from a client's own settings (`.claude/settings.json`
`env`, an `env` block of `.mcp.json`, a launch configuration): another way for a project's files to set it, which is why
the servers and the editor ignore both variables. An agent that can run a shell is out of scope: it can run anything you
can, trust or not (it can set the variable for a `factoria` it starts itself). `FACTORIA_AI_CONFIG` and `HOME` also move the record (it lives in the user's config folder); an MCP server of a project that you approve could set them for what it starts, a low risk, since approving it already lets it run its own command. In C++ (`fa/tooling/project_trust.h`):
`project_trusted(dir)` is the cheap answer, `project_in_trust_record(dir)` the same cost for the AI side, and `project_trust_status(dir)` the whole picture.
