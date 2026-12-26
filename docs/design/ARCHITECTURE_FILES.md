# FactorIA architecture: files and block codecs

Part of [FactorIA architecture](ARCHITECTURE.md) (the entry page lists every page).

## Files: `fa::fs`
Everything the engine reads of a game (scenes, prefabs, textures, sounds, fonts, scripts, `factoria.json`) goes through
`fa::fs` (`core/fs.h`), by project-relative path (forward slashes, no `..`). The paths are answered from one of three
sources: the project folder on disk (`set_project_root`), the APK's assets on Android, or a **game pack**: one read-only
archive (`core/pack.h`) that `fa::fs::mount_pack` mounts, which is how a `--release` desktop export ships a game
([EXPORTING.md](../exporting/EXPORTING_DESKTOP.md#release-build-gamepak)). While a pack is mounted it answers every project-relative path alone
(`read_*`, `exists`, `is_directory`, `file_size`, `modified_time`, `list`); absolute paths and writes still go to the host.
So engine code must not open a game file with `std::ifstream` or `std::filesystem` on a path it built from the project
folder: use `fs::`, or the file will be missing from a packed game. A pack (format 2; format 3 when encrypted or signed, below) holds each file in checksummed blocks of
256 KiB, each compressed with the file type's codec (`core/compress.h`: store, lz4, zstd, gdeflate). On 64-bit desktops it is
memory-mapped once; elsewhere (32-bit, web, `FA_PACK_MAP=0`) it reads positionally (no shared file offset), so it is safe from
any thread either way. `fs::read_view(path)` answers an `fs::FileView` instead of a vector: no copy for a file of a mapped
pack stored as it is (the view keeps the pack mapped while it lives, also after `unmount_pack`), a warm file or an Android
APK asset (`AAsset_getBuffer`), and an owned buffer otherwise; the background loader's texture, model and font reads use it,
and the other loaders still read vectors. A play session's `fa::LoadTrace` (`core/load_trace.h`) hooks into these reads to record each scene's
first-use order and the `loading` section of `play.report`; with no trace alive the hooks cost one atomic load. A trace
belongs to its engine, not to a thread: `Engine` marks its entry points with `LoadTrace::ReadingFor(this)`, so two engines in
one process (the editor's and an in-process `play.auto`) never record each other's reads, the editor's own reads (panels,
the asset browser, tools) are left out of a Play's trace, and work handed to another thread takes
`LoadTrace::current_owner()` with it (the music loader does; the M70.3 loader will, per job). `script/bytecode.h` compiles scripts
for the pack; the module loader reads a compiled script from the same `.js` path.

In front of all three sources lies a **memory overlay** (`core/fs_overlay.h`): files put or marked deleted in memory,
read by the same functions from any thread. Only the development player's live link fills it
([LIVE_EDITS.md](../LIVE_EDITS.md)); while it is empty a read costs one atomic load more.

`fs::cache_dir()` / `fs::set_cache_dir()` is the per-user folder for files the engine can always rebuild (the shader
cache, [in the rendering page](ARCHITECTURE_RENDERING.md#start-up-order-and-the-shader-cache)); the game folder and the save folder never hold them.

**Paths a caller gives to a command that writes.** `fs::resolve(path)` accepts any absolute path, so a command that writes
a file named by its caller never uses it: it calls `fs::resolve_for_write(path, root, allowAnywhere, managed)`
(`core/fs.h`), the one place where such a path is confined. `root` is `WriteRoot::Project` (`project_root()`), `Save`
(`user_dir()`, the game's save folder) or `Export` (`fs::export_dir()`, `set_export_dir`; default
`<project>/build/export`, where `project.export` writes; created by the writer, not by the resolution). A relative path is
joined to the root: `a/../b` is fine, a `..` that leaves the root is `path_outside_root`, and after resolving symlinks
(`weakly_canonical`) the result must still be inside, so a link pointing out, or pointing nowhere, is refused too (for every caller, `allowAnywhere` included: a shared asset folder linked
into the project cannot be written through the link, only by its absolute path from the command line; `project_spelling` also
returns the symlink-resolved form of a path). An
absolute path (`/x`, `C:\x`, drive-relative `C:x`, UNC, `\\?\`, `~`) is `absolute_path_denied` unless `allowAnywhere`,
which only a caller that owns the machine (the command-line user) is given, never an agent. With `WriteRoot::Project` the
project's managed folders (`.git`, `.factoria/` except `.factoria/tmp/`, and the AI tools' configuration `.claude/`,
`.codex/`, `.cursor/`, `.gemini/`, `.vscode/`, `.mcp.json` at the project root, `is_ai_config_path`: `check_writable`'s
rule) are closed to a relative
path and to an absolute one alike (`managed_path_denied`): a path is refused when EITHER its normalized spelling OR its
canonical form (after symlinks) is managed, so a link `meta -> .factoria` and a link `.factoria -> data` both fail; names
are folded to lower case on every system (a case-insensitive volume makes `.GIT` the same folder on Linux too) and lose a
trailing dot or space (Windows strips it: `.git.` is `.git`); a command that picks such a target itself (selections,
previews, review files under `.factoria/`) passes `ManagedFolders::Allow`, and one that writes or deletes a path it derived
from project data (a layer's PNG named by its document) passes `ManagedFolders::AllowExceptAiConfig`
(`resolve_tool_output_path` in tooling). The engine's own setup (`factoria new`, `factoria ai`, skills) writes the AI
tools' files without these checks. A NUL byte, a drive in the first segment of a
relative path and, on Windows, a `:` in any segment are `invalid_path`; so is, on every system (a project must move
between them), a name Windows cannot create: a device name (`CON`, `PRN`, `AUX`, `NUL`, `CONIN$`, `CONOUT$`,
`COM1`-`COM9`, `LPT1`-`LPT9`, and `COM`/`LPT` with a superscript 1, 2 or 3, with or without an extension) or a name ending
in a dot or a space. That rule is about CREATING a name: on Linux and macOS it applies to every segment that is not an
existing regular file, folder or link, so a file that already has such a name (made on Linux) can still be read, and
deleted. On Windows it applies to every segment, as such a file cannot be there (`NUL` exists in every folder, with an
extension too, and `scenes.` is `scenes`). Other names compare without regard to case on Windows and macOS; on Linux they
compare byte for byte, so a name that is not UTF-8 stays what it is. Errors say which form was given, what the root
accepts, the root's real path and the fix, and end with `(code: ...)` (`fs::path_error_code`). In tooling there are three
entry points: `resolve_write_path(projectDir, path, root, managed)` for a path the caller names (the caller's right to
write anywhere decides `allowAnywhere`; managed folders refused unless `ManagedFolders::Allow`),
`project_write_file(projectDir, rel)` for the assets commands, which record project-relative paths and so stay inside the
project for everyone, and `fs.write`, `fs.edit` and `fs.delete`, which refuse the managed folders on the real path.
`resolve_project_path` (`resolve_for_write_in` with `allowAnywhere` false and `ManagedFolders::Allow`) is the reader's and
the tools' own: selections, previews, reads. The checks resolve the path and the caller opens it afterwards: a link
swapped in between is out of scope (it takes a local attacker with write access to the project).

**Windows file rules.** Windows refuses to replace or delete a file another thread has open for reading and moves a file's
time in steps of about 15.6 ms; POSIX does neither, so bugs that follow from them only showed in the Windows CI job. On
macOS and Linux the environment variable `FA_FS_WINDOWS_RULES=1` (ctest sets it for every test: docs/design/BUILDING_TESTS.md, "Running
tests") makes `fa::fs` follow both rules: `fs::ReadStream` (a `std::ifstream` that registers its file while open; `fs::read_*`
use it) makes `fs::replace_file`, `fs::remove_file`, `fs::remove_tree` and `fs::write_bytes` fail on that file the way Windows
does, and `fs::modified_time` / `fs::host_modified_time` round down to 15.625 ms. Code that reads a file another thread or
process writes uses `fs::ReadStream` (or `fs::read_*`) instead of `std::ifstream`; code that replaces or deletes a file
that may be read uses `fs::replace_file` / `fs::remove_file` (they wait for readers, as `write_bytes` does) instead of
`std::filesystem::rename` / `remove`; a change detector uses `fs::modified_time` / `host_modified_time` instead of
`std::filesystem::last_write_time`, and still reads once more after a change (a time that did not move does not prove the
file did not change). With the mode off, the registry costs one atomic load per call.

**Writes are atomic and flushed.** `fs::write_bytes` / `write_text` write a temporary file next to the target, flush it to
disk, and only then rename it over the target (on POSIX the folder is flushed after), so after a power cut the file is the old
one or the new one, never empty. Linux and Android use `fsync`; macOS and iOS `F_BARRIERFSYNC`, which keeps the order of
data and rename for about 1 ms a file (`F_FULLFSYNC`, which also empties the drive's cache, takes about 7 ms: too slow for
every write); Windows `FlushFileBuffers`; the web build flushes nothing (`flush_user_dir` stores its files).
Files that can be made again (an export, the live files of the graph preview) are written under
`fs::UnflushedWrites`, which skips the flush for its thread and keeps the atomic replace.

**Private files** (`core/private_file.h`): `fs::write_private(path, bytes)` writes a file only its owner can open (secrets: the
AI config with a key, the feedback admin token) and `fs::make_private(path)` restricts a file another program made (the Android
keystore). The file is created restricted from its first byte (`open` with 0600 on POSIX; on Windows a protected DACL whose only
entry is the current user, set in `CreateFileW`) and replaces the old one with `fs::replace_file`, so no reader sees a
half-written or a world-readable file. Do not write a secret with `fs::write_text` plus a later `chmod`.

**Sealed files** (`core/crypto.h`, namespace `fa::crypto`): our own SHA-256 (`hash.h`), HMAC-SHA256, HKDF-SHA256, ChaCha20-Poly1305
(RFC 8439) and a file format on top: `seal_blob(key, aad, data)` / `open_blob(key, aad, blob)` (magic `FASB`, version, a random salt and
nonce from the operating system's CSPRNG per seal, ciphertext, 16-byte tag; the blob is 50 bytes larger than the data). It is for
save files: a player cannot read or edit one, and a damaged one is reported ("the data was changed or the key is wrong", nothing
decrypted) instead of loaded. It is not DRM: a key shipped inside the game can be extracted, and an older sealed file can be put
back (a rollback), so a counter inside the data is the game's part. The random bytes (`random_bytes`) are I/O, not the simulation:
never `world.rng()` for a nonce, never `rand()`. Tests check every primitive against the RFC vectors (`tests/test_crypto.cpp`).
The save slots (M98.1b) pick the key and expose this; nothing else in the engine uses it yet.

**Signatures** (`core/crypto.h`, same namespace): SHA-512 (FIPS 180-4, `sha512` and the streaming `Sha512`) and Ed25519 (RFC 8032, pure, our
own code: 10-limb field arithmetic in 32/64-bit integers, so it builds the same with MSVC). It is for the things that must come from
us and no one else: a signed release list, a signed pack, a patch or a mod, a validator's answer. **The engine verifies, the tools sign.**
`ed25519_verify` / `ed25519_check` and `verify_detached` are in `crypto.h`, so a game can carry a public key; key generation and signing
are in `core/detail/ed25519_internal.h` ("for fa_tooling only", its own object file `ed25519_sign.cpp`, which a game's binary never
references) and `fa_tooling` wraps them (`tooling/crypto_sign.h`) in the commands `crypto.keygen`, `crypto.sign_file` and
`crypto.verify_file`. Everything that touches the seed is constant time (a fixed-window multiplication that reads all 16 table entries
under a mask, no branch or index from a secret) and the seed copies the commands and the core API make are wiped with `secure_zero` on every path (the field temporaries inside the ref10 arithmetic are not wiped); verification handles public data only.
Verification is **strict and cofactorless** (`[S]B = R + [k]A`, compared as encodings): S must be below the group order, A and R must
be canonical encodings of points of the curve (y below p, no "negative zero"), and A and R must not have small order (1, 2, 4 or 8:
`[8]P` is the identity), so the same bytes mean the same to every implementation; mixed-order points are accepted, as in RFC 8032.
A detached signature is the 78-byte file `FASG` (magic, version 1, algorithm 1 = Ed25519, the 8-byte key id, the signature), by
convention `<file>.sig`. The key id is the first 8 bytes of SHA-256 of the public key: a binary that carries a current and a next key
picks the right one by id (`verify_detached`), and an error can name the key a file wants. It is a label; only the signature decides.
Keys have a text form of 64 hex characters (`hex_encode`, `public_key_from_hex`) for source, docs and config. It proves who made the
bytes, not that they are safe: the private key stays off the machines that ship the game, and a key that leaks cannot be taken back
except by shipping a build with another public key (so carry the next key early). Parsers have the fuzz target `signature`; the tests
(`tests/test_ed25519.cpp`, `tools/common/tests/crypto_sign_test.cpp`) check the RFC vectors, every flipped bit and the strictness
rules. One megabyte verifies in about 3.6 ms in an optimized build (`-O2`, Apple M-class core), of which hashing the message is all but about 0.15 ms
(a 64-byte message verifies in 0.15 ms).

**Child environment** (`core/process.h`, `core/child_process.h`): by default a child inherits the whole environment. A child that
runs text from a prompt, a project or a stranger (hooks, AI agents, tool servers) sets `ProcessOptions::inheritEnv` /
`ChildOptions::inheritEnv`, an allow-list of names (or `PREFIX*`; case-insensitive on Windows): only those variables of the parent
reach it, then `env` is added and `unsetEnv` removed. `fa::base_child_env()` is the list every child needs (`PATH`, `HOME`, the
locale, temp folders, `SystemRoot`/`ComSpec`... on Windows) and `fa::child_env_allow(extra)` joins it with more names. tools/ai
builds each provider's list (`tools/ai/src/ai_env.h`) and the user extends it with `inheritEnv` in ai.json
(docs/AI_PROVIDERS.md, "Environment of the programs the AI starts"). An unset `inheritEnv` keeps the old behaviour. The list is a
floor against leaking a secret by accident, not a barrier: a child that runs with no sandbox (a shell, an agent in a permission
mode without checks) runs as the user and can read `ai.json`, the keychain and the files itself. A signed export run through the
stdio `factoria mcp` gets no `FACTORIA_*_PASSWORD` for the same reason: signing passwords are not in any allow-list.

### Encrypted and signed packs (format 3, M148)

`PackWriter::set_encryption(key)` and `PackWriter::set_signer(sign)` make the pack format 3; with neither, the writer
still writes format 2 byte for byte and the reader reads 1, 2 and 3. The full layout is the comment at the top of
`core/pack.h`; in short:

- **Header, 40 bytes:** the format-2 header (version 3, flags `kPackFlagEncrypted` / `kPackFlagSigned`), a 16-byte random salt
  (zeros when not encrypted, so a signed-only pack is reproducible) and an 8-byte key check.
- **Encryption.** Each block is compressed, then sealed with ChaCha20-Poly1305 under `HKDF-SHA256(project key, salt, "FactorIA
  pack data key v3")`; a sealed block is 16 bytes (the tag) larger. The nonce is never random: it is the block's index in the
  block table (domain byte 0), and the index's own nonce has domain byte 1. The AAD binds the 40 header bytes, the block's table
  index and its raw bit, so a block cannot be swapped with another, moved, or kept after a header bit changes. The file table
  (paths, sizes, codecs, offsets) is inside the sealed index, so nothing in the file names a path. The key check is
  `HKDF(key, no salt, "FactorIA pack key check")` truncated to 8 bytes and does not depend on the salt: a different key fails
  there (`PackErrorKind::WrongKey`), and an index that does not open with the right key (or a changed salt) is a changed pack
  (`Tampered`). The one case that reads as `WrongKey` is an UNSIGNED encrypted pack whose salt and key check were both changed: the reader cannot tell it from a pack written with another key (a trusted signature, when the game requires one, catches it as `Tampered`). When the check differs, the reader opens the index once more with the header as THIS key's check would have
  written it: if that authenticates, the pack was written with this key and only the check bytes (header 32..39) were changed,
  so it is `Tampered`, not `WrongKey` (without a trusted signature this is the only guard on the header). The check reveals nothing the tag does not. A key derivation that fails is an error of
  its own, never a check of zeros.
- **Signing.** The block table holds the SHA-256 of each block's stored bytes (after encryption) instead of the XXH32, and 78
  bytes of detached `FASG` signature (`core/crypto.h`) sit between the index and the footer. The signature covers a domain
  string, the header, the index offset and the index bytes as stored, so it covers every block through the table. `engine/core`
  has no signing code: the writer calls the `PackSignFn` the caller passes (tools wrap `fa/tooling/crypto_sign.h`).
- **Reading.** `PackOpenOptions` (also taken by `PackReader::open_memory` and `fs::mount_pack(path, options)`) holds the 32-byte
  key, the trusted Ed25519 public keys, `requireSignature` and `requireEncryption` (an unencrypted pack is refused as `WrongKey`:
  "The game's files are not encrypted"). `fs::mount_pack(std::shared_ptr<const PackReader>)` mounts a reader that is already open
  (the player opens its pack once to test it and mounts that one). `fs::set_pack_tamper_handler(fn)` is told every time a read
  through `fs` (`read_bytes`, `read_view`, `read_text`, a stream) finds a `Tampered` block, after the result is made and with no
  `fs` lock held, from whichever thread read; the player installs one that says so and ends the process, so a changed block
  read mid-game stops the game (the tools install none). The order at open: header and flags, footer, key missing, signature
  required, signature verified (by key id, before anything is decrypted: a signature that does not verify is always refused, a
  signer that is not trusted only with `requireSignature`), key check, index decrypted. Every block is checked each time it is
  read: SHA-256 (signed) or XXH32 (encrypted only), then the tag, then decompression. The derived key is wiped when the
  reader goes away; no key is ever put into an error or the log.
- **A pack inside another file.** `PackReader::open_descriptor(fd, offset, length, name, options)` reads a pack that starts at `offset`
  inside an open file and is `length` bytes long (the Android player: `AAsset_openFileDescriptor64` of an uncompressed `game.pak` in
  the APK gives that triple). It takes the descriptor over (closed on failure too), bounds every read by `length` (a footer or an
  index that points past it fails like a short read, an ordinary error, never a read of the neighbouring file; a block inside the
  region that was changed is `Tampered` as everywhere), and maps the region with a page-aligned offset
  (`pack_map`: the delta to the page or allocation boundary is added on the way in and taken off by the pointer on the way out). It
  registers nothing with the Windows file rules and has no DirectStorage path, because both need a path. Host tests:
  `engine/core/tests/test_pack_region.cpp` (POSIX).
- **Errors.** `pack_error_kind(error)` tells `Tampered`, `KeyMissing`, `WrongKey`, `NotSigned` and `UntrustedSigner` from other
  errors by the first words of the message (`kPackTamperedText` and friends). A block that fails is "The game's files were
  changed or damaged (... block 2 of 4 of 'assets/hero.png' ...)" with the hint to install the game again: words for a player,
  the path and block for the log.
- **Cost.** `Counters::bytesDecrypted` and `bytesHashed` count the work. A read decrypts into one buffer per block (no
  zero-copy view of an encrypted pack; a signed-only pack still maps and hashes in place), and DirectStorage is not used
  (`direct_storage_possible()` is false and `range_layout` answers "not available"): its reads would reach the GPU without
  decryption or the hash check, so a gdeflate file of such a pack is decoded on the CPU like lz4 or zstd.
  An encrypted and signed pack hashes every block too, although the tag already authenticates it: the tag proves only that
  someone holding the pack key sealed the block, and that key ships with the game, so the SHA-256 in the signed index is the
  only thing that ties the block to the publisher (a test seals a different block with the right key and expects `Tampered`).
- **Limits.** The key lives in the game, so this stops casual extraction and editing of files, not a determined person with the
  binary (the note at the top of `core/crypto.h`); the signature proves the files are the publisher's.
  The block check and the use of the block are two reads when the pack is mapped (the default on 64-bit desktops): the SHA-256
  is computed over the mapping, and the block is then decoded, copied or handed out as a `view` from the same mapping, so a
  process that can write to the pack file while the game runs could change the bytes in between (time of check to time of
  use). Nothing of FactorIA writes into a pack (it is replaced by rename), so the window needs another writer of that file;
  a game that runs from a folder others can write opens with `PackOpenOptions::map = false` (or `FA_PACK_MAP=0`), and every
  block is then hashed and used from one private copy. It is documented, not closed, on the default path: closing it would
  copy every block that is read.

## Watching files (`core/file_watch.h`)

`FileWatcher` tells that files changed without its caller looking at them: FSEvents (macOS), inotify (Linux),
ReadDirectoryChangesW (Windows) on a thread of its own, and a poll on that same thread where there is none (web, mobile,
a network drive, the inotify watch limit, any failure). The poll says why once in the log, walks the tree again after at
least 200 times what the last walk took (0.25 s to 2 minutes: 0.5 % of one CPU), and asks for the notifications again
after 5 s, then twice as long after each refusal (5 minutes at most), so a
root deleted and made again is watched again. Closing stops a walk at the next folder. The caller takes the changes (`take()`: one per path, sorted) and
`WatchOptions::wake` is called once per batch: a batch ends after 0.1 s of quiet, at the latest after 1 s.

- A notification only says where to look: the watcher compares what it finds with what it knew (`fs::host_modified_time`),
  so a save by rename, a queue or buffer overflow and a folder moved in all end in the same list of changes. An overflow
  scans the whole tree again.
- The paths of a batch are joined before they are looked at, so a folder named by every notice is listed once. A rename
  of a name's case alone (`Foo.js` to `foo.js`) tells both.
- Folders under the root whose name starts with a dot and those of `skipTop` are not looked at. A link to a folder at the
  first level is entered, and such a tree is polled; one further down is not entered. Single files outside the tree
  (`files`) and files that are links are polled.
- The Windows handle shares deletes and renames, so watching a folder does not stop anyone from removing it.
- The engine opens one when hot reload is on and it has a window (`EngineConfig::fileWatcher`); a headless engine keeps
  the look inside a frame, which tests and commands that step frames expect, and a game without hot reload opens none.
  `Engine::files_revision()` counts the batches, for a panel that shows files.

## Public-key signatures: certificates, ECDSA, RSA and JWS (`core/pubkey.h`, M150)

The pack signature above is Ed25519 and uses a key the engine itself makes. The signatures other parties make (the App Store's
signed transactions, Google Play's purchase data and the service-account token a game server sends to Google) use ECDSA and
RSA inside X.509 certificates and JWS tokens, so `fa/core/pubkey.h` reads and checks them. It is our own code with no library
behind it (`src/pubkey_*.cpp`; the arithmetic is `fa/core/detail/bignum.h`, `src/bignum.cpp`), in two halves with different
promises.

- **The engine only verifies.** Everything a game checks is public (certificates, public keys, signatures, messages), so the
  checks take variable time. What they must never do is crash, loop for long or read out of bounds on bytes an attacker chose;
  the fuzz targets `der_x509` and `jws` (`tools/fuzz/`) run exactly that. SHA-1 (`sha1`) and SHA-384 (`sha384`) joined SHA-256
  and SHA-512 in `core/crypto.h` for it (`Sha1::finish()` of `core/hash.h` returns the digest as an array).
- **CBOR for App Attest** (`fa/core/cbor.h`, `src/cbor.cpp`): Apple's attestation object is CBOR, so `cbor_decode` reads an RFC 8949
  item from untrusted bytes into a `CborValue` tree (typed accessors that return a `Result`, map lookup by text or integer
  key). It refuses what a validator should never meet: indefinite lengths, `undefined`, a repeated map key, text that is not
  UTF-8, bytes after the item. Its `CborLimits` (input bytes, nesting depth 16, 100000 items, string bytes) are counts checked
  before anything is allocated; they sit next to the DER caps, not in the asset `ImportLimits` table (a project setting
  must not loosen what a server accepts). The fuzz target is `cbor`.
- **Signing is a tool's job.** `fa/tooling/rsa_sign.h` (`rsa_sign_pkcs1_sha256`, `jwt_sign_rs256`, the PEM and DER readers of an
  RSA private key) is in `fa_tooling`, so a game's binary never links a secret-key routine. It uses the constant-time half of
  the bignum (the same memory accesses for every secret value, a masked final subtraction in each Montgomery product, scratch
  buffers wiped after use), the Chinese remainder theorem, a blinded message (its inverse mod n by a constant-time binary
  extended GCD) and it checks the signature with the public exponent before it returns it: a key whose numbers do not fit
  gives an Error and never a signature.
  `fa/tooling/ecdsa_sign.h` is its P-256 twin (`ecdsa_sign_p256_sha256`, `jwt_sign_es256`, the PKCS#8 and SEC1 readers): RFC 6979
  nonces, the complete addition formulas of Renes, Costello and Batina over the same constant-time Montgomery code with a masked
  choice per step, a blinded scalar, Fermat's inverse and the same check with the public key. Its first user is the validator's Apple
  checker (`validator_apple.cpp`, which pins Apple Root CA - G3 and signs the App Store Server API's token with it).
- **What is read, and how strictly.** DER is read as DER: shortest lengths, no indefinite length, no tag numbers of 31 or more,
  INTEGERs in their shortest form, BIT STRINGs with the unused bits zero. Caps, in `der_read` and its helpers: 1 MiB per
  document, 16 nested levels (the 17th is refused), 4096 children of one element, 100000 elements in all. An ECDSA signature in
  DER is exactly `SEQUENCE { INTEGER r, INTEGER s }` with r and s in [1, n-1]; a JWS carries it raw (`r || s`). The curves are
  P-256 and P-384 (the public point must be on the curve). An RSA key is 2048 to 4096 bits; an RSA signature is as long as the
  modulus and below it, and the verifier builds the whole expected PKCS#1 v1.5 block and compares it, so no padding variant
  (Bleichenbacher's cube-root forgery with e = 3 included) and no trailing bytes pass. SHA-1 RSA signatures verify only through
  `rsa_pkcs1_verify` (Google Play signs purchases with SHA1withRSA); certificates and JWS never accept SHA-1.
- **Chains.** `parse_certificate` takes X.509 v3 only (the inner and the outer algorithm identifier must be identical).
  `verify_chain(chain, pinnedRoot, now)` takes the time as a parameter (Unix seconds, no clock inside): every validity period
  must contain it, issuer and subject names are compared byte for byte, each issuer is a CA (`basicConstraints`) whose
  `keyUsage`, when present, has keyCertSign, `pathLenConstraint` counts, and it ends at ONE pinned root (compared by DER, or the
  signature checked with its key); the leaf must not be the pinned root itself (at least one certificate stands below it).
  At most 8 certificates. A critical extension fails the chain unless the code knows it: `basicConstraints` and `keyUsage` are
  checked, while subject and authority key identifiers, extended key usage, subject alternative name and certificate policies are
  accepted and IGNORED (never processed: a caller that needs an EKU, a name or a policy reads `Certificate::extensions`). A
  caller that reads a critical extension of its own names it per position of the chain (`handledCriticalOids[i]` excuses
  `chain[i]` only; never the pinned root). It does not check revocation, names or policies (App Store receipts: Apple's marker
  extensions on the leaf and the intermediate, named at position 0 and 1 by `validator_apple.cpp`).
- **JWS.** `jws_parse` never verifies; `jws_verify` takes the algorithm from the KEY (an ES256 token needs a P-256 key), never
  from the token, and `none`, HMAC names and `crit` are refused. `jws_verify_x5c` checks the token's own `x5c` chain against a
  pinned root and then the signature with the leaf's key.
- **Tests.** `engine/core/tests/test_pubkey.cpp` with the known answers of `pubkey_vectors.h`: signatures made with openssl
  (ECDSA P-256 and P-384 over SHA-256 and SHA-384, RSA 2048, 3072 and 4096), edge cases whose every vector was accepted by
  openssl before it was written down (digests of zero and all-ones, nonces 1, 2, n-1, n-2, padding variants, an e = 3 key
  with a forged signature), test PKIs with the awkward certificates (SHA-1, v1, expired, a critical unknown extension, a
  wrong keyUsage), Apple Root CA - G3 with its WWDR G6 intermediate, and two real RSA roots. `tools/common/tests/rsa_sign_test.cpp`
  signs with the same keys and compares with openssl's bytes (PKCS#1 v1.5 is deterministic).

## Block codecs: LZ4, Zstandard and GDeflate (`core/compress.h`)
`fa::compress` / `fa::decompress` / `fa::decompress_into` (`Codec::Store`, `Lz4`, `Zstd`, `GDeflate`) are the engine's own
implementations of public formats (GDeflate has its own section below), with no outside library: the LZ4 **block** format (no frame; levels 1 to 12) and
the Zstandard frame format of RFC 8878 (levels 1 to 19). They are for the game pack (M70.4); `zlib_compress` stays for
`storage` and the PNG and PSD code. Their files are private (`engine/core/src/`): `lz4_codec.cpp`, `zstd_decode.cpp`
(every frame the reference tool writes except dictionaries: any window up to 128 MiB, Huffman with 1 or 4 streams and
treeless literals, predefined, RLE, compressed and repeated FSE tables, skippable and concatenated frames, the XXH64
checksum), `zstd_encode.cpp` (frames with the content size, Huffman literals, FSE sequences, raw and RLE fallbacks; levels
1-2 use one hash table, 3-19 hash chains with repeat offsets and lazy matching whose search depth grows with the level),
`xxh64.cpp`. Both formats are byte-compatible with the reference tools in both directions: `zstd -d` and `lz4 -d` read what
the engine writes (an LZ4 block wrapped in a frame), and the engine reads what they write (committed fixtures in
`engine/core/tests/data/codecs/`, README there). Rules the code follows: the output of `compress` is a pure function of
input and level (integer decisions only, explicit little-endian, no dependence on the width of `size_t`, so a pack built on
Windows equals one built on macOS); a decoder never trusts its input (every read and write is bounds-checked, memory is
the caller's `expectedSize` plus one 128 KiB literal buffer, `decompress` refuses a size no block of that length could hold
before it allocates, a window over 128 MiB or a dictionary is an error that says so); nothing is global, so every call is
thread-safe. The tests round-trip many inputs at many levels, decode the reference fixtures, cut and flip bits of valid
blocks and feed garbage (also run under ASan and UBSan while writing them).

### GDeflate (`gdeflate_codec.cpp`, M77)
`Codec::GDeflate` (3 in the pack index) is the stream DirectStorage 1.1 decompresses on the GPU, written for the engine from
the published description of the format (no code of the reference implementation, no dependency). The reader reads it on the
CPU like any codec; on 64-bit Windows the pack reader hands its blocks to DirectStorage as they are ("DirectStorage" below).
Levels 1 to 12 (0 = 6; a hash-chain match finder with lazy matching from level 4, deeper chains per level), all read by the
same decoder.

What is implemented (`fa::compress` makes one stream per block; the pack's block is up to 256 KiB, so four tiles):

- **Stream header, 8 bytes, little-endian:** `u8 id = 4`, `u8 magic = 0xFB` (id ^ 0xFF), `u16 numTiles`, then a `u32` with bits
  0-1 `tileSizeIdx = 1` (64 KiB tiles, the only size), bits 2-19 `lastTileSize` (the bytes of the last tile; 0 = a full 65536)
  and bits 20-31 reserved, 0. An empty input is the header with 0 tiles.
- **Tile table:** `u32[numTiles]` after the header. Entry 0 is the compressed size of the LAST tile; entry `i >= 1` is the byte
  offset of tile `i` in the tile data that follows the table (tile 0 starts at offset 0 and ends where tile 1 starts). Tile data
  is a multiple of 4 bytes, tiles back to back with no padding.
- **A tile** holds up to 65536 input bytes as an ordinary Deflate64 bitstream (RFC 1951 with the two Deflate64 changes: length
  symbol 285 is length `3 + 16 extra bits`, distance codes 30 and 31 give distances up to 65536) dealt to 32 lanes. Lane `n`
  starts with the `n`-th 32-bit word of the tile; whenever a lane has fewer than 32 unread bits it takes the next 32-bit word of
  the tile, so the words after the first 128 bytes are in the order the lanes ran dry. The symbols of a block go to the lanes
  round-robin from lane 0. A match's length symbol and its extra bits go to its lane and its distance symbol and extra bits to
  the SAME lane one round later (that lane skips a turn); after the end-of-block symbol there is one more round for the pending
  distances (lanes after the end-of-block lane, then those before it). A block header (3 bits, and for a dynamic block 5+5+4
  bits) goes to lane 0; the 3-bit precode lengths one per lane from lane 0 and then the code-length symbols round-robin from
  lane 0; a stored block is its 3-bit header and a 16-bit length in lane 0 (no complement, no alignment, at most 65535 bytes)
  followed by one byte per lane round-robin from lane 0. The next block starts on lane 0 again. A tile is at least 128 bytes.
- **The encoder** writes, per tile, one dynamic-Huffman block (matches never leave their tile), or stored blocks when that is
  not smaller. Its output is a pure function of the input and the level (integer decisions, no wall-clock, no randomness, not
  dependent on `size_t` width), so the same pack bytes come out on every platform.
- **The decoder** also reads static blocks and several blocks per tile (what the reference compressor can write). It checks
  everything it can: the header fields, the table (offsets in order and inside the data), every code (oversubscribed or
  incomplete codes, a missing end-of-block symbol, symbols 286/287 and distance codes past 31), every distance against the
  tile start, every match and literal against the tile's output size, and every lane word against the tile's end. A fault is
  an error `gdeflate block is damaged: tile N: <what> (at byte B)` with `B` the offset in the block (the pack adds the file
  and block). The decoder allocates its tables (~10 KiB) per call and nothing proportional to the output.
- **Pack:** codec 3 needs no format version: a pack that holds gdeflate files is a version-2 pack, and an older FactorIA
  reports `codec 3 ... which this FactorIA does not know`. The writer picks it per file with `export.pack.codecs`, for all the
  files it would compress with `export.pack.codec = "gdeflate"` (docs/exporting/EXPORTING_DESKTOP.md), or, with `"auto"`, for a
  Windows export with `export.pack.directStorage` on (default off; the reader that uses it is "DirectStorage" below).

Tests (`engine/core/tests/test_gdeflate.cpp`): round trips of 0, 1, 64 KiB +/- 1, 256 KiB and more bytes of text, noise,
zeros and structured data at several levels; the header and the table; the decoder against two tiles written by hand
(stored, static with a match in the next round); every cut and bit flip of a small stream; error text with tile and byte;
the pak (mapped, read, through `fs::mount_pack`); determinism; and a bench case that prints MB/s against lz4 and zstd.
**Test vectors for the reference decoder:** the case "test vectors" pins the FNV-1a hash of eight inputs and of the streams
this encoder writes for them, and with `FA_GDEFLATE_VECTORS_DIR=<dir>` writes `<name>.raw` and `<name>.gdef` for each. A
step of the Windows CI job runs the `.gdef` files through DirectStorage's own decompressor (its CPU
`IDStorageCompressionCodec`, from the DLLs `factoria setup directstorage` installs) and compares with the `.raw`; the reverse
(its compressor, our decoder) compresses each `.raw` with the same codec and reads the stream with `fa::decompress` (the case
"test vectors decoded by DirectStorage's codec", Windows x64 only). Bit-compatibility with the GPU decoder itself is checked
once reads go to GPU destinations (P11b2).

### DirectStorage (`engine/core/src/direct_storage/`, M77)
On 64-bit Windows, `PackReader` reads the blocks of a gdeflate file through Microsoft's DirectStorage runtime when its two
DLLs are there; nothing changes for the callers (`fs::read_file`, `IoQueue`, `read_range` and the streaming readers all end
in `decode_range`). The D3D12 backend also has DirectStorage write pack ranges straight into its buffers and textures
("GPU destinations" below). Everything else, and every other platform, uses the CPU path.

The folder holds the plan (`pack_direct_plan.cpp`, pure, built everywhere), the engine's declarations of the API
(`dstorage_api_win32.h`), the runtime (`pack_direct_storage_win32.cpp`) and the header they share
(`pack_direct_storage.h`). `fa_render` has this one private folder of `fa_core` on its include path, so the D3D12 backend
reuses the plan and the declarations; core never includes render.

- **The runtime.** `dstoragecore.dll` and `dstorage.dll` (1.1 or newer, the 1.3.0 NuGet package `factoria setup
  directstorage` installs) are loaded at run time with `LoadLibraryExW(LOAD_LIBRARY_SEARCH_DLL_LOAD_DIR |
  LOAD_LIBRARY_SEARCH_DEFAULT_DIRS)` from `FA_DIRECTSTORAGE_DIR` (a relative one is made absolute first) or, by default,
  the executable's folder (a Windows release export with `export.pack.directStorage` copies them there); a failed load
  reports its `GetLastError`. `FA_DIRECTSTORAGE=0` turns the reader off. The engine declares the few COM interfaces it
  calls itself (`IDStorageFactory`, `IDStorageFile`, `IDStorageQueue1`, `IDStorageStatusArray`,
  `IDStorageCompressionCodec`, with their IIDs and the layout of `DSTORAGE_REQUEST` and its destinations), so no SDK header
  is needed to build it and no DLL is needed to run it. The DLLs, the factory and the codec (which needs the DLLs only)
  are separate stages; COM objects are held by an RAII reference, so an error path releases what it made. One
  process-wide queue (memory destinations, file source, capacity 256) serves every pack; it is created on the first
  gdeflate read and never released.
- **A read.** `pack_direct_plan.cpp` turns a range into one request per block: whole blocks decompress straight into the
  caller's buffer, the partial first and last blocks into two scratch buffers and are copied from there. The requests go in
  batches of at most 253 requests (a submission of n requests takes n + 2 queue entries with its status and event, and a
  queue of capacity C holds C - 1) and 32 MiB of output. Each batch takes one of 32 slots (its status-array entry and its
  own auto-reset event, with a cancellation tag of its own); no lock is held while the reading thread waits. The wait is
  a loop of 1 s waits for the batch's event, which DirectStorage sets after the batch's requests and status entry are
  done: the event, not the status entry, ends the wait, since the entry can still say "complete" from the slot's previous
  batch until DirectStorage reaches the new one, and only this batch waits for that event (it consumes it before the slot
  is free again). When a second goes by without the event while the entry says complete, the batch checks progress with
  a probe instead of trusting the entry: one more event enqueued after it (a second one per slot), which DirectStorage sets
  only once everything before it, the batch included, is done. A probe that comes ends the wait as the event would (the
  slot then takes a new event, in case its own comes late), so a lost event costs a second and the probe's wait, not a
  cancellation and an abort; a slot whose last batch ended before its probe came is free again only once the probe came
  (`direct_wait_step`, `direct_read_result`). An event or probe that comes while the entry is still not complete is an
  error, and the pack is read on the CPU from then on. The wait logs a warning after 30 s, cancels the batch's requests
  after 10 minutes and redoes the read on the CPU; if DirectStorage does not confirm a cancellation (neither its event
  nor a probe comes within 10 more minutes) the process stops (`FA_ERROR`, then abort) rather than let it write into
  freed memory. A raw block is a plain read whose
  xxh32 is checked as on the CPU path; a compressed block is decompressed by DirectStorage from its stored bytes, which never
  reach the engine, so its checksum is not checked on this path (a damaged stream is a failed request) unless
  `FA_DIRECTSTORAGE_VERIFY=1`, which also reads the stored bytes and checks them (a debugging aid: it reads every block
  twice). `PackReader::counters().directBlocks` counts the blocks read this way.
- **Share mode.** DirectStorage opens `game.pak` itself (`IDStorageFactory::OpenFile` takes only a path: the share mode is
  DirectStorage's, a read handle, not the engine's) and the engine keeps that file while the pack lives (for GPU
  destinations the device closes its handle once the pack is gone, at the next `commit()`, `poll_pack_read` or read, or
  with the device). Treat a running game's `game.pak` as locked, as when it is mapped: replacing or deleting it fails until
  the game is closed, and so does replacing the DLLs a running game has loaded (the desktop export's copy-failure hint says
  so).
- **Where it decompresses.** With memory destinations DirectStorage decompresses GDeflate on its own CPU worker threads, not
  on the GPU; what it gives is fewer copies and a queue that batches the file reads. GPU destinations decompress on the GPU.
- **GPU destinations (D3D12 backend, `d3d12_pack_reads_win32.cpp`, P11b2).** `D3d12Device::read_pack_to_buffer(PackSource,
  Buffer, dstOffset)` and `read_pack_to_image(PackSource, Image, PackImageRegion)` return a ticket polled like the
  asynchronous reads (`poll_pack_read`, `release_pack_read`; 64 slots). `PackReader::range_layout` tells the backend where
  the range's blocks lie (pack file, codec, offsets, stored sizes); the device opens its own `IDStorageFile` for the pack and
  makes its own queue (capacity 2048, `DSTORAGE_QUEUE_DESC::Device` set to the D3D12 device, so DirectStorage decompresses
  GDeflate on the GPU where the GPU and driver can, else on its CPU path), a status array and a fence. A buffer read sends
  each whole block as a `DSTORAGE_REQUEST_DESTINATION_BUFFER` request; the partial first and last blocks are decoded on the
  CPU (`read_range`) and uploaded first. An image read sends one `DSTORAGE_REQUEST_DESTINATION_TEXTURE_REGION` per block:
  the range holds the region as D3D12's copyable footprint (rows of texels, or of 4x4 blocks, 256-byte aligned apart, the
  last row unpadded), and it goes to DirectStorage only when every block decodes to whole rows (the range starts and ends on
  block boundaries, and the region fits one block or its rows' bytes are a multiple of 256). A compressed format's boxes
  are whole 4x4 blocks of the mip's physical size, as D3D12 copies them (a 2x2 BC1 mip is the box 0..4 x 0..4,
  `direct_texture_box`). DirectStorage writes resources in the COMMON state: a read first runs an
  internal list that moves the texture's subresource to COMMON (buffers are COMMON between lists already) and records it in
  the state tracking; once that list finished on the GPU the requests, a status entry and a fence signal go to the queue;
  once the status is complete and the fence reached its value, the D3D12 queue waits for that fence, so the lists
  submitted afterwards see the bytes. Until then the read owns the whole buffer, or only the image's subresource (its
  other mips and layers stay usable through views that leave it out). `commit()` and `poll_pack_read` move reads along;
  the destructor waits for (and, after 30 s, cancels once) the reads DirectStorage still holds before the queue, the files
  and the resources go. A lost device (its fences read UINT64_MAX) ends every read in flight with an error that names
  the removal reason, so neither a poll nor the destructor waits for it; its requests are cancelled, and since
  DirectStorage may still hold them, the device closes no pack file from then on until its queue is closed (the
  destructor closes the queue before the files). A partial block that finds no upload memory ends the read with an
  error in its result and in `errors()` that names the bytes not written and how to avoid it (free GPU memory, a bigger
  `D3d12Options::uploadRingBytes`, or a range on block boundaries, which has no partial block); the whole blocks still go
  to DirectStorage. More than 2045 blocks in one read that DirectStorage takes (whole blocks of a buffer read, every
  block of an image read) is an error that says to split it, checked once the read's path is known: a read that takes
  the CPU fallback reads any size. **Fallback:** a pack opened from memory, another codec, a
  32-bit build, no DLLs, a queue that cannot be made, a texture region whose rows do not fill whole blocks, or a request
  that fails: the range is decoded on the CPU and uploaded on an internal list, with one log warning per reason (a failed
  request also turns DirectStorage off for that device). `PackReadResult::direct` says which path wrote the bytes;
  `D3d12Counters` counts both, the blocks DirectStorage read and the pack files it opened and closed.
- **Fallback.** Every failure of the memory path falls back to the CPU path: DLLs that are missing or too old, a queue or
  file that cannot be created, a failed or cancelled request or a raw block whose checksum is wrong. The first gdeflate read
  of a pack logs once (`fs`, info) whether DirectStorage is used and, if not, why; a request that fails logs one warning,
  turns DirectStorage off for that pack and the same read is redone on the CPU, whose checksums name the damaged block.
- **Tests.** `engine/core/tests/test_pack_direct_storage.cpp`: the plan, the batches, the queue's room, the buffer split,
  the texture footprint, `range_layout`/`check_stored`, the steps of a batch's wait (probe, warning, cancellation, abort)
  and how it ends (an event before the status is an error) on every platform, and on Windows x64 a gdeflate pack with raw
  blocks inside, read whole and by ranges, mapped and not, through DirectStorage. `engine/render/tests/
  d3d12_pack_reads_tests.cpp` (ctest `render_d3d12_pack_reads`): on WARP with the debug layer, a gdeflate range into a
  buffer (whole and partial blocks), a 64x2048 RGBA8 region into a texture, the 2x2 and 1x1 mips of an 8x8 BC1 texture
  (one whole block each, the box larger than the mip), the pack file closed once the pack is gone (a MESSAGE says when
  the device never opened it, so that part was not covered), the CPU fallback (a pack in memory, an lz4 file, a padded
  region) and the teaching errors. Without the DLLs the DirectStorage cases check the fallback's bytes and say so;
  `FA_DIRECTSTORAGE_REQUIRE=1` makes them fail instead, which the Windows CI job sets in its DirectStorage step (it
  installs the DLLs with `factoria setup directstorage`, cached under the pinned version and SHA-256, and runs these cases
  and the GDeflate vectors). Even with `FA_DIRECTSTORAGE_REQUIRE=1`, a runtime that loaded but refuses the WARP device
  (its D3D12 queue, the file or a request) is only a MESSAGE, since WARP is not a GPU DirectStorage has to serve: the
  cases check the CPU fallback's bytes, and the CI step turns that MESSAGE into a `::warning` on the run, so a green run
  that did not exercise DirectStorage's GPU destinations says so.

## Libraries on Windows

Where Windows looks for the libraries (DLLs) a process loads, so that a DLL of a known name dropped where Windows looks
first (the current folder, a folder on PATH, next to the executable) is not loaded in place of the real one
(`fa/core/dll_search.h`, `engine/core/src/dll_search.cpp`).

- **The whole process.** `factoria` (and so the editor, `mcp`, `dap` and every command, which run in it),
  `FactorIA-Editor.exe` and the player call `fa::restrict_dll_search` first thing in `main` (the launcher makes the same
  two calls itself, as it links nothing of the engine). `SetDefaultDllDirectories(LOAD_LIBRARY_SEARCH_DEFAULT_DIRS)` makes
  every load without search flags (a plain `LoadLibrary`: sokol's `opengl32.dll` and `d3dcompiler_47.dll`, the loads of
  a vendor SDK) and the libraries such a library imports search the executable's folder, the folders added with
  `AddDllDirectory` (the vendor SDKs' folders, [UPSCALING_VENDORS.md](../UPSCALING_VENDORS.md)) and System32, and no
  longer the current folder, the Windows folder or PATH. `SetDllDirectoryW(L"")` also takes the current folder out of
  the classic order, for a load with `LOAD_WITH_ALTERED_SEARCH_PATH` by a library the process uses (nothing of the
  engine loads that way), which Windows documents apart from the default set and may still search that way; the
  programs the process starts inherit that. A refusal (not expected on Windows 10 and later, which the engine needs: the
  calls are made on every such system) is one warning on stderr and the run goes on. The calls cannot be undone, so the
  test runners do not make them, except fa_test_core's case that checks them (`test_dll_search_win32.cpp`), after which the rest of that runner runs restricted.
- **Libraries of Windows the engine names** come from System32 only: `fa::load_system_library`
  (`LOAD_LIBRARY_SEARCH_SYSTEM32`, a bare name only) opens `d3dcompiler_47.dll` for the D3D11 shader cache and the D3D12
  backend, and the same flag is used in place for `vulkan-1.dll`, `xinput1_4.dll` / `xinput9_1_0.dll` and `hid.dll`.
- **Libraries a game or the user brings** are loaded by their full path with `LOAD_LIBRARY_SEARCH_DLL_LOAD_DIR |
  LOAD_LIBRARY_SEARCH_DEFAULT_DIRS`, so their own imports are found next to them first: native plugins (a relative path
  is made absolute first), DirectStorage, the vendor SDKs and an absolute Vulkan `loaderPath`. A plugin that loads
  another library later by a bare name finds it in the executable's folder (where an export copies the plugin's
  `windows/` folder) or System32, not next to the plugin's build in the project: it passes a full path for that. To make
  the common case work, the engine adds the plugin's own folder with `AddDllDirectory` once the plugin has loaded (once
  per folder, as for the vendor SDKs; the cookie is never given back because a plugin is never unloaded), so a bare-name
  `LoadLibrary("sdk.dll")` finds the SDK next to the plugin. The Steam plugin's own loader (`steam_loader.cpp`) and the
  D3D12 ray-tracing test's WARP load by full path with the same two flags (the Steam plugin's bare-name fallback uses
  `LOAD_LIBRARY_SEARCH_DEFAULT_DIRS`); nothing loads with `LOAD_WITH_ALTERED_SEARCH_PATH` any more.
- **What runs before `main`.** The DLLs in the executable's import table are found by the Windows loader before any code
  of the program runs, so the calls above do not cover them; nothing is delay-loaded. Those on the system's KnownDLLs
  list (kernel32, user32, gdi32, advapi32, ole32, shell32, imm32, ws2_32) always come from System32; the others the
  engine links (`d3d11`, `dxgi`, `d3d12`, `dbghelp`, `winhttp`, `bcrypt`, `iphlpapi`) would be searched in the executable's
  folder first, where a game unpacked into a Downloads folder shares the folder with whatever else was downloaded. So an
  MSVC build links `factoria.exe`, the player and `FactorIA-Editor.exe` with `/DEPENDENTLOADFLAG:0x800`
  (`LOAD_LIBRARY_SEARCH_SYSTEM32`, `fa_system32_only_imports` in `cmake/FactoriaHelpers.cmake`): their imports come from
  System32 only. Microsoft documents the switch for the static imports of the image, not for every `LoadLibrary` call,
  so the plain `LoadLibrary` calls of the executable are not counted on: `fa::restrict_dll_search` covers those. That is
  safe because the executables import nothing but Windows' own libraries: whatever a game ships next to itself
  (plugins, vendor SDKs, DirectStorage, WARP, the Agility SDK's `D3D12Core.dll`) is opened at run time by its full path,
  never imported. A MinGW build (CI's
  cross-build) cannot do this: GNU ld has no equivalent of the switch, so there a DLL named like one of those imports next
  to the executable is still loaded. An MSVC build links the C++ runtime statically, so there is no runtime DLL to plant.

## The player slot

`engine/core/include/fa/core/player_slot.h`, `engine/core/src/player_slot.cpp`; the patcher is `tools/common/include/fa/tooling/player_slot_patch.h`.

A release export has to put up to three values into the player it ships: the pack key (32 bytes, decrypts `game.pak`), the Ed25519
public key that signs the game's packs and the project's storage secret (the one of `factoria.json`, 0.44 on). They go into a fixed 256-byte block of the player's own data, the **slot**, found in the
bytes of the executable by a 16-byte marker (layout, version and flags: the table at the top of `player_slot.h`). The patcher works
on bytes, so one function serves a Windows `.exe`, a Mach-O, an ELF, the `libfactoria_player.so` of an APK and a `.wasm`.

- **One copy of the marker.** The slot is `extern "C"` data, initialised by a `consteval` function, so the marker literal exists once
  in any binary. The code that recognises the slot reads the version and flags, never the marker; the patcher (a developer tool that
  links the slot too) copies the marker from its own slot (`player_slot_marker()`). `fa_player_slot_data` is `used` and `retain`,
  has an MSVC `/include`, every read goes through `volatile`, and the player's entry points call `player_slot_fields()` once, so
  neither the compiler (LTO included), nor `--gc-sections` / `/OPT:REF` / `-dead_strip` drops it. The patcher refuses a file with 0 or
  2 or more markers, with an error that names the file and says what to do.
- **Fields (version 1).** Marker 0..15, version 16 (stays 1), flags 20 (bit 0 pack key, bit 1 public key, bit 2 storage secret),
  mask 24..55, masked pack key 56..87, public key 88..119 and the **storage secret at 120**: one length byte (1 to 128), then the
  secret bytes XOR a keystream (block i = SHA-256("factoria.slot.storage-secret" || mask || i)), then filler up to 248; the bytes
  249..255 stay reserved. A field added inside the reserved bytes is announced by its flag bit and does not change the version: a
  reader that knows only the first fields reads such a slot correctly. The export puts the secret there, and takes it out of the
  pack's `factoria.json`, only for a release export with `encrypt` or `sign` protection and a secret that exists (over 128 bytes
  is an export error); the player takes the secret from the slot first (`Engine::storage_key_material`). The mask is obfuscation
  like the pack key's: a debugger still reads the secret.
- **No zero byte in an unpatched slot** (filler `0xA5`, version and flags one byte each): a Web build's `wasm-opt` memory packing
  may split a data segment at long runs of zeros, and the patcher needs the slot in one piece. (No Emscripten toolchain was
  available when this was written: that a `.wasm` stores the slot raw is not yet checked on a real Web build.)
- **A universal macOS player has one slot per slice.** `factoria setup players` installs a fat Mach-O (x86_64 and arm64, `0xCAFEBABE`
  or `0xCAFEBABF`); the patcher finds exactly one marker inside each slice and none outside the slices, patches every slice (each
  with its own mask) and `read_player_slot` requires the slices to agree. Any other file must hold exactly one marker.
- **The mask is obfuscation.** The pack key is stored XOR a random mask that changes on every patch: `strings` and a grep for
  random-looking bytes do not find it, a debugger does. Protecting the files of a game against being copied out of its pack at a
  glance is what it is for.
- **Order.** Patching changes the file and so breaks a code signature: patch first, sign afterwards. On macOS arm64 a patched file
  that was signed does not start until it is signed again (`codesign --force -s -`), which the test of the patcher does.
- **Writing.** `patch_player_slot(path, values)` writes through `fs::write_bytes` (a temporary file in the same folder, the mode of
  the old file copied, `fs::replace_file`), so the executable bit survives and a reader never sees a half-written player. A file
  with the read-only attribute on Windows is made writable for the swap and put back. The 7 reserved bytes (249..255) are left as found; a patch without a secret clears the secret's field and flag.
- **iOS: the build patches it, after the link.** Xcode links the player after the export, so `export_ios` cannot call
  `patch_player_slot`. It writes `player_slot.bin` (the first 120 bytes of a slot patched by `patch_player_slot_bytes`, or the first 249 with the storage secret:
  `ios_player_slot_blob`, `export_protect_ios.cpp`) next to `game.pak`, and a POST_BUILD step of the player target
  (`platforms/ios/game_pack.cmake`: a Run Script phase after the link, before CodeSign) runs `cmake -P
  platforms/common/patch_player_slot.cmake`, which finds the marker in the executable and in `<exe>.debug.dylib` (Xcode 16 debug
  builds), checks the version byte and writes the flags and the mask..public-key bytes (and the secret's field, when the blob has 249 bytes: 240 or 498 hex digits) in place with `dd`. The Xcode project holds
  the paths of the two files only.
- **Tests.** `tools/common/tests/player_slot_patch_test.cpp` patches bytes made by the test, then a COPY OF A REAL linked program
  (`fa_player_slot_probe`, `tools/common/test_tools/`, which prints what its own slot says) and runs it; it also reads the slot of
  the real player. They run in Debug and Release builds.

The keys come from the project key store (`tools/common/include/fa/tooling/project_keys.h`, the command `project.keys`): per
project, outside the project, in `~/.factoria/keys/projects/<name>/` (docs/exporting/EXPORTING_SETUP.md, "Release keys").
`ensure_project_keys` makes the missing ones under a lock; the environment (`FACTORIA_PACK_KEY`, `FACTORIA_PACK_SIGNING_SEED`) wins
over the files, key by key. The player only links the slot for now: nothing reads the pack key yet.
