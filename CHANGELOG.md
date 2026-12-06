# What's new in FactorIA

The editor shows these notes when it offers an update, and each release on GitHub uses its section. Newest first.

Older versions, one file per minor version with its patch releases: [0.43](changelog/0.43.md), [0.42](changelog/0.42.md), [0.41](changelog/0.41.md), [0.40](changelog/0.40.md), [0.39](changelog/0.39.md), [0.38](changelog/0.38.md), [0.37](changelog/0.37.md), [0.36](changelog/0.36.md), [0.35](changelog/0.35.md), [0.34](changelog/0.34.md), [0.33](changelog/0.33.md), [0.32](changelog/0.32.md), [0.31](changelog/0.31.md), [0.30](changelog/0.30.md), [0.29](changelog/0.29.md), [0.28](changelog/0.28.md), [0.27](changelog/0.27.md), [0.26](changelog/0.26.md), [0.25](changelog/0.25.md), [0.24](changelog/0.24.md), [0.23](changelog/0.23.md), [0.22](changelog/0.22.md), [0.21](changelog/0.21.md), [0.20](changelog/0.20.md), [0.19](changelog/0.19.md), [0.18](changelog/0.18.md), [0.17](changelog/0.17.md), [0.16](changelog/0.16.md), [0.15](changelog/0.15.md), [0.14](changelog/0.14.md), [0.13](changelog/0.13.md), [0.12](changelog/0.12.md), [0.11](changelog/0.11.md), [0.10](changelog/0.10.md), [0.9](changelog/0.9.md), [0.8](changelog/0.8.md), [0.7](changelog/0.7.md), [0.6](changelog/0.6.md), [0.5](changelog/0.5.md), [0.4](changelog/0.4.md), [0.3](changelog/0.3.md), [0.2](changelog/0.2.md), [0.1](changelog/0.1.md).

## Unreleased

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

## 0.44.1

The release build of 0.44.0 stopped at the size check of the Android x86_64 player (emulators and Chromebooks), which had grown 12% since its budget was last set, over several milestones of rendering, runtime and security work. Its budget now starts from the 0.44.0 player; nothing else changed.

## 0.44.0

Money, scores, time and saves a player cannot forge (M150): `factoria validator` is a purchase validator a game runs on its own server, with a product catalog, App Store, Google Play and Steam receipt checks built on the engine's own signature verification, grants written to a journal, a currency balance kept on the server and scores proved by replaying the run; saves are sealed with a key from the operating system's secret store, can refuse an older file put back, can follow the platform account between devices, and the slots kit offers the cloud copy when a save fails; `game.today({ source })` gives a date the player cannot move, and protected values plus a speed-up check resist a memory editor.

- **Slots kit, cloud saves.** `slots.keepLocal(id)` now uploads the save that is on this device at once (also one that
  was saved while the cloud did not answer); the slot stays device-only only when that upload fails visibly, and the player is
  not asked again about the copy they replaced. The slot row, the
  dialog and the notes say "a different copy is in the cloud" (the cloud copy can be older after a failed upload), in
  English, Spanish and Arabic. A base that cannot be stored (a full disk) is logged and no longer makes `write` throw
  after the save landed, and a cloud copy that does not open here is logged with its slot.
