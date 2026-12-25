// factoria_player: the minimal runtime shipped inside exported games.
//
//   Desktop : factoria_player [projectDir | game.pak] [--scene S] [--fullscreen] [--frames N] [--input F] [--dump-state F]
//             [--screenshot F] [--persist-storage] [--version] [--help]
//             A `factoria export --release` writes ONE archive, game.pak (fa/core/pack.h), next to the executable
//             ("<exe dir>/game.pak", or "<exe dir>/../Resources/game.pak" inside a macOS .app), marked `release` in its
//             header. The player looks for it first, and when it is marked it runs ONLY that pack: a loose "game"
//             folder, the current folder, a projectDir or game.pak argument and --scene are ignored, each with one line
//             on stderr ("ignored: this is a release build, it runs only its game.pak"). The same holds for a player
//             whose slot holds keys (a protected export, fa/core/player_slot.h): it runs only the game.pak next to it,
//             opened with those keys, and refuses to start without it. Without a release pack (a
//             development export, a pack without the mark, a player run by hand) the game is, in this order: the argument;
//             else the folder "<exe dir>/game" (or "<exe dir>/../Resources/game") when it contains factoria.json; else
//             the pack next to the executable; else the current directory. A game.pak is mounted so fa::fs answers every
//             project-relative path from it, and the project root is the (absent) game/ folder next to the pack, so a
//             file the game writes with a relative path lands there as it always did; save games go to the user folder.
//             The log of every run also goes to <save folder>/log.txt, and a crash leaves a report (stack + last log
//             lines; a minidump on Windows) in <save folder>/crashes (fa/core/crash.h, docs/EXPORTING.md). On Windows the
//             player is a GUI program (no console window); started from a terminal it prints to that terminal.
//   Android : sokol_main() via NativeActivity. The project lives in the APK assets (root "").
//   iOS     : sokol_main(). The project lives in the app bundle at <bundle resources>/game.
//   Web     : main() in a browser page. The page writes game.pak to /game.pak of the in-memory file system first.
//
// Mobile entry points are UNTESTED on the Linux development machine (CI builds them).
#include "fa/core/engine_version.h"
#include <cctype>
#include <algorithm>
#include <atomic>
#include <chrono>
#include <filesystem>
#include <memory>
#include <string>
#include <thread>
#include <vector>

#include "fa/core/build_info.h"
#include "fa/core/crash.h"
#include "fa/core/dll_search.h"
#include "fa/core/fs.h"
#include "fa/core/json.h"
#include "fa/core/log.h"
#include "fa/core/pack.h"
#include "fa/core/player_slot.h"
#include "fa/core/strings.h"
#include "fa/core/web_host.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/gpu_backend_choice.h"
#include "fa/runtime/project.h"
#include "fa/services/lobby.h"
#if defined(FA_PLAYER_LIVE)
#include "live/dev_link.h"  // factoria_player_dev only
#endif
#if defined(FA_PLAYER_VULKAN_VARIANT)
// The Vulkan player of Linux and Android (player/CMakeLists.txt, docs/RENDERING.md "Two players on Linux and Android").
#include <cstdlib>
#include <vector>

#include "fa/render/gpu_probe.h"
#include "fa/runtime/gpu_launch.h"
#endif

#if defined(__APPLE__)
#include <TargetConditionals.h>
#endif
#if defined(__ANDROID__) || (defined(__APPLE__) && TARGET_OS_IPHONE)
#define FA_PLAYER_MOBILE 1
#endif
// Protected packs (export.protect: the keys in the player's slot, the guarded rule, the tamper handler): the desktop,
// web, Android and iOS entry points have them.
#if !defined(FA_PLAYER_MOBILE) || defined(__ANDROID__) || (defined(__APPLE__) && TARGET_OS_IPHONE)
#define FA_PLAYER_PROTECTION 1
#endif

namespace stdfs = std::filesystem;

namespace {

// The export patches the keys of the game into the player slot (fa/core/player_slot.h). Reading the slot in every entry
// point keeps its object file in the static library and its data in the linked program (a linker drops what nothing
// reaches).
void touch_player_slot() { (void)fa::player_slot_fields(); }

#if defined(FA_PLAYER_PROTECTION)  // the desktop, web, Android and iOS entry points use these
// How this player opens the game's pack: with the pack key the export put in its slot (an encrypted pack opens only
// with it, and a pack that is not encrypted is refused: requireEncryption) and, when the slot holds the game's public
// key, the demand that the pack is signed by it (requireSignature: without the demand a pack signed by anyone would be
// accepted unverified). A player whose slot is empty (a development build, `factoria run`) opens an encrypted pack not
// at all and a signed one by its block hashes only.
// The key is copied into the options; wipe_pack_options() overwrites it once the pack is open.
fa::PackOpenOptions slot_pack_options() {
    fa::PackOpenOptions options;
    if (auto key = fa::player_slot_pack_key()) {
        options.key = *key;
        options.requireEncryption = true;
        fa::crypto::secure_zero(*key);
    }
    if (auto publicKey = fa::player_slot_public_key()) {
        options.trustedKeys.push_back(*publicKey);
        options.requireSignature = true;
    }
    return options;
}

// A protected player: its slot holds a pack key or a public key. It runs only a game.pak that opens with these options.
bool is_protected(const fa::PackOpenOptions& options) { return options.key || options.requireSignature; }

void wipe_pack_options(fa::PackOpenOptions& options) {
    if (options.key) fa::crypto::secure_zero(*options.key);
    options.key.reset();
}

// What a player shows when the pack cannot be opened or read for one of the reasons protection creates (fa/core/pack.h
// PackErrorKind): a player's words, no file names, no mention of keys. Empty for any other error. The technical detail
// (`error.message`) goes to the log by the caller.
std::string protected_pack_message(const fa::Error& error) {
    switch (fa::pack_error_kind(error)) {
        case fa::PackErrorKind::Tampered:
        case fa::PackErrorKind::NotSigned:
        case fa::PackErrorKind::UntrustedSigner:
            return "The game's files were changed or damaged. Install the game again.";
        case fa::PackErrorKind::KeyMissing:
        case fa::PackErrorKind::WrongKey:
            return "This copy of the game cannot open its files: its game.pak does not belong to this program. "
                   "Install the game again, with the game.pak that came with it.";
        case fa::PackErrorKind::Other: break;
    }
    return {};
}

// What a protected player says when it has no game.pak of its own to run (it never runs a loose game folder).
[[maybe_unused]] const char* const kProtectedNoPackMessage =  // the web entry point does not use it
    "This copy of the game cannot open its files: its game.pak is missing. Install the game again.";
#endif

}  // namespace

#if defined(FA_PLAYER_VULKAN_VARIANT)
namespace {

// What the Vulkan player does at start: draw the game itself (Vulkan, or its own sokol backend when the OpenGL player
// is not there), or hand over to the OpenGL player because the game asks for OpenGL or Vulkan cannot start. The same
// order of choices as the engine's (fa/runtime/gpu_backend_choice.h); `glPlayerPresent` says whether the OpenGL player
// is there. A Vulkan device is tried (and dropped) only when this process would draw with Vulkan and could hand over.
fa::GpuLaunchDecision vulkan_player_decision(const fa::EngineConfig& cfg, const fa::ProjectSettings& project,
                                             bool glPlayerPresent, bool checkRun, std::string* vulkanFailure) {
    fa::GpuBackendInputs in = fa::make_gpu_backend_inputs(cfg.gpuBackend, !cfg.memoryStorage,
                                                          checkRun ? fa::GpuBackend::Default : fa::GpuBackend::Vulkan,
                                                          project.renderBackend, nullptr);
    fa::GpuLaunchInput li;
    li.vulkanPlayer = true;
    li.glPlayerPresent = glPlayerPresent;
    auto choice = fa::choose_gpu_backend(in);
    if (!choice.ok()) return fa::GpuLaunchDecision{};  // the engine reports the bad name when it starts
    li.backend = choice.value().backend;
    li.fallbackFrom = choice.value().fallbackFrom;
    if (li.backend == fa::GpuBackend::Vulkan && li.fallbackFrom.empty() && glPlayerPresent)
        if (auto probe = fa::probe_gpu_backend(fa::GpuBackend::Vulkan); !probe.ok())
            li.vulkanFailure = probe.error().message;
    if (vulkanFailure) *vulkanFailure = li.vulkanFailure;
    return fa::decide_gpu_launch(li);
}

}  // namespace
#endif

#if defined(__EMSCRIPTEN__)
// ------------------------------------------------------------------------------------------------
// Web (WebAssembly in a browser page: platforms/web/shell.html, `factoria export --platform web`)
// ------------------------------------------------------------------------------------------------
// The page writes the game pack to /game.pak in the in-memory file system before main() runs. sapp_run() returns at once
// here and the frames come from requestAnimationFrame, so nothing the frame callbacks use may live on main()'s stack: the
// engine is owned by the shared state inside the AppDesc, which to_sapp_desc copies to a static.
#include <emscripten.h>

#include <cstdlib>

#include "fa/platform/webxr.h"

