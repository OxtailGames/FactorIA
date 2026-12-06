[Back to the index](../README.md)

# Commands: platform

## `platform.add_backend` (modifies state)

Since 0.2.0.

Set up a store backend for this game: its plugin, its build and what the store needs.

Capabilities: read, writeProject, process

One call instead of the manual steps of docs/PLATFORM.md ("Store backends"): writes the backend's plugin from its template (project.new_plugin with template = backend) unless factoria.json already declares it, builds it for this computer with CMake, and adds what that store needs.

 steam: the Steamworks plugin (achievements, stats, leaderboards, Cloud saves, DLC purchases, overlay, rich presence): writes it, builds it for this computer, copies Valve's redistributable libraries from the Steamworks SDK ("sdk": its folder or .zip) next to it for Windows, macOS and Linux, and writes steam_appid.txt ("appId", default Valve's test app 480) for development. apple: the StoreKit 2, Game Center and iCloud plugin for iOS and macOS (Swift: it builds on a Mac with Xcode). googleplay: the Google Play Billing, Play Games Services and Play Integrity plugin for Android (a C bridge and a Java module; it builds with the Android SDK's NDK). admob: the AdMob ads plugin for Android and iOS: Google's consent form (UMP), App Tracking Transparency on iOS and rewarded ads. It offers only the "ads" service, so it works next to the store backend of the game. Android: a C bridge and a Java module (built with the Android SDK's NDK). iOS: Swift (built on a Mac with Xcode against Google's iOS SDK: "sdk", its zip or folder). macOS has no AdMob SDK: there the game has no ads. Run it again after a change: it keeps what is there. Returns {backend, folder, done[], nextSteps[]}: nextSteps lists what only a person can do (store dashboards, accounts). factoria.json is patched, not rewritten: only the plugins.<backend> key is added, and the other keys, their order and the layout stay as they are. With `dryRun` true nothing is written, built or copied: the result is {backend, dryRun: true, folder, files[] (what it would write), keys[] (the factoria.json keys it would write), wouldDo[], nextSteps[]}. An argument that does not exist is an error with a "did you mean" (backend-specific ones like sdk or appId are listed above and are accepted for every backend). Example: {"backend": "steam", "appId": 480}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `sdk` | string | no | (steam) The Steamworks SDK: its folder, or the steamworks_sdk_*.zip from partner.steamgames.com/downloads/list (a free Steamworks account). Valve's redistributable libraries are copied from it next to the plugin. Without it they are not copied: nextSteps says where to put them. Relative paths start in the project folder. (admob) Google's Mobile Ads SDK for iOS: its folder or the GoogleMobileAdsSdkiOS-*.zip from developers.google.com/admob/ios/quick-start. GoogleMobileAds.xcframework and UserMessagingPlatform.xcframework are copied from it into the plugin's ios/frameworks/ (git ignores them). Without it iOS is not built unless they are there already. Relative paths start in the project folder. |
| `appId` | integer | no | (steam) Your game's Steam app id, written to steam_appid.txt for development. Without it an existing steam_appid.txt is kept, else the file gets 480, Valve's test app (Spacewar), which any Steam account can run. |
| `appleSlices` | array | no | apple: which libraries to build: macos (the .dylib of a Mac app), iphoneos (an iPhone or iPad) and iphonesimulator (the iOS Simulator). Default: all three. |
| `appleBuild` | boolean | no | apple: false only writes the plugin and declares it, without building (any computer); build it later on a Mac with Xcode: cmake -S plugins/apple -B plugins/apple/build && cmake --build plugins/apple/build. Default true. |
| `playGamesId` | any | no | googleplay: the Play Games Services project id (digits: Play Console > Play Games Services > Setup and management > Configuration), written to android/src/main/res/values/games-ids.xml. Without it the backend offers purchases, the store page and Play Integrity, and no achievements, leaderboards or cloud saves. Kept as it is when not passed; "" turns Play Games off. Export again after changing it. |
| `googleplayBuild` | boolean | no | googleplay: false only writes the plugin and declares it, without building (any computer); build it later where the Android NDK is installed. Default true. |
| `admobBuild` | boolean | no | admob: false only writes the plugin and declares it, without building (any computer); build it later where the Android NDK (Android) or Xcode (iOS) is installed. Default true. |
| `admobPlatforms` | array | no | admob: the platforms the plugin is declared and built for. Default: android and ios. The iOS part is built only on a Mac. |
| `backend` | string ["steam","apple","googleplay","admob"] | yes | The store backend to set up; it is also the plugin's name. |
| `dryRun` | boolean | no | true = write, build and copy nothing: list the files and factoria.json keys it would write (files, keys) and the steps (wouldDo). Default false. |

## `platform.emit` (modifies state)

Since 0.2.0.

Send an event to the game as the store would: a purchase, the overlay opening or closing, a sign-in change.

Capabilities: read, state

`event` is "purchase" ({productId, status?: "purchased" | "pending" | "cancelled" (default purchased), transactionId?, receipt?}; a purchased one also records an unfinished transaction, made up when not given), "overlay" ({open: bool}) or "player" ({id?, name?, signedIn}). Scripts get it through platform.on(event, fn) at the start of the next frame (game.step). Fails when the game runs a real store backend. Example: platform.emit {"event":"overlay","data":{"open":true}}

| Argument | Type | Required | Description |
|---|---|---|---|
| `event` | string ["purchase","overlay","player"] | yes | The event name. |
| `data` | object | no | The event's data. Default {}. |

## `platform.remote_play_connect` (modifies state)

Since 0.3.0.

A guest joins the fake platform's Remote Play Together session, as Steam would tell the game.

Capabilities: read, state

Adds a session that remotePlay.sessions() lists and sends the game {status: "connected", session} at the start of the next frame (game.step), which platform.on("remotePlay", fn) listeners receive. `session` is {id (numbered from 1), guestName, guestId, deviceName, formFactor, resolution: {width, height}}; what you leave out is made up ("Guest 1", "fake-guest-1", "Fake device", "computer", 1920 x 1080). Returns the session. A guest's input is NOT simulated here: drive the pad the guest would use with game.gamepad(i). Fails when the game runs a real store backend. Example: platform.remote_play_connect {"guestName":"Ana","formFactor":"phone"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `guestName` | string | no | The guest's name on the store (Steam's persona name). |
| `guestId` | string | no | The guest's account id on the store (a SteamID as decimal text). |
| `deviceName` | string | no | The name of the guest's device. |
| `formFactor` | string ["unknown","phone","tablet","computer","tv","vr"] | no | The kind of device the guest plays on. |
| `resolution` | object | no | The guest's screen in pixels: {width, height}. |

## `platform.remote_play_disconnect` (modifies state)

Since 0.3.0.

A guest leaves the fake platform's Remote Play Together session.

Capabilities: read, state

Removes the session from remotePlay.sessions() and sends the game {status: "disconnected", session} (the session as it was) at the start of the next frame (game.step). Fails when no guest has that session id (the message lists the connected ones) or when the game runs a real store backend. Example: platform.remote_play_disconnect {"id":1}

| Argument | Type | Required | Description |
|---|---|---|---|
| `id` | integer | yes | The session id platform.remote_play_connect returned. |

## `platform.reset` (modifies state)

Since 0.2.0.

Reset the fake platform backend: nothing unlocked, bought or saved, no scripted answers, signed in, an empty request log.

Capabilities: read, state

Also numbers transactions from fake-1 and integrity tokens from fake-integrity-1 again, and forgets the answer of platform.ads.setUnderAge (the game asks the age again). Pending requests are not cancelled. Fails when the game runs a real store backend (the message says which and why). Tests start every file with a fresh fake already; use this between tests that share state. Example: platform.reset {}

## `platform.respond` (modifies state)

Since 0.2.0.

Script the next answer(s) the fake platform backend gives to a method: an error, an exact result, or a change to the default.

Capabilities: read, state

`method` is a platform method such as "purchases.buy" (docs/PLATFORM.md lists them all). `answer` is one of {"error": "network", "message"?, "hint"?} to reject (codes: unavailable, notSignedIn, notAllowed, unknownId, network, failed), {"result": value} to resolve with exactly that value, or any other object, which is merged into the default result: {"status": "cancelled"} cancels a purchase (and buys nothing), {"owned": false, "kind": "free"} changes what ownership.get says (the default is owned, "purchased", source "fake"). Answers are used first in, first out, one per request; `times` queues the same answer several times. Fails when the game runs a real store backend. Example: platform.respond {"method":"purchases.buy","answer":{"status":"cancelled"}}

| Argument | Type | Required | Description |
|---|---|---|---|
| `method` | string | yes | The platform method, e.g. "purchases.buy", "achievements.unlock", "cloud.save". |
| `answer` | object | yes | {error, message?, hint?} \| {result} \| an object merged into the default result. |
| `times` | integer | no | How many requests get this answer. Default 1. |

## `platform.revoke` (modifies state)

Since 0.3.0.

Take a purchase back in the fake platform backend, as a refund does, and send the game the event a real store would.

Capabilities: read, state

The product leaves purchases.restore() and its unfinished transaction is dropped; the game gets a "purchase" event {status: "revoked", productId, transactionId, receipt} at the start of the next frame (game.step), which platform.on("purchase", fn) listeners receive. Fails when the player owns no such product (the message lists the owned ones) or when the game runs a real store backend. Example: platform.revoke {"productId":"remove_ads"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `productId` | string | yes | The catalog id of the product to take back, e.g. "remove_ads". |

## `platform.serve_validator` (modifies state)

Since 0.44.0.

Run the purchase validator: checks store purchases and answers entitlements signed with the project's key.

Capabilities: read, writeAnywhere, network

Starts the validator server of docs/platform/PLATFORM_VALIDATOR.md in this process: plain HTTP/1.1 (put a TLS terminator in front of it for real players), POST /v1/purchase checks a store purchase against its store (validator.json says which stores and with what credentials), remembers what it granted in <dataDir>/grants.jsonl (a transaction granted twice answers the same entitlement) and answers {v, payload, keyId, sig}, signed with the project's Ed25519 signing key (project.keys): the game, with platform.purchases.validate on, grants only on an answer it can verify. POST /v1/time answers the server's clock, signed; GET /v1/health says who answers. Returns {running, url, port, gameId, keyId, stores, journal, warnings}. {stop:true} stops it. Limits, proxies and the rest: docs/platform/PLATFORM_VALIDATOR.md, "Limits".

The key comes from the project's key store, or from the environment variable FACTORIA_PACK_SIGNING_SEED (a server with only the game's id). The server lives in the process that runs it: `factoria validator` runs it in the foreground until Ctrl+C; a one-shot `factoria call` ends it when the call returns. Limits: 8 connections at a time (32 waiting, 4 from one address unless it is a trusted proxy), head 32 KB, body 64 KB, and 120 POST requests per client address per minute plus 6000 for all addresses together (429); behind a TLS terminator on this machine the client address is the one it forwards in X-Forwarded-For (validator.json server.trustedProxies), and the terminator must buffer whole requests. A host other than 127.0.0.1 (every interface with 0.0.0.0) needs the publish capability.

| Argument | Type | Required | Description |
|---|---|---|---|
| `port` | integer | no | TCP port to listen on. 0 (the default) picks a free one: the result says which. Default 0. |
| `host` | string | no | IPv4 address to listen on. 127.0.0.1 (the default) accepts only this computer, which is what a TLS terminator on the same machine needs; 0.0.0.0 listens on every interface (the publish capability). The traffic is plain HTTP. Default "127.0.0.1". |
| `dataDir` | string | no | Folder where the server keeps its journal of grants (grants.jsonl); created when missing. Required. A relative path is relative to the current folder of the process, not to the project. |
| `config` | string | no | Path of the server's validator.json: top-level keys are store names (fake, ...), each with that store's settings and credentials. Without it no store is configured and every purchase is refused. Keep this file out of the game project. |
| `projectDir` | string | no | A folder with factoria.json: its `id` is the game the validator serves and its signing key (from the key store or FACTORIA_PACK_SIGNING_SEED) signs the answers. Defaults to the project of this session when neither projectDir nor gameId is given. |
| `gameId` | string | no | Instead of projectDir: the game's id (factoria.json `id`); the signing key must then be in the environment variable FACTORIA_PACK_SIGNING_SEED. For a server that never sees the project. |
| `stop` | boolean | no | Stop the server (instead of starting it). Cannot be combined with the other arguments. Default false. |

## `platform.set_ad` (modifies state)

Since 0.3.0.

Script what the fake platform backend's test ad does: watched to the end, closed early, no ad to show, or consent refused.

Capabilities: read, state

`outcome` decides how every ads.showRewarded() ends until changed (and platform.reset): "watched" (the default: {rewarded: true}), "closedEarly" ({rewarded: false, reason: "closedEarly"}), "noFill" (no ad: ads.available() is false and showRewarded gives reason "noFill") or "consentRefused" (also sets gdpr and tracking to "denied"; reason "consentRefused"). `gdpr` ("granted", "denied", "notRequired", "unknown") and `tracking` ("authorized", "denied", "notDetermined", "restricted", "notRequired") are what ads.consent() answers; a denied gdpr stops every ad. `privacyOptions` ("required", "notRequired", "unknown") is what ads.consent() answers for the privacy options form: with "required", platform.ads.privacyOptions() "shows" the form. Give any of them. platform.state's fake.ads counts the ads shown and rewarded and the privacy forms shown. Fails when the game runs a real store backend. Example: platform.set_ad {"outcome":"closedEarly"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `outcome` | string ["watched","closedEarly","noFill","consentRefused"] | no | How the next ads end. |
| `gdpr` | string ["granted","denied","notRequired","unknown"] | no | What the GDPR (UMP) sheet answered. |
| `tracking` | string ["authorized","denied","notDetermined","restricted","notRequired"] | no | What the tracking (ATT) sheet answered. |
| `privacyOptions` | string ["required","notRequired","unknown"] | no | Whether the consent form for changing ad choices is required (ads.consent privacyOptions). |

## `platform.set_fake` (modifies state)

Since 0.2.0.

Change how the fake platform backend behaves: signed in or out, how many frames it holds its answers, and the time of its cloud saves.

Capabilities: read, state

`signedIn: false` makes every method but player.signIn answer notSignedIn (and sends a `player` event); `delayFrames: n` holds each answer for n engine frames (0, the default, answers at once), so a test can look at the "waiting" state of a screen and game.step() until the answer arrives. Give any of them. `cloudClock: n` sets the time (Unix seconds) the next cloud.save gets as its modified time, which cloud.stat reports; it starts at 1767225600 (2026-01-01T00:00:00Z) and goes up by one second with each save, so saves are ordered without the wall clock. `backend: "none"` makes the fake behave as the none backend (platform.has false for every service, every call rejects `unavailable`, signIn answers signed out) until platform.reset. Fails when the game runs a real store backend. Example: platform.set_fake {"delayFrames":2}

| Argument | Type | Required | Description |
|---|---|---|---|
| `signedIn` | boolean | no | false: the player is not signed in. |
| `backend` | string ["fake","none"] | no | "none": behave as the none backend until platform.reset. |
| `delayFrames` | integer | no | Frames each answer is held (0 = at once). |
| `cloudClock` | integer | no | Unix seconds the next cloud.save is stamped with (cloud.stat's modified). |

## `platform.state`

Since 0.2.0.

Show which platform backend runs, its services, the player, the declared ids and, for the fake backend, everything it holds.

Capabilities: read

Returns {backend, why, adsBackend, adsWhy, httpBackend, httpWhy, networkHosts, audience, underAge, services, player: {id, name, signedIn}, catalog: {achievements, stats, leaderboards, products, placements} (the ids factoria.json "platform" declares), pending (requests waiting for an answer), droppedEvents (events the full queue lost, oldest first), timedOut (requests the engine gave up on: docs/PLATFORM.md, "Deadlines"), fake?} where `fake` (only when the backend is the fake) is {signedIn, delayFrames, frame, achievements: {id: {unlocked, progress}}, stats: {id: value}, leaderboards: {id: best} (a daily or weekly board: "id@periodKey"), cloud: {key: text}, cloudModified: {key: unix seconds}, cloudClock, remotePlay: [session], owned: [productId], unfinished: [{transactionId, productId, receipt}], presence: {text, data}, ads: {outcome, gdpr, tracking, shown, rewarded}, scripted: {method: answers queued}, held, calls: [{seq, frame, method, args, ok, result | error, scripted?}], callsDropped}. `calls` is every request the game made, with the arguments the backend got (store ids included) and how it was answered: assert on it after game.step. Example: platform.state {}

`adsBackend` is the backend that answers ads.* (an ads plugin such as admob, the store backend when it offers ads, or "none") and `adsWhy` says why; `audience` is factoria.json platform.ads.audience and `underAge` what platform.ads.setUnderAge answered (true for a children's game, null if not asked). `httpBackend` is what answers http.fetch (the system HTTP client such as curl or winhttp in a windowed run or a shipped game, the fake in tests and headless runs, or "none"), `httpWhy` says why (also why a client cannot run) and `networkHosts` is the hosts factoria.json "network" declares.

