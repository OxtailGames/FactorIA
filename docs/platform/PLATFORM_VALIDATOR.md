# Store and platform services: achievements, stats, leaderboards, cloud saves, purchases, page 5 of 5

Part of [Store and platform services: achievements, stats, leaderboards, cloud saves, purchases](../PLATFORM.md) (the entry page lists every page).

## 9. The purchase validator: grants a player cannot forge

A purchase that the game grants on the player's own computer can be forged: a modified client says "bought" and nobody
asked the store. The **validator** is a small server you run (`factoria validator`, the command
`platform.serve_validator`): the game sends it each store purchase, the validator checks it against the store, writes down
what it granted and answers with an **entitlement signed with the project's key**. With `platform.purchases.validate` on, the game
grants an item only when that answer verifies. The same server and the same signed envelope carry the other checks that must
not trust the client (scores, the time), each on its own route.

```
 game  --POST /v1/purchase-->  TLS terminator  -->  factoria validator  --> the store (Apple, Google, Steam)
 game  <-- signed entitlement --                       journal (grants.jsonl)
```

Which stores can be checked: the validator knows a **store checker** per store, named in `validator.json` (below). Two ship:
`fake`, which accepts the fake backend's receipts so a game's whole purchase path can be tried with no store account, and
`apple`, which checks App Store purchases (see "Apple" below). A checker for another store is one more file and one more
section of `validator.json`: until the section exists the validator answers a purchase of that store with a signed
`store_not_configured` refusal.

### Run it

```bash
# On the machine that has the project's keys (a test run):
factoria validator --data-dir ./validator-data --project . --config ./validator.json

# On a server that never sees the project: the game's id and the signing seed from the environment.
FACTORIA_PACK_SIGNING_SEED=<64 hex characters> \
  factoria validator --data-dir /var/lib/fa-validator --game-id com.example.game \
  --config /etc/fa-validator/validator.json --host 127.0.0.1 --port 8787
```

`factoria validator` starts the command and stays until Ctrl+C or SIGTERM (a service manager's stop; the port can be bound again at once
after a stop, with no wait for the old connections). A port that another program holds is an error that says so and suggests `--port`. Inside a session the command is
`platform.serve_validator {port, host, dataDir, config, projectDir | gameId, stop}`: it returns the status (`url`, `port`,
`gameId`, `keyId`, `publicKey`, `stores`, `journalEntries`, `warnings`) at once, and `{"stop": true}` stops it. `port` 0 picks a
free port (the status says which). `host` is `127.0.0.1` by default; any other address is the `publish` capability of the
command.

`GET /v1/health` answers `{ok, service, version, protocol, gameId, keyId, stores}`, unsigned, for a load balancer or a quick
check with curl. `keyId` is the id of the key that signs: compare it with `factoria call project.keys '{"action":"status"}'`.

### TLS: a terminator in front

