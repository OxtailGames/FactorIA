// Platform settings of a game's export: the `icon` and `export` keys of factoria.json (committed with the game), the
// machine settings in ~/.factoria/export.json (never in a project), and the search for the Android toolchain.
// docs/EXPORTING.md ("Platform settings") describes the format; schemas/project.schema.json documents every field.
//
//   factoria.json                                   ~/.factoria/export.json (%USERPROFILE%\.factoria\export.json)
//   { "icon": "assets/icon.png",                    { "format": "factoria.export-config/1",
//     "export": {                                     "android": { "sdk": "/Users/me/Library/Android/sdk",
//       "macos":   { "category": "...", ... },                     "jdk": "/path/to/jdk",
//       "android": { "format": "aab", ... } } }                    "keystorePassword": "...", "keyPassword": "..." } }
//
// Everything here reads and writes files only (no child process runs), so it works the same on every host.
#pragma once

#include <cstdint>
#include <functional>
#include <map>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/compress.h"
#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/tooling/secret_scan.h"

namespace fa {

// ---------------------------------------------------------------------------
// factoria.json: "icon" and "export"
// ---------------------------------------------------------------------------

// export.windows.msix: what the Microsoft Store (Partner Center > Product identity) knows the app as, and the manifest texts.
// Empty = derived (see ProjectExportSettings::msix_*). The identity fields have no default: the Store assigns them.
struct WindowsMsixSettings {
    std::string identityName;  // Package/Identity/Name, e.g. "12345Studio.MyGame" (Partner Center); "" = not set
    std::string publisher;     // Package/Identity/Publisher, "CN=..." exactly as Partner Center shows it; "" = not set
    std::string publisherDisplayName;             // the publisher name players see; "" = not set
    std::string displayName;                      // "" = the game's name
    std::string description;                      // "" = the display name
    std::string backgroundColor = "transparent";  // tile background: "#RRGGBB" or "transparent"
    std::string
        version;  // "major.minor.build.revision"; "" = the project's "version" with revision 0 (1.2.3 -> 1.2.3.0)
    std::string minVersion = "10.0.17763.0";  // oldest Windows 10 build the package installs on (1809)
    std::vector<std::string>
        languages;  // resource languages (BCP 47, "en-us"); empty = localization.languages of the project, else en-us
    bool operator==(const WindowsMsixSettings&) const = default;
};

struct WindowsExportSettings {
    std::string icon;               // project-relative; "" = the project's `icon`
    std::string format = "folder";  // "folder" | "msix" (also writes <slug>-windows.msix next to the folder)
    WindowsMsixSettings msix;
    bool operator==(const WindowsExportSettings&) const = default;
};

struct MacosExportSettings {
    std::string icon;
    std::string category = "public.app-category.games";  // LSApplicationCategoryType
    std::string minimumSystemVersion = "11.0";           // LSMinimumSystemVersion, 11.0 or newer
    std::string copyright;                               // NSHumanReadableCopyright; "" = none
    std::string buildNumber;                             // CFBundleVersion; "" = the project's "version"
    bool usesNonExemptEncryption = false;                // ITSAppUsesNonExemptEncryption in Info.plist
    Json entitlements = Json::object();  // sandbox capabilities added to the Mac App Store signature (sign.macos)
    bool operator==(const MacosExportSettings&) const = default;
};

struct LinuxExportSettings {
    std::string icon;
    std::vector<std::string> categories = {"Game"};  // Categories= of the .desktop file
    // Ship the Vulkan variant of the player too (<exe> = factoria_player_vulkan, <exe>-gl = factoria_player), when one is
    // next to the player; false = only the GL player (docs/EXPORTING.md, "Desktop").
    bool vulkanPlayer = true;
    bool operator==(const LinuxExportSettings&) const = default;
};

struct AndroidAdaptiveIconSettings {
    std::string foreground;              // 108dp layer, project-relative; "" = the icon scaled into the safe zone
    std::string background = "#FFFFFF";  // "#RRGGBB", or the project-relative path of an image
    std::string monochrome;              // optional layer for Android 13 themed icons; "" = none
    bool operator==(const AndroidAdaptiveIconSettings&) const = default;
};

struct AndroidSigningSettings {
    std::string keystore;  // project-relative or absolute path of the keystore; "" = not set
    std::string alias;     // key alias inside the keystore
    bool operator==(const AndroidSigningSettings&) const = default;
};

struct AndroidExportSettings {
    std::string icon;
    std::string format = "apk";  // "apk" | "aab" | "gradle"
    AndroidAdaptiveIconSettings adaptiveIcon;
    int versionCode = 0;                   // 0 = derived from the project's "version" (1.2.3 -> 10203)
    int minSdk = 26;                       // 26 <= minSdk <= targetSdk
    int targetSdk = 36;                    // >= 26 (Google Play asks for the latest API level)
    std::vector<std::string> permissions;  // extra <uses-permission> names, "android.permission.VIBRATE"
    AndroidSigningSettings signing;
    // export.android.signingCerts: SHA-256 fingerprints (64 lower-case hex digits, no colons, in the order written, without
    // repeats) of the certificates besides the export's own that the app may be signed with, chiefly the app signing key
    // Google Play re-signs with (Play Console > Test and release > Setup > App signing). Normalised on read: "AA:BB:..."
    // becomes "aabb...".
    std::vector<std::string> signingCerts;
    // Ship the Vulkan variant (libfactoria_player_vulkan.so, the launcher activity) with the GL player as its fallback;
    // false = only the GL player (docs/EXPORTING.md, "Android").
    bool vulkanPlayer = true;
    // The headset the APK is made for: "" (phones and tablets, the default), "quest", "pico" or "androidxr". A headset
    // build has the manifest and, for "quest", the SDK levels that headset's shop asks for (docs/EXPORTING.md,
    // "Android headsets").
    std::string headset;
    bool operator==(const AndroidExportSettings&) const = default;
};

// The values of export.android.headset and of `factoria export --headset`: "none" (phones and tablets), "quest", "pico"
// and "androidxr".
const std::vector<std::string>& android_headsets();

// One required-reason API category of the privacy manifest (PrivacyInfo.xcprivacy) with the reason codes the app gives for
// it, e.g. {"DiskSpace", {"E174.1"}} (the NSPrivacyAccessedAPICategory prefix is left out).
struct IosPrivacyApi {
    std::string category;
    std::vector<std::string> reasons;
    bool operator==(const IosPrivacyApi&) const = default;
};

// One kind of data the app collects (NSPrivacyCollectedDataTypes).
struct IosPrivacyCollectedData {
    std::string type;       // "PurchaseHistory" (the NSPrivacyCollectedDataType... name without the prefix)
    bool linked = false;    // linked to the user's identity
    bool tracking = false;  // used to track the user
    std::vector<std::string>
        purposes;  // "AppFunctionality" (the NSPrivacyCollectedDataTypePurpose... names without the prefix)
    bool operator==(const IosPrivacyCollectedData&) const = default;
};

// export.ios.privacy: what a game or its plugins add to the privacy manifest. The engine's own required-reason APIs are
// always declared (ios_engine_privacy_apis in fa/tooling/ios_privacy.h); nothing is collected and nothing tracks unless
// these say so.
struct IosPrivacySettings {
    bool tracking = false;                     // NSPrivacyTracking
    std::vector<std::string> trackingDomains;  // NSPrivacyTrackingDomains (what tracking needs)
    std::vector<IosPrivacyApi> accessedApis;   // added to (merged with) the engine's
    std::vector<IosPrivacyCollectedData> collectedData;
    bool operator==(const IosPrivacySettings&) const = default;
};

struct IosExportSettings {
    std::string icon;
    std::string iconBackground = "#FFFFFF";  // "#RRGGBB": the App Store icon cannot be transparent
    std::string teamId;                      // development team, 10 letters/digits; "" = FA_IOS_DEVELOPMENT_TEAM
    std::string buildNumber;                 // CFBundleVersion; "" = the project's "version"
    bool usesNonExemptEncryption = false;    // ITSAppUsesNonExemptEncryption in Info.plist
    IosPrivacySettings privacy;
    bool operator==(const IosExportSettings&) const = default;
};

// export.visionos (Apple Vision Pro); the rest of that export's settings are export.ios's. Edited in factoria.json only:
// save_export_settings leaves it as it is.
struct VisionosExportSettings {
    std::string immersion = "full";  // "full" | "mixed": the immersive space of a game for the headset
    // The sentences of the system's permission sheets, for a game that uses each thing; "" = the engine's, in English.
    std::string handsPurpose;        // NSHandsTrackingUsageDescription
    std::string roomPurpose;         // NSWorldSensingUsageDescription: the room, anchors and the light
    std::string controllersPurpose;  // NSAccessoryTrackingUsageDescription
    bool operator==(const VisionosExportSettings&) const = default;
};

// export.pack of factoria.json: how a --release export (desktop and web) builds game.pak (fa/core/pack.h,
// docs/exporting/EXPORTING_DESKTOP.md, "Release build"). Edited in factoria.json only: save_export_settings leaves it as it is.
struct PackExportSettings {
    // File extension (lower case, with the dot: ".json") -> the codec its files are packed with, over the engine's
    // default for that type (fa::pack_default_codec: store for PNG, Ogg and other compressed formats, zstd for fonts
    // and text, lz4 for the rest). A compressed block that saves too little is stored as it is anyway.
    std::map<std::string, Codec> codecs;
    // True: the files go into the pack in the order the game first read them in play sessions (the editor's Play,
    // `factoria run`, play.auto record it in .factoria/cache/load-order.json); false, or nothing recorded: by path.
    bool useLoadOrder = true;
    // export.pack.codec: "auto" (default) keeps the choice above per file type; "lz4", "zstd" or "gdeflate" packs every
    // file the default would compress with that codec instead (files stored by default, and extensions named in
    // `codecs`, keep theirs). With "auto", a Windows export with `directStorage` on packs those files as "gdeflate", the
    // stream DirectStorage 1.1 decompresses on the GPU.
    std::string codec = "auto";
    // export.pack.directStorage: the "auto" codec above, and a Windows release export copies the DirectStorage DLLs
    // `setup directstorage` installed next to the game (a warning when they are not installed), whose pack reader then
    // reads its gdeflate files through DirectStorage (docs/design/ARCHITECTURE_FILES.md, "DirectStorage"). Default off.
    bool directStorage = false;
    // export.pack.vendorSdks: which vendor SDKs (`setup streamline | xess | fidelityfx`: NVIDIA Streamline, Intel XeSS, AMD
    // FidelityFX) a Windows export copies next to the game, with their license texts in licenses/<id>/. "auto" (default)
    // ships each installed SDK the project's render settings can use (render.upscaler, render.frameGeneration and
    // render.latency modes in factoria.json) and says in the export report when one is not installed; "none" ships none;
    // "list" ships exactly `vendorSdkIds` and fails when one is not installed. Other platforms ship nothing.
    std::string vendorSdks = "auto";
    std::vector<std::string> vendorSdkIds;  // vendorSdks == "list": the ids, in the order written, without repeats
    bool operator==(const PackExportSettings&) const = default;
};

// export.protect of factoria.json: what a --release export does to game.pak and the player (desktop, web, Android and
// iOS: on the two phones the keys reach the player through the app's build). Edited in factoria.json only:
// save_export_settings leaves it as it is. A development export (no --release) never encrypts or signs, whatever this
// says.
struct ProtectExportSettings {
    // true: game.pak is encrypted (ChaCha20-Poly1305 with the project's pack key) and the key is patched, masked, into the
    // player slot of the exported executable.
    bool encrypt = false;
    // true: game.pak is signed with the project's signing key and the player carries the public key and runs only packs
    // that key signed. Unset (the default) means true for a release export.
    std::optional<bool> sign;
    bool sign_for(bool release) const { return release && sign.value_or(true); }
    bool encrypt_for(bool release) const { return release && encrypt; }
    bool operator==(const ProtectExportSettings&) const = default;
};

// export.steam of factoria.json: how the game finds out it runs under Steam (docs/exporting/EXPORTING_STORES.md, "Steam").
struct SteamExportSettings {
    // The game's Steam app id (Steamworks > your app > the number in the store page URL), 1 to 4294967295. Unset = none.
    std::optional<std::uint32_t> app_id;
    // Unset (the default) means true for a --release export that ships the engine's Steam plugin (see
    // project_ships_steam_plugin) and has an app_id: the game then restarts through Steam when started outside it,
    // instead of running without the store. Without an app_id the default is off (the export warns). false turns it
    // off; true asks for it (needs app_id: the parser refuses it without one).
    std::optional<bool> require_steam;
    // Whether `require_steam` is on for an export: `release` is the --release flag, `ships_steam_plugin` the answer of
    // project_ships_steam_plugin for the exported platform. A development export never requires Steam, whatever this says.
    bool require_steam_for(bool release, bool ships_steam_plugin) const {
        return release && ships_steam_plugin && require_steam.value_or(app_id.has_value());
    }
    bool operator==(const SteamExportSettings&) const = default;
};

// export.web.xr of factoria.json: the headset session of a web export (docs/XR.md, "On the web"). What is not set
// keeps the player's own choice. The player reads it with fa::web_xr_rules (fa/core/web_host.h).
struct WebXrExportSettings {
    std::string mode;                        // "vr" (the default) or "ar"
    std::string buttonText;                  // the words of the page's button ("Enter VR", or "Enter AR")
    std::string buttonKey;                   // a key of the project's translations for them
    std::string buttonColor;                 // CSS colour of its words
    std::string buttonBackground;            // CSS colour behind them
    std::string buttonPosition;              // "bottom" (the default) or "center"
    std::optional<double> framebufferScale;  // 0.25 to 2: times the size the browser recommends
    std::optional<double> foveation;         // 0 to 1: how much the edges of each eye lose
    bool operator==(const WebXrExportSettings&) const = default;
};

// export.web of factoria.json: where a web export may run (docs/exporting/EXPORTING_WEB.md, "Where the game may run").
struct WebExportSettings {
    // Hosts the player runs on, each an exact host ("example.com", "games.example.com:8080") or "*.example.com" (any
    // subdomain; fa::web_host_allowed in fa/core/web_host.h has the matching rules). Empty (the default) = any host.
    std::vector<std::string> allowedHosts;
    // The page the player sends people to when it runs on another host: an https URL (http only on localhost, 127.0.0.1 or
    // [::1]). "" = the player shows a message that names only the address it runs on (never the allowed hosts).
    std::string fallbackUrl;
    // Origins that may frame the page ("https://itch.io", "https://*.itch.zone"); written as the frame-ancestors of the
    // host headers the export generates. Empty (the default) = only the page's own origin ('self').
    std::vector<std::string> frameAncestors;
    WebXrExportSettings xr;
    bool operator==(const WebExportSettings&) const = default;
};

// export.meshes (M88): what the export does to the glTF models it ships (docs/exporting/EXPORTING_CONTENTS.md, "Meshes"). Each
// of the two steps is "auto" (decided by the platform), "on" or "off"; a model's import settings in assets.json can override both
// for that file ({"import": {"quantize": "off"}}).
struct MeshExportSettings {
    // KHR_mesh_quantization: positions, normals, UVs, colours and weights as normalised integers. auto: android, ios and web.
    std::string quantize = "auto";
    // EXT_meshopt_compression: vertex and index streams through the meshoptimizer codecs (lossless). auto: every platform.
    std::string compress = "auto";
    bool operator==(const MeshExportSettings&) const = default;
};

// "auto" | "on" | "off" for `platform` ("windows" | "macos" | "linux" | "android" | "ios" | "web"): `quantize` picks the
// quantising step, else the compressing one. `mode` is what the settings or an assets.json override said.
bool mesh_step_enabled(const std::string& mode, bool quantizeStep, const std::string& platform);

struct ProjectSettings;  // fa/runtime/project.h

// True when the export of `platform` ("windows" | "macos" | "linux" | ...) ships the engine's Steam plugin: factoria.json
// declares a plugin (plugins.<name>) that the engine loads on `platform` (ProjectSettings::plugin_platforms: its own
// "platforms", else the project's, else every platform but web) and either is named "steam" (what
// `platform.add_backend {"backend": "steam"}` creates) or has the Steam plugin's own source, src/steam_loader.cpp, in its
// folder (a copy of platforms/plugins/steam under another name or path). Only the three desktop platforms can ship it;
// any other platform answers false. A plugin folder that cannot be resolved counts as not recognised by its files.
// `shippedPlugins`, when given, are the names of the plugins the export really copies (a plugin whose build is missing
// is left out with allowMissingPlugins): one that is not in it does not count. `projectDir` is a native path.
bool project_ships_steam_plugin(const std::string& projectDir, const ProjectSettings& project,
                                const std::string& platform, const std::vector<std::string>* shippedPlugins = nullptr);

// What `icon` and `export` of factoria.json say, with every default filled in. Fields that are "derived" when empty
// (Android versionCode, iOS and macOS buildNumber) stay empty/0 so that saving does not freeze them; use the helpers below.
struct ProjectExportSettings {
    std::string icon;  // the icon of every platform that has no icon of its own; "" = none
    bool scriptBytecode =
        true;  // export.scriptBytecode: a --release desktop export compiles the .js files to QuickJS bytecode
               // inside the game pack (false: plain source in the pack). No other export reads it
    // export.scriptDebugInfo: keep the file names and line tables in the compiled scripts of a release export (true), or
    // strip them and write a script map beside the export (false). Unset (the default) means false for a --release export,
    // which is the only one that compiles scripts; development exports ship the source and always have both. Read it with
    // script_debug_info(release).
    std::optional<bool> scriptDebugInfo;
    bool script_debug_info(bool release) const { return scriptDebugInfo.value_or(!release); }
    // export.keepAssetSource: false (the default) = an export strips the embedded source (fa/tooling/asset_source.h: who
    // made the file, its licence, its recipe) from the files it ships; true keeps it. The assets.json of the project is
    // never touched. The strip itself lands in the same version as this setting.
    bool keepAssetSource = false;
    // export.licenseCheck: what an export does with the licences of the assets (assets.check_licenses, the game counted as
    // sold): "error" (the default) stops the export on a licence that forbids a game that is sold (a non-commercial one) and
    // lists the assets; "warn" reports those as warnings and goes on; "off" does not check. A missing record or licence, an
    // unclear text and the share-alike and no-derivatives notes are warnings in every mode but "off". The valid values are
    // license_check_modes().
    std::string licenseCheck = "error";
    // export.rayTracingShaders: whether an export ships each custom material's surface() as the compute shader of a ray
    // hit. "auto" (the default): when render.rayTracing.enabled is on, or something that ships can turn it on (a file that
    // names ray_tracing, a native plugin); "on": always; "off": never, and those materials show their constants at hits.
    std::string rayTracingShaders = "auto";
    std::vector<std::string> exclude;  // export.exclude: project-relative globs ('*', '**', '?') no export ships
    std::vector<SecretScanAllow>
        secretScanAllow;            // export.secretScan.allow: findings of the secret scan accepted as not secret
    PackExportSettings pack;        // export.pack: the codecs and the file order of game.pak
    ProtectExportSettings protect;  // export.protect: encrypt and sign game.pak of a release export
    SteamExportSettings steam;      // export.steam: the app id and whether a release export requires Steam
    WebExportSettings web;          // export.web: the hosts a web export may run on
    MeshExportSettings meshes;      // export.meshes: quantise and compress the glTF models of every export
    WindowsExportSettings windows;
    MacosExportSettings macos;
    LinuxExportSettings linux;
    AndroidExportSettings android;
    IosExportSettings ios;
    VisionosExportSettings visionos;
    std::string projectVersion;  // "version" of factoria.json as read (not written back); derived defaults use it
    std::vector<std::string> projectLanguages;  // localization.languages of factoria.json as read (not written back)

