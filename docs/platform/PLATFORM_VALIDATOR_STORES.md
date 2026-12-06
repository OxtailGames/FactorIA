# Store and platform services: achievements, stats, leaderboards, cloud saves, purchases, page 6 of 6

Part of [Store and platform services: achievements, stats, leaderboards, cloud saves, purchases](../PLATFORM.md) (the entry page lists every page).

## 10. The validator's store checks: Google Play, Apple and Steam

What each store checker of [the purchase validator](PLATFORM_VALIDATOR.md) needs in `validator.json` and what it refuses: the `google`, `apple` and `steam` sections. The rest of the validator (running it, the game's side, `validator.json`, the catalog, what it stores, scores, currency) is on [its own page](PLATFORM_VALIDATOR.md).

### Google Play

The `google` section makes the validator check purchases made with the Google Play plugin (store name `google`). It can check in two ways, and
uses both when both are configured:

```json
{
  "google": {
    "packageName": "com.example.mygame",
    "licenseKey": "MIIBIjANBgkqhkiG9w0BAQEF...",
    "developerApi": { "serviceAccountEnv": "GOOGLE_PLAY_SERVICE_ACCOUNT" }
  }
}
```

| Setting | Meaning |
|---|---|
| `enabled` | Boolean, default `true` (the section being there is the operator's wish to check Google purchases). `false` refuses every Google purchase with `store_disabled`. |
| `packageName` | The app's package name (`com.example.mygame`), the one of the Android export. A receipt or an answer for another package is refused. |
| `licenseKey` | The app's licence key: Play Console, your app, Monetize with Play, Monetization setup, "Licensing". Base64 of the public key (the text Play Console shows) or a PEM `-----BEGIN PUBLIC KEY-----` block; RSA only. It is public, not a secret. |
| `developerApi` | `{"serviceAccountEnv": "<NAME>"}`: the **name** of an environment variable that holds the service account's JSON key (the file Google Cloud gives you). The key is never written in `validator.json`; no log line, error or status repeats it. The variable is read **once, when the validator starts**: a variable that is missing or empty, or JSON that is not a service account, stops the start with an error that names the pointer; to change the account (a rotated key) change the variable and restart the validator. |

**Offline (`licenseKey`).** The game's plugin sends the purchase as `{"signedData": "<the purchase JSON>", "signature": "<base64>"}`. The
validator checks the SHA1withRSA signature with the licence key and then that the signed JSON names this `packageName`, this product (the
catalog entry's `storeIds.google`) and this purchase token. It catches a receipt that was made up or changed (another product, another app,
another token) and a purchase that was cancelled when the receipt was made. It cannot know what happened after: a refund, a charge-back, a
subscription that was cancelled or ran out, a token that was used before. Reusing a valid receipt for the same transaction is caught by
the validator's own journal (`duplicate: true`). A **subscription cannot be granted from the receipt alone** (it says nothing about renewals or
the end of the period): without `developerApi` it is refused with `developer_api_required`.

**Online (`developerApi`).** The validator signs a JWT (RS256) with the service account's key, exchanges it at
`https://oauth2.googleapis.com/token` for an access token (scope `androidpublisher`; kept until a minute before it expires, one request at a time
for all of the server's threads, and renewed after a `401`), and asks Google about the purchase token: `purchases.products.get` for a
consumable or non-consumable, `purchases.subscriptionsv2.get` for a subscription. The answer is the state **now**: refunded or cancelled
(`purchase_voided`), pending (`pending`), a consumable whose token was already consumed (`already_consumed`) and, for a subscription, its state and
expiry (`expiresAt` of the answer is the line item's `expiryTime`; a subscription in its grace period is granted for 24 hours at a time). Set
up: in Google Cloud create a service account and a JSON key, turn on the Google Play Android Developer API for its project, and in Play Console,
Users and permissions, invite the service account's email with access to the app and the "View financial data" permission (it can take
hours to apply). With both settings the receipt is checked first (a forged one costs no call to Google) and Google's answer decides; the
online check also works without a receipt.

**What the product is does not come from the game.** The route takes the product's type from the `products` catalog of `validator.json`,
never from the request's `productType`. The type only says which question to ask first, because a patched game could send anything.
A signed receipt that has `autoRenewing` is a subscription's whatever the game says. Without `developerApi` it is refused with
`developer_api_required`, and never granted as a consumable that does not end.

Online, the validator asks the endpoint the type points to. When Google does not know the token there, it asks the other one. What is
granted is what Google answered for: a subscription with its `expiresAt`, or a one-time product. A consumable whose `consumptionState` is
"consumed" is refused for every product that is not a subscription (`already_consumed`), whatever type the game claims.

Google can leave the product out of a one-time purchase's answer. Without `licenseKey` (no signed receipt to name the product) that
answer is refused with `product_mismatch`, so set both settings for a fail-closed check.

**A renewal.** A subscription is granted until the end of the period Google reports (a grace period: 24 hours at a time). When that
time has passed and the game asks about the same transaction again, the validator asks Google again, even for the
same receipt: the answer carries the new `expiresAt` (see [What it stores](PLATFORM_VALIDATOR.md#what-it-stores)). One that Google says ended is refused.

**The transaction id is the purchase token**, not the order id: it is what the plugin sends as `transactionId`, it is the key of the Developer
API and it is unique per purchase, while a subscription's renewals get new order ids on the same token. The answer carries the id the game
sent (after the receipt, if any, was checked to name it).

| Refusal `code` | When | Retryable |
|---|---|---|
| `store_disabled` | `"enabled": false`. | no |
| `invalid_receipt` | No receipt (offline only), not the `{signedData, signature}` JSON, a signature that is not base64, or an unknown subscription state. | no |
| `invalid_signature` | The signature does not verify with the licence key. | no |
| `package_mismatch` | The signed purchase is for another app. | no |
| `product_mismatch` | The receipt or Google's answer is for another product id than the `google` id of this product in `validator.json` `products`, or its kind (a one-time product or a subscription) is not the catalog's `type`. | no |
| `transaction_mismatch` | The receipt's purchase token is not the one the game sent (`409`). | no |
| `purchase_canceled` | The receipt says the purchase was cancelled or refunded. | no |
| `pending` | The payment is not complete (`409`): grant nothing yet, the store delivers it again. | yes |
| `developer_api_required` | A subscription with no `developerApi`. | no |
| `purchase_not_found` | Google does not know the token (HTTP 400, 404 or 410). | no |
| `purchase_voided` | Google says refunded or cancelled. | no |
| `already_consumed` | A consumable's token was consumed before. | no |
| `subscription_expired`, `subscription_on_hold` | Ended, paused or on hold (the renewal payment failed). | no |
| `store_unavailable` | Google or its token server is unreachable, answered 5xx, or refused the validator's service account or permissions (`503`). The answer says only "Google Play cannot be asked right now": what happened (the service account's email, the environment variable, what Google said, what permission is missing) goes to the validator's log, never to the player's game. After a failed request for an access token the validator answers at once for 5 seconds instead of making every waiting request try again. | yes |

`environment` of a granted purchase is `"sandbox"` for a test purchase (the Developer API says so) and `"production"` otherwise; from the receipt alone
it is `"unknown"`, because a signed receipt does not tell test from real.

#### Play Integrity

The `integrity.playIntegrity` section turns on the judge of Google's Play Integrity API: the game's `integrityToken` of a purchase and the `proof` of `POST /v1/ownership` (see [Ownership proofs](PLATFORM_VALIDATOR.md#ownership-proofs)) are decoded by Google, and the validator reads the verdict from Google's answer, not from the token the player holds.

```json
{
  "google": { "packageName": "com.example.mygame", "developerApi": { "serviceAccountEnv": "GOOGLE_PLAY_SERVICE_ACCOUNT" } },
  "integrity": { "require": false, "maxAgeSeconds": 300, "playIntegrity": {} }
}
```

| Setting of `integrity.playIntegrity` | Meaning |
|---|---|
| `packageName` | The app's package name. Default: the `google` section's. A token made for another app (`requestDetails.requestPackageName`) is `package_mismatch`. |
| `serviceAccountEnv` | The NAME of the environment variable that holds the service account's JSON key. Default: the `google` section's `developerApi.serviceAccountEnv`; the same account can serve purchases and Play Integrity. |
| `deviceVerdicts` | Which `deviceIntegrity.deviceRecognitionVerdict` values are accepted (one of them is enough). Default `["MEETS_DEVICE_INTEGRITY"]`; `["MEETS_STRONG_INTEGRITY"]` accepts only hardware-backed devices; `[]` does not look at the device. Otherwise `device_not_trusted`. |
| `requireRecognizedApp` | Boolean, default true: `appIntegrity.appRecognitionVerdict` must be `PLAY_RECOGNIZED` (the binary Google Play distributes). Otherwise `app_not_recognized`. Set false only for builds you sideload while testing. |

What the judge checks, in this order: the package, the nonce, the age (a token older than `integrity.maxAgeSeconds` or more than a minute in the future is `stale_token`), the app, the device and, for `owned`, `accountDetails.appLicensingVerdict` equal to `LICENSED`. The nonce is `requestDetails.nonce` (the *classic* request, `setNonce`) or `requestHash` (the *standard* request) and must equal the request's `nonce` (`/v1/ownership`) or the purchase's `integrityChallenge`.

To turn it on on Google's side:

1. In the Google Cloud project linked to your app (Play Console, your app, Release, App integrity, Play Integrity API, "Link a Cloud project"), enable the **Play Integrity API**. Without the link, Google refuses every decode.
2. Use the service account of the `developerApi` or make another one in that project, and give it a role that can call the API: **Service Usage Consumer** on the project is enough for `decodeIntegrityToken`; the app's Play Console permissions are not needed for it. The validator asks for the scope `https://www.googleapis.com/auth/playintegrity`.
3. Put the service account's JSON key in the environment variable the section names, as for purchases.
4. The game makes its token for the challenge the request carries (`platform.integrity.token(challenge)`, [Play Integrity](PLATFORM_APPLE_GOOGLE.md#7-google-play-billing-play-games-services-and-play-integrity)): the nonce of `/v1/ownership`, or the `integrityChallenge` of a purchase.

The validator decodes on Google's server (`POST https://playintegrity.googleapis.com/v1/<packageName>:decodeIntegrityToken`) with a 10-second timeout. An answer of 400 is `invalid_proof` (not retryable); a timeout, a 5xx, an unreachable server or a refused service account (a missing role or a project that is not linked) is a retryable `503 store_unavailable`, with the cause in the validator's log only. Google limits the decodes per day (see the quota of the Play Integrity API in the Cloud console): past it the answers are `503 store_unavailable`, so ask Google for more before a launch.

### Apple

The `apple` checker decides whether a StoreKit 2 **signed transaction** is a real purchase of your app. The game sends it as the
receipt: on Apple platforms the purchase plugin sends `Transaction.jwsRepresentation` and `String(transaction.id)` as the
`transactionId`. Nothing else is needed on the server for the offline check: no Apple account, no network.

**What is checked, offline, every time** (each refusal is a signed error with a stable `code`, a message and a hint):

| Code | When |
|---|---|
| `invalid_receipt` | The receipt is empty, is not a JWS, is not signed with ES256, has no `x5c` certificate chain, has a payload that is not a transaction, or a quantity that is not a count. |
| `untrusted_certificate_chain` | The `x5c` chain does not end at **Apple Root CA - G3** (pinned in the validator's source; its SHA-256 is `63343abf...e9179`), is expired, or is not issued as it claims. |
| `not_an_app_store_certificate` | The leaf lacks Apple's receipt-signing extension (`1.2.840.113635.100.6.11.1`) or the intermediate lacks Apple's developer-relations marker (`1.2.840.113635.100.6.2.1`): another certificate of Apple's (one that signs apps, say) cannot vouch for a purchase. |
| `invalid_signature` | The signature does not verify with the leaf's key: the receipt was changed after Apple signed it. |
| `bundle_mismatch` | The transaction is for another app than the section's `bundleId`. |
| `transaction_mismatch` (`409`) | The transaction is not the one the game named. |
| `product_mismatch` | The transaction's product is not the `apple` id of this product in `validator.json` `products`, or its kind (consumable, non-consumable, subscription) is not the catalog's `type`. |
| `environment_not_allowed` | `Sandbox` (TestFlight, sandbox testers) without `allowSandbox`, or an environment the validator does not know (`Xcode` counts as a sandbox one, but see "Sandbox and Xcode" below). |
| `purchase_revoked` | The transaction has a `revocationDate` (a refund or a family-sharing change). |
| `unsupported_product_type` | The transaction type is not Consumable, Non-Consumable, Auto-Renewable Subscription or Non-Renewing Subscription. |
| `receipt_from_future` | `signedDate` is more than five minutes ahead of the server's clock. |
| `subscription_expired` | A subscription whose `expiresDate` has passed. |
| `store_disabled` | The section says `"enabled": false`. |

The chain is judged at the time Apple **signed** the receipt (`signedDate`, never later than now): a signing certificate that has
expired since still vouches for what it signed while it was valid, which is what lets a purchase made last year still be checked.
`signedDate` is unproven until the signature verifies and the only thing it moves is that date: it cannot make a chain valid that
was never valid. The price is that whoever got hold of the private key of a leaf that has since expired could sign receipts dated
inside that leaf's validity, and the offline check would grant them. The online check (`serverApi`, below) closes that gap: Apple's own
answer decides there. A receipt of
the types above becomes a granted purchase of kind `consumable`, `nonConsumable` or `subscription` (with `expiresAt`) and the
transaction's `quantity`; `environment` is `production`, `sandbox` or `test`.

**What the offline check cannot see:** a refund or revocation Apple recorded after it signed the receipt. The receipt in the
player's hands stays valid forever. For a game that must not grant a refunded purchase, turn on the online check.

**The online check (`serverApi`).** The validator asks Apple's **App Store Server API** (`GET /inApps/v1/transactions/{id}`) for the
same transaction, with a token it signs with your App Store Connect In-App Purchase key, verifies Apple's answer exactly as the
receipt and requires that it agrees (same transaction, product and app); then the same rules above apply to Apple's answer, so a
revocation is refused with `purchase_revoked` and an ended subscription with `subscription_expired`. It asks production first
and, only when `allowSandbox` is on and Apple says it has no such transaction (error `4040010`), the sandbox. The server's own
failures are refusals that are **retryable**, so the game keeps the purchase unfinished and asks again later; none of them is ever a
grant:

| Code | When |
|---|---|
| `store_unreachable` | No connection, a timeout or no answer (`503`, retryable). |
| `store_unauthorized` | Apple answered `401`: the key, the issuer id or the key id is wrong, or the server's clock is (`503`, retryable). |
| `store_unavailable` | Apple answered `429` or a `5xx` (`503`, retryable). |
| `store_bad_answer` | Apple's answer has no `signedTransactionInfo`, is not JSON, or is about another transaction than the receipt (`503`, retryable). |
| `transaction_not_found` | Apple has no such transaction (`4040010`) in production (or the sandbox). |
| `store_rejected` | Apple refused the request for another reason (the message has Apple's error code). |

The key never goes into `validator.json`: `privateKeyEnv` is the NAME of an environment variable of the validator's process that
holds the text of the key file (`AuthKey_<keyId>.p8`, the lines from `-----BEGIN PRIVATE KEY-----` to
`-----END PRIVATE KEY-----`). The validator reads it when it starts: an unset variable, an encrypted or unreadable key, or a name
that is not a variable name (a pasted key) stops the server with an error that names the pointer (`/apple/serverApi/privateKeyEnv`)
and never repeats the key. `issuerId` is the UUID above the keys in App Store Connect (Users and Access, Integrations, In-App
Purchase) and `keyId` its ten characters. The token (ES256, `aud` `appstoreconnect-v1`, the app's `bid`) lives 20 minutes, under the
hour Apple allows. The signature uses a deterministic nonce (RFC 6979), a blinded constant-time point multiplication and a check
with the public key before it leaves (`fa/tooling/ecdsa_sign.h`). The validator's own copies of the key are overwritten when it
has read it and when the server stops, but the process's environment block keeps the `.p8` text for as long as the process lives
(whoever can read the process's memory or `/proc/<pid>/environ` can read it), so give the variable to the validator only, through
a secrets store or a file of mode 600. A value written on one line with a literal `\n` between the lines (an `EnvironmentFile`, a
`.env` file or a hosting panel keeps it so) is accepted.
The validator reaches Apple through libcurl on Linux and macOS (WinHTTP on Windows): a Linux server needs `libcurl4`.

**Sandbox and Xcode.** `allowSandbox` is for a validator used for TestFlight and testers: a sandbox purchase costs nothing, so never
set it on the one that serves the released app. An `Xcode` transaction (StoreKit testing in Xcode) is signed with a local test
certificate, not Apple's chain, so it is refused with `untrusted_certificate_chain` whatever `allowSandbox` says; test the validator
with sandbox purchases, or with the `fake` store.

The checker is covered by tests that build their own certificate chain and a loopback App Store (`validator_apple_test.cpp`), and
the pinned root and the real intermediate (WWDR G6) are checked against Apple's published fingerprint. What those cannot show is
Apple's live servers: try one sandbox purchase through your validator before shipping.

#### App Attest and AppTransaction

Two Apple proofs are judged by the validator for `POST /v1/ownership` and for the purchase route's `integrityToken` (see [Ownership
proofs](PLATFORM_VALIDATOR.md#ownership-proofs)). The game gets each from the Apple plugin (`platform.integrity.token(challenge)` makes
the App Attest one, `platform.ownership.get()` reads the AppTransaction). Neither needs an Apple account or the network on the
server: the chains are checked against roots pinned in the source.

```json
{
  "apple": { "bundleId": "com.example.mygame", "allowSandbox": false },
  "integrity": {
    "require": false,
    "appAttest": { "appId": "ABCDE12345.com.example.mygame", "environment": "production" },
    "appTransaction": {}
  }
}
```

| Setting | Meaning |
|---|---|
| `integrity.appAttest.appId` | Required: your **Team ID**, a dot and the bundle id (Team ID: developer.apple.com, Membership details). App Attest binds every key to it. Its bundle id must be the `apple` section's `bundleId` when that section is there (`/integrity/appAttest/appId`). |
| `integrity.appAttest.environment` | `production` (default) or `development`: the App Attest environment of the keys the game's builds make. It is the `com.apple.developer.devicecheck.appattest-environment` entitlement of the build; the Apple plugin's iOS and macOS exports write `development`, and `production` with `--release`. A server judges one environment: use one validator (or one `dataDir`) per environment. |
| `integrity.appTransaction` | An empty object turns the judge on. It takes the `bundleId` and `allowSandbox` of the `apple` section, which is required. |

**`appAttest`** says "the genuine app, on a genuine Apple device, made this request". It says nothing about the player owning the app, so
its verdict has `valid: true`, `trusted: true`, `owned: false` and `ownershipKind: "unknown"` (`/v1/ownership` answers
`owned: false`); on the purchase route it is the device check, next to the store's own proof of the purchase. Its token (the plugin's
`integrity.token(challenge)`) is the base64url of `{v: 1, kind: "appAttest", keyId, attestation, attestationChallenge, assertion}`.
The first token of an install carries the key's attestation (and the challenge the attestation was made for); the validator checks
it, in Apple's order (below), and stores the key. Every token carries an **assertion over the request's nonce** (the UTF-8 bytes of the
text) with a counter that only rises. A token that carries a key's attestation again is fine; one with no attestation for a key the
validator has not seen is `403 unknown_key` ("send the first token of the install, with the attestation").

The attestation proves the key is genuine, not that it was made for this request: that is the assertion's signature over the nonce
and its counter. **A token is used once**: its SHA-256 is remembered (in this process only; bounded in number, and for `integrity.maxAgeSeconds`; the counter, which only rises, refuses an older token for good) and a second send
is `403 proof_reused`, so the same bytes cannot answer two requests. The counter is stored when the assertion verifies, **before**
the route finishes: only the judge's own `503 integrity_store_unavailable` leaves the token unused. After a `journal_unavailable`, a
grant that failed or a purchase refused later (for example by the store) the counter is used, so the same token answers
`assertion_replay` and the game makes a new one for the retry. `integrity.maxAgeSeconds` does not apply to `appAttest`: an assertion
carries no time, only the counter and the nonce (on the purchase route the nonce is the request's, a challenge the game chose, so a
device could make assertions ahead and keep them).

**Where the keys live.** `<dataDir>/appattest.jsonl` (readable by its owner only, flushed, under the same lock file as the other
journals, so two validators on one `dataDir` agree on the keys and counters; the memory of used tokens above is not shared): one line
per new key (key id, public key, counter, time) and one per counter that rose. It stops at 500000 keys or 256 MiB (the answer is
`503 integrity_store_unavailable`, retryable; the validator's log, a warning, says to archive the file), and a file bigger than 8 MB is compacted to one line per key when the validator starts and when it is full. A
torn last line (a crash while writing) is skipped with a warning in the log. Keep the file when you move the server: the
counters are what refuses a replay.

**The attestation's leaf certificate lives about three days.** A key the validator first sees later than that fails
`attestation_chain` (the certificate expired at the server's clock). It matters when the game's first call to the validator comes long
after the first token (an offline install, or a validator that was off): the game then needs a new key and a new attestation. Keep the validator reachable from the first launch.

**Size.** A real token is about 10 to 11 KB (the attestation object is about 5 KB, travels in each token, and is base64 twice); the
limit is 16 KB for `token` (`bad_request` with `/proof/token` over it) and the same for `integrityToken`. The tests have one of 10 KB.

Checks and refusals of the verdict (`checks: {nonce, attestation, assertion, counter}`, plus `keyId`, `counter`, `firstSeen`,
`appId`, `environment`): a token that cannot be read is `400 invalid_proof` with the part's JSON pointer in the message (`/v`, `/kind`,
`/keyId`, `/attestation`, `/attestationChallenge`, `/assertion`); an empty nonce is the verdict problem `nonce_missing`; every
other failure is a `403` refusal with the check's code below.

**App Attest attestation** (once per key, `DCAppAttestService.attestKey`). Given the key id, the challenge the game used, the app
id and the environment, the validator checks, in Apple's order: the object is CBOR with `fmt` `apple-appattest`
(`attestation_malformed`, `attestation_format`; a challenge under 16 bytes is `invalid_challenge`, since a guessable challenge proves
nothing); the `x5c` chain ends at the **Apple App Attestation Root CA** (pinned in the source; it is not Apple Root CA - G3; its
SHA-256 is `1cb9823b...c932`) at the server's clock (`attestation_chain`); the certificate's nonce extension
(`1.2.840.113635.100.8.2`) is `SHA-256(authData || SHA-256(challenge))` (`attestation_nonce`); SHA-256 of the certificate's public
key is the key id (`attestation_key_id`); the authData's `rpIdHash` is `SHA-256(appId)` (`attestation_app_id`); its counter is 0
(`attestation_counter`); its AAGUID is the one of the environment (`attestation_environment`); and its credential id is the key id
(`attestation_credential`).

**App Attest assertion** (every protected request, `generateAssertion`). Given the stored public key, the stored counter, the client
data the device hashed (the nonce) and the app id: the signature (ECDSA P-256, DER) verifies over `SHA-256(authenticatorData ||
SHA-256(clientData))` (`assertion_signature`), the `rpIdHash` is the app's (`assertion_app_id`) and the counter is strictly greater than
the stored one (`assertion_replay`); a jump is fine (the device made assertions the server never saw), going down is not.

**`appTransaction`** (`AppTransaction.shared`, `jwsRepresentation`) is a JWS on the same chain as a transaction (Apple Root CA - G3,
the receipt-signing leaf `1.2.840.113635.100.6.11.1`, the developer-relations intermediate `1.2.840.113635.100.6.2.1`), judged at its
`receiptCreationDate`. It is a **bearer token**: nothing in it is bound to the request (`deviceVerification` is not checked), so a
valid token answers every request, is not single-use (a token seen less than `integrity.maxAgeSeconds` ago, in this process, is
answered but not written to `ownership.jsonl` again, so a replayed token cannot fill it), and proves "this install belongs to a player who got the app", not "this
device made the request": the device binding is `appAttest`, on the purchase route. Its verdict: `valid` is the bundle id being the
`apple` section's (`bundle_mismatch`), `trusted` is the environment being allowed (`Production`, or `Sandbox`, `Xcode` or `LocalTesting`
with `allowSandbox` on, like purchases: `environment_not_allowed`) and `owned` follows `trusted`, with `ownershipKind: "purchased"`
(Apple does not tell a free app from a paid one: the token says the player got it). The verdict lists `bundleId`, `environment`,
`appleEnvironment`, `appAppleId`, `originalApplicationVersion`, the dates Apple put in it, `bearer: true` and `checks: {signature,
bundle, environment}`. A token that does not verify is refused with the purchase codes (`invalid_receipt`,
`untrusted_certificate_chain`, `not_an_app_store_certificate`, `invalid_signature`, `receipt_from_future`).

The tests build their own root, intermediate and device (with a three-day leaf, like Apple's) for every failing check, and check the
pinned root's bytes, name, validity and SHA-256. What they cannot show is an attestation made by a real device or an AppTransaction
signed by Apple: try one of each from a TestFlight build (a `development` or sandbox one, with `allowSandbox` for the AppTransaction)
before relying on them.

#### Integrity token of a purchase

`POST /v1/purchase` judges an `integrityToken` of a store that has a judge, with the same registry as `POST /v1/ownership`, after the
store's own check. The token's nonce is `integrityChallenge`, and it must be the request's `nonce`: the engine's purchase gate posts
with the challenge it asked the token for as the nonce (a client cannot keep one token and one challenge for all its purchases;
`400 integrity_challenge_mismatch` otherwise, before anything is asked of a store). A token with no challenge is judged with no nonce
to bind (`nonce_missing`).

- `integrity` in the answer is `{kind, judged, valid, trusted, ok, problem?, ...}` for the purchase just judged; `judged: false` with an
  `error` code when the store could not be asked. A purchase asked again for a transaction already granted answers only the summary
  the journal kept: `{kind, judged, ok, problem, error}`.
- By default a bad verdict refuses nothing. With `integrity.require: true` a purchase of a store with a judge and no token is
  `403 integrity_required`, a verdict that is not ok `403 integrity_refused`, and a store that cannot be asked `503 store_unavailable`
  (retryable). `require: true` with no judge of a store is a configuration error at start. A renewal keeps the grant's verdict.
- With `require` off, a store that was found down (Play Integrity) is not asked again for 5 seconds: those purchases are granted at
  once with `judged: false, error: "store_unavailable"` instead of each waiting for the store's time-out.
- `appAttest` refusals, as on `/v1/ownership` (they only apply with `require: true`; otherwise the purchase stands and the `integrity`
  answer carries the code in `error`): `403 unknown_key`, `403 attestation_*`, `403 assertion_*`, `400 invalid_proof` (a token that cannot be
  read), `403 proof_reused` and `503 integrity_store_unavailable`.

### Steam

Steam sells consumables and other in-game items as **microtransactions** (`ISteamMicroTxn`), an order that the publisher's server
drives with the publisher Web API key. The `steam` checker does the server's part; the Steam plugin (`platforms/plugins/steam`) does the
game's.

```json
{ "steam": { "appId": "480", "publisherKeyEnv": "STEAM_PUBLISHER_KEY", "sandbox": true },
  "products": {
    "gems_100": { "type": "consumable", "steam": { "itemId": "1001", "amount": 99, "description": "100 gems" } } } }
```

Create the key in Steamworks (Users & Permissions, Manage Groups, Create WebAPI Key) and put it in the environment variable the section
names: `validator.json` never holds it. The server does not start while the variable is empty. Neither the key nor a URL that holds it is
logged. With `"sandbox": true` every call uses `ISteamMicroTxnSandbox`: orders charge nobody and are separate from real ones, and the
grant's `environment` is `"sandbox"` (otherwise `"production"`).

**The catalog's `steam` entry** is a string (the item id, a whole number, enough to *check* an order) or an object (needed to *start*
one):

| Field | Meaning |
|---|---|
| `itemId` | The item id Steam shows and reports. A whole number; defaults to the game's product id (which must then be a whole number). |
| `amount` | The price of one unit, in the smallest unit of the currency (99 = USD 0.99). A whole number from 1 to 1000000000; goes with `description`. |
| `description` | The line the player sees in the overlay, 1 to 128 characters; goes with `amount`. |
| `currency` | ISO 4217; defaults to the section's `currency`. |
| `category` | Optional, 1 to 128 characters, passed on to Steam. |

A string (or an object with only `itemId`) has no price: the validator can check and finalise orders of that item but cannot start one
(`product_not_on_steam` from `/v1/steam/init`), and it does not compare the amount.

Two products may not share an item id (the validator refuses the file, naming both JSON pointers). The platform catalog of the game
(`factoria.json` `platform.products`) gives the same item id as `ids.steam`: that is how the game's `purchase` event for an item becomes
the product.

**The flow**

1. The game gets a session ticket with `platform.integrity.token(challenge)` (the Steam plugin calls `GetAuthTicketForWebApi` with the
   challenge as the ticket's identity) and sends `POST /v1/steam/init` with the product id, the ticket and the challenge as `identity`.
   The validator asks Steam (`ISteamUserAuth/AuthenticateUserTicket`) who the ticket belongs to: **the SteamID comes from the ticket,
   never from the request**. It takes the item and the price from the catalog and calls `InitTxn` with a fresh order id.
2. The game announces the order to the plugin, `plugins.steam.expectOrder(order.orderId, order.itemId)`, and the player approves it in the
   Steam overlay. Steam sends `MicroTxnAuthorizationResponse_t`; the plugin turns it into a `purchase` event (`transactionId` and
   `receipt` are the order id). With `platform.purchases.validate` on, the event goes through the validator like any purchase:
   `POST /v1/purchase` with `store: "steam"`, which carries a ticket the same way (`integrityToken`, and the challenge as
   `integrityChallenge`; the script reuses one ticket for about a minute, the plugin cancels each ticket five minutes after it
   gave it, and a new ticket never cancels another one). **A Steam purchase without a ticket is refused** (`invalid_ticket`). A declined order is a `failed` event with
   `code: "cancelled"`.
3. The checker calls `QueryTxn`. When the order is `Approved` it calls `FinalizeTxn` (Steam charges the player then) and asks again; it
   grants only an order Steam reports as `Succeeded`, for the player of the order (the grant's `playerId`). A retry of a finished order
   asks Steam again and finalises nothing twice; the validator's journal grants it once.

An engine-driven `platform.purchases.buy` for Steam microtransactions (one call that starts the order, shows the dialog and waits) does not
exist yet: a game writes the three steps above in its script (`http.fetch` for the init request, using the signed answer's fields).

**What is checked.** The order id is the only thing of the request that is believed: the player, the item, the quantity and the amount come
from Steam, and the type and the item id from the catalog. The ticket of the purchase request is required and must belong to the
order's player (the order id alone, which a screenshot or a log can show, never has an order finalised). **Everything about the
order is judged before `FinalizeTxn`, so a player is never charged for an order that is then refused:** it must hold exactly one item,
the item must be the product's `itemId` (`product_mismatch`), and, for an order that is still `Approved` (the one this validator
started with the catalog's price), an order of one unit must have paid exactly the catalog's `amount` (a quantity above one is not
compared: Steam's amount is the line's total) and when Steam reports a currency it must be the product's (`amount_mismatch`). After
`FinalizeTxn`, and for an order that is already `Succeeded` when first asked about (a retry of a purchase that was charged), only the
item and the player are checked again: Steam converts the amount to the player's wallet currency as the transaction is finalised, so a
different amount or currency there is written to the log and never refused. The sandbox test should show what `QueryTxn` reports.

| Refusal `code` | When | Retryable |
|---|---|---|
| `store_disabled` | `"enabled": false`. | no |
| `invalid_order_id` | The `transactionId` is not the number `/v1/steam/init` answered (`400`). | no |
| `product_not_on_steam` | A subscription, a product with no Steam item id, or (init) no `steam` entry in the catalog. | no |
| `invalid_ticket` | The ticket is empty, not hex, too long, or Steam does not accept it. | no |
| `player_banned` | Steam says the account is banned from this publisher's games. | no |
| `order_not_yours` | The ticket belongs to another player than the order. | no |
| `transaction_not_found` | Steam does not know the order (`404`): Steam answered error code 8 with a text that says so. Another error is taken for an outage and asked again. | no |
| `product_mismatch` | The order is for another item than the product's. | no |
| `purchase_pending` | The player has not approved the order yet (`409`): ask again after the overlay's answer. | yes |
| `purchase_failed` | Steam says the order failed: nobody was charged. | no |
| `purchase_voided` | Refunded, partly refunded or charged back. | no |
| `unsupported_order` | The order does not hold exactly one item. | no |
| `amount_mismatch` | An order not yet finalised has another amount, or another currency, than the catalog says. | no |
| `unknown_product` | (init) The product is not in the catalog; the hint says the closest ids, and the validator's log (rate limited) lists the known ones. | no |
| `steam_order_refused` | (init) Steam refused `InitTxn`. The hint is generic; what Steam answered is in the validator's log only. | no |
| `store_unavailable` | Steam did not answer, answered 5xx or 429, or refused the publisher key (`503`). What happened goes to the log only. | yes |

**The ticket helper.** `steam_resolve_ticket(checkers, ticket, identity)` (`tools/common/include/fa/tooling/validator_steam.h`) returns the
SteamID64 Steam proves for a session ticket, or the refusal to answer with (`invalid_ticket`, `player_banned`, `store_not_configured`,
`store_disabled`, `store_unavailable`). Any route that must know the player uses it; none reads a SteamID out of a request body. It
makes one HTTPS call and blocks up to about 10 seconds, so call it from a route handler, never from the accept thread.

**What runs where.** Everything on the server is covered by tests against a loopback fake of Steam's Web API (`validator_steam_test.cpp`:
init, query, finalise, refusals, sandbox, the ticket helper, and the whole path from the game's client). The plugin is covered against
the mock Steamworks library of its tests. What neither shows is Valve's live service: try one order in the sandbox
(`"sandbox": true`, a Steam account with access to the app, the game started from Steam) before shipping. That test must confirm
three things the code relies on and no mock can: `QueryTxn` of an order that does not exist answers error code 8 (a different code makes
the checker ask again forever instead of answering `transaction_not_found`), `QueryTxn` reports the currency the order was started in
(a store that reports the player's wallet currency would fail the currency check), and an order is `Succeeded` right after `FinalizeTxn`.

**`platform.purchases.validate` off is not safe for Steam.** The checker is what calls `FinalizeTxn`. With validation off the game
trusts the plugin's `purchase` event, and the order stays `Approved` at Steam: the player is **never charged** (Steam cancels an
approved order that is not finalised) while the game has granted the item. Keep validation on for a Steam game that sells items.

#### Steam ownership: the `steamTicket` judge

`POST /v1/ownership` can judge a Steam session ticket (see [Ownership proofs](PLATFORM_VALIDATOR.md#ownership-proofs)). It needs the `steam`
section above (the publisher key is what asks Steam) and a line in `integrity`; nothing else is configured:

```json
{
  "steam": { "appId": "480", "publisherKeyEnv": "STEAM_PUBLISHER_KEY" },
  "integrity": { "steamTicket": { "dlcAppIds": ["1234560", "1234561"] } }
}
```

| Setting | Meaning |
|---|---|
| `integrity.steamTicket` | An object turns the judge on; the server does not start when the `steam` section is missing or switched off (the error names `/integrity/steamTicket`). It judges the `appId` of the `steam` section. |
| `integrity.steamTicket.dlcAppIds` | Optional list of up to 64 DLC app ids (text or whole numbers, no repeats) whose ownership the answer reports as `dlc`. Without it `dlc` is `[]`. |

The game's side is the Steam plugin: `platform.ownership()` asks Steam for a web API session ticket (`GetAuthTicketForWebApi`) with the
request's nonce as its **identity**, and sends `proof: {kind: "steamTicket", token: <the ticket as hex>}`. If Steam gives no ticket
within 20 seconds, or the Steam library cannot make one, there is no proof and the game keeps the device's unverified answer.

**What the judge does**, in this order:

1. `ISteamUserAuth/AuthenticateUserTicket` with the ticket and the nonce as `identity` (`steam_resolve_ticket`). Steam accepts a ticket only for
   the identity it was made for, so a ticket made for another request, or by a plugin that did not use this nonce, is refused. The SteamID64
   is the one Steam proves, never one from the request.
2. `ISteamUser/CheckAppOwnership/v2` for that SteamID and the app: `ownsapp`, `permanent`, `ownersteamid`, `sitelicense`, `timedtrial` and
   the licence's `timestamp`. The verdict (`fields` of the signed answer) has `steamId`, `appId`, `permanent`, `siteLicense`, `timedTrial`,
   `ownerSteamId` (only for a borrowed licence), `licenseSince` and `checks` (`ticket`, `identity`, `ownsApp`).
3. For each `dlcAppIds` entry, the same ownership call for the DLC: `dlc` is `[{id, owned}]` in the configured order, and **replaces the device's
   list** in the game, so with no `dlcAppIds` every answer says `dlc: []` and the device's own list is replaced by an empty one (the
   validator logs a warning at start). The calls run one after the other and share a budget of 8 seconds (each one may take up to 10): if
   one cannot be answered, or the budget is spent, the whole request is a retryable `store_unavailable` (503): a list with holes would
   read as "not owned". Every DLC is one more round trip to Steam, so list only the DLC the game checks, and keep the game's
   `validator.timeoutMs` (default 10000) above the time Steam needs for the app and all of them.

| Steam says | `owned` | `ownershipKind` |
|---|---|---|
| no licence (`ownsapp` false) | `false` | `unknown` |
| licence held by another account (`ownersteamid` is not the player's: Family Sharing) | `true` | `familyShared` |
| the player's own licence, `permanent` | `true` | `purchased` |
| the player's own licence that does not last (a free weekend, a timed trial) | `true` | `free` |

Steam's `ownsapp` is the only thing `owned` reads, and the answer never uses a kind outside `purchased`, `familyShared`, `free` and
`unknown`. The proof is single use within `maxAgeSeconds` (the server remembers an accepted ticket for that long, in this process: a
restart forgets it): the same ticket again in that time is `403 proof_reused`, and Steam is not asked.

| Refusal `code` | When | Retryable |
|---|---|---|
| `invalid_proof` (`403`) | Steam does not accept the ticket (Steam's own reason is in the message), or the ticket is not hex. Steam gives the same answer for an expired ticket and for one made for another nonce: the hint says both. | no |
| `player_banned` | Steam says the account is banned from this publisher's games. | no |
| `proof_kind_not_configured` | There is no `integrity.steamTicket` in `validator.json`. | no |
| `store_unavailable` (`503`) | Steam did not answer, answered 5xx or 429, or refused the publisher key, in any of the calls. Nothing was accepted, so the same proof can be sent again. | yes |

The ticket is a credential until Steam expires it: it is never logged and never written to `ownership.jsonl` (the journal keeps its SHA-256).
Covered by `validator_steam_test.cpp` against the loopback fake of Steam's Web API (purchased, family shared, free, not owned, refused ticket,
mismatched identity, Steam down, DLC, replay, and the whole path from the game's client); as for the rest of this section, Valve's live
service is not: try one ownership check with a real ticket from a build run by Steam before shipping. Things only that test can confirm: that
`CheckAppOwnership` answers under `appownership` as the code expects, that `ownersteamid` is the lender's account for a borrowed licence,
that a ticket made with the nonce as `identity` is accepted by `AuthenticateUserTicket` for that same identity only, how Steam answers
`CheckAppOwnership` for a DLC app id that does not exist (the validator logs HTTP 400 and 404 as a configuration problem and
answers `store_unavailable`), and that the ticket's lifetime is longer than a slow round trip.