The validator speaks **plain HTTP/1.1**, one request per connection. Put a TLS terminator in front of it (nginx, Caddy, a
cloud load balancer, your host's HTTPS proxy), keep the validator on `127.0.0.1`, and write the terminator's `https://` address in
the game. The game refuses a validator address that is not `https` unless the host is this computer (`127.0.0.1`,
`localhost`, `[::1]`), so a purchase and its receipt never cross the network in the clear. Behind a terminator every request
comes from the terminator's address, so the validator believes `X-Forwarded-For` (then `X-Real-IP`) **only from a trusted proxy**
(`server.trustedProxies` in `validator.json`, by default every `127.x.x.x` address, i.e. a terminator on the same machine): the rate limit
(below) then counts the right-most forwarded address that is not itself a proxy, so each player has their own window. A header from any other
peer is ignored (it is a claim, not a fact). Put the terminator's address in `trustedProxies` when it is on another machine, and make it
set `X-Forwarded-For` itself (nginx: `proxy_set_header X-Forwarded-For $remote_addr;`, which replaces what the client wrote).

### The game's side: `factoria.json`

```json
{
  "network": { "hosts": ["validator.example.com"] },
  "platform": {
    "validator": { "url": "https://validator.example.com", "timeoutMs": 10000 },
    "purchases": { "validate": true },
    "products": [ { "id": "coins100", "type": "consumable" } ]
  }
}
```

- `platform.purchases.validate: true` needs `platform.validator.url`: `project.validate` says so as an error, with the fix, when
  it is missing, and when the address is plain `http` on a host that is not this computer.
- The validator's host must also be listed in `network.hosts` ([NETWORKING.md](../NETWORKING.md)): it is a connection of
  the game like any other.
- `timeoutMs` (1000 to 60000, default 10000) is how long the game waits for one answer. A purchase with no verdict after `timeoutMs` plus
  15 seconds is closed as `pending`, so `buy()` never waits for ever.

What the game does with `validate` on:

| Case | What the script sees |
|---|---|
| The validator grants it and the answer verifies | `buy()` resolves `{ status: "purchased", productId, transactionId, receipt, validated: true, entitlement }`. Grant `entitlement.quantity` of the product and call `finish(transactionId)`. |
| The validator cannot be reached, said "try later", or its answer does not verify | `buy()` resolves `{ status: "pending", productId, reason, validated: false }`. Nothing is granted and the transaction is **not finished**: the store delivers it again (a `purchase` event, or the next run), and it is checked then. |
| The validator refuses (a receipt the store does not know, a store that is off) | `buy()` rejects with code `"failed"` and the validator's message. A `purchase` event for the same case has `status: "failed"`, `message` and `code`. |
| `purchases.restore()` | Every entry is checked. When any of them cannot be checked now the whole call rejects with code `"network"` and grants nothing; refused entries are left out of the list. |

`platform.purchases.finish` works only for a transaction the game was told about, and with `validate` on the game is told
only about validated ones, so an unvalidated purchase cannot be consumed. When the backend offers `platform.integrity.token`, the
game asks for one (with a fresh challenge) and sends it along with the receipt; the validator stores it ("What it stores") and does
not judge it. Without a validator set up in the run (for example the editor without the project's key), every store purchase is
`pending` with the reason, never granted.

### How the game checks the answer

An answer is `{"v":1,"payload":"<JSON text>","keyId":"<hex>","sig":"<hex>"}`. `sig` is the Ed25519 signature, with the project's signing
key, over the text `factoria.validator.v1\n` followed by the bytes of `payload` exactly as sent (it is text that holds JSON: nothing is
re-serialized, so nothing has to be canonical). The payload always holds:

| Field | Meaning |
|---|---|
| `kind` | `"purchase"`, `"time"`, ... or `"error"`. |
| `gameId` | `factoria.json`'s `id`. |
| `nonce` | The request's, repeated. |
| `issuedAt` | The server's UTC clock in milliseconds. |

A purchase payload adds `store`, `productId` (the catalog id), `storeProductId`, `transactionId`, `type` (`"consumable"`,
`"nonConsumable"`, `"subscription"`), `quantity`, `expiresAt` (a subscription's period end, UTC ms), `environment` (what the store said:
`"production"`, `"sandbox"`, `"test"`), `duplicate` (this transaction was granted before) and `grantedAt`. An error payload adds `code`,
`message`, `hint` and `retryable`: it is signed too, so the game can tell a refusal from a broken network.

The game believes an answer only when the key id is the project's, the signature verifies, the payload is a JSON object, its `gameId` and
`nonce` are the request's, its `kind` is the one asked for (or `"error"`), and, for a purchase, the store, the transaction and product are the
ones it sent. The nonce is 16 random bytes made for each request, so an old answer cannot be replayed for a new purchase. The public
key is the one in the exported player's slot (a release export puts it there with the pack's keys, [EXPORTING.md](../EXPORTING.md)); a run
in the editor or with the CLI reads it from the project's key store or from `FACTORIA_PACK_SIGNING_SEED`, and never creates a key. The
validator uses the same key that signs the game's pack: it is a signing key, never put it in the project, the game or a client.

### Keys on the server

The signing seed is a secret. On the machine that made it, `factoria validator --project .` reads it from the key store. On a server:

1. On the developer's machine: `factoria call project.keys '{"action":"exportEnv","file":"validator.env"}'` writes the two variables
   for a secret store (the pack key is not needed by the validator: copy only `FACTORIA_PACK_SIGNING_SEED`).
2. Set `FACTORIA_PACK_SIGNING_SEED` in the validator's environment (a systemd `EnvironmentFile`, the host's secrets) and run with
   `--game-id <the id>`.

A patched copy of the game can skip the check: the gate runs in the player's own binary, so a modified client can simply grant
itself the item. What the validator gives you is a signed fact that a store transaction exists, once; the real protection is to keep what
the player owns (coins, unlocks) **on a server of yours** that asks the validator, and not only in the game's save. `duplicate: true` means
"granted before": the game deduplicates by `transactionId` (keep the ids it has applied), the validator does not stop the game from
applying one entitlement twice.

No answer, log line or error ever repeats the seed. Anyone who has it can sign entitlements: keep it out of backups of the game's
repository and out of the validator's data folder.

### `validator.json`

The server's own configuration, on the server (never in the game project, never exported). It holds no secret: the Apple key is
read from an environment variable it only names. Its top-level keys are **store names**; each value is that store's settings. An unknown key is an error that
names the file, the JSON pointer and the closest store name (`"fak"`: did you mean `fake`?), and the server does not start.

```json
{ "fake": { "enabled": true } }
```

or, for the App Store:

```json
{ "apple": { "bundleId": "com.example.game", "serverApi": { "issuerId": "57246542-96fe-1a63-e053-0824d011072a", "keyId": "ABCDE12345", "privateKeyEnv": "APPLE_IAP_KEY" } } }
```