namespace {

constexpr const char* kWebPack = "/game.pak";

// Shows a problem on the page in plain words (Module.faFatal, set by the page) and in the console. The page keeps the loading
// screen's place for it.
EM_JS(void, fa_web_fatal, (const char* text), {
    const message = UTF8ToString(text);
    console.error(message);
    if (Module.faFatal) Module.faFatal(message);
});

// The page hides its loading screen (Module.faReady, optional).
EM_JS(void, fa_web_ready, (), {
    if (Module.faReady) Module.faReady();
});

int web_error(const std::string& text) {
    fa_web_fatal(text.c_str());
    return 1;
}

// ---- Where the page runs (export.web: allowedHosts, frameAncestors, fallbackUrl) -----------------------------------------
// What the browser tells the page about its place. Each string comes back in a malloc'd UTF-8 buffer.
// clang-format off
EM_JS(char*, fa_web_location_host, (), {
    return stringToNewUTF8(String(window.location.host));
});
EM_JS(char*, fa_web_location_origin, (), {
    return stringToNewUTF8(String(window.location.origin));
});
// 1 when another page holds this one in a frame (window.top is not this window). A browser that cannot say counts as framed.
EM_JS(int, fa_web_is_framed, (), {
    try { return window.self !== window.top ? 1 : 0; } catch (e) { return 1; }
});
// The origins of the pages that frame this one, the nearest first, one per line: location.ancestorOrigins where the browser
// has it (Chromium, Safari), else the origin of document.referrer (Firefox: the nearest frame only). Empty when it says nothing.
EM_JS(char*, fa_web_ancestor_origins, (), {
    const out = [];
    try {
        const list = window.location.ancestorOrigins;
        if (list && list.length) {
            for (let i = 0; i < list.length; ++i) out.push(String(list[i]));
        } else if (document.referrer) {
            out.push(new URL(document.referrer).origin);
        }
    } catch (e) {}
    return stringToNewUTF8(out.join('\n'));
});
// The page of the developer, in place of the game: the address bar goes there, and Back does not return to the copy.
EM_JS(void, fa_web_redirect, (const char* url), {
    window.location.replace(UTF8ToString(url));
});
// A refusal on the loading page (Module.faBlocked, set by the page): the message and, when there is one, a link to the
// developer's page that opens in a new tab. An older page without it shows the address under the message.
EM_JS(void, fa_web_blocked, (const char* text, const char* url), {
    const message = UTF8ToString(text);
    const link = UTF8ToString(url);
    console.error(message);
    if (Module.faBlocked) Module.faBlocked(message, link);
    else if (Module.faFatal) Module.faFatal(link ? message + '\n' + link : message);
});
// clang-format on

std::string take_js_string(char* text) {
    std::string out = text ? text : "";
    std::free(text);
    return out;
}

// export.web of the game's factoria.json: true when the game may start here. Otherwise the page already shows why, or is on
// its way to the developer's page, and the game must not start. What is shown never says what is allowed.
bool web_place_allowed(const fa::Json& projectRaw) {
    const fa::WebAccessRules rules = fa::web_access_rules(projectRaw);
    if (!rules.active()) return true;
    fa::WebHostInputs in;
    in.host = take_js_string(fa_web_location_host());
    in.origin = take_js_string(fa_web_location_origin());
    in.framed = fa_web_is_framed() != 0;
    if (in.framed)
        for (const std::string& origin : fa::split(take_js_string(fa_web_ancestor_origins()), '\n'))
            in.ancestors.push_back(origin);
    const fa::WebHostVerdict verdict = fa::web_host_verdict(in, rules.allowedHosts, rules.frameAncestors);
    if (verdict.allow()) return true;
    fa::log(fa::LogLevel::Error, "player", "the game does not start here: " + verdict.reason);
    const bool usable = fa::web_fallback_url_usable(rules.fallbackUrl);
    if (usable && !in.framed) {
        fa_web_redirect(rules.fallbackUrl.c_str());  // the page is going away: nothing else is shown
        return false;
    }
    std::string message;
    if (verdict.refusal == fa::WebHostRefusal::Host)
        message = "This game is not available at " + (in.host.empty() ? std::string("this address") : in.host) + ".";
    else if (verdict.refusal == fa::WebHostRefusal::FramedUnknown)
        message = "This browser did not say which page shows the game.";
    else
        message = "This game cannot be shown inside another page.";
    message += usable ? "\nOpen it on its own page:" : "\nLook for the game on its official page.";
    fa_web_blocked(message.c_str(), usable ? rules.fallbackUrl.c_str() : "");
    return false;
}

bool web_has_xr_settings(const fa::Json& projectRaw) {
    const auto exp = projectRaw.find("export");
    if (exp == projectRaw.end() || !exp->is_object()) return false;
    const auto web = exp->find("web");
    return web != exp->end() && web->is_object() && web->contains("xr");
}

// The state of the start, which continues after the save folder is loaded from the browser's storage (asynchronous).
fa::EngineConfig g_cfg;

void start_game() {
    fa::AppDesc desc = fa::make_app_desc(g_cfg);  // == what run_windowed() does
    desc.fullscreen = false;                      // a page cannot start fullscreen: the browser wants a click first
    fa::run_app(desc);                            // returns at once; the browser calls the frame callback
    fa_web_ready();
}

}  // namespace

int main() {
    touch_player_slot();
    // Keeps the fingerprint marker in the wasm: `factoria setup webplayer` and the web export read it to see that this
    // player and factoria come from the same commit.
    fa::log(fa::LogLevel::Debug, "player",
            std::string("factoria_player " FA_ENGINE_VERSION " (build ") + fa::build_fingerprint() + ")");
    if (!fa::fs::exists(kWebPack)) {
        return web_error(
            std::string("error: ") + kWebPack +
            " is missing: the page must write the game pack there before "
            "the player starts.\nhint: use the index.html that `factoria export --platform web` writes, next to "
            "factoria_player.js, factoria_player.wasm and game.pak, and serve the folder over http (a file:// "
            "page cannot load them).\n");
    }
    // From here on every project-relative read of the engine (factoria.json, scenes, assets, scripts) comes out of the pack.
    {
        fa::PackOpenOptions packOptions = slot_pack_options();
        const bool guarded = is_protected(packOptions);
        auto mounted = fa::fs::mount_pack(kWebPack, packOptions);
        wipe_pack_options(packOptions);
        if (!mounted.ok()) {
            fa::log(fa::LogLevel::Error, "player", "game.pak: " + mounted.error().to_string());
            const std::string said = protected_pack_message(mounted.error());
            return web_error(said.empty() ? "error: " + mounted.error().to_string() : said);
        }
        // A block is checked when it is read: a changed one that something loads later stops the game here too, not
        // only a failed read that the game could go on after.
        if (guarded)
            fa::fs::set_pack_tamper_handler([](const fa::Error& error) {
                fa::log(fa::LogLevel::Error, "player", "game.pak: " + error.to_string());
                web_error(protected_pack_message(error));
                emscripten_force_exit(1);
            });
    }
    fa::fs::set_project_root("/game");
    if (!fa::fs::exists(fa::kProjectFileName))
        return web_error(std::string("error: no ") + fa::kProjectFileName + " in " + kWebPack +
                         ".\nhint: game.pak must be the pack `factoria export --release` writes.");
    g_cfg.projectDir = "/game";
    g_cfg.hotReload = false;
    g_cfg.exportedPlayer = true;  // no read checks on the script API objects, errors may blame an old player
    g_cfg.projectTrusted = [] { return true; };  // the export's own plugins (the web build has none that load)
    g_cfg.platformFallback = "none";  // a shipped game never gets the fake store: no free purchases (docs/PLATFORM.md)
    g_cfg.startupMessage = [](const std::string& message) { web_error(message); };  // e.g. the game needs a headset
    auto proj = fa::load_project(g_cfg.projectDir);
    if (!proj.ok()) {
        const std::string said = protected_pack_message(proj.error());
        if (!said.empty()) fa::log(fa::LogLevel::Error, "player", proj.error().to_string());
        return web_error(said.empty() ? "error: " + proj.error().to_string() : said);
    }

    // export.web: the host the page runs on and the pages that frame it (docs/exporting/EXPORTING_WEB.md). Before the save folder
    // is touched and before any game code runs; a refusal ends main() like the errors above.
    if (!web_place_allowed(proj->raw)) return 0;

    // The save folder is the only persistent part of the file system: /save/<game id> lives in the browser's IndexedDB
    // (one database per game, so games on one site do not share saves). log.txt and crash reports are not written: the log
    // goes to the browser console.
    std::string id = proj->id.empty() ? "factoria-game" : proj->id;
    for (char& c : id)
        if (!std::isalnum(static_cast<unsigned char>(c)) && c != '-' && c != '_' && c != '.') c = '_';
    const stdfs::path saveDir = stdfs::path("/save") / id;
    fa::fs::set_user_dir(saveDir);
    // A game with a headset (factoria.json "xr".start, export.web.xr): the window's graphics context is made on the
    // headset's GPU from the start, so entering it loses nothing. Before start_game(), which makes the context.
    if (proj->xr.start != "off" || web_has_xr_settings(proj->raw)) fa::xr::web::prepare_browser(true);
    fa::fs::restore_user_dir(saveDir, start_game);  // calls start_game() once the saves are loaded
    return 0;                                       // the runtime stays alive: the page runs the frames
}

#elif !defined(FA_PLAYER_MOBILE)
// ------------------------------------------------------------------------------------------------
// Desktop
// ------------------------------------------------------------------------------------------------
#include <cerrno>
#include <csignal>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <mutex>

#if defined(_WIN32)
#include <windows.h>
#else
#include <fcntl.h>
#include <unistd.h>
#if defined(__APPLE__)
#include <mach-o/dyld.h>
#endif
#endif

