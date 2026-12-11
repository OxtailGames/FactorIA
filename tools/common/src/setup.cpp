// `factoria setup`: the public API (status, install, what the export asks for), the JSON of the reports and the commands
// "setup.status" / "setup.install". The installers are in setup_android.cpp, setup_players.cpp, setup_cmake.cpp,
// setup_xcode.cpp, setup_appimage.cpp and setup_shaders.cpp; the shared mechanics in setup_core.cpp.
#include "fa/tooling/setup.h"

#include <algorithm>
#include <filesystem>

#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "setup_internal.h"
#include "util.h"

namespace fa {

namespace stdfs = std::filesystem;

std::string factoria_home(const ExportEnvLookup& env) {
    if (auto h = env("FACTORIA_HOME"); !h.empty()) return h;
#if defined(_WIN32)
    if (auto h = env("USERPROFILE"); !h.empty()) return (stdfs::path(h) / ".factoria").string();
#else
    if (auto h = env("HOME"); !h.empty()) return (stdfs::path(h) / ".factoria").string();
#endif
    return ".factoria";
}

namespace {

const std::vector<std::string>& component_ids() {
    static const std::vector<std::string> ids = {"android",       "players",    "cmake",  "xcode",      "appimage",
                                                 "shaders",       "vscode",     "ffmpeg", "webplayer",  "launcher",
                                                 "directstorage", "streamline", "xess",   "fidelityfx", "dxc"};
    return ids;
}

Json paths_json(const std::vector<std::pair<std::string, std::string>>& paths) {
    Json o = Json::object();
    for (const auto& [k, v] : paths) o[k] = v;
    return o;
}

}  // namespace

// ---- JSON -------------------------------------------------------------------------------------------------------------

Json SetupOrigin::to_json() const {
    Json j = Json::object(
        {{"pin", pin}, {"version", version}, {"urlHost", urlHost}, {"source", source}, {"hashChecked", hashChecked}});
    if (!release.empty()) j["release"] = release;
    if (!check.empty()) j["check"] = check;
    return j;
}

Json SetupComponent::to_json() const {
    Json j = Json::object();
    j["id"] = id;
    j["title"] = title;
    j["state"] = state;
    j["details"] = details;
    j["paths"] = paths_json(paths);
    j["problems"] = problems;
    j["installSizeMb"] = installSizeMb;
    Json lic = Json::array();
    for (const SetupLicense& l : licenses)
        lic.push_back(Json::object({{"id", l.id}, {"title", l.title}, {"text", l.text}}));
    j["licenses"] = lic;
    j["canInstall"] = canInstall;
    Json org = Json::array();
    for (const SetupOrigin& o : origin) org.push_back(o.to_json());
    j["origin"] = org;
    return j;
}

const SetupComponent* SetupStatus::find(const std::string& id) const {
    for (const SetupComponent& c : components)
        if (c.id == id) return &c;
    return nullptr;
}

Json SetupStatus::to_json() const {
    Json j = Json::object();
    j["home"] = home;
    j["host"] = host;
    Json arr = Json::array();
    for (const SetupComponent& c : components) arr.push_back(c.to_json());
    j["components"] = arr;
    return j;
}

Json SetupStep::to_json() const {
    Json j = Json::object();
    j["id"] = id;
    j["title"] = title;
    j["outcome"] = outcome;
    j["detail"] = detail;
    if (!path.empty()) j["path"] = path;
    if (downloadedBytes) j["downloadedBytes"] = downloadedBytes;
    j["seconds"] = seconds;
    return j;
}

Json SetupReport::to_json() const {
    Json j = Json::object();
    j["component"] = component;
    j["changed"] = changed;
    Json arr = Json::array();
    for (const SetupStep& s : steps) arr.push_back(s.to_json());
    j["steps"] = arr;
    j["paths"] = paths_json(paths);
    j["nextSteps"] = nextSteps;
    j["warnings"] = warnings;
    j["seconds"] = seconds;
    return j;
}

// ---- status / install -------------------------------------------------------------------------------------------------

SetupStatus setup_status(const SetupContext& ctx, const std::string& component, bool fetchLicenses) {
    SetupStatus st;
    st.home = ctx.home_dir();
    st.host = ctx.host_os() + "-" + ctx.host_architecture();
    for (const std::string& id : component_ids()) {
        if (!component.empty() && component != id) continue;
        if (id == "android")
            st.components.push_back(setup_detail::android_status(ctx, fetchLicenses));
        else if (id == "players")
            st.components.push_back(setup_detail::players_status(ctx));
        else if (id == "webplayer")
            st.components.push_back(setup_detail::webplayer_status(ctx));
        else if (id == "cmake")
            st.components.push_back(setup_detail::cmake_status(ctx));
        else if (id == "xcode")
            st.components.push_back(setup_detail::xcode_status(ctx));
        else if (id == "appimage")
            st.components.push_back(setup_detail::appimage_status(ctx));
        else if (id == "shaders")
            st.components.push_back(setup_detail::shaders_status(ctx));
        else if (id == "vscode")
            st.components.push_back(setup_detail::vscode_status(ctx));
        else if (id == "launcher")
            st.components.push_back(setup_detail::launcher_status(ctx));
        else if (id == "directstorage")
            st.components.push_back(setup_detail::directstorage_status(ctx));
        else if (id == "dxc")
            st.components.push_back(setup_detail::dxc_status(ctx));
        else if (find_vendor_sdk(id))
            // A vendor SDK's license text is a network request of its own: fetched only when that component is asked for.
            st.components.push_back(setup_detail::vendor_sdk_status_by_id(ctx, id, fetchLicenses && component == id));
        else
            st.components.push_back(setup_detail::ffmpeg_status(ctx));
    }
    for (SetupComponent& c : st.components)
        if (c.state == "installed") c.origin = setup_detail::component_origin(ctx, c.id);
    return st;
}

SetupResult setup_install(const SetupInstallOptions& options, const SetupContext& ctx) {
    if (is_cancelled(ctx.cancel)) {
        SetupResult r;
        r.report.component = options.component;
        r.code = "cancelled";
        r.error = make_error("The setup was cancelled before it started.");
        return r;
    }
    if (options.component == "android") return setup_detail::android_install(ctx, options);
    if (options.component == "players") return setup_detail::players_install(ctx, options);
    if (options.component == "webplayer") return setup_detail::webplayer_install(ctx, options);
    if (options.component == "cmake") return setup_detail::cmake_install(ctx, options);
    if (options.component == "xcode") return setup_detail::xcode_install(ctx, options);
    if (options.component == "appimage") return setup_detail::appimage_install(ctx, options);
    if (options.component == "shaders") return setup_detail::shaders_install(ctx, options);
    if (options.component == "vscode") return setup_detail::vscode_install(ctx, options);
    if (options.component == "ffmpeg") return setup_detail::ffmpeg_install(ctx, options);
    if (options.component == "launcher") return setup_detail::launcher_install(ctx, options);
    if (options.component == "directstorage") return setup_detail::directstorage_install(ctx, options);
    if (options.component == "dxc") return setup_detail::dxc_install(ctx, options);
    if (find_vendor_sdk(options.component)) return setup_detail::vendor_sdk_install_by_id(ctx, options);
    SetupResult r;
    r.report.component = options.component;
    r.code = "invalid_argument";
    r.error = make_error("Unknown setup component '" + options.component + "'.",
                         did_you_mean(options.component, component_ids()));
    return r;
}

// ---- what the export asks for ---------------------------------------------------------------------------------------

std::string installed_player(const std::string& platform) { return installed_player(SetupContext{}, platform); }
std::string installed_player(const SetupContext& context, const std::string& platform) {
    return setup_detail::installed_player_path(context, platform);
}
std::string installed_mobile_dir() { return installed_mobile_dir(SetupContext{}); }
std::string installed_mobile_dir(const SetupContext& context) { return setup_detail::installed_mobile_path(context); }
AppImageTools installed_appimage_tools(const SetupContext& context) {
    return setup_detail::installed_appimage_path(context);
}
std::string find_cmake() { return find_cmake(SetupContext{}); }
std::string find_cmake(const SetupContext& context) { return setup_detail::find_cmake_path(context); }

// ---- commands --------------------------------------------------------------------------------------------------------

void register_setup_commands(CommandRegistry& registry) {
    // One listing of the Android SDK repository is shared by the calls of this process (the license text of the status,
    // then the install).
    auto cache = std::make_shared<SetupCache>();

    {
        CommandInfo info;
        info.name = "setup.status";
        info.category = "setup";
        info.readOnly = true;
        info.summary = "Check what this computer has for exporting: the Android JDK and SDK, the players of other "
                       "platforms, CMake, Xcode, the AppImage tools, sokol-shdc, the VS Code debugger extension, "
                       "ffmpeg, the FactorIA app launcher, the DirectStorage DLLs of Windows games, the vendor SDKs "
                       "(NVIDIA Streamline, "
                       "Intel XeSS, AMD FidelityFX) a Windows game ships with.";
        info.description =
            "Returns {home, host, components[]}; each component is {id, title, state, details, paths, "
            "problems[], installSizeMb, licenses[], canInstall, origin[]}; an installed component's origin[] says "
            "where its files came from: {pin (the id in the download table of docs/exporting/EXPORTING_SETUP.md), "
            "version, "
            "urlHost, source (pinned | vendor checksum | per-file pins), hashChecked (yes: the install checked the "
            "SHA-256 or the vendor's checksum; unknown: nothing was recorded, so it was installed by an older factoria "
            "or by hand)}. Example: "
            "{\"component\":\"android\"}." FA_COMMAND_DETAILS
            "Components: `android` (JDK + Android SDK for APK/AAB exports), `players` (the factoria_player "
            "of the other desktop OSes and the prebuilt Android/iOS libraries, from the GitHub release of "
            "this factoria's version), `webplayer` (the web player built from the engine checkout this "
            "factoria was built from, for a development build: installed when build/web-release/player holds "
            "one of this build; unsupported without the checkout) `cmake` (3.24+, for the iOS export on a "
            "Mac), `xcode` (macOS: status only, it cannot be installed by a program) and `appimage` "
            "(appimagetool and the AppImage runtime, Linux x86_64 only: what `project.export` {platform: "
            "linux, format: appimage} builds an AppImage with) `shaders` (sokol-shdc, the shader compiler of "
            "custom materials: $SOKOL_SHDC, the one next to factoria or the pinned one under "
            "home/tools/sokol-shdc/) `vscode` (the FactorIA debugger extension in ~/.vscode/extensions and "
            "the other VS Code based editors' folders: installed when this factoria's version is there; "
            "docs_read {\"name\":\"debugging\"}) `launcher` (an app that opens the editor with the FactorIA "
            "icon: ~/Applications/FactorIA.app on macOS, a .desktop entry on Linux; unsupported on Windows, "
            "where the installer adds a Start menu entry; partial when it opens another factoria or its "
            "files are out of date) and `ffmpeg` (what `factoria run --record-video trailer.mp4` converts "
            "its recording to H.264 + AAC with: $FACTORIA_FFMPEG, \"publish\": {\"ffmpeg\"} of export.json, "
            "PATH or the one under home/tools/ffmpeg/) and `directstorage` (the x64 dstorage.dll and "
            "dstoragecore.dll a Windows release export with export.pack.directStorage puts next to the game, "
            "under home/tools/directstorage/<version>/; any computer can hold them, but off Windows it is "
            "unsupported: nothing there needs it, and it is installed only when asked for by name) and the vendor SDKs "
            "`streamline` (NVIDIA Streamline: DLSS, DLSS Ray Reconstruction, DLSS Frame Generation, Reflex), `xess` "
            "(Intel XeSS, XeSS-FG, XeLL) and `fidelityfx` (AMD FidelityFX: FSR upscaler and frame generation): the "
            "vendors' redistributable x64 DLLs a Windows export copies next to a game whose render settings can use "
            "them (export.pack.vendorSdks), under home/tools/<id>/<version>/, installed on any computer and "
            "unsupported off Windows like directstorage. `dxc` (Microsoft's DirectX Shader Compiler, "
            "under home/tools/dxc/<version>/, or $FA_DXC_DIR: only for a contributor who edits the engine's ray "
            "tracing kernels, which are compiled to DXIL and SPIR-V with it; unsupported on macOS and Linux Arm, "
            "where CI generates the DXIL). state is "
            "installed | missing | "
            "partial | unsupported "
            "(nothing to do on this computer). problems[] says what is missing and how to fix it; "
            "`setup.install` fixes everything except Xcode. `licenses` (android, streamline, xess and fidelityfx) "
            "holds "
            "{id, title, text}: the full license the user must read "
            "and agree to before `setup.install` with acceptLicenses. Android lists it while it is not accepted yet; "
            "a vendor SDK lists it, installed or not (a reinstall asks again), only when that component is asked for "
            "(`component`), because it is fetched on its own. The only network request is the fetch "
            "of that license text (fetchLicenses false skips it; without `component` only Android's is fetched). "
            "Everything installed lives under `home` "
            "($FACTORIA_HOME, default ~/.factoria). Details: docs_read {\"name\":\"exporting\"}.";
        info.inputSchema = Json::parse(R"({
          "type":"object",
          "properties":{
            "component":{"type":"string","enum":["android","players","webplayer","cmake","xcode","appimage","shaders","vscode","ffmpeg","launcher","directstorage","streamline","xess","fidelityfx","dxc"],"description":"Only this component (default: all of them)."},
            "fetchLicenses":{"type":"boolean","default":true,"description":"Download the license text (a network request): Android's when it is not accepted yet; a vendor SDK's (streamline, xess, fidelityfx) when `component` names it, installed or not. false = skip it (a polling UI)."}
          }})");
        registry.add(info, [cache](const Json& args) {
            const std::string component = tooling_detail::arg_string(args, "component", false);
            if (!component.empty() &&
                std::find(component_ids().begin(), component_ids().end(), component) == component_ids().end())
                throw CommandError("invalid_argument", "Unknown setup component '" + component + "'.",
                                   did_you_mean(component, component_ids()));
            SetupContext ctx;
            ctx.cache = cache;
            return setup_status(ctx, component, tooling_detail::arg_bool(args, "fetchLicenses", true)).to_json();
        });
    }

