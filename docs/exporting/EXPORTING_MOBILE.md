# Exporting a game, page 5 of 6

Part of [Exporting a game](../EXPORTING.md) (the entry page lists every page).

## Mobile exports: prebuilt or source

Android and iOS exports need the engine's runtime for the phone. It does not depend on the game (the game travels as
files inside the APK / app), so the FactorIA download carries it ready-made, next to the `factoria` executable:

```
FactorIA/
  factoria  factoria_player
  mobile/
    android/jniLibs/arm64-v8a/libfactoria_player.so     in every package (Windows, macOS, Linux)
    android/jniLibs/x86_64/libfactoria_player.so
    ios/iphoneos/*.a                                     in the macOS package only (`factoria setup players` fetches it on Windows and Linux)
    ios/iphonesimulator/*.a                              arm64 + x86_64
```

The Android/iOS project templates are built into the `factoria` binary, like the docs and game templates. Every Android
and iOS export therefore runs in one of two **modes**, reported as `mode` in the export report (`--json`, `project.export`)
and in the CLI output (`Exported android build to ... (22 files, mode: prebuilt)`):

| mode | The engine runtime is | Needs |
|---|---|---|
| `prebuilt` | the ready-made `mobile/` libraries of the download, copied into the project | Android: JDK 17 and the Android SDK only (no NDK, no CMake); `factoria setup android` installs both. iOS: Xcode and CMake 3.24+ (no engine source); `factoria setup cmake` installs CMake |
| `source` | compiled from an engine source checkout, with that checkout's templates | the checkout and, on Android, NDK r27+ and CMake 3.31 (engine developers) |

**The rule**, in order (the first that applies wins):

1. `--engine-root DIR` was given, or `$FACTORIA_ENGINE_DIR` is set (and no `--mobile-dir` was given): **source**, from that
   checkout. A path that is not an engine checkout is an error, not a silent fallback.
2. `--mobile-dir DIR` was given, or the `mobile/` folder next to the `factoria` executable holds the players (Android: a
   `libfactoria_player.so` for both `arm64-v8a` and `x86_64`; iOS: `libfactoria_player_main.a` in both `iphoneos` and `iphonesimulator`),
   or `factoria setup players` installed them (`<FactorIA home>/players/<version>/mobile`): **prebuilt**.
3. The source checkout this `factoria` was built from still exists (a development build): **source**.
4. Otherwise the export fails and says what to do: use the FactorIA download, or set `FACTORIA_ENGINE_DIR`.

So the download exports prebuilt unless you point it at a checkout; a `factoria` built from the repository has no
`mobile/` folder and keeps exporting from source. The `nextSteps` of the report repeat which mode ran.

### Android

`factoria export --platform android` writes a complete Gradle project, then builds the app with it:

```
my-game-android/
  my-game-debug.apk                the result (my-game.apk for --release, .aab with --format aab)
  build.log                        everything Gradle printed
  gradlew  gradlew.bat  gradle/wrapper/{gradle-wrapper.jar,gradle-wrapper.properties}   the Gradle wrapper (Gradle 8.14.3)
  settings.gradle  build.gradle  gradle.properties  local.properties (sdk.dir of this computer: do not commit)
  app/build.gradle                 applicationId, versionName/Code, minSdk/targetSdk, abiFilters, signing (prebuilt: no native build)
  app/src/main/AndroidManifest.xml NativeActivity + android.app.lib_name=factoria_player_vulkan, factoria.engine.GlActivity
                                   (lib_name factoria_player, process :gl), orientation, icon, permissions, hasCode
  app/src/main/java/factoria/engine/GlActivity.java   the OpenGL player's activity (a plain NativeActivity)
  app/src/main/res/values/strings.xml   app name
  app/src/main/res/mipmap-*/       launcher icons made from the project's icon (and the adaptive icon)
  app/src/main/assets/             the game + assets_index.txt (a protected release: one game.pak instead, and no index)
  app/src/main/jniLibs/<abi>/libfactoria_player.so, libfactoria_player_vulkan.so   prebuilt mode only: the engine
  plugins/<name>/                  native plugins: the Gradle module of each plugin's android/ folder
  app/libs/<name>/                 native plugins: the .aar / .jar files of a plugin that has no module
```