| Section | Settings |
|---|---|
| `server` | Not a store: the HTTP side. `trustedProxies` (list of IPv4 addresses or `a.b.c.d/n` ranges, up to 64; default `["127.0.0.0/8"]`) are the peers whose forwarded address is believed; `globalRateLimit` (whole number, default 6000) is the ceiling of `POST` requests per window for all addresses together. |
| `products` | Not a store: the catalog (below). |
| `fake` | `enabled` (boolean, default false). `true` accepts the receipts of the fake backend (`fake-receipt-<n>`), for trying the whole path with no store account. **Never on a server that serves real players**: anyone could grant themselves anything; on a host other computers can reach the server starts but says so loudly in its log and in the status `warnings`. With `false` or without the section the fake store is refused with a signed `store_disabled` or `store_not_configured`. |
| `google` | Google Play: `enabled` (boolean, default true), `packageName`, `licenseKey` and `developerApi` (`{"serviceAccountEnv": "<variable>"}`). Needs `packageName` and at least one of the other two; see "Google Play" below. |
| `steam` | Steam microtransactions (`ISteamMicroTxn`). `appId` (whole number or text, required), `publisherKeyEnv` (the NAME of the environment variable that holds the publisher Web API key, required), `enabled` (boolean, default true), `sandbox` (boolean, default false: use `ISteamMicroTxnSandbox`, orders charge nobody), `currency` (ISO 4217, default `"USD"`), `language` (default `"en"`). See "Steam" below. |
| `apple` | The App Store (StoreKit 2). `bundleId` (text, required unless `enabled` is false) is the app's bundle id; `enabled` (boolean, default true); `allowSandbox` (boolean, default false) accepts sandbox and TestFlight purchases, for a validator used for testing; `serverApi` (object, optional) turns on the online check: `issuerId`, `keyId` and `privateKeyEnv`, the NAME of the environment variable that holds the App Store Connect key. See "Apple" below. |

#### `products`: what the validator sells

The purchase route believes the server's catalog, never the request. A patched game that bought a cheap item could otherwise send
the expensive product's id with the cheap item's store id and receipt, and every check would pass.

```json
{ "apple": { "bundleId": "com.example.game" },
  "products": {
    "gems_100":   { "type": "consumable", "apple": "com.example.gems100", "google": "gems_100_gp" },
    "remove_ads": { "type": "nonConsumable" },
    "vip":        { "type": "subscription", "apple": "com.example.vip.monthly", "google": "vip_monthly" } } }
```

The key is the game's product id (the `id` of `platform.products`). `type` (required) is `"consumable"`, `"nonConsumable"` or
`"subscription"`. Each store key (`apple`, `google`, `steam`, `fake`) is the id that store sells the product under and defaults to
the game's id. Unknown keys, a missing `type` and a value of the wrong type stop the start with the JSON pointer and a "did you mean".

For every purchase the route takes the store id and the type from this entry, never from the body: a product that is not in the
catalog is a signed `unknown_product` (its message names only the id the client sent; the server's log lists the ids that exist), a
receipt for another store id than the catalog's is `product_mismatch`, and so is a receipt whose proven kind (a store receipt or answer
decides it) differs from the catalog's `type`. The `storeProductId` and `productType` that `platform.products` makes the game send are
still accepted, so a game built before this change keeps talking to the server, but the server ignores both.

A product the catalog no longer has is `unknown_product` for **every** request, including a retry of a purchase the validator already
granted: the journal is never consulted for an id the catalog does not know. Keep a product in `products` for as long as players may
still retry its purchases (for instance after a crash before the game stored the answer); remove it only when no such retry can come.

