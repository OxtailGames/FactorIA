# Exporting a game, page 4 of 6

Part of [Exporting a game](../EXPORTING.md) (the entry page lists every page).

## Web

`factoria export --platform web` writes a game that runs in a browser (WebGL2 and WebAssembly). The player is the engine
compiled with Emscripten (`factoria_player.js` + `factoria_player.wasm`); the game travels in ONE `game.pak`, like a
desktop [release build](EXPORTING_DESKTOP.md#release-build-gamepak) (scripts as bytecode unless `export.scriptBytecode` is false), whether or
not you pass `--release`.

The scripts are compiled without line tables by default (`export.scriptDebugInfo`, [Scripts without their map](EXPORTING_DESKTOP.md#scripts-without-their-map)),
so the export also writes `<slug>-web.scriptmap.json` NEXT TO the export folder (never in the folder, the zip or the single-file page), and the report lists it as
`scriptMap`. Keep it, and never upload it with the game. An error of the web game shows in the browser's developer console as `at onUpdate (<null>:0:1)`,
after a line `script build <id>`: copy that console text into `script.symbolicate`'s `trace`, with `map` the file above, to read it as files and lines.

```bash
factoria export --platform web                    # build/export/<slug>-web/ and build/export/<slug>-web.zip
factoria export --platform web --player path/to/web-player-folder
```

```
build/export/
  my-game-web/                 the folder: any web host serves it as it is
    index.html                 the loading page (progress for the wasm and the pack), then the game
    favicon.png                64x64 icon of the browser tab, made from the game's `icon`; only when the game has one
    factoria_player.js         the Emscripten glue
    factoria_player.wasm       the engine
    game.pak                   the whole game
    FACTORIA_NOTICES.txt       the licenses of the engine inside the game ([License notices](EXPORTING_CONTENTS.md#license-notices))
    .factoria-export           marker (see Replacing an earlier export); not in the zip
    AI_CONTENT_DISCLOSURE.md   only for a game with AI-made assets; not in the zip
  my-game-web.zip              the same files with index.html at the root of the zip
```

**Protecting the game: `--release`.** A web export packs the game whether or not you pass `--release`, but only a release export
signs the pack (`export.protect.sign`, on by default) and encrypts it when `export.protect.encrypt` is true. The keys of the project
([Release keys](EXPORTING_SETUP.md#release-keys)) go into the copy of `factoria_player.wasm` the export ships, in a reserved slot
the export finds in the raw bytes of the wasm; the player in the browser opens `game.pak` with them and refuses a pack that was
changed or signed by another key (the page shows "The game's files were changed or damaged. Install the game again."). A wasm
without a slot (a player built before 0.43) stops the export with an error that says how to get one: it never ships a player that
cannot open its pack. With `singleFile` the patched wasm is the one inlined in the page. Everything a browser downloads can be
read, so here the protection is even weaker than on a desktop: the pack key is in the wasm the page loads, hidden only behind a
mask, and the page's JavaScript can be read and changed by whoever has the page. What it stops is a changed or swapped `game.pak`
and reading the files with a tool at a glance; what it does not stop and what it costs is in
[Protecting the game files](EXPORTING_DESKTOP.md#protecting-the-game-files), where `protect.loadCost` of the report gives the cost
measured natively on your machine (the browser runs the same code as wasm, which is slower, and the report's `packStats.bytes`
is the download).

**Trying it.** A browser does not run `index.html` from a file (it fetches the wasm and the pack), so serve the folder
over http, e.g. `python -m http.server 8080 --directory build/export/my-game-web` and open `http://localhost:8080/`. The
export prints this command as its first next step. `project.serve_web` does it for you ([below](#serving-the-web-build-projectserve_web)),
also for a phone on the same Wi-Fi, and `singleFile` ([below](#one-html-file-singlefile)) writes a page that opens from a double click.

**itch.io.** The zip is what itch.io takes as an HTML5 game: create a project of kind *HTML*, upload `my-game-web.zip`,
tick *This file will be played in the browser* and set the viewport size (itch.io's page for HTML5 games lists the
limits the export checks and warns about: at most 1000 files, 500 MB unpacked, 200 MB for one file, paths of at most
240 characters). Any other web host serves the folder: send `.wasm` as `application/wasm` (almost every host does).
`factoria publish` does not push the web export yet; upload the zip by hand or run
`butler push build/export/my-game-web.zip <user>/<game>:html5`.

**Setting up Emscripten.** Only building the player yourself needs it (a download of FactorIA carries `web/`). The SDK is
pinned to **6.0.10**, the version CI and the releases use (newer ones are likely fine, untested):

```bash
git clone https://github.com/emscripten-core/emsdk && cd emsdk
./emsdk install 6.0.10 && ./emsdk activate 6.0.10     # emsdk.bat on Windows; needs Python 3.10+ (EMSDK_PYTHON names one)
source ./emsdk_env.sh                                  # emsdk_env.bat on Windows: sets EMSDK and puts emcc on PATH
cd <the engine checkout>
cmake --preset web-release && cmake --build --preset web-release   # build/web-release/player/factoria_player.{js,wasm}
```

`factoria setup webplayer` does all of it, fetching the SDK into the checkout's `.cache/emsdk` when it finds none
([A development build](EXPORTING_DESKTOP.md#a-development-build-players-from-the-checkout)). It also needs CMake 3.24+ and Ninja. On a Mac the
system Python is too old for `emsdk`: `brew install python@3.13` and `export EMSDK_PYTHON=$(brew --prefix python@3.13)/bin/python3.13`.

**Where the player comes from.** The export looks, in this order, for a folder holding both `factoria_player.js` and
`factoria_player.wasm`:

1. `--player <folder>` (or the path of `factoria_player.js`; the CLI only. The editor and `project.export` use 2 to 4).
2. `web/` next to the `factoria` binary: every FactorIA download has it, like `mobile/`.
3. The one `factoria setup players --platforms web` installed (`<FactorIA home>/players/<version>/web/`, taken from the
   download of this machine's own OS; a factoria that has `web/` next to it never needs it).
4. A web build of the engine source: `build/web-release/player/` (or `build/web/player/`) in the checkout factoria was
   built from ([BUILDING.md](../design/BUILDING.md), repository only, not in the binary). A build directory elsewhere: pass its `player/` folder with `--player`.

Without `--player` the export looks at 2, then the checkout's build (4), then 3, and takes the first whose build
fingerprint is this factoria's: a fresh `build/web-release` wins over an installed player of an older release. When none
matches it takes the first one it found and stops on the mismatch, as for every player (see "The player must come from the
same build as `factoria`" under Desktop; `--player` is checked too). The error names both builds and says to build the web
player in the checkout (`factoria setup webplayer`), to run `factoria setup players --platforms web` (a release), or to pass
`--allow-player-mismatch`. If a player that lacks something still reaches the browser, the script error names the module and
the missing export and says the player may be older than the game's engine.

With none of them the export stops before writing anything and says which folders it looked in and the command that fixes
it. `--json` and the plan (`dryRun`) report where the player came from as `mode` (`explicit`, `package`, `installed` or
`build`), the `factoria_player.js` used as `player`, and the zip as `artifact` (`format` is `zip`).

**The page.** `index.html` is `platforms/web/shell.html`, embedded in the factoria binary, with `{{title}}` (the game's
`name`, HTML-escaped), `{{wasmBytes}}` and `{{pakBytes}}` (the sizes of the two downloads, for the progress bar when the
server sends no `Content-Length`) and `{{favicon}}` (`favicon.png`, or `data:,` when the game has no icon) replaced. A placeholder this factoria does not know stays as it is, with a warning.

**What differs from the other exports.**

- **Textures** stay PNG (the `auto` compression is `none`, as on desktop): WebGL2 guarantees no compressed format (ASTC
  and ETC2 are mostly phones, BC7 mostly desktops, and a browser tells the page only at run time), so a KTX2 file would be
  decoded to RGBA in the browser anyway. A texture can still ask for `"compression": "uastc"` in its import settings.
  Atlas pages are at most 2048 px, like on phones: browsers run there too.
- **Audio** is not changed by the web: WAV, OGG and QOA all decode in the player. Prefer OGG or QOA for long sounds, since
  every byte is downloaded before the game starts.
- **Audio output** goes through an `AudioWorkletNode` (no `ScriptProcessorNode` deprecation warning in the console). The
  player has no threads and no `SharedArrayBuffer` (a page without COOP/COEP headers), so Emscripten's `AUDIO_WORKLET` is not
  used: the worklet only plays queued sample chunks and asks the main thread for more when its queue falls under 2048 frames;
  the main thread mixes 512-frame chunks and posts them back. Where a browser has no AudioWorklet (or the worklet module fails to
  load) a `ScriptProcessorNode` of 2048 frames takes over, with the old warning. The console says which one runs
  (`factoria audio: AudioWorkletNode, ...`); `FactoriaAudio` in the page's console holds `backend`, `baseLatency`,
  `outputLatency` and `underruns` (a warning is logged when the main thread was too busy to feed the worklet in time).
  **Latency**, measured in the built-in browser (Chromium, macOS, 44.1 kHz, Burrow Brigade at 60 fps): `AudioContext.baseLatency`
  5.4 ms, `outputLatency` 24 ms, plus the 2048-frame queue (46 ms full, about 35 ms on average), so a sound starts about 65 to
  75 ms after the game asks for it, against about 90 ms of buffer alone with the `ScriptProcessorNode` of sokol_audio. 0
  underruns in 18 s of music. Output latency varies with the device (Bluetooth adds more); the queue is the part the engine
  chooses, and it is sized to survive one long frame.
- **Typing.** Typed text reaches the game from the browser's `keypress` events, so it needs a real keyboard (or events a
  browser treats as typed; a browser pane's synthetic key events may only send `keydown`, and then letters do not appear).
  On a phone or tablet, a `TextField` with focus makes the browser show its keyboard through a hidden `<input>`; iOS Safari
  may need a second tap on the field. Details: [TEXT.md](../TEXT.md#typing-text). A gamepad alone types with the on-screen
  keyboard of [MENUS.md](../MENUS.md).
- **The icon** is only the tab's: the export scales the game's `icon` (the top-level one; the `export.web` section is about hosts, see
  [Where the game may run](#where-the-game-may-run-exportweb))
  into `favicon.png`, 64x64, and the page links it. A game without an icon gets an empty icon (`data:,`, so a host without a
  favicon logs no 404), and no "No icon" warning; an icon file that cannot be read is a warning. The `platforms` list of
  `factoria.json` is not checked for `web`.
- **Hiding and closing.** A web export raises `suspend` when the tab is hidden and `resume` when it is shown again
  (`visibilitychange`), `blur` and `focus` with the page's focus, and `quit` when the page goes away (`pagehide`: a closed
  tab, a reload, leaving the site). That `quit` cannot be cancelled. Right after the handlers have run, the save folder
  (`storage`: one file per key) is copied to IndexedDB, so a game that saves in its `suspend` and `quit` handlers keeps the
  save after its tab is closed. The browser can still kill a page before the copy ends, so keep a timer autosave too. To
  check it: export, serve and open the game, make progress, close the tab (or navigate away), open the game again and see
  that the save is there. `storage.setAsync` has no worker thread on the web: its write runs between frames, or right after
  the `suspend` and `quit` handlers, before the copy. Which signals each platform raises: [SCRIPTING.md](../SCRIPTING.md) "Window
  close".
- **Size** is the cost of the web: the wasm player plus the whole pack is downloaded before the first frame. `factoria
  validate` already warns about big files; the zip is deflated, so a host that compresses (gzip, brotli) saves little more.
  See "The size report" below.

**The size report.** Every export names the five folders that weigh most in what ships (`largestFolders` in `--json`: the
folder cut to two levels, such as `assets/audio`, its files and bytes, after the asset steps), and warns when a folder
called `store`, `screenshots` or `src`, at any depth, is packed: it names the folder, its size and the `export.exclude`
entry that leaves it out (a game that does load such a folder keeps it). A web export also lists each file of the zip
with its raw size and about its gzip size (the deflate size the zip holds plus the 18 bytes of a gzip frame; brotli is
not measured), the total, and how long that total takes to download at 1, 5, 20 and 100 Mbit/s (`webFiles`, `webBytes`,
`webGzipBytes` and `webDownloadSeconds` in `--json`). The times assume the host serves the files compressed; without that
the raw total is what travels.

### Where the game may run: `export.web`

```json
"export": { "web": {
  "allowedHosts": ["games.example.com", "*.itch.zone"],
  "fallbackUrl": "https://example.com/play",
  "frameAncestors": ["https://itch.io"]
} }
```

All three keys are optional. Without `allowedHosts` and `frameAncestors` the page runs on any host and any page may frame it (no
check, no header files).

- `allowedHosts`: the hosts the player runs on, each an exact host (`example.com`, `games.example.com:8080`) or
  `*.example.com` (any subdomain at any depth, not `example.com` itself). The player compares them with the address bar's
  host, case-insensitively, ignoring a trailing dot. An entry without a port allows every port; an entry with a port allows
  only that one. The browser leaves out a scheme's default port, so an entry with `:80` or `:443` could never match and is an
  error, as is a port with a leading zero. An IPv6 host is written in brackets in the shortest lower-case form a browser
  reports (`[::1]`, not `[0:0:0:0:0:0:0:1]`; `factoria validate` says which form to write). An internationalized name is compared
  as given, so write it as the browser reports it (`xn--...`). Write the host only: a URL (`https://example.com/play`) is an error
  that says which host to write. A wildcard on an IP address (`*.1.2.3`) or on a name whose last label is a number (`*.example.1`) is an error too. **A wildcard on a suffix that many
  people share (`*.github.io`, `*.netlify.app`, `*.co.uk`, `*.itch.zone`) lets anyone who hosts a page there, and so a copy of your
  game, pass the check: list the exact host when you have one.** Empty or absent: any host.
- `fallbackUrl`: the developer's own page, an `https` address (plain `http` only for `localhost`, `127.0.0.1` and `[::1]`, to try it
  on your computer; no quote, angle bracket, space or control character). Used where the player refuses to start (below).
- `frameAncestors`: origins that may show the game in an iframe (`https://itch.io`; `https://*.itch.zone` accepts a wildcard
  host; no path). A page may always be shown by its own origin. Written as the `frame-ancestors` of the host headers the export
  generates (below); empty or absent means only the page's own origin.

**What the player does.** Right after it opens the pack (before any game code and before the save folder is touched) the player
reads `export.web` from the `factoria.json` inside `game.pak`, asks the browser for the page's host (`location.host`), whether
another page frames it, and who (`location.ancestorOrigins` in Chromium and Safari, the origin of `document.referrer` in Firefox,
which only knows the nearest frame), and decides:

| Setting | The game starts when |
|---|---|
| neither list | always (the check is off) |
| `allowedHosts` | the host is listed, or is the developer's own computer (`localhost`, `*.localhost`, `127.0.0.1`, `[::1]`: no entry needed to try the export there) |
| framed (either list set) | every page above it is its own origin or is listed in `frameAncestors`; a page framed with no `frameAncestors` is refused |
| framed, and the browser names no page above it (a frame with `referrerpolicy="no-referrer"` in Firefox) | never: with a list set the player refuses what it cannot identify, so hiding the referrer is no way around the list |

When it refuses, the game does not start (no script runs). With a `fallbackUrl` the player sends the page there (`location.replace`,
so Back does not return to the copy) when the page is on its own, and shows the message with a link to it (opening in a new tab)
when the page is in a frame. Without one it shows a message that names the address it runs on. It never prints the lists:
what is allowed is not something a copier is helped by. The reason (the host or the framing origin, not the lists) goes to the
browser's console. A page that is not hosted (a `singleFile` page opened from a file has no host) is on no allowed host: with
`allowedHosts` set it does not start there.

**Header files.** When `allowedHosts` or `frameAncestors` is set the export also writes, next to `index.html` and inside the zip,
`_headers` (Netlify and Cloudflare Pages) and `vercel.json` (Vercel), with `Content-Security-Policy: frame-ancestors 'self'` and the
`frameAncestors` origins (plus `X-Frame-Options: SAMEORIGIN` when there are none, for old browsers). A browser enforces that header
itself, before the page runs, so those hosts stop framing by other sites even for someone who edited the pack. The export writes
these two files and never copies other files of the project next to the page, so it has none of yours to overwrite: if the host
needs more rules (`Cross-Origin-Opener-Policy`, caching), add them to the files the export wrote, or set them in the host's
dashboard, after each export. A `singleFile` page writes no header files (there is no server file next to a page you open by
double click) and the export says so in a warning; the player's check still runs.

**Hosts.**

- *Netlify, Cloudflare Pages, Vercel*: upload the folder (or connect the project); the header file is read as it is.
- *GitHub Pages and any host that cannot set headers*: no header is sent, so only the player's own check protects the page. It
  refuses to start on another host and inside a page `frameAncestors` does not list, but the page itself still loads and shows the
  message. Set `allowedHosts` to the host (`you.github.io`).
- *itch.io*: the zip is shown in an iframe of `https://itch.io` loaded from an address of the `itch.zone` domain (at the time of
  writing `html-classic.itch.zone`; open the browser's developer tools on your game's page to see the address it really uses, as
  itch.io can change it). So a game for itch.io needs BOTH `"allowedHosts": ["html-classic.itch.zone"]` (or `"*.itch.zone"`, with the
  shared-suffix caveat above: every itch.io developer is on that domain) and `"frameAncestors": ["https://itch.io"]`; listing the host
  alone refuses the game, because it is framed. A third-party page that embeds the itch.io embed appears in `ancestorOrigins` too
  (Chromium lists every ancestor) and must be listed in `frameAncestors` as well; Firefox reports only the nearest ancestor
  (itch.io), so the check there sees only that one. itch.io ignores `_headers` and `vercel.json`. This was not run against a live itch.io
  page by the tests: upload the zip to a draft (restricted) project and play it there once.

**Trying it.** `localhost`, `*.localhost`, `127.0.0.1` and `[::1]` need no entry, so `python -m http.server`, `project.serve_web` on
this computer run with the check on. A phone on your Wi-Fi opens the game from an address like
`192.168.1.20:8080`, which is not loopback: add it to `allowedHosts` for that test, or export a test build without `export.web`.
To see a refusal, export with `"allowedHosts": ["example.com"]` and open the game from `localhost`: it starts (loopback); open it
from the machine's LAN address and it refuses.

**What this stops, and what it does not.** It stops the game from running in a copy of the page on another domain (a re-host, a
mirror site) and from being shown inside another site's iframe, for people who copy the files and do not look inside. It does not
stop anyone downloading `game.pak` and the player from your host (they are public files), and the settings travel in the
`factoria.json` inside the pack: in an export without `--release`, or with `export.protect.sign` off, anyone can edit the pack to
change or remove `export.web`, and a copy that edits the wasm or the page can skip the check. A `--release` export signs the pack,
and an edited one is refused without the project's key, but the key is in the wasm the page loads
(see "Protecting the game" above), so this is a deterrent, not DRM. `factoria validate` checks these keys and
`save_export_settings` keeps them.

### Headsets in the browser: `export.web.xr`

A web export plays in a browser's headset (WebXR) with nothing more than the game's own `"xr": {"start": "auto"}`: the
page shows an "Enter VR" button where the browser has a headset. [XR.md](../XR.md#on-the-web) (repository only, not in
the binary) has what the player does and the optional `export.web.xr` (the button's words and colours, `"mode": "ar"`, `framebufferScale`, `foveation`).

What the place that serves the page has to do:

- serve it over `https`: a browser gives no headset to a page that is not a secure context (`http://localhost` counts
  while you develop; a phone or a headset on your Wi-Fi reaching your computer over plain `http` does not);
- where the game is in an iframe, the page around it gives the frame the permission:

  ```html
  <iframe src="https://games.example.com/play/" allow="xr-spatial-tracking; fullscreen"></iframe>
  ```

- send no `Permissions-Policy` header that turns `xr-spatial-tracking` off.

The playable ad (platform `playable`) has no XR.

### One HTML file: `singleFile`

`factoria export --platform web --single-file` (the `project.export` argument `singleFile: true`, the **One HTML file**
checkbox of the Export panel's Web row) writes ONE page instead of the folder and the zip:

```
build/export/
  my-game-web/
    my-game.html               the page: the player's JavaScript, the wasm (deflated), the icon and game.pak, all inside (base64)
    FACTORIA_NOTICES.txt       the licenses of the engine; the same text is inside the page too
    .factoria-export           marker (see Replacing an earlier export)
```

Double click `my-game.html` (or drag it onto a browser, or mail it): it runs offline from `file://`, with no server. The
report's `artifact` is that file (`format` is `html`); there is no zip. The page holds the data as base64, which makes a
byte a third bigger, but the wasm (most of the player) is deflated first (`data-encoding="deflate-raw"` on its block, the best
miniz setting; a wasm that deflate cannot shrink stays plain), so the page is roughly the size of the folder, not 1.4 times it.
The browser unpacks it with `DecompressionStream` before the first frame; an old WebView that has none uses a small inflate
written into the page (`faInflate` in platforms/web/shell.html, tested in Node by platforms/web/inflate.test.mjs). The pack is
already compressed per entry and the player's JavaScript is small, so those two stay plain base64. It is meant for a small game, a
jam entry, a demo to send to someone.

- **Size limit.** The export refuses a page over `singleFileMaxMb` (`--single-file-max-mb`; default 64, from 1 to 256 MB of
  1048576 bytes; a fraction such as 1.5 is rounded to the nearest byte, below 1 is refused; 256 MB is about the biggest text a browser's JavaScript can hold). The size is worked out before the page is built (64-bit math) from the pack, the player's JavaScript and the wasm as the page will
  hold it (deflated: the check compresses the wasm once, and the export reuses that result), so a game that is too big fails at once, with the size, the limit and how to fix it: make the game smaller
  ([ASSETS.md](../ASSETS.md), "Import settings"), raise the limit (browsers get slow with pages over about 100 MB) or export the
  normal web folder and host it.
- **Threads.** A player whose wasm has a shared memory (a threaded build) needs a page served with cross-origin isolation
  headers (COOP/COEP), which a file cannot have. The export reads the wasm's memory declaration and refuses it with that
  explanation. The web player FactorIA ships uses no threads, so this only happens with a player you built yourself with
  threads.
- **Arguments that contradict.** `singleFile` with another platform, and `singleFileMaxMb` without `singleFile`, are errors
  that name the argument (`/singleFile`, `/singleFileMaxMb`).
- **What a file page does not do.** A game that downloads other files at run time (`http` requests, a web font from another
  site) is a game for a server. The saves (IndexedDB) of a page opened from `file://` belong to the address the browser gives
  that file, which browsers treat differently (some share it between all `file://` pages): do not rely on a save surviving a
  move or a rename of the file. Opening the file on a phone works only in some browsers; to test on a phone use
  `project.serve_web`.

### Serving the web build: `project.serve_web`

`project.serve_web` exports the web build and serves it from a small HTTP server inside the process that runs the command:
the editor, `factoria mcp` and `factoria session` keep it until they end or until `{"stop":true}`; a one-shot
`factoria call` ends it when the call returns. Arguments: `lan` (default false), `stop`, `player` and
`allowPlayerMismatch` (like `project.export`).

```bash
factoria call project.serve_web '{"lan":true}'     # from an MCP session or the editor: the server stays up
```

It returns `{running, state, url, lanUrl, urls, port, version, warnings}`.

- **Where.** `127.0.0.1` (this computer only) unless `lan` is true, then every network interface; always a random port, and a
  random 128-bit token in the path: `http://<address>:<port>/<token>/`. Any request without the token (or its cookie, below),
  and any request for a file that is not in the build, gets the same status (`404`), and the body of a request with no
  token and no cookie says which address to open (`http://127.0.0.1:<port>/<token>/`, or with `lan` the first private
  address of this computer instead of `127.0.0.1`). With `lan`, `urls` has one address per private IPv4 address of this
  computer (the first is `lanUrl`) and the warnings say so when there is none.
- **The token becomes a cookie.** Opening the address (`GET /<token>/`, what a browser or a QR code does) answers `302` to `/` with
  a session cookie that carries the token (`fa_serve_<port>=<token>; Path=/; HttpOnly; SameSite=Lax`, no `Expires`: it ends
  with the browser), so the token is not in the address bar, the history or a bookmark, and everything the page loads after that
  (its files, the wasm, `__fa/version`, `__fa/log`) uses the cookie. A request with the token in its path is still served as
  before, so `curl` and scripts keep working with `http://<address>:<port>/<token>/index.html`; only the bare address redirects.
  A client that does not keep cookies (`curl` without `-c`) follows the redirect to a `404`: use `curl -L -c jar -b jar`, or a file
  below the token. The cookie name carries the port because browsers share cookies between ports of one host; a program on another
  local port of the same host is sent the cookie too, so close the page of a server you do not use. A tab that lost its cookie
  (browser restarted) needs the address again.
- **Which names it answers to.** Without `lan` a request whose `Host` is not `127.0.0.1:<port>`, `localhost:<port>` or `[::1]:<port>`
  is refused with `403` before the token is looked at (a web page that rebound its own name to `127.0.0.1` sends its own name);
  a request with no `Host` at all, which a browser never sends, is let through. With `lan` the devices use this computer's
  address, so `Host` is not checked.
  The log endpoint (`POST __fa/log`) is stricter: a request whose `Origin` is not the page this server serves (`http://` plus the
  request's own `Host`) is refused with `403`, with or without `lan`, because a page on another local port is same-site and would
  carry the cookie. A page behind an https tunnel or a reverse proxy is refused by design: the server speaks plain http on
  loopback or the LAN.
- **Plain http on the network.** With `lan: true` the server is on every interface and speaks plain http: anyone on the same
  network (a shared Wi-Fi, a hotel or a school network, a cafe) can read the whole build (the game's files and scripts), the
  token in the address and the cookie, and then open the page too. A home network or your own hotspot is fine; on a network you
  do not trust leave `lan` false (the default) and test with the browser on this computer, and stop the server (`{"stop":true}`)
  when you are done.
- **What it serves.** The export goes to `<project>/build/serve-web/` (two folders that take turns, so the page that is being
  downloaded is never replaced under it); the folder of a normal export is not touched. A needed web player that is not
  installed fails with the command that gets it (`factoria setup players --platforms web`).
- **Live reload.** While it runs, a change to a script, scene, asset or `factoria.json` exports again once the files stopped
  changing, and every open page reloads (it asks `__fa/version` once a second). If the new export fails, the last good
  build keeps being served and `state` is `failed` with the error and the fix; the page shows a banner with it.
- **Safe by construction.** `.wasm` is sent as `application/wasm`, the other types by extension. The path is cut at the
  token, decoded once, and refused (404) when what is left has a `.` or `..` segment or a file name starting with a dot, a
  backslash, a control character, a drive colon or an empty segment (so `//etc/passwd`, `%2e%2e`, `%5c` and `%2f..` are all
  refused; a name that is not valid UTF-8 is a 400, and a Windows device name such as `CON`, `NUL`, `COM1` or `LPT1`, with or without an
  extension, is refused on every system), and only a regular file inside the build folder is sent. A request head is at most 32 KB (431), a log body 16 KB (413), 8 connections
  are answered at a time and 32 wait (more are closed), and a connection that sends nothing for 5 seconds is closed. Requests
  are answered on the server's own threads: the editor's UI thread never waits for them. A 400, 403, 413 or 431 answer is followed by a
  short lingering close (the server finishes sending, then reads what is left of the request for up to half a second), so the client
  reads the status instead of a reset connection. The token comes from the operating system's random generator and is compared
  in constant time. In the editor `project.serve_web` never waits either: it answers `state: "starting"` while a helper thread
  starts the server and makes the first export, and the caller repeats the call (same arguments) until `state` is `ready`; a
  start that failed is reported as the error of that call. The CLI, `factoria mcp` and `factoria session` wait for the first
  export.
- **The phone's console.** The served page posts what the game logs (`console.log/warn/error`, uncaught errors) to
  `__fa/log`; the lines are written to the engine log with category `phone`, so they show in the editor's Console and
  in `game.logs`. At most 600 lines per minute, 1000 bytes each, a line break in a message becomes a space; when a minute ends
  with lines dropped, one warning says how many.
- **Plain http.** The page is not served over https, so a phone's browser may call it "not secure", and features that need a
  secure context are not available there (the game falls back where it can: audio uses the `ScriptProcessorNode` when the
  `AudioWorklet` is missing). Whether a feature works on the phone is for the phone's browser to say; the log line in the
  Console tells.

The **Play on phone** part of the editor's Devices panel (File > Play on Phone...) is the front for this command
([EDITOR.md](../editor/EDITOR_SETUP.md#play-on-phone)).

### Playable ads: platform `playable`

`factoria export --platform playable` (aliases `playable-ad`, `ad`; the `project.export` argument `platform: "playable"`) writes
a playable ad for an ad network into `<out>/<slug>-playable/`: ONE html page built like `--platform web --single-file` (the page is
always one file, the size limit is `singleFileMaxMb`, and a threaded web player is refused for the same reason: an ad runs in a frame
without cross-origin isolation headers), with the ad wrapper around the game: MRAID start and pause, the network's Install call, an
end card, an Install button and a hint hand. Its options and what the page does for each network are in
[Playable ads](EXPORTING_PLAYABLE.md). It carries the small web player (`web-playable`, with no 3D or physics 3D) when one is
installed or built, and the full one, with a warning, otherwise ([which player](EXPORTING_PLAYABLE.md#which-player-the-page-carries));
a `web` export never takes the small one. The full web player is far bigger than most ad networks allow (2 to 5 MB): the export still writes the page and the size finding of the network says by how much it is over (a warning; with `--strict` an error of the network fails the export after the files are written, except for a network that measures a zip, where the page is measured as one html and over is only a warning). Only `singleFileMaxMb` refuses a page by its size. `--network` takes one of the ids of the table (an unknown one is refused with the closest ids, e.g. `unity` names `unity_ads`), and `--network` and the other playable options are refused with any other platform. The report's `playable.checks` holds the per-network size and API
findings ([Checks per network](EXPORTING_PLAYABLE.md#checks-per-network)). Before anything is built, the export also reads the game
against the small player: a 3D component in a scene or prefab, a script that calls a command or a script native of a cut feature
stops it with the file and the JSON pointer or line ([What the export checks](EXPORTING_PLAYABLE.md#what-the-export-checks)); a `web`
export of the same game is not checked.