`assets_index.txt` lists every game file (one project-relative path per line).
The engine needs it because Android cannot enumerate folders inside an APK.

**Two players.** The launcher activity loads `libfactoria_player_vulkan.so`, the Vulkan player. Where Vulkan cannot start,
or when the game's choice is `gles3`, it starts `factoria.engine.GlActivity` (the OpenGL player, `libfactoria_player.so`, in the
process `:gl`) with the reason in the intent extras, and finishes itself; the OpenGL player never hands back
([Two players on Linux and Android](../RENDERING.md#two-players-on-linux-and-android)). `export.android.vulkanPlayer: false`
ships only `libfactoria_player.so`, which the launcher activity then loads, and the manifest declares no GlActivity. In source mode Gradle builds
both targets (`factoria_player`, `factoria_player_vulkan`, `-DFA_PLAYER_VULKAN=ON`); in prebuilt mode libraries without
`libfactoria_player_vulkan.so` (a release older than the Vulkan player) ship the OpenGL player only, and the report warns.

**Formats** (`--format`, or `export.android.format` in `factoria.json`; the flag wins):

| format | Runs | Result |
|---|---|---|
| `apk` (default) | `./gradlew assembleDebug` (`assembleRelease` with `--release`) | `<slug>-debug.apk` (`<slug>.apk`): an app you install with `adb install -r` |
| `aab` | `./gradlew bundleDebug` (`bundleRelease`) | `<slug>-debug.aab` (`<slug>.aab`): the Android App Bundle Google Play takes |
| `gradle` | nothing | only the project; no JDK or SDK is needed. Build it yourself (`./gradlew assembleDebug`) or open it in Android Studio |

**What the build needs**: a JDK 17+ and the Android SDK (found as in [Finding the Android toolchain](EXPORTING_SETUP.md#finding-the-android-toolchain);
`plan_export` / `dryRun` reports them as `toolchain` and fails early, with what to install, when one is missing).
Gradle itself is not needed: the export writes the project's own wrapper, and the first build downloads Gradle 8.14.3, the
Android Gradle plugin and the SDK platform (needs the internet and accepted SDK licenses: `sdkmanager --licenses`, once). The
wrapper is checked against a fixed SHA-256, so every machine builds with the same Gradle. The export gives Gradle the JDK
and SDK it found (`JAVA_HOME`, `ANDROID_HOME`; `ANDROID_SDK_ROOT` is unset so the two cannot disagree) and writes the SDK
path to `local.properties`.

**Progress and logs**: the CLI prints Gradle's output on stderr as it runs (not with `--json`; C++ callers get the lines through
`ExportOptions::progress`). Everything is also in `build.log` of the export folder. Prebuilt mode on an Apple-silicon Mac: about 45 seconds the
first time (Gradle and the Android Gradle plugin are downloaded), a few seconds from then on. **Source** mode compiles the
whole engine for two ABIs the first time (minutes, less with ccache).

**When the build fails** the error says what Gradle said ("What went wrong") and the export folder stays, so you can open the
project in Android Studio or run `./gradlew` there. The most common causes get a specific fix in the error's hint: SDK licenses
not accepted, a JDK that is too old or new, a wrong SDK folder, no internet for the first download. A cancelled build
(`ExportOptions::cancel`) also leaves the folder; export again to continue where Gradle stopped.

**Prebuilt** (the download): `app/build.gradle` has no `externalNativeBuild`, `ndkVersion` or engine path; Gradle only
packages `jniLibs` (`arm64-v8a` and `x86_64`, both required) and the assets, so the build needs the Android SDK alone.

**Source**: Gradle compiles the engine through CMake from the engine checkout (`factoria.engineDir` in `gradle.properties`,
default: the checkout the export used; override with `FACTORIA_ENGINE_DIR`), which takes several minutes the first time and
needs NDK r27+ and a CMake 3.24+ (`sdkmanager "ndk;27.2.12479018" "cmake;3.31.6"`). Android Gradle Plugin wants an exact CMake
version, so the export reads it instead of requiring 3.31.6: the SDK's `cmake;3.31.6` when installed; else the newest CMake 3.24+
in the SDK; else a CMake 3.24+ of this computer (PATH, Homebrew, `/Applications/CMake.app`, `C:\Program Files\CMake`, or the
one `factoria setup cmake` installs), which the export hands to Gradle with `cmake.dir=<its folder>` in `local.properties`.
The version it picked goes to `factoria.cmakeVersion` in `gradle.properties`, and a warning says which. To build with no
network and no SDK CMake: install CMake 3.24+ (`brew install cmake`, `winget install Kitware.CMake`, or
https://cmake.org/download; a Mac can use `factoria setup cmake`), a `ninja` next to it or on `PATH`, and run Gradle with
`--offline`. Edit `cmake.dir` and `factoria.cmakeVersion` by hand when you move the project to another computer.

The engine's libraries are linked for 16 KB memory pages (Google Play requires it for apps that target Android 15+), and the
APK is zip-aligned for them.

**Native plugins** ([EXTENDING.md](../EXTENDING.md), section G). A plugin declared for `android` needs an `android/` folder in
its own folder: a Gradle library module (`build.gradle` or `build.gradle.kts`, with the plugin's `lib<name>.so` for
`arm64-v8a` and `x86_64` in `src/main/jniLibs/<abi>/` and any Java or Kotlin code) or `.aar` / `.jar` files. The export
copies a module to `plugins/<name>` (without its `build/`, `.gradle/` and `.cxx/`) and adds it to `settings.gradle` and
to the app's dependencies; `.aar` / `.jar` files go to `app/libs/<name>`. The module reads `factoria.compileSdk` and
`factoria.minSdk` from `gradle.properties`, which the export writes from `targetSdk` and `minSdk`. `android:hasCode` is
`true`: the engine ships one Java class (`factoria.engine.Ime`, the IME connection) next to a plugin's code. The Gradle project sets `android.useAndroidX=true`,
which the Google SDKs of a plugin (Play Billing, Play Games) need. A plugin folder inside the project never ships
as game files. A plugin without an Android build fails the export and says what to put in `android/`. Building the
library, calling Java from C, `hasCode` and the details: [MOBILE.md](../mobile/MOBILE_ANDROID.md#native-plugins-on-android).

**Platform settings** that change the project: `minSdk` / `targetSdk` (`compileSdk` follows `targetSdk`), `versionCode`,
`permissions` (extra `<uses-permission>` lines), the `icon` (launcher icons and adaptive icon, in the manifest as `icon` and
`roundIcon`; without one the platform default and a warning) and `signing`. See [Platform settings](EXPORTING_SETUP.md#platform-settings).

**Extra certificates: `export.android.signingCerts`.** A list of SHA-256 fingerprints (`AA:BB:...` or 64 hex digits; stored in
lower case without colons) of certificates the app may be signed with besides the one the export signs with. Google Play
re-signs an app with its own app signing key, so add the "App signing key certificate" SHA-256 of Play Console (Test and
release > Setup > App signing); the upload key's certificate is the export's own. A fingerprint of another length (40 digits
is SHA-1) is an error. The list is recorded in the pack together with the export's own certificate (below).

**The recorded certificate: how the player notices a repacked APK.** A signed pack (`export.protect.sign`, on by default with
`--release`) carries a `.signing-cert` entry: the SHA-256 of the certificate the APK will be signed with, followed by the ones of
`export.android.signingCerts`, without repeats. Gradle signs the APK after the pack is written, so the export reads that
certificate from the keystore itself with the `keytool` of the JDK it builds with (`keytool -exportcert`, hashed by FactorIA;
the password goes to `keytool` through its environment, never on a command line): the release keystore of
`export.android.signing`, or, for an `apk` or `aab` `--release --allow-debug-key` build, the machine's debug key (`~/.android/debug.keystore`; a
machine that has not built an Android app yet has none, and then nothing is recorded and the export says so). A JDK without
`keytool` or a keystore it cannot read stops an `apk` or `aab` export with the cause and `factoria setup android` as the fix; a
`gradle` export (built somewhere else) only warns. At start the Android player compares the certificates the system reports for
the installed app with the recorded ones: if one of them is not recorded, `game.integrity().repacked` is `true`,
`game.integrity().signature` is `"mismatch"` and `game.on("tampered")` is raised once with kind `"signature"` (see
[game.integrity()](../platform/PLATFORM_API.md#gameintegrity-what-the-game-can-tell-about-its-own-files)). Three limits:
- The entry is meaningful only in a signed pack. An unsigned pack could be edited together with the player, so a pack that is not
  signed records nothing, and a game without `export.protect` has no pack.
- **An Android App Bundle is signed again by Google Play** (Play App Signing), with a key the export cannot see. An `aab` export
  with no `export.android.signingCerts` records nothing and warns, and the app reports `signature: "unknown"`; add the "App signing
  key certificate" fingerprint of the Play Console to record it (the upload key's certificate is recorded too: a bundle sideloaded
  from a test build then matches as well).
- **A Gradle project** (`--format gradle`) is built somewhere else, with a debug key this computer cannot know, so without a
  release keystore it records nothing of its own (only `export.android.signingCerts`, when listed) and warns.
- Only the signers the system reports now count (`getApkContentsSigners`); a certificate an APK rotated away from (signature scheme
  v3) is not looked at. Signing that is legitimate but not the export's own reads as `"mismatch"` until its certificate is listed
  in `signingCerts`:
  - **Key rotation or a Play signing-key upgrade.** A device below Android 9 (API 28) reads the old certificate
    (`GET_SIGNATURES`), a newer one the current one: list both while both are in use.
  - **A store that signs again.** Google Play signs an APK you upload with its app signing key as well as a bundle, and Play's internal
    app sharing and the Amazon Appstore sign with their own keys: add the certificate each of them gives you.
It is a signal made by the game itself: someone who patches the player out of the APK also removes the check, so keep the decision
that matters on a server that asks Play Integrity (`platform.integrity.token`).

**Signing**. A debug build is signed with the debug key of the machine (fine for trying the app). `--release` signs with the
keystore of `export.android.signing` (`keystore`, `alias`; a project-relative path is resolved against the project and the
file is never copied into the app). The passwords are never written to a project, a file of the export or a command line
(the only passwords on a command line are the GOG and Microsoft Store ones, see "Secrets and the process list"):
they come from `FACTORIA_ANDROID_KEYSTORE_PASSWORD` and `FACTORIA_ANDROID_KEY_PASSWORD` (or `android.keystorePassword` /
`keyPassword` of `~/.factoria/export.json`; the key password defaults to the keystore password) and are given to the Gradle
process as environment variables only. `plan_export` and `--release` check that the keystore exists and that the passwords
are set before Gradle starts. A release build with no keystore configured is an error, because the app it would make is one
Google Play rejects; the error says how to make a key. To try a release build on your own device with the debug key, pass
`--allow-debug-key` (the `project.export` command's `allowDebugKey`): the export then warns and uses the debug key, and that
build must not be uploaded. To make a key: `keytool -genkeypair -v -keystore upload.jks -alias upload -keyalg RSA -keysize 2048 -validity 10000`
(keep the file and its passwords safe). A release build you run by hand in the exported project (`./gradlew assembleRelease`)
reads the same environment variables.

```bash
factoria export --platform android --format aab --release
adb install -r my-game/build/export/my-game-android/my-game-debug.apk   # the apk format
```

Prerequisites, signing and troubleshooting: [MOBILE.md](../MOBILE.md).

#### Protection on Android

A release export for Android (`--release`, the Gradle project, the APK or the AAB) does the same with a few differences:

- The game is ONE `app/src/main/assets/game.pak` (the same pack as the desktop one: scripts as bytecode, codecs per type, load order),
  with no loose game files and no `assets_index.txt`. `FACTORIA_NOTICES.txt` stays loose beside it. The Gradle project stores the
  pack uncompressed (`androidResources { noCompress 'pak' }`, written into `app/build.gradle`; it also holds for an AAB): the
  pack compresses its own files, and the player maps it straight from the APK file (`AAsset_openFileDescriptor64`, which refuses
  a compressed asset) instead of copying it. A pack that somehow ends up compressed in the APK makes the player stop and say so,
  never copy the game into a folder where it could be read or replaced.
- The keys go into the player library of EVERY ABI (`libfactoria_player.so`, and `libfactoria_player_vulkan.so` when it is shipped)
  before Gradle signs the APK, because a signature made earlier would be void. With the prebuilt players (`mode` "prebuilt") the
  export patches the copies in `app/src/main/jniLibs/<abi>/` itself. With a source build (`mode` "source") the libraries do not exist
  yet when the export ends: `app/build.gradle` has a task that runs after Gradle merged the native libraries and calls the
  `factoria` that made the export (`factoria.protect.executable` in `gradle.properties`; the command is `project.protect_player`).
  It reads the keys from the project's key store or from `FACTORIA_PACK_KEY` and `FACTORIA_PACK_SIGNING_SEED` of the environment
  of the Gradle process, so building the project later (Android Studio, `./gradlew`) works wherever those keys and that factoria are,
  and stops with a message where they are not. No key is written into the Gradle project, and the task stops the build when the
  keys on the machine are not the ones the export used (`factoria.protect.keyId`), or when it finds no player library, rather than
  ship an app that cannot open its game.
  The patch is an input of the Gradle task (`factoriaProtect`: the key ids and the pack key's hash, and the path, size and
  modification time of that `factoria`), so building again after the export changed `export.protect` or the keys, or with a new
  `factoria`, patches the libraries again; the patched libraries carry the pack key, so the task never uses Gradle's
  build cache. It covers every build type and flavor (`merge<Variant>NativeLibs`), not the test variants.
- **The storage secret** (`storage.encryptionSecret`, the key of the game's encrypted saves) goes into the same slot instead of the
  pack's `factoria.json` when the project has one (docs/scripting/SCRIPTING_UI_SCENES.md, "Encrypted saves"). The export tells Gradle
  with `factoria.protect.storageSecret=true` and `factoria.protect.storageSecretSha256` in `gradle.properties` (a hash, never the
  secret), and the Gradle task reads the secret from the game project's `factoria.json` (so that file must stay next to the Gradle
  project's export) and patches it with the keys; a task that finds no secret there, or one with another hash, stops the build.
  This is not a vault: a debugger reads the secret, and the same text stays in the project you keep on your machine.
- A player that holds keys never runs loose files: without a `game.pak` in the APK it stops with a message instead of looking for
  a game folder. A changed pack gets the same "The game's files were changed or damaged. Install the game again." as on the desktop: a
  block found changed, at the start or while the game runs, shows that message in a dialog (`factoria.engine.FatalDialog`, one of the Java classes
  of the Gradle project) and the game ends when the player presses OK, or after 15 seconds, unless the read happens on the UI thread, which
  closes the game without a dialog.
- An older player without the slot (a prebuilt download from before this version) stops the export with an error that says to run
  `factoria setup players`. A player from before the storage secret rode in the slot (0.44) has the same slot, so the export cannot
  tell it apart: the exported game would not find the secret and its encrypted saves would fail. Use the players that match the
  `factoria` that exports (`factoria setup players`).

**Google Play.** Play App Signing (and uploading an AAB) makes Google sign what it delivers with the app signing key, replacing the
upload signature of the APK or the bundle; the keys of `export.protect` have nothing to do with that signature, and the pack is
checked by the player, not by the APK signature. Play builds the split APKs of an AAB from your bundle and, as far as its documentation says, only
re-signs and repackages them: the bytes of the native libraries and of the assets are the ones in your bundle, so the keys in the
library and the signature of the pack still fit, and `noCompress` keeps the pack uncompressed in the base APK. This version of
FactorIA was not tested against a real Play upload (it needs your Play Console), so check it once with an internal testing track. If a store or a tool you add to the pipeline (an APK optimiser, a
protector that repacks `.so` files or recompresses assets) changes the library or the pack, the player refuses to run: test the build
that comes back from Play (an internal testing track) before releasing. Play Integrity and the APK signature say whether the APK is
the one you uploaded; the pack's signature says that `game.pak` is the one you exported. They answer different questions and neither
replaces the other.

**What it stops on Android, and what it does not.** The files in the APK are no longer plain files that anyone unzips and reads
(encrypted: not even their names), and replacing a file or the pack is detected. The limits of the desktop section hold, and one more:
the keys are in `libfactoria_player.so`, and the APK of an app is a file the user holds, so anyone with a rooted device or a debugger
gets what the running game has in memory; re-signing a modified APK (a "mod" with its own signature) is not detected by the pack at
all if the pack and the player are left as they are, because the pack's signature covers the pack, not the APK; a modified player
that skips the check runs a modified pack. Treat it as the same speed bump as on the desktop.

### iOS

`factoria export --platform ios` (macOS with Xcode only for the next step) writes the game and a `build_ios.sh`. The
script runs CMake with the Xcode generator and the same settings as the `ios` preset, adding
`-DFA_GAME_PROJECT_DIR=game -DFA_GAME_BUNDLE_ID=... -DFA_GAME_NAME=... -DFA_GAME_VERSION=... -DFA_GAME_BUILD=...
-DFA_GAME_ORIENTATION=... -DFA_GAME_ASSET_CATALOG=Assets.xcassets -DFA_IOS_DEVELOPMENT_TEAM=...` (and, for a game with
native plugins, `-DFA_GAME_PLUGINS=... -DFA_GAME_PLUGIN_DIR=plugins`):

```bash
./build_ios.sh --simulator --run                         # build, start in the iOS Simulator, console in the terminal
FA_IOS_DEVELOPMENT_TEAM=ABCDE12345 ./build_ios.sh --run  # the same on the connected iPhone or iPad
./build_ios.sh --simulator --build -- <xcodebuild args>  # only build; everything after -- goes to xcodebuild
./build_ios.sh --simulator     # or without flag for a device; opens build/FactorIA.xcodeproj
```

**MetalFX (`render.upscaler` mode `metalfx`).** Nothing to set in the export: the player loads Apple's MetalFX framework at run time (no entitlement,
no `Info.plist` key, no link step), so one build runs on every iOS the engine supports. It draws on a device with iOS 16 or later and a GPU with the
MetalFX scalers; its reactive mask (bright particles and additive sprites that must not trail) needs iOS 17.4, an older iOS draws without the mask. The
iOS Simulator and Android do not have it: the mode draws as `temporal` (then `spatial`) and `render.supports {"feature":"metalfx"}` says why. A game
that sets `mode` `auto` gets the best mode on each device ([UPSCALING.md](../UPSCALING.md), "MetalFX (Apple GPUs)").

A device build registers the connected device with the team on the first build (Developer Mode must be on); see
[MOBILE.md](../mobile/MOBILE_IOS.md#ios).

From the project's [platform settings](EXPORTING_SETUP.md#platform-settings) the export takes:

- **The app icon.** `Assets.xcassets/AppIcon.appiconset` is written next to `build_ios.sh`: one 1024x1024 PNG
  (Xcode 14 or newer derives every iPhone and iPad size from it), composed opaquely over `iconBackground` because
  iOS rejects transparency. The script passes the catalog to CMake as `FA_GAME_ASSET_CATALOG`; Xcode compiles it into
  `Assets.car` and fills `CFBundleIcons` and `CFBundleIconName` of the app. Without an icon the export warns and the app has the default icon.
- **`teamId`** becomes the default of `FA_IOS_DEVELOPMENT_TEAM` in the script, so `./build_ios.sh --run` signs for the
  device without the variable. Setting `FA_IOS_DEVELOPMENT_TEAM` yourself still wins.
- **`buildNumber`** becomes `CFBundleVersion` (`FA_GAME_BUILD`); when absent, the `version` is used as before.
- **The privacy manifest.** `PrivacyInfo.xcprivacy` is written next to `build_ios.sh` (`FA_GAME_PRIVACY_MANIFEST`) and copied
  to the root of the app: the engine's required-reason APIs (file time stamps, the monotonic clock), no tracking, no collected
  data. `export.ios.privacy` adds what the game or its plugins do. `Info.plist` also gets `ITSAppUsesNonExemptEncryption`
  (`false`; `export.ios.usesNonExemptEncryption` changes it). What to put in both, and in Google Play's Data safety form:
  [MOBILE.md](../mobile/MOBILE_PRIVACY.md#store-privacy-forms).
- **Plugin entries in `Info.plist`.** A plugin's `ios/plugin.json` can ask for Info.plist keys (`infoPlist`) and vendored
  XCFrameworks (`xcframeworks`); the AdMob plugin adds `GADApplicationIdentifier`, `SKAdNetworkItems` and, with
  `platform.ads.trackingPrompt`, `NSUserTrackingUsageDescription` (one `InfoPlist.strings` per language of the game when
  `platform.ads.trackingDescriptionKey` is set). [MOBILE.md](../mobile/MOBILE_IOS.md#native-plugins-ios).

**Native plugins** ([EXTENDING.md](../EXTENDING.md), section G). Each plugin declared for iOS needs `ios/iphoneos/lib<name>.a` and
`ios/iphonesimulator/lib<name>.a`; the export copies its `ios/` folder to `plugins/<name>/` and the app links it
([MOBILE.md](../mobile/MOBILE_IOS.md#native-plugins-ios)). The plugin's `ios/plugin.json` (system frameworks, Swift, entitlements) makes
`build_ios.sh` link those frameworks and the Swift runtime, and the export writes `factoria_player.entitlements` next to
it; when the catalog has products it also writes `Products.storekit` (with or without a store plugin), which the
Xcode scheme uses to sell the products when the project runs from Xcode, with one localization per language of the game
([PLATFORM.md](../platform/PLATFORM_APPLE_GOOGLE.md#6-apple-storekit-2-game-center-and-icloud)).

**Protecting the game files on iOS.** A `--release` export signs the game's pack (`export.protect.sign`, on by default).
It encrypts the pack when `export.protect.encrypt` is true, as on the desktop
([Protecting the game files](EXPORTING_DESKTOP.md#protecting-the-game-files) says what that stops, what it does not and what it costs).
With protection on, the export has no `game/` folder.
It writes `game.pak` and `player_slot.bin` next to `build_ios.sh`, and `FACTORIA_NOTICES.txt`, which the app bundle gets too.
The script passes them to CMake as `FA_GAME_PACK` and `FA_GAME_PLAYER_SLOT` instead of `FA_GAME_PROJECT_DIR`.
In prebuilt mode the export first checks the player libraries of each slice (`iphoneos`, `iphonesimulator`).
Exactly one of the `.a` files must hold one empty player slot of this version (in practice `libfa_core.a`).
A library built before the slot existed stops the export with the file, the cause and the way out
(`factoria setup players`, or `--mobile-dir` with the matching download). A hand-linked library of an older FactorIA version that
already had the slot (0.43) is not recognised: its slot looks the same, it ignores the storage secret the export puts there, and
the encrypted saves of the game fail at run time ("this project has no storage encryption secret"). Link the libraries of the version that exports.

The app bundles `game.pak` at its root and opens only it.
With the pack missing the player says so and never falls back to a `game/` folder.
A pack that was changed, or signed by another key, shows "The game's files were changed or damaged. Install the game again."
in an alert (a `UIAlertController` with an OK button).
The game ends when the player presses OK or after 15 seconds.
The technical detail goes to the device log.

A block of the pack is checked when it is read, so a block that is found changed while the game runs does the same.
When a thread other than the main one finds it, the alert is queued on the main thread and that thread waits for it.
The main thread keeps running the game meanwhile, as on Android.
When the main thread finds it, it stops the game's frame and event callbacks, shows the alert itself and runs the main run loop so that the OK button works.
With no window yet the process ends at once, with the message in the console and the log only.

The exported keys must get into a player that Xcode links after the export, so the export cannot patch it as it does a desktop player.
The factoria_player target has a build phase instead (`platforms/ios/game_pack.cmake`).
It is a Run Script phase after the link and before Xcode signs the app.
It works on the app that is being built: an Archive builds it in another folder than `build/Release-iphoneos`, and the phase follows it there.
The same goes for the copy of the unprotected `game/` folder.
The phase runs `cmake -P cmake/patch_player_slot.cmake` (in source mode, `platforms/common/patch_player_slot.cmake` of the engine)
on the app's executable and on its `.debug.dylib` (Xcode 16 and later debug builds), so the code signature covers the patched bytes.
A build that signs nothing, such as `build_ios.sh --simulator`, gets an ad-hoc signature again from the phase,
since the simulator kills a program whose signature no longer matches.
The script reads the program in pieces.
It refuses a slot of another version, a slot file whose flags are not a pack key, the public key or both (an only signed game has the public key),
and a program with more than two slots (one per architecture), all before it writes anything.
A `FA_GAME_PACK` without `FA_GAME_PLAYER_SLOT` stops the configuration.
It needs CMake, which `build_ios.sh` needs anyway, and nothing else installed.

*Where the keys live.* The export folder holds `player_slot.bin` (120 bytes: the player slot's content, with the pack key behind a
random mask exactly as in the finished app, and the public key that checks the signature; 249 bytes when the project has a storage secret,
which then leaves the pack's `factoria.json` and rides in the slot behind the same mask, see docs/scripting/SCRIPTING_UI_SCENES.md,
"Encrypted saves") and `game.pak` (no key). The signing
seed never leaves `~/.factoria/keys/projects/<name>/` (or the environment of a CI). The Xcode project that `build_ios.sh`
generates in `build/` and its CMake cache hold only the paths of both files, never the bytes of a key, and the build writes no
temporary copy of them. Treat the export folder as you would the game itself: whoever has `player_slot.bin` and the pack
has what a player's executable holds, and nothing more. Keep both files together, from the same export: a `game.pak` of another export
does not open with the keys of this one. The mask only stops `strings` and a search for random-looking bytes, so, as on the desktop, a
player who reads the memory of the running game gets the files.

```
my-game-ios/                        prebuilt mode (the download for macOS)
  build_ios.sh  game/
  CMakeLists.txt  cmake/            a small project: Info.plist template, the game-copy script
  lib/iphoneos/*.a  lib/iphonesimulator/*.a   the engine and player as static libraries
  plugins/<name>/iphoneos/lib<name>.a  plugins/<name>/iphonesimulator/lib<name>.a   the native plugins of the game (if any)
```

In **prebuilt** mode the script configures `CMakeLists.txt` of the folder itself and links the app from `lib/`: no engine
source is needed. The libraries are static archives (not an XCFramework: the exported project picks the archives of the
SDK it is configured for, device or simulator, like the `ios` presets do, and CMake 3.24 cannot link XCFrameworks). In
**source** mode the folder holds only `game/` and `build_ios.sh`, and the script runs CMake on the engine checkout.
The iOS libraries ship in the macOS download only: on Windows and Linux run `factoria setup players --platforms mobile`
(it fetches the macOS package and keeps its `mobile/`), then `factoria export --platform ios` finds them without
`--mobile-dir`. Building the project still needs a Mac with Xcode.

Details in [MOBILE.md](../MOBILE.md).

## Finding players on the local network

With `"network": {"lan": true}` in factoria.json ([NETWORKING_REALTIME.md](../NETWORKING_REALTIME.md#on-the-local-network)),
the Android manifest asks for `INTERNET` and `CHANGE_WIFI_MULTICAST_STATE` (and, with `export.android.targetSdk` 37 or
higher, `ACCESS_LOCAL_NETWORK`, which the player is asked for on Android 17), and the iOS `Info.plist` has
`NSLocalNetworkUsageDescription` (`network.lanPurpose` when set). The iOS app's entitlements get
`com.apple.developer.networking.multicast`: ask Apple for it for the App ID before a device build, which otherwise fails
to sign, or set `"lanIosMulticast": false` (an iOS device then neither finds nor is found). A game without `lan` gets
none of this.

## The development app (`--live`)

`factoria export --platform android|ios --live` (the command's `live: true`) exports the app you work with, not the one
you publish: the development player, with the live link to this computer, so saved scripts, scenes and assets arrive in
the running game (and commands like `game.state` reach it). `devices.deploy` (from `factoria mcp`, a `factoria session` or the editor's Panels > Devices; not
`factoria call`) does that export, installs the app, pairs it and launches it ([LIVE_EDITS.md](../LIVE_EDITS.md)). A
normal export is not changed by any of it.

- The application id, the name and the icon are those of the debug export, so it installs over it.
- **Android** loads `libfactoria_player_dev.so`, which draws with OpenGL only (`export.android.vulkanPlayer: true` gets a
  warning), and the manifest has the `INTERNET` permission.
- **iOS** links the development player's two archives and adds `NSLocalNetworkUsageDescription`. From source the app's
  target and scheme are `factoria_player_dev`.
- `--live` is an error with `--release` (protected or not) and on every platform but Android and iOS; on a computer run
  `factoria_player_dev` on the project folder. A release desktop export also refuses a development player given with
  `--player`.
- An export over the development app of iOS keeps Xcode's `build/` (as one over an Android export keeps Gradle's), so
  that the next build compiles only what changed; its CMake cache, its Xcode project and the apps in it are deleted, so
  nothing the export no longer has stays in the app. Every other iOS export starts clean.
- Prebuilt mode needs mobile libraries that carry the development player (`jniLibs/<abi>/libfactoria_player_dev.so`,
  `ios/<sdk>/dev/`); with older ones the error says so.
