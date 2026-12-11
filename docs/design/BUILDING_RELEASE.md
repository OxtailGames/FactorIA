# Building FactorIA: releasing, signing and size budgets

Part of [Building FactorIA](BUILDING.md) (the entry page lists every page).

## Headless and GPU notes

FactorIA renders into an offscreen target, so the tests can run without a window.

- **Linux.** Headless rendering uses EGL with Mesa's software renderer
  (llvmpipe). Install `libgl1-mesa-dri` (the bootstrap script does). Windowed
  code needs an X display, so run the tests under a virtual one:
  `xvfb-run -a -s "-screen 0 1280x720x24" ctest --preset linux-debug`.
- **Windows.** Headless rendering uses Direct3D 11. If the machine has no
  hardware adapter, it falls back to WARP, the software rasterizer. Nothing to install. The editor autotests
  (`editor_autotest_1` to `_4`, `editor_autotest_welcome`) open a real editor window and read its swap chain back, so they
  need the logged-in desktop session (hosted runners have one). The hosted Windows runner's desktop is 1024x768, which
  shrinks the autotest's 1600x900 window and pushes widgets it clicks off screen, so CI raises it to 1920x1080 first.
- **macOS.** Headless rendering uses Metal. The whole suite runs, GPU tests included, here and in CI. The editor
  autotests (`editor_autotest_1` to `_4`, `editor_autotest_welcome`) open a real editor window for a few seconds, so they
  need the logged-in desktop session (hosted runners have one). `ctest -j` runs them at the same time, each in its own
  window; while you work on one part of the editor, `FA_EDITOR_AUTOTEST_SECTIONS` runs only its sections (docs/EDITOR.md,
  "Run only some sections").
- **CI.** The workflow in `.github/workflows/ci.yml` runs the same presets on
  each platform. It uploads test output (`Testing` folders and `test-output/**/*.png`
  screenshots) when a job fails.
