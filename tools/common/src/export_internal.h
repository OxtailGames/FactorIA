// Private declarations shared by export.cpp, export_desktop.cpp, export_android.cpp and export_ios.cpp.
//
//   export.cpp          planning, the report, project loading, the command, and the helpers below marked "(export.cpp)"
//   export_desktop.cpp  linux / windows / macos
//   export_android.cpp  the Android Gradle project
//   export_ios.cpp      the iOS project and build_ios.sh
//   export_assets.cpp   the asset steps every export runs before copying the game (assets.json import settings):
//   export_textures.cpp   texture compression and atlases
//   export_audio.cpp      audio conversion and loudness
//   export_shaders.cpp    the compiled shaders of custom materials
//
// Nothing here is part of the fa_tooling API (that is fa/tooling/export.h).
#pragma once

#include <filesystem>
#include <fstream>
#include <map>
#include <optional>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "fa/core/fs.h"  // os_path
#include "fa/core/image.h"
#include "fa/core/pack.h"
#include "fa/core/strings.h"  // replace_all
#include "fa/core/types.h"
#include "fa/runtime/plugins.h"
#include "fa/services/network.h"
#include "fa/tooling/export.h"
#include "fa/tooling/export_settings.h"
#include "fa/tooling/icons.h"
#include "fa/tooling/project_keys.h"
#include "fa/tooling/secret_scan.h"
#include "util.h"

