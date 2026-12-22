# Playable ads

[Back to exporting](../EXPORTING.md)

`factoria export --platform playable` (aliases `playable-ad`, `ad`; the `project.export` argument `platform: "playable"`) turns the
game into a playable ad for an ad network: ONE html page with the game inside and a wrapper around it that follows the rules of ad
networks (start when the ad is viewable, pause when it is not, the network's own Install call, an end card). It is built like
`--platform web --single-file`: everything is inlined, nothing is fetched, a threaded web player is refused (an ad runs in a frame
without cross-origin isolation headers), and the page is refused over `singleFileMaxMb` (default 64, counted on the page as written: the wasm inside it is deflated, then base64; ad networks take 2 to 5 MB, so
set the real limit when you know it). The export goes to `<out>/<slug>-playable/` and the report says `platform: "playable"`.

```bash
factoria export --platform playable --network unity_ads \
  --store-url https://play.google.com/store/apps/details?id=com.example.game
```

## Which player the page carries

A playable ad should carry the small web player (the `web-playable` build: no 3D, no physics 3D and the other engine features a playable
ad leaves out; docs/design/BUILDING_RELEASE.md, "Player size budgets", is in the repository only, not in the binary). Each web player says in its wasm which one it is (its
profile, `playable` or `full`; a player built before the marker counts as full). The export looks for a small player first and
the report's `playable.player` says which it got (`playable` or `full`):

- `<factoria folder>/web-playable/` (the download carries it next to `web/`), then `build/web-playable/player/` of the engine checkout
  factoria was built from, then `<FactorIA home>/players/<version>/web-playable/` (installed by `factoria setup players --platforms web`
  when the release has it). Of those, the player whose build fingerprint is this factoria's wins.
- No small player of this build: the export uses the full web player of the same build (a small player of another build is not
  taken: it would stop on the mismatch) and warns that the page will be larger, with the two ways to get the small one:
  `factoria setup players --platforms web`, or in a development build `factoria setup webplayer --platforms playable` (builds the
  preset `web-playable`, needs Emscripten, several minutes). With no small player at all it is the same. The export stops on the
  mismatch, as for `web`, only when no player at all is of this build.
- `--player <folder>` always wins, whichever player is in it (a full one gets the same warning).

What the small player leaves out on the audio and video side, and how it answers (the teaching "is not in this player" error,
never silence or a crash):

- MP3 decoding: an `.mp3` clip fails to load; use `.ogg`, `.wav` or `.qoa`.
- Generative audio: a `.song.json` on a `MusicPlayer` and an `.sfx.json` patch used by an audio document are not rendered. A
  `MusicPlayer` still plays pre-rendered stems and clips of `.wav`, `.ogg` and `.qoa`.
- SoundFont instruments (`.sf2`) of a song.
- MPEG video: the small player does not register the `Video` component, so a scene or prefab with one is rejected when it is loaded
  (the export's check names it first, see "What the export checks"); remove it or export with platform `web`.

A `web` export never takes the small player (it lacks features the game may use): it skips it in the search, and `--player` with one
is refused unless `allowPlayerMismatch` is on.

What the report holds: `artifact` and `format` (`html`, or `zip` for google and tiktok), and a `playable` block with what was
written (`network`, `package`, `page`, `player`, `files`), the Install call (`installCall`), the rules the page follows for that network
(`rules`), the scripts the page loads from outside (`externalScripts`: only Google's own exit API), which store URLs were set, the
end card, `checks` (the findings of the checks below) and `networkTable` (one row per network checked). The table of networks the
rules come from is `tools/common/data/ad_networks.json` (embedded in factoria; it says where each figure comes from and when it was
compared with the networks' own pages).

## Options

| `project.export` argument | CLI flag | What it does |
|---|---|---|
| `network` | `--network ID` | One of `google`, `meta`, `applovin`, `unity_ads`, `ironsource`, `mintegral`, `vungle`, `tiktok`, `moloco`. Picks the Install call, the meta tags and the package. Empty: one page that finds out which network it runs in. An unknown id is refused and the closest ones are named; with any other platform it is an error. |
| `storeUrl`, `iosUrl`, `androidUrl` | `--store-url`, `--ios-url`, `--android-url` | Where Install goes. The page picks the iOS or Android link by the device and falls back to `storeUrl`. Only `https://`, `http://`, `market:` and `itms-apps(s)://` links are taken. Without any URL the networks that open the store from the page (`mraid.open`, `window.open`) have nothing to open: the export warns. |
| `endCard` {`title`, `text`, `buttonText`, `icon`} | `--end-card-title`, `--end-card-text`, `--end-card-button`, `--no-end-card-icon` | The card shown at the end: the game's icon, a title (default the game's name), one line, an Install button (default text "Install"). |
| `maxSeconds` | `--max-seconds N` | Show the end card N seconds after the first touch when the game has not ended by itself (0 to 600, default 0: only when the game ends). Counted from the first touch, never before; `ironsource` forbids a timer, so it is not used there. |
| `hintHand` | `--no-hint-hand` | An animated pointing hand over the game until the first touch (default on). |
| `hintPosition` {`x`,`y`} | `--hint-x`, `--hint-y` | Where it points, as fractions of the page (default 0.5, 0.65). |
| `installButton` | `--no-install-button` | A small Install button, visible after the first touch (default on). |
| `strict` | `--strict` | With `network`: an `error` finding of that network makes the export fail after it wrote the files (see "Checks per network"). Default off. |

## What the page does

For every network:

- No `fetch` and no request of the page's own: the player, the game and the licenses of the engine code travel inside the page.
  The only addresses a page holds are the script tags its network requires: Google's `exitapi.js` for `network: "google"` and TikTok's
  js-sdk (`playable-sdk.js`, which its page says must be reachable) for `network: "tiktok"`, and for no other network (the report's
  `externalScripts` lists them).
- The sound starts after the first touch (the page keeps every `AudioContext` suspended until then, and while the ad is not viewable).
- The first touch never opens the store. The Install buttons show after it (the small one) or at the end (the end card).
- It fits any size and both orientations (the canvas fills the frame). `display.orientation` of factoria.json (`landscape`, the
  default when it is not set, `portrait` or `any`) goes into Google's `ad.orientation` meta tag (`landscape`, `portrait`, and
  `portrait,landscape` for `any`) and into TikTok's `config.json` as `playable_orientation` (0 either, 1 portrait only, 2 landscape
  only: `any` is 0).
- With `mraid` (AppLovin, Unity Ads, ironSource and any other MRAID network): the game starts only after the `ready` event and
  when `isViewable()` is true, pauses on `viewableChange(false)` and goes on when it is viewable again, takes its size from
  `getMaxSize()` and `sizeChange`, never calls `expand`, `resize` or `close`, and installs with `mraid.open(url)`.

| Network | Install calls | Package |
|---|---|---|
| `google` | `ExitApi.exit()`; no use of local or session storage (the game gets an in-memory stand-in); `ad.orientation` meta tag and the `exitapi.js` script tag in `<head>` | zip with `index.html` |
| `meta` | `FbPlayableAd.onCTAClick()` | one html |
| `applovin`, `unity_ads`, `ironsource` | `mraid.open(url)` | one html |
| `mintegral` | `install()`, with `gameReady()` when the game starts and `gameEnd()` when it ends | one html. The network's table asks for a zip laid out as `name.zip > name > name.html` (same names; letters, digits and underscore): zip it by hand, the export warns |
| `vungle` | `parent.postMessage('download', '*')`; `'complete'` when the game ends | one html |
| `tiktok` | `window.openAppStore()` | zip with `index.html` and `config.json` (`playable_orientation`); the page includes the js-sdk script tag |
| `moloco`, none | the first of `ExitApi.exit()`, `FbPlayableAd.onCTAClick()`, `window.openAppStore()`, `mraid.open(url)` that exists, else `window.open(url)` in a new tab (what you get opening the file in a browser) | one html |

Some of these rules come from third-party descriptions and not from the networks' own pages (`unverified` in the table:
Mintegral, Vungle, Moloco, ironSource and Meta; Google and TikTok were read on the networks' own pages). Google and TikTok get a zip because their pages demand one; every
other network gets one html page, even where the table says its size is measured on a zip (`measuredOn`). Try the upload in the
network's own tester before you run a campaign.

## Components the small player leaves out

The small player of the `web-playable` build (profile `playable`; docs/design/ARCHITECTURE_CORE.md, "Feature profiles", repository only, not in the binary) does not
register the components of 3D, terrain and 3D physics, nor `Video`: MeshRenderer, Light, Decal, IK3D, SpringBones,
LodGroup, the occlusion components, ReflectionProbe, LightProbeGroup, RealtimeGI, Terrain, Foliage, ScatterRule, StreamedWorld,
StreamingAnchor, RigidBody3D, Collider3D, Heightfield3D, Joint3D, CharacterController3D, NavMesh3D, NavLink3D and Video. A scene
that has one fails to load that component with "<name> is not in this player" and the hint to export with the full web player.
2D, UI, audio, cameras, post effects and scripts are all there. It reads and writes no `.exr` picture either
([OpenEXR](../assets/ASSETS_EXR.md) belongs to the 3D part).

The `Animator` is there too, for what a 2D game uses it for: the keyframed clips of `clips` (`*.anim.json`), their `layers` and
state machine, the events and `entity.animator`. Only its glTF skeleton is left out: an Animator with a `model` plays nothing and logs once per Animator "An Animator with the glTF model '...' is not in this
player", and `entity.animator.play` of such a clip throws the same error; the export stops at `.../components/Animator/model`. A script
that asks for a component the player leaves out (`entity.get("Light")`, `entity.add(...)`) gets that error too, not "unknown component"
(`entity.has(...)` answers false).

## What the export checks

The small player does not have the 3D parts of the engine, so a game that uses one cannot work in it. `factoria export --platform
playable` reads the game before it builds anything, and stops with one error that lists every finding (the first eight, then a count),
each with where it is and the way out: remove it, or export with platform `web` (the full player, the same game, a bigger page). It
reads text only: no scene is loaded and no engine is started, so the check is quick and the same on every machine.

| What | Where it looks | Finding |
| --- | --- | --- |
| A component the small player does not register (the list above) | the `components` of every entity of every scene (`*.scene.json`) and prefab (`*.prefab.json`) that ships, in its `children` and in the `overrides` of a prefab instance | `scenes/level.scene.json#/entities/3/components/MeshRenderer: MeshRenderer is not in this player: ...` (a JSON pointer, `/` and `~` in a name escaped as `~1` and `~0`) |
| A command of a cut feature, called with a literal name: `fa.call("world.origin")` | every script that ships (`tools/` and `tests/` do not ship, so they are not read), up to 1 MiB each | `scripts/a.js:12:5: world.origin is not in this player: ...` (line and column of the name) |
| A script native of a cut feature: `physics.raycast3d(`, `physics.raycast3dAll(`, `physics.overlapSphere(`, `physics.moveCharacter(`, `nav.findPath(`, `nav.findPaths(`, `nav.bake(`, `mesh.create(`, `mesh.update(`, `mesh.destroy(`, `mesh.info(`, `mesh.list(`, `mesh.save(` | the same scripts; a call inside a comment or a string is not found, and neither is one written with another name (`a.nav.bake(`, an `import { nav as n }`) | `scripts/a.js:4:15: physics.raycast3d() is not in this player: ...` |
| `world.floatingOrigin.enabled: true` in factoria.json | the project file | a warning (`factoria.json#/world/floatingOrigin/enabled: ...`), not an error: the setting does nothing in the small player, which then lists it among the player's startup problems |
| An `.exr` or `.hdr` picture that ships | the names of the files in the package | a warning, not an error: the small player reads neither, so the file only makes the page larger. Remove it with `export.exclude`; a sprite or UI picture that needs it takes a PNG instead |

The three tables the check reads are the ones the player is built from (`component_features()`, `command_features()` and
`script_native_features()`; docs/design/ARCHITECTURE_CORE.md, "Feature profiles", repository only), so it cannot say something the
player does not do. A scene or prefab file over 64 MB, or one that is not valid JSON, is not checked and the report warns about it;
an unreachable scene that ships is checked like the rest. The editor's repeated plan walks the shipped files and stats them (it reads scenes and scripts only when a name, size or time
changed, or the output folder or `factoria.json` did) and keeps the result while that key matches and for at most ten seconds
(`scriptCheckMaxAgeMs`), so its Export window shows the same findings; the export itself always checks again.
A file `export.exclude` of `factoria.json` lists does not ship and is not read: an unused 3D test scene is left out that way, and the
error says so.