namespace {

stdfs::path executable_dir() {
#if defined(_WIN32)
    // Grow the buffer while the name is truncated (n == size): 1040, 2080, ... up to 32768 characters (a path is at most
    // 32767), and give up when that one is truncated too.
    for (DWORD size = MAX_PATH * 4;; size = std::min<DWORD>(size * 2, 32768)) {
        std::wstring buf(size, L'\0');
        const DWORD n = GetModuleFileNameW(nullptr, buf.data(), size);
        if (n == 0) break;
        if (n < size) return stdfs::path(buf.substr(0, n)).parent_path();
        if (size >= 32768) break;
    }
#elif defined(__APPLE__)
    std::error_code ec;
    char buf[4096];
    uint32_t size = sizeof(buf);
    if (_NSGetExecutablePath(buf, &size) == 0) return stdfs::weakly_canonical(buf, ec).parent_path();
#else
    std::error_code ec;
    stdfs::path p = stdfs::read_symlink("/proc/self/exe", ec);
    if (!ec) return p.parent_path();
#endif
    return stdfs::path();  // unknown: nothing counts as "next to the executable"
}

// Set by the Vulkan player just before it hands the game to the OpenGL one (Linux), after saying the "ignored" lines.
// The OpenGL player reads it and removes it from its environment, so the game's own child processes do not inherit it.
constexpr const char* kIgnoredSaidEnv = "FA_INTERNAL_IGNORED_SAID";

// True when the variable is set; it is removed from the environment then (and there is nothing to remove otherwise).
bool take_ignored_said_env() {
    const bool said = std::getenv(kIgnoredSaidEnv) != nullptr;
    if (said) {
#if defined(_WIN32)
        _putenv_s(kIgnoredSaidEnv, "");  // an empty value removes the variable
#else
        ::unsetenv(kIgnoredSaidEnv);
#endif
    }
    return said;
}

// Only inside a macOS bundle (<name>.app/Contents/MacOS/<exe>) are ../Resources and ../Frameworks the game's own: a
// player installed in some folder does not trust that folder's siblings. A function, so no condition on it is a
// constant (MSVC C4127) on the platforms that have no bundle.
bool in_macos_bundle(const stdfs::path& exeDir) {
#if defined(__APPLE__)
    return !exeDir.empty() && exeDir.filename() == "MacOS";
#else
    (void)exeDir;
    return false;
#endif
}

bool has_project(const stdfs::path& dir) {
    std::error_code ec;
    return stdfs::exists(dir / fa::kProjectFileName, ec);
}

// Writable per-user directory for save games of a shipped game.
stdfs::path desktop_user_dir(const std::string& gameId) {
#if defined(_WIN32)
    const char* base = std::getenv("APPDATA");
    stdfs::path root = base ? stdfs::path(base) : stdfs::temp_directory_path();
#elif defined(__APPLE__)
    const char* home = std::getenv("HOME");
    stdfs::path root = stdfs::path(home ? home : ".") / "Library" / "Application Support";
#else
    const char* home = std::getenv("HOME");
    const char* xdg = std::getenv("XDG_DATA_HOME");
    stdfs::path root = xdg && *xdg ? stdfs::path(xdg) : stdfs::path(home ? home : ".") / ".local" / "share";
#endif
    return root / (gameId.empty() ? "factoria-game" : gameId);
}

// Every log line also goes to <save folder>/log.txt, rewritten on each start: a double-clicked game has no console, and
// this is the file a player can send with a bug report. A player that another player started in its place (the Vulkan
// player handing the game to the OpenGL one, FA_GPU_FALLBACK_FROM) appends instead, so the lines of the player that
// failed stay in the file above its own. Every line is written to the file at once (nothing is buffered, so nothing is
// lost when the process is replaced by exec), and the file is not inherited by the player that replaces this one.
void log_to_file(const stdfs::path& dir) {
    static std::mutex mutex;
    std::error_code ec;
    stdfs::create_directories(dir, ec);
    const char* from = std::getenv(fa::kGpuFallbackFromEnv);
    const bool append = from && *from;
#if defined(_WIN32)
    static std::ofstream file;
    file.open(dir / "log.txt", std::ios::binary | (append ? std::ios::app : std::ios::trunc));
    if (!file) return;
    fa::add_log_sink([](const fa::LogEntry& e) {
        std::lock_guard<std::mutex> lock(mutex);
        file << fa::format_log_line(e) << '\n' << std::flush;
    });
#else
    static int fd = -1;
    const stdfs::path path = dir / "log.txt";
    fd = ::open(path.c_str(), O_WRONLY | O_CREAT | O_CLOEXEC | (append ? O_APPEND : O_TRUNC), 0644);
    if (fd < 0) return;
    fa::add_log_sink([](const fa::LogEntry& e) {
        const std::string line = fa::format_log_line(e) + '\n';
        std::lock_guard<std::mutex> lock(mutex);
        const char* data = line.data();
        std::size_t left = line.size();
        while (left > 0) {
            const ssize_t n = ::write(fd, data, left);
            if (n < 0 && errno == EINTR) continue;
            if (n <= 0) break;
            data += n;
            left -= static_cast<std::size_t>(n);
        }
    });
#endif
}

// A crash leaves <save folder>/crashes/crash-<time>.txt (and .dmp on Windows) next to log.txt. The next start says so
// once.
void report_crashes_to_file(const stdfs::path& saveDir, const fa::ProjectSettings& project) {
    fa::CrashReporterOptions crash;
    crash.dir = saveDir / "crashes";
    crash.info = {"game: " + project.name + " " + project.version, "game id: " + project.id};
    if (auto r = fa::install_crash_reporter(crash); !r.ok()) {
        FA_WARN("player", "crash reports are off: {}", r.error().to_string());
        return;
    }
    if (auto previous = fa::take_previous_crash_report(crash.dir); !previous.empty())
        FA_WARN("player", "the previous run crashed; the report is {}", previous.string());
}

#if defined(_WIN32)
bool g_noConsole = false;  // double-clicked: nobody sees stderr

// factoria_player.exe is a GUI program (player/CMakeLists.txt), so a game opens no console window. Started from a
// terminal, it still prints there: an output the terminal did not redirect is pointed at the terminal's console.
// (The terminal does not wait for a GUI program; `start /wait game.exe` does.)
void attach_parent_console() {
    const bool outOk = GetFileType(GetStdHandle(STD_OUTPUT_HANDLE)) != FILE_TYPE_UNKNOWN;
    const bool errOk = GetFileType(GetStdHandle(STD_ERROR_HANDLE)) != FILE_TYPE_UNKNOWN;
    if (outOk && errOk) return;  // redirected
    if (!AttachConsole(ATTACH_PARENT_PROCESS)) {
        g_noConsole = !errOk;
        return;
    }
    FILE* f = nullptr;
    if (!outOk) freopen_s(&f, "CONOUT$", "w", stdout);
    if (!errOk) freopen_s(&f, "CONOUT$", "w", stderr);
}
#endif

// The dedicated server (--server, or fa::kServerMarkerFile next to the player): Ctrl+C, SIGINT and SIGTERM ask it to
// end, and asked twice the process ends at once.
std::atomic<bool> g_serverStop{false};
std::atomic<bool> g_serverDone{false};

#if defined(_WIN32)
BOOL WINAPI on_server_console(DWORD event) {
    if (g_serverStop.exchange(true)) return FALSE;
    // The window closing, a log off, a shutdown: the process ends when this returns, so the server stops first.
    if (event != CTRL_C_EVENT && event != CTRL_BREAK_EVENT)
        for (int i = 0; i < 400 && !g_serverDone.load(); ++i) Sleep(10);
    return TRUE;
}
#else
extern "C" void on_server_signal(int sig) {
    g_serverStop.store(true);
    std::signal(sig, SIG_DFL);
}
#endif

int serve(const fa::EngineConfig& cfg, fa::ServerRunOptions options) {
    // A server's log is its standard output (and log.txt, as in a game).
    fa::add_log_sink([](const fa::LogEntry& entry) {
        const std::string line = fa::format_log_line(entry) + "\n";
        std::fwrite(line.data(), 1, line.size(), stdout);
        std::fflush(stdout);
    });
    fa::set_log_stderr_filter([](const fa::LogEntry&) { return false; });
#if defined(_WIN32)
    SetConsoleOutputCP(CP_UTF8);
    SetConsoleCtrlHandler(on_server_console, TRUE);
#else
    std::signal(SIGINT, on_server_signal);
    std::signal(SIGTERM, on_server_signal);
    std::signal(SIGPIPE, SIG_IGN);  // whoever read the log went away: the match goes on
#endif
    options.stop = &g_serverStop;
    const int code = fa::run_server(cfg, options);
    g_serverDone.store(true);
    return code;
}

// An error before the game starts (there is no log file yet): on stderr, and in a message box when nobody sees stderr.
int startup_error(const std::string& text) {
    std::fprintf(stderr, "%s", text.c_str());
#if defined(_WIN32)
    if (g_noConsole) {
        // The text is UTF-8 (a plugin's sentence, a path): widened as such, never through the ANSI code page.
        const int length = MultiByteToWideChar(CP_UTF8, 0, text.c_str(), -1, nullptr, 0);
        std::wstring wide(length > 0 ? static_cast<std::size_t>(length) : 1, L'\0');
        if (length > 0) MultiByteToWideChar(CP_UTF8, 0, text.c_str(), -1, wide.data(), length);
        MessageBoxW(nullptr, wide.c_str(), L"Cannot start the game",
                    MB_OK | MB_ICONERROR | MB_TOPMOST | MB_SETFOREGROUND);
    }
#endif
    return 1;
}

#if !defined(FA_PLAYER_MOBILE)
// A block of the pack failed its check while the game ran (see the handler installed in main): say so and end the
// process.
// It may be called from several threads at once; the first says it (on Windows in a message box, which waits for its
// button), the others wait until that thread ends the process, so the player never shows two boxes.
[[noreturn]] void end_game_changed(const fa::Error& error) {
    static std::atomic_flag said = ATOMIC_FLAG_INIT;
    if (said.test_and_set()) {
        for (;;) std::this_thread::sleep_for(std::chrono::seconds(1));
    }
    fa::log(fa::LogLevel::Error, "player", "game.pak: " + error.to_string());
    startup_error(protected_pack_message(error) + "\n");
    std::fflush(nullptr);
    std::_Exit(1);
}
#endif

void print_usage() {
    std::puts(
        "factoria_player [projectDir | game.pak] [--scene <scene path>] [--fullscreen] [--frames N]\n"
        "                [--input <replay.json>] [--dump-state <file>] [--screenshot <file>] [--persist-storage]\n"
        "                [--server [--port N] [--address A] [--max-peers N]] [--version] [--help]\n"
#if defined(FA_PLAYER_LIVE)
        "                [--live <pairing file>] [--headless]\n"
        "  --live F    the development player: the pairing file of the computer (`project.live` writes it in the "
        "project's\n"
        "              .factoria folder, the default). Its changes to scripts and scenes reach the running game.\n"
        "  --headless  no window: run at 60 frames a second, until --frames or game.quit()\n"
#endif
        "  projectDir  folder containing factoria.json, or a game.pak (default: ./game next to the executable, else\n"
        "              ./game.pak next to it, else the current directory). Only the game next to the executable is\n"
        "              trusted: for a folder or pack given here, native plugins stay closed and tools and tests that\n"
        "              ask for more than read and state are skipped; use `factoria trust` and `factoria run` for it.\n"
        "  --scene     start scene override, project-relative (e.g. scenes/level2.scene.json)\n"
        "              A release build (game.pak made by `export --release`) runs only its own pack: projectDir and\n"
        "              --scene are ignored there, with a line on stderr. A player with keys in it (an export with\n"
        "              export.protect) runs only its own game.pak next to it, and does not start without it.\n"
        "  --fullscreen  start fullscreen (overrides factoria.json display.fullscreen)\n"
        "  --frames N  draw N frames, then exit: 0, or 1 when a script failed (a crash exits non-zero too); for CI "
        "smoke tests\n"
        "  --input F   play an input replay (the JSON `input.record` writes, the one `factoria run --input` plays); "
        "needs --frames\n"
        "  --dump-state F  write the world state JSON after the last frame (= `factoria run --state-out`); needs "
        "--frames\n"
        "  --screenshot F  write a PNG of the last frame (= `factoria run --screenshot-at N-1`); needs --frames\n"
        "  --persist-storage  with those three: scripts' storage.* and the save files write to the game's real user "
        "folder\n"
        "              (the container of a sandboxed Mac App Store build) instead of staying in memory; needs "
        "--frames\n"
        "              these three run headless (no window, deterministic, fixed time step) like `factoria run "
        "--headless\n"
        "              --frames N`, so a shipped build can be checked by script and compared with the editor's run;\n"
        "              exit 0, 1 when a script failed, 2 for a missing or bad file\n"
        "  --server    a dedicated server: no window, no GPU, no sound; it hosts the multiplayer session with "
        "factoria.json\n"
        "              \"net\": {\"server\"}, logs to stdout and ends cleanly on Ctrl+C or SIGTERM. --port, --address "
        "(default\n"
        "              \"*\": every address), --max-peers and --scene win over the project; --frames N stops after N "
        "steps.\n"
        "  +connect_lobby ID, +net_invite TEXT  an invitation to a lobby (Steam passes the first): the game gets "
        "netInvite\n"
        "  --version   print the engine version (the one `factoria version` prints) and exit");
}

}  // namespace

