# Playable ads

[Back to exporting](../EXPORTING.md)

`factoria export --platform playable` (aliases `playable-ad`, `ad`; the `project.export` argument `platform: "playable"`) turns the
game into a playable ad for an ad network: ONE html page with the game inside and a wrapper around it that follows the rules of ad
networks (start when the ad is viewable, pause when it is not, the network's own Install call, an end card). It is built like
`--platform web --single-file`: everything is inlined, nothing is fetched, a threaded web player is refused (an ad runs in a frame
without cross-origin isolation headers), and the page is refused over `singleFileMaxMb` (default 64; ad networks take 2 to 5 MB, so
set the real limit when you know it). The export goes to `<out>/<slug>-playable/` and the report says `platform: "playable"`.

```bash
factoria export --platform playable --network unity_ads \
  --store-url https://play.google.com/store/apps/details?id=com.example.game
```

What the report holds: `artifact` and `format` (`html`, or `zip` for google and tiktok), and a `playable` block with what was
written (`network`, `package`, `page`, `files`), the Install call (`installCall`), the rules the page follows for that network
(`rules`), the scripts the page loads from outside (`externalScripts`: only Google's own exit API), which store URLs were set, the
end card, and `checks`. `checks` is empty for now: the per-network size and API checks are added to the report later, and today the
only limit that is checked is `singleFileMaxMb`. The table of networks the rules come from is `tools/common/data/ad_networks.json`
(embedded in factoria; it says where each figure comes from and when it was compared with the networks' own pages).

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

## What the page does

For every network:

- Nothing is loaded from the network: no `fetch`, no external URL in the page (Google's `exitapi.js` tag, which Google requires, is
  the one exception and only for `network: "google"`). The licenses of the engine code travel inside the page as a text block.
- The sound starts after the first touch (the page keeps every `AudioContext` suspended until then, and while the ad is not viewable).
- The first touch never opens the store. The Install buttons show after it (the small one) or at the end (the end card).
- It fits any size and both orientations (the canvas fills the frame; `orientation` of factoria.json goes into the Google meta tag
  and TikTok's `config.json`).
- With `mraid` (AppLovin, Unity Ads, ironSource and any other MRAID network): the game starts only after the `ready` event and
  when `isViewable()` is true, pauses on `viewableChange(false)` and goes on when it is viewable again, takes its size from
  `getMaxSize()` and `sizeChange`, never calls `expand`, `resize` or `close`, and installs with `mraid.open(url)`.

| Network | Install calls | Package |
|---|---|---|
| `google` | `ExitApi.exit()`; no use of local or session storage (the game gets an in-memory stand-in); `ad.orientation` meta tag and the `exitapi.js` script tag in `<head>` | zip with `index.html` |
| `meta` | `FbPlayableAd.onCTAClick()` | one html |
| `applovin`, `unity_ads`, `ironsource` | `mraid.open(url)` | one html |
| `mintegral` | `install()`, with `gameReady()` when the game starts and `gameEnd()` when it ends | one html |
| `vungle` | `parent.postMessage('download', '*')`; `'complete'` when the game ends | one html |
| `tiktok` | `window.openAppStore()` | zip with `index.html` and `config.json` (`playable_orientation`) |
| `moloco`, none | the first of `ExitApi.exit()`, `FbPlayableAd.onCTAClick()`, `window.openAppStore()`, `mraid.open(url)` that exists, else `window.open(url)` in a new tab (what you get opening the file in a browser) | one html |

Some of these rules come from third-party descriptions and not from the networks' own pages (`unverified` in the table:
Mintegral, Vungle, Moloco, parts of Google, Meta and TikTok). Google and TikTok get a zip because their pages demand one; every
other network gets one html page, even where the table says its size is measured on a zip (`measuredOn`). Try the upload in the
network's own tester before you run a campaign.

## From the game's scripts

```js
playable.end("won");   // the game is over: "won" (default) or "lost"; the page shows the end card
playable.install();    // the player pressed a button in your game that means "install"
```

`playable.install()` opens the store only when it runs from the handler of a touch that is not the first one (within a second of
it): a store that opens by itself is what the networks reject. Otherwise the page logs a warning and does nothing. The calls are
harmless no-ops in a native build, in the editor and in `factoria run`; a headless run or test records them
(`game.playableEvents()`).

On the web the player calls `window.faPlayable(kind, result)` of the page (`kind` is `"end"` or `"install"`).

## Trying it

Open the page in a browser: without a network it behaves like an ad outside any network (the touch hides the hint, shows the
Install button, Install opens the store URL in a new tab). The MRAID path is tested in Node against a fake `mraid`
(`platforms/web/playable.test.mjs`, a ctest case when Node.js 20 or newer is installed), not in a real network's tester.