Limits of the script reading (it is text matching, not a JavaScript engine): `// ...` and `/* ... */` comments and the text of a string
are skipped, as are template literals outside their `${}` parts; a file over 1 MiB is not read and the report warns (so is a scene or
prefab that is not valid JSON or is over 64 MB); only the first 200 scripts that ship (sorted by path) are read for the network checks
below, and the report says how many were left out. A name made at run time, another name for a native (`a.nav.bake(`) or code
loaded from elsewhere is not seen.

**Not checked** (the game still exports; what needs a cut feature is not drawn or does nothing, as in [What the slim renderer leaves
out](#what-the-slim-renderer-leaves-out)): the fields of a component that is in the small player but asks for a 3D feature
(`Camera.projection` `"perspective"`, the `PostProcess` effects `ssao`, `ssr`, `taa` and `dof`, a custom shader material (`Sprite.material`), the 3D fields
of `SceneSettings`), a command or native a script reaches through a name made at run time (`fa.call(name)`), `physics.shapeCast` with 3D
vectors, a model, texture or sound file the small player cannot decode (`.glb`, `.ktx2`, `.mp3`, `.song.json`: the player answers
with the teaching error when it loads one), and any change of the profile the page is not built with.

## What the small player's asset loading leaves out

The renderer of the small player drops the asset code of the cut features (the compiler removes what no guard reaches):

- **KTX2.** A `.ktx2` texture (and the `.ktx2` twin that sits next to a PNG) is not read: a texture, atlas, decal or layer image named `x.ktx2` fails with "x.ktx2 is not in this player: the 'playable' profile has no KTX2..." and the hint to use a PNG or WebP picture; `x.png` is read as the PNG even when `x.png.ktx2` exists. The Basis Universal transcoder is not linked.
- **glTF models.** A glTF or GLB (a MeshRenderer or LodGroup that names one) is not decoded: the asset report lists one failure, "not in this player", and the mesh is an empty placeholder. cgltf stays linked only where the player still decodes a model outside the renderer's asset loading (the preload of `Renderer`, the lightmap geometry).
- **Mesh scene, LODs and hierarchical LOD proxies.** `RenderScene` gathers no mesh, material, lightmap, reflection probe or LOD group (no `build_lod_groups`, no `add_hlod_proxies`).
- **LTC tables and light atlas.** The light atlas bakes the LTC tables of area lights only with 3D lighting; the tables are not part of the small player.
- **Decal and layer textures.** They read no `.ktx2` file, as above.
- **Video.** The type is not registered, so a scene or prefab that holds a `Video` component is rejected by the loader (the export's check stops it before: "What the export checks"). A scene with none asks the world for none (`gather_ui` never names the type).
- **The feature report.** `Renderer::supports_report()` lists a cut feature (3D effects, ray tracing, compute shaders, custom shaders, the upscalers) with "not in this player" as the reason, and asks no upscaler, frame generation or latency provider.

`Assets::build_material_checked` stays: 2D sprite materials, water, post effects and compute shaders still use it.

## Checks per network

Every playable export checks what it wrote against the rules of the network (`network` given) or of every network of the table (no
`network`), with no player or network needed: a function over the page's text, the zip's entries and the table
(`fa/tooling/export_playable_check.h`). The findings go to `playable.checks` as `{network, kind, severity, message, hint}`, in a
fixed order, and the size report prints one line per network (what it measures, the size against the limit, errors and warnings).
By default every finding is a warning in the report, whatever its `severity`: the export succeeds.

| `kind` | What it checks |
|---|---|
| `size` | What the network measures (the html, or the zip for a network that takes one) against its limit. Over the limit, the message says by how much and names the biggest parts of the page (the wasm, the game data, the player script) and the hint points at the slim web player (preset `web-playable`) and `assets.optimize_report`. A network that measures a zip but got a one-html export (everything but google and tiktok) is measured on the html, which is larger than its zip: over is then a warning even with `--strict`, zip the page to measure it. Meta also limits the html file inside the zip. |
| `external_url` | An address, `fetch(`, `XMLHttpRequest`, `sendBeacon(`, `WebSocket(`, a `<script src>`, `<link href>` or `url()` that the network's rule does not allow (`none`, a list of hosts, only https, or unknown: a warning). The page outside its data blocks is read, and the game's own scripts that ship (`scripts/**/*.js` of the project, not `tools/`, `tests/` or `scripts/autoplay.js`; up to 200 files of 1 MB each, the report warns about the rest) by name; the engine's player and the licenses are not. The reading is text matching: it also finds `fetch(` inside `prefetch(`, an address inside a comment or a string that is never used, and a protocol-relative `//host/...` counts as an address, while an address built at run time (`"ht" + "tps://"`) is not seen. Use it as a first filter, not as the network's own tester. |
| `forbidden_api` | An API the network forbids (local and session storage for Google) in the page or in the game's scripts. |
| `missing_cta` | The install call of the network is not in the page (the export writes that call for the network you name, so on a page it wrote this finding is a guard against a template that lost it, and it is nearly never raised; the network's own tester is the real check), its required script tag (`exitapi.js`, `playable-sdk.js`) is missing, or there is no store URL on a network that opens it from the page. A page for no network has no such tags: google and tiktok report them. |
| `orientation` | The network needs a declared orientation (Google's `ad.orientation` meta tag, TikTok's `config.json`) and the export has none; or `factoria.json` says `any`, so the page declares both (a warning). |

With `strict: true` and a `network`, an `error` finding of that network makes `project.export` return an error AFTER the files are
written (a size over the limit of a network that measures a zip is only a warning on a one-html export, as above, so `strict` does not stop it): they stay on disk, and the message holds the findings and the table. Without `network` nothing is blamed (every network is
checked, and the table shows which ones pass), so `strict` has no effect.

The table says when it was compared with the networks' own pages (`checkedOn`, and a `sources` list per network), and a network with
`unverified: true` has figures taken from a page that could not be read in full or from third parties: the line says
"[limits unverified]" and its size findings are warnings. Networks change their rules: before a campaign check the figures at the
`sources` of `tools/common/data/ad_networks.json` and the network's own tester. Google's size is 5 MB and 512 files for App campaigns
(the page "About HTML5/Playable ads for App campaigns"); the 1 MB figure of other Google pages belongs to other products. An export
for a single html page also deletes the zip an earlier export of the same game left next to the folder (`<slug>-playable.zip`), so an
old zip is not uploaded by mistake.

## What the slim renderer leaves out

The slim player (the `playable` feature profile: no 3D features) decides in the renderer, per feature, what it never builds. A game
that has the content still runs: the 2D part draws, and what needs a cut feature is not drawn. In the full player nothing changes.

- `Mesh3D`: no mesh gather, culling, skin palettes, decals, depth prepass, G-buffer, shadow maps or mesh pipelines (a `MeshRenderer`
  draws nothing; a camera's sky still draws).
- `Lighting3D`: no 3D lights, light clusters, reflection probes, realtime GI, sky environment (image-based light) or physical sky.
- `Terrain`: no terrain, foliage, impostors, portals, occlusion areas or depth pyramid (Hi-Z).
- `PostFx3D`: no SSAO, SSR, depth of field, motion blur, temporal antialiasing, volumetrics, contact shadows or subsurface passes.
- `RayTracing`: no acceleration structure, ray-traced shadows, reflections, ambient occlusion, global illumination, translucency or
  path tracer, and no Ray Reconstruction inputs. A camera or `render.rayTracing` setting that asks for them draws the raster frame.
- `Upscalers`: no temporal upscaler, MetalFX, DLSS, XeSS, FSR, frame generation or low-latency SDK; the TAA jitter of an upscaled frame
  is not applied. The spatial upscaler stays (dynamic resolution uses it), so a `render.upscaler` mode that needs a cut one falls to it. The engine's own frame pacing (`render.latency`) is off in the slim player as well: no low-latency provider answers without `Upscalers`, so the setting does nothing there.
- `ComputeShaders`: the renderer attaches no compute state: the `compute.*` calls answer "is not in this player" with the fix. A
  `Sprite` with `instances` draws its one normal quad.
- `CustomShaders`: no `*.material.json` program runs for a sprite, the sky or a custom post pass. An item that names one is drawn
  with the built-in look (a sprite with the default sprite shader, the sky as its gradient, a post pass skipped), and the material is
  reported once in the log with the way to put it back (the full web player). The materials of meshes are not guarded here: a
  `MeshRenderer` is already cut by `Mesh3D` (it draws nothing), so its material never matters.
- Kept: 2D lights, 2D global illumination, 2D shadows, 2D water, bloom and the colour filters.
- Lost debug views: the counting views (`overdraw`, `cost`, `uvDensity`) are drawn by a pass over the meshes (and the 2D quads with
  them), which needs `Mesh3D`, and the slim renderer does not run it; the motion vectors view has no velocity to show. `render.debugView`
  then shows the normal picture, so measure a game's overdraw and cost in the full player or the editor, not in the slim one.

## What the slim physics and script API leave out

The slim player has no 3D physics or 3D meshes: the same profile decides in physics and in the script natives.

- `Physics3D`: `Physics` builds no 3D back-end (no 3D bodies, colliders, joints, character controllers, height fields or 3D
  navigation meshes), so a `RigidBody3D` never moves, a 3D query answers nothing and `nav.bake` gives the "not in this player" error.
  2D physics, 2D casts and the tile navigation (`nav.findTilePath`, grids, flow fields) stay.
- Script natives of a cut feature stay installed under their names but throw the teaching error ("physics.raycast3d() is not in this
  player: the 'playable' profile has no 3D physics ...", never a `TypeError`): `physics.raycast3d`, `raycast3dAll`, `overlapSphere`,
  `moveCharacter`, `shapeCast` with 3D vectors, `nav.findPath`, `nav.findPaths` and `nav.bake` (`Physics3D`); `mesh.create`,
  `update`, `destroy`, `list` and `save`, and the `mesh.exists()` and `Mesh.alive` that read the mesh store through the same native (`Mesh3D`). `physics.raycast` with 3D vectors needs `raycast3d` too. The list is
  `script_native_features()` (`fa/script/native_features.h`).

## From the game's scripts

```js
playable.end("won");   // the game is over: "won" (default) or "lost"; the page shows the end card
playable.install();    // the player pressed a button in your game that means "install"
```

`playable.install()` counts only when the game calls it within a second of a touch that is not the first one: a store that opens
by itself is what the networks reject, and otherwise the page logs a warning and does nothing. The call runs in the game's frame,
which a browser does not treat as the player's own action (it may block a new tab opened there), so the page queues it and opens
the store when that touch ends (pointer up, click or key up). A touch that ends more than a second after the call drops it. A fast
tap can end before the game's next frame, so the call finds the touch already over: the page then opens the store at once (the
second since the touch still holds). A key held down counts as one touch, not one per repeat.
The Install buttons of the page work the same way: a button pressed by the first touch of the ad, for instance the end card of a
game that ended before anybody touched it, does not open the store. The calls are
harmless no-ops in a native build, in the editor and in `factoria run`; a headless run or test records them
(`game.playableEvents()`).

On the web the player calls `window.faPlayable(kind, result)` of the page (`kind` is `"end"` or `"install"`).

## Commands the playable player leaves out

The small player the page carries (`web-playable`) registers only the commands a 2D game and its scripts need. These groups are
left out, and calling one answers the error `feature_unavailable` ("`<name>` is not in this player: the 'playable' profile has no
...", with the hint to export with the full web player or remove the call):

- development commands (`DevCommands`): `game.screenshot`, `render.inspect`, `render.pick`, `input.record`, `project.test`,
  `play.sessions`, `play.report`, `ui.check_layout`, and native plugins (`tilemap.generate`, `.generate_start`, `.generate_step`
  and `.generate_cancel`, the procedural level generation a game calls when it starts, stay);
- compute shaders: `compute.*`; generative audio: `audio.music`, `audio.music_state`;
- big-world streaming: `world.*` (floating origin, streamed cells); 3D navigation: `nav.bake`, `nav.find_path`, `nav.find_paths`,
  `nav.info` (`nav.find_tile_path(s)` and `nav.flow_field` stay);
- platform services: `platform.*`, and the validator, wallet, score and purchase gates behind them.

The list is `command_features()` (`engine/runtime/include/fa/runtime/command_features.h`). The per-frame systems of 3D IK, spring
bones, video and the world streamer do not run either. The page's own `faPlayable` calls and the 2D, UI, script and physics 2D
commands are unchanged.

## Trying it

Open the page in a browser: without a network it behaves like an ad outside any network (the touch hides the hint, shows the
Install button, Install opens the store URL in a new tab). The MRAID path is tested in Node against a fake `mraid`
(`platforms/web/playable.test.mjs`, a ctest case when Node.js 20 or newer is installed), not in a real network's tester.