int main(int argc, char** argv) {
    touch_player_slot();
#if defined(_WIN32)
    // Before anything can load a library: none is searched in the current folder or on PATH (fa/core/dll_search.h). A
    // refusal is said on stderr and the game goes on (it is not worth a message box).
    std::string dllSearchWhy;
    const bool dllSearchRestricted = fa::restrict_dll_search(&dllSearchWhy);
    attach_parent_console();
    if (!dllSearchRestricted) std::fprintf(stderr, "warning: %s\n", dllSearchWhy.c_str());
#endif
    std::string projectArg, scene, invite;
    bool fullscreen = false;
    int frames = 0;
    std::string inputArg, dumpStateArg, screenshotArg;
    bool persistStorage = false;
    bool serverFlag = false;
    fa::ServerRunOptions server;
    server.host = fa::Json::object();
#if defined(FA_PLAYER_LIVE)
    std::string liveArg;
    bool headlessLive = false;
#endif
    for (int i = 1; i < argc; ++i) {
        std::string a = argv[i];
        if (a == "--help" || a == "-h") {
            print_usage();
            return 0;
        } else if (a == "--version") {
            std::printf("factoria_player %s (build %s)\n", FA_ENGINE_VERSION, fa::build_fingerprint());
            return 0;
        } else if (a == "--fullscreen") {
            fullscreen = true;
        } else if (a == "--persist-storage") {
            persistStorage = true;
#if defined(FA_PLAYER_LIVE)
        } else if (a == "--headless") {
            headlessLive = true;
        } else if (a == "--live" || a.rfind("--live=", 0) == 0) {
            liveArg = a == "--live" ? (i + 1 < argc ? argv[++i] : "") : a.substr(7);
            if (liveArg.empty()) {
                std::fprintf(stderr, "error: --live needs the pairing file, e.g. --live .factoria/live-pairing.json\n");
                return 2;
            }
#endif
        } else if (a == "--server") {
            serverFlag = true;
        } else if (const std::size_t cut = a.find('='), flagLen = std::min(cut, a.size());
                   a.compare(0, flagLen, "--port") == 0 || a.compare(0, flagLen, "--max-peers") == 0) {
            const bool port = a[2] == 'p';
            const std::string value = cut != std::string::npos ? a.substr(cut + 1) : (i + 1 < argc ? argv[++i] : "");
            char* end = nullptr;
            const long n = std::strtol(value.c_str(), &end, 10);
            if (value.empty() || *end != 0 || n < (port ? 0 : 1) || n > (port ? 65535 : 256)) {
                std::fprintf(stderr, "error: %s needs a whole number from %s, e.g. %s\n", a.substr(0, flagLen).c_str(),
                             port ? "0 to 65535" : "1 to 256", port ? "--port 7777" : "--max-peers 16");
                return 2;
            }
            server.host[port ? "port" : "maxPeers"] = static_cast<int>(n);
        } else if (a == "--address" || a.rfind("--address=", 0) == 0) {
            const std::string value = a != "--address" ? a.substr(10) : (i + 1 < argc ? argv[++i] : "");
            if (value.empty()) {
                std::fprintf(stderr, "error: --address needs a value, e.g. --address 127.0.0.1\n");
                return 2;
            }
            server.host["address"] = value;
        } else if (a == "--scene") {
            if (i + 1 >= argc) {
                std::fprintf(stderr, "error: --scene needs a value, e.g. --scene scenes/main.scene.json\n");
                return 2;
            }
            scene = argv[++i];
        } else if (a == "--frames" || a.rfind("--frames=", 0) == 0) {
            const std::string value = a == "--frames" ? (i + 1 < argc ? argv[++i] : "") : a.substr(9);
            char* end = nullptr;
            const long n = std::strtol(value.c_str(), &end, 10);
            if (value.empty() || *end != 0 || n < 1 || n > 1000000) {
                std::fprintf(stderr,
                             "error: --frames needs a whole number of frames of at least 1, e.g. --frames 60\n");
                return 2;
            }
            frames = int(n);
        } else if (a.rfind("--scene=", 0) == 0) {
            scene = a.substr(8);
        } else if (a == "--input" || a == "--dump-state" || a == "--screenshot" || a.rfind("--input=", 0) == 0 ||
                   a.rfind("--dump-state=", 0) == 0 || a.rfind("--screenshot=", 0) == 0) {
            const std::size_t eq = a.find('=');
            const std::string name = a.substr(0, eq);
            if (eq == std::string::npos && (i + 1 >= argc || std::string(argv[i + 1]).rfind("--", 0) == 0)) {
                std::fprintf(stderr, "error: %s needs a file, e.g. %s %s\n", name.c_str(), name.c_str(),
                             name == "--input"        ? "replay.json"
                             : name == "--dump-state" ? "state.json"
                                                      : "shot.png");
                return 2;
            }
            const std::string value = eq == std::string::npos ? std::string(argv[++i]) : a.substr(eq + 1);
            if (value.empty()) {
                std::fprintf(stderr, "error: %s needs a file name, got an empty value\n", name.c_str());
                return 2;
            }
            (name == "--input" ? inputArg : name == "--dump-state" ? dumpStateArg : screenshotArg) = value;
        } else if (fa::lobby::launch_invite(argc, argv, i, invite)) {
            // An invitation accepted with the game closed (Steam starts it with "+connect_lobby <id>"): taken.
        } else if (!a.empty() && a[0] == '-') {
            std::fprintf(stderr, "error: unknown option '%s'\n", a.c_str());
            print_usage();
            return 2;
        } else {
            projectArg = a;
        }
    }

    const bool checkRun = !inputArg.empty() || !dumpStateArg.empty() || !screenshotArg.empty();
    if (checkRun && frames < 1) {
        std::fprintf(stderr, "error: --input, --dump-state and --screenshot run the game headless for a fixed number "
                             "of frames, so they need "
                             "--frames N.\nhint: e.g. factoria_player --frames 300 --input replay.json --dump-state "
                             "state.json --screenshot last.png\n");
        return 2;
    }
#if defined(FA_PLAYER_LIVE)
    if (checkRun && (headlessLive || !liveArg.empty())) {
        std::fprintf(stderr, "error: --input, --dump-state and --screenshot run a recorded, repeatable run, which the "
                             "live link would change: leave out --live and --headless.\n");
        return 2;
    }
#endif
    if (persistStorage && !checkRun) {
        std::fprintf(
            stderr,
            "error: --persist-storage applies to the headless check run (--input, --dump-state or --screenshot with "
            "--frames N); a windowed run always saves to the real folder.\n"
            "hint: e.g. factoria_player --frames 300 --input replay.json --persist-storage\n");
        return 2;
    }
    // Output and input files are relative to the current directory (not to the game, which may sit inside a pack).
    auto absolute = [](const std::string& p) {
        std::error_code e;
        return stdfs::absolute(p, e).lexically_normal().string();
    };
    std::string inputPath = inputArg.empty() ? std::string() : absolute(inputArg);
    if (!inputArg.empty()) {
        std::error_code e;
        if (!stdfs::is_regular_file(inputPath, e)) {
            std::fprintf(stderr,
                         "error: --input file '%s' does not exist (looked for %s).\nhint: record one with the "
                         "input.record command "
                         "(docs/DEBUGGING.md) and pass its path, relative to the current directory.\n",
                         inputArg.c_str(), inputPath.c_str());
            return 2;
        }
    }
    for (const std::string* out : {&dumpStateArg, &screenshotArg}) {
        if (out->empty()) continue;
        std::error_code e;
        const stdfs::path parent = stdfs::path(absolute(*out)).parent_path();
        stdfs::create_directories(parent, e);
        if (e || !stdfs::is_directory(parent, e)) {
            std::fprintf(stderr,
                         "error: cannot write '%s': the folder '%s' does not exist and cannot be created (%s).\n"
                         "hint: pass a path in a folder you can write to.\n",
                         out->c_str(), parent.string().c_str(), e.message().c_str());
            return 2;
        }
    }

    // An exported game keeps its native plugins next to the executable (Contents/Frameworks in a macOS .app); a game
    // folder passed on the command line uses the plugins' own folders, as `factoria run` does.
    stdfs::path projectDir, pluginDir, packFile;
    // Whether the game and its plugins are the files that sit next to THIS executable (an export): what the player trusts.
    // A folder or a game.pak named on the command line, or the current folder, is somebody's project, whatever sits
    // beside it (a downloaded zip can hold a pack, a factoria.json that names plugins and the libraries).
    bool fromExport = false;
    std::error_code ec;
    // The pack of a `--release` export sits next to the executable (game.pak, or ../Resources/game.pak in a macOS .app).
    // When its header says `release` the player runs ONLY that pack: no loose game folder, current folder, project
    // argument or --scene can replace the shipped game (docs/exporting/EXPORTING_DESKTOP.md, "Release build"). A
    // development pack (flags 0) and a build without a pack keep the lookup below.
    const stdfs::path exeDir = executable_dir();
    const bool inBundle = in_macos_bundle(exeDir);
    const stdfs::path resources = inBundle ? exeDir.parent_path() / "Resources" : stdfs::path();
    const bool serverMode =
        serverFlag || (!exeDir.empty() && stdfs::is_regular_file(exeDir / fa::kServerMarkerFile, ec));
    if (!serverMode && !server.host.empty()) {
        std::fprintf(stderr, "error: --port, --address and --max-peers belong to a dedicated server.\nhint: e.g. "
                             "factoria_player --server --port 7777\n");
        return 2;
    }
    if (serverMode && (checkRun || fullscreen)) {
        std::fprintf(stderr, "error: a dedicated server has no window: --input, --dump-state, --screenshot and "
                             "--fullscreen are not for it.\nhint: e.g. factoria_player --server --frames 600\n");
        return 2;
    }
    stdfs::path nextToExe, nextToExePlugins;
    if (exeDir.empty()) {
        // The executable's folder is unknown: no pack, game folder or plugin beside it can be told from the current folder's.
    } else if (stdfs::is_regular_file(exeDir / fa::kPackFileName, ec)) {
        nextToExe = exeDir / fa::kPackFileName;
        nextToExePlugins = exeDir;
    } else if (inBundle && stdfs::is_regular_file(resources / fa::kPackFileName, ec)) {
        nextToExe = resources / fa::kPackFileName;
        nextToExePlugins = exeDir.parent_path() / "Frameworks";
    }
    bool releasePack = false;
    std::vector<std::string> ignored;  // what a release build ignored of the command line, said once (flush_ignored)
    // Not said again when the Vulkan player that exec'd this one has said them already (set just before the exec).
    const bool ignoredSaidByParent = take_ignored_said_env();
    const auto flush_ignored = [&ignored, ignoredSaidByParent] {
        if (!ignoredSaidByParent)
            for (const std::string& line : ignored) std::fprintf(stderr, "%s\n", line.c_str());
        ignored.clear();
    };
    // A player whose slot holds keys (a protected export) runs ONLY a game.pak that opens with them: signed by its own
    // publisher and, with a pack key, encrypted with it, and ONLY the game.pak next to it. Not a loose game folder
    // (which would carry its own native plugins as the export's), not a folder or game.pak given as the argument, not
    // the current folder: those would run the game with the checks taken out (by deleting game.pak) or another game
    // with this player's trust, and --scene would apply to it.
    const bool guarded = [] {
        fa::PackOpenOptions probe = slot_pack_options();
        const bool has = is_protected(probe);
        wipe_pack_options(probe);
        return has;
    }();
    std::shared_ptr<const fa::PackReader> reader;  // opened once; the mount below reuses it
    if (!nextToExe.empty()) {
        fa::PackOpenOptions packOptions = slot_pack_options();
        auto opened = fa::PackReader::open(nextToExe, packOptions);
        wipe_pack_options(packOptions);
        if (!opened.ok()) {
            if (const std::string said = protected_pack_message(opened.error()); !said.empty()) {
                fa::log(fa::LogLevel::Error, "player", "game.pak: " + opened.error().to_string());
                return startup_error(said + "\n");
            }
            return startup_error("error: cannot read '" + fa::fs::path_to_utf8(nextToExe) +
                                 "' (the game.pak next to this player): " + opened.error().message +
                                 "\nhint: remove that file, or export the game again with this version of FactorIA.\n");
        }
        reader = opened.value();
        releasePack = reader->is_release() || guarded;
    }
    if (guarded && nextToExe.empty()) {
        fa::log(fa::LogLevel::Error, "player",
                "this player holds the keys of its game, so it runs only the game.pak next to it, and there is none "
                "(it does not run a game folder or a game.pak given on the command line: " +
                    (projectArg.empty() ? std::string("the 'game' folder next to it or the current folder")
                                        : "'" + projectArg + "'") +
                    ")");
        return startup_error(std::string(kProtectedNoPackMessage) + "\n");
    }
    if (releasePack) {
        const char* why = "ignored: this is a release build, it runs only its game.pak";
        // Printed once the run is settled (flush_ignored below): the Vulkan player may still hand the game to the OpenGL
        // one, which prints them itself.
        if (!projectArg.empty()) ignored.push_back(std::string(why) + " (the argument '" + projectArg + "')");
        // A server's operator owns it: the scene it runs is theirs to choose, among those of the pack.
        if (!scene.empty() && !serverMode) ignored.push_back(std::string(why) + " (--scene " + scene + ")");
        if (has_project(exeDir / "game") || (inBundle && has_project(resources / "game")))
            ignored.push_back(std::string(why) + " (the loose game folder next to it)");
        packFile = nextToExe;
        projectDir = nextToExe.parent_path() / "game";
        pluginDir = nextToExePlugins;
        fromExport = true;
        if (!serverMode) scene.clear();
    } else if (!projectArg.empty()) {
        if (stdfs::is_regular_file(projectArg, ec)) {  // factoria_player path/to/game.pak
            packFile = projectArg;
            projectDir = packFile.parent_path() / "game";
            pluginDir = packFile.parent_path();
        } else {
            projectDir = projectArg;
        }
    } else {
        if (!exeDir.empty() && has_project(exeDir / "game")) {
            projectDir = exeDir / "game";
            pluginDir = exeDir;
            fromExport = true;
        } else if (inBundle && has_project(resources / "game")) {
            projectDir = resources / "game";
            pluginDir = exeDir.parent_path() / "Frameworks";
            fromExport = true;
        } else if (!nextToExe.empty()) {  // a development pack: the whole game in one file
            packFile = nextToExe;
            projectDir = nextToExe.parent_path() / "game";
            pluginDir = nextToExePlugins;
            fromExport = true;
        } else {
            projectDir = stdfs::current_path();
        }
    }
    if (!packFile.empty()) {
        // From here on every project-relative read of the engine (factoria.json, scenes, assets, scripts) comes out of the pack.
        fa::PackOpenOptions packOptions = slot_pack_options();
        auto mounted =
            reader && packFile == nextToExe ? fa::fs::mount_pack(reader) : fa::fs::mount_pack(packFile, packOptions);
        wipe_pack_options(packOptions);
        if (!mounted.ok()) {
            flush_ignored();
            if (const std::string said = protected_pack_message(mounted.error()); !said.empty()) {
                fa::log(fa::LogLevel::Error, "player", "game.pak: " + mounted.error().to_string());
                return startup_error(said + "\n");
            }
            return startup_error("error: " + mounted.error().to_string() + "\n");
        }
        // A block is checked when it is read: a changed one that something loads later (an asset a few frames into the
        // game) ends the game here, with the same words, instead of a failed load the game could go on after. May run
        // on a worker thread, which is why it ends the process and does not return.
        if (guarded) fa::fs::set_pack_tamper_handler([](const fa::Error& error) { end_game_changed(error); });
        fa::fs::set_project_root(projectDir);
    }
    if (packFile.empty() ? !has_project(projectDir) : !fa::fs::exists(fa::kProjectFileName)) {
        flush_ignored();
        return startup_error(
            std::string("error: no ") + fa::kProjectFileName + " in '" +
            (packFile.empty() ? projectDir : packFile).string() +
            "'.\nhint: pass the game folder (factoria_player path/to/game) or a game.pak, or put the game in a 'game' "
            "folder or a game.pak next to the executable (`factoria export` does this).\n");
    }

    fa::EngineConfig cfg;
    cfg.projectDir = projectDir.string();
    cfg.scene = scene;
    cfg.hotReload = false;
    cfg.exportedPlayer = true;  // no read checks on the script API objects, errors may blame an old player
    cfg.invite = invite;
    // Only a game that came out of an export trusts its plugins: the files that sit next to this executable (its game.pak or
    // game folder and the libraries beside them). A game folder or game.pak named on the command line, or the current
    // folder, is somebody's project: its plugins (pluginDir may still say where their libraries are) stay shut until the
    // project is trusted and run with `factoria run`; the player cannot read the trust record and has no flag that skips it.
    if (fromExport) cfg.projectTrusted = [] { return true; };
    cfg.maxFrames = frames;
    cfg.startupMessage = [](const std::string& message) { startup_error(message + "\n"); };  // a plugin ended the game
    cfg.pluginDir = fa::fs::path_to_utf8(pluginDir);  // UTF-8, as the plugin loader reads it
    cfg.platformFallback = "none";  // a shipped game never gets the fake store: no free purchases (docs/PLATFORM.md)
    if (auto proj = fa::load_project(cfg.projectDir); proj.ok()) {
        fa::fs::set_user_dir(desktop_user_dir(proj->id));
        // First, so the Vulkan player's own lines are in the file and the OpenGL player that it starts in its place
        // appends to this run's log.txt (log_to_file) instead of to the one of an earlier run.
        log_to_file(fa::fs::user_dir());
#if defined(FA_PLAYER_VULKAN_VARIANT)
        cfg.memoryStorage = checkRun && !persistStorage;
        // A check run (--input, --dump-state, --screenshot) in "auto" draws like `factoria run --headless`, with the
        // OpenGL backend, so its state and pixels match that run byte for byte; FA_GPU_BACKEND=vulkan (or the game's
        // renderBackend) still checks the Vulkan path.
        cfg.gpuBackendAuto = checkRun ? fa::GpuBackend::Default : fa::GpuBackend::Vulkan;
        const stdfs::path glPlayer = serverMode ? stdfs::path() : fa::gl_player_path();  // a server draws nothing
        const std::vector<std::string> args(argv, argv + argc);
        std::string vulkanFailure;
        const fa::GpuLaunchDecision launch =
            serverMode ? fa::GpuLaunchDecision{}
                       : vulkan_player_decision(cfg, *proj, !glPlayer.empty(), checkRun, &vulkanFailure);
        bool execFailed = false;
        if (launch.action != fa::GpuLaunchAction::Stay) {
            const bool fallback = launch.action == fa::GpuLaunchAction::FallBackToGl;
            auto r = fa::exec_gl_player(glPlayer, args, fallback ? "vulkan" : "", vulkanFailure);
            // Only back here when the exec failed: this player draws with its own sokol backend.
            std::fprintf(stderr, "warning: %s (%s)\n", r.error().message.c_str(), launch.reason.c_str());
            execFailed = true;
        }
        // A window that cannot draw with Vulkan (its surface or swapchain): the OpenGL player takes over, once. Not
        // when that exec has just failed: it would fail again the same way.
        if (!execFailed && !glPlayer.empty() && !std::getenv(fa::kGpuFallbackFromEnv)) {
            cfg.gpuBackendFailed = [glPlayer, args](const std::string& backend, const std::string& why) {
                if (backend != "vulkan") return;
                // This player has said the "ignored" lines (flush_ignored); the OpenGL one must not say them again.
                ::setenv(kIgnoredSaidEnv, "1", 1);
                auto r = fa::exec_gl_player(glPlayer, args, backend, why);
                ::unsetenv(kIgnoredSaidEnv);  // only back here when the exec failed
                FA_WARN("player", "{}; this player draws with its own sokol backend", r.error().message);
            };
        }
#endif
        // The Vulkan player that started the OpenGL one in its place has exec'd by now: its lines are the OpenGL player's.
        flush_ignored();
        report_crashes_to_file(fa::fs::user_dir(), *proj);
    } else {
        flush_ignored();
        if (const std::string said = protected_pack_message(proj.error()); !said.empty()) {
            fa::log(fa::LogLevel::Error, "player", proj.error().to_string());
            return startup_error(said + "\n");
        }
        return startup_error("error: " + proj.error().to_string() + "\n");
    }
    if (serverMode) {
        server.frames = frames;
        return serve(cfg, std::move(server));
    }
    if (checkRun) {
        // The same path as `factoria run --headless --frames N` (tools/cli/src/common.cpp apply_headless_config): the same
        // seed, fixed time step, in-memory storage (unless --persist-storage) and fake platform, so the state and the pixels
        // equal the CLI's.
        cfg.headless = true;
        cfg.audioDevice = false;
        cfg.renderMode = fa::RenderMode::OnDemand;
        cfg.memoryStorage = !persistStorage;
        cfg.platformBackend = "fake";
        cfg.maxFrames = 0;
        fa::HeadlessRunOptions ho;
        ho.frames = frames;
        ho.inputReplayPath = inputPath;
        if (!screenshotArg.empty()) {
            ho.screenshotFrames = {frames - 1};
            ho.screenshotPattern = absolute(screenshotArg);
        }
        if (!dumpStateArg.empty()) ho.stateOutPath = absolute(dumpStateArg);
        ho.failOnScriptError = true;
        fa::Json report = fa::Json::object();
        const int code = fa::run_headless(cfg, ho, &report);
        for (const char* key : {"scriptErrors", "sceneErrors"})
            if (report.contains(key) && report[key].is_array())
                for (const auto& e : report[key])
                    std::fprintf(stderr, "%s: %s\n", key,
                                 e.is_string() ? e.get<std::string>().c_str() : e.dump().c_str());
        if (report.contains("problems") && report["problems"].is_array())
            for (const auto& pr : report["problems"])
                std::fprintf(stderr, "warning: %s\n",
                             pr.is_string() ? pr.get<std::string>().c_str() : pr.dump().c_str());
        if (report.contains("error") && report["error"].is_string())
            std::fprintf(stderr, "error: %s\n", report["error"].get<std::string>().c_str());
        if (code == 0) std::printf("OK: ran %d frames headless\n", frames);
        if (code == 0 && !screenshotArg.empty() && !stdfs::exists(ho.screenshotPattern, ec))
            std::fprintf(stderr, "warning: no screenshot was written to %s\n", ho.screenshotPattern.c_str());
        return code == 0 ? 0 : (code == 2 ? 2 : 1);
    }
#if defined(FA_PLAYER_LIVE)
    if (!checkRun) {
        player_live::Options live;
        // Next to the game: the project's folder, or the folder of the pack it runs.
        live.pairingFile = !liveArg.empty() ? stdfs::path(liveArg)
                                            : (packFile.empty() ? projectDir : packFile.parent_path()) / ".factoria" /
                                                  "live-pairing.json";
        live.headless = headlessLive;
        live.frames = frames;
        if (releasePack) {
            live.refused = "this is a release build";
        } else if (!packFile.empty()) {
            auto pack = fa::PackReader::open(packFile);
            if (!pack.ok() || pack.value()->is_encrypted() || pack.value()->is_release())
                live.refused = "the game pack is encrypted or a release build";
        }
        return player_live::run(cfg, fullscreen, live);
    }
#endif
    fa::AppDesc desc = fa::make_app_desc(cfg);  // == what run_windowed() does
    if (fullscreen) desc.fullscreen = true;
    return fa::run_app(desc);
}

