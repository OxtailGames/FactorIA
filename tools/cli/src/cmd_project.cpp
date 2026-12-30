// new, templates, validate, export, editor
#include <algorithm>
#include <cctype>
#include <cmath>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <memory>
#include <mutex>

#include "common.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/runtime/project.h"
#include "fa/tooling/api_export.h"
#include "fa/tooling/project_trust.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/tooling.h"
#include "fa/tooling/validate.h"

#if __has_include("fa/tooling/export.h")
#include "fa/tooling/export.h"
#define FA_CLI_HAVE_EXPORT 1
#endif
#if defined(FA_WITH_EDITOR) && __has_include("fa/editor/editor.h")
#include "fa/editor/editor.h"
#define FA_CLI_HAVE_EDITOR 1
#endif

namespace fa::cli {

namespace fsys = std::filesystem;

Command make_new_command() {
    Command c;
    c.name = "new";
    c.summary = "Create a new game project from a template.";
    c.usage = "<dir> [--template T] [--name NAME] [--id ID]";
    c.details =
        "Creates <dir> with factoria.json, a first scene, a script, a test, project tools, AGENTS.md (the guide for\n"
        "AI agents; CLAUDE.md is one line importing it), ENGINE_FEEDBACK.json, the real script typings "
        "(types/factoria.d.ts) and a .mcp.json that connects\n"
        "Claude Code to 'factoria mcp'.";
    c.maxPositional = 1;
    c.flags = {
        {"template", "NAME",
         "Template: 2d-empty (default), 2d-platformer, 3d-empty, 3d-racing, retro-2d, retro-3d, diorama, xr-room. "
         "See 'factoria templates'."},
        {"name", "NAME", "Display name (default: the folder name)."},
        {"id", "ID", "Reverse-DNS id, e.g. com.example.mygame (default: com.example.<slug>)."},
        {"force", "", "Allow a non-empty target folder (overwrites template files, keeps the rest)."},
        {"json", "", "Print the created files as JSON."}};
    c.examples = {"factoria new my-game", "factoria new platformer --template 2d-platformer --name \"Pixel Hop\"",
                  "factoria new space --template 3d-empty --id com.acme.space --json"};
    c.run = [](Context& ctx) {
        if (ctx.args.positional().empty())
            throw UsageError("Missing project folder.", "Usage: factoria new <dir> [--template T]");
        std::string tmpl = ctx.args.str("template", "2d-empty");
        std::vector<std::string> names;
        for (const auto& t : list_templates()) names.push_back(t.name);
        if (std::find(names.begin(), names.end(), tmpl) == names.end())
            throw UsageError("Unknown template '" + tmpl + "'.", fa::did_you_mean(tmpl, names));
        ScaffoldOptions o;
        o.name = ctx.args.str("name");
        o.id = ctx.args.str("id");
        o.force = ctx.args.has("force");
        auto r = create_project(absolute_path(ctx.args.pos(0)), tmpl, o);
        if (!r.ok()) return report_failure(ctx, r.error().message, r.error().hint);
        // A project made here is its owner's own, trusted as a folder; with --force the folder may hold someone else's files.
        if (!o.force) trust_created_project(fs::path_from_utf8(r->dir));
        if (ctx.args.has("json")) {
            print_json(ctx.out, r->to_json());
            return 0;
        }
        ctx.out << "Created " << tmpl << " project in " << r->dir << " (" << r->files.size() << " files)\n\n"
                << "Next steps:\n"
                << "  cd " << ctx.args.pos(0) << "\n"
                << "  factoria validate                      # check the project\n"
                << "  factoria test                          # run tests/*.test.js headless\n"
                << "  factoria run                           # play it (window)\n"
                << "  factoria run --headless --frames 120 --screenshot-at 60   # AI-friendly: PNG without a window\n"
                << "  factoria mcp                           # let an AI drive it (see .mcp.json)\n"
                << "AI agents: read AGENTS.md first.\n";
        return 0;
    };
    return c;
}

Command make_templates_command() {
    Command c;
    c.name = "templates";
    c.summary = "List the project templates.";
    c.flags = {{"json", "", "Machine-readable output."}};
    c.examples = {"factoria templates", "factoria templates --json"};
    c.run = [](Context& ctx) {
        auto ts = list_templates();
        if (ctx.args.has("json")) {
            Json arr = Json::array();
            for (const auto& t : ts)
                arr.push_back(
                    Json::object({{"name", t.name}, {"description", t.description}, {"dimension", t.dimension}}));
            print_json(ctx.out, arr);
            return 0;
        }
        for (const auto& t : ts) ctx.out << t.name << "  [" << t.dimension << "]\n    " << t.description << "\n";
        return 0;
    };
    return c;
}

bool report_already_says(const ValidationReport& rep, const std::string& logMessage) {
    // A message of the report is "in" a log line when the line contains it whole; a short generic message ("Bad value")
    // would cover unrelated lines, so only a message long enough to be specific counts. Both sides use '/' (Windows
    // paths in one and not in the other).
    constexpr size_t kMinSpecific = 24;
    auto slashes = [](std::string s) {
        std::replace(s.begin(), s.end(), '\\', '/');
        return s;
    };
    const std::string text = slashes(logMessage);
    for (const auto* list : {&rep.errors, &rep.warnings, &rep.notes})
        for (const auto& i : *list) {
            const std::string m = slashes(i.message);
            if (m.size() >= kMinSpecific && text.find(m) != std::string::npos) return true;
        }
    return false;
}

namespace {
// `factoria validate` reports what the engine logged while it opened the session and loaded the scenes inside its
// report, each once: this keeps those warnings and errors off stderr and collects them for the report instead. The
// stderr filter stays on until the capture is destroyed, after the session (the teardown and --fix-types log too).
class LogCapture {
public:
    LogCapture() : shared_(std::make_shared<Shared>()) {
        auto shared = shared_;
        id_ = add_log_sink([shared](const LogEntry& e) {
            if (e.level < LogLevel::Warn) return;
            std::lock_guard<std::mutex> lock(shared->mutex);
            shared->entries.push_back(e);
        });
        set_log_stderr_filter([](const LogEntry&) { return false; });
    }
    ~LogCapture() { stop(); }
    LogCapture(const LogCapture&) = delete;
    LogCapture& operator=(const LogCapture&) = delete;
    void stop() {
        if (id_ < 0) return;
        set_log_stderr_filter({});
        remove_log_sink(id_);
        id_ = -1;
    }
    // The captured entries (a copy; the capture goes on).
    std::vector<LogEntry> entries() {
        std::lock_guard<std::mutex> lock(shared_->mutex);
        return shared_->entries;
    }
    // Something other than a report ended the command: the lines it held back go to `err` as the log would have
    // written them, so the failure is not seen without them.
    void replay(std::ostream& err) {
        stop();
        for (const auto& e : entries()) err << format_log_line(e) << "\n";
    }
    // Adds every captured entry the report does not already say as a warning, one per distinct text.
    // May be called again later (after the session is gone): a text folded before is not added twice.
    void fold_into(ValidationReport& rep) {
        std::vector<std::string>& seen = folded_;
        auto covered = [&](const std::string& text) {
            return report_already_says(rep, text) || std::find(seen.begin(), seen.end(), text) != seen.end();
        };
        for (const auto& e : entries()) {
            if (covered(e.message)) continue;
            seen.push_back(e.message);
            ValidationIssue w;
            w.file = e.category.empty() ? "log" : e.category;
            w.message = std::string(e.level >= LogLevel::Error ? "The engine logged an error while loading: "
                                                               : "The engine logged a warning while loading: ") +
                        e.message;
            w.hint = "Fix what the message names; it is shown here once instead of as a log line.";
            rep.warnings.push_back(w);
        }
    }

private:
    std::vector<std::string> folded_;
    struct Shared {
        std::mutex mutex;
        std::vector<LogEntry> entries;
    };
    std::shared_ptr<Shared> shared_;
    int id_ = -1;
};
}  // namespace

Command make_validate_command() {
    Command c;
    c.name = "validate";
    c.summary = "Check factoria.json, scenes, prefabs, assets, scripts (syntax) and ENGINE_FEEDBACK.json.";
    c.usage = "[project] [--json]";
    c.details =
        "Every message names the file, the JSON pointer, what is wrong and how to fix it. Exit code 1 if any error.";
    c.maxPositional = 1;
    c.flags = {{"project", "DIR", "Project folder (alternative to the positional argument)."},
               {"no-scenes", "", "Skip loading scenes (faster)."},
               {"fix-types", "", "Also regenerate types/factoria.d.ts from the engine's script API."},
               {"json", "", "Machine-readable report."}};
    c.examples = {"factoria validate", "factoria validate games/my-game --json"};
    c.run = [](Context& ctx) {
        std::string dir = resolve_project_dir(ctx, 0);
        LogCapture capture;  // the log lines of the load go into the report, not to stderr
        auto body = [&]() -> int {
            // Script syntax and Script.props go through a logic-only engine; if the project cannot even load, scripts
            // are skipped and the scene/project errors below explain why.
            std::unique_ptr<Session> session;
            std::string engineProblem;
            try {
                SessionOptions so;
                so.gfx = Gfx::None;
                session = Session::open(dir, so);
            } catch (const CliError& e) {
                engineProblem = e.what();
            }
            ValidateOptions vo = session ? engine_validate_options(session->engine()) : ValidateOptions{};
            vo.checkScenes = !ctx.args.has("no-scenes");
            ValidationReport rep = validate_project(dir, vo);
            capture.fold_into(rep);
            if (!engineProblem.empty()) {
                ValidationIssue w;
                w.file = "scripts";
                w.message =
                    "Script syntax was not checked: the engine could not load the project (" + engineProblem + ").";
                w.hint = "Fix the errors above first.";
                rep.warnings.push_back(w);
            }
            if (ctx.args.has("fix-types")) {
                if (!session) {
                    capture.replay(ctx.err);  // the report is not printed: the load's own lines are the explanation
                    return report_failure(ctx, "Cannot regenerate typings: " + engineProblem);
                }
                std::string text = export_typescript(session->engine().scripts(), dir);
                std::string path = (fsys::path(dir) / "types" / "factoria.d.ts").string();
                std::error_code ec;
                fsys::create_directories(fsys::path(path).parent_path(), ec);
                std::ofstream f(path, std::ios::binary);
                if (!f) {
                    capture.replay(ctx.err);
                    return report_failure(ctx, "Cannot write " + path);
                }
                f << text;
                f.close();
                // The placeholder warning is moot now.
                rep.warnings.erase(
                    std::remove_if(rep.warnings.begin(), rep.warnings.end(),
                                   [](const ValidationIssue& i) { return i.file == "types/factoria.d.ts"; }),
                    rep.warnings.end());
                if (!ctx.args.has("json")) ctx.out << "Wrote " << path << " (" << text.size() << " bytes)\n";
            }
            // The session's teardown logs too: close it now and fold what it said, so the report has it as well.
            session.reset();
            capture.fold_into(rep);
            if (ctx.args.has("json")) {
                print_json(ctx.out, rep.to_json());
            } else {
                ctx.out << rep.to_text();
                if (rep.ok) ctx.out << "OK: " << dir << "\n";
            }
            return rep.ok ? 0 : 1;
        };
        try {
            return body();
        } catch (...) {  // not a report: what the load logged is shown before the failure, not lost
            capture.replay(ctx.err);
            throw;
        }
    };
    return c;
}

Command make_export_command() {
    Command c;
    c.name = "export";
    c.summary =
        "Package the game for a platform (desktop bundle, Android APK/AAB, iOS project, web page, playable ad).";
    c.usage =
        "[project] [--platform P] [--format apk|aab|gradle|appimage|msix|folder] [--out DIR] [--release "
        "[--allow-debug-key]] [--live] [--server] [--allow-player-mismatch] [--allow-missing-plugins] [--single-file "
        "[--single-file-max-mb N]] [--platform playable [--network ID] [--store-url URL] ...]";
    c.maxPositional = 1;
    c.flags = {
        {"project", "DIR", "Project folder (alternative to the positional argument)."},
        {"platform", "P",
         "linux, windows, macos, android, ios, visionos, web or playable (default: this machine). web writes "
         "<out>/<slug>-web/ "
         "(index.html, the web player, game.pak) and <out>/<slug>-web.zip, the file to upload to itch.io as an HTML5 "
         "game. playable writes a playable ad for an ad network to <out>/<slug>-playable/: one html page with the game "
         "and the ad wrapper (a zip for --network google or tiktok); see --network and "
         "docs/exporting/EXPORTING_PLAYABLE.md."},
        {"out", "DIR",
         "Parent folder; the export lands in <out>/<slug>-<platform>/, replaced only when an export wrote it (default "
         "out: <project>/build/export)."},
        {"format", "FORMAT",
         "Android: apk (default; built with Gradle), aab (the Google Play bundle) or gradle (only write the Gradle "
         "project, no JDK or SDK needed). Default: export.android.format of factoria.json, else apk. Linux: appimage "
         "also builds <slug>-x86_64.AppImage, the game as one file (needs Linux x86_64 or WSL and `factoria setup "
         "appimage`). Windows: msix also writes <slug>-windows.msix, the Microsoft Store package (any host; identity "
         "in export.windows.msix of factoria.json); folder writes only the export folder. Default: "
         "export.windows.format, else folder."},
        {"headset", "TARGET",
         "Android: the headset the app is made for, none, quest, pico or androidxr: its manifest, processors, SDK "
         "levels and shop checks (docs/EXPORTING.md, Android headsets). Default: export.android.headset of "
         "factoria.json, else none (phones and tablets)."},
        {"release", "",
         "Release build. Android: the release APK/AAB, signed with export.android.signing (passwords from "
         "FACTORIA_ANDROID_KEYSTORE_PASSWORD / FACTORIA_ANDROID_KEY_PASSWORD or ~/.factoria/export.json); without a "
         "keystore it is an error unless --allow-debug-key is given. Linux, Windows, macOS: the whole game in ONE "
         "file, game.pak, next to the executable instead of a game/ folder, with the scripts compiled to bytecode "
         "(export.scriptBytecode: false in factoria.json keeps them as source) without the file name of each function "
         "or line tables (module names and import specifiers stay) "
         "(export.scriptDebugInfo: true keeps them; the export writes a .scriptmap.json beside the game for "
         "script.symbolicate). The player then runs only that "
         "pack: a game/ folder, a project argument and --scene are ignored."},
        {"live", "",
         "android and ios, never with --release: the development app, with the live link to this computer "
         "(docs/LIVE_EDITS.md). devices.deploy (the editor's Panels > Devices, `factoria mcp`, `factoria session`) "
         "exports, installs and pairs it in one go."},
        {"server", "",
         "Desktop (linux, windows, macos): a dedicated server, <slug>-<platform>-server/: no window, graphics or "
         "sound, "
         "stand-ins for the pictures and sounds only a client needs (docs/EXPORTING.md, \"A server of its own\")."},
        {"allow-debug-key", "",
         "Android --release without export.android.signing: sign with the debug key instead of failing. Fine for "
         "trying the build on your own device; Google Play rejects it, so never upload that build."},
        {"allow-missing-plugins", "",
         "Leave out a native plugin whose build for the target platform is missing, instead of stopping the export. A "
         "warning names each one and the result lists them (pluginsLeftOut). The game runs without the plugin; scripts "
         "that call it fail unless the plugin is \"optional\" in factoria.json and they check for it."},
        {"allow-player-mismatch", "",
         "Bundle the player (desktop, web, or the prebuilt Android and iOS libraries) even when it was built from "
         "another commit than this factoria (its build fingerprint differs or is missing). Without it the export stops "
         "with an error: an old player may lack what the game uses or fail to start. Rebuild both from one checkout "
         "instead when you can."},
        {"single-file", "",
         "web: write ONE page, <out>/<slug>-web/<slug>.html, with the player, the wasm, the icon and the game inlined "
         "(base64), that opens from a double click and runs offline with no server (no zip). Refused, with the fix, "
         "over --single-file-max-mb or when the web player needs a server (threads)."},
        {"single-file-max-mb", "N",
         "With --single-file: the biggest page to write in megabytes, 1 to 256, a fraction such as 1.5 is fine "
         "(default 64), worked out from the file sizes before the page is built. Browsers get slow with pages over "
         "about 100 MB."},
        {"network", "ID",
         "playable: the ad network the page is made for: google, meta, applovin, unity_ads, ironsource, mintegral, "
         "vungle, "
         "tiktok or moloco. It picks the Install call, the meta tags and the package (a zip for google and tiktok, one "
         "html "
         "for the rest). Default: one page that finds out which network it runs in."},
        {"store-url", "URL",
         "playable: where Install goes (the game's store page: https://, http://, market: or itms-apps:// links). "
         "--ios-url and --android-url win on those devices."},
        {"ios-url", "URL", "playable: the App Store link Install opens on an iPhone or iPad."},
        {"android-url", "URL", "playable: the Google Play link Install opens on an Android device."},
        {"end-card-title", "TEXT", "playable: the end card's headline (default: the game's name)."},
        {"end-card-text", "TEXT", "playable: one line under the end card's title."},
        {"end-card-button", "TEXT", "playable: the end card's Install button text (default: Install)."},
        {"no-end-card-icon", "", "playable: no game icon on the end card."},
        {"max-seconds", "N",
         "playable: show the end card N seconds after the first touch when the game has not ended (0 to 600; default 0 "
         "= "
         "only when the game ends)."},
        {"no-hint-hand", "", "playable: no pointing hand over the game before the first touch."},
        {"strict", "",
         "playable with --network: fail (after writing the files) when a check of that network finds an error (a size "
         "over the limit of a zip-measured network on a one-html page is only a warning)."},
        {"hint-x", "F",
         "playable: where the hint hand points, as a fraction of the page's width (0 to 1; default 0.5)."},
        {"hint-y", "F",
         "playable: where the hint hand points, as a fraction of the page's height (0 to 1; default 0.65)."},
        {"no-install-button", "",
         "playable: no small Install button after the first touch (the end card keeps its own)."},
        {"engine-root", "DIR",
         "Android/iOS/visionOS: compile the engine from this source checkout (\"source\" mode; default: "
         "$FACTORIA_ENGINE_DIR, else the prebuilt players (visionOS has none), else the build-time source root)."},
        {"mobile-dir", "DIR",
         "Android/iOS: the prebuilt players (\"prebuilt\" mode; default: the mobile/ folder next to factoria)."},
        {"player", "PATH",
         "factoria_player binary to bundle (default: the one shipped next to factoria). web: the folder with "
         "factoria_player.js and factoria_player.wasm (default: web/ next to factoria, else the one `factoria setup "
         "players --platforms web` installed, else a web build of the source)."},
        {"json", "", "Machine-readable report."}};
    c.examples = {"factoria export --platform linux --release",
                  "factoria export games/my-game --platform android --out dist/android",
                  "factoria export --platform android --format aab --release",
                  "factoria export --platform android --format gradle",
                  "factoria export --platform linux --format appimage",
                  "factoria export --platform windows --format msix",
                  "factoria export --platform web",
                  "factoria export --platform playable --network unity_ads --store-url "
                  "https://play.google.com/store/apps/details?id=com.example.game"};
    c.run = [](Context& ctx) {
        std::string dir = resolve_project_dir(ctx, 0);
        std::string platform = ctx.args.str("platform");
        if (!platform.empty()) {
            std::string norm = normalize_export_platform(platform);
            if (norm.empty()) {
                const std::vector<std::string> platforms = {"linux", "windows", "macos",    "android",
                                                            "ios",   "web",     "playable", "visionos"};
                throw UsageError("Unknown platform '" + platform + "'.", fa::did_you_mean(platform, platforms));
            }
            platform = norm;
        }
#ifdef FA_CLI_HAVE_EXPORT
        ExportOptions eo;
        eo.projectDir = dir;
        eo.platform = platform;
        eo.format = ctx.args.str("format");
        if (!eo.format.empty()) {
            std::string f;
            for (char ch : eo.format) f += static_cast<char>(std::tolower(static_cast<unsigned char>(ch)));
            const std::vector<std::string> formats = {"apk", "aab", "gradle", "appimage", "msix", "folder"};
            if (std::find(formats.begin(), formats.end(), f) == formats.end())
                throw UsageError("Unknown format '" + eo.format + "'.", fa::did_you_mean(eo.format, formats));
            eo.format = f;
        }
        eo.headset = ctx.args.str("headset");
        if (!eo.headset.empty()) {
            std::string h;
            for (char ch : eo.headset) h += static_cast<char>(std::tolower(static_cast<unsigned char>(ch)));
            const std::vector<std::string> headsets = {"none", "quest", "pico", "androidxr"};
            if (std::find(headsets.begin(), headsets.end(), h) == headsets.end())
                throw UsageError("Unknown headset '" + eo.headset + "'.", fa::did_you_mean(eo.headset, headsets));
            eo.headset = h;
        }
        eo.outDir = ctx.args.has("out") ? absolute_path(ctx.args.str("out")) : "";
        eo.release = ctx.args.has("release");
        eo.live = ctx.args.has("live");
        eo.server = ctx.args.has("server");
        eo.allowDebugKey = ctx.args.has("allow-debug-key");
        eo.allowPlayerMismatch = ctx.args.has("allow-player-mismatch");
        eo.allowMissingPlugins = ctx.args.has("allow-missing-plugins");
        eo.singleFile = ctx.args.has("single-file");
        if (ctx.args.has("single-file-max-mb")) {
            if (!eo.singleFile)
                throw UsageError("--single-file-max-mb only has a meaning with --single-file.",
                                 "add --single-file, or remove --single-file-max-mb");
            const std::string text = ctx.args.str("single-file-max-mb");
            char* end = nullptr;
            const double mb = std::strtod(text.c_str(), &end);
            if (text.empty() || end == text.c_str() || *end != 0 || !(mb >= 1.0 && mb <= 256.0))
                throw UsageError("--single-file-max-mb must be a number of megabytes from 1 to 256, not '" + text +
                                     "'.",
                                 "the default is 64; a page over about 100 MB is slow to open in a browser (and over "
                                 "256 MB it cannot be held as text), so export the normal web folder instead");
            eo.singleFileMaxBytes = static_cast<std::uint64_t>(std::llround(mb * 1048576.0));
        }
        eo.network = ctx.args.str("network");
        eo.storeUrl = ctx.args.str("store-url");
        eo.iosUrl = ctx.args.str("ios-url");
        eo.androidUrl = ctx.args.str("android-url");
        eo.endCardTitle = ctx.args.str("end-card-title");
        eo.endCardText = ctx.args.str("end-card-text");
        eo.endCardButton = ctx.args.str("end-card-button");
        eo.endCardIcon = !ctx.args.has("no-end-card-icon");
        eo.hintHand = !ctx.args.has("no-hint-hand");
        eo.installButton = !ctx.args.has("no-install-button");
        eo.strict = ctx.args.has("strict");
        auto number_flag = [&](const char* name, double lo, double hi, double& out) {
            if (!ctx.args.has(name)) return;
            const std::string text = ctx.args.str(name);
            char* end = nullptr;
            const double v = std::strtod(text.c_str(), &end);
            if (text.empty() || end == text.c_str() || *end != 0 || !(v >= lo && v <= hi))
                throw UsageError(std::string("--") + name + " must be a number from " +
                                     std::to_string(static_cast<int>(lo)) + " to " +
                                     std::to_string(static_cast<int>(hi)) + ", not '" + text + "'.",
                                 std::string("e.g. --") + name + " " + (hi <= 1.0 ? "0.5" : "20"));
            out = v;
        };
        double seconds = 0.0;
        number_flag("max-seconds", 0.0, 600.0, seconds);
        if (seconds != std::floor(seconds))
            throw UsageError("--max-seconds must be a whole number of seconds.", "e.g. --max-seconds 20");
        eo.maxSeconds = static_cast<int>(seconds);
        number_flag("hint-x", 0.0, 1.0, eo.hintX);
        number_flag("hint-y", 0.0, 1.0, eo.hintY);
        // A long step (the Gradle build of an Android export) shows its output as it goes; --json keeps the output clean
        // (the same lines are in <export folder>/build.log).
        if (!ctx.args.has("json")) eo.progress = [&ctx](const std::string& line) { ctx.err << line << std::endl; };
        eo.engineRoot = ctx.args.has("engine-root") ? absolute_path(ctx.args.str("engine-root")) : "";
        eo.mobileDir = ctx.args.has("mobile-dir") ? absolute_path(ctx.args.str("mobile-dir")) : "";
        eo.playerBinary = ctx.args.has("player") ? absolute_path(ctx.args.str("player")) : "";
        auto r = export_project(eo);
        if (!r.ok()) return report_failure(ctx, r.error().message, r.error().hint);
        if (ctx.args.has("json")) {
            print_json(ctx.out, r->to_json());
            return 0;
        }
        ctx.out << "Exported " << (platform.empty() ? "host" : platform) << " build to " << r->outputDir << " ("
                << r->files.size() << " files" << (r->mode.empty() ? "" : ", mode: " + r->mode)
                << (r->format.empty() ? "" : ", format: " + r->format) << ")\n";
        if (!r->artifact.empty()) ctx.out << "Built " << r->artifact << "\n";
        if (!r->materials.empty())
            ctx.out << "Compiled the shaders of " << r->materials.size()
                    << " material(s): " << fa::join(r->materials, ", ") << "\n";
        for (const std::string& line : r->size_lines()) ctx.out << line << "\n";
        for (const auto& w : r->warnings) ctx.out << "warning: " << w << "\n";
        if (!r->nextSteps.empty()) ctx.out << "Next steps:\n";
        for (std::size_t i = 0; i < r->nextSteps.size(); ++i)
            ctx.out << "  " << (i + 1) << ". " << r->nextSteps[i] << "\n";
        return 0;
#else
        return report_failure(ctx, "Export is not available in this build of factoria.",
                              "Rebuild with the export module (tools/common export.h) enabled.");
#endif
    };
    return c;
}

Command make_editor_command() {
    Command c;
    c.name = "editor";
    c.summary = "Open the visual editor on a project.";
    c.usage = "[project]";
    c.details = "Without a project (none in the current directory) the editor shows its Open/New project dialog.";
    c.maxPositional = 1;
    c.flags = {{"project", "DIR", "Project folder (alternative to the positional argument)."}};
    c.examples = {"factoria editor", "factoria editor games/my-game"};
    c.run = [](Context& ctx) {
#ifdef FA_CLI_HAVE_EDITOR
        EditorOptions eo;
        eo.projectDir = resolve_project_dir(ctx, 0, false);
        return run_editor(eo);
#else
        (void)ctx;
        return report_failure(ctx, "This build of factoria has no editor.",
                              "Rebuild with -DFA_BUILD_EDITOR=ON (desktop), or use 'factoria run' and 'factoria mcp'.");
#endif
    };
    return c;
}

}  // namespace fa::cli