namespace fa::export_detail {

namespace stdfs = std::filesystem;

constexpr int kAtlasPadding = 2;  // pixels around each packed texture, filled by repeating its edge pixels
// Draws `m` at (x, y) of `page` with `pad` pixels of its own edge repeated around it (export_textures.cpp).
void blit_extruded(Image& page, const Image& m, int x, int y, int pad = kAtlasPadding);

// Every file system call on the output folder goes through fs::os_path: an export lands deep (a macOS .app nests four
// folders), and Windows refuses paths over MAX_PATH without its \\?\ prefix (docs/EXPORTING.md, "Long paths on Windows").
using fs::os_path;
using tooling_detail::read_file;
using tooling_detail::slugify;
using tooling_detail::write_file;

inline Error err(std::string message, std::string hint = {}) { return Error{std::move(message), std::move(hint)}; }

inline std::string generic(const stdfs::path& p) { return p.generic_string(); }

// ---- project -----------------------------------------------------------------------------------------

// factoria.json of the project in `dir` as it is (discarded when it does not parse).
inline Json load_project_json(const stdfs::path& dir) {
    std::ifstream file(os_path(dir / "factoria.json"), std::ios::binary);
    return Json::parse(file, nullptr, false);
}

// factoria.json "network" of the project in `dir`; nothing declared when it is missing or has errors (validate says why).
inline NetworkPolicy project_network(const stdfs::path& dir) {
    const Json doc = load_project_json(dir);
    const NetworkParse parsed = parse_network(doc.is_object() && doc.contains(kNetworkKey) ? doc[kNetworkKey] : Json());
    return parsed.ok() ? parsed.policy : NetworkPolicy{};
}

// What an Apple system tells the player when a game with network.lan first looks on the local network.
inline std::string local_network_reason(const NetworkPolicy& network) {
    return network.lanPurpose.empty() ? "Finds players of this game on your local network." : network.lanPurpose;
}

struct Project {
    stdfs::path dir;
    std::string name, id, version = "0.1.0", orientation = "landscape", feedbackFile = "ENGINE_FEEDBACK.json";
    std::string mainScene = "scenes/main.scene.json";
    std::vector<std::string> platforms;
    bool hasPlatformsField = false;
    std::vector<std::string> serverKeep;  // net.server.keep: what a server export ships whole (export_server.cpp)
    ProjectExportSettings settings;  // `icon` and `export` of factoria.json (load_export_settings), defaults filled in
    struct Plugin {
        std::string name;
        stdfs::path build;  // <plugin folder>/<platform> (plugin_build): what the export copies or links
    };
    std::vector<std::string>
        pluginsLeftOut;           // allowMissingPlugins: the plugins whose build for this platform is missing
    std::vector<Plugin> plugins;  // the native plugins of the platform being exported
    // The pack of this export carries the engine's Steam plugin (project_ships_steam_plugin over `plugins`, so a plugin left out
    // with allowMissingPlugins does not count) and whether the game requires Steam (export.steam.requireSteam resolved for
    // --release, the app id and the plugin). stage_steam_settings writes both into the pack's factoria.json.
    bool shipsSteamPlugin = false;
    bool requireSteam = false;
    std::vector<stdfs::path> pluginFolders;  // every plugin's folder: the ones inside the project stay out of game/
    // Shipped path -> the file copy_game copies instead of <dir>/<path>: what the asset steps converted (export_assets.cpp).
    std::map<std::string, stdfs::path> staged;
    // A windows export: the vendor SDKs (`setup streamline | xess | fidelityfx`) whose DLLs and license texts it copies
    // next to the executable, from export.pack.vendorSdks (resolve_vendor_sdks, export.cpp); empty for other platforms.
    std::vector<std::string> vendorSdks;
    // "auto" only: the SDKs the render settings can use that are not installed here (id, what asked for it).
    std::vector<std::pair<std::string, std::string>> vendorSdksMissing;
};

// ---- helpers (export.cpp) -----------------------------------------------------------------------------

// The values of ExportOptions::format / export.android.format: "apk", "aab", "gradle" (lower case).
const std::vector<std::string>& export_formats();
bool is_export_format(const std::string& format);
// Every value `format` of project.export accepts: the Android ones, "appimage" (linux), "msix" (windows) and "folder" (the
// default of linux and windows).
const std::vector<std::string>& all_export_formats();

std::string host_platform();  // linux | windows | macos: the machine running factoria
std::string xml_escape(const std::string& s, bool androidString = false);
std::string sh_quote(const std::string& s);

// (export.cpp) The project-relative files (forward slashes, sorted) an export ships from the project at `dir`: everything but
// the hidden files and folders, build/, tests/, tools/, types/... project.validate weighs them.
std::vector<std::string> list_game_files(const stdfs::path& dir, const std::string& feedbackFile);
// What an export of `p` ships (collect_game_files: export.exclude, dot names, autoplay.js and the dev-only folders are left out),
// project-relative, forward slashes, sorted; `outDirAbs` and earlier exports inside the project are left out too.
std::vector<std::string> shipped_files(const Project& p, const stdfs::path& outDirAbs);
// How many times the export's check of the scripts' fa.call names has read the scripts in this process (tests: a plan that
// reuses the result of an earlier one does not count).
std::uint64_t script_check_scans();
// How many times check_playable_features really read the game for a plan or export (the editor's repeated plans reuse the last result).
std::uint64_t playable_check_runs();

// (export_textures.cpp) The warning for textures that cannot be GPU-compressed (sides not multiples of 4), shared by the
// export and `factoria validate`. texture_block_compressed: false when a texture of this size, with the import settings of
// `manifest` (assets.json), would ship uncompressed for that reason (not in an atlas, compression not "none").
std::string not_block_sized_message(const std::vector<std::string>& paths);
bool texture_block_compressed(const Json& manifest, const std::string& path, int width, int height);

// Copies the project files `files` (project-relative) into `dest`, keeping their paths. A file in p.staged is copied from
// there instead.
Result<void> copy_game(const Project& p, const std::vector<std::string>& files, const stdfs::path& dest);
// net::kDataHashFile next to them, the hash of the whole project: what an export leaves out (export.exclude) must not make
// a match take the exported game for another one. Not in a --live export, whose files change while it runs.
Result<void> write_data_hash(const Project& p, const stdfs::path& dest);
// Writes a text file (creating its folders); `executable` also sets the exec bits.
Result<void> write_text(const stdfs::path& path, const std::string& text, bool executable = false);
// A version name that is safe in a Gradle / Xcode setting.
std::string safe_version_name(const std::string& v);

// (export.cpp) The icon of `platform` (settings.icon_for) decoded as a square image; an empty Image when no icon is set.
// A missing or undecodable file is an Error (it names factoria.json and the JSON pointer); what load_icon_image warns
// about (not square, smaller than 512 px) is appended to `warnings`.
Result<Image> load_platform_icon(const Project& p, const std::string& platform, std::vector<std::string>& warnings);

// ---- mobile: prebuilt players or the engine source ------------------------------------------------
//
// Android and iOS exports run in one of two modes (ExportReport::mode, docs/EXPORTING.md has the rule):
//   prebuilt : the engine runtime is the ready-made player the FactorIA download carries in <factoria dir>/mobile/
//              (android/jniLibs/<abi>/libfactoria_player.so, ios/{iphoneos,iphonesimulator}/*.a); the project
//              templates come from this binary (platforms/ is embedded like docs/ and templates/).
//   source   : the engine is compiled from a source checkout, with that checkout's templates (engine developers).

inline constexpr const char* kAndroidAbis[] = {
    "arm64-v8a", "x86_64"};  // what the release workflow builds (= abiFilters in the template)
inline constexpr const char* kIosSlices[] = {"iphoneos", "iphonesimulator"};
inline constexpr const char* kIosMarkerLib =
    "libfactoria_player_main.a";  // the player's own archive, next to the engine ones

// The development player of a live export (docs/LIVE_EDITS.md) in the prebuilt players: <libs>/jniLibs/<abi>/
// kAndroidDevLib, and on iOS <libs>/<slice>/kIosDevDir/ holds kIosDevLibs, linked instead of kIosMarkerLib.
inline constexpr const char* kAndroidDevLib = "libfactoria_player_dev.so";
inline constexpr const char* kIosDevDir = "dev";
inline constexpr const char* kIosDevLibs[] = {"libfactoria_player_main_dev.a", "libfa_live.a"};

// The native libraries of an Android export and the one its launcher activity loads. With the Vulkan variant
// (export.android.vulkanPlayer, and in prebuilt mode only when every ABI has it) the launcher loads
// libfactoria_player_vulkan.so and the GL player runs in factoria.engine.GlActivity (process ":gl") when Vulkan cannot
// start; without it the launcher loads libfactoria_player.so, as before. Pure: the tests check both.
struct AndroidPlayerLibs {
    std::string launcher;           // android.app.lib_name of the launcher activity
    std::vector<std::string> libs;  // "libfactoria_player.so" (+ "libfactoria_player_vulkan.so")
    bool vulkan = false;
};
// `live`: the development player alone (OpenGL only), whatever `vulkan` says.
AndroidPlayerLibs android_player_libs(bool vulkan, bool live = false);
inline constexpr const char* kAndroidVulkanLib = "libfactoria_player_vulkan.so";
// Every ABI of a prebuilt players folder has the Vulkan variant (<libs>/jniLibs/<abi>/kAndroidVulkanLib).
bool android_vulkan_libs_present(const stdfs::path& libs);

struct MobileSetup {
    bool prebuilt = false;
    stdfs::path engine;  // source: the engine checkout
    stdfs::path libs;    // prebuilt: <mobile dir>/<android|ios>
};

struct TemplateFile {
    std::string rel;  // path inside the template folder, forward slashes
    std::string data;
};

// (export.cpp) The files of the project template platforms/<dir>: from the engine checkout in source mode, from this
// binary otherwise.
Result<std::vector<TemplateFile>> load_templates(const MobileSetup& m, const std::string& dir);
// (export.cpp) Keeps or drops the {{#source}} ... {{/source}} sections of a template for the mode.
Result<std::string> select_sections(const std::string& text, bool source, const std::string& where);

// ---- release protection (export_protect.cpp) --------------------------------------------------------

// What export.protect asks of a release export, with the keys it needs (found or made in the key store, or taken from the
// environment). Not active for a development export, whatever export.protect says.
struct ExportProtection {
    bool encrypt = false;
    bool sign = false;
    ProjectKeys keys;
    // File name of each player file of the export -> its SHA-256, filled by record_player_hashes; pack_game writes it into a signed
    // pack as kPlayerHashFile (fa/core/integrity.h).
    std::map<std::string, std::string> playerHashes;
    // The SHA-256 of the certificate(s) an Android app is meant to be signed with (android_signing_certs); pack_game writes them
    // into a signed pack as kSigningCertFile (fa/core/integrity.h). Empty = nothing recorded.
    std::vector<std::string> signingCerts;
    // `storage.encryptionSecret` of the project, when it has one: it goes into the player slot (every platform) and leaves the
    // factoria.json of the pack (export_project stages a copy without it). Filled by prepare_protection.
    std::optional<std::string> storageSecret;
    bool active() const { return encrypt || sign; }
};
// The protection of this export: ensure_project_keys when it is on (a teaching Error when the keys cannot be had), and
// report.protect (encrypted, signed, keyId, keysCreated) filled in. Inactive without options.release.
Result<ExportProtection> prepare_protection(const ExportOptions& options, const Project& p, ExportReport& report);
// True when a release export of `p` puts the storage secret into the player slot and takes it out of the shipped factoria.json:
// options.release, export.protect active, and a storage.encryptionSecret in factoria.json.
bool storage_secret_leaves_pack(const ExportOptions& options, const Project& p);
// Stages (p.staged) a copy of factoria.json without storage.encryptionSecret, in .factoria/export-cache/<platform>/. The project's
// own file is never changed. Call it only when storage_secret_leaves_pack() and after prepare_game_assets.
Result<void> stage_storage_secret_strip(Project& p, const std::string& platform);
// (export_protect.cpp) Stages (p.staged) a copy of factoria.json whose export.steam holds what the export resolved:
// "requireSteam" true or false (p.requireSteam: the default of a --release export that ships the Steam plugin, the
// project's explicit value, always false in a development export) and "appId" when the project has one, so the player
// and the Steam plugin never work the default out. Starts from the copy already staged (the storage secret strip), else
// from the project's file; the project's own file is never changed. Does nothing when the pack has no Steam plugin
// (p.shipsSteamPlugin false). Call it after stage_storage_secret_strip.
Result<void> stage_steam_settings(Project& p, const std::string& platform);
// (export_protect.cpp) When a scene or a prefab of `files` has Networked.predict true and factoria.json says nothing
// of "network".prediction, stages (p.staged) a copy of factoria.json that sets it true: phones and the web copy the
// scripts' memory, which prediction needs, only when asked. Call it last of the three.
Result<void> stage_network_prediction(Project& p, const std::vector<std::string>& files, const std::string& platform);
// The secret scan reads the project's factoria.json, whose "encryptionSecret" line is not what ships when the secret leaves the
// pack: drops that one finding (and no other) from `found`.
void forget_stripped_secret_findings(SecretScanResult& found, const ExportOptions& options, const Project& p);
// Turns encryption and signing on in the writer. `protection` must outlive the write.
void apply_protection(const ExportProtection& protection, PackWriter& writer);
// How to open the pack that was written under `protection`: the pack key, the public key, requireSignature (what the player does).
PackOpenOptions protection_open_options(const ExportProtection& protection);
// Writes the keys into the player's slot (`file` is a copy of the player in the export). Windows: also refreshes the checksum and
// removes the signature the change voided (`signatureRemoved`). Patch AFTER the icon and version patches, BEFORE any signing.
Result<void> protect_player_file(const ExportProtection& protection, const stdfs::path& file,
                                 const std::string& platform, bool& signatureRemoved);
// Hashes (SHA-256) every player file of a desktop export, as they are after protect_player_file, into protection.playerHashes.
Result<void> record_player_hashes(ExportProtection& protection, const std::vector<stdfs::path>& playerFiles);
// Web: reads the .wasm `source`, puts the keys into its slot and writes `dest`. The slot is found in the raw bytes or the export
// fails with an Error that says how to get a player that has one.
Result<void> protect_wasm_copy(const ExportProtection& protection, const stdfs::path& source, const stdfs::path& dest);
// The load cost: reads the whole pack at `packFile` once with protection_open_options and again, for comparison, a pack the
// writer `plainWriter` (the same files, before apply_protection) writes in the system's temp folder (not for a pack over 64 MiB). Fills report.protect.
Result<void> measure_protection(const ExportProtection& protection, const PackWriter& plainWriter,
                                const stdfs::path& packFile, ExportReport& report);
// The next steps a protected export adds: back up the new keys, sign the player only after the export.
void protection_next_steps(const ExportReport& report, const std::string& platform, bool playerSlotPatched,
                           std::vector<std::string>& nextSteps);

// ---- desktop (export_desktop.cpp) ------------------------------------------------------------------

Result<stdfs::path> find_player(const ExportOptions& o, const std::string& platform);
// The player must come from the same build as this factoria (fa/core/build_info.h): its fingerprint is read from the file's
// bytes (the desktop executable, the web .wasm, the Android .so, the iOS .a). A different one stops the export unless ExportOptions::allowPlayerMismatch (then `warnings` says so). Files that
// are no executable (a test's stand-in) and a factoria or player built outside git ("unknown") are not compared; the same
// commit with "-dirty" on one side only is a warning.
// `wantProfile` ("full" or "playable", web only; "" = not checked) is the profile of the web player the export needs, read from
// the player's bytes (find_build_profile): a web export with a playable player stops (unless allowPlayerMismatch, then it
// warns), a playable export with a full player warns that the page will be larger and how to get the small one.
Result<void> check_player_build(const ExportOptions& o, const stdfs::path& player, const std::string& platform,
                                std::vector<std::string>& warnings, const std::string& wantProfile = {});
// The Vulkan variant of a desktop player: factoria_player_vulkan in the player's folder (<dir>/<stem>_vulkan for a player
// with another name). Only Linux ships it (decision D4 of M77: the GL player is its fallback).
stdfs::path vulkan_player_beside(const stdfs::path& player);
// One player file of a desktop export: `source` is copied to <export root>/<name> (inside Contents/MacOS on macOS).
struct DesktopPlayerFile {
    stdfs::path source;
    std::string name;
    bool vulkan = false;  // the Vulkan variant (the GL player is its fallback)
    bool operator==(const DesktopPlayerFile&) const = default;
};
// The player files of a desktop export. `vulkanPlayer` is the variant the plan found (empty: none, or the export
// settings left it out): on Linux the game's executable <exeName> is then the variant and <exeName>-gl the GL player it
// starts where Vulkan cannot (gl_player_name of fa/runtime/gpu_launch.h gives the same name). Otherwise only the GL
// player, as <exeName>. Pure: the tests check both lists.
std::vector<DesktopPlayerFile> desktop_player_files(const std::string& platform, const stdfs::path& player,
                                                    const stdfs::path& vulkanPlayer, const std::string& exeName);
// The game name with the characters a file name cannot hold replaced (the .app folder of macOS).
std::string fs_safe_name(const std::string& s);
// The game's executable in a desktop export: <slug>.exe on Windows, else <slug>. On Linux the slug `game` gives game-bin:
// the data folder is game/ next to the executable, and a slug (no dots) can meet nothing else there.
// The export, the AppImage and publish all use it.
std::string desktop_exe_name(const std::string& slug, const std::string& platform);
// Seals an exported .app with an ad hoc signature; returns "" or what went wrong.
std::string sign_app_ad_hoc(const stdfs::path& app);
// `icon` is the platform's icon (load_platform_icon), empty when none is set: the .icns of a macOS app, the icon of the
// Windows exe, the PNG and .desktop file of a Linux build. With options.release the game goes into one pack
// (game.pak, fa/core/pack.h) instead of the game/ folder; scripts become bytecode unless export.scriptBytecode is false.
// `vulkanPlayer`: the Linux Vulkan variant to ship as the executable (desktop_player_files), empty for none.
Result<void> export_desktop(const ExportOptions& options, const Project& p, const std::string& platform,
                            const stdfs::path& player, const stdfs::path& vulkanPlayer, const stdfs::path& outRoot,
                            const std::vector<std::string>& files, const Image& icon, ExportReport& report);

// Packs `files` (project-relative; p.staged applies) into the pack `packFile`, scripts as bytecode unless
// export.scriptBytecode is false (the release build of a desktop export, and every web export).
// `mapFile` is where the script map goes when the scripts are compiled without debug info (export.scriptDebugInfo): beside the
// export, never in the pack; ExportReport::scriptMap says so.
// `protection` (prepare_protection; nullptr = none) encrypts and signs the pack and measures what that costs (report.protect).
Result<void> pack_project(const Project& p, const std::vector<std::string>& files, const stdfs::path& packFile,
                          const stdfs::path& mapFile, ExportReport& report,
                          const ExportProtection* protection = nullptr);
// The next step that tells the developer to keep report.scriptMap.
std::string script_map_next_step(const ExportReport& report);

// ---- web (export_web.cpp) ---------------------------------------------------------------------------

// The web player: factoria_player.js and the factoria_player.wasm next to it (Emscripten output).
struct WebPlayer {
    stdfs::path js, wasm;
    std::string
        from;  // "explicit" (--player), "package" (web/ next to factoria), "installed" (factoria setup players) or
               // "build" (a web build of the engine source)
    std::string profile;  // "playable" (the small player of playable ads) or "full"; a player with no marker is full
};

// --player (a folder or factoria_player.js), else the web player whose build fingerprint is this factoria's among
// <factoria dir>/web (and web-playable), the web builds in the checkout `sourceRoot` (build/web-release, build/web-playable) and
// the ones `factoria setup players --platforms web` installed, else the first of those found (check_player_build then stops on
// the mismatch); an error that says how to get one when there is none. `wantPlayable` (platform playable) takes the small
// players (profile playable) first and falls back to a full one; a web export never takes a small one.
Result<WebPlayer> find_web_player(const ExportOptions& o, const std::string& sourceRoot, bool wantPlayable = false);

// <outRoot>/{index.html, factoria_player.js, factoria_player.wasm, game.pak}. The page is platforms/web/shell.html with its
// placeholders filled in (docs/EXPORTING.md, "Web").
//
// With options.singleFile it is ONE file instead, <outRoot>/<web_single_file_name(p)>, with the player's JavaScript, the wasm, the
// favicon and the pack inlined as base64 (streamed to disk in chunks, so the memory it needs does not grow with the game); the size
// is checked first (check_web_single_file), and nothing else but the pack, which is deleted again, is written.
//
// `playable` (platform "playable"): the page is platforms/web/playable.html, written by write_playable_page (export_playable.cpp)
// from the same pieces, with the ad wrapper and the options of `options`.
Result<void> export_web(const ExportOptions& options, const Project& p, const WebPlayer& player,
                        const stdfs::path& outRoot, const std::vector<std::string>& files, ExportReport& report,
                        bool playable = false);

// ---- playable ads (export_playable.cpp) -------------------------------------------------------------------

// What the playable options of `options` mean for the plan: the canonical network id ("" = none), and whether its package is a zip.
struct PlayableTarget {
    std::string network;  // canonical id of fa::ad_networks(), or ""
    bool zip = false;     // google and tiktok: <slug>-playable.zip next to the folder, with index.html at its root
};
// Refuses a contradictory or malformed playable option, with its JSON pointer: an unknown network (did-you-mean over the table), a
// URL that is not an http(s) or store link, numbers out of range, any playable option with a platform other than playable.
Result<PlayableTarget> plan_playable(const ExportOptions& options, bool isPlayable);
// Name of the page of a playable export: index.html in a zip package, else <slug>.html.
std::string playable_page_name(const Project& p, const PlayableTarget& target);
// Writes the playable page into outRoot (after the pack, the player and the favicon are ready): the wrapper template `shell`
// (platforms/web/playable.html), the network's meta tags, the options as JSON, the player, wasm and pack inlined. For tiktok it
// also writes config.json. Fills report.playable, report.format, report.artifact (the page; zip_playable replaces it with the zip).
Result<void> write_playable_page(const ExportOptions& options, const PlayableTarget& target, const Project& p,
                                 const WebPlayer& player, const stdfs::path& outRoot, const std::string& shell,
                                 const std::string& faviconDataUrl, const std::string& endCardIconDataUrl,
                                 ExportReport& report);
// After the notices: zips the page (and config.json) of a playable export into `zipFile`, and nothing else (no notices file, no
// disclosure: the page carries the licenses inside).
Result<void> zip_playable(const stdfs::path& outRoot, const stdfs::path& zipFile, ExportReport& report);
// Last step of a playable export (after the zip): runs the checks of every network (or the named one) over what was written and
// fills report.playable["checks"] and ["networkTable"]; removes the zip of an earlier export of this game when this one is a single
// html page. Findings are warnings in the report; a failure to read what was written is an error.
Result<void> finish_playable(const ExportOptions& options, const PlayableTarget& target, const Project& p,
                             const stdfs::path& outRoot, ExportReport& report);
// With options.strict and a named network: the error to return when a finding of that network has severity error (the table and the
// findings are in its message; the files stay on disk). Empty otherwise.
std::optional<Error> playable_strict_error(const ExportOptions& options, const ExportReport& report);
// (export_playable_features.cpp) A playable ad runs on the small web player: reads the scenes and prefabs of `files` (what
// collect_game_files found, project-relative and sorted) for components, the shipped scripts for fa.call names and script natives
// that need a feature the 'playable' profile lacks (the tables of component_features(), command_features(),
// script_native_features()), and factoria.json for settings that do nothing there. An error lists each finding with file and JSON
// pointer or line; a setting that only does nothing is a warning appended to `warnings`.
Result<void> check_playable_features(const Project& p, const std::vector<std::string>& files,
                                     std::vector<std::string>& warnings);
// A text that changes when a file that check_playable_features reads (scene, prefab, script, factoria.json) changes size or time.
std::string playable_check_key(const Project& p, const std::vector<std::string>& files);

// The pieces of the single-file page that the playable page (export_playable.cpp) builds from too (export_web.cpp).
// Replaces {{name}} in one pass; names without a value stay as they are and are listed in `unknown`.
std::string web_fill_page(const std::string& shell, const std::map<std::string, std::string>& values,
                          std::vector<std::string>& unknown);
// Appends the file as base64 to `out`, chunk by chunk (the memory does not grow with the file).
bool web_write_base64_of(std::ofstream& out, const stdfs::path& file);
// Raw deflate (RFC 1951) of `data`, strongest miniz setting, deterministic; empty string when it cannot be made.
std::string web_deflate_raw(std::string_view data);
// Appends the wasm block of a page up to its data (`<script ... id="fa-wasm">` + the data, no closing tag): the wasm as raw
// deflate in base64 with data-encoding="deflate-raw" and data-size (its size after inflating), or plain base64 with neither
// attribute when deflate does not shrink it.
bool web_write_wasm_block(std::ofstream& out, const stdfs::path& wasm);
// Bytes that block's data takes in the page (what check_web_single_file counts). `compress` false never compresses (planning runs
// on the editor's UI thread): the size of the last compressed result of this file when its size and time still match, else an
// estimate of a third of the file.
std::uint64_t web_wasm_page_bytes(const stdfs::path& wasm, bool compress = true);
// Text for a <script type="text/plain"> block: "</" would end the element.
std::string web_script_safe(const std::string& text);
// The size of a file, 0 when it cannot be read.
std::uint64_t web_file_size_of(const stdfs::path& p);

// "<game-slug>.html": the file of a single-file web export.
std::string web_single_file_name(const Project& p);

// Size of `bytes` bytes as base64 (with padding), saturating at UINT64_MAX.
std::uint64_t base64_length(std::uint64_t bytes);

// True when the wasm module declares (or imports) a SHARED memory: a threaded build, which a browser starts only on a page served
// with cross-origin isolation headers (COOP and COEP), so never from a double click. False for anything that is not a wasm module.
bool wasm_uses_shared_memory(std::string_view wasm);

// The single-file checks that need no pack: the player must not need a server, and its own base64 (JS plus wasm) must fit in
// options.singleFileMaxBytes. `packBytes` (0 when the pack is not written yet or could not be read) is added to the sum. With
// `compress` false the wasm is not compressed (only estimated, or taken from the last export): that is a plan, which can run on
// the UI thread, and its size is an estimate. The export passes true and counts it exactly. Errors teach what to do.
Result<void> check_web_single_file(const ExportOptions& options, const WebPlayer& player, std::uint64_t packBytes,
                                   bool compress);

// After the notices are in outRoot: <zipFile> holds the export folder (index.html at its root) for itch.io and other hosts. Sets
// report.format and report.artifact; limits of itch.io are warnings.
Result<void> zip_web(const stdfs::path& outRoot, const stdfs::path& zipFile, ExportReport& report);

// (export_appimage.cpp) The plain icon of a game that set none: a dark 256x256 square with a light "play" triangle, as a PNG.
Image placeholder_icon_image();
std::vector<std::uint8_t> placeholder_icon_png();

// ---- windows MSIX (export_msix.cpp) ------------------------------------------------------------------

// What the plan decides for `format: "msix"` on a Windows export. enabled is false for every other export.
struct MsixPlan {
    bool enabled = false;
    stdfs::path artifact;  // <out>/<slug>-windows.msix, next to the export folder
};

// Checks the msix settings and names the file the package will be. Missing identity fields are warnings (the package gets a
// placeholder identity that only installs on your own PC).
Result<MsixPlan> plan_msix(const ExportOptions& o, const Project& p, const stdfs::path& outParent,
                           std::vector<std::string>& warnings);

// The AppxManifest.xml of the package (UTF-8, LF) for the game: identity, logos, the executable and the capabilities.
// Placeholders are used where the settings have no identity; `placeholderIdentity` says so.
std::string msix_manifest(const Project& p, bool& placeholderIdentity);

// After the export folder is complete (notices included): writes the package from the folder's files and the logos made from
// `icon` (an empty Image: the placeholder icon). Sets report.format / report.artifact / the first next steps.
Result<void> build_msix(const ExportOptions& o, const Project& p, const MsixPlan& plan, const stdfs::path& outRoot,
                        const Image& icon, ExportReport& report);

// ---- linux AppImage (export_appimage.cpp) -----------------------------------------------------------

// What the plan decides for `format: "appimage"` on a Linux export: the tools `factoria setup appimage` installed and the file the
// AppImage will be. enabled is false for every other export.
struct AppImagePlan {
    bool enabled = false;
    stdfs::path tool, runtime;
    stdfs::path artifact;  // <outRoot>/<slug>-x86_64.AppImage
};

// Checks that this computer can build an AppImage (Linux x86_64 with the tools installed) and names the file it will write.
Result<AppImagePlan> plan_appimage(const ExportOptions& o, const Project& p, const stdfs::path& outRoot);

// Writes the AppDir of an exported game: AppRun, <slug>.desktop (the export's, fixed for AppImage), the icon and usr/bin holding
// the export folder `exportRoot` as it is. `artifactName` (the AppImage that is going to be written) and the export's own marker
// files are left out. A missing icon is replaced by a plain one, with a warning.
Result<void> write_appdir(const Project& p, const stdfs::path& exportRoot, const stdfs::path& appDir,
                          const std::string& artifactName, std::vector<std::string>& warnings);

// After the export folder is complete (notices included): builds the AppDir beside it, runs appimagetool, removes the AppDir and
// sets report.format / report.artifact / the first next steps.
Result<void> build_appimage(const ExportOptions& o, const Project& p, const AppImagePlan& a, const stdfs::path& outRoot,
                            ExportReport& report);

// ---- android (export_android.cpp) -------------------------------------------------------------------

// Everything the Android export decides before it writes anything (so plan_export can report it and fail early).
struct AndroidPlan {
    std::string format;  // "apk" | "aab" | "gradle"
    bool release = false;
    bool live = false;           // ExportOptions::live
    AndroidToolchain toolchain;  // JDK + SDK (found for every format: the SDK also goes to local.properties)
    // The CMake of a source-mode build: the SDK's pinned version when it is installed, else the newest CMake 3.24+ of the SDK,
    // else a CMake of this computer (cmakeDir -> cmake.dir in local.properties). cmakeVersion goes to factoria.cmakeVersion.
    std::string cmakeVersion;
    std::string cmakeDir;   // "" = the one in the SDK
    std::string cmakeNote;  // "the SDK has no CMake 3.31.6; ..." when it is not the pinned one
    stdfs::path artifact;   // <outRoot>/<slug>[-debug].apk|aab; empty for "gradle"
    // Release signing (apk/aab only): the keystore of export.android.signing resolved against the project folder, its
    // alias, and the passwords (environment variables win over ~/.factoria/export.json). Empty keystore = signed with
    // the debug key (only when ExportOptions::allowDebugKey, with a warning).
    std::string keystore, alias;
    AndroidSigningSecrets secrets;
    // The debug keystore Gradle signs with when there is no release keystore (debug.keystore of the Android user folder, alias
    // androiddebugkey, password android); "" when this computer names no home folder. Read by android_signing_certs.
    std::string debugKeystore;
    // The icons, decoded once by the plan (empty/none = no icon set).
    bool hasIcon = false;
    Image icon;
    AdaptiveIcon adaptive;
    std::string headset;  // "" = phones and tablets; else "quest", "pico" or "androidxr" (export_headset.cpp)
    int minSdk = 0, targetSdk = 0, compileSdk = 0;
};

// ---- headsets (export_headset.cpp) --------------------------------------------------------------------

// What a headset build adds to the Android manifest.
struct HeadsetManifest {
    std::vector<std::string> permissions;  // names, each a <uses-permission>
    std::vector<std::string> features;     // whole <uses-feature> elements
    std::string manifestAttributes;        // on <manifest>
    std::string queries;                   // inside <queries>
    std::string application;               // the first children of <application>
    std::string activityAttributes;        // on each activity
    std::string launchCategories;          // in the launcher's intent filter
};
// What of factoria.json's `xr` changes the manifest: each is a setting the game turns on.
struct HeadsetUses {
    bool eyeGaze = false;  // xr.eyeGaze
    bool room = false;     // xr.room: the player's room is read
    bool anchors = false;  // xr.anchors: anchors are kept
    bool depth = false;    // xr.depth: the depth of the surroundings is measured
};
// `headset` is "quest", "pico" or "androidxr". "" answers nothing.
HeadsetManifest headset_manifest(const std::string& headset, const HeadsetUses& uses);

struct HeadsetSdk {
    int minSdk = 0, targetSdk = 0;
};
// factoria.json parsed, or a discarded value when it is not JSON (the export's own parse says what is wrong).
Json project_json(const Project& p);
// The SDK levels of the app: the project's, except that a "quest" build uses its shop's in place of a level that
// factoria.json (`game`) does not write.
HeadsetSdk headset_sdk(const std::string& headset, const AndroidExportSettings& s, const Json& game);
// The headset an Android export is made for: the option's, else factoria.json's; "" for phones and tablets. A name the
// engine does not know comes back as it is: plan_android refuses it.
std::string android_headset_of(const ExportOptions& o, const AndroidExportSettings& s);
// What the headset's shop publishes and this export can read before a build, each warning with its fix.
void check_headset(const AndroidPlan& a, const Project& p, std::vector<std::string>& warnings);

// Resolves and checks everything an Android export needs: the format, the icons, the toolchain (apk/aab), the release
// signing. Appends non-fatal findings to `warnings`.
// `decodeIcons` false (a dry run) only checks that the icon files exist; the export decodes them.
Result<AndroidPlan> plan_android(const ExportOptions& o, const Project& p, const stdfs::path& outRoot,
                                 std::vector<std::string>& warnings, bool decodeIcons);

// The SHA-256 (lower-case hex) of the certificate `alias` of `keystore` (native path), read with the `keytool` of the JDK at
// `jdkDir`: `keytool -exportcert -rfc`, the certificate hashed here. The password goes to keytool in an environment variable
// (-storepass:env), never on its command line. Errors teach (no keytool: `factoria setup android`; a wrong password or alias:
// what keytool said).
Result<std::string> keystore_cert_sha256(const std::string& jdkDir, const std::string& keystore,
                                         const std::string& alias, const std::string& password);

// The certificates a signed Android pack records (kSigningCertFile): the one the export's APK is signed with (the release
// keystore, else the debug key; keytool, see keystore_cert_sha256) followed by export.android.signingCerts, without repeats.
// Returns an empty list and a warning (never an error) when there is nothing honest to record: an App Bundle with no
// signingCerts (Google Play re-signs it), a debug keystore that does not exist yet, a Gradle-project export whose JDK or
// passwords are missing. A keytool that cannot read an existing release keystore is an error.
Result<std::vector<std::string>> android_signing_certs(const Project& p, const AndroidPlan& a,
                                                       std::vector<std::string>& warnings);

// Writes the Gradle project into outRoot (templates, icons, game, prebuilt players). Sets report.format.
// `protection` (prepare_protection; inactive = none): the game goes into one game.pak in app/src/main/assets instead of loose
// files, and the keys go into the player libraries: every ABI's prebuilt library now, the libraries of a source build through a
// Gradle task that runs project.protect_player (gradle.properties factoria.protect.*).
Result<void> export_android(const Project& p, const MobileSetup& setup, const AndroidPlan& a,
                            const stdfs::path& outRoot, const std::vector<std::string>& files,
                            ExportProtection& protection, ExportReport& report);  // fills protection.signingCerts

// After FACTORIA_NOTICES.txt is in the project: runs Gradle unless the format is "gradle", copies the APK/AAB next to the
// project and writes the next steps (before the ones already in the report). `keepOutput` is set when a failed export must
// leave outRoot in place (the Gradle project of a failed or cancelled build).
Result<void> build_android(const ExportOptions& o, const Project& p, const MobileSetup& setup, const AndroidPlan& a,
                           const stdfs::path& outRoot, ExportReport& report, bool& keepOutput);

// ---- ios (export_ios.cpp) ---------------------------------------------------------------------------

// `icon` is the iOS icon (load_platform_icon), empty when none is set: it becomes Assets.xcassets next to build_ios.sh.
Result<void> export_ios(const ExportOptions& o, const Project& p, const MobileSetup& setup, const stdfs::path& outRoot,
                        const std::vector<std::string>& files, const Image& icon, ExportReport& report);

// export.ios.privacy plus what the engine adds for this game (analytics), with a next step that says so: the privacy
// manifest of the iOS and the visionOS app.
IosPrivacySettings app_privacy_settings(const Project& p, ExportReport& report);

// ---- visionos (export_visionos.cpp) ------------------------------------------------------------------

// The game, build_visionos.sh and what the app needs next to it. `setup` is an engine checkout (there are no prebuilt
// visionOS players); `icon` empty = no icon.
Result<void> export_visionos(const ExportOptions& o, const Project& p, const MobileSetup& setup,
                             const stdfs::path& outRoot, const std::vector<std::string>& files, const Image& icon,
                             ExportReport& report);

// export.protect on iOS (export_protect_ios.cpp): the app's player is linked by Xcode after the export, so the keys go
// to the build as the 120 bytes of the slot that matter (marker, version, flags, mask, masked pack key, public key; the
// pack key is hidden behind the mask as in the finished app, the signing seed is never in it), written to
// <export>/player_slot.bin and put into the linked player by platforms/common/patch_player_slot.cmake.
inline constexpr std::size_t kIosPlayerSlotBlobSize = 120;
// With a storage secret the blob goes on to the end of the secret field (bytes 120..248: the length and the masked bytes).
inline constexpr std::size_t kIosPlayerSlotBlobSizeWithSecret =
    120 + 1 + 128;  // kPlayerSlotStorageSecretAt + 1 + ...Max
Result<std::vector<std::uint8_t>> ios_player_slot_blob(const ExportProtection& protection);

// Prebuilt iOS player: checks that exactly one `.a` of `dir` (<mobile>/ios/<slice>/; the slot is data of fa_core, so
// libfa_core.a) holds one empty player slot (per slice of a universal file) of the version this factoria writes. The build phase that writes the
// game's keys into the app (platforms/common/patch_player_slot.cmake) fails on Xcode's side otherwise, long after the
// export said it was done: an error with the file, the cause and the way out comes here instead, before anything is
// written.
Result<void> check_ios_player_slot(const std::filesystem::path& dir, const std::string& slice);

// ---- assets (export_assets.cpp, export_textures.cpp, export_audio.cpp) -------------------------------

// What the asset steps work on. A step may replace a shipped file by a converted one (assets/hero.png ->
// assets/hero.png.ktx2: the engine loads such a twin in place of the original), add files or drop them.
struct ExportAssets {
    Project& project;
    const std::string& platform;      // linux | windows | macos | android | ios | visionos | web
    std::vector<std::string>& files;  // shipped project-relative paths (sorted again after the steps)
    stdfs::path cacheDir;       // <project>/.factoria/export-cache/<platform>: converted files, kept between exports
    Json manifest;              // the assets.json that ships: import settings, no provenance; steps may add to it
    ExportReport& report;       // warnings
    const SetupContext& setup;  // how sokol-shdc is found and started (convert_shaders)
    bool vulkan =
        false;  // ExportOptions::vulkan: convert_shaders adds the spirv_vk twin where the platform can run Vulkan
    bool mobile() const { return platform == "android" || platform == "ios" || platform == "visionos"; }
    // Devices whose GPUs may sample only 2048 px on a side (GLES3 phones, and browsers, which run on them too): atlas pages stay
    // that small. The web otherwise ships PNGs like the desktop: WebGL2 guarantees no compressed texture format.
    bool small_textures() const { return mobile() || platform == "web"; }
    // Ships `source` (an absolute file, usually under cacheDir) as `shipped`, in place of `original` ("" = an added file).
    void replace(const std::string& original, const std::string& shipped, const stdfs::path& source);
};

// Runs the asset steps on `files` (what collect_game_files found) and records the converted files in p.staged.
// `liveIndex` (a live export): adds fa-live-assets.json, the hashes of the assets as the project has them.
// `server` (a dedicated server's export): the shader, texture and audio conversions are left out and the pictures and
// sounds only a client draws or plays become stand-ins (export_server.cpp).
Result<void> prepare_game_assets(Project& p, const std::string& platform, std::vector<std::string>& files,
                                 ExportReport& report, const SetupContext& setup, bool vulkan = false,
                                 bool liveIndex = false, bool server = false);

// ---- a dedicated server (export_server.cpp) ----------------------------------------------------------

// Swaps each picture and sound only a client needs for a stand-in of the same size or length, and records what it did
// in ExportReport::server.
Result<void> stand_in_client_assets(ExportAssets& ea);
// Marks a Windows player as a console program (its PE Subsystem), so that a terminal gets its output and Ctrl+C
// reaches it. A file that is no PE image is left as it is, with a warning.
Result<void> make_console_program(const stdfs::path& exe, ExportReport& report, bool& signatureRemoved);
// The text of the marker file (fa::kServerMarkerFile) beside a server's player.
std::string server_marker_text(const Project& p, const std::string& exeName);

// Custom materials (export_shaders.cpp): every shipped *.material.json gets <material>.json.<slang>.shader for each dialect
// of the platform, and the snippets they name are not shipped. A material that does not compile fails the export.
Result<void> convert_shaders(ExportAssets& ea);
// Texture compression (KTX2 / Basis Universal) and atlas packing by the import settings (export_textures.cpp).
Result<void> convert_textures(ExportAssets& ea);
// Quantisation and meshopt compression of the glTF models by export.meshes and their import settings (export_meshes.cpp).
Result<void> convert_meshes(ExportAssets& ea);
// The .fclu of the shipped models, packed as <model>.fclu: on desktop with render.meshClusters every model that can have
// one, else those a collider cuts its mesh from (export_clusters.cpp).
Result<void> convert_clusters(ExportAssets& ea);
// The files of the displaced meshes (MeshRenderer.displacementMap), packed as displacement/<hex>.fclu, and the maps
// nothing else reads left out; a server takes only those it collides with (export_displacement.cpp).
Result<void> convert_displacement(ExportAssets& ea, bool server);
// Audio conversion and loudness by the import settings (export_audio.cpp).
Result<void> convert_audio(ExportAssets& ea);
// export.keepAssetSource false (the default): every shipped PNG, WAV, Ogg, glTF and GLB loses the embedded source (fa/tooling/asset_source.h)
// it carries. The stripped copy is kept in <cacheDir>/no-source/ under the hash of its bytes and staged in place of the project's file
// (which is never changed); a file without a source ships as it is. Counts the files in ExportReport::assetSourceStripped. Runs after the
// other steps, so it also covers a file they only copy; the files they re-encode (KTX2, QOA, atlas pages) never carried it.
// (export_source.cpp)
Result<void> strip_asset_sources(ExportAssets& ea);
// Every shipped *.animgraph.json without its `editor` key (node positions, which the runtime does not read).
Result<void> strip_graph_editor_data(ExportAssets& ea);
// The built-in fonts the project names ("builtin:serif", ...): their files ship as builtin-fonts/<file> (export_fonts.cpp).
Result<void> stage_builtin_fonts(ExportAssets& ea);
// The names of those fonts, sorted: found in the project's scenes, prefabs, scripts, data files and factoria.json.
std::vector<std::string> builtin_fonts_used(const Project& p, const std::vector<std::string>& files);

}  // namespace fa::export_detail
