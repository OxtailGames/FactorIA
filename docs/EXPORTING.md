# Exporting a game

`factoria export` turns a game project into something you can ship. The same
function is available to tools as `fa::export_project` (`fa/tooling/export.h`), to AIs as the command
`project.export`, and in the editor as the **Export Game** item of the menu bar ([From the editor](#from-the-editor)).

```bash
factoria export [project] --platform <linux|windows|macos|android|ios|visionos|web|playable> [--format apk|aab|gradle|appimage|msix|folder] [--out DIR] [--release [--allow-debug-key]]
                [--player PATH] [--engine-root DIR | --mobile-dir DIR] [--allow-player-mismatch] [--allow-missing-plugins]
                [--single-file [--single-file-max-mb N]] [--headset quest|pico|androidxr|none] [--server] [--json]
```

`--format` is for Android (`apk` by default, `aab` for Google Play, `gradle` for only the project): see [Android](exporting/EXPORTING_MOBILE.md#android);
for Linux, `appimage` also builds the game as one AppImage file: see [Linux: AppImage](exporting/EXPORTING_DESKTOP.md#linux-appimage).
`--release` on Linux, Windows and macOS puts the whole game in ONE file, `game.pak`, with the scripts compiled to bytecode; the player then runs only that pack (no folder, project argument or `--scene` replaces it): see
[Release build](exporting/EXPORTING_DESKTOP.md#release-build-gamepak). On Android it builds the release APK/AAB. `--platform web` writes a page, the web
player and `game.pak`, plus a zip itch.io takes as an HTML5 game; with `--single-file` it writes ONE html page instead: see
[Web](exporting/EXPORTING_WEB.md#web).

Before anything is written the project is validated: `factoria.json` must exist,
`name` must be set, `mainScene` must exist and `id` must be a reverse-DNS
identifier (required for Android, iOS and visionOS: `com.example.spacedodge`, letters,
digits and underscores, every part starting with a letter; Java keywords such
as `new` are rejected for Android). Errors name the file, the JSON pointer and
the fix.

The result goes to `<out>/<game-slug>-<platform>/` (default `--out`:
`<project>/build/export`; a headset's Android export to `<out>/<game-slug>-android-<headset>/`). That folder is deleted
and recreated on every export, but only when it is empty or an export wrote it: a folder of yours that happens to have that name is never
deleted ([Replacing an earlier export](exporting/EXPORTING_CONTENTS.md#replacing-an-earlier-export)). `--json` prints the report: `outputDir`, `mode` (Android and iOS only, see [Mobile exports](exporting/EXPORTING_MOBILE.md#mobile-exports-prebuilt-or-source)),
`format` and `artifact` (Android: the format, and the absolute path of the APK/AAB that was built; Linux with `appimage`: the AppImage; web: `zip` and the zip), `mode` also tells where the web player came from,
`notices` (see [License notices](exporting/EXPORTING_CONTENTS.md#license-notices)), `pack` and `packed` (a `--release` desktop export: the pack and the paths in it), `files`
(what is on disk, so a release export lists `game.pak`, not the files in it), `nextSteps`, `warnings`. A game with AI-made assets also
gets `AI_CONTENT_DISCLOSURE.md` ([AI content disclosure](exporting/EXPORTING_CONTENTS.md#ai-content-disclosure)).

## Pages

- [What is shipped and what each export needs](exporting/EXPORTING_CONTENTS.md): What is shipped, replacing an export, license notices, AI disclosure and what each export needs.
- [Setting up and platform settings](exporting/EXPORTING_SETUP.md): Setting up this computer and the platform settings of factoria.json.
- [Desktop](exporting/EXPORTING_DESKTOP.md): Linux, Windows and macOS exports: release build, packages, signing, Steam, Epic, GOG, itch.io, Microsoft and Mac App Store.
- [Web](exporting/EXPORTING_WEB.md): The web export: player, serving, single file, hosting.
- [Playable ads](exporting/EXPORTING_PLAYABLE.md): `--platform playable`: a playable ad page for ad networks (MRAID, end card, Install button, per-network calls).
- [Mobile](exporting/EXPORTING_MOBILE.md): Mobile exports: prebuilt or source, Android and iOS export details.
- [Uploading to stores and store page material](exporting/EXPORTING_STORES.md): Uploading to stores and the store page material.

## Android headsets

`--headset quest|pico|androidxr` (or `export.android.headset` in `factoria.json`, the editor's **Headset** menu of the
Android settings, or the `headset` argument of `project.export`) makes the Android export an app for that headset;
`none`, or nothing, is the app for phones and tablets. The option wins over the setting. See
[Headsets](XR.md#android-headsets) for the whole way to the device. Not yet verified on a headset.

One project exports the phone app and each headset's app, each to its own folder
(`build/export/<game>-android/`, `build/export/<game>-android-quest/`...), so one export keeps the others. They all
have the same application id and version code: a device holds one of them at a time, and Google Play takes a version
code once per app, so set `export.android.versionCode` before building a second bundle for the same listing.

Every headset build is named `<game>-<headset>[-debug].apk` (or `.aab`), is landscape, asks for no touch screen,
declares the permissions OpenXR asks for (`OPENXR_SYSTEM`, the detailed hand data) and the `<queries>` that let it find
the runtime. On top of that:

| Headset | Manifest | Processors and SDK levels |
|---|---|---|
| `quest` | head tracking required, hand tracking, the supported devices (`quest2`, `questpro`, `quest3`, `quest3s`, `vrglasses`), the VR launch category; eye tracking only with `"xr": {"eyeGaze": true}` | arm64; `minSdk` 32 and `targetSdk` 34 unless `factoria.json` writes others |
| `pico` | head tracking, the VR application type | arm64; the project's levels |
| `androidxr` | the OpenXR feature required, controllers and hand tracking, full-space start, the immersive launch category; eye tracking only with `eyeGaze` | arm64 and x86_64, as a phone app; the project's levels |

The export warns, with the fix, about what it can read in the project that the shop would refuse or the player would
notice: no `"xr": {"start": ...}`, SDK levels outside the shop's, permissions Meta's store does not take, an App Bundle
for Meta, `INTERNET` with no network host declared, textures shipped uncompressed, no `xr.msaa` (with the settings
proposed for a headset) and, once built, a Quest APK over 1 GB. The warnings are not the shop's review: read the shop's
current rules before you submit.

## Apple Vision Pro

`--platform visionos` (also `xros`, `visionpro`) writes the game and `build_visionos.sh`, which configures an Xcode
project from a FactorIA source checkout with the game inside. It is an export of the command line and of
`project.export`: the editor's Export panel does not list it. There are no prebuilt players: name the checkout with
`--engine-root` or `FACTORIA_ENGINE_DIR` (a `factoria` built from source finds its own). Building needs a Mac, Xcode with
the visionOS platform (Xcode > Settings > Components; `factoria setup xcode` says whether it is there) and CMake 3.28 or
newer. **The visionOS player has been compiled
and linked, and never run on a device or in a simulator.**

```bash
./build_visionos.sh                                   # the Xcode project for a device, opened
./build_visionos.sh --simulator --run                 # build, install and start in the visionOS Simulator
FA_IOS_DEVELOPMENT_TEAM=<TEAMID> ./build_visionos.sh --run    # on a paired Apple Vision Pro
```

| The game | The app |
|---|---|
| `"xr": {"start": "auto"}` or `"required"` | an immersive space, drawn for each eye; `export.visionos.immersion` `"full"` (default) hides the room, `"mixed"` shows it where the picture covers nothing, while the game sees through ([XR_MIXED_REALITY.md](XR_MIXED_REALITY.md)) |
| no `xr`, or `"start": "off"` | a window with the flat game, played with touch (look and pinch) or a game controller |

Signing, the icon, its background colour, the build number, the privacy manifest and `usesNonExemptEncryption` are those
of `export.ios`. The icon becomes a layered icon: the background colour behind, the icon in front, both cut round by the
system. `Info.plist` gets a usage text only for what the game uses: the local network with `network.lan`; in a headset
game, hand tracking with `handsAsControllers` or a `XRHand`, the surroundings with `xr.room`, `anchors` or `light`, and
spatial controllers. No entitlement is needed for them. The texts are the engine's English ones.
`xr.foveation` other than `"off"` asks the system for its foveated layer. `export.protect` works as on iOS.

What it does not have yet, each said by the export when the game asks for it:

- The gaze is never readable by an app, so there is no `xr.eyeGaze` and no hover before a pinch; the depth of the
  surroundings (`xr.depth`) is not measured. Hands, look and pinch, spatial controllers, the room, its light and anchors
  have never run on a device; how they behave is in [XR.md](XR.md#apple-vision-pro-hands-and-look-and-pinch)
  (repository only, not in the binary).
- By default the system turns a game controller's presses into pinches at what the player looks at; the player's window
  opts out of it, but an immersive space has no view that could, and what happens there has not been tried on a device.
- No native plugins (so no ads, purchases or platform services), no `--live`, no `devices.deploy`; a window game has no
  on-screen keyboard.

## From an AI: `project.export`

The same export is the command `project.export` (MCP tool `project_export`, also `factoria call project.export`, the
editor console and `fa.call` in scripts), so an AI connected over MCP can build a Windows folder or the Android
APK without a shell. Arguments are all optional: `platform` (default: this machine), `format` (Android: `apk`, `aab` or
`gradle`; Linux: `appimage`), `out` (parent folder, relative to the project and inside it like the `fs.*` commands, default `build/export`),
`headset` (Android: [above](#android-headsets)), `release` and `server` ([a server of its own](#a-server-of-its-own)). It returns the report (`outputDir`, `mode` (Android, iOS, web), `format`, `artifact`, `notices`, `pack` and `packed` for a release desktop export, `pluginsLeftOut` with `allowMissingPlugins`, `materials` when the game has custom materials, `files`, `nextSteps`, `warnings`); an
unknown platform or format or a failed validation is an error with a hint. An Android export runs Gradle, which takes from
seconds to minutes (the first one much longer): the call returns when the build is done.
`dryRun: true` runs every check of the export and writes nothing: it returns `platform`, `outputDir` (the folder an
export would replace), `mode` (Android, iOS), `format` and `artifact` (Android, Linux with `appimage`), `toolchain` (Android with `apk` or `aab`:
`jdk`, `jdkFrom`, `jdkMajor`, `sdk` and `sdkFrom`, the JDK and SDK the build would use and where they were found), `player`
(desktop; web: its `factoria_player.js`) and `warnings`, or the error the export would give, including a missing JDK or SDK, a missing keystore or
password for `--release` (`fa::plan_export` in C++). The command takes `--player` as `player` (an absolute path or one relative to the
project). `--engine-root` and `--mobile-dir` are CLI-only: the command uses the `mobile/` folder next to the running binary, or
`$FACTORIA_ENGINE_DIR` when it is set.

```
project_export {"platform":"windows","release":true}
project_export {"platform":"android","dryRun":true}
project_export {"platform":"android","live":true}
```

`live: true` (CLI `--live`; Android and iOS, never with `release`) exports the development app, the one scripts, scenes
and assets reach while it runs: [the development app](exporting/EXPORTING_MOBILE.md#the-development-app---live).

## A server of its own

`factoria export --platform linux --server` (`project.export {"server": true}`; also `windows` and `macos`) writes the
game as a **dedicated server**: the same export, in `<game-slug>-<platform>-server/`, with the same player, which the
marker file `fa_server.txt` beside it starts with no window, no graphics and no audio device. It hosts the multiplayer
session ([Multiplayer](MULTIPLAYER.md)) by itself, logs to standard output and needs no one at a screen.

```bash
cd mygame-linux-server
./mygame                                  # the settings of factoria.json
./mygame --port 7801 --max-peers 16       # the command line wins
./mygame --scene scenes/arena.scene.json
```

The project may say how its server runs; every field is optional:

```json
"net": {"server": {"port": 7777, "address": "*", "maxPeers": 32, "kilobytesPerSecond": 64, "sendRate": 30,
                   "radius": 0, "scene": "scenes/arena.scene.json"}}
```

`port` 0 takes any free one (the log says which), `address` `"*"` (the default) listens on every interface,
`radius` 0 leaves it to the game ([who gets what](MULTIPLAYER.md#who-gets-what)) and `scene` defaults to `mainScene`.
The command line has `--port`, `--address`, `--max-peers`, `--scene` and `--frames N` (stop after N fixed steps). The
same server runs from a project folder while you develop: `factoria_player <project> --server`.

- **Ports.** One **UDP** port. Open it in the machine's firewall and, behind a home router, forward it
  (`sudo ufw allow 7777/udp`; in Windows, allow the program when asked).
- **Stopping.** Ctrl+C, SIGINT and SIGTERM (Windows: Ctrl+C, closing the console) end the session cleanly: the clients
  are told and the log ends with `stopped`. Exit code 0; 2 when the game or its scene
  cannot start or the port cannot be opened; 1 when `game.pak` itself cannot be read.
- **What it leaves out.** Pictures and sounds only a client uses ship as stand-ins of the same size and length (black
  pictures, silent `.wav`, `.ogg` and `.qoa`), and `.hdr`/`.exr` skies are left out: the game's logic reads the same
  sizes and durations. The pictures a `Terrain` reads (heights, holes, splat) ship as they are, and so does `.mp3`.
  The report's `server` lists all of it (`standIns`, `leftOut`, `keptForSimulation`, `savedBytes`). Read the list once: a
  script that reads the pixels of another picture gets black, and so does a terrain whose picture a script names with
  a text put together while the game runs (`"assets/level" + n + ".png"`). Name those files or their folder in
  `net.server.keep`: `["assets/levels/"]`.
- **The clients** are an ordinary export of the same project and version. A server and a client that differ refuse each
  other and say what differs.
- **Cost.** A server steps at the game's fixed rate and sleeps in between. Measured on an Apple M5 laptop with a `-O1`
  debug player: about 1% of one core and 22 MB of memory with an empty scene; with 100 replicated entities that move
  every step, about 2% with nobody connected and 3% (29 MB) with one client.
- **Linux libraries.** It is the game's player, so the machine needs the libraries it links even with no screen:
  `libX11`, `libXi`, `libXcursor`, `libGL`, `libEGL` and `libasound`
  (`sudo apt install libx11-6 libxi6 libxcursor1 libgl1 libegl1 libasound2`; Ubuntu 24.04 calls the last
  `libasound2t64`).

As a systemd service, in `/etc/systemd/system/mygame.service`:

```ini
[Unit]
Description=My game's server
After=network-online.target
Wants=network-online.target

[Service]
ExecStart=/opt/mygame-linux-server/mygame
DynamicUser=yes
# What the game saves goes under $HOME.
StateDirectory=mygame
Environment=HOME=/var/lib/mygame
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

`sudo systemctl enable --now mygame`, and `journalctl -u mygame -f` shows the log.

## From the editor

The editor's menu bar has an **Export Game** item after Help (on macOS, the **Export** menu with **Export Game...**,
Cmd+E; File > Export Game... and Panels > Export do the same on every system). It opens the **Export** panel: one
button per platform (Windows, macOS, Linux, Android, iOS, Web), each running this same export, never a separate one.
The panel docks and floats like any other.

- **Output folder**: the parent folder of the exports, `<project>/build/export` by default. Type a path (relative to
  the project), press **Choose...** for the system's folder dialog or **Default** to go back; **Show in Finder** (Explorer
  on Windows, the file manager on Linux) opens it. An export replaces `<output folder>/<game>-<platform>` and nothing
  else, and only a folder an earlier export wrote ([Replacing an earlier export](exporting/EXPORTING_CONTENTS.md#replacing-an-earlier-export)): when
  the chosen folder already holds another folder of that name, each platform's row says so and nothing is deleted.
  **Release** makes a release build, as `--release` does (for Android a release APK or AAB, signed with the keystore
  of the Android settings; hover it for what it changes on each platform).
- **A problem in the settings** (an error or a warning that names a field of `factoria.json`) has an **Open the setting**
  button: it opens the Settings window at that field, and the Export panel stays open.
- **Platform settings...** (top of the window, also File > Platform Settings...) and the **Settings...** button of each
  row open the [platform pages of the Settings window](editor/EDITOR_SETUP.md#platform-settings): the icon and the fields of
  [Platform settings](exporting/EXPORTING_SETUP.md#platform-settings) below, with Save / Revert, previews of the icons, a Create keystore... button for
  the Android signing key and the JDK / SDK folders of this computer. It edits `factoria.json` (and
  `~/.factoria/export.json`) through the same code `factoria validate` and the export read them with.
- **Android format**: the Android row's **Format** menu picks `apk`, `aab` or `gradle` (`export.android.format`) and saves
  it in `factoria.json` at once, without waiting for Save in the Settings window.
- **Set up buttons**: a row that cannot run because this computer lacks something FactorIA installs shows the button that
  installs it (**Install Android build tools**, **Download Windows player**, **Download mobile libraries**, **Download web player**, **Install CMake**,
  **Open App Store (Xcode)**): the editor's front for [`factoria setup`](exporting/EXPORTING_SETUP.md#setting-up-this-computer).
- **Each platform's row** says what an export there writes (hover **Ready** for the folder and the player), or why it
  cannot run here, with the error and hint `factoria export` would print: a desktop player missing for another OS, no
  prebuilt mobile players and no engine checkout, a missing reverse-DNS `id` for Android and iOS... Its button stays
  disabled until that is fixed. The rows are checked in the background (`fa::plan_export`, which writes nothing) when a
  file of the project changes, when you come back to the editor and, at most every two seconds, while you use the panel.
  For another OS's desktop export, **Choose player...** picks the `factoria_player` built there (the one next to
  `factoria` in the FactorIA download for that OS), like `--player`.
- **While it runs** (in the background; the editor keeps working) the panel shows the export's current step, the
  build output as it scrolls by and a **Cancel** button. A cancelled export says so: before it writes, the previous
  export stays; while it writes, what it half wrote is deleted; while it builds from a finished folder (Gradle, MSIX,
  AppImage), the build stops and the folder stays.
- **The report** shows under the buttons when the export finishes: the output folder with **Show in Finder** /
  **Copy path**, the format and, when the export made one file (an APK or an AAB), the **artifact** with its own
  **Show in Finder** (selects the file) and **Copy file path**, the size and number of files written, the mode, the
  warnings and the numbered **next steps**,
  or the error and how to fix it. **Copy report** copies it as text. A `gradle` Android export and an iOS export are
  projects, not finished apps: the next steps say how to build them (Gradle, `build_ios.sh` / Xcode on a Mac).

The export packages the files on disk: when the scene has unsaved changes the panel says so and offers **Save scene**.

## Asset source and licence check

Two settings of the `export` key of `factoria.json`:

- `export.keepAssetSource` (`false` by default): an export strips the embedded source (who made a file, its licence, the
  recipe that made it; [ASSETS.md](ASSETS.md#provenance-and-store-disclosure)) from the asset files it ships. `true` keeps it.
  What is stripped: the source of every PNG, WAV, Ogg Vorbis, glTF and GLB of the game, whether the file is copied as it is,
  re-encoded by a converter (`convert`, `atlas`, mesh steps) or rewritten by the export. The stripped copy is written to the
  export cache (`no-source/<sha256>.<ext>`) and shipped from there: the project's own files are not touched. The report
  (`assetSourceStripped` in the JSON, a line in the size summary) says how many files lost their source; `0` when
  `keepAssetSource` is `true` or no file carried one. A file whose source cannot be removed ships as it is, with a warning, and so does one over 1 GiB that may carry a
  source. A file is only read in full when its structure (the PNG chunk list, the RIFF chunks, the Ogg headers, the glTF JSON)
  shows a source; the folder `no-source/` keeps the copies of the last export, and drops the others once they are an hour old. A warning of a bake the export ran
  (a source that could not be written into a baked file) is in the report's `warnings`.
- `export.licenseCheck` (`"error"` by default): what an export does with the licences recorded in `assets.json`. A wrong
  value is an error naming `factoria.json#/export/licenseCheck` with a "did you mean".

The check is the one of `assets.check_licenses`, run on the assets that ship (the files the export copies: `export.exclude`, dev-only folders and the folders of earlier exports are left out, in the command too), with the game counted as **sold** (a project
has no setting that says otherwise; `assets.check_licenses {"for":"noncommercial"}` checks a free game by hand). It reports,
per asset, with its path, the JSON pointer into `assets.json` and the `assets.set_provenance` call that fixes it:

| Finding | Severity |
| --- | --- |
| `forbidsUse`: the licence does not allow a game that is sold (`CC-BY-NC-4.0`, `CC-BY-NC-SA-4.0`; also a licence text or id the table does not know that holds the word NC or NonCommercial, such as `CC BY-NC 3.0`: the finding says the id it guessed) | error |
| `noLicense`: no provenance record, or a record with neither `license` nor `licenseId` | warning |
| `unknownLicense`: a `licenseId` the table does not know, or a `license` text that is not an SPDX id (the finding says the id it probably is) | warning |
| `attributionMissing`: the licence asks for a credit and the record has no `attribution` and no `author` | warning |
| `shareAlike`, `noDerivatives`: what the licence asks of the game, to read before you sell it | warning |
| `noRedistribution`: the words of the licence say the asset may not be redistributed ("redistribution prohibited", "no redistribution"), and a game carries its assets; `assets.import` writes such words for a VRM character that says so | warning |

`"error"` stops the export before anything is written when there is an error finding, with the list, the fix and how to
switch to `"warn"`; `"warn"` turns those errors into warnings and exports; `"off"` does not check. An `assets.json` that
does not parse is reported, never read as empty (that would check nothing): an export with `"error"` stops (in practice the
export's own project check names the file and line first), `"warn"` reports it, and `project.credits` and
`assets.check_licenses` fail with the file, the line and how to fix it. Play on phone (`project.serve_web`) skips the
licence check: it is a test build. Warnings are never
errors, in any mode, with one line per kind in the export report. A project whose `assets.json` holds no provenance record
at all (a game made before licences were recorded) is not checked by the export, so upgrading never stops or fills the
report of an old game; once one asset has a record, every asset of the game without one is reported. Only an asset whose
record names a licence that forbids the sale stops an export. Run `assets.check_licenses` before release, record each licence with `assets.set_provenance` (`licenseId`,
`attribution`), then `project.credits {"write":true}` writes `data/credits.json` for the credits screen
([Credits file](#credits-file)). The check runs on `factoria export` and on a dry run of `project.export`, not on the
editor's repeated plans.

### Credits file

`project.credits {"write":true}` writes `data/credits.json` (the menu kit's credits screen shows it,
[MENUS.md](MENUS.md)); run it again when the assets change, and before an export. `{"format":"text"}` returns the same
lines as plain text. The file:

```json
{"format": "factoria.credits/1",
 "groups": [{"title": "A. Artist", "kind": "author", "lines": ["Forest tileset by A. Artist (CC-BY-4.0)"], "assets": ["assets/forest.png"]},
            {"title": "Made with AI", "kind": "ai", "lines": ["openai (gpt-image-1): 12 assets"], "assets": ["..."]}],
 "software": [{"name": "sokol", "license": "zlib", "url": "https://...", "usedFor": "..."}],
 "noticesFile": "FACTORIA_NOTICES.txt", "uncredited": 40}
```

A group per author (an asset with only `attribution` or a CC-BY style licence and no author goes to "Other sources"), the
AI-made assets as their own group, and the software inside the engine runtime (the same list as `game.notices()`).
`uncredited` counts assets with nothing to credit (no author or an author of `factoria`, no attribution, a licence that
asks for none).

## CI for your game

`project.new_ci_workflow` writes `.github/workflows/factoria.yml` into the game's folder: a GitHub Actions workflow that
validates the game, runs its tests and exports it on every push to `main` or `master` and on every pull request.

```bash
factoria call project.new_ci_workflow                                      # all three platforms
factoria call project.new_ci_workflow '{"platforms":["linux","windows"],"dryRun":true}'   # print it, write nothing
factoria call project.new_ci_workflow '{"workingDirectory":"games/my-game"}'  # the game is a folder of a larger repository
```

(MCP tool `project_new_ci_workflow`; C++: `fa/tooling/ci_workflow.h`, `fa::write_ci_workflow`.) Templates do not carry the
file, because not every game lives on GitHub: call it when yours does. What the workflow does:

- **Job `check`, on `ubuntu-24.04`.** Installs the libraries FactorIA loads (`xvfb libegl1 libopengl0 libx11-6 libxcursor1
  libxi6 libasound2t64 libgl1-mesa-dri libegl-mesa0`: the Mesa software renderer, so no GPU is needed), downloads the
  FactorIA package and **checks it against the SHA-256 GitHub lists for the release asset** (with `python3`, which every
  runner has), puts it on the `PATH`, then runs `factoria validate`, `xvfb-run -a factoria test`, `factoria setup players
  --platforms windows` and `factoria export` for Linux and Windows. The exports are packed (a `.tar.gz` for Linux, which keeps
  the executable bit, and a `.zip` for Windows) and uploaded with `actions/upload-artifact`: Actions > the run > Artifacts.
- **Job `macos`, on `macos-latest`.** Installs the macOS package, runs `factoria export --platform macos` (the app is
  sealed ad hoc, see [Desktop](exporting/EXPORTING_DESKTOP.md#desktop-linux-windows-macos)) and uploads it. To sign and notarize in CI, import your Developer
  ID certificate into a keychain in that job from repository secrets, store the notarytool profile or pass the credentials as
  environment variables (never in the file), and add a step that runs `factoria call sign.macos`
  ([Signing and notarizing for macOS](exporting/EXPORTING_DESKTOP.md#signing-and-notarizing-for-macos)); the workflow has a comment where it goes.
- **One pinned version.** `FACTORIA_VERSION` at the top of the file is the FactorIA release the job downloads, the same
  version as the `factoria` that wrote the file (`version` chooses another: `"0.1.6"` or `"latest"`). A `factoria` built from
  source has no release of its own, so the file follows the newest release (`"latest"`) and the result warns about it. Change
  the one line to move the game to another version; the download is `github.com/OxtailGames/FactorIA/releases`.
- **Least privilege.** `permissions: contents: read`; the job's token only reads the public release listing for its checksum.

Arguments: `platforms` (`linux`, `windows`, `macos`; default all three), `path` (another file name inside
`.github/workflows/`), `workingDirectory` (the game's folder relative to the repository root, default `.`), `version`,
`overwrite` and `dryRun`. **It never overwrites a file that differs**: an existing `factoria.yml` is an error that names
`overwrite: true`, another file name and `dryRun` as the ways on (an identical file is left alone and reported as up to
date). GitHub reads workflows only from the repository root: for a game in a subfolder, write it with `workingDirectory` and
move the file to `<repository>/.github/workflows/` (the result warns when the game is inside a larger git repository). The
result is `{path, written, dryRun, version, repo, platforms[], workflow, warnings[], nextSteps[]}`, `workflow` being the
YAML. The workflow runs the same `factoria` commands you run by hand: when a CI export fails, run the failing step locally.

**Smoke-testing the exported game.** `factoria_player --frames N` draws N frames of the game and exits: `0` when it ran, `1`
when a script raised an error by then (the errors are logged), and a non-zero code from the operating system when it crashed.
`2` means a bad option. It works on the player inside an export, so a CI step can start the game it just built:

```bash
build/export/my-game-linux/my-game --frames 120          # xvfb-run -a ... on a machine without a display
```

The game opens a window like a normal run, so on a Linux runner start it with `xvfb-run -a` (the `check` job already installs
what it needs). `factoria run --headless --frames N` does the same check without a window or the export.

### Checking an exported build

`--frames N` only proves that the build starts. To check that it **plays** the same as the game you tested, give it a
replay (the JSON `input.record` writes, [DEBUGGING.md](DEBUGGING.md)) and ask for what it ended up with:

```bash
build/export/my-game-linux/my-game --frames 300 --input replays/level1.json \
    --dump-state out/state.json --screenshot out/last.png
factoria run --headless --frames 300 --input replays/level1.json --state-out out/ref.json \
    --screenshot-at 299 --screenshot-pattern out/ref.png
cmp out/state.json out/ref.json && cmp out/last.png out/ref.png
```

- `--input <replay>`: plays the replay; a relative path is relative to the current directory. A replay does not name a
  scene: it plays from the start scene (`--scene` overrides it, as for the editor).
- `--dump-state <file>`: the world state as JSON after the last frame (what `factoria run --state-out` writes).
- `--screenshot <file>`: a PNG of the last frame (frame `N-1`, what `--screenshot-at N-1` captures), at design size.
- All three need `--frames N` (without it the player says so and exits 2); any one of them makes the run **headless**
  (no window, no audio, fixed time step, seed 1, in-memory storage, fake platform), the same path as `factoria run
  --headless`, so it also works on a CI machine without a display (it still needs a GPU or the Mesa software renderer).
  Missing parent folders of the outputs are created.
- `--persist-storage` (with those flags, as `factoria run --persist-storage`): `storage.*` and the save files go to the game's
  real user folder instead of memory. It is how to see that a save lands where it should: inside the container of a
  sandboxed Mac App Store build (`~/Library/Containers/<bundle id>/Data/Library/Application Support/<bundle id>/`), or in
  `HOME` (`APPDATA`, `XDG_DATA_HOME`) pointed at a temporary folder in a test. A replay that presses Play and saves leaves
  the file, with no click on the window (`cli_larkspur_ship` does that for Larkspur Lodge). Start from a clean folder: the
  files stay between runs. Without any of the three flags it is a usage error (exit 2).
- Exit code: `0`; `1` when a script raised an error (printed on stderr), like `factoria run`; `2` for a usage error: a missing
  or malformed replay, an output that cannot be written, `--frames` missing.
- What to compare: the state dump should be **byte-equal** to `factoria run`'s for the same replay and frame count (it is
  deterministic); the screenshot is equal too when both run on the same renderer (the test `cli_player_replay` compares the
  PNG bytes), but across machines or GPUs allow a small pixel tolerance. A difference in the state means the export
  changed the game's behaviour (missing asset, script, plugin); a difference only in the picture means a renderer problem.
- Not available in the player: `--props` (a replay of a scene that needs props cannot be checked this way) and the
  other `factoria run` outputs (audio, video).
- In CI: run the player step after `factoria export` in the same job, then `cmp` or diff the files as above, and upload
  them as artifacts when they differ.

## Tips

- Run `factoria validate` first; export only checks what packaging needs.
- Add the platform to `"platforms"` in `factoria.json` or export prints a warning.
- Orientation comes from `display.orientation` (`landscape`, `portrait`, `any`).
- Version `1.2.3` becomes Android `versionCode` 10203 and iOS `CFBundleShortVersionString` 1.2.3; the iOS `CFBundleVersion` is
  the same unless `export.ios.buildNumber` says otherwise.