#else
// ------------------------------------------------------------------------------------------------
// Mobile: sokol_app owns the process entry point and calls sokol_main().
// ------------------------------------------------------------------------------------------------
#include <cstdio>
#include <cstdlib>
#include <memory>

#include "fa/platform/sokol_entry.h"
#include "fa/render/renderer.h"

#if defined(__ANDROID__)
#include <android/asset_manager.h>
#include <android/native_activity.h>
#include <jni.h>
#include <unistd.h>

#include "fa/runtime/gpu_launch.h"
#else
// Implemented in ios_bundle.mm.
std::string fa_player_ios_game_dir();       // <bundle resource path>/game
std::string fa_player_ios_documents_dir();  // app Documents directory
// Asks the window scene for "portrait" or "landscape" shortly after the start (a no-op for anything else); ios_bundle.mm.
void fa_player_ios_request_orientation(const std::string& orientation);
// Queues an alert with the message and one OK button on the main thread (OK, or `seconds` without an answer, ends the
// process); false when none could be queued. Any thread. fa_player_ios_on_main_thread() says whether this is the main
// thread.
bool fa_player_ios_show_fatal_dialog(const std::string& message, int seconds);
bool fa_player_ios_on_main_thread();
bool fa_player_ios_show_fatal_dialog_here(const std::string& message, int seconds);
// Runs the main thread's run loop for `seconds` (main thread only), so that a queued alert shows and its button works.
void fa_player_ios_run_main_loop(int seconds);
#endif