    {
        CommandInfo info;
        info.name = "setup.install";
        info.category = "setup";
        info.readOnly = false;
        info.summary = "Install what an export needs: the Android JDK + SDK, the players of other platforms, CMake, "
                       "the AppImage tools, sokol-shdc, the VS Code debugger extension, ffmpeg, the app launcher, the "
                       "DirectStorage DLLs, the NVIDIA Streamline, Intel XeSS and AMD FidelityFX DLLs (or open Xcode's "
                       "App Store page).";
        info.description =
            "The user's call, not an AI's: it installs software outside the project and accepts licenses, so an MCP "
            "client "
            "or an AI agent gets `capability_denied`. Call setup.status and tell the user to press the editor's File > "
            "Set Up "
            "This Computer... button or run `factoria setup <component>`. "
            "Run by the user, it downloads and installs one component into $FACTORIA_HOME (default ~/.factoria) and "
            "returns "
            "{component, changed, steps[], paths, nextSteps[], warnings[], seconds}; every step says whether "
            "it was installed or skipped. Hundreds of megabytes (setup.status: installSizeMb), minutes. `android`: "
            "JDK 21 and the Android SDK, saved in ~/.factoria/export.json so `project.export` finds them. It REFUSES "
            "with "
            "`license_required` until acceptLicenses is true, which only the user who has read the Android SDK license "
            "(setup.status components[].licenses[].text) sets. Example: "
            "{\"component\":\"android\",\"acceptLicenses\":true}." FA_COMMAND_DETAILS
            "`android` in full: JDK 21 (Eclipse Temurin) and the Android SDK command-line tools, platform-tools, "
            "platform 36 and build-tools 35.0.0 (the SDK found on this computer is reused, except Unity Hub's). "
            "`players`: the factoria_player of the other desktop OSes plus the prebuilt mobile libraries, "
            "for exports to other platforms without building anything; from the GitHub release of this "
            "factoria's version (a development build ahead of the last release takes the newest release's "
            "players and warns that their build fingerprint will not match, so an export needs "
            "allowPlayerMismatch; code `no_release` only when even the newest release cannot be read); "
            "platforms narrows it (windows, linux, macos, mobile, web); every package is checked against the SHA-256 "
            "in the release's SHA256SUMS, whose signature (SHA256SUMS.sig) is checked against the release keys built "
            "into "
            "factoria, and RELEASE_VERSION must name the release (a release below 0.40.0 has no such list: GitHub's "
            "SHA-256 of the package is compared, and without one the install is refused; a release of 0.40.0 or newer "
            "without its list is refused, never downgraded; setup.status components[].origin[].check says which check "
            "was used). "
            "`webplayer`: builds the web player "
            "from the checkout this factoria was built from (CMake preset web-release) into "
            "build/web-release/player, where the web export looks first (platforms [\"playable\"] builds the preset "
            "web-playable, the "
            "small player of playable ads, into build/web-playable/player instead); uses an Emscripten SDK it finds "
            "($EMSDK, emcc on PATH, .cache/emsdk, ~/emsdk) or fetches the pinned one (6.0.10, about 1 GB) "
            "into the checkout's .cache/emsdk; takes several minutes, so ask the user first; skipped when "
            "the player there is of this factoria's build. `cmake`: CMake 3.31 from Kitware (macOS only, for "
            "iOS exports) unless 3.24+ is found; force installs it anyway. `xcode` (macOS): cannot be "
            "installed by a program: it opens Xcode's App Store page and returns the steps the user must do "
            "(some need their password). `appimage` (Linux x86_64): appimagetool 1.9.1 and the AppImage "
            "runtime from github.com/AppImage, about 16 MB, into $FACTORIA_HOME/tools/appimage. `shaders`: "
            "the pinned sokol-shdc (github.com/floooh/sokol-tools-bin, 8-12 MB depending on the computer) "
            "into $FACTORIA_HOME/tools/sokol-shdc/<commit>/, for source builds and editor-less setups; "
            "downloads of factoria carry it. `vscode`: copies the VS Code extension built into factoria (the "
            "script debugger, docs_read {\"name\":\"debugging\"}) to "
            "~/.vscode/extensions/oxtailgames.factoria-<version>/ and to VS Code Insiders, VSCodium and "
            "Cursor when they exist, records the path of this factoria next to it and removes older "
            "versions; nothing is downloaded, so it is fast and safe to run without asking. `ffmpeg`: the "
            "static ffmpeg 6.0 build of github.com/eugeneware/ffmpeg-static (GPL, with libx264 and AAC; "
            "19-28 MB depending on the computer) into $FACTORIA_HOME/tools/ffmpeg/<release>/, so `factoria "
            "run --record-video trailer.mp4` works without installing ffmpeg by hand; skipped when an ffmpeg "
            "is already found. `launcher` (macOS, Linux): writes the app that opens this factoria's editor "
            "with the FactorIA icon (~/Applications/FactorIA.app, or factoria.desktop + its icon under "
            "~/.local/share), so it can be kept in the Dock or the application menu; nothing is downloaded, "
            "so it is fast and safe to run without asking; an existing launcher is rewritten in place (a "
            "Dock item stays valid). `directstorage`: the NuGet package Microsoft.Direct3D.DirectStorage "
            "1.3.0 (about 3 MB, Microsoft's license in LICENSE.txt next to the DLLs), of which the x64 "
            "dstorage.dll and dstoragecore.dll are kept in $FACTORIA_HOME/tools/directstorage/<version>/; a "
            "Windows release export with export.pack.directStorage copies them next to the game, which then "
            "reads the gdeflate blocks of game.pak through DirectStorage; any computer can install it, a "
            "Mac or Linux that exports for Windows too. `dxc`: DXC 1.9.2609 (Microsoft's DirectX Shader Compiler, 13 "
            "MB on "
            "Linux x86_64, 31 MB on Windows; SHA-256 checked, the LLVM and Microsoft licence files stay next to it) "
            "into $FACTORIA_HOME/tools/dxc/<version>/: only for a contributor who edits the engine's ray tracing "
            "kernels (engine/render/shaders/rt/*.hlsl), never part of a game; refuses on macOS and Linux Arm, where "
            "the "
            "Linux CI job generates the DXIL. `streamline` (NVIDIA Streamline 2.14.16, about 280 MB), `xess` "
            "(Intel "
            "XeSS 3.0.2, about 77 MB) and `fidelityfx` (AMD FidelityFX SDK 2.4.0, about 160 MB) download the vendor's "
            "own release (SHA-256 checked against FactorIA's pin) and keep only the redistributable x64 DLLs with "
            "their "
            "license texts in $FACTORIA_HOME/tools/<id>/<version>/ (only the listed files are unpacked, each checked "
            "against "
            "its own pinned SHA-256, and an export checks them again; the install needs about 550, 300 and 200 MB of "
            "free disk space while it runs; folders of older versions are removed); each REFUSES with "
            "`license_required` until "
            "acceptLicenses is true (force installs again, so it asks again), which only the user who has read the "
            "license (setup.status "
            "components[].licenses[].text, which starts with what it asks of the game) sets; a Windows export copies "
            "the "
            "DLLs next to a game whose render settings can use them (export.pack.vendorSdks, default \"auto\"). Every "
            "download is checked against the publisher's checksum "
            "(error code `checksum_mismatch` installs nothing). Other error codes: network, cancelled, unsupported, "
            "invalid_argument, failed; the data of the error holds the steps done so far.";
        info.inputSchema = Json::parse(R"({
          "type":"object","required":["component"],
          "properties":{
            "component":{"type":"string","enum":["android","players","webplayer","cmake","xcode","appimage","shaders","vscode","ffmpeg","launcher","directstorage","streamline","xess","fidelityfx","dxc"],"description":"What to install: android (JDK + Android SDK), players (other platforms' factoria_player + mobile libraries), webplayer (builds the web player from the engine checkout), cmake (iOS export), xcode (guidance only), appimage (appimagetool + runtime for the Linux AppImage export; Linux x86_64 only), shaders (sokol-shdc, compiles custom materials), vscode (the script debugger extension for VS Code, Insiders, VSCodium and Cursor), ffmpeg (turns --record-video recordings into .mp4), launcher (the app that opens the editor, with the FactorIA icon), directstorage (the DirectStorage DLLs a Windows export ships with the game), streamline (NVIDIA Streamline: DLSS and Reflex DLLs), xess (Intel XeSS DLLs), fidelityfx (AMD FidelityFX FSR DLLs), dxc (Microsoft's DirectX Shader Compiler, only to edit the engine's ray tracing kernels; Windows and Linux x86_64)."},
            "acceptLicenses":{"type":"boolean","default":false,"description":"android, streamline, xess, fidelityfx: the user has read the license (setup.status components[].licenses) and agreed to it. Without it the install refuses with license_required. Never set it without asking the user."},
            "platforms":{"type":"array","items":{"type":"string","enum":["windows","linux","macos","mobile","web","playable"]},"description":"players: which players to install (default: every desktop OS but this one, plus the mobile libraries when this factoria has none next to it). \"web\" installs the web export's player (factoria_player.js + .wasm) and, when the release has it, the small player of playable ads (web-playable/); every download carries them next to factoria, so they are only fetched when asked for. webplayer: \"web\" (the default) builds the preset web-release, \"playable\" the preset web-playable (the small player platform playable uses); both can be given."},
            "force":{"type":"boolean","default":false,"description":"android, cmake, players, webplayer, ffmpeg, launcher, directstorage, streamline, xess, fidelityfx, dxc: install again even when it is found (a JDK or CMake that is already there is used otherwise); webplayer: build again even when build/web-release/player (build/web-playable/player for platforms [\"playable\"]) is of this factoria's build."}
          }})");
        registry.add(info, [cache](const Json& args) {
            SetupInstallOptions o;
            o.component = tooling_detail::arg_string(args, "component", true);
            o.acceptLicenses = tooling_detail::arg_bool(args, "acceptLicenses", false);
            o.force = tooling_detail::arg_bool(args, "force", false);
            if (auto it = args.find("platforms"); it != args.end() && it->is_array())
                for (const Json& p : *it)
                    if (p.is_string()) o.platforms.push_back(p.get<std::string>());
            SetupContext ctx;
            ctx.cache = cache;
            ctx.progress = [](const std::string& line) { FA_INFO("setup", "{}", line); };
            SetupResult r = setup_install(o, ctx);
            if (!r.ok)
                throw CommandError(r.code, r.error.message, r.error.hint,
                                   Json::object({{"steps", r.report.to_json()["steps"]}}));
            return r.report.to_json();
        });
    }
    // setup.status probes the installed tools (process) and may fetch the Android license text, or a vendor SDK's when asked for it by name (network); setup.install downloads and installs into the user's home, the app launcher and the editor extensions (not the project).
    declare_command_capabilities(
        registry, {{"setup.status", CapabilitySet{Capability::Read, Capability::Process, Capability::Network}},
                   {"setup.install", CapabilitySet{Capability::Read, Capability::WriteAnywhere, Capability::Process,
                                                   Capability::Network}}});
}

}  // namespace fa
