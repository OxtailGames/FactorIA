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

What the report holds: `artifact` and `format` (`html`, or `zip` for google and tiktok), and a `playable` block with what was
written (`network`, `package`, `page`, `files`), the Install call (`installCall`), the rules the page follows for that network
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

## Checks per network

Every playable export checks what it wrote against the rules of the network (`network` given) or of every network of the table (no
`network`), with no player or network needed: a function over the page's text, the zip's entries and the table
(`fa/tooling/export_playable_check.h`). The findings go to `playable.checks` as `{network, kind, severity, message, hint}`, in a
fixed order, and the size report prints one line per network (what it measures, the size against the limit, errors and warnings).
By default every finding is a warning in the report, whatever its `severity`: the export succeeds.

| `kind` | What it checks |
|---|---|
| `size` | What the network measures (the html, or the zip for a network that takes one) against its limit. Over the limit, the message says by how much and names the biggest parts of the page (the wasm, the game data, the player script) and the hint points at the slim web player (preset `web-playable`) and `assets.optimize_report`. A network that measures a zip but got a one-html export (everything but google and tiktok) is measured on the html, which is larger than its zip: over is then a warning, zip the page to measure it. Meta also limits the html file inside the zip. |
| `external_url` | An address, `fetch(`, `XMLHttpRequest`, `sendBeacon(`, `WebSocket(`, a `<script src>`, `<link href>` or `url()` that the network's rule does not allow (`none`, a list of hosts, only https, or unknown: a warning). The page outside its data blocks is read, and the game's own scripts (`scripts/**/*.js` of the project) by name; the engine's player and the licenses are not. |
| `forbidden_api` | An API the network forbids (local and session storage for Google) in the page or in the game's scripts. |
| `missing_cta` | The install call of the network is not in the page, its required script tag (`exitapi.js`, `playable-sdk.js`) is missing, or there is no store URL on a network that opens it from the page. A page for no network has no such tags: google and tiktok report them. |
| `orientation` | The network needs a declared orientation (Google's `ad.orientation` meta tag, TikTok's `config.json`) and the export has none; or `factoria.json` says `any`, so the page declares both (a warning). |

With `strict: true` and a `network`, an `error` finding of that network makes `project.export` return an error AFTER the files are
written: they stay on disk, and the message holds the findings and the table. Without `network` nothing is blamed (every network is
checked, and the table shows which ones pass), so `strict` has no effect.

The table says when it was compared with the networks' own pages (`checkedOn`, and a `sources` list per network), and a network with
`unverified: true` has figures taken from a page that could not be read in full or from third parties: the line says
"[limits unverified]" and its size findings are warnings. Networks change their rules: before a campaign check the figures at the
`sources` of `tools/common/data/ad_networks.json` and the network's own tester. Google's size is 5 MB and 512 files for App campaigns
(the page "About HTML5/Playable ads for App campaigns"); the 1 MB figure of other Google pages belongs to other products. An export
for a single html page also deletes the zip an earlier export of the same game left next to the folder (`<slug>-playable.zip`), so an
old zip is not uploaded by mistake.

## From the game's scripts

```js
playable.end("won");   // the game is over: "won" (default) or "lost"; the page shows the end card
playable.install();    // the player pressed a button in your game that means "install"
```

`playable.install()` counts only when the game calls it within a second of a touch that is not the first one: a store that opens
by itself is what the networks reject, and otherwise the page logs a warning and does nothing. The call runs in the game's frame,
which a browser does not treat as the player's own action (it may block a new tab opened there), so the page queues it and opens
the store when that touch ends (pointer up, click or key up). A touch that ends more than a second after the call drops it.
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
  `tilemap.generate*`, `play.sessions`, `play.report`, `ui.check_layout`, and native plugins;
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
