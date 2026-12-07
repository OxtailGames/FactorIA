# What's new in FactorIA

The editor shows these notes when it offers an update, and each release on GitHub uses its section. Newest first.

Older versions, one file per minor version with its patch releases: [0.44](changelog/0.44.md), [0.43](changelog/0.43.md), [0.42](changelog/0.42.md), [0.41](changelog/0.41.md), [0.40](changelog/0.40.md), [0.39](changelog/0.39.md), [0.38](changelog/0.38.md), [0.37](changelog/0.37.md), [0.36](changelog/0.36.md), [0.35](changelog/0.35.md), [0.34](changelog/0.34.md), [0.33](changelog/0.33.md), [0.32](changelog/0.32.md), [0.31](changelog/0.31.md), [0.30](changelog/0.30.md), [0.29](changelog/0.29.md), [0.28](changelog/0.28.md), [0.27](changelog/0.27.md), [0.26](changelog/0.26.md), [0.25](changelog/0.25.md), [0.24](changelog/0.24.md), [0.23](changelog/0.23.md), [0.22](changelog/0.22.md), [0.21](changelog/0.21.md), [0.20](changelog/0.20.md), [0.19](changelog/0.19.md), [0.18](changelog/0.18.md), [0.17](changelog/0.17.md), [0.16](changelog/0.16.md), [0.15](changelog/0.15.md), [0.14](changelog/0.14.md), [0.13](changelog/0.13.md), [0.12](changelog/0.12.md), [0.11](changelog/0.11.md), [0.10](changelog/0.10.md), [0.9](changelog/0.9.md), [0.8](changelog/0.8.md), [0.7](changelog/0.7.md), [0.6](changelog/0.6.md), [0.5](changelog/0.5.md), [0.4](changelog/0.4.md), [0.3](changelog/0.3.md), [0.2](changelog/0.2.md), [0.1](changelog/0.1.md).

## Unreleased

- **Palette and dither as a post effect (M80.2, runtime).** `PostProcess.paletteEnabled` limits the finished picture to a palette: a built-in
  name (`1bit`, `handheld4`, `grey4`, `grey8`, `pc16`, `rgb332`, `websafe216`) or a project `.pal`, `.gpl`, `.hex` or `.png` file in `palette`, with the
  nearest colour chosen in OKLab. `paletteDither` (`none`, `bayer2` .. `bayer16`, `clusteredDot`, `blueNoise`), `paletteDitherStrength` and
  `paletteDitherScale` spread the colours that are not in the palette over neighbouring pixels. It runs in the final pass after the grain and before
  the colour filter, and the one-step banding noise is off while it is on. Error-diffusion names (`floydSteinberg`...) are refused with a message that
  points to `image.dither`. A volume switches the palette name at half influence and fades the dither. The looks `1bit` and `handheld4` apply it in one
  command. Off it costs nothing; on, a 1 MB table is made when first used and released after about 120 drawn frames. `render.supports` row `palette`,
  custom post position `before:palette`; docs/rendering/RENDERING_POSTPROCESS.md, "The palette".

- **Display screens (M80.3).** `render.screen` in `factoria.json` and `window.screen` show the finished picture the way a CRT (scanlines, a phosphor
  mask, curvature, bloom, afterglow, vignette), an LCD (a pixel grid, ghosting, a backlight tint), a composite signal (NTSC or PAL colour bleed and dot
  crawl) or a VHS tape (tracking bands, noise, colour shift, line wobble) would. It is one pass at the end of the frame, after the HUD and before the
  accessibility colour filter; with `render.lowRes` on the pattern follows the pixels of the low-resolution picture. `none` (the default) draws no
  pass and makes no image, so off draws what earlier versions draw. The curvature bends the drawing, not the pointer. `render.supports` has the rows
  `screen.crt`, `screen.lcd`, `screen.composite` and `screen.vhs`. See docs/rendering/RENDERING_SCREENS.md.