    // The icon of `platform` ("windows" | "macos" | "linux" | "android" | "ios"): its own, else `icon`, else "".
    std::string icon_for(const std::string& platform) const;
    // android.versionCode when set, else android_version_code(projectVersion).
    int android_version_code() const;
    // ios.buildNumber when set, else projectVersion.
    std::string ios_build_number() const;
    // windows.msix.version when set, else projectVersion with a 0 revision ("1.2.3" -> "1.2.3.0", "2" -> "2.0.0.0").
    std::string msix_version() const;
    // windows.msix.languages when set, else projectLanguages, else {"en-us"} (lower case, as the manifest wants them).
    std::vector<std::string> msix_languages() const;
    // macos.buildNumber when set, else projectVersion.
    std::string macos_build_number() const;
};

// The three values of export.licenseCheck, in the order the docs list them.
const std::vector<std::string>& license_check_modes();

// True for "a.b.c.d": four whole numbers from 0 to 65535 (an MSIX package version, a Windows build number).
bool is_msix_version(const std::string& v);

// "1.2.3" -> 10203 (major * 10000 + minor * 100 + patch, each part capped at 99, at least 1): the Android versionCode
// derived from a game version.
int android_version_code_from(const std::string& version);

// One problem found in `icon` / `export` of a factoria.json.
struct ExportSettingsIssue {
    std::string pointer;  // JSON pointer inside factoria.json: "/export/android/minSdk"
    std::string message;
    std::string hint;
    std::string to_string() const;  // "factoria.json#/export/android/minSdk: message (hint: ...)"
};

struct ExportSettingsParse {
    ProjectExportSettings settings;             // what could be read; an invalid field keeps its default
    std::vector<ExportSettingsIssue> errors;    // wrong type or value: the export cannot trust the file
    std::vector<ExportSettingsIssue> warnings;  // unknown keys (with "did you mean"), not harmful
};

// Reads `icon` and `export` from the parsed factoria.json. Pure: it looks at no file (a missing icon file is reported
// by validate_project / load_icon_image). Every problem is collected, none stops the reading.
ExportSettingsParse parse_export_settings(const Json& projectJson);

// Reads <projectDir>/factoria.json. The Error is the first problem (message with the file and JSON pointer, hint with
// the fix; "N more" when there are several); warnings (unknown keys...) are appended to `warnings` as one line each.
Result<ProjectExportSettings> load_export_settings(const std::string& projectDir,
                                                   std::vector<std::string>* warnings = nullptr);

// Writes `icon` and `export` back into <projectDir>/factoria.json and nothing else: the file is patched in place, so
// every other key, the key order, the indentation, the array style and the line endings stay as they are. Only the
// fields that differ from what the file says now are touched; one equal to its default is removed instead of written,
// and an empty platform object (or `export`) disappears. Unknown keys inside `export` are kept. Returns an Error when
// factoria.json is missing or is not a JSON object.
Result<void> save_export_settings(const std::string& projectDir, const ProjectExportSettings& settings);

// ---------------------------------------------------------------------------
// Machine settings: ~/.factoria/export.json
// ---------------------------------------------------------------------------

using ExportEnvLookup = std::function<std::string(const std::string& name)>;  // "" when the variable is unset
ExportEnvLookup system_export_env();                                          // reads the process environment

struct MachineExportConfig {
    std::string androidSdk;               // "" = look for it (find_android_toolchain)
    std::string androidJdk;               // "" = look for it
    std::string androidKeystorePassword;  // "" = not stored here (FACTORIA_ANDROID_KEYSTORE_PASSWORD still applies)
    std::string androidKeyPassword;       // "" = the keystore password
    std::string sourcePath;               // the file it was read from ("" when there is none)
    std::vector<std::string> warnings;    // e.g. a file with passwords that other users can read
};

// $FACTORIA_EXPORT_CONFIG when set; else $FACTORIA_HOME/export.json when that is set; else <HOME>/.factoria/export.json
// (%USERPROFILE%\.factoria\export.json on Windows); else ".factoria/export.json".
std::string machine_export_config_path(const ExportEnvLookup& env = system_export_env());

// An external tool found the same way everywhere (store uploaders, ffmpeg): the environment variable `envVar` (the
// executable or the folder that holds it), else the "publish" object of the machine settings (`configKey`), else PATH.
struct MachineTool {
    std::string label;                  // starts every message: "publish.steam", "ffmpeg"
    std::string tool;                   // the name in messages: "steamcmd"
    std::string envVar;                 // FACTORIA_STEAMCMD
    std::string configKey;              // "steamcmd" in {"publish": {...}} of export.json
    std::vector<std::string> exeNames;  // looked up on PATH and inside a folder (".exe" etc. added on Windows)
    std::string download;               // where to get it, for the error
};
struct MachineToolFound {
    std::string path;
    std::string from;  // the variable name, "export.json" or "PATH"
};
// A variable or a config entry that points at nothing is an error that says so (no fall-through to PATH); so is a tool
// found nowhere: the message names the download page, the variable and the key. `configPath` "" = machine_export_config_path(env).
Result<MachineToolFound> find_machine_tool(const MachineTool& tool, const ExportEnvLookup& env = system_export_env(),
                                           const std::string& configPath = {});
// The ffmpeg that turns a recorded .avi into an .mp4 (`factoria run --record-video x.mp4`): FACTORIA_FFMPEG, "ffmpeg" in "publish",
// PATH, then the copy `factoria setup ffmpeg` installs (`installedPath`; "" = <factoria home>/tools/ffmpeg/<release>/ffmpeg).
Result<MachineToolFound> find_ffmpeg(const ExportEnvLookup& env = system_export_env(),
                                     const std::string& configPath = {}, const std::string& installedPath = {});

// A missing file is not an error (defaults come back). Unreadable JSON, a wrong "format" or a value of the wrong
// type is, naming the file and the key. `path` "" = machine_export_config_path().
Result<MachineExportConfig> load_machine_export_config(const std::string& path = {});

// Writes the file (folders created, owner-only permissions on Unix because it can hold passwords). Keys this version
// does not know are kept; empty values are removed.
Result<void> save_machine_export_config(const MachineExportConfig& config, const std::string& path = {});

// The Android signing passwords: environment variables win over the file.
struct AndroidSigningSecrets {
    std::string keystorePassword;      // FACTORIA_ANDROID_KEYSTORE_PASSWORD, else the file
    std::string keyPassword;           // FACTORIA_ANDROID_KEY_PASSWORD, else the file, else the keystore password
    std::string keystorePasswordFrom;  // "FACTORIA_ANDROID_KEYSTORE_PASSWORD" | "export.json" | "" (not set)
    std::string keyPasswordFrom;       // "FACTORIA_ANDROID_KEY_PASSWORD" | "export.json" | "keystore password" | ""
};
AndroidSigningSecrets resolve_android_signing_secrets(const MachineExportConfig& config,
                                                      const ExportEnvLookup& env = system_export_env());

// ---------------------------------------------------------------------------
// Android toolchain (JDK + SDK), found by looking at folders only
// ---------------------------------------------------------------------------

struct AndroidToolchain {
    std::string jdk;      // folder that holds bin/java (JAVA_HOME style); "" when none was found
    std::string jdkFrom;  // "config" | "JAVA_HOME" | "FactorIA" | "Android Studio" | "Unity Hub"
    int jdkMajor = 0;     // 17 for "17.0.9", read from <jdk>/release; 0 when unknown
    std::string sdk;      // folder of the Android SDK; "" when none was found
    std::string
        sdkFrom;  // "config" | "ANDROID_HOME" | "ANDROID_SDK_ROOT" | "FactorIA" | "default location" | "Unity Hub"
    std::vector<std::string> problems;  // what blocks a build, each saying what is missing and how to fix it
    std::vector<std::string> warnings;  // worth knowing (a configured folder that was skipped, licenses not accepted)