- **Release packages.** `.github/workflows/release.yml` builds the release presets on Windows, macOS and Linux and
  packages `factoria`, `factoria_player` and (Windows) `FactorIA-Editor.exe` as `FactorIA-<os>.zip` (`.tar.gz` on
  macOS and Linux), one `FactorIA/` folder inside. The Linux programs are built in the Steam Runtime sniper container
  (`scripts/build-sniper.sh`, "Linux release" in [BUILDING_SCRIPTS.md](BUILDING_SCRIPTS.md#linux-release-scriptsbuild-snipersh)) and run on glibc 2.31 and newer. The jobs `mobile-android` (NDK, `arm64-v8a` and `x86_64`) and
  `mobile-ios` (device, simulator `arm64;x86_64`) build the mobile runtime first; every package gets
  `FactorIA/mobile/android/jniLibs/<abi>/libfactoria_player.so` and the macOS one also `FactorIA/mobile/ios/<sdk>/*.a`,
  so `factoria export --platform android|ios` works from the download without engine source (docs/EXPORTING.md).
  Each package is smoke-tested from a temp folder outside the checkout (`version`, `new`, `test`, `export`); Linux also
  exports an Android game and builds its APK with Gradle (the NDK and CMake hidden from the SDK), macOS exports an iOS
  game and builds it for the simulator. A `v*` tag publishes a GitHub Release; "Run workflow" keeps the packages as
  artifacts. Bump `project(VERSION)` in `CMakeLists.txt` before tagging: the job fails when the tag and
  `factoria version` differ. The installer, the AppImage, the universal macOS package and code signing are in
  [Releasing](#releasing).
- **Updates.** The packages are configured with `-DFA_UPDATE_REPO=<owner/repo>`, so their editor offers each newer
  release (with its release notes, which you can edit on the release page) and installs it in place
  (`tools/editor/src/update.cpp`, docs/GETTING_STARTED.md "Updates"). It is empty by default: builds from source
  never update.

## Releasing

1. Bump `project(VERSION)` in `CMakeLists.txt` and add a `## <version>` section at the top of `CHANGELOG.md`, merge
   both, then tag that commit `v<version>` and push the tag. The section is the release notes: editors that update
   themselves show them, so write them for people who make games (what they can do now, what was fixed), not for
   engine developers (no pull request numbers, authors, CI or internal names). The section stays in `CHANGELOG.md`
   (the release workflow reads it there); the sections of the previous minor version move to `changelog/0.<minor>.md`
   (one file per minor version, patches inside) and the index line at the top of `CHANGELOG.md` links it.
2. `.github/workflows/release.yml` builds and smoke-tests the packages and publishes them as a GitHub Release with that
   section as its notes; without the section it fails before publishing.
   The same workflow runs, without publishing, on a pull request that changes it (or `scripts/release-sign.sh`) and on
   "Run workflow". A pull request run also signs and verifies its packages' checksums with a throwaway key (job
   `sign-check`, see "Signing the release checksums").

3. At every version bump run `python3 -I scripts/check-vendored.py` (see "Vendored libraries" below) and read its report
   before the tag.

A release holds these files (the header of `release.yml` says the same):

| File | What it is | How CI checks it |
|---|---|---|
| `FactorIA-windows-x64.zip` | Windows package; what the editor's updater downloads, also for a copy made by the installer | `version`, `docs read` and `docs.read` with no carriage return, `new`, `test`, `export` from a temp folder |
| `FactorIA-windows-x64-setup.exe` | Installer of the same files, built with Inno Setup from `platforms/windows/FactorIA.iss`: per user (no administrator prompt) into `%LOCALAPPDATA%\Programs\FactorIA`, Start menu entry, folder on the user PATH (once), uninstaller | Silent install, PATH entry read from the registry, `factoria version/new/test` from the installed copy, a second install (no second PATH entry), silent uninstall (PATH entry, shortcut, files and the updater's leftovers gone) |
| `FactorIA-macos-universal.tar.gz` | arm64 + x86_64 in one binary (`CMAKE_OSX_ARCHITECTURES="arm64;x86_64"`); what the editor's updater downloads | `lipo -archs` lists both; the Intel half runs through Rosetta when the runner has it |
| `FactorIA-macos-arm64.tar.gz` | The same file, only because editors up to 0.1.2 download this name. Remove the `publish` step that copies it once nobody runs them | none (a copy) |
| `FactorIA-linux-x64.tar.gz` | Linux package; what the editor's updater downloads. Built in the Steam Runtime sniper container: needs glibc 2.31 or newer | `build-sniper.sh all` (symbol versions, then `--version`, `new` and a headless frame inside the sniper runtime), then as the zip |
| `FactorIA-linux-x64.AppImage` | The same files in one file (`scripts/package-appimage.sh`, `platforms/linux/`): no arguments open the editor, arguments are the `factoria` command, a link named `factoria` is the CLI. No self-update. Like the tar.gz it uses the system's X11, OpenGL and ALSA and needs glibc 2.31 or newer (built in the sniper container) | `--appimage-extract-and-run` (the runner has no FUSE): `version`, `new`, `test`, `export`, the `factoria` link prints the help, and with no arguments the editor stays open under Xvfb |
| `<name>.zip` (one per example game, `block-push.zip`, ...) and `examples-manifest.json` | The example games of `examples/`, which the download does not carry, and the list that says what each is and what its zip's size and SHA-256 are. `project.create {example}` and the start window's Examples tab download them (see "Example games in the release") | the Linux leg of `package` packs them with its own `factoria` and checks every zip against the manifest |

Every package (and so the installer and the AppImage) carries sokol-shdc, the shader compiler of custom materials, next to
`factoria`. `scripts/bundle-sokol-shdc.sh` downloads it with the commit and SHA-256 that `fa/tooling/setup.h` pins for
`factoria setup shaders` (a file that does not match fails the release; a doctest keeps the lines the script reads in
shape): the pinned file itself on Windows and Linux, the pinned x86_64 and arm64 files joined with `lipo` into one universal
file on macOS (each half checked). The smoke tests check it is in the package and in the AppImage, that `factoria setup`
reports it `found next to factoria` with an empty `FACTORIA_HOME`, and compile a material with it; the licences of sokol-shdc
and what it links are in `THIRD_PARTY_NOTICES.txt`.

The names carry no version, so `releases/latest/download/<name>` is always the newest. The AppImage tool and its
runtime are pinned by version and SHA-256 in `scripts/package-appimage.sh`; to upgrade, change both together. Locally:
`scripts/package-appimage.sh <unpacked FactorIA folder> out.AppImage` on Linux; on Windows, with Inno Setup 6.3 or newer,
set `FA_INSTALLER_VERSION` and `FA_INSTALLER_SOURCE` and run `ISCC /O<dir> platforms\windows\FactorIA.iss` (the top of the
`.iss` file has the example).

### Example games in the release

The download carries no `examples/` folder (only a clone of the repository has it), so every release publishes each example
game as its own asset, plus one manifest. The pieces and where they live:

- `examples/examples.json` is the **source manifest**, kept in the repository (format `factoria.examples-source/1`): per
  example its `name` (the folder), `title`, `shows` (one line: what the example shows) and `readFirst` (docs to read
  first, as `docs/<NAME>.md` paths). A doctest (`examples_test.cpp`) fails when a folder of `examples/` has no entry, an
  entry has no folder, a doc does not exist or the entries are not sorted by name. **A new example game needs its entry
  here**, or the release job stops.
- `factoria call project.package_examples '{"examples":"examples","out":"dist/examples"}'` (`fa/tooling/examples.h`) writes
  `<name>.zip` per example and `examples-manifest.json`. A zip is the project without `.factoria/`, any other hidden
  folder, `node_modules/`, a top-level `build/`, `.DS_Store`, `Thumbs.db`, `desktop.ini`, `*.actual.png` and `*.fa-tmp`,
  and the secrets and local settings of a developer's folder (`.env`, `ai.local.json`, `*.key`, `*.keystore`, `*.jks`,
  `*.p12`, `*.pem`: a key must never ship in a public zip, whatever is in the folder that day); entries are sorted by name,
  deflated where that is smaller, with the DOS date 1980-01-01 and no extra fields, so the same files give the same zip and
  the same hash. A folder or file that cannot be read fails the command and names it; nothing is packed from half a folder.
- The Linux leg of the `package` job of `.github/workflows/release.yml` runs that command with the `factoria` it just
  packed (so it also runs on a pull request that changes the workflow, `examples/examples.json` or the packer, that is
  `examples.cpp`, `examples_download.cpp`, `examples_names.h` and `export_zip.cpp`: a change to the files of an example
  alone does not start it, since that would build every package for each example edit).
- The release job packs twice and compares the manifests, checks every zip against the manifest with `sha256sum`,
  `stat` and `unzip -t` (tools that share no code with the packer), validates the unpacked `block-push`, and uploads the
  files as the artifact `FactorIA-examples`; the `publish` job attaches them to the release with the packages.
- The doctest "every example of examples/ packs" of `examples_test.cpp` runs in the regular CI run instead of the release
  job: it packs `block-push` and `ember-descent` whole and, for every example, checks what the packer refuses without
  deflating (the list of files, the entry names, every file readable, the size and entry-count limits of the zip
  writer), so it stays cheap under a sanitizer and next to the `example_*` tests that write in `examples/`.
- The **release manifest** `examples-manifest.json` (format `factoria.examples/1`):

  ```json
  {
    "format": "factoria.examples/1",
    "engineVersion": "0.30.0",
    "examples": [
      {
        "name": "block-push",
        "title": "Block Push",
        "shows": "A Sokoban puzzle: ...",
        "readFirst": ["docs/GETTING_STARTED.md", "docs/SCRIPTING.md"],
        "file": "block-push.zip",
        "size": 123456,
        "sha256": "<64 lowercase hex digits of the zip>"
      }
    ]
  }
  ```

  A reader that finds another format number (`factoria.examples/2`) refuses the file and says to update FactorIA: change
  the number only when a field changes meaning or goes away; adding a field a reader may ignore does not need it.
- The assets of the release `v<version>` are at `https://github.com/OxtailGames/FactorIA/releases/download/v<version>/<file>`.
  `examples_asset_url(version, file)` and `examples_manifest_url(version)` build that and nothing else builds it: a client
  needs only the installed version. It refuses a file name with a folder, `..`, `?` or `#`, and every URL it returns passes
  `is_trusted_download_url`. `verify_example_bytes` and `verify_example_file` check a download's size and SHA-256 against
  its manifest entry before anything is unpacked.
- **Getting an example** (`project.examples`, `project.create {example, dir}`; `fa/tooling/examples.h`, the same functions
  the start window's Examples tab calls from a worker thread). `list_examples` downloads `examples-manifest.json` of the
  INSTALLED version and keeps a copy in `<factoria home>/cache/examples/<version>/` (the folder setup's downloads use:
  `$FACTORIA_HOME`, else `~/.factoria`). With the network down it returns that copy marked `stale`; with no network and no
  copy it is an Error that says what is missing, how to fix it and that the base download carries no examples.
  `create_example_project` checks the target (new or empty, anything else is an Error), looks the name up (a wrong one gets
  "did you mean"), takes the zip from the cache when its size and SHA-256 match or downloads it, verifies it BEFORE opening
  it, checks every entry name (`..`, absolute paths, drive letters, `:`, `\`, Windows device names, names that differ only
  in capitals (ASCII and Latin-1 letters are folded; other scripts' capitals and Unicode normalisation are not), a file that
  is also a folder, encrypted or linked entries, and size limits) before it writes any, unpacks into a hidden folder next to
  the target and renames that folder at the end, so a failure leaves nothing behind (no hidden folder, no parent folder the
  call made). An existing empty `dir` is never deleted: the entries of the project move into it one by one and are taken out
  again if one fails (the AI may pass `.` in an empty folder that is its working directory, which Windows cannot delete); what
  could not be taken out again (a file something holds open) is named in the error, which then does not say the folder was left
  empty. No move replaces: each is a rename that fails when the name is taken (Linux `renameat2` with `RENAME_NOREPLACE`, macOS
  `renamex_np` with `RENAME_EXCL`, Windows `MoveFileExW` without replace), so a file another process puts in the folder
  meanwhile stays and the call stops with "is not empty any more"; a file system without those (an old kernel, some network
  shares) gets a look at the name and a plain rename, with a window of microseconds. The rename lives in
  `examples_place_posix.cpp` and `examples_place_win32.cpp`; it asks the operating system itself, so the emulation of Windows'
  file rules on other systems (`fs::windows_rules`, which only knows files opened through `fs::ReadStream`) does not apply to
  it: a test that needs a sharing violation injects the rename (`RenameFn`). Across file systems (`EXDEV`, or
  `ERROR_NOT_SAME_DEVICE`, 17, on Windows) an entry is copied and the source deleted, and a copy that fails is taken away only
  when this call made it. The renames wait up to 500 tries about 10 ms apart (about five seconds) while Windows reports a
  sharing violation (a scanner looking at the new files), and `ctx.cancel` stops the call between files and during that wait: the error is then "Creating the project was cancelled", also when the one rename of a new folder was the call that waited. A zip that did not verify and unpack is never kept in the cache.
  `project.package_examples` applies the same name rules, so a release never holds a zip that no one can unpack. Tests inject a `SetupContext` (a fake downloader, a home
  folder, a version: `set_examples_context`), so nothing touches the network. `project.examples` needs the `network`
  capability, and so does `project.create` with `example` (the handler checks it): an MCP client has it, the read-only one
  does not.

### Code signing

Both are optional and each one is on only while its secrets exist (secrets of the environment `release`, Settings >
Environments > release, which only a `v*` tag run of the `package` job reaches; the repository keeps no copy, see
"Account and repository settings" below): without them the signing step prints a notice (`::notice`) and the packages
come out unsigned, as they do in every pull request and "Run workflow" run.
`scripts/sign-windows.sh` and `scripts/sign-macos.sh` do the work and can be read for the exact commands.

State on 2026-11-09 (`gh secret list`, and the logs of the v0.19.0 release run): the five Apple secrets below are set
(since 2026-10-16), so the macOS `factoria`, `factoria_player` and `sokol-shdc` are signed and notarized in every
release from 0.1.4 on; the two Windows secrets are NOT set, so the Windows executables, the zip and the installer are
unsigned and SmartScreen warns. Linux packages are not signed. The release log says which of the two happened.

**Windows** (signtool, SHA-256, timestamped with DigiCert's server; signs `factoria.exe`, `FactorIA-Editor.exe`,
`factoria_player.exe` before they go into the zip and the installer, then `FactorIA-windows-x64-setup.exe`; the
uninstaller inside the installer stays unsigned, and so does `sokol-shdc.exe`, which is not FactorIA's program and keeps
the pinned SHA-256 that docs/EXPORTING.md prints):

| Secret | Value |
|---|---|
| `WINDOWS_CERT_PFX_BASE64` | The code signing certificate with its private key as a `.pfx`, base64 encoded: `base64 -w0 cert.pfx`, or in PowerShell `[Convert]::ToBase64String([IO.File]::ReadAllBytes('cert.pfx'))` |
| `WINDOWS_CERT_PASSWORD` | The password of the `.pfx` |

**macOS** (hardened runtime, timestamped; signs `factoria`, `factoria_player` and the universal `sokol-shdc`, which
Gatekeeper would otherwise block when `factoria` starts it from a downloaded package; the executables go to Apple in a
temporary zip, because `notarytool` takes zip, pkg or dmg and not a bare executable):

| Secret | Value |
|---|---|
| `APPLE_CERT_P12_BASE64` | The **Developer ID Application** certificate with its private key, exported from Keychain Access as `.p12`, base64 encoded: `base64 -i cert.p12` |
| `APPLE_CERT_PASSWORD` | The password chosen when exporting the `.p12` |
| `APPLE_ID` | The Apple ID (email) of the developer account |
| `APPLE_TEAM_ID` | The 10-character Team ID (developer.apple.com > Membership details) |
| `APPLE_APP_PASSWORD` | An app-specific password (appleid.apple.com > Sign-In and Security), not the account password |

With the certificate but without the three Apple ID secrets the macOS step signs but does not notarize (and says so).
Bare executables cannot be stapled (only `.app`, `.pkg` and `.dmg` carry a ticket): Gatekeeper looks the notarization
up online the first time a downloaded executable runs, so the very first launch needs internet. Updates installed by
the editor are not quarantined and never show the prompt.

**What to buy**

- Windows: a code signing certificate from a certificate authority (OV or EV Authenticode), or Azure Trusted Signing
  (Microsoft's cloud signing service). Since June 2023 the certificate authorities issue new code signing certificates
  only with the key on a hardware token or in their cloud HSM, so a downloadable `.pfx` exists only for older
  certificates. For a new one, use the CA's cloud signing, or Azure Trusted Signing, and replace the call to
  `scripts/sign-windows.sh` in `release.yml` with the signing action of that service (the signed files and their order
  stay the same). Either way SmartScreen's warning disappears as the publisher builds reputation (sooner with an EV
  certificate or Trusted Signing).
- macOS: the Apple Developer Program (US$99 a year). It gives the Developer ID Application certificate and the
  notarization service.

**What changes for users**

- Windows: the publisher shows as the certificate's name, not "Unknown publisher", and SmartScreen stops blocking
  once the certificate has reputation.
- macOS: Gatekeeper accepts the executables without the "cannot be opened" dialog (so no right-click > Open, **Open
  Anyway** or `xattr`).
- Gatekeeper: `README.md` and `docs/GETTING_STARTED.md` keep the quarantine workaround only for 0.1.3 and earlier,
  which stay on the Releases page unsigned. SmartScreen: when the first Windows release is signed, drop its warning
  from `README.md` and `docs/GETTING_STARTED.md` (and the translation of the latter).
- Games exported from the download copy the signed `factoria_player` (see [EXPORTING.md](../EXPORTING.md)).

Pull requests from forks never receive the secrets. A pull request from a branch of this repository receives the
repository's secrets, and the workflow runs on the ones that change `release.yml`; the secrets of the environment
`release` reach only a job that names it, which `package` does only on a `v*` tag push and `publish` runs only then, so
once the secrets live in the environment no pull request run sees them. Still review a pull request that changes
`release.yml` like any change that can read the secrets: it could name the environment itself (the environment's `v*`
deployment rule and its required reviewer stop that run).

### Signing the release checksums

Every release carries `SHA256SUMS` (the SHA-256 of every other file of the release, the `sha256sum` format, names only)
and `SHA256SUMS.sig` (its 78-byte Ed25519 signature, the `FASG` file of `fa/core/crypto.h`), and GitHub attests the build
provenance of every file. The `publish` job of `release.yml` makes all three, in this order: it installs the shared
libraries the signing `factoria` needs, writes `RELEASE_VERSION` (the tag, `v0.40.0`: a file of the release like any
other, so the list names it), writes the list over `dist/`, signs it with the `factoria` of the release's own
`FactorIA-linux-x64.tar.gz` (`crypto.sign_file` with `keyEnv: FA_RELEASE_SIGNING_KEY`), verifies the signature with the
public key of the repository (`crypto.verify_file`, the same key `docs/GETTING_STARTED.md` prints) and every file against
the list, runs `actions/attest-build-provenance` (pinned by commit; permissions `id-token: write` and
`attestations: write` in that job only) and creates the release. A tag without the secret fails the job before anything
is published: there is no unsigned release.

All of that but the attestation is `scripts/release-sign.sh` (`prepare`, `sums`, `sign`, `verify`, `throwaway`). The
signing `factoria` is the Linux package's program: it links X11, OpenGL, EGL and ALSA dynamically, and the Ubuntu runner
of `publish` has none of them by default (the runs of v0.40.0, v0.41.0 and v0.42.0 stopped at `libEGL.so.1: cannot open
shared object file`, so those three tags published no release). `prepare` runs `ldd`, installs with apt the packages of the
libraries it reports missing (a table in the script maps each soname to its Ubuntu package) and, when something is still
missing, fails with an `::error::` that lists the `not found` lines; a library the table does not know is named, and the
table gets one more line.

`publish` runs only for a `v*` tag, so no pull request ever sees the key. The job `sign-check` is its pull request twin: it
runs on a pull request (after `package`, on a clean Ubuntu runner, over the artifacts that run built) and calls the same
script with a key pair made in the job (`crypto.keygen`, written to the runner's temp folder). It signs, verifies, then
checks that a key that did not sign and a list changed after signing are refused. It names no secret and no environment,
and it never creates a release or an attestation. So a change that would break the signing on the day of a release (the
libraries, the command, the list) fails the pull request that makes it, as long as that pull request touches
`release.yml` or `scripts/release-sign.sh`.

The editor's update and `factoria setup players` download `SHA256SUMS`, `SHA256SUMS.sig` and `RELEASE_VERSION`, call
`verify_release_manifest` (`fa/tooling/release_keys.h`), `check_release_version` and then `check_release_digest`
(`check_release_file` for bytes in memory) for the package: a package the signed list does not name, or whose SHA-256
differs, is not installed. `RELEASE_VERSION` must be named by the signed list and equal the tag that was asked for (the
updater also requires it to be newer than the running version), so old signed files cannot be served under a newer tag
(a rollback). A release without the list is never installed by the editor. `setup players` takes GitHub's digest only for
a tag below 0.40.0 (`release_era`): from 0.40.0 on a tag without `SHA256SUMS`, `SHA256SUMS.sig` and `RELEASE_VERSION`, or a
tag that is not `vMAJOR.MINOR.PATCH`, is refused, so deleting the files never weakens the check. The update also checks the
hosts (the release folder of its repository on github.com, ending after redirects on github.com,
objects.githubusercontent.com or release-assets.githubusercontent.com), the size and, on macOS, the code signature of
every Mach-O program, library and bundle against the Team ID of the running factoria (`tools/editor/src/update.cpp`,
docs/GETTING_STARTED.md "Updates"). The macOS package carries three signed programs (`factoria`, `factoria_player`,
`sokol-shdc`, the files `scripts/sign-macos.sh` is given); its `mobile/ios/*/*.a` libraries are static archives that are
never signed and the check skips them.

| What | Where |
|---|---|
| `FA_RELEASE_SIGNING_KEY` | Secret of the environment `release` (the repository has no copy): the private key of the current release key (`release-1`) as 64 hex characters, the text `crypto.keygen` writes to its key file (`gh secret set FA_RELEASE_SIGNING_KEY --env release < release-1.key`; never paste it into a chat, a log or a file of the repository). The owner set it; the workflow maps it to the environment of the signing step only. |
| Public keys | `tools/common/src/release_keys.cpp`: `release-1` (current, key id `f2c47a90b888d83f`) and `release-2` (next, key id `cd4dd5207c33b706`). `docs/GETTING_STARTED.md`, "Check your download", prints the current one; `release.yml`'s verify step has it too; a test (`release_keys_test.cpp`, `ci_workflow_test.cpp`) keeps the three equal. |
| The next key | `release-2`'s private key is not a GitHub secret: the maintainers keep it offline (a password manager or a hardware token, with a second copy). It has never signed anything. |

**Rotating the key** (the current one leaked, was lost, or is retired): a build accepts only the keys it carries, and every
build since this feature carries both `release-1` and `release-2`.

1. Put the private key of `release-2` in the secret (`gh secret set FA_RELEASE_SIGNING_KEY --env release < release-2.key` from the
   offline copy) and tag the next release: it is signed by `release-2`, and every build with this feature accepts it.
   `release.yml`'s verify step (`"publicKey":"..."`) must name the key that signs, so change it in the same pull request,
   together with the key text in `docs/GETTING_STARTED.md`; `ci_workflow_test.cpp` fails until they match
   `release_keys.cpp`.
2. In the same pull request, in `release_keys.cpp`, make `release-2` the current key (first in the list) and add a new next
   key: make it offline with `factoria call crypto.keygen '{"out":"release-3.key"}'`, keep the key file offline, put its
   public key and id in the file. Builds that carry only `release-1` and `release-2` still accept releases signed by
   `release-2`; they cannot accept a release signed by `release-3`.
3. So do not sign with `release-3` until the builds that carry it as the next key have been out long enough that people
   run them (the editor's update shows which version is installed). A person on an older build installs the new FactorIA
   by hand from the Releases page, which they can check by hand (`docs/GETTING_STARTED.md`, "Check your download").
4. A leaked key cannot be revoked: builds keep trusting it. Rotate to the next key at once, tell people to install the
   newest FactorIA, and remove the leaked key from `release_keys.cpp` in that release, so builds from then on do not
   trust it.

To check by hand what a release holds: `shasum -a 256 -c SHA256SUMS --ignore-missing`, and the signature as
`docs/GETTING_STARTED.md` describes.

### Vendored libraries

`external/VERSIONS.md` has, besides the version table, a "Provenance and integrity" table: one row per folder of
`external/` with the upstream repository, the full SHA of the upstream commit (the release tag's commit) and the git
tree id of the folder as committed (`git rev-parse HEAD:external/<folder>`; it does not depend on CRLF settings and
changes on any edit). A tooling test (`vendored_versions_test.cpp`, case "every folder of external/ has a row in
external/VERSIONS.md and every row names a folder") fails when a folder has no row or a row names no folder. An update
or a patch of a library changes its folder and its row in the same commit.

`python3 -I scripts/check-vendored.py` (standard library only; `--help` says everything) compares each folder's tree id
with its row (exit 1 on a difference, so a copy edited or updated without its row shows) and asks OSV
(`https://api.osv.dev/v1/query`) for the vulnerabilities published for the upstream commit, and for the registry package
of a row that names one, printing id, severity, summary and the versions that fix each. Only library names, versions and
commit hashes leave the machine. Without a network it says so per library and still checks the trees; `--offline` skips
OSV (an answer in several pages is followed to its last page; if a later page fails, the vulnerabilities already read
are kept and the report says the list may be incomplete), `--json` prints only the JSON document on stdout (the text
goes to stderr), `--fail-on-vulns` makes a finding (or a library it could not ask about or read completely) exit 2,
`--worktree` compares the folders on disk instead of the commit. No record in OSV is not proof of safety (OSV matches a
commit against the version ranges of its records). A finding is judged by what the engine uses of the library: update
it, or note in the CHANGELOG why it does not apply.

### Account and repository settings (checklist for the owner)

These live in GitHub's settings, not in a file, so nothing in the repository enforces them: the owner turns them on and
ticks them here. None of it is done by a script or an agent.

| Setting | Where | Why |
|---|---|---|
| Tag ruleset for `v*` | Repository Settings > Rules > Rulesets > New tag ruleset, target `v*`: restrict creations to the owner, block updates and deletions | A release is a tag the release workflow publishes and the editor's updater trusts; a moved or deleted tag would republish or hide one |
| Branch rules on `main` | Settings > Rules > Rulesets > New branch ruleset on `main`: pull request required, the `CI result` check required, no force push, no deletion, and no bypass list (so it binds administrators) | Nothing reaches `main` unreviewed by CI, not even by an administrator's slip |
| Dependabot alerts and security updates | Settings > Advanced Security (Code security) > Dependabot alerts, Dependabot security updates | GitHub tells us when an action or a package we use has a published advisory and proposes the update |
| Require actions pinned to a full-length commit SHA | Settings > Actions > General > Policies > "Require actions to be pinned to a full-length commit SHA" | A workflow cannot run an action by a movable tag or branch. Switch it on only once every workflow pins its actions by SHA (this milestone does it); on before that, every run fails |
| Private vulnerability reporting | Settings > Advanced Security > Private vulnerability reporting: Enable | It is the channel `SECURITY.md` names; without it the "Report a vulnerability" button does not exist |
| Two-factor sign-in on the owner's account | Account Settings > Password and authentication (a passkey or security key preferred) | The account can push tags and holds the release secrets; a stolen password alone must not be enough |
| A deployment environment with a required approval around the release secrets | Settings > Environments > New environment `release`: required reviewer the owner, "Deployment branches and tags" set to selected ones with the tag rule `v*` (no branch); then move the secrets named below into the environment (steps below) | Secrets of the repository reach any workflow run that names them; secrets of an environment reach only a job that names it, and only after the owner approves the run |

The jobs that read secrets in `.github/workflows/release.yml`, and both name the environment `release`:

- `publish` ("Publish GitHub Release", step "Sign the checksums of the release") reads `FA_RELEASE_SIGNING_KEY`, the
  Ed25519 key that signs `SHA256SUMS`. It runs only for a `v*` tag and has `environment: release`.
- The steps of `package` that sign the packages read `WINDOWS_CERT_PFX_BASE64` and `WINDOWS_CERT_PASSWORD` (the
  executables and the installer), and `APPLE_CERT_P12_BASE64`, `APPLE_CERT_PASSWORD`, `APPLE_ID`, `APPLE_TEAM_ID` and
  `APPLE_APP_PASSWORD`. Its key is `environment: ${{ startsWith(github.ref, 'refs/tags/v') && 'release' || '' }}`: a
  `v*` tag push names the environment and asks for the owner's approval once per operating system leg (three), while
  a pull request or "Run workflow" on a branch names none (an empty name is no environment), so it runs at once, gets
  none of the environment's secrets and builds unsigned packages, as before.

A job that names an environment the repository does not have creates it with no rules, so create `release` with its
rules before the first tag after this change. Then, once the change is on `main`:

1. Re-enter each secret in the environment (Settings > Environments > release > Add environment secret, or
   `gh secret set <NAME> --env release`): `FA_RELEASE_SIGNING_KEY` (from the offline key file, see "Signing the release
   checksums"), the five `APPLE_*` secrets, and the two `WINDOWS_CERT_*` ones when the Windows certificate exists. A
   secret's value cannot be read back from the repository: enter it from its source.
2. Delete the repository copies (Settings > Secrets and variables > Actions, or `gh secret delete <NAME>`). An
   environment secret wins over a repository secret of the same name, so until they are deleted the job still works,
   but a pull request run still receives the repository copies.
3. Check with the next tag: the run waits at `package` for the approval, the macOS (and Windows, with its certificate)
   packages are signed, and `publish` asks again and signs `SHA256SUMS`.

## Player size budgets

Every game ships the same `factoria_player`, so its size is part of every game's size. CI measures it on each platform and
fails when it goes over a budget, so a module that moves into `fa_runtime` or a new dependency shows up in the pull request
that adds it. [EXPORTING.md](../exporting/EXPORTING_CONTENTS.md#size-of-the-player) says what the linker already drops.

- **What is measured.** The file a package ships, from a Release build (a Debug player's size means nothing): a stripped
  copy of `factoria_player` (Linux `strip --strip-all`, macOS `strip -x`, Android `llvm-strip --strip-unneeded`; the build's
  own file is left alone), `factoria_player.exe` as built (its symbols are in the `.pdb`), `factoria_player.js` +
  `.wasm` uncompressed, and for iOS the sum of the device archives the release package carries (`libfactoria_player_main.a`
  and every engine archive it links; no job links a Release app, so there is no linked size, and the archives are larger
  than the app). The player measured carries what the shipped one carries: the renderer's SPIR-V (`FA_RENDER_VULKAN`,
  about 3.4 MB) is in the Windows player (D3D11, D3D12 and Vulkan in one binary; its budget was raised for it in
  M77-P9b) and in a Linux, Android or macOS tree only when it builds the tests, so the macOS job, whose tree builds them,
  configures with `-DFA_RENDER_VULKAN=OFF`; the Linux and Android jobs that measure build no tests. The Vulkan player of
  Linux and Android (`factoria_player_vulkan`, `libfactoria_player_vulkan.so`: the SPIR-V and the Vulkan backend) has
  budget entries of its own (`linux-x64-vulkan`, `android-<abi>-vulkan`), measured next to the OpenGL player's in the same
  jobs (artifact `player-size-<key>`); their `maxBytes` stay `null` until a CI measurement sets the baseline.
- **Where.** `scripts/player-size.sh measure --platform <key>` after the build: `ci.yml` jobs `Linux (Steam Runtime sniper)`
  (`linux-x64`, the build that ships), `macOS` (`macos-arm64`), `Windows` (`windows-x64`, shard 1), `Web` (`web-wasm`), `Web small player` (`web-playable-wasm`) and
  `Android` (`android-arm64-v8a`; this job builds Release since a Debug size is meaningless), and `release.yml`: the Android
  ABIs, `ios-arm64`, `web-wasm` and the three packages (`macos-universal` among them). iOS is measured by `release.yml` only:
  `ci.yml` builds a Debug simulator app. In `ci.yml` the step is the last of its job, after the tests, and runs also when a
  test failed, so one round shows both (in `release.yml` the package job fails at its end for a player over its budget, after
  signing and packaging). The budgets are in `tools/size/player_size_budget.json` (`factoria.size-budget/1`):
  per platform `maxBytes` (what fails), `baselineBytes`, `baselineLibraries` and the files measured.
  `maxBytes: null` means no budget is set yet: the platform is measured and reported and nothing fails.
- **The report.** Each run writes `player-size-<platform>.json` and `.md` (artifact `player-size-<platform>`) and puts the
  markdown in the job summary: the size against the baseline and the budget, and a table of what each library adds. The
  per-library numbers come from the link map the build writes with `-DFA_PLAYER_LINK_MAP=ON` (the jobs that measure set it;
  `player/factoria_player.map`; GNU ld, lld, ld64 and MSVC `/MAP` are read; MSVC's has no sizes, so a library's size is the
  gaps between its public symbols). The map counts what the linker places (no `.bss`, no debug sections), so its total is
  not the file size. The universal macOS player is linked once per architecture and both links write the same map file, so
  its per-library numbers are of one slice (about half of the file): use them to see what grew, not to add up. Where there
  is no map the numbers are the sizes of archives, which are larger than what the linker keeps of them: for the web player
  (its linker's map is not read) the archives the player links (`player/player_libs-<config>.txt`, also written by the
  option), and for iOS the measured archives themselves. The small web player (`web-playable-wasm`, below) is the exception
  among the web entries: its entry names the map (`"map"`), wasm-ld writes it in the lld format, and it counts what the
  linker placed before wasm-opt shrinks the code (the code in the file is about 0.7 of it), so its table shows shares, not bytes of the file. Merged string
  literals, which wasm-ld gives to no file, are listed as `(linker)`. A map the script cannot read (an unknown format, a binary file)
  never fails the step: the report's `note` says why, the numbers fall back to the archive list or to none, and only the
  comparison with `maxBytes` can fail. The report says which source it used.
  Input sections that belong to no file (lld's `<internal>` and `lto.tmp` with LTO) are counted under `(lto)`, so the table
  still adds up to the map's total. The artifact is uploaded when the size step ran, also when it failed; when the build
  failed the step is skipped and there is no report (the build's log says why).
- **The biggest objects and functions.** `scripts/player-size.sh measure ... --top N` adds to the report the N biggest objects
  (`libfa_render.a(embedded_fonts.cpp.o)`) and the N biggest functions and data sections of a wasm-ld map (the demangled name,
  its library, the bytes before wasm-opt): what to cut first. Only a map in wasm-ld's format has them; the `Web small player`
  job asks for 40. For sizes after wasm-opt, relink with `-DCMAKE_EXE_LINKER_FLAGS=--profiling-funcs` (the wasm keeps its
  name section; about 5 MB larger) and read the function sizes of its code section.
- **The small web player (`web-playable`).** The preset inherits `web-release` and builds for size: `-Oz` in the compile flags of
  every library (the link line carries it too, so emcc runs wasm-opt with `-Oz`), and `FA_WEB_SIZE=ON`, which runs Closure
  Compiler on the JS glue (`player/CMakeLists.txt`). Closure renames every property it cannot see used from outside, so the
  names the page and the engine's JS share (`Module.faFatal`, `mod.FS.writeFile`, `window.faText`, the `Module._fa_web_*`
  exports) are declared in `platforms/web/closure_externs.js`: a name the page starts to use needs a line there, or the player
  fails in the browser with "x is not a function" (`scripts/web-playable-smoke.sh` finds it). The same goes for the JavaScript inside
  `EM_JS`: **a key of an object that crosses between C++ and JavaScript through JSON, or that another program reads (the
  secret store's request and answer, `FactoriaAudio`, a message to the audio worklet), is written quoted** (`req["names"]`,
  `{ "ok": true }`), or declared in the externs, because Closure renames an unquoted key and the other side still looks for the
  old name. The same for a property of a browser object that Closure does not know (`act["effects"]` of a gamepad's
  vibration actuator). To see what a link renamed, pass `EMCC_CLOSURE_ARGS=--property_renaming_report=<file>`. The smoke
  seals a save with a rollback counter, which needs the secret store of the browser (`smoke secret: ok 8`). No threads, the same floating-point flags as
  every player (`-ffp-contract=off`, `-fmath-errno`, no fast-math), the same `-fwasm-exceptions`, `FORCE_FILESYSTEM` and idbfs.
  It also sets `FA_PLAYER_PROFILE=playable` (`cmake/FactoriaFeatures.cmake`), which defines `FA_FEATURES_FIXED` for every target so the
  code behind a feature the profile lacks can be dropped (docs/design/ARCHITECTURE_CORE.md, "Feature profiles").
  Besides the data a web player never uses, it drops the code of the features the profile leaves out (no 3D, ray tracing,
  upscalers, 3D physics, compute and custom shaders, KTX2, complex text, generative audio, MP3, video, development commands or
  platform services: `FeatureSet::playable()`), which took the wasm from 11,949,426 B to 8,201,871 B (-31%; 3,279,216 B gzipped
  with `gzip -9`). **Every web build** (`web-release` too) leaves out the
  ray tracing kernels (about 190 KB of SPIR-V and MSL: `rt_kernels.h` is empty under `__EMSCRIPTEN__`, a ray traced effect
  answers "ray tracing is not available on this platform"). **`FA_WEB_SIZE=ON`** also embeds a cut-down DejaVu Sans (Latin,
  Latin-1, Latin Extended-A and common punctuation, 47 KB instead of 760 KB; `engine/render/assets/fonts/web/README.txt` says
  how it was made, `font_subset_tests.cpp` what it covers; a game that shows Greek, Cyrillic or another script names a font of
  its own) and leaves out `api.json` (460 KB, read only by the typings, the API manifest and the checks of the tools: the
  `api.scripting` command of such a player answers with no modules and an `unavailable` note). PressStart2P stays whole (its
  license reserves the font name). What is left of the data, for the later cuts: the script prelude `factoria.js` (417 KB, needed),
  libc++'s float printing tables (105 KB), the LTC tables of the area lights (98 KB), the basisu transcoder tables (about
  150 KB) and the GLES3 shader blobs of the 3D programs (mesh, impostor, terrain, mesh_clip: about 140 KB). The `Web small player` job of `ci.yml` builds it, exports
  a 2D template game as a playable ad with it (`scripts/web-playable-smoke.sh`; a `web` export refuses the small player, and the
  determinism probe of `web-smoke.sh` needs 3D physics, which the small player lacks, so the `-Oz` build's hashes are not
  compared) and opens the page in headless Chrome until 60 frames are rendered, a script of the game has run and its
  `playable.end()` has shown the end card, and measures it against `web-playable-wasm` (baseline 8,201,871 B, maximum +10%: 9,022,059 B; the `web-wasm` and desktop budgets did
  not move with it). `-Oz` code can run slower than `-O3` code (not measured).
  **The same profile on a desktop.** `cmake --preset linux-playable` (macOS and Windows: the same cache variables on their
  Release presets, `-DFA_PLAYER_PROFILE=playable`) builds every target of the repository with `FA_FEATURES_FIXED` set, so the
  engine's own tests run against what the small player registers. The `linux-playable` job of `ci.yml` builds it with GCC and
  runs `ctest --preset linux-playable` (the tests labelled `playable`; docs/design/BUILDING_TESTS.md, "The playable tree"). A system that
  assumes a 3D component exists (`World::type_of<T>()` of a type the profile did not register) stops there, not in a player.
  **Where it lives.** The player's wasm carries `FA-PLAYER-PROFILE:playable;` next to its build fingerprint (`build_profile()` /
  `find_build_profile(bytes)` of `fa/core/build_info.h`; a full build writes `full`, a player from before the marker has none and
  counts as full), so `factoria export` tells the two apart whatever the folder is called: platform `playable` takes the small player
  from `<factoria dir>/web-playable/`, `build/web-playable/player/` of the checkout or `<home>/players/<version>/web-playable/` and
  falls back to the full one with a warning; a `web` export never takes it (docs/exporting/EXPORTING_PLAYABLE.md, "Which player the
  page carries"). `factoria setup webplayer --platforms playable` builds the preset into `build/web-playable/player/`. The release
  package carries it as `FactorIA/web-playable/` (`factoria_player.js` and `.wasm`) next to `FactorIA/web/`: the `web-player` job of
  `release.yml` builds it (it stages `web/` and `web-playable/` and checks the profile marker of each wasm) and the package job downloads it. The local script `build/build-release-local.sh` (untracked) must also
  build `--preset web-playable` and copy `build/web-playable/player/factoria_player.{js,wasm}` to `$STAGE/web-playable/`.
- **When a budget fails.** The step prints the platform, the file, the size and the budget, the libraries that grew most
  against `baselineLibraries`, and what to do. If the player should not have grown, find what the change pulled in. If the
  growth is intended, take `player-size-<platform>.json` from the run's artifacts and run
  `scripts/player-size.sh update player-size-<platform>.json` (baseline = that size, `maxBytes` = baseline + 10%, `--percent`
  changes it), commit the budget file and say in the commit message why the player grew. The same command fills a platform
  whose budget is null from its first CI run. After a change that makes the player smaller, update the budget too, so the
  gain is kept (the step prints a notice when the player is 5% under its baseline).
- **Locally.** Build a Release player (`cmake -S . -B build/rel -G Ninja -DCMAKE_BUILD_TYPE=Release -DFA_PLAYER_LINK_MAP=ON
  -DFA_BUILD_TESTS=OFF && cmake --build build/rel --target factoria_player`; without the tests, as the package is built), then `scripts/player-size.sh measure --platform macos-arm64
  --build-dir build/rel` (the platform key names the budget entry; a Windows build adds `--config Release`).
  `ctest -L size` runs `player_size_script`, the test of the script (schema of the budget file, the four map readers on
  sample maps (a demangled symbol line is not an input section), `measure` on a fake binary over, under and with no budget,
  with an unreadable map, and on archives, `update`). `cmake_check_not_linked` (same label) configures a small project
  where a target reaches `fa_authoring` directly, through a chain and inside generator expressions: every way must fail
  the configure. The script is Python 3 (standard library only); the `.sh` only finds the interpreter, also in Git Bash
  on Windows.