**Refusals every store shares** (the catalog's, before any store is asked; each is a signed error with a hint):

| Refusal `code` | When | Retryable |
|---|---|---|
| `unknown_product` | The product id the game sent is not a key of `products` (HTTP 403). | no |
| `no_catalog` | The file has no `products` section and the store is not `fake` (HTTP 403): add it. | no |
| `product_mismatch` | The receipt is for another store id than the one this store's key gives for the product, or for another kind than its `type`. Each store's table says what it compares. | no |

A `validator.json` without `products` keeps working only for the `fake` store (tests; it then takes the request's fields as before). Any
real store is refused with a signed `no_catalog` that says to add `products`, and the start logs that once (and puts it in the status
`warnings`); the server still starts, so `/v1/health`, `/v1/time` and the fake store stay available while the file is fixed.

| `scores` | Not a store: the builds the validator can replay a score on, the child process's limits and the Steam forward. See [Scores](#scores-a-leaderboard-entry-with-a-proof). |

Without `--config` no store is configured and every purchase is a refusal that says how to add one. To try a game: run the validator with
`{"fake":{"enabled":true}}`, set `platform.validator.url` to `http://127.0.0.1:<port>` and `network.hosts` to `["127.0.0.1"]`, and buy with the
fake backend (`platform.set_fake`).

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
same receipt: the answer carries the new `expiresAt` (see "What it stores"). One that Google says ended is refused.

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
   `POST /v1/purchase` with `store: "steam"`, which carries a fresh ticket the same way. A declined order is a `failed` event with
   `code: "cancelled"`.
3. The checker calls `QueryTxn`. When the order is `Approved` it calls `FinalizeTxn` (Steam charges the player then) and asks again; it
   grants only an order Steam reports as `Succeeded`, for the player of the order (the grant's `playerId`). A retry of a finished order
   asks Steam again and finalises nothing twice; the validator's journal grants it once.

An engine-driven `platform.purchases.buy` for Steam microtransactions (one call that starts the order, shows the dialog and waits) does not
exist yet: a game writes the three steps above in its script (`http.fetch` for the init request, using the signed answer's fields).

**What is checked.** The order id is the only thing of the request that is believed: the player, the item, the quantity and the amount come
from Steam, and the type and the item id from the catalog. When the ticket of the purchase request is present it must belong to the
order's player. When the catalog entry has an `amount`, an order of one unit must have paid exactly that (a quantity above one is not
compared: Steam's amount is the line's total). An order must hold exactly one item.

| Refusal `code` | When | Retryable |
|---|---|---|
| `store_disabled` | `"enabled": false`. | no |
| `invalid_order_id` | The `transactionId` is not the number `/v1/steam/init` answered (`400`). | no |
| `product_not_on_steam` | A subscription, a product with no Steam item id, or (init) no `steam` entry in the catalog. | no |
| `invalid_ticket` | The ticket is empty, not hex, too long, or Steam does not accept it. | no |
| `player_banned` | Steam says the account is banned from this publisher's games. | no |
| `order_not_yours` | The ticket belongs to another player than the order. | no |
| `transaction_not_found` | Steam does not know the order (`404`). | no |
| `purchase_pending` | The player has not approved the order yet (`409`): ask again after the overlay's answer. | yes |
| `purchase_failed` | Steam says the order failed: nobody was charged. | no |
| `purchase_voided` | Refunded, partly refunded or charged back. | no |
| `unsupported_order` | The order does not hold exactly one item. | no |
| `amount_mismatch` | The order paid another amount than the catalog's price. | no |
| `steam_order_refused` | (init) Steam refused `InitTxn`; the hint says Steam's error. | no |
| `store_unavailable` | Steam did not answer, answered 5xx or 429, or refused the publisher key (`503`). What happened goes to the log only. | yes |

**The ticket helper.** `steam_resolve_ticket(checkers, ticket, identity)` (`tools/common/include/fa/tooling/validator_steam.h`) returns the
SteamID64 Steam proves for a session ticket, or the refusal to answer with (`invalid_ticket`, `player_banned`, `store_not_configured`,
`store_disabled`, `store_unavailable`). Any route that must know the player uses it; none reads a SteamID out of a request body. It
makes one HTTPS call and blocks up to about 10 seconds, so call it from a route handler, never from the accept thread.

**What runs where.** Everything on the server is covered by tests against a loopback fake of Steam's Web API (`validator_steam_test.cpp`:
init, query, finalise, refusals, sandbox, the ticket helper, and the whole path from the game's client). The plugin is covered against
the mock Steamworks library of its tests. What neither shows is Valve's live service: try one order in the sandbox
(`"sandbox": true`, a Steam account with access to the app, the game started from Steam) before shipping.

### What it stores

One file, `<dataDir>/grants.jsonl` (readable by its owner only on Linux and macOS): append-only, **one JSON line per granted transaction**, plus a lock file next to it. A line holds the
store's name, the store's `transactionId`, the catalog `productId` and the store's `storeProductId`, the kind (`type`), `quantity`,
`expiresAt`, the `environment`, `grantedAt` (UTC ms) and, only when the game sent them, `playerId` (what `platform.player` says, the
store's own id of the signed-in player), `integrityToken` and `integrityChallenge` (kept as received, not judged). It holds no
receipt, no name, no address and nothing else about the player. A game that sells to players of a country with data rules lists it
in its privacy policy: the transaction and the optional player id are what the server keeps.

- **Written before the answer.** The line is appended under the repository's file lock (two validators on one folder cannot grant a
  transaction twice) and flushed to disk before the answer leaves. An answer the game got is a grant the journal has; a grant that
  could not be written is a retryable error and grants nothing.
- **Idempotent, for the same receipt.** The key is the store plus the `transactionId`. Asking again with the same receipt answers the
  same entitlement (`duplicate: true`, the first `grantedAt`) and writes nothing: a purchase delivered twice by the store is granted
  once. The journal keeps the SHA-256 of the receipt each grant was made for (`receiptHash`, never the receipt): a transaction id is
  easy to guess, so a request with another receipt goes to the store's checker again, and the record answers only when the checker
  confirms that receipt is for that very transaction (otherwise the refusal is signed). A grant written without a hash is checked
  again once. The same transaction for another product is a `transaction_mismatch` refusal.
- **A subscription renews.** A subscription whose recorded `expiresAt` has passed is not answered from the journal, even for the same
  receipt: the store's checker is asked again (the store may have renewed it, or kept it alive in a grace period). When it confirms
  a later end of the period, the journal appends an **update line** to the grant, `{"update":"expiresAt","store","transactionId","expiresAt","updatedAt","receiptHash"?}`,
  and the answer carries the new `expiresAt` with `duplicate: true` (it is the same grant: the first line stays its identity and
  `grantedAt`). The expiry only ever rises. A load folds the update lines into their grants in file order; a journal without
  update lines loads as before, and an update line of a grant the file does not have is skipped with a warning. A refusal (expired,
  on hold) leaves the journal as it was.
- **Loaded at start.** A line that is not a valid grant (a write cut short by a crash, or edited by hand) is skipped with a warning
  that names its line number; the next grant starts on a new line, so the damaged one stays apart. The journal holds at most 2,000,000
  grants; past that the answer is a refusal that says to archive `grants.jsonl` and start a new file.

### Limits

Every limit is a count, not a measure of how fast the machine is.

| Limit | Value |
|---|---|
| Request head | 32 KB (`431`). |
| Request body | 64 KB (`413`, answered before the body is read); `POST /v1/score` takes 4 MB (a run's recording). A `POST` needs `Content-Length`: without it, or with `Transfer-Encoding: chunked`, the answer is `411` ("send Content-Length"). |
| Served at the same time | 8 connections, 32 more waiting; further ones are closed. |
| A request that does not arrive | closed after 5 s without a byte or 10 s for the whole head and body (`POST /v1/score`, whose body is up to 4 MB, gets 60 s for it, and is dropped after 2 s if it arrives slower than 8 KB/s on average). |
| Rate | 120 `POST` requests per client address in 60 s (behind a trusted proxy the forwarded address, else the peer's) and 6000 for all addresses together (`server.globalRateLimit`); past either, `429` with `Retry-After` and a signed `rate_limited` error with `retryable: true`. Requests count before their body is validated. The table remembers 4096 addresses at once; new ones wait for the window to end. |
| Fields | `receipt` 60 KB, `integrityToken` 16 KB, ids 256 bytes, `transactionId` 512 bytes (`400 bad_request` with the field's pointer). |

### Signed time: `game.today({ source: "validator" })`
`POST /v1/time` is what the script API reads for a date the player cannot move (SCRIPTING_RENDER_SERVICES.md, "Where the date comes
from"). The game asks once when a script first reads the validator source, checks the signature, nonce and `kind` like every answer,
and takes `utcMs` as the validator's time at the middle of the request. From then on the time is that plus the device's monotonic
clock (which counts sleep and which the player cannot set); the game asks again every hour and, after a failed request, every 30
seconds. Until the first answer `today()` says `clock.status: "pending"` and answers the guarded device date; when the validator
cannot be reached or is not this game's, it says `"unavailable"` with the same date and the log names the setting to fix.
A game that must be strict does nothing on `pending` and `unavailable`. The request is only made by a game with a window
(`factoria.json` `platform.validator.url` set); tests, headless runs and replays answer their fixed date with status `ok`.

### Routes

| Route | What it does |
|---|---|
| `GET /v1/health` | Who answers, unsigned. |
| `POST /v1/purchase` | `{v, gameId, nonce, store, productId, transactionId, receipt, storeProductId?, productType?, playerId?, integrityToken?, integrityChallenge?}` -> the signed entitlement (`kind: "purchase"`). `storeProductId` and `productType` are ignored: the catalog decides. |
| `POST /v1/steam/init` | `{v, gameId, nonce, productId, ticket, identity?, language?}` -> the signed order (`kind: "steamInit"`: `orderId`, `productId`, `itemId`, `amount`, `currency`, `steamId`, `sandbox`). Starts a Steam microtransaction; see "Steam". |
| `POST /v1/time` | `{v, gameId, nonce}` -> `{kind: "time", utcMs}`, signed: a clock the player's device cannot set. |
| `POST /v1/score` | A leaderboard score with a proof (a replay of the run, or limits) -> the signed verdict (`kind: "score"`). See [Scores](#scores-a-leaderboard-entry-with-a-proof). |

A `POST` needs `"v": 1`, this game's `gameId` and a `nonce` of 16 to 128 characters of `A-Z a-z 0-9 - _`. A request that fails those rules
is a `400`, signed when it carried a valid nonce; an unknown path is `404` (with the closest route) and a known path with another method is
`405` with `Allow`. An error the server cannot recover from is a signed `internal_error` (`500`, retryable).

### Scores: a leaderboard entry with a proof

A leaderboard that pays something (a ranking, a prize) invites a forged score. `platform.leaderboards.submit(board, score, {proof})`
makes the validator vouch for it before the store sees it. The proof is a property of the board and of the call:

| `proof` | What the validator does | When to use it |
|---|---|---|
| `"none"` (default) | Nothing: the store takes the score as submitted, the call is the one of every earlier version. | Boards nobody wins anything on. |
| `"limits"` | Refuses a score the board's declared `limits` make impossible. No replay. | A game too long, or too dependent on things a replay cannot reproduce, to run again. It stops the absurd scores, not the plausible forged ones. |
| `"replay"` | Plays the run's **input recording** again, headless, in a child process on its own copy of the same build, and accepts only a score that the game submits again, to the same board, at the same frame, with the same number. | Games whose score is a function of the inputs, the seed and the engine clock (the engine's determinism rule). |

**In `factoria.json`** a board declares what it needs; a board with a proof needs `platform.validator.url` (a missing one is an error
that names the board):

```json
"leaderboards": [
  { "id": "arcade", "name": "Arcade", "order": "descending", "proof": "replay" },
  { "id": "speedrun", "name": "Speedrun", "order": "ascending", "proof": "limits",
    "limits": { "minTimeMs": { "level1": 42000, "level2": 61000 } } },
  { "id": "endless", "name": "Endless", "proof": "limits", "limits": { "maxScore": 250000, "minScore": 0 } }
]
```

`limits` has `maxScore` and `minScore` (the best and the worst score a run can have) and `minTimeMs`: one number (the least time of any
run) or an object with one number per level name. All are whole numbers; unknown keys are errors with the JSON pointer. A board with
`"proof": "replay"` makes the engine record the input from the first frame (up to 108,000 frames, 30 minutes at 60 steps per second);
a game that needs a longer run uses `"limits"`. A board declaring `"proof": "replay"` or `"limits"` refuses a call without it
(`proof_required` below), so a player cannot skip the check by editing the call; **the declaration is the validator's policy
too**: the validator reads the boards from the game's project (the folder of the build the request names), not from the request.

**In the game:**

```js
const run = await platform.leaderboards.submit("arcade", score, { proof: "replay" });
// { id, score, proof: "replay", verified: true, forwarded: false, best? }
await platform.leaderboards.submit("speedrun", ms, { proof: "limits", level: "level1", timeMs: ms });
```

`level` and `timeMs` (whole milliseconds, the run's time) are what `minTimeMs` is compared with: a board with `minTimeMs` per level
needs `level`, and a board with any `minTimeMs` needs `timeMs`. Submit **at the end of the run**, and compute the score only from what
the replay reproduces: inputs, `game.time`, `game.random` and the project's files. A score that depends on a save file, the store's
data, the real clock or the network is not reproduced and the replay refuses it as a mismatch (use `limits` for such a game). The
promise settles with the validator's answer: **refused** rejects with code `"failed"` and the validator's words (what its replay
submitted instead), **busy, down, too slow or not reachable** rejects with `"network"` (retry later; nothing was written) and a game
with no validator rejects with `"unavailable"` at the next frame. Without the validator's accept nothing reaches the store. At most 16
proofs wait at once, and each waits at most 150 seconds. In a headless run (`factoria run --headless --json`), nothing is sent: every
submit is accepted unverified and the report's `scores` lists them (`{boardId, score, proof, frame, level?, timeMs?, playerId?}`),
which is how the validator reads what its child run submitted.

**The request** (`POST /v1/score`, the common envelope `v`, `gameId`, `nonce` of every route plus):

| Field | Meaning |
|---|---|
| `store`, `boardId` | The backend's name and the catalog id of the board. |
| `storeBoardId` | The store's id for the board (the board's name on Steam). Sent for information, **ignored**: the validator takes the store's board from the build's catalog (`ids.steam`, else the board's `id`). |
| `score`, `proof`, `level?`, `timeMs?` | What the call said. |
| `order`, `period` | The board's order and period, for information, **ignored**: the validator takes both from the build's catalog. |
| `periodKey` | The date of a daily board (`"2026-10-23"`) or the Monday of a weekly one: the game's claim of which period the run belongs to. Only the catalog's period decides whether it is used (an `allTime` board ignores it), and it must be a valid `YYYY-MM-DD` (a Monday for a weekly board) within the last 7 days (14 for a weekly board) and at most 1 day ahead of the validator's UTC date, else `400 bad_period_key`: a request cannot name a board of another day or one that does not exist. The replay does not know the player's calendar, so inside that window the date is the player's own word. |
| `playerId?` | The store's id of the player (what `platform.player` says). The game's claim: it is not checked and not part of the match. **Until the validator checks the store's session ticket, anyone who holds a valid recording can post it under another SteamID64**: a proof says the run is real, not whose it is. |
| `frame` | The frame the game submitted at. |
| `build` | `{version}`: the project's `version`, the identity of the build. |
| `seed` | The run's random seed (the replay starts with it). The player's game chooses it, and the validator accepts whichever it is: **a player can look for a seed that gives a high score offline** (the engine is deterministic, so a seed is a replayable roll). A game whose score does not depend on `game.random` has nothing to search; a game that does should draw its levels from a fixed seed of its own (a constant, or the day's date for a daily board) instead of the run's seed. |
| `recording?` | `{encoding: "zlib+base64url", frames, bytes, data}`, only for `"replay"`: the input recording (the JSON `input.record` writes) compressed with zlib and written as base64url, `bytes` its size before compressing. |

**What the recording covers.** The engine records the input of the whole session from frame 0, not of one run: a game that plays several runs in a session (a restart without leaving the scene) sends the recording from the start of the session, and the replay plays all of it from a fresh start, so only the score of a run reproduced that way matches. A game that restarts runs without a new session should submit with `"limits"`, or end the session between runs. Over 108,000 frames the engine stops recording (about 12.5 minutes at 144 steps per second, 30 minutes at 60) and a replay submit after that is rejected at once.

Limits of the recording: at most **108,000 frames**, **64 MB** unpacked, **4 MB** of request body (a recording of a minute of play is
a few KB: it is mostly repeated frames). A longer run is rejected by the game at once (`"failed"`); the validator answers `413
recording_too_long` or `400 bad_recording` (the unpacking is bounded, the validator never reads the recording's JSON itself: the child
process does).

**The answer** is signed like every answer, `kind: "score"`: `{accepted: true, store, boardId, score, proof, verified, forwarded, rank?,
scoreChanged?}`. The refusals are signed errors (`ok: false`) whose `code` says why:

| Status, code | Meaning | Retry? |
|---|---|---|
| 403 `unknown_build` | `build.version` is not in `scores.builds` (the hint lists them). The recording of another build is never played. | no |
| 400 `unknown_board` | The board is not in that build's catalog (the hint lists the boards). | no |
| 400 `bad_period_key` | The board is daily or weekly and `periodKey` is not a valid date of the current periods (above). | no |
| 500 `build_invalid` | The build's catalog changed after the validator started and now has an error. | no |
| 503 `shutting_down` | The validator is stopping; a replay that was running was ended, or a Steam forward was given up (it may or may not have reached Steam: submit again, Steam keeps the better score). | yes |
| 403 `proof_required`, `no_limits`, `replay_not_declared` | The call's proof is not the one the board declares, or the board declares no limits. | no |
| 422 `score_over_limit`, `score_under_limit`, `unknown_level`, `time_required`, `time_under_limit` | A limit refused it. Limits are checked first, for both proofs. | no |
| 413 `recording_too_long`, 400 `bad_recording` | The recording is over the caps or is not a recording. | no |
| 422 `score_mismatch` | The replay did not submit that score (the message lists what it did submit). An edited score, an edited recording, a recording of another build and a game that is not deterministic all end here. | no |
| 422 `replay_failed` | The child exited with an error, or its report was unreadable (the message has its words). | no |
| 503 `busy` | All the child slots are taken (`Retry-After: 5`). | yes |
| 503 `replay_timeout` | The child ran past its wall or CPU limit and was ended (`Retry-After: 30`). | yes |
| 503 `replay_killed` | The child was killed by the system (memory cap, a signal). | yes |
| 500 `replay_unavailable` | The validator cannot start its program (`scores.factoria`). | no |
| 400/403/404/502 `player_required`, `store_not_configured`, `store_rejected`, `unknown_store_board`, 500 | The Steam forward (below). | `store_rejected` for a 5xx or 429 |

**The replay.** The route finds the build (`scores.builds` maps a `version` to the project folder of an exported or built copy of the
game, relative to `validator.json`), writes the unpacked recording to `<dataDir>/scores/run-<n>-<random>.json` and runs the engine
on it (no shell parses the paths: they are arguments; on Linux and macOS a small `sh -c 'ulimit ...; exec "$0" "$@"'` sets the limits first):

```
factoria run <build folder> --headless --frames <recording frames + 1> --input <file> --seed <seed> --json
```

The extra frame is the one in which the game's submit reaches the proof gate. It accepts a score that matches on board, number,
proof, `level`, `timeMs` and `frame`. The recording file is removed after the run, whatever happened. The child:

- is **never in the server's process**; at most `scores.maxConcurrent` `/v1/score` requests that run a child or call Steam at once (default 2, 1 to 6, a counter: a replay
  counts from its start to its answer, a `"limits"` score for Steam while its forward runs, up to 40 s; the other limits checks do
  not count); the next request gets `503 busy` at once, it does not queue. Each holds one of the server's 8 workers, so the ceiling
  leaves two for `/v1/health` and the other routes;
- is ended after `scores.wallSeconds` of wall time (default 30, 1 to 600) on every system. On Linux and macOS it also has
  `scores.cpuSeconds` of processor time (default 30, 0 to 600, 0 is no limit; `ulimit -t`), and on Linux only `scores.memoryMB` of
  address space (default 8192, 0 is no limit; `ulimit -v`: macOS does not enforce it; it limits virtual address space, which a Mesa
  or llvmpipe child maps far past what it uses, so a small number kills a healthy replay). When a `ulimit` cannot be set (a
  hard limit lower than the setting, a shell without it) the replay still runs and the validator logs a warning that names which
  one is missing, once per replay; **Windows has the wall limit only.** Run the
  validator on Linux for the full set;
- starts in its own session, with an environment that holds neither the Steam key nor the signing seed (only `PATH`, `HOME`,
  `TMPDIR` and the like). A server that stops (`SIGINT`, `SIGTERM`, Ctrl-C) ends the children at once and answers their requests
  `503 shutting_down`. A server that dies without a chance to run (`SIGKILL`, a crash, the out-of-memory killer) takes the child
  with it **on Linux** (the child asks for `SIGKILL` when its parent thread ends: `prctl(PR_SET_PDEATHSIG)`) and **on Windows** (the
  job object). **On macOS nothing ends it**: an orphan child plays on to its end of recording, and one that hangs or sleeps stays
  until someone kills it (its wall limit belongs to the dead server; the processor limit does not count a sleeping process), so after a
  crash look for `factoria run ... --headless` processes;
- cannot play more than `scores.maxFrames` frames (default and ceiling 108,000) and its report is read up to 16 MB (a longer one is
  `replay_failed`).

A replay runs `factoria` with the game's own scripts: **a validator that replays a build runs that build's code**. Keep
`scores.builds` to builds you made. The child writes a cache file (`.factoria/cache/load-order.json`) in the build folder, so give the
validator's user a folder it can write to; the write is atomic, so two children of one build do not damage it. At start the validator
reads every build's `platform` section and **refuses to start when it has an error** (a limit that is not a number would otherwise
leave the board with a weaker policy), and removes the `run-*.json` recordings a crashed run left in `<dataDir>/scores/` when they are over 15 minutes old (a validator that shares the data folder may be replaying one now).

**Forwarding to a store.** Steam has a server-side API for leaderboards (`ISteamLeaderboards/SetLeaderboardScore`), so the validator
submits an accepted score itself: the answer says `forwarded: true`, the game's own call is not sent to Steam. Other stores have none,
so the answer says `forwarded: false` and the game submits to the store after the signed accept (its answer then carries
`proof` and `verified`). The Steam forward is on when `scores.steam` names an app:

```json
{ "scores": { "builds": { "1.0.0": "builds/1.0.0" }, "factoria": "/opt/factoria/factoria",
              "steam": { "appId": "480", "keyEnv": "STEAM_PUBLISHER_KEY", "boards": { "Arcade": 7001 } } } }
```

| `scores.steam` | Meaning |
|---|---|
| `appId` | Steam's app id, as text of digits (required). |
| `keyEnv` | The environment variable that holds the **publisher Web API key** (default `STEAM_PUBLISHER_KEY`). The key is read from the environment at each forward, never from a file and never repeated in an answer or a log; without it the answer is `store_not_configured` and nothing else about the score is lost. |
| `boards` | Optional `{ "<Steam board name>": <numeric id> }`. Without an entry the validator asks `GetLeaderboardsForGame` once and keeps the answer. |
| `baseUrl` | The Steam Web API's base (default `https://partner.steam-api.com`). It must be `https` (the publisher key travels in the request), except for a loopback address, which tests point at a local fake. |

The score is sent with `scoremethod=KeepBest` (Steam keeps the better one by the board's own order). Steam's board of a daily or
weekly period is the one named `<store name> <periodKey>`, as the game's backend makes it; the store name and the period are the build catalog's, the key is the checked `periodKey`. A name the Steam list does not have is answered `unknown_store_board`, and the list is read again at most every 30 s. The score must fit 32 bits and the player's
`playerId` must be a SteamID64 (`player_required` otherwise). **Steam's answer is read as documented for the partner API (a `result`
of 1 and `global_rank_new`, `score_changed` when it gives them); that format was not checked against a live Steam.** The `playerId` is
what the game says it is: the replay proves the run, not whose it was (Steam login tickets are a later step).

**What a proof does not do.** A replay proves that *this build* gives *this score* for *these inputs*. It does not prove that a human
pressed them: a bot that plays well is a valid recording. It cannot see a save file, the store, the clock or the network, so a game
that reads them cannot use `"replay"`. A modified game sends a recording of an unmodified build or nothing: the validator plays only
builds it holds, never the player's. The `scores` section is the server's own: like the rest of `validator.json`, keep it out of the
game project and out of the export.

**Settings of `scores`** in `validator.json` (a number out of its range or an unknown key is an error with its JSON pointer and a
"did you mean"):

| Key | Meaning |
|---|---|
| `builds` | `{ "<version>": "<project folder>" }`, the builds a replay may run on (required for `"replay"`). |
| `factoria` | The program to run (default: this server's own `factoria`). |
| `maxConcurrent`, `wallSeconds`, `cpuSeconds`, `memoryMB`, `maxFrames` | The child's limits, above. |
| `steam` | The forward, above. |