#include "fa_build_fingerprint.h"  // generated at build time: FA_BUILD_FINGERPRINT (engine/core/CMakeLists.txt)

namespace {

// The build fingerprint in the player's own code, which `factoria export --platform ios` reads in
// libfactoria_player_main.a (the engine's copy lives in libfa_core.a). sokol_main touches it, so the Android .so keeps it.
__attribute__((used)) const char kPlayerFingerprint[] = "FA-BUILD-FINGERPRINT:" FA_BUILD_FINGERPRINT ";";

// Shown when the game cannot start (no project in the app bundle/APK): a red screen plus a log line.
// (No text rendering is available without the engine, so `adb logcat -s FactorIA` / the Xcode console
// carry the explanation.)
std::string g_errorMessage;
// Android and iOS: the message of a protected game that cannot start also goes into a dialog (the red screen has no
// text).
bool g_errorDialog = false;
#if defined(__ANDROID__)
bool show_fatal_dialog(const std::string& message);
#endif

// The graphics context and the cleared frame come from the renderer's own API (Renderer::open_context, present_clear,
// close_context): the player has no pass or sokol call of its own.
void error_init() {
    std::string err;
    if (!fa::Renderer::open_context(fa::app_gfx_environment(), &err)) FA_ERROR("player", "{}", err);
#if defined(__ANDROID__)
    // The game thread: the UI thread is free to show it (the dialog's button ends the process).
    if (g_errorDialog) show_fatal_dialog(g_errorMessage);
#else
    // The main thread: the alert is shown once the window is up, and its button (or 15 seconds) ends the process.
    if (g_errorDialog) fa_player_ios_show_fatal_dialog(g_errorMessage, 15);
#endif
}
void error_frame() { fa::Renderer::present_clear(fa::app_gfx_swapchain(), fa::Color{0.55f, 0.08f, 0.08f, 1.0f}); }
void error_cleanup() { fa::Renderer::close_context(); }

#if defined(__ANDROID__) && defined(FA_PLAYER_VULKAN_VARIANT)
// The Vulkan activity handed over to the OpenGL one and finishes: a black frame until it is gone.
void handover_frame() { fa::Renderer::present_clear(fa::app_gfx_swapchain(), fa::Color{0.0f, 0.0f, 0.0f, 1.0f}); }
sapp_desc handover_desc() {
    sapp_desc s{};
    s.init_cb = error_init;
    s.frame_cb = handover_frame;
    s.cleanup_cb = error_cleanup;
    s.window_title = "FactorIA";
    return s;
}
#endif

#if defined(__ANDROID__)
// What the APK's game.pak asset gave: absent (a development export ships loose assets), or opened, or why not.
struct ApkPack {
    bool present = false;
    fa::Result<std::shared_ptr<const fa::PackReader>> reader = fa::make_error("game.pak was not looked for");
};

// Opens the game.pak asset of the APK where it lies (the APK file, from the asset's offset and length: no copy and no
// extraction, whatever the game's size). `factoria export --release` stores the asset uncompressed (noCompress "pak"
// in the Gradle project); a compressed one has no place in the file to read from and is refused with the way out.
ApkPack open_apk_pack(AAssetManager* manager, const fa::PackOpenOptions& options) {
    ApkPack out;
    AAsset* asset = manager ? AAssetManager_open(manager, "game.pak", AASSET_MODE_RANDOM) : nullptr;
    if (!asset) return out;
    out.present = true;
    off64_t start = 0, length = 0;
    const int fd = AAsset_openFileDescriptor64(asset, &start, &length);
    AAsset_close(asset);  // the descriptor is a duplicate: it stays valid
    if (fd < 0 || start < 0 || length < 0) {
        out.reader =
            fa::make_error("The game.pak of the APK cannot be read in place: it is stored compressed in the APK",
                           "Export the game again with `factoria export --release --platform android`; the Gradle "
                           "project it writes keeps game.pak uncompressed (androidResources noCompress 'pak').");
        return out;
    }
    out.reader = fa::PackReader::open_descriptor(fd, std::uint64_t(start), std::uint64_t(length),
                                                 "game.pak (in the APK)", options);
    return out;
}

// Shows `message` in a dialog (factoria.engine.FatalDialog, platforms/android/app/src/main/java; it comes with every
// export) and says whether one was asked for. The class is found through the activity's class loader (FindClass on a
// native thread sees only the system's classes). Any thread: a thread that was not attached to the VM is attached for
// the call and detached on every way out (a native thread that ends while attached makes ART abort the process, which
// the player would show as a crash); a thread that was attached already is left as it was.
// No dialog once sokol has torn the window down (sapp_isvalid() is false after the activity's onDestroy; `clazz` is
// the activity's global reference, which the system may have released by then). The flag is read from another thread
// than the one that clears it: a destroy that lands between the check and the call can still make the call fail,
// which only costs the message (the exceptions are cleared), and the process ends right after it.
bool show_fatal_dialog(const std::string& message) {
    if (!sapp_isvalid()) return false;
    const auto* activity = static_cast<const ANativeActivity*>(sapp_android_get_native_activity());
    if (!activity || !activity->vm || !activity->clazz) return false;
    struct Detach {
        JavaVM* vm = nullptr;
        ~Detach() {
            if (vm) vm->DetachCurrentThread();
        }
    } detach;
    JNIEnv* env = nullptr;
    if (activity->vm->GetEnv(reinterpret_cast<void**>(&env), JNI_VERSION_1_6) != JNI_OK) {
        if (activity->vm->AttachCurrentThread(&env, nullptr) != JNI_OK) return false;
        detach.vm = activity->vm;  // ours: detached when this function ends
    }
    if (!env) return false;
    if (env->PushLocalFrame(16) != JNI_OK) {  // out of memory: a pending OutOfMemoryError must not stay on this thread
        env->ExceptionClear();
        return false;
    }
    bool asked = false;
    jclass activityCls = env->GetObjectClass(activity->clazz);
    jmethodID getLoader = env->GetMethodID(activityCls, "getClassLoader", "()Ljava/lang/ClassLoader;");
    jobject loader =
        (!env->ExceptionCheck() && getLoader) ? env->CallObjectMethod(activity->clazz, getLoader) : nullptr;
    if (!env->ExceptionCheck() && loader) {
        jmethodID loadClass =
            env->GetMethodID(env->GetObjectClass(loader), "loadClass", "(Ljava/lang/String;)Ljava/lang/Class;");
        jstring name =
            (!env->ExceptionCheck() && loadClass) ? env->NewStringUTF("factoria.engine.FatalDialog") : nullptr;
        jclass cls = name ? static_cast<jclass>(env->CallObjectMethod(loader, loadClass, name)) : nullptr;
        if (!env->ExceptionCheck() && cls) {
            jmethodID show = env->GetStaticMethodID(cls, "show", "(Landroid/app/Activity;Ljava/lang/String;)V");
            jstring text = env->ExceptionCheck() ? nullptr : env->NewStringUTF(message.c_str());
            if (show && text) {
                env->CallStaticVoidMethod(cls, show, activity->clazz, text);
                asked = !env->ExceptionCheck();
            }
        }
    }
    if (env->ExceptionCheck()) env->ExceptionClear();
    env->PopLocalFrame(nullptr);
    return asked;
}

// A block of the pack failed its check while the game ran (the handler installed in sokol_main): log it, tell the
// player and end the process. It may be called from several threads at once; the first does it, the others wait.
// The message goes into a dialog (FatalDialog.java) that closes the game when the player presses OK or after 15
// seconds; this thread waits kDialogSeconds, a little longer, and ends the process itself if that did not happen (at
// once when no dialog could be asked for).
[[noreturn]] void end_game_changed(const fa::Error& error) {
    static std::atomic_flag said = ATOMIC_FLAG_INIT;
    if (said.test_and_set()) {
        for (;;) std::this_thread::sleep_for(std::chrono::seconds(1));
    }
    constexpr int kDialogSeconds = 20;  // FatalDialog.AUTO_CLOSE_MS (15 s) plus its exit delay and some margin
    const std::string message = protected_pack_message(error);
    FA_ERROR("player", "game.pak: {}", error.to_string());
    FA_ERROR("player", "{}", message);
    // On the UI thread (gettid() is the process id) a dialog could neither be built nor shown while this thread waits:
    // leave at once, with no dialog.
    const bool uiThread = ::gettid() == ::getpid();
    if (!uiThread && !message.empty() && show_fatal_dialog(message))
        std::this_thread::sleep_for(std::chrono::seconds(kDialogSeconds));
    std::_Exit(1);
}
#endif

sapp_desc error_desc(const std::string& message, bool dialog = false) {
    g_errorMessage = message;
    g_errorDialog = dialog;
    FA_ERROR("player", "{}", g_errorMessage);
    sapp_desc s{};
    s.init_cb = error_init;
    s.frame_cb = error_frame;
    s.cleanup_cb = error_cleanup;
    s.window_title = "FactorIA error";
    return s;
}

#if !defined(__ANDROID__)
// iOS: a protected player (its slot holds keys: `factoria export --platform ios --release` with export.protect writes
// them into the executable during the app's build) runs ONLY the game.pak in the app bundle, opened with them, never a
// loose game/ folder. A player without keys mounts a game.pak when the bundle has one and otherwise runs the game/
// folder, as before. The game pack is <bundle resources>/game.pak, next to the game/ folder ios_bundle.mm names.
//
// A block of the pack is checked when it is read, so a changed one that something loads later ends the game as well:
// the handler logs it, shows the message in an alert (UIAlertController on the main thread; its OK button ends the
// process, and so does a wait of 15 seconds) and ends the process after the alert's time. It may run on any thread and
// the first call wins.
//
// On the main thread (a read the game makes while the main thread runs it) the alert is shown by the handler itself: it
// sets g_iosFatal, so that the frame and event callbacks of sokol_app (which the nested run loop below keeps calling)
// stop running the game, and it runs the main run loop until the button or the 15 seconds (ios_bundle.mm). With no
// window yet it ends the process at once, the message on stderr and in the log only.
//
// On another thread the alert is queued on the main thread and this thread waits for it, then ends the process. While
// it waits the main thread keeps running the game (as on Android); the alert comes up on the main run loop's next turn.
// A later call from another thread sleeps until the first one ends the process. A later call on the main thread (the
// first one came from another thread, whose alert is queued, or from a block read inside the nested run loop) must not
// block the main thread: that would freeze the app and the queued alert would never come up. It stops the game as well
// and runs the main run loop, so that the alert shows, until the first call ends the process (a few seconds at most).
std::atomic<bool> g_iosFatal{false};  // an alert about a changed pack is up (or about to be): the game must not run

[[noreturn]] void ios_end_game_changed(const fa::Error& error) {
    static std::atomic_flag said = ATOMIC_FLAG_INIT;
    constexpr int kDialogSeconds = 15;  // the alert closes the game itself after this long
    if (said.test_and_set()) {
        if (fa_player_ios_on_main_thread()) {
            g_iosFatal.store(true);
            fa_player_ios_run_main_loop(kDialogSeconds + 3);  // the first call's own wait ends the process before this
            std::_Exit(1);
        }
        for (;;) std::this_thread::sleep_for(std::chrono::seconds(1));
    }
    const std::string message = protected_pack_message(error);
    fa::log(fa::LogLevel::Error, "player", "game.pak: " + error.to_string());
    std::fprintf(stderr, "%s\n", message.c_str());
    std::fflush(nullptr);
    if (!message.empty()) {
        if (fa_player_ios_on_main_thread()) {
            g_iosFatal.store(true);
            // Returns after the time (or never: OK ends the process).
            fa_player_ios_show_fatal_dialog_here(message, kDialogSeconds);
        } else if (fa_player_ios_show_fatal_dialog(message, kDialogSeconds)) {
            std::this_thread::sleep_for(std::chrono::seconds(kDialogSeconds + 3));
        }
    }
    std::_Exit(1);
}

// What sokol_app calls on iOS: the game's own callbacks (fa::to_sapp_desc), unless a changed pack ended the game and
// the alert is up. The nested run loop of ios_end_game_changed keeps delivering frames and events, and none may reach
// the game code in the middle of the read that found the damage.
void (*g_gameFrame)() = nullptr;
void (*g_gameEvent)(const sapp_event*) = nullptr;
void ios_guarded_frame() {
    if (!g_iosFatal.load() && g_gameFrame) g_gameFrame();
}
void ios_guarded_event(const sapp_event* event) {
    if (!g_iosFatal.load() && g_gameEvent) g_gameEvent(event);
}

// Opens the game of the app. Returns "" when it is ready (`packMounted` says whether it is in the pack or in the game/
// folder at `gameDir`) and else the sentence the error screen shows (`playerWords`: it is written for the player, so it
// goes into the alert). Nothing is mounted on an error.
std::string ios_open_game(const stdfs::path& gameDir, bool& packMounted, bool& playerWords) {
    packMounted = false;
    playerWords = false;
    const stdfs::path pack = gameDir.parent_path() / "game.pak";
    const bool guarded = [] {
        fa::PackOpenOptions probe = slot_pack_options();
        const bool has = is_protected(probe);
        wipe_pack_options(probe);
        return has;
    }();
    std::error_code ec;
    if (!stdfs::is_regular_file(pack, ec)) {
        if (!guarded) return {};
        fa::log(
            fa::LogLevel::Error, "player",
            "this app holds the keys of its game, so it runs only the game.pak in the app bundle, and there is none "
            "(it does not run a game folder)");
        playerWords = true;
        return kProtectedNoPackMessage;
    }
    fa::PackOpenOptions options = slot_pack_options();
    auto mounted = fa::fs::mount_pack(pack, options);
    wipe_pack_options(options);
    if (!mounted.ok()) {
        fa::log(fa::LogLevel::Error, "player", "game.pak: " + mounted.error().to_string());
        const std::string said = protected_pack_message(mounted.error());
        playerWords = !said.empty();
        return said.empty() ? "error: " + mounted.error().to_string() : said;
    }
    if (guarded) fa::fs::set_pack_tamper_handler([](const fa::Error& error) { ios_end_game_changed(error); });
    fa::fs::set_project_root(gameDir);  // the pack answers every project-relative read from here on
    packMounted = true;
    return {};
}
#endif

}  // namespace

