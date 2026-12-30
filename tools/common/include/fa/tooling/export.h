// Game export / packaging: `factoria export`, command "project.export".
//
// export_project() validates a game project and writes a shippable folder:
//   linux / windows : <out>/<slug>-<platform>/{<slug>[.exe], game/...}
//   macos           : <out>/<slug>-macos/<Name>.app/Contents/{Info.plist, MacOS/<slug>, Resources/game/...}
//   With `release` the game/ folder of these three is replaced by ONE archive, game.pak, in the same place (next to the
//   executable, in Contents/Resources of the .app): every file of the game packed as it is (fa/core/pack.h; the player reads it
//   through fa::fs), the .js scripts as QuickJS bytecode unless export.scriptBytecode is false in factoria.json
//   (fa/script/bytecode.h). No loose game files are left. ExportReport::pack / packed say what went in.
//   android         : <out>/<slug>-android/  a complete Gradle project (with its own Gradle wrapper) with the game in
//                     app/src/main/assets/ plus assets_index.txt (the file list the engine VFS needs to enumerate files
//                     inside an APK: one project-relative path per line). Unless the format is "gradle", the export then
//                     runs the project's Gradle wrapper and leaves the finished app next to the project:
//                     <out>/<slug>-android/<slug>[-debug].apk or .aab (ExportReport::artifact). A headset's app
//                     (ExportOptions::headset) goes to <out>/<slug>-android-<headset>/ as <slug>-<headset>[-debug]
//   ios             : <out>/<slug>-ios/{game/..., build_ios.sh, ...}  the script configures the Xcode project with
//                     CMake (-DFA_GAME_PROJECT_DIR=game ...) using the same settings as the `ios` preset
//   web             : <out>/<slug>-web/{index.html, favicon.png (from the icon), factoria_player.js, factoria_player.wasm, game.pak, FACTORIA_NOTICES.txt} and,
//                     next to that folder, <out>/<slug>-web.zip with the same files and index.html at its root (what itch.io
//                     takes as an HTML5 game; ExportReport::artifact, format "zip"). With singleFile the folder holds ONE page,
//                     <slug>.html (everything inlined, runs from a double click), and no zip (artifact = that file, format "html"). The game is always ONE game.pak (like a
//                     desktop `release`), the page is platforms/web/shell.html (embedded in factoria) with {{title}},
//                     {{wasmBytes}}, {{pakBytes}} and {{favicon}} filled in. The player is two Emscripten files found by --player, then
//                     <factoria dir>/web, then `factoria setup players --platforms web`, then a web build of the source;
//                     ExportReport::mode says which ("explicit", "package", "installed" or "build").
// Android and iOS have two modes (ExportReport::mode); docs/EXPORTING.md has the rule that picks one:
//   prebuilt : the engine runtime is the ready-made player of the FactorIA download (<factoria dir>/mobile/): Android
//              packages android/jniLibs/<abi>/libfactoria_player.so, iOS links ios/<sdk>/*.a. No engine source (and,
//              on Android, no NDK or CMake) is needed; the project templates come from the factoria binary (platforms/).
//   source   : the engine is compiled from a source checkout (--engine-root, $FACTORIA_ENGINE_DIR, or the build-time
//              source root of a development build), with that checkout's platforms/ templates.
// Custom materials (*.material.json, fa/tooling/shaders.h) ship compiled: each gets <material>.json.<slang>.shader for the
// shader dialects of the platform (windows hlsl5, linux glsl430, macos metal_macos, ios metal_ios and metal_sim, android and
// web glsl300es) and the GLSL snippets they name are not shipped. A material that does not compile fails the export with the
// errors `factoria validate` lists. ExportReport::materials lists them.
// The built-in fonts that are files of factoria (builtin:serif, builtin:hand, builtin:blackletter, builtin:display) ship as
// builtin-fonts/<file> when a scene, prefab, script, data file or factoria.json of the project names them (the name written out
// in full); games that do not use them do not grow. ExportReport::builtinFonts lists them.
// Every export also writes FACTORIA_NOTICES.txt (the licenses of the runtime inside the game, fa/tooling/notices.h):
// next to the executable (linux, windows), in Contents/Resources (macos), in the APK assets (android), in game/ (ios).
// A project with assets recorded as made with AI (provenance in assets.json) also gets AI_CONTENT_DISCLOSURE.md at the top
// of <out>/<slug>-<platform>/ (fa/tooling/ai_disclosure.h), for the AI-generated content questions of store forms.
// It also writes kExportMarkerFile at the top of <out>/<slug>-<platform>/: an export replaces an existing folder of that
// name only when it is empty or an export wrote it (the marker, or FACTORIA_NOTICES.txt where that platform's export
// puts it, for exports older than the marker). Any other folder is an error, so an unrelated one is never deleted.
// Never shipped (every platform, release or not): files that are not game data, so no game reads them. Top level of the
// project: .factoria/ and every other dot-file/dot-folder (.git, .gitignore, .mcp.json), build/ (earlier exports), tests/,
// tools/, types/, node_modules/, scripts/autoplay.js (the bot of play.auto), ENGINE_FEEDBACK.json (the file named by feedbackFile), AGENTS.md, CLAUDE.md, jsconfig.json,
// README.md (any capitalization: the project's own documentation), steam_appid.txt, the folder of a native plugin that lives in
// the project (its build ships instead), and the output folder itself. Anywhere in the project: .abc files (Alembic
// sources, any capitalization) and the "<file>.fa-tmp<pid>_<n>" leftovers of a write that was killed. A README.md or
// CREDITS.md deeper in the project, a LICENSE, a data file of any kind: shipped, because a game may load them. Everything
// else the project holds is shipped.
#pragma once