- **Text screen (M80.3).** `render.screen.mode` `"text"` (and `window.screen = { mode: "text", text: {...} }`) draws the picture as a grid of glyphs of a
  font: a downsample pass makes one texel per cell (mean colour, brightness, edge direction) and the screen pass draws the glyph of a `charset` (dark to
  light) that the brightness picks, in the colour of the cell (`colors` `cell`), in one colour (`mono`) or in the nearest colour of a palette
  (`palette`), on black or on a dimmed cell colour (`background`); `edges` draws `| / - \` along strong edges. `font` is `builtin:pixel`, the built-in
  font or a project font, `cellWidth` and `cellHeight` default to the font's cell. The glyph atlas and the cells image exist only while the mode is
  on. `render.supports` has the row `screen.text`. Also: if the screen's images cannot be made the picture is still drawn with the accessibility colour
  filter, and a failed image for the persistence of a CRT or LCD only drops the persistence. See docs/rendering/RENDERING_SCREENS.md.
- **Low-resolution rendering (M80.1).** `render.lowRes` in `factoria.json` and `window.lowRes` draw the game at a fixed console-like size
  (320x240, 256x224, 160x144...) and scale it to the window by whole pixels (`integer`), by aspect (`fit`) or to fill (`stretch`), with a
  `nearest`, `sharpBilinear` (hard pixels, smooth one-pixel edges at any scale) or `linear` filter, an optional `pixelAspect` (8/7 for a 256x224
  console) and the HUD drawn into the low picture or over it at the design size (`hud`). It wins over `window.renderScale`, the dynamic
  resolution and the upscalers while it is on, changes no design coordinate or pointer position, and off draws what earlier versions draw.
  `render.supports` has a `lowRes` row. See docs/UPSCALING.md, "Low-resolution rendering".

- **More dither methods, palette files and indexed PNGs in the image tools.** Every place that takes a dither accepts
  `bayer16`, `clusteredDot`, `blueNoise`, `sierra`, `sierraLite`, `burkes`, `jarvis` and `stucki` next to the old ones (an
  unknown name suggests the closest). A palette can be a built-in name (`pc16`, `handheld4`, `grey4`, ...), and
  `image.palette.list` / `image.palette.import` read `.pal` (JASC and RIFF), `.gpl`, `.hex` and pictures.
  `image.export {indexed: true}` writes an indexed PNG (the document's palette order, or `palette`, or the picture's own
  colours; `tRNS` for transparency). The style rule `maxColorsPerSprite` reports pictures over a colour limit, and the
  `quantize` adjustment's `maxColors` reduces them.
- **Retro 3D look (M80.4, runtime).** Per `MeshRenderer` (`vertexSnap`, `affine`, `filter`, `colorDepth`, `colorDither`; inherit by default) and for the
  whole game in `SceneSettings` (`retro3dVertexSnap`, `retro3dAffine`, `retro3dFilter`, `retro3dColorDepth`, `retro3dColorDither`): vertex snapping to a
  grid of screen pixels, affine texture mapping, nearest texture filtering, a low colour depth with an optional 4x4 ordered dither. `SceneSettings.fogMode`
  `linear` with `fogStart` and `fogEnd` is the draw-distance fog of early 3D consoles. All off by default and free when off: a scene that sets none
  is drawn as before. `renderer.supports` row `retro3d`; docs/rendering/RENDERING_RETRO3D.md. The mesh template changed, so the twins of the
  renderer's fixture materials were regenerated.

## 0.45.0

Ownership a game can trust, on every store and on the web (M149): `platform.ownership()` answers whether the player owns the game and each DLC, and how (`purchased`, `familyShared`, `free`), from Steam, Google Play and the App Store, and the game's validator checks the store's proof (`POST /v1/ownership`: Play Integrity, App Attest, AppTransaction and Steam session tickets, each proof accepted once) before `verified` is true. Purchases carry an integrity token the validator checks too (`integrity.require`). A `--release` Steam build starts through Steam (`export.steam.requireSteam`), an Android player notices an APK signed with another key, and a web export runs only on the hosts and inside the pages the developer lists (`export.web.allowedHosts`, `frameAncestors`). Plugin API version 6 lets a plugin read the game's settings and end the game at start.

- **Steam ownership is verified by the validator.** With a game validator, the Steam plugin's `platform.ownership()` also
  sends a `steamTicket` proof: a web API session ticket made for the request's nonce (it waits up to 20 s for the ticket;
  without one the answer stays unverified and the plugin logs it once; the ticket is never logged). The new `steamTicket`
  judge of `POST /v1/ownership` (`integrity.steamTicket`, needs the `steam` section) asks Steam who holds the ticket
  (`AuthenticateUserTicket`, identity = the nonce) and then `CheckAppOwnership`: `owned` is `ownsapp`, `ownershipKind` is
  `familyShared`, `purchased` or `free`, and `dlcAppIds` (up to 64) fills the answer's `dlc`. A refused ticket is
  `403 invalid_proof` with Steam's reason, Steam down is a retryable `503 store_unavailable`, and a ticket is accepted once within `maxAgeSeconds`.
  The engine now accepts `steamTicket` as a proof kind from a backend.

- **Steam: start through Steam, `requireSteam`, `platform.ownership()`.** A `--release` export that ships the Steam plugin and
  has `export.steam.appId` now requires Steam by default (`export.steam.requireSteam`; without an `appId` it warns
  `requireSteam not applied: no export.steam.appId`): the export writes the effective `requireSteam` and `appId` into the pack's
  `factoria.json`, and the plugin of an exported game calls `SteamAPI_RestartAppIfNecessary` before initialising Steam (the game
  quits with exit code 0 and Steam starts it), or quits with "This game must be started from Steam" when Steam does not
  start. `factoria run`, the editor and tests are never restarted or closed, and `steam_appid.txt` is still never exported
  (it would switch the restart off). The plugin answers `ownership.get`: `BIsSubscribedApp` for the game and each DLC, with
  `kind` `free` (free weekend), `familyShared` or `purchased`. Plugin API version 6 adds `read_project_json` (a bounded
  read of a JSON pointer of the game's `factoria.json`), `is_exported_game` and `request_quit`; plugins built for versions 1 to
  5 load unchanged.

- **The Android player notices a repacked APK.** A signed Android export reads the SHA-256 of the certificate the APK will be
  signed with (the release keystore, or the debug key of a `--allow-debug-key` build) with the `keytool` of its JDK, adds the
  ones of `export.android.signingCerts`, and records the list in the pack as `.signing-cert`, under the pack's signature. The
  keystore password reaches `keytool` through its environment only. An App Bundle with no `signingCerts` records nothing and warns
  (Google Play signs it again); a JDK without `keytool` stops an apk or aab export and says how to install one. At start the player
  compares the certificates the system reports for the installed app with the recorded ones: `game.integrity()` has
  `signature` (`"match"`, `"mismatch"`, `"unknown"`), `signatureDetail` and `repacked`, and a mismatch raises
  `game.on("tampered")` once with kind `"signature"`. `fa::judge_signing_certs` (`fa/core/integrity.h`) is the pure decision.
- **Export settings for stores and the web.** `export.steam` (`appId`, `requireSteam`), `export.web` (`allowedHosts`,
  `fallbackUrl`, `frameAncestors`) and `export.android.signingCerts` (SHA-256 fingerprints, `AA:BB:..` or plain hex) are read,
  checked with a JSON pointer and a hint, saved and described in the project schema; `fa::web_host_allowed`
  (`fa/core/web_host.h`) is the host matcher the web player uses.
- **The web player starts only where the developer allows.** With `export.web.allowedHosts` or `frameAncestors` set, the player
  reads them from the pack's `factoria.json` before the game starts and refuses (no script runs) on a host that is not listed
  (the developer's own computer is always fine) or inside a page that `frameAncestors` does not list, a page with no named
  frame included. It sends the page to `fallbackUrl` (or shows a link to it inside a frame), else shows a message that names
  only the address and never the lists. The export writes `_headers` (Netlify, Cloudflare Pages) and `vercel.json` with the
  `frame-ancestors` header next to `index.html` and in the zip (not for `singleFile`, which warns). `export.web` host entries are
  checked harder: a port with a leading zero or `:80`/`:443`, an IPv6 address that is not in its shortest form, a wildcard on an
  IP address and a `fallbackUrl` with a quote, angle bracket or control character are errors; `web_host_allowed` refuses a host
  holding `@`, `/`, `\`, `?`, `#`, a space or a non-ASCII byte. This is a deterrent against re-hosting, not DRM
  (docs/exporting/EXPORTING_WEB.md).