    bool ok() const { return problems.empty(); }
    Json to_json() const;
};

// Where to look. Each candidate is a folder, or a pattern whose path segments may be "*" (Unity Hub keeps one folder
// per editor version: the matches are tried newest version first). Candidates are tried in order after the
// configured folder and JAVA_HOME / ANDROID_HOME / ANDROID_SDK_ROOT; `from` is what AndroidToolchain::jdkFrom says.
struct AndroidToolchainCandidate {
    std::string path;
    std::string from;
};
struct AndroidToolchainSearch {
    ExportEnvLookup env = system_export_env();
    std::vector<AndroidToolchainCandidate> jdk;
    std::vector<AndroidToolchainCandidate> sdk;
};

// The usual places on this OS: what `factoria setup android` installs (<factoria home>/android/jdk and /sdk, `from`
// "FactorIA", first), Android Studio's bundled JDK and Unity Hub's Android JDK; the SDK folders of Android Studio
// (~/Library/Android/sdk, %LOCALAPPDATA%\Android\Sdk, ~/Android/Sdk) and Unity Hub.
AndroidToolchainSearch default_android_toolchain_search(const ExportEnvLookup& env = system_export_env());

// JDK: the folder of `config`, else JAVA_HOME, else the candidates. SDK: the folder of `config`, else ANDROID_HOME,
// else ANDROID_SDK_ROOT, else the candidates. A JDK needs bin/java and bin/javac and Java 17 or newer (the major
// version comes from <jdk>/release); a folder is an SDK when it has platform-tools/, platforms/ or licenses/. The
// first folder that qualifies wins; one that was configured but does not qualify is skipped with a warning. When
// nothing qualifies, `problems` says what is missing and where to set the path (Platform settings > Android in the
// editor, ~/.factoria/export.json, or the environment variable).
AndroidToolchain find_android_toolchain(const MachineExportConfig& config, const AndroidToolchainSearch& search);
inline AndroidToolchain find_android_toolchain(const MachineExportConfig& config) {
    return find_android_toolchain(config, default_android_toolchain_search());
}

// Major version of the Java in `jdkDir` from its `release` file (JAVA_VERSION="17.0.9" -> 17, "1.8.0_392" -> 8); 0 when
// the file is missing or has no version.
int jdk_major_version(const std::string& jdkDir);

}  // namespace fa
