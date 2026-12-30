# Exporting a game, page 1 of 6

Part of [Exporting a game](../EXPORTING.md) (the entry page lists every page).

## What is shipped (and what is not)

Everything in the project except: `.factoria/`, every dot-file or dot-folder
(`.git`, `.mcp.json`, `.gitignore`), `build/` (earlier exports), `tests/`, `tools/`, `types/`,
`node_modules/`, `ENGINE_FEEDBACK.json` (the file named by `feedbackFile`) and its `.archive.json` next to it,
`scripts/autoplay.js` (the bot `play.auto` runs, [SCRIPTING](../scripting/SCRIPTING_TESTS_TOOLS.md#the-bot-gameautoplay); `tools/`, `tests/` and `scripts/autoplay.js` are matched in any capitalization), `AGENTS.md`, `CLAUDE.md`, `REVIEW.md` (the note the AI reviewers read first), `DESIGN.md` (the look of the game, read by `ui.lint`), `jsconfig.json`, the project's own top-level `README.md` (documentation for whoever works on the
game; any capitalization), a top-level `steam_appid.txt` (the development app id of the
[Steam backend](../platform/PLATFORM_BACKENDS.md#steam-steamworks): a game started by Steam gets its app id from Steam), the folder of a native
plugin that lives inside the project (its build is shipped instead, below), and the output folder itself. In any folder, two more: `.abc`
files (Alembic sources, any capitalization; a game loads what they import to,
[geometry caches](../assets/ASSETS_GEOMETRY_CACHE.md)) and the `<file>.fa-tmp<pid>_<n>` leftovers of a write that was killed. Your project is never modified; the feedback file stays in the
repository. Those are the files no game reads, on every platform and with or without `--release`; the list is also the comment of
`fa/tooling/export.h`. Only the TOP-LEVEL `README.md` is left out: a `README.md`, `CREDITS.md` or `LICENSE` deeper in the project, or a data
file of any kind, ships, because a game may load it. That includes the files a glob import
(`import tables from "../data/dialogue/*.json"`, [SCRIPTING](../SCRIPTING.md#imports)) lists: keep them outside `tests/`, `tools/`
and `export.exclude`, or the exported game finds fewer files than the project does.

The project's own commands live in the modules under `tools/`, subfolders included (`project.<name>`), so a shipped game has none
of them. An export warns when a shipped script calls one with a literal name (`fa.call("project.scatter_gems", ...)`): the call would
fail in the game. Move what the game needs into a module under `scripts/` and import it from both the tool and the script. A name
built at run time is not found by the warning.

**A shipped script calls only commands the player has.** The exported player has the engine's runtime commands (the ones
`scene.spawn`, `game.state`, `vfx.play`, `tilemap.generate`, `scene.place_ascii`... belong to) and the commands of the game's native
plugins; it does not have the commands that only developer tools use (they write project files or author assets: `scene.format`,
`prefab.save` and every other command that lives in `tools/authoring`, `anim.*` and `mesh.*` among them once they have moved there; the editor, the
CLI and MCP have them).
`fa.call` with such a name fails when the game runs, so the export reads every shipped script (`scripts/` and any other `.js` that
ships, not `tools/`, `tests/`, `scripts/autoplay.js` or what `export.exclude` leaves out) and **stops** on each literal
`fa.call("<command>")` of a command that is not the player's, before it writes anything (a `dryRun` finds it too, and so does the
web export of `factoria serve`, which plans the export first). The error lists up to eight calls, each as `file:line:column`, the command,
"this command is for the editor, the CLI and MCP (authoring); the exported player does not have it", and what to do instead: the JS
way where there is one (`mesh.*` is the `mesh` API of `"factoria"`, `anim.*` clips are assets that the entity's Animator plays,
`scene.import_ascii` is `scene.place_ascii` at play time), or "do it before you export" for `prefab.save` and `scene.format`. A
name that matches no command at all gets "did you mean" when one command is close, and `factoria call docs.commands` lists them. The names a native plugin registers
(`<plugin>.<verb>`, for each plugin `factoria.json` declares) count as the player's. Only a string literal is checked
(`fa.call("scene.format")`, in either quote style): a name built at run time (`fa.call(name)`, `fa.call(prefix + ".format")`) or a
call inside a comment or a string is not, and it still fails in the game if the player lacks it. `factoria validate` reports the same
calls as warnings, in the scripts the export ships, so you see them before you export. The editor's Export panel plans every
platform again as you work (at most every two seconds) without reading the scripts each time: it keeps the last result for ten seconds, and drops it
at once on a save, a project reload, an export or a changed `factoria.json`, so a script edited outside the editor shows up
within ten seconds or when the panel is opened again (an export, `dryRun` and `factoria serve` always read the scripts).

**Dot-folders never ship** (`.git`, `.factoria`, `.github`, `.vscode`, a `.cache` of your own): anything whose name starts with a dot is
left out at every depth, so a game must not keep data it loads in a folder like `.data/`. Rename the folder
instead. To leave out more, list project-relative globs in `export.exclude` of `factoria.json`:

```json
{ "export": { "exclude": ["store/**", "levels/*.tmx", "notes"] } }
```

`*` matches inside one folder, `**` crosses folders, `?` is one character; a glob that names a folder leaves out everything in
it. The globs apply to every export (the game folder, `game.pak`, web, Android, iOS) and are added to the list above. Paths are
project-relative with forward slashes and may not leave the project. `factoria validate` checks them: a glob that matches no
file is a warning (probably a typo), one that matches the main scene is an error. Your project is never modified.

Audio import settings (`assets.json`, [ASSETS.md](../ASSETS.md)) act at export time: a WAV with `convert: "qoa"` ships as
`<path>.qoa` (the engine plays that twin when the original is missing; the converted file is cached in
`.factoria/export-cache/<platform>/audio/`, so only changed sounds are encoded again), and the shipped `assets.json`
carries the measured loudness (`analysis`) of every sound with `normalize` on, so the game never measures at run time.
A conversion that cannot be done (more than 8 channels) leaves the file as it is and adds a warning to the report.

Custom materials (`*.material.json`) ship compiled, because a game has no shader compiler: the export compiles each one
for the shader dialects of the platform (Windows `hlsl5`, Linux `glsl430`, macOS `metal_macos`, iOS `metal_ios` and
`metal_sim`, Android and web `glsl300es`) and ships `materials/water.material.json.<dialect>.shader` next to the material;
the GLSL snippet the material names (`shaders/water.surface.glsl`) is not shipped. This needs sokol-shdc, which the
factoria downloads carry next to `factoria` ([The shader compiler](EXPORTING_SETUP.md#setting-up-this-computer)), unless
`.factoria/shader-cache` already holds the compiled shaders. A
material that does not compile stops the export with the errors `factoria validate` lists (file, line, column, the line
quoted, a hint). The report's `materials` lists the materials that shipped. How to write a material: [SHADERS.md](../SHADERS.md).

The export adds two files of its own: `.factoria-export` at the top of the export folder (next section) and
`FACTORIA_NOTICES.txt` ([License notices](#license-notices)). An Android export also leaves out the keystore named by
`export.android.signing` when it lives inside the project (a warning says to keep it outside the repository): a signing
key must never end up in the assets of an APK.

### Textures

Textures are the one thing an export changes instead of copying (import settings `compression` and `atlas` in
`assets.json`; [ASSETS.md](../assets/ASSETS_IMPORT.md#textures) has the details):

- **Android, iOS and visionOS exports** compress every PNG to a GPU-ready KTX2 file (UASTC, Basis Universal): the export ships
  `assets/hero.png.ktx2` in place of `assets/hero.png`, and the game, which keeps asking for `assets/hero.png`, loads the
  twin and uploads it to ASTC, ETC2 or BC7 depending on the device, falling back to RGBA8 when needed. Video memory
  for textures drops to a quarter. **Desktop exports** ship PNGs (set `"compression": "uastc"` in
  `defaults.texture` to compress them too).
- With `render.textureStreaming.enabled` in `factoria.json`, a picture that would ship as PNG or JPG and is larger than 64
  pixels ships as an uncompressed KTX2 with its mip levels instead (`assets/hero.png.ktx2`, each level packed with zstd:
  no pixel changes), so that the game can read one level at a time ([ASSETS_STREAMING.md](../assets/ASSETS_STREAMING.md)).
- A virtual texture (import `virtual`: on, a picture over 8192 x 2048 pixels, a tile set) ships as its page file,
  `assets/ground.png.fvt`, in place of the picture or of its tiles; compressed as above where the export compresses
  ([ASSETS_VIRTUAL_TEXTURES.md](../assets/ASSETS_VIRTUAL_TEXTURES.md)).
- With `render.meshClusters` in `factoria.json`, a desktop export also packs the cluster file of each model that can have
  one, `assets/models/scan.glb.fclu`; web and mobile builds leave them out
  ([ASSETS_MESH_CLUSTERS.md](../assets/ASSETS_MESH_CLUSTERS.md)). Nothing draws them yet.
- Textures with the same `atlas` group are packed into `assets/atlases/<group>.png` (several pages when they do not fit)
  and the shipped `assets.json` records where each went (`packed`); the original PNGs are not shipped.
- Encoding is cached in `.factoria/export-cache/<platform>/` (never shipped), so only the first export is slow. A texture
  that cannot be converted ships as a PNG with a warning; the export never fails because of it.
- `.exr` and `.hdr` pictures (HDRI skies, lightmap and probe pages, textures of linear values) travel as they are: no
  KTX2 twin and no atlas. A playable ad packs them too, although the small player reads neither: the export warns about
  them, and `export.exclude` removes them.

### Meshes

A `.glb` or `.gltf` model is rewritten in the export, never in the project, with two standard glTF extensions that any glTF
reader of this engine (and gltfpack's tools) understands. Both steps are `auto`, `on` or `off`:

```json
{ "export": { "meshes": { "quantize": "auto", "compress": "auto" } } }
```

| Step | What it does | `auto` |
|---|---|---|
| `compress` | `EXT_meshopt_compression`: vertex and index streams through the meshoptimizer codecs. Lossless: the vertices and triangles are the ones of the source. | every platform |
| `quantize` | `KHR_mesh_quantization`: static positions as int16 across the mesh's bounding box (one scale for the three axes, so normals keep their direction, and an offset per axis; the node puts them back), normals as 8 bit octahedral vectors when `compress` is on (int16 normalised without it, a smaller error), UVs as unorm16, colours and skin weights as unorm8. Loses a little: a position is off by at most half of `largest extent / 65535` on every axis (a thin mesh next to a long one gets fewer steps), a normal by about half a degree with `compress`. | android, ios and web (not windows, macos, linux) |

- A model's own `import` settings in `assets.json` beat the project's: `{"assets": {"assets/models/tree.glb": {"import":
  {"quantize": "off"}}}}`, or `defaults.model` for every model. A value that is not `auto`, `on` or `off` is a warning and the
  project's setting is used. `export.meshes` is one setting for every platform; `auto` is what changes with the platform.
- Where `quantize` does not act (the report's `notes` say which): a skinned mesh (a node transform does not apply to a skin), a mesh
  with morph targets, an instanced mesh and a mesh no node shows keep float positions; a position that is NaN or infinite
  keeps them too; UVs or colours outside 0..1 and normals or tangents that are not unit length stay floats; a primitive
  whose weight sets differ from another primitive's that shares them keeps its weights. Skin weights are normalised to add up
  to one across all the WEIGHTS sets of a vertex. Where it adds a node: a mesh on a node with children, with animation (also
  a pointer animation) or that is a joint or the skeleton root of a skin gets a child node of its own that carries the scale
  and the offset (the node itself keeps its transform).
  Physics colliders and occlusion read the shipped positions, so they are the quantised ones.
- A `.gltf` keeps its name and its `.bin` keeps its name. A `.bin` that two `.gltf` files use, a `.gltf` with more than one buffer,
  a file that already has either extension, and a file under 4096 bytes ship as they are (a warning says why when it is a
  problem). A file that cannot be read ships as it is with a warning; the export never fails because of a model.
- The result lists every rewritten file with `bytesBefore` and `bytesAfter` (`geometry.files` in the JSON, a `Models:` line in the
  text). Each row also has `loadMsBefore` and `loadMsAfter`: the median CPU time, in milliseconds, of decoding the project's copy
  and the shipped copy with the engine's glTF reader: each copy is decoded up to 5 times, and the repeats stop once they would add
  up to more than about a second of CPU, but the first decode of each copy always runs, so a model costs at least two decodes
  (a model that takes 3 s to decode adds about 6 s to its first export). They are measured on the machine that exports, from the
  CPU time of the exporting thread and not the wall clock, so another machine gives other numbers, and a model that decodes
  faster than the clock's step reads `0`; the text says "on this machine" next to them. A measurement that failed is made again
  by the next export. The `Models:` line adds the total and one line per REWRITTEN file, the most bytes saved first
  (`assets/models/rock.glb: 1.2 MB -> 410 KB (-66%), load 3.1 ms -> 1.4 ms on this machine`); the editor's Export panel and its
  "Copy report" list the same rewritten files under "Models" (the notes of a row are its tooltip), and a model the export left as
  it was has a row in `geometry.files` of the JSON only. The measured numbers are kept with the cached file, so a second export does not measure again.
  The shipped file is cached by the source's content in `.factoria/export-cache/<platform>/` (the platform is part of the
  path), so only the first export of a model is slow; the output is the same bytes on every machine.

### Size of the player

Every game of a platform ships the same prebuilt player (that is what lets a game export without a compiler), so it
carries the whole engine: 2D and 3D, physics, audio, networking, UI. Code a game never calls costs disk space only: it is
not run and allocates nothing. The linker drops the functions and data that nothing reaches: `-dead_strip` on macOS and iOS,
`--gc-sections` on Linux (with every file compiled into its own sections), the NDK's default `--gc-sections` on Android,
`/OPT:REF` with MSVC on Windows, and Emscripten's own removal on the web. These sizes are examples, not promises: they
were measured on the dates and versions named here and grow with the engine (check the size of the `factoria_player` of
your own download):

| Player | Size |
|---|---|
| macOS arm64, Release, without symbols (2026-10-26, M29 engine) | 9.1 MB (10.2 MB before `-dead_strip`) |
| Web, `factoria_player.wasm`, Emscripten 6.0.10 (2026-10-26, M29 engine) | 8.0 MB, 3.0 MB with gzip (6.8 MB and 2.7 MB in v0.2.0) |
| Windows x64 (v0.2.0) | 8.1 MB |
| Linux x86_64 (v0.2.0, before `--gc-sections`) | 13 MB |

Link-time optimization (LTO) saved 0.1 MB more on macOS and is not used: it changes which code is inlined across
modules, and the engine keeps its floating-point code identical on every platform. For most games the assets weigh more
than the player; [Textures](#textures) and `export.exclude` are where an export gets smaller.

## Nothing private in the pack

Before it writes anything, `project.export` (and `factoria export`) scans the files it is about to ship, for every
platform, and `factoria validate` reports the same findings before any export (as warnings, because it does not know what
kind of export follows). Two kinds of finding:

- **Secrets**: PEM and OpenSSH private keys, AWS, GitHub, GitLab, Slack, Stripe (live) and Google API keys, `sk-` AI keys,
  `api_key` / `secret` / `token` / `password` assigned a long random-looking string, any other 40 to 128 character token
  that looks random (Shannon entropy), and the files that exist to hold credentials: `.jks`, `.keystore`, `.p12`, `.pfx`
  (also a Java keystore by its first bytes), `.p8`, a DER private key (PKCS#8, RSA or EC) in a `.key` file (a `.key` with PEM text is found by the PEM header; any other `.key`, such as a Keynote
  presentation, is not a finding), `id_rsa`-style private keys (`id_rsa`, `id_ed25519`, `id_rsa.bak`; never the `.pub`), `.mobileprovision` and `.env` files.
  In a `--release` export a secret is an **error** and nothing is written. In a development export it is a warning.
  The project's own `storage.encryptionSecret` (`factoria.json`) is a secret of this kind **unless the export moves it out of
  the pack**: a release export with `export.protect` `encrypt` or `sign` writes it into the player binary's slot, takes it out of
  the pack's `factoria.json` and does not report it ([EXPORTING_DESKTOP.md](EXPORTING_DESKTOP.md#protecting-the-game-files)). Without
  protection (or in a development export) it stays in the pack and the scan reports it: a warning in a development export, an
  error in a release one.
- **Source art**: the files of art, 3D and music tools that no game reads (`.psd`, `.aseprite`, `.blend`, `.kra`,
  `.vrm`, `.pmx`, `.pmd`, `.vmd`, `.xcf`, `.flp`, `.als`, `.rpp`, `.logicx`, `.ptx` and similar; `.ai`, `.ase`, `.max`, `.ma`
  and `.mdp`, which other programs also use, only when the file's first bytes say it is that format). The import produces
  the PNG, glTF, clip or WAV the game loads, so the source only adds weight and shows how the work was made. It is a
  **warning** in every export.

Every finding names the file, the line, the rule and a masked excerpt (the first four characters and the length, never the
secret), says why it must not ship and gives the line that fixes it: leave the file out with `export.exclude`,

```json
{ "export": { "exclude": ["art/hero.psd"] } }
```

or, when the finding is not a secret (a hash, an id, a public test key) or the source art ships on purpose, accept it with
`export.secretScan.allow`: a glob (every rule) or `{path, rule}` (the rule name is in the message). Like `export.exclude`,
the globs are case-sensitive:

```json
{ "export": { "secretScan": { "allow": [{ "path": "data/ids.json", "rule": "high-entropy-string" }, "docs/**"] } } }
```

There is no switch that turns the scan off. A real secret that reached a shipped file is in every copy of the game: rotate
it at its provider, then keep it out of the project (read it at run time from the player's machine or your server).
`google-services.json` and `GoogleService-Info.plist` are meant to ship in apps: their API keys are not findings, only a
private key pasted into them is.

The scan reads text files in 1 MiB chunks (a long line is joined across the cut, so a secret on a chunk boundary is
seen) up to 32 MiB of text in all, and keeps at most 200 findings of each kind (secrets and source art count apart, so many
source files never hide a secret). The 32 MiB are spent on script sources first (`.js`, `.ts`, `.lua`, `.py`, `.cs` and everything under `scripts/` and
`plugins/`), then on every other file up to 1 MiB, and last on the files over 1 MiB (`scripts/` and `plugins/` match whatever their case, and a script over 1 MiB is still
read before any data file), so what a cap leaves unread is a big data file, never a script. UTF-16 text is read as text only when it starts with
a byte order mark; the letters are taken from its low bytes, so non-ASCII characters are read approximately (enough for
keys and tokens, which are ASCII) and a UTF-16 file without a mark is treated as binary and looked at by name only. Every
other file (a video, a texture, a model, a pack) is looked at by its name and its first bytes only, so a 2 GB file costs
nothing. When a cap stops the scan, a warning says so and names the files that were not read to the end, in
`project.export` and in `project.validate`, including those of a `--release` export, which still fails on every secret found
before the cap: a release that passes with that warning has not checked those files.

The random-token rule (`high-entropy-string`) looks at a token in quotes, after `=` or `:`, after `- ` in a list or after
`Bearer`, `Basic` or `Token`, and judges it by the name of its key (the word before the `:` or `=` that precedes it), not
by the rest of its line (a minified file is one line). It ignores public material it would otherwise mistake for a secret: the lines of a `-----BEGIN CERTIFICATE-----`
(or any non-private PEM) block while they are base64 rows (an unclosed `BEGIN` ends at the first row that is not base64; in PGP armor the blank
line and the `Version:` headers stay in the block and the `=AbCd` checksum line ends it);
`sha512-...` integrity hashes; values of a key whose last word (the name is split on camelCase, `_`, `-` and `.`) is
`hash`, `digest`, `checksum`, `integrity`, `base64` or `h1`, unless a word of the name is `key`, `secret`, `token`,
`password`, `private`, `auth` or `credential` (`contentHash` is skipped, `apiKeyBase64` and `keyHash` are not), and `h1:`
values (go.sum); the base64 of a `data:` URI; and wrapped base64: a run of at least 3 bare rows of base64 of the same
width (60 to 80 characters, nothing else on the line) that ends with a shorter row, a row with `=` padding or an `-----END ` line, or that follows a line ending in `base64,`
(a `data:` URI broken into rows). A list of keys of
the same width, one per line (`openssl rand -base64 48`), has no such end and is scanned; but a list of 3 or more keys of
one width that ends with a shorter base64 line cannot be told from wrapped base64 and is not reported. `=` counts as
base64 only as one or two padding characters at the end of a row, so `key=<token>` is not a row. A run of rows that starts like a
DER private key body is a private key even without its `BEGIN` and `END` lines: a first row starting with `MC4CAQAw` is
enough, the other key shapes (`MII` + three characters + `IBA`, which an X.509 certificate does not have, `MIG` or `MIH` + one character
+ `AgEA` or `AgEB` (P-256, P-384, P-521), `MHcCAQEE`, an encrypted PKCS#8 `MII...BgkqhkiG9w0BBQ`) need one more row, and the
body of an OpenSSH key (`b3BlbnNzaC1rZXktdjE`) is enough alone. A private key in DER on one line (`"privateKey": "MIIEvQIB..."`,
an Apple `.p8` pasted into a value) is found by the same start when the token has at least 40 characters. Tokens that are not secrets and are skipped: an alphabet (every
character different, or 8 ascending characters in a row: a base64, base62 or nanoid alphabet, the glyphs of a bitmap font) and base64 that
starts like zlib, gzip or zstd data (`eJw`, `eJx`, `eJy`, `eJz`, `eNo`, `eNp`, `eNq`, `eNr`, `eF4`, `eF5`, `eF6`, `eF7`, `eAE`, `eAF`, `eAG`, `eAH`, `H4sI`, `KLUv`: the layers of a Tiled map; a token that
starts with `eJa` is still scanned). A JSON Web Token (`eyJ...`) is judged by its
payload: with role `service_role` it is always a finding; with role `anon` (the anon keys of Supabase and Firebase are public on
purpose), never; any other (a session token, an Apple MusicKit or App Store Connect token) is a finding after `Bearer` or as the
value of a secret's name. A secret's
name (`api_key`, `API_TOKEN`, `SECRET_KEY`, `clientSecret`...) also finds an unquoted value (YAML, `.ini`, `.env`, `export X=...`
in a shell script) that ends the line or is followed by a space, a tab, `\r`, `#` or `;`, has no `.`, has a `_` or `-` only when it looks random
(upper case, lower case and digits, or a known prefix such as `sk_live_`, `ghp_`, `npm_`, `shpat_`, `dop_v1_`, `pypi-` or
`github_pat_`; a short prefix (`key-`, `hf_`, `sk-`, `AKIA`) counts only when the rest has that token's length and characters;
`sq0` and `xox` only check the minimum length and the shape of the start; `sq0` also allows at most one `-`). A value,
quoted or not, is a game's identifier and not a secret when it has at least three segments between `_` or `-`, at least
one separator per sixteen characters and 60 % of the segments shaped like words (a word, or two or more CamelCase words
of up to 24 characters in all; each CamelCase word has at least two lower case letters, so `AbCdEf` is not one:
`Hidden_Room_Level01_Door`, `UI_MainMenu_PlayButton_01`; a base64url token has a separator every ~32 characters), or
when it is three or more PascalCase / camelCase words (`DoorKeyGoldLevel01Cabinet`), unless it has a known prefix.
Exception: the value of a name that ends in `password`, `passwd`, `passphrase` or `secret` (`secret_key` and `secretKey`
do not end in `secret`, so they are not exempt), quoted or not, is not taken for an identifier when it has the shape of a
pass phrase: words, then at most a number. The words are all lower case or all with a capital, between `-` or `_` (and
`.` when quoted: an unquoted value with a `.` is never one) (`correct-horse-battery-staple-9`,
`Correct_Horse_Battery_Staple9`), or CamelCase words with at least two lower
case letters each, the first one lower case or not (`correctHorseBatteryStaple1`, `CorrectHorseBatteryStaple1`). It has
four words, or three and a number; the number is the last segment or is glued to the last word, and has no leading zero.
Such a value is a finding (a game that stores one there needs `export.secretScan.allow`). A digit anywhere else, or a
number with a leading zero, keeps it an identifier: `"secret": "Hidden_Room_Level01_Door"`,
`"password": "Open_The_Door_Level01"` and `password: Enter_Password_Screen01_Ui` do not fire. The trade-off: a lower case
identifier of four words under such a name (`secret: open-the-hidden-door-2`) is taken for a phrase. Likewise, a CamelCase
word needs two or more lower case letters, so an identifier with words of two letters (`token = "GoToMainMenuScreen01"`:
`Go`, `To`) is not recognised as one under a secret's name and may be a finding; silence it with `export.secretScan.allow`
or rename it. Every value also passes the same length and entropy tests as a quoted one (`password: hunter2` is too short to be one). The lines inside a `-----BEGIN ... PRIVATE KEY-----` block are
ignored up to its END line: one finding per key. A line that starts a private key (`-----BEGIN ... PRIVATE KEY...-----`, PGP blocks
included) is always a finding.

A file that cannot be opened is not scanned: `project.export` and `project.validate` warn "could not be opened: not scanned" and
list it (`ExportReport.secretScan.unreadable`), apart from the warning of the caps. When the 32 MiB cap stops a file in the middle of
a run of rows, the rows are not judged as tokens, but a run that starts like a private key is still reported.

`project.export` with `dryRun` runs the same scan and adds `secretScan` and its warnings to the plan; with `release` a
secret fails the dry run too, as the real export would. `ExportReport.secretScan` (`project.export` JSON) lists every
finding; hidden files and folders (`.env`, `.git`), `tools/`, `tests/`, everything in `export.exclude` and the folders of
earlier exports (a folder with a `.factoria-export` marker: an old export kept inside the project is never packed, and a
warning names it, in the export, the dry run and `project.validate`) are not shipped and so not scanned. A dry run leaves out the same output folder the real export would.

## Replacing an earlier export

Every export starts by deleting `<out>/<game-slug>-<platform>/` and writing it again, so files you add there do not
survive the next export. So that a folder of yours is never deleted just because it has that name (easy to hit with
`--out` or the editor's **Choose...**), the export replaces a folder only when it:

- holds `.factoria-export`, the short text file every export writes at its top (the game does not need it: leave it
  out of what you ship if you like);
- holds `FACTORIA_NOTICES.txt` where that platform's export puts it (the table in [License notices](#license-notices)),
  which is how exports made before the marker existed are recognized; or
- is empty.

Any other file or folder of that name stops the export before anything is written. The error names the folder and the
hint says how to go on: choose another output folder, or move or delete that folder yourself if nothing in it is
needed. A folder exported by a factoria older than the license notices has neither file: delete it once and export
again; from then on every export replaces it on its own. The check is part of the plan (`fa::plan_export`), so the
editor's Export panel shows it on each platform's row and `project_export {"dryRun":true}` returns it as its error.

**A game running from the folder (Windows).** Windows does not delete a file a program holds open, and a game that runs
from an export holds its exe, its libraries and `game.pak` (when it is memory-mapped, the default on 64-bit) open for as
long as it runs. So before an export deletes the previous folder it looks at those files (the `.exe`, `.dll`, `.so`,
`.dylib` and `.pak` files, a macOS bundle's executable and a player at the top of the folder; the loose files of a game
are never held, it reads them and closes them again). It looks at 100000 files at most, a count and not a time, so the
same folder always gets the same answer. If one is held it stops with
`export: '<file>' is open in another program (the game running from <folder>?): close it and export again`; nothing is
deleted and the previous export stays as it was. Close the game and export again. A program that only reads a file and
lets others delete it (a cloud sync client, a virus scanner, `tail`, a game that reads its `game.pak` without mapping it,
as with `FA_PACK_MAP=0`) does not stop an export: Windows deletes the file under it, the program reads on from the old
file and the export writes a new one. A file that was held for less than about a second is not counted. A read-only exe
that is running is found on Windows 10 1809 and later; a read-only file left by an earlier export (copied from a
read-only player) is deleted anyway. To look, the export marks each of those files for deletion and takes the mark back
at once; should Windows refuse to take it back, the export stops with
`export: Windows did not take back the deletion mark ...: that file may be deleted now`, and the next export writes it
again. Under Wine any open handle counts as held. On macOS and Linux an open file can be deleted, so nothing is looked at there (with `FA_FS_WINDOWS_RULES`
the same check runs on the files the engine holds open itself, so the tests see it).

**Android keeps Gradle's working folders.** An Android export is a Gradle project, and the APK or AAB build runs Gradle
inside it. The Gradle daemon stays alive for 15 minutes after a build (`org.gradle.daemon.idletimeout` in
`gradle.properties`) and keeps files open in the project's working folders, so an export over an Android export deletes
everything except `.gradle/`, `.kotlin/`, `build/`, `app/build/` and `plugins/<name>/build/`, then writes the project
again. The next build is then incremental (Gradle sees which inputs changed) and a second export right after the first
works on Windows with the daemon alive. Those folders are never part of the export's `files`. To start Gradle from
nothing, delete the folder yourself (or run `gradlew --stop` first on Windows).

## License notices

Your game is yours. FactorIA is open source under the MIT License, and the files `factoria new` puts in a project
(the templates) are MIT-0: use, change and sell them with no notice at all.

What an exported game does carry is the FactorIA runtime (`factoria_player`), which is FactorIA's MIT-licensed code
plus third-party libraries and fonts (sokol, QuickJS-ng, Box2D, stb, cgltf, Basis Universal, HarfBuzz, SheenBidi, dr_libs, QOA,
nlohmann/json, SDL_GameControllerDB, DejaVu Sans, Press Start 2P). Their licenses only ask that their notices travel
with every copy, so every export writes `FACTORIA_NOTICES.txt` with all of them where it ships with the game:

| Platform | `FACTORIA_NOTICES.txt` |
|---|---|
| Linux, Windows | next to the executable |
| macOS | `My Game.app/Contents/Resources/` |
| Android | `app/src/main/assets/` (inside the APK) |
| iOS | `game/` (inside the app bundle) |

The built-in fonts that are not inside the player (`builtin:serif`, `builtin:hand`, `builtin:blackletter`,
`builtin:display`, [TEXT.md](../TEXT.md#built-in-fonts)) are different: the export copies the files of the ones your game names
to `builtin-fonts/` (a scene, prefab, script, data file or `factoria.json` that contains the name written out in full; a
name a script builds from pieces is not seen) and adds their OFL license texts to `FACTORIA_NOTICES.txt`. A game that names
none carries neither the files nor the texts. The report lists them as `builtinFonts`.

Keep it in what you distribute (zip, installer, store build). You may also show it on a credits or licenses screen;
nothing else is required. `factoria docs licenses` prints the full list, including what only the developer tools
contain (the Gradle wrapper, Apache-2.0, which an Android export writes into its Gradle project and which is not part
of the game).

## AI content disclosure

Stores ask whether a game contains AI-generated content (Steam's content survey, and similar forms elsewhere). When any
asset in `assets.json` has `provenance.ai: true`, the export writes `AI_CONTENT_DISCLOSURE.md` at the top of
`<out>/<game-slug>-<platform>/`, next to the game and not inside it, and adds a line to `nextSteps`. It is for you to read
and paste into the store form; leave it out of what you ship if you like. No AI assets, no file. What it says, where the
records come from and `assets.disclosure` are in [ASSETS.md](../ASSETS.md#provenance-and-store-disclosure).

## What each export needs

One row per export. A **source build** is a `factoria` compiled from the repository: it has its own OS's player but no
`mobile/` libraries, no `web/` and no players of the other OSes. The **download** (the FactorIA package) carries `mobile/`
(Android; iOS only in the macOS package), `web/` and the player of its own OS. The host columns say whether a machine can
do the export with a source build: **yes** = offline, nothing is downloaded; **after setup** = offline once the named
download is done; **no** = that host cannot do it. The cells come from the export code and `factoria setup`; `factoria setup`
(no arguments) lists what a computer already has.

| Export | What it needs | Windows host | Linux host | macOS host |
|---|---|---|---|---|
| `windows` folder ([Desktop](EXPORTING_DESKTOP.md#desktop-linux-windows-macos)) | the Windows player: from the download, or `factoria setup players` (about 60 MB for all OSes) or `--player`. The exe's icon and version info are written by the export on any host. Signing is `sign.windows` (patching the exe removes the player's signature) | yes | after setup | after setup |
| `windows --format msix` ([Microsoft Store](EXPORTING_STORES.md#microsoft-store)) | the same as the folder; the package itself needs nothing else | yes | yes | yes |
| `linux` folder | the Linux player, same sources | after setup | yes | after setup |
| `linux --format appimage` ([AppImage](EXPORTING_DESKTOP.md#linux-appimage)) | `factoria setup appimage` (about 16 MB; Linux x86_64 only, so WSL on Windows) | in WSL, after setup | after setup (x86_64) | no |
| `macos` `.app` | the macOS player, same sources. The ad hoc `codesign` runs only on a Mac; elsewhere the app is not signed | after setup | after setup | yes |
| `macos` signed and notarized ([Signing and notarizing](EXPORTING_DESKTOP.md#signing-and-notarizing-for-macos)) | `codesign`, `xcrun notarytool` and `stapler` (Xcode command-line tools), a Developer ID Application certificate (Apple Developer Program) and a notary profile. Notarization uploads to Apple | no | no | online (notarization) |
| `web` ([Web](EXPORTING_WEB.md#web)) | `web/` (`factoria_player.js` + `.wasm`): in the download; for a source build `factoria setup players --platforms web` (about 15-33 MB) or, on a development build ahead of the last release, `factoria setup webplayer` (builds it from the checkout), or an Emscripten 6.0.10 build of the engine passed with `--player` ([BUILDING.md](../design/BUILDING.md), repository only, not in the binary) | after setup | after setup | after setup |
| `android --format gradle` ([Android](EXPORTING_MOBILE.md#android)) | no JDK, no SDK. The project holds the Android libraries (prebuilt mode) or is generated from an engine checkout (source mode) | after setup (`players --platforms mobile`) or with a checkout: yes | same | same |
| `android` apk / aab, **prebuilt** ([modes](EXPORTING_MOBILE.md#mobile-exports-prebuilt-or-source)) | a JDK 17+ (17 and 21 are tested; `factoria setup android` installs Temurin 21) and the Android SDK with `platforms;android-36` and `build-tools;35.0.0` (same command, about 500 MB, accepts the SDK license); the Android libraries as above. No NDK, no CMake. The first build downloads Gradle 8.14.3 and the Android Gradle plugin | after setup, then after one online build | same | same |
| `android` apk / aab, **from source** | the same JDK and SDK, an engine checkout (`--engine-root` or `FACTORIA_ENGINE_DIR`), and NDK r27+ (`ndk;27.2.12479018`) and a CMake 3.24+: 3.31.6 in the SDK, else any other 3.24+ in the SDK, else one on this computer (the export points Gradle at it with `cmake.dir`). `factoria setup android` does not install the NDK or the CMake: `sdkmanager "ndk;27.2.12479018" "cmake;3.31.6"`. Compiles the engine for two ABIs (minutes) | after setup, then after one online build | same | same |
| `android --release` (Google Play) | the above plus a keystore and `FACTORIA_ANDROID_KEYSTORE_PASSWORD` ([Signing](EXPORTING_MOBILE.md#android)); without a keystore it is an error unless `--allow-debug-key` (never upload that build) | same | same | same |
| `ios` project ([iOS](EXPORTING_MOBILE.md#ios)) | prebuilt: the iOS libraries (in the macOS download; on Windows and Linux `factoria setup players --platforms mobile`); source: an engine checkout | prebuilt: after setup; source: yes | same | yes with the macOS download or a checkout |
| `ios` app (`build_ios.sh`) | a Mac with Xcode (from the App Store; `factoria setup xcode` checks it) and CMake 3.24+ (`factoria setup cmake` installs 3.31.6, about 75 MB); a device build also needs an Apple Team ID | no | no | yes |

Uploading the result is a separate step: [Uploading to stores](EXPORTING_STORES.md#uploading-to-stores). What each `factoria setup` component
installs, and where: [Setting up this computer](EXPORTING_SETUP.md#setting-up-this-computer). A source build ahead of the last release has no
players of its own: `factoria setup players` takes the newest release's and says that their build fingerprint will not match
(an export then needs `--allow-player-mismatch`); the web player can be built from the checkout with `factoria setup webplayer`
([A development build](EXPORTING_DESKTOP.md#a-development-build-players-from-the-checkout)). For the other OSes build the player on that OS and pass `--player`.