- **The Apple plugin has `integrity` and `ownership`.** `platform.integrity.token(challenge)` makes an App Attest token (one
  key per install, attested once, an assertion per call; real devices only, the Simulator answers `unavailable`) and
  `platform.ownership.get()` reads StoreKit 2's `AppTransaction` and the non-consumable DLC the player holds. The iOS and
  macOS exports write the App Attest entitlement of a plugin that asks for it: `development`, `production` with `--release`.
  The plugin's Swift logic has a self-test that runs on a Mac (`apple_plugin_selftest`).
- **A CBOR reader in the engine core.** `fa/core/cbor.h` (`cbor_decode`) reads RFC 8949 data from untrusted bytes with
  limits on size, nesting and item count; it is what the validator will use to read Apple App Attest attestation objects.
  It refuses indefinite lengths, repeated map keys, text that is not UTF-8 and bytes after the item, and has its own fuzz
  target (`cbor`).
- **The validator judges Play Integrity proofs.** `POST /v1/ownership` takes a store's proof (`{proof: {kind, token}}`, with
  the request's nonce as the challenge) and answers a signed verdict (`owned`, `ownershipKind`, `verdict`); the Google Play
  judge (`integrity.playIntegrity` in `validator.json`) decodes the token with Google and checks the package, the nonce, the age,
  the app, the device and the licence, each in the verdict. A purchase's `integrityToken` goes through the same judge: its
  verdict is journaled and answered, and refuses the purchase only with `integrity.require: true`. The Google service-account
  sign-in is now shared by the purchase checker and the judge. A purchase's `integrityChallenge` must be the request's own
  `nonce` (`400 integrity_challenge_mismatch`; the engine's purchase gate does it), `integrity.require: true` with no judge of a
  store is an error at start, and with `require` off a Play Integrity that is down is not asked again for 5 seconds.
- **The validator judges Apple's App Attest and AppTransaction.** `integrity.appAttest` (`appId`, `environment`) checks the
  plugin's token: a key's attestation once (against Apple's App Attestation Root CA) and an assertion over the request's nonce
  with a counter that only rises, kept with the keys in `<dataDir>/appattest.jsonl`; it says the genuine app on a genuine device
  made the request (`owned: false`) and is the device check of a purchase's `integrityToken` (`integrity.require` covers it).
  `integrity.appTransaction` judges the signed AppTransaction (`owned`, `ownershipKind: "purchased"`; a bearer token, so it
  proves the player got the app, not which device asks; a token seen again within `maxAgeSeconds` is answered but not journaled
  again). A token is used once: a second send is `403 proof_reused`. An
  attestation's certificate lives about three days, so a key first seen by the validator later fails `attestation_chain`.
- **Verified ownership.** With `platform.validator.url` set, `platform.ownership()` sends the store's proof to the
  validator's `POST /v1/ownership` with a fresh nonce, checks the signed answer (key, game, nonce, kind, time within an hour)
  and resolves `verified: true` with the server's `owned`, `kind` and `dlc`; any failure keeps the store's own answer with
  `verified: false` and a `validatorError {code, message}`. The proof token never reaches scripts or logs.
  The fake backend's call log hides every proof token and marks an ownership answer the services reject as failed; the
  Apple plugin's App Attest call stops at 25 s (`network`), answers `unavailable` while the keychain is locked instead of
  making a second key, and refuses a token over the validator's 16 KB; a Google Play ownership answer has `kind: "unknown"`.
- **Two fuzz finds fixed.** An OBJ face vertex with no position (`f /1/1 ...`) read the position before the first one;
  it is now an error with the file and line that shows how a face is written. A corrupt MPEG-1 stream whose motion vector
  pointed at the last row of a picture made the video decoder read up to a row past its frame memory; every allocation of
  the decoder now has a zeroed tail that covers that read. Both inputs are in the fuzz corpus (`ctest -L fuzz`).