// sokol_app.h (compiled as C in fa_platform) calls sokol_main with C linkage.
extern "C" sapp_desc sokol_main(int, char*[]) {
    touch_player_slot();
    // Keeps the fingerprint marker in the player: `factoria export` reads it to see that this player and factoria come
    // from the same commit (the linker drops data nothing reaches).
    const volatile char* marker = kPlayerFingerprint;
    (void)marker[0];
    fa::log(fa::LogLevel::Debug, "player",
            std::string("factoria_player " FA_ENGINE_VERSION " (build ") + fa::build_fingerprint() + ")");
    fa::EngineConfig cfg;
    cfg.hotReload = false;
    cfg.exportedPlayer = true;  // no read checks on the script API objects, errors may blame an old player
    cfg.projectTrusted = [] {
        return true;
    };  // its plugins, tools and tests are the export's own: its maker trusted them
    cfg.platformFallback = "none";  // a shipped game never gets the fake store: no free purchases (docs/PLATFORM.md)
#if defined(__ANDROID__)
    auto* activity = static_cast<ANativeActivity*>(const_cast<void*>(sapp_android_get_native_activity()));
    if (!activity) return error_desc("Android: sapp_android_get_native_activity() returned null.");
#if !defined(FA_PLAYER_VULKAN_VARIANT)
    // Started by the Vulkan activity in its place: the intent's extras carry why (FA_GPU_FALLBACK_FROM, ..._REASON).
    fa::android_take_gpu_fallback_extras(activity);
#endif
    fa::fs::set_android_asset_manager(activity->assetManager);
    bool guarded = false;
    [[maybe_unused]] bool packMounted = false;  // the game is in a game.pak (a release export)
    {
        // A release export carries ONE game.pak (stored uncompressed in the APK). A player whose slot holds keys (a
        // protected export) runs only that pack and never loose assets; without keys, a game.pak opens as far as it
        // can (an encrypted one does not) and, without a game.pak, the loose assets run as before.
        fa::PackOpenOptions packOptions = slot_pack_options();
        guarded = is_protected(packOptions);
        ApkPack apk = open_apk_pack(activity->assetManager, packOptions);
        wipe_pack_options(packOptions);
        if (apk.present) {
            packMounted = true;
            fa::Result<void> mounted =
                apk.reader.ok() ? fa::fs::mount_pack(apk.reader.value()) : fa::Result<void>(apk.reader.error());
            if (!mounted.ok()) {
                const std::string said = protected_pack_message(mounted.error());
                FA_ERROR("player", "game.pak: {}", mounted.error().to_string());
                return error_desc(said.empty() ? "The game's files cannot be opened: " + mounted.error().message : said,
                                  !said.empty());
            }
        } else if (guarded) {
            return error_desc(kProtectedNoPackMessage, true);
        }
    }
    if (activity->internalDataPath) {
        fa::fs::set_user_dir(activity->internalDataPath);
        // The app's cache folder is the sibling of its files folder (/data/data/<package>/cache): the system may clear
        // it.
        fa::fs::set_cache_dir((stdfs::path(activity->internalDataPath).parent_path() / "cache").generic_string());
    }
    cfg.projectDir = "";  // the APK assets root
    fa::fs::set_project_root("");
    if (guarded) {
        // The first read of the game: a block of the pack that was changed answers with the player's words, not
        // "no game".
        if (auto probe = fa::fs::read_text(fa::kProjectFileName); !probe.ok()) {
            const std::string said = protected_pack_message(probe.error());
            FA_ERROR("player", "game.pak: {}", probe.error().to_string());
            if (!said.empty()) return error_desc(said, true);
        }
    }
    if (!fa::fs::exists(fa::kProjectFileName))
        return error_desc("No factoria.json in the APK assets. Export with `factoria export --platform android` "
                          "(files must end up in app/src/main/assets/).");
#if defined(FA_PLAYER_VULKAN_VARIANT)
    // The Vulkan activity (the launcher of an export with both players, docs/EXPORTING_MOBILE.md): the OpenGL activity
    // draws the game when it asks for OpenGL or when Vulkan cannot start. A failure later, in the window, falls back in
    // this process (this library carries the GLES3 backend too).
    cfg.gpuBackendAuto = fa::GpuBackend::Vulkan;
    // Back from Home while the OpenGL activity holds the game: this launcher is singleTask, so Android starts a new
    // Vulkan activity on top of it. The OpenGL one comes back as it was (singleTask: onNewIntent, no new game), with no
    // Vulkan probe and no second game here, whatever the probe would say now.
    if (fa::android_gl_activity_in_task(activity)) {
        FA_INFO("player", "the OpenGL activity holds the game in this task: brought back without probing Vulkan");
        auto r = fa::android_start_gl_activity(activity, "", "");
        if (r.ok()) return handover_desc();
        FA_WARN("player", "{}", r.error().to_string());
    }
    if (auto proj = fa::load_project(""); proj.ok()) {
        std::string vulkanFailure;
        const fa::GpuLaunchDecision launch =
            vulkan_player_decision(cfg, *proj, true, /*checkRun=*/false, &vulkanFailure);
        if (launch.action != fa::GpuLaunchAction::Stay) {
            const bool fallback = launch.action == fa::GpuLaunchAction::FallBackToGl;
            FA_INFO("player", "{}", launch.reason);
            auto r = fa::android_start_gl_activity(activity, fallback ? "vulkan" : "", vulkanFailure);
            if (r.ok()) return handover_desc();
            FA_WARN("player", "{}", r.error().to_string());
        }
    }
#endif
#else
    cfg.projectDir = fa_player_ios_game_dir();
    fa::fs::set_user_dir(fa_player_ios_documents_dir());
    // Library/Caches next to Documents: backed up never, cleared by the system when space runs low.
    fa::fs::set_cache_dir(
        (stdfs::path(fa_player_ios_documents_dir()).parent_path() / "Library" / "Caches").generic_string());
    bool packMounted = false, playerWords = false;
    if (const std::string stop = ios_open_game(cfg.projectDir, packMounted, playerWords); !stop.empty())
        return error_desc(stop, playerWords);
    if (packMounted ? !fa::fs::exists(fa::kProjectFileName)
                    : !stdfs::exists(stdfs::path(cfg.projectDir) / fa::kProjectFileName))
        return error_desc("No game in the app bundle (expected " + cfg.projectDir + "/factoria.json" +
                          (packMounted ? " in game.pak" : "") +
                          "). Configure with -DFA_GAME_PROJECT_DIR=<game folder> "
                          "(`factoria export --platform ios` does this).");
#endif
    // A check run on a simulator or device (`player.run_ios_sim`, docs/MOBILE.md): `xcrun simctl launch` with
    // SIMCTL_CHILD_FA_INPUT_REPLAY=<file> plays that input replay in the window, SIMCTL_CHILD_FA_ORIENTATION=landscape|portrait
    // turns the screen. A shipped game is started without them.
    if (const char* replay = std::getenv("FA_INPUT_REPLAY"); replay && *replay) cfg.inputReplayPath = replay;
#if !defined(__ANDROID__)
    if (const char* orientation = std::getenv("FA_ORIENTATION"); orientation && *orientation)
        fa_player_ios_request_orientation(orientation);
#endif
#if defined(FA_PLAYER_LIVE)
    // The development app (`factoria export --live`, docs/LIVE_EDITS.md). The computer puts the pairing file in the
    // app's private folder; a game.pak is a release export, which is never linked.
    player_live::Options liveOptions;
#if defined(__ANDROID__)
    if (activity->internalDataPath)
        liveOptions.pairingFile = stdfs::path(activity->internalDataPath) / fa::live::kDevicePairingFile;
#else
    liveOptions.pairingFile = stdfs::path(fa_player_ios_documents_dir()) / fa::live::kDevicePairingFile;
#endif
    if (packMounted) liveOptions.refused = "this app carries a game.pak (a release export)";
    const player_live::AppLink live(liveOptions, cfg.projectDir);  // before make_app_desc: it holds the game's files
#endif
    static fa::AppDesc desc;  // to_sapp_desc copies it, keep alive anyway
    desc = fa::make_app_desc(cfg);
#if defined(FA_PLAYER_LIVE)
    live.attach(desc);
#endif
#if defined(__ANDROID__)
    // A block is checked when it is read: a changed one that something loads later ends the game here (with a dialog,
    // which needs the UI thread free: the game runs on its own thread from here on; sokol_main itself runs on the UI
    // thread, where a block that fails reads as a failed read of the file and the startup says so).
    if (guarded) fa::fs::set_pack_tamper_handler([](const fa::Error& error) { end_game_changed(error); });
#endif
    sapp_desc out = fa::to_sapp_desc(desc);
#if !defined(__ANDROID__)
    // iOS: the game's frame and event callbacks go through a guard that stops them while the tamper alert is up.
    g_gameFrame = out.frame_cb;
    g_gameEvent = out.event_cb;
    out.frame_cb = ios_guarded_frame;
    out.event_cb = ios_guarded_event;
#endif
    return out;
}
#endif