#include <cstdint>
#include <filesystem>
#include <functional>
#include <string>
#include <vector>

#include "fa/core/command.h"
#include "fa/core/json.h"
#include "fa/core/process.h"
#include "fa/core/types.h"
#include "fa/tooling/export_settings.h"
#include "fa/tooling/secret_scan.h"

namespace fa {

struct SetupContext;  // fa/tooling/setup.h

// File every export writes at the top of its <out>/<slug>-<platform>/ folder: the mark that the next export may replace it.
inline constexpr const char* kExportMarkerFile = ".factoria-export";

struct ExportOptions {
    std::string projectDir;  // folder containing factoria.json
    std::string
        platform;  // linux | windows | macos | android | ios | visionos | web | playable ("" = the running one).
                   // playable = one html page for ad networks: built like web with singleFile forced
    // ---- platform playable only (every other platform refuses them: docs/exporting/EXPORTING_PLAYABLE.md) ----
    std::string
        network;  // the ad network (an id of fa::ad_networks()) the page is made for: its install call, its meta tags, its
    // package (a zip for google and tiktok, one html for the rest); "" = one page that detects the network
    std::string storeUrl, iosUrl,
        androidUrl;  // where Install goes (http(s), market: or itms-apps(s) URLs); the page picks the
                     // iOS or Android one by the device and falls back to storeUrl
    std::string endCardTitle, endCardText,
        endCardButton;        // the end card: title (default the game's name), a line under it, the
                              // button's text (default "Install")
    bool endCardIcon = true;  // the end card shows the game's icon (factoria.json "icon")
    int maxSeconds =
        0;  // the end card comes after this many seconds from the first touch (0 = only when the game ends)
    bool hintHand = true;              // a pointing hand over the canvas until the first touch
    double hintX = 0.5, hintY = 0.65;  // where the hand points, as fractions of the page's width and height
    bool installButton = true;         // a small Install button, always visible after the first touch
    bool checkLicenses = true;         // false: skip export.licenseCheck (a test build for a phone is not a release)
    bool strict =
        false;  // with a network named, an `error` finding of the checks makes the export fail AFTER it wrote the files
    std::string outDir;    // parent folder of the export ("" = <projectDir>/build/export)
    bool release = false;  // android: builds the release APK/AAB (signed with export.android.signing; without a
                           // keystore it is an error unless allowDebugKey). linux/windows/macos: the game ships as
                           // ONE archive, game.pak, with the scripts as bytecode (export.scriptBytecode). ios: only
                           // changes the build commands of the script
    bool vulkan = false;   // windows, linux, android: custom materials also ship their spirv_vk twin (SPIR-V, shaders.h
    // kShaderDialectVulkan) next to the platform's own. Nothing in the player reads it before the
    // Vulkan backend (M77), so it is off; the other platforms ship no SPIR-V either way
    bool live = false;  // android, ios: the development app, with the live link to this computer (devices.deploy,
                        // docs/LIVE_EDITS.md). Never with release
    bool server =
        false;  // linux, windows, macos: a dedicated server in <out>/<slug>-<platform>-server/: a plain folder whose
                // player starts with no window, graphics or sound, a console program on Windows; the pictures and
                // sounds only a client needs are stand-ins (docs/EXPORTING.md, "A server of its own")
    bool allowDebugKey =
        false;  // android release without a keystore: sign with the debug key (fine to try on a device,
                // Google Play rejects it) instead of failing
    bool singleFile =
        false;  // web: ONE html file, <out>/<slug>-web/<slug>.html, with the player's JavaScript, the wasm, the favicon and game.pak
    // inlined (base64), that runs from a double click (file://). No zip. Refused over singleFileMaxBytes and
    // when the player needs a server (threads: shared memory, which needs cross-origin isolation headers)
    std::uint64_t singleFileMaxBytes =
        64ull * 1024 * 1024;  // singleFile: the biggest page written, checked before it is built
    std::string
        playerBinary;  // web: the folder with factoria_player.js and factoria_player.wasm (or factoria_player.js itself)
                       // desktop: path of factoria_player for the target platform
                       // ("" = next to the running factoria binary, or the build tree layout)
    bool allowPlayerMismatch =
        false;  // bundle a player (desktop, web, prebuilt Android/iOS) built from another commit than this factoria (its
                // build fingerprint differs, or it has none) with a warning instead of stopping; the
                // game may not run on that player
    bool allowMissingPlugins =
        false;               // a native plugin whose build for the target platform is missing (optional or not) is left
                             // out of the export, with a warning and an entry in ExportReport::pluginsLeftOut, instead
                             // of stopping it
    std::string engineRoot;  // android/ios: engine checkout; giving it selects "source" mode
    std::string mobileDir;  // android/ios: folder of the prebuilt players (android/jniLibs/<abi>/libfactoria_player.so,
                            // ios/{iphoneos,iphonesimulator}/*.a); giving it selects "prebuilt" mode.
                            // With neither: $FACTORIA_ENGINE_DIR set = source; else <factoria dir>/mobile when it
    // holds the players = prebuilt; else the build-time source root = source (docs/EXPORTING.md)
    std::string buildSourceRoot;  // the checkout factoria was built from ("" = FA_SOURCE_ROOT); only tests change it
    std::string format;   // the kind of file a platform exports ("" = export.android.format of factoria.json, else the
                          // platform's default). android: "apk" (default: built with Gradle), "aab" (the Google
                          // Play bundle, built with Gradle) or "gradle" (only the Gradle project; nothing is built
                          // and no JDK or SDK is needed). linux: "appimage" also writes the game as one AppImage file
                          // (needs Linux x86_64 and `factoria setup appimage`); without it the folder is all there is.
                          // windows: "msix" also writes <out>/<slug>-windows.msix, the Microsoft Store package, next to
                          // the folder (any host; export.windows.format in factoria.json); "folder" is the default.
                          // The other platforms have one format and ignore it
    std::string headset;  // android: the headset the APK is made for ("" = export.android.headset of factoria.json;
                          // "none", "quest", "pico" or "androidxr", fa::android_headsets()). Ignored elsewhere
    std::uint32_t scriptCheckMaxAgeMs =
        0;  // plan_export only: reuse, for this many milliseconds, the last result of the check that the scripts call only
    // commands the player has (the playable row walks the shipped files and stats them, and reads the scenes and
    // scripts only when the key changes), up to this age, unless factoria.json or the
    // output folder changed or forget_script_check() was called (the editor's Export panel plans every platform
    // every two seconds). 0 = read the scripts now; export_project always does
    std::function<void(const std::string& line)> progress;  // optional: called from the exporting thread with each line
    // the Gradle build of an Android export prints (the same lines go to <out>/build.log);
    // may be empty
    const CancelFlag* cancel = nullptr;  // optional: set to true to stop the Gradle build (its process tree is killed);
                                         // the export then fails with "cancelled" and the Gradle project stays on disk
    const AndroidToolchainSearch* androidSearch =
        nullptr;  // where to look for the JDK and SDK, the environment variables
                  // and ~/.factoria/export.json (nullptr = this machine); only tests change it
    // A release export with export.protect: the environment the project's keys are found in (FACTORIA_PACK_KEY,
    // FACTORIA_PACK_SIGNING_SEED, FACTORIA_HOME, HOME); empty = this process's. Only tests change it.
    ExportEnvLookup keyEnv;
    const SetupContext* setup =
        nullptr;  // linux appimage: which computer this is, where the AppImage tools are installed and how
                  // programs are run; windows with export.pack.directStorage: where the DirectStorage DLLs are
                  // installed (nullptr = this machine); only tests change it
};

// One row of the size report of an export (ExportReport::largestFolders, ExportReport::webFiles).
struct ExportSize {
    std::string name;             // a project folder ("assets/audio", "(top level)") or a file of the web export
    std::uint64_t files = 0;      // folders: how many files; web files: 1
    std::uint64_t bytes = 0;      // as shipped (after the asset steps)
    std::uint64_t gzipBytes = 0;  // web files: about what a host that gzips sends; folders: 0
};

// One codec of a game pack: how many files it holds and their size before and after (a file whose compressed blocks saved
// too little is stored as it is, and counts under "store").
struct ExportPackCodec {
    std::string codec;  // "store" | "lz4" | "zstd" | "gdeflate"
    std::uint64_t files = 0;
    std::uint64_t bytes = 0;        // the files' size
    std::uint64_t storedBytes = 0;  // what they take in the pack
};

// One glTF model of an export, before and after the mesh step (export.meshes: quantise and compress, fa/scene/gltf_compress.h).
// A .gltf counts its .bin too. A model whose settings turned both steps off, or that could not be read, has no row.
struct ExportGeometry {
    std::string file;               // project-relative path of the .glb or .gltf
    std::uint64_t bytesBefore = 0;  // its size in the project
    std::uint64_t bytesAfter = 0;   // what ships (equal to bytesBefore when nothing was gained: it ships as it is)
    bool quantized = false;         // KHR_mesh_quantization is in the shipped file
    bool compressed = false;        // EXT_meshopt_compression is in the shipped file
    // Median CPU time, in milliseconds (one decimal), of decoding the model with the engine's glTF reader (the project's copy and
    // the shipped one), measured on THIS machine with process CPU time, not the wall clock: it differs from machine to machine and
    // reads 0 for a model that decodes faster than the clock's step. Equal when the model ships as it is.
    double loadMsBefore = 0;
    double loadMsAfter = 0;
    std::vector<std::string> notes;  // what was left as it was and why (at most 8)
};

// One cluster file the export packed (render.meshClusters, docs/assets/ASSETS_MESH_CLUSTERS.md).
struct ExportClusters {
    std::string file;         // the model's path (displacement/<hex> of a displaced mesh); the pack holds <file>.fclu
    std::uint64_t bytes = 0;  // of the .fclu
    std::uint64_t triangles = 0, clusters = 0, coarsestTriangles = 0;
    std::uint32_t levels = 0;
};

// What a release export did to its pack and player under export.protect (fa/core/pack.h "Format 3", fa/core/player_slot.h).
struct ExportProtect {
    bool encrypted = false;   // game.pak is encrypted and the exported player carries the pack key
    bool signedPack = false;  // game.pak is signed and the exported player carries the public key (and demands it)
    std::string keyId;        // the signing key's id (16 hex characters), "" when the pack is not signed
    std::vector<std::string>
        keysCreated;  // what this export created in the key store, one sentence each (back them up)
    // storage.encryptionSecret went into the player slot and the factoria.json of the pack has none (a project without the
    // secret reports false). An Android export built from source puts it in with the Gradle task, after the export.
    bool storageSecretInPlayer = false;
    // The load cost, measured on this machine right after the pack was written (wall-clock, rounded): the whole pack read
    // once through the protected reader and, for comparison, the same files in an unprotected pack. A player on another
    // machine differs; the numbers show the order of magnitude.
    bool measured = false;
    std::uint64_t readBytes = 0;        // decoded bytes of every file, read once
    std::uint64_t decryptedBytes = 0;   // stored bytes opened with ChaCha20-Poly1305 (0 when not encrypted)
    std::uint64_t hashedBytes = 0;      // stored bytes checked with SHA-256 (0 when not signed)
    std::uint64_t protectedReadMs = 0;  // reading all of it through the protected pack
    bool plainMeasured = false;         // the comparison was made (not for a pack of over 64 MiB)
    std::uint64_t plainReadMs = 0;      // reading all of it through an unprotected pack of the same files
    bool directStorageSkipped =
        false;  // the pack has gdeflate files, which a Windows player would hand to DirectStorage
    bool active() const { return encrypted || signedPack; }
};

struct ExportReport {
    std::string platform;  // "playable" for a playable export; empty for the others
    Json
        playable;  // playable export: what was written, the network's rules the page follows and `checks` (the findings of
                   // fa/tooling/export_playable_check.h) and `networkTable` (one row per network checked)
    std::string outputDir;  // absolute folder that was written
    std::string mode;       // android/ios: "prebuilt" or "source" (see above); web: where the player came from;
                            // empty for desktop exports
    std::string format;     // the format that was exported (see ExportOptions::format); empty when none
    std::string headset;    // android: the headset the app was made for ("" = phones and tablets; not in the JSON)
    std::string artifact;   // absolute path of the file that was built: <outputDir>/<slug>[-debug].apk or
                            // .aab of an Android export (release builds have no "-debug"), or the
                            // <outputDir>/<slug>-x86_64.AppImage of a linux one, or the <out>/<slug>-windows.msix
                            // of a windows one (next to outputDir); empty otherwise
    std::string notices;    // FACTORIA_NOTICES.txt, relative to outputDir (fa/tooling/notices.h)
    std::vector<std::string>
        files;         // paths relative to outputDir (forward slashes, sorted): what is on disk, so a release
                       // export of a desktop game lists game.pak, not the files in it
    std::string pack;  // release desktop export: the game's pack, as a path relative to the folder it is in
                       // (game.pak: next to the executable, in Contents/Resources of a macOS app); else empty
    std::string
        scriptMap;  // release export without script debug info: the absolute path of the script map written NEXT TO the
                    // export folder (never inside the pack); `script.symbolicate` reads it. Empty otherwise
    std::vector<std::string> packed;  // release desktop export: the project-relative paths in the pack, sorted
    std::vector<ExportPackCodec>
        packCodecs;                   // a pack was written (desktop --release, web): each codec that holds files
    std::uint64_t packBytes = 0;      // the pack's size on disk (index included); 0 = no pack
    std::uint64_t packFileBytes = 0;  // the size of the files in it, before compression
    // The pack's file order: "firstUse" (the order play sessions first read the files in, .factoria/cache/load-order.json;
    // the rest by path) or "path" (nothing recorded, or export.pack.useLoadOrder false). Empty = no pack.
    std::string packOrder;
    std::uint64_t packOrderedFiles = 0;  // "firstUse": how many of the pack's files the recorded order placed
    std::vector<std::string>
        materials;  // the *.material.json that ship (project-relative, sorted), each with its compiled
                    // shaders <material>.json.<slang>.shader for the platform's dialects
    // Custom materials' surface() at a ray hit (<material>.json.<slang>.rt.shader, export.rayTracingShaders): the files
    // written, their bytes, and what told the export that the game may trace rays. 0 and empty when none was written.
    std::uint64_t rayShaderFiles = 0;
    std::uint64_t rayShaderBytes = 0;
    std::string rayShadersBecause;
    std::vector<std::string>
        builtinFonts;  // the built-in fonts that are files, not inside the player ("builtin:serif"), that the project
                       // names: shipped as builtin-fonts/<file>, with their licenses in FACTORIA_NOTICES.txt
    Json server;  // a server's export: {standIns[], leftOut[], keptForSimulation[], savedBytes}; null for the others
    std::vector<std::string>
        pluginsLeftOut;  // allowMissingPlugins: the native plugins whose build for this platform was missing, so the
                         // export does not hold them (a warning names each); empty otherwise
    // The glTF models the mesh step looked at, sorted by path. `meshSteps` says what the settings asked for on this platform
    // ("quantize + compress", "compress", "quantize"); empty when no model was looked at.
    std::vector<ExportGeometry> geometry;
    std::string meshSteps;
    // The cluster files packed, sorted by model; empty without render.meshClusters and on web, mobile and servers.
    std::vector<ExportClusters> meshClusters;
    // How many shipped files (PNG, WAV, Ogg, glTF, GLB) had the embedded asset source (fa/tooling/asset_source.h) removed:
    // 0 when export.keepAssetSource is true or no file carried one.
    std::uint64_t assetSourceStripped = 0;
    std::vector<ExportSize>
        largestFolders;  // the folders (at most two levels deep) that weigh most in what ships, biggest first (at most 5)
    std::vector<ExportSize>
        webFiles;  // web export: every file of the zip with its raw and about-gzip size, biggest first; else empty
    std::uint64_t webBytes = 0;  // web export: their total, raw
    std::uint64_t webGzipBytes =
        0;  // web export: their total, about gzip (the deflate size of the zip plus the 18 bytes of a gzip frame)
    SecretScanResult secretScan;  // what the scan for secrets and source art found in the files that ship (a release
    // export with a secret stops before this; development exports list it as warnings too)
    ExportProtect
        protect;  // release export (desktop, web, Android, iOS) with export.protect encrypt or sign; inactive otherwise
    std::vector<std::string> nextSteps;  // what the user does next, in order
    std::vector<std::string> warnings;   // non-fatal problems
    // The size report as text lines (what `factoria export` prints): the largest folders and, for the web, the files and the download
    // time of the gzip total at 1, 5, 20 and 100 Mbit/s. Empty when there is nothing to say.
    std::vector<std::string> size_lines() const;
    Json to_json() const;
};

Result<ExportReport> export_project(const ExportOptions& options);

// What export_project would do, checked without writing anything: the same validation (platform, factoria.json, name,
// mainScene, reverse-DNS id), the desktop player or the mobile mode, and the output folder (outside the project, and
// either absent, empty or written by an earlier export). An error is the one
// export_project would return. The editor's Export window shows it for each platform before an export.
struct ExportPlan {
    std::string platform;   // normalized: linux | windows | macos | android | ios | visionos | web | playable
    std::string outputDir;  // absolute folder the export replaces: <out>/<game-slug>-<platform>
    std::string mode;       // android/ios: "prebuilt" or "source"; web: where the player comes from ("explicit",
                            // "package", "installed" or "build"); empty for desktop exports
    std::string format;     // the format the export would produce (see ExportOptions::format); empty when none
    std::string headset;    // android: the headset (see ExportReport::headset)
    std::string
        artifact;  // absolute path of the file the export would build (.apk / .aab / .AppImage / .msix / the web export's .zip); else empty
    AndroidToolchain toolchain;  // android apk/aab: the JDK and SDK the build would use, and where each was found
                                 // (problems stays empty: a missing one is the plan's error); else empty
    std::string player;  // desktop: the factoria_player that is copied into the export; web: its factoria_player.js
    bool live = false;   // ExportOptions::live; in the JSON only when true
    std::string appId;   // android/ios with live: the application / bundle id ("id" of factoria.json); in the JSON too
    std::vector<std::string> warnings;  // non-fatal problems found so far (the export's report repeats them)
    Json to_json() const;
};

Result<ExportPlan> plan_export(const ExportOptions& options);

// plan_export plus the scan for secrets an export with these options runs first (the plan's own output folder is left
// out, exactly as in export_project), on the same plan: what a `dryRun` reports. Writes nothing. `scan` is filled only when the plan succeeds (it is left as
// it was when the plan fails).
Result<ExportPlan> plan_export_with_scan(const ExportOptions& options, SecretScanResult& scan);

// Drops the results plan_export kept under ExportOptions::scriptCheckMaxAgeMs: the next plan reads the scripts. Call it when
// the project's files may have changed (a save, a reload, an export).
void forget_script_check();

// Normalizes "win"/"mac"/"osx"/"Linux" -> "windows"/"macos"/"linux"; "" if unknown.
std::string normalize_export_platform(const std::string& name);

// Registers command "project.export" (-> MCP tool project_export, `factoria call`, editor console, fa.call) for the
// project at `projectDir`. It runs export_project() and returns ExportReport::to_json(); with dryRun it runs
// plan_export() and returns ExportPlan::to_json().
void register_export_commands(CommandRegistry& registry, const std::string& projectDir);

// Folder of the running executable (factoria finds factoria_player there; the editor updates its files).
std::filesystem::path executable_dir();

}  // namespace fa