- **The validator holds up better against slow clients and odd inputs.** The server caps the connections one address
  holds at once (four of the eight workers; a trusted proxy is exempt, and a client that passes its own
  `X-Forwarded-For` through a trusted proxy still picks its own per-address bucket, which the docs now warn about),
  refuses a request head that runs past 32 KB with 431 and drains the body of a GET; an IPv4 forwarded entry may carry
  `:port`. The grants journal no longer holds the in-process lock while it waits for the file lock, takes the file
  lock on open too, notices a file replaced by one of equal size, keeps a hash of each integrity token instead of the
  token, and is created `0600`; `extend` errors carry a hint. A fixed port that cannot be bound says why (in use, not
  this machine's address, not allowed); the port is free again at once after a stop on Linux and macOS only
  (documented). Google: a failed token fetch is remembered from the time it happened, a resent expired subscription
  receipt is refused from memory for a few seconds, and failures are logged at most every ten seconds. Apple: a
  transaction date or quantity above the signed 64-bit range is refused, and a `.p8` key inside one pair of quotes (as
  a `.env` file keeps it) is accepted. Wallet: the file is opened under the same file lock, asking about players the
  journal does not know keeps nothing, `balances` lists only amounts above zero in `spend` too, the journal keeps at
  most 1,000,000 lines, and a failed `fsync` tells the game to ask again with the same key.
  `platform.serve_validator`'s description names the trusted proxy and the global ceiling.
- **Validator polish (money and Steam).** A consumable with `currency` sold through a store that cannot prove the
  player is refused at start (and at run time before the grant is written) unless `wallet.unverifiedPlayers` is set;
  `wallet_full` on a purchase is retryable. Steam purchases and proved scores need the session ticket; the order's
  item, amount and currency are checked before `FinalizeTxn` (after it, only the item and the player); the ticket is
  not stored in the grants journal; the Steam plugin keeps each ticket alive for five minutes and the script reuses
  one for a minute (docs/platform/PLATFORM_VALIDATOR_STORES.md); the plugin holds at most 64 live tickets (the oldest is
  cancelled past that), and `wallet.jsonl` is `0600` on Linux and macOS like the grants journal (a file that already
  exists with wider rights is closed to others at start); a Google token failure is not remembered across a wall clock
  that stepped back, a long journal or wallet read keeps the file lock fresh, and a Windows port that is refused for
  access names the reserved port ranges.
- **Currency kept on the validator: a balance a save file cannot edit.** A consumable of the validator's catalog may say `"currency": {"gems": 100}`; a purchase the validator validates credits it once per transaction (the purchase answer carries a `wallet` object), and the game reads and spends it with `platform.wallet.balance()` and `platform.wallet.spend(currency, amount, key, reason?)` (`platform.has("wallet")` when the project has a `platform.validator.url`). Two new routes, `POST /v1/wallet/balance` and `/v1/wallet/spend`, answer signed with the game's nonce; a spend is idempotent by its key (asking again after a lost answer takes nothing more), a balance never goes below zero, and the journal `wallet.jsonl` is append-only under the same file rules as `grants.jsonl`. With Steam the player comes from the session ticket, never from the body; for the other stores nothing proves who sends a request, so they are refused unless `validator.json` says `"wallet": {"unverifiedPlayers": true}`, which keeps a balance for the id the game sends and protects nothing ([Currency kept on the server](docs/platform/PLATFORM_VALIDATOR.md#currency-kept-on-the-server)). The validator's page was over the size budget: the store checks moved to `docs/platform/PLATFORM_VALIDATOR_STORES.md`.
- **The validator checks Steam microtransactions.** A `steam` section in `validator.json` (`appId`, `publisherKeyEnv` (the NAME of the
  variable that holds the publisher Web API key), `sandbox`, `currency`, `language`) adds the Steam checker: `POST /v1/steam/init` starts an
  order (`InitTxn`) for a catalog product with the player taken from a session ticket (`ISteamUserAuth/AuthenticateUserTicket`), and
  `POST /v1/purchase` with `store: "steam"` and the order id asks `QueryTxn`, finalises an approved order (`FinalizeTxn`) and grants only
  one Steam says succeeded, for the order's player. The catalog's `steam` key is an item id or `{itemId, amount, currency, description,
  category}`; `sandbox` uses `ISteamMicroTxnSandbox`. The ticket check is a helper of its own (`steam_resolve_ticket`) that other routes
  can call. The Steam plugin gets `platform.integrity.token(challenge)` (a `GetAuthTicketForWebApi` ticket) and
  `plugins.steam.expectOrder(orderId, itemId)`, and turns the overlay's `MicroTxnAuthorizationResponse_t` into a `purchase` event; a game
  still writes the init request itself (`http.fetch`), as one `buy` call for Steam consumables is not there yet
  (docs/platform/PLATFORM_VALIDATOR_STORES.md, "Steam"). Also in the validator: two catalog products with one store id for one store are refused
  when the file loads (with both JSON pointers), product ids in JSON pointers are escaped as RFC 6901 asks, the unknown-product warning is
  trimmed and logged at most once every ten seconds, and the docs gain the refusals every store shares and say that a product removed
  from the catalog answers `unknown_product` even for a retry of a purchase already granted.
- **Scores with a proof: the validator plays the run again before a leaderboard sees the score.** `platform.leaderboards.submit(board, score, {proof})` takes `"replay"`, `"limits"` or `"none"` (the default: a call without the option is unchanged), plus `level` and `timeMs` for limits; the answer gains `proof`, `verified` and `forwarded`. A board declares its proof in `factoria.json` (`platform.leaderboards[].proof`, and `limits`: `maxScore`, `minScore`, `minTimeMs` as one number or one per level; a board with a proof needs `platform.validator.url`). With `"replay"` the engine records the input from the first frame (up to 108,000 frames) and the game sends it, compressed (zlib, base64url, 4 MB of request body, 64 MB unpacked), with the score, the seed and the build's `version` to the validator's new `POST /v1/score`. The validator finds that version in `scores.builds` of its `validator.json`, plays the recording headless with `factoria run --headless --input --seed` in a child process of its own (a wall limit everywhere, a CPU limit on Linux and macOS, a memory cap on Linux, at most `scores.maxConcurrent` at a time: a full pool answers a retryable `503 busy`, a child that runs out of time a retryable `replay_timeout`) and signs an accept only when the replay submitted exactly that score to that board at that frame; an edited score, an edited recording or a recording of another build is a `score_mismatch`. `"limits"` refuses impossible scores (over `maxScore`, under `minScore`, faster than `minTimeMs`) without a replay. An accepted score is forwarded by the validator to Steam (`ISteamLeaderboards/SetLeaderboardScore`, the publisher key read from an environment variable, `scores.steam.baseUrl` injectable for tests; the response format was not checked against a live Steam); for the other stores the game submits after the signed accept. A headless run (`factoria run --headless --json`) now lists the submitted scores in the report's `scores`. The store's board and period always come from the build's catalog, never from the request (a daily or weekly board's `periodKey` must be a valid date of the current periods, else `bad_period_key`); the validator refuses to start when a build's `platform` section has an error, takes at most `scores.maxConcurrent` 1 to 6 replays, and ends its children and answers `503 shutting_down` when it stops (on Linux a child also dies with a killed server: `ProcessOptions::dieWithParent`). A Steam forward counts against `maxConcurrent`, the recordings an earlier run left are removed only when 15 minutes old, and a body of `/v1/score` that arrives slower than 8 KB/s is dropped. The Steam `baseUrl` must be https (loopback excepted). Read what a proof does not cover: the player's id is not checked yet, a player can search seeds offline, and the recording is of the session from frame 0. See [Scores](docs/platform/PLATFORM_VALIDATOR.md#scores-a-leaderboard-entry-with-a-proof).
- **The validator has a product catalog, so a grant never takes its product or type from the client.** `validator.json` gets a `products` section, `{"<gameProductId>": {"type": "consumable" | "nonConsumable" | "subscription", "apple": "<store id>", "google": "<store id>", "steam": "<id>"}}` (store keys optional, default the game's id; unknown keys and wrong types stop the start with the JSON pointer and a "did you mean"). `POST /v1/purchase` now takes the store id and the type from it: a product that is not listed is a signed `unknown_product`, a receipt for another store id or of another kind than the catalog's is `product_mismatch`, so a cheap receipt sent under an expensive product id is refused; the request's `storeProductId` and `productType` are still accepted but ignored. Without `products` only the `fake` store works; a real store is refused with `no_catalog` and the start says so. The Apple checker reads its `.p8` key through the same environment lookup as the Google one (`ValidatorOptions::env`).
- **The validator checks Google Play purchases.** A `google` section in `validator.json` (`packageName`, `licenseKey`, `developerApi: {serviceAccountEnv}`, `enabled`) adds the Google Play checker. Offline, it verifies the SHA1withRSA signature of the Play Billing receipt (`signedData`, `signature`) with the app's licence key and that it names this package, product and purchase token; a pending purchase is a retryable `pending`. Online, it signs a service-account JWT (read from the environment variable the section names, never from the file), keeps the OAuth2 access token until a minute before it expires (one request for all threads), and asks `purchases.products.get` or `purchases.subscriptionsv2.get`: refunded, pending or already consumed purchases and expired, paused or on-hold subscriptions are refused, a subscription's `expiresAt` is Google's, and an unreachable Google, a 5xx or a service account without permission is a retryable `store_unavailable`. With both set up the receipt is checked first and Google decides; a subscription needs the Developer API. The game's `productType` is only a hint: a signed receipt with `autoRenewing` is a subscription's, and online Google's answer decides what is granted (a consumed token is refused whatever the game says). The transaction id is the purchase token. Answers to the game never carry the service account, the variable's name or Google's own words (they go to the log), and a failed token request is remembered for 5 seconds. A subscription whose period has ended is checked again even for the same receipt, and a renewal is recorded as an update line of its grant in `grants.jsonl` (the expiry only rises). Mistakes in the section stop the server with the JSON pointer and a "did you mean". New `rsa_sign_pkcs1_sha1` for test receipts. See [Google Play](docs/platform/PLATFORM_VALIDATOR_STORES.md#google-play).
- **Saves keep a key the save folder does not hold, and refuse an older file put back.** A sealed save (`storage.set(key, value,
  {encrypt: true})`) now mixes a secret from the system's store (Keychain, Keystore, DPAPI, Secret Service, WebCrypto) into its
  key (file format `"keyVersion": 2`), so a save copied to another device does not open; where there is no store the key of
  before is used and a file of before always opens. `{encrypt: true, rollback: true}` numbers each write of that key and keeps the
  number in the store, so an older file put back is refused. A save the store keeps from opening says why: `storage.problems`
  lists `{key, reason, message}` (`keyLost`, `counterLost`, `rolledBack`, `unavailable`, `busy`), the file stays in place,
  `set` and `setAsync` throw and reject with the same `.reason`, and `storage.resetProtection(key?)` is the game's way to start fresh
  or accept a file. `storage.list` shows `keyVersion` and `rollback` (docs/scripting/SCRIPTING_UI_SCENES.md, "Encrypted saves").
  Also: a private file write (`fs::write_private_new`) deletes only the leftover temporary files of a crashed write that are a minute
  old, never another writer's file in flight; the Android store publishes its security level without a data race; the Apple store
  forgets which keychain it last used at every call.
- **Sealed saves: no silent downgrade.** A plain `storage.set(key, value, {encrypt: true})` never replaces a `keyVersion` 2 save
  (or a key listed in `storage.problems`) with a v1 one when the store does not answer: it throws, and `setAsync` rejects, with
  the typed `.reason`, and only `storage.resetProtection(key)` or `storage.remove(key)` lift it. A file of a `rollback` key
  without a save number is refused as `rolledBack`. Once the store answers, every v1 file is sealed again as v2 at load and the
  store counter `sv-migrated` marks the device as moved: a v1 file dropped in afterwards is refused as `rolledBack` (the game
  accepts it with `storage.resetProtection(key)`); with no store nothing changes. `storage.resetProtection()` with no key is
  refused unless `storage.problems` has a `keyLost` entry or `{force: true}` is passed. A write whose counter another copy of the
  game raised meanwhile is written again once with the next number. A store that fails is asked once per load. Web: the store is
  prepared in `Engine::init` and not at all for a game with no secret; the first `rollback` write of a key answers `unavailable`
  once.
- **The saves' secret leaves the pack, saves can follow the account, and a failed save offers its cloud copy.** A release export
  with `encrypt` or `sign` protection writes the project's `storage.encryptionSecret` (128 bytes at most; longer is an export
  error) into the player binary's slot, masked, and takes it out of the pack's `factoria.json`, so unpacking the game or running
  `strings` no longer shows it (a debugger still does; the slot keeps version 1 and announces the field with flag bit 2; the iOS
  blob is 249 bytes with it, and Android's Gradle task reads it from the project). `storage.set(key, value, {encrypt: true, cloud:
  true})` seals a save with a key made from the secret and the signed-in platform account (`"keyVersion": 3`), so any device of the
  account opens it and a file copied to another account does not, and the engine copies the file to the player's cloud as `save.<key>`;
  the account id is not a secret and nobody signed in throws `notSignedIn`. `storage.problems` entries gain `cloud` and the reasons
  `notSignedIn`, `otherAccount` and `damaged`; `storage.restoreFromCloud(key, {force})` brings the copy back. `storage.remove` and
  `clear` forget a key's rollback counter, a new key on a device that already moved to v2 throws `unavailable` instead of writing v1
  while the store is down, and a load reads the rollback flag once instead of one counter per key. The Slots kit gains `rollback`
  (on with `encrypt`, off with `cloud`: the counter is per device) and `cloud`, shows why a slot did not open and offers to
  restore the cloud copy. `storage.peekCloud(key)` reads a cloud copy without changing anything; with `cloud` the kit compares each slot with its cloud copy per account, marks a slot whose copy another device made (`peek(id).cloudNewer`), asks the player when another device saved (the slot screen says "A newer copy is in the cloud" in en, es and ar) and saves on the device (`storage.set` option `upload: false`) while the cloud does not answer; `slots.write` throws (`overwriteNewer: true` after the player chose) instead of saving over it; `slots.keepLocal(id)` remembers "keep this device's copy" until the cloud copy changes. An account change drops the account-bound values in memory and reads them again, `storage.remove` of an
  `otherAccount` or `notSignedIn` key leaves the signed-in account's cloud copy, and `restoreFromCloud` needs a v3 copy and keeps the
  file it replaces. The export's secret scan forgets only the storage secret's own finding, not another secret on the same line.
  The reference and the Slots kit's locales are updated (docs/scripting/SCRIPTING_UI_SCENES.md, "Encrypted saves").

- **The engine can verify signed purchases and tokens (the base for App Store and Google Play receipts).** New `fa/core/pubkey.h`:
  strict DER, PEM and base64url readers, X.509 v3 certificates, ECDSA P-256 and P-384 and RSA PKCS#1 v1.5 (SHA-1, SHA-256,
  SHA-384) signature checks, certificate chains up to a pinned root at a time the caller gives, and JWS tokens (ES256, ES384,
  RS256, with a key or an `x5c` chain; `none`, HMAC and `crit` are refused). `sha1` and `sha384` join the hashes of
  `fa/core/crypto.h`. It has no library behind it and no revocation, name or policy checks. `fa_tooling` gets
  `fa/tooling/rsa_sign.h`: RSA PKCS#1 v1.5 SHA-256 signing from a PKCS#8 or PKCS#1 key (constant-time arithmetic, blinding, a
  check with the public key before the signature is returned) and `jwt_sign_rs256` for a service-account token. Two new fuzz
  targets, `der_x509` and `jws`.
- **Values that resist a memory editor, and a speed-up check.** `game.secure(value, name?)` keeps a number masked in memory (XOR masks that change on every read and write, a keyed check value and a second copy for the last good value): read and write `.value` or call `.add(n)`, and it serialises as the plain number, so saves and the inspector keep working. When the check fails, `game.on("tampered")` fires once for that value and the last good value comes back. A player with a window also compares two independent monotonic clocks (`steady_clock` against `mach_continuous_time`, `GetTickCount64`, `CLOCK_BOOTTIME` or `Date.now()`) over windows of 10 seconds and says `speed` when they differ by more than 25 percent twice in a row; sleep, pause, debugger breaks, hitches and wall-clock changes are not counted. `game.integrity()` gains `tamper: { secure, speed: { suspected, ratio, at } }`. These stop the common memory scanners and speed tools, not a debugger or a modified game ([game.secure](docs/scripting/SCRIPTING_RENDER_SERVICES.md#values-that-resist-a-memory-editor-gamesecure), [game.integrity()](docs/platform/PLATFORM_API.md#gameintegrity-what-the-game-can-tell-about-its-own-files)).
- **The validator checks App Store purchases.** `validator.json` gets an `apple` section (`bundleId`, `allowSandbox`, and an optional `serverApi` with `issuerId`, `keyId` and `privateKeyEnv`). Offline, the checker verifies a StoreKit 2 signed transaction against Apple Root CA - G3 (pinned, with the receipt-signing and developer-relations certificate markers, ES256 only), then the app, product, transaction, environment, revocation, subscription end and signing date; each refusal has a stable code, a message and a hint. With `serverApi` it also asks the App Store Server API for the transaction (production, then sandbox) with an ES256 token made from the developer's `.p8` key, so a refund after the purchase is refused; a store that does not answer is a retryable refusal. The key is read from the environment, never from `validator.json`. `fa_tooling` gets `fa/tooling/ecdsa_sign.h`: ECDSA P-256 signing (RFC 6979 nonces, constant-time arithmetic, blinding, a check with the public key before the signature leaves) and `jwt_sign_es256`. `crypto::verify_chain` takes an optional list of critical extension OIDs the caller reads itself (the Apple checker names its two markers, so a real leaf that marks them critical is not refused). A `.p8` written on one line with a literal `\n` between the lines is accepted; the WinHTTP client drops the `Authorization` header on a redirect to another host, as libcurl does. See `docs/platform/PLATFORM_VALIDATOR_STORES.md`, "Apple".
- **A purchase validator: grants a player cannot forge.** `factoria validator` (the command `platform.serve_validator`) runs a small HTTP server on your own machine or server that checks a store purchase, writes down what it granted (`grants.jsonl`, one line per transaction, flushed before the answer, the same transaction answers the same entitlement and never grants twice) and answers with an entitlement signed with the project's key (`{"v":1,"payload","keyId","sig"}`, Ed25519 over `factoria.validator.v1\n` and the payload text). Errors are signed too. Routes are a registry (`GET /v1/health`, `POST /v1/purchase`, `POST /v1/time`), store checkers are one class per store named in the server's `validator.json` (an unknown section is an error with "did you mean"; this release ships the `fake` checker, enabled only by `"fake": {"enabled": true}`), and the limits are counts: 64 KB body, 8 connections at once, 120 requests per client address per minute (behind a TLS terminator the address in `X-Forwarded-For`, believed only from `server.trustedProxies`) and 6000 for all addresses together. A transaction already granted answers again only for the receipt it was granted with (its SHA-256 is kept, never the receipt). In `factoria.json`, `platform.validator {url, timeoutMs}` and `platform.purchases.validate` make the game grant a store purchase only after the validator's answer verifies against the project's key (the exported player's slot, or the key store in the editor and the CLI): a validator that cannot be reached leaves the transaction unfinished and `buy()` answers `{status: "pending", reason}`, a refusal rejects with `"failed"` (a `purchase` event carries `status: "failed"`, `message`, `code`), and `platform.integrity.token` rides along where the backend offers it. `project.validate` requires an https address (loopback excepted) and the validator's host in `network.hosts`. The C++ client (`fa/runtime/validator_client.h`) is asynchronous and reusable for other signed checks. See [the purchase validator](docs/platform/PLATFORM_VALIDATOR.md).
- **A protected secret store for the engine (`fa/platform/secret_store.h`).** Per-app keys and counters kept by the
  operating system: the Keychain on macOS and iOS, DPAPI and the Credential Manager on Windows, the Secret Service
  (libsecret, loaded at run time) on Linux, Keystore HMAC keys (StrongBox when the device has it) and signed counter files
  in the no-backup folder on Android, non-extractable WebCrypto keys in IndexedDB on the web (loaded ahead with
  `secret_store_prepare` / `secret_store_prepare_derive`), and a file fallback readable by the user only where a desktop
  has no store (a headless Linux box, Steam Deck's game mode). A caller never gets a key, only HMAC-SHA256 bytes derived
  from it; a counter only goes up and refuses a lower value. An app's keys stay in the store where they were made, and an
  item that was made and is gone (removed in the OS's keychain UI, left behind by a backup) is reported as `KeyLost` or
  `CounterLost`, never replaced by a fresh one. It is the base of save protection; no script API reaches it yet
  ([Secret store](docs/design/ARCHITECTURE_RUNTIME.md#secret-store)).
- **`game.today({ source })`: a date the player cannot move.** `source` is `"device"` (the default, unchanged), `"guarded"` or `"validator"`, and the object has a new `clock: { source, status }` with `status` `"unchecked"`, `"ok"`, `"unknown"`, `"wentBack"`, `"jumped"`, `"pending"` or `"unavailable"`. The guarded source compares the device's wall clock with its boot clock (counting sleep) and a boot id from the system, against an anchor kept in `clock.json` in the save folder: the date never goes back, a clock moved by more than a few minutes is noticed (`"jumped"`, `"wentBack"`) and the date does not follow it; NTP corrections, a few minutes of drift, time zone changes and daylight saving are not tampering (tolerance 5 minutes plus 0.2 % of the time since the anchor, that part at most 30 minutes). A new boot can only check "not before the last time seen"; where the system has no boot id (Windows, an Android app that may not read it) a random per-run id gives the checks inside a run and each new run counts as a new boot, and the web has no id at all: there the status is always `"unknown"` and only "the date never goes back" is checked (use the validator source). The validator source asks `POST /v1/time` once (without blocking a frame), advances the signed time with the monotonic clock and asks again every hour (30 s after a failure); until the first answer it answers the guarded date with `"pending"`, and `"unavailable"` when it cannot be reached. Tests, headless runs and replays answer the run's date with status `"ok"` from every source, and `game.advanceClock(seconds)`, `game.rebootClock()` and `game.setDate()` move an invented device to test the guard. New in `fa_platform`: `boot_clock_now()` and `device_clock_reading()` (`fa/platform/boot_clock.h`), per platform. The daily-reward recipe uses the guarded source. See [the date](docs/scripting/SCRIPTING_RENDER_SERVICES.md#where-the-date-comes-from-source-and-a-daily-reward-a-player-cannot-move).

