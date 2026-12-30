// Game export: planning, the report, project loading, the helpers the platform files share, and the command.
// The platform work lives in export_desktop.cpp, export_android.cpp and export_ios.cpp; what they share is declared in
// export_internal.h (namespace fa::export_detail). The behaviour and the options are described in
// fa/tooling/export.h and docs/EXPORTING.md.
#include "fa/tooling/export.h"

#include <algorithm>
#include <atomic>
#include <chrono>
#include <cctype>
#include <cmath>
#include <cstdlib>
#include <cstdio>
#include <filesystem>
#include <functional>
#include <map>
#include <mutex>
#include <optional>
#include <regex>
#include <set>

#include "assets_internal.h"
#include "export_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/json.h"
#include "fa/core/strings.h"
#include "fa/runtime/replication.h"  // project_folder_data_hash
#include "fa/scene/state_hash.h"
#include "fa/tooling/ai_disclosure.h"
#include "fa/tooling/credits.h"
#include "fa/tooling/audio_doc.h"
#include "fa/tooling/export_playable_check.h"
#include "fa/tooling/model_bake.h"
#include "fa/tooling/level_bake.h"
#include "fa/tooling/voxel_bake.h"
#include "fa/tooling/rig_bake.h"
#include "fa/tooling/bundle.h"
#include "fa/tooling/export_settings.h"
#include "fa/tooling/feedback.h"
#include "fa/tooling/icons.h"
#include "fa/tooling/image_doc.h"
#include "fa/tooling/notices.h"
#include "fa/tooling/project_fs.h"
#include "fa/tooling/project_keys.h"
#include "fa/tooling/secret_scan.h"
#include "fa/tooling/setup.h"
#include "js_scan.h"
#include "player_commands.h"
#include "util.h"

#if defined(_WIN32)
#include <windows.h>
#elif defined(__APPLE__)
#include <mach-o/dyld.h>
#endif

namespace fa::export_detail {

// ---- helpers shared with the platform files (declared in export_internal.h) ------------------------

const std::vector<std::string>& export_formats() {
    static const std::vector<std::string> formats = {"apk", "aab", "gradle"};
    return formats;
}

bool is_export_format(const std::string& format) {
    return std::find(export_formats().begin(), export_formats().end(), format) != export_formats().end();
}

const std::vector<std::string>& all_export_formats() {
    static const std::vector<std::string> formats = {"apk", "aab", "gradle", "appimage", "msix", "folder"};
    return formats;
}

std::string host_platform() {
#if defined(_WIN32)
    return "windows";
#elif defined(__APPLE__)
    return "macos";
#else
    return "linux";
#endif
}

std::string xml_escape(const std::string& s, bool androidString) {
    std::string o;
    for (char c : s) {
        switch (c) {
            case '&': o += "&amp;"; break;
            case '<': o += "&lt;"; break;
            case '>': o += "&gt;"; break;
            case '"': o += androidString ? "\\&quot;" : "&quot;"; break;
            case '\'': o += androidString ? "\\'" : "&apos;"; break;
            case '@': o += androidString ? "\\@" : "@"; break;
            default: o += c;
        }
    }
    return o;
}

std::string sh_quote(const std::string& s) {
    std::string o = "'";
    for (char c : s) o += c == '\'' ? std::string("'\\''") : std::string(1, c);
    return o + "'";
}

Result<void> copy_game(const Project& p, const std::vector<std::string>& files, const stdfs::path& dest) {
    std::error_code ec;
    stdfs::create_directories(os_path(dest), ec);
    for (const auto& f : files) {
        stdfs::path to = dest / f;
        stdfs::create_directories(os_path(to.parent_path()), ec);
        const auto staged = p.staged.find(f);
        const stdfs::path from = staged != p.staged.end() ? staged->second : p.dir / f;
        stdfs::copy_file(os_path(from), os_path(to), stdfs::copy_options::overwrite_existing, ec);
        if (ec) return err("export: cannot copy '" + f + "' to " + generic(to) + ": " + ec.message());
    }
    return {};
}

Result<void> write_data_hash(const Project& p, const stdfs::path& dest) {
    return write_text(dest / net::kDataHashFile, state_hash_hex(net::project_folder_data_hash(p.dir)));
}

Result<void> write_text(const stdfs::path& path, const std::string& text, bool executable) {
    std::string e;
    if (!write_file(path, text, &e)) return err("export: " + e);
    if (executable) {
        std::error_code ec;
        stdfs::permissions(os_path(path),
                           stdfs::perms::owner_exec | stdfs::perms::group_exec | stdfs::perms::others_exec,
                           stdfs::perm_options::add, ec);
    }
    return {};
}

std::string safe_version_name(const std::string& v) {
    std::string o;
    for (char c : v)
        if (std::isalnum(static_cast<unsigned char>(c)) || c == '.' || c == '-' || c == '_' || c == '+') o += c;
    return o.empty() ? "0.1.0" : o;
}

Result<Image> load_platform_icon(const Project& p, const std::string& platform, std::vector<std::string>& warnings) {
    const std::string rel = p.settings.icon_for(platform);
    if (rel.empty()) return Image{};
    const std::string section = platform == "visionos" ? std::string("ios") : platform;  // it has no icon of its own
    const std::string pointer = rel == p.settings.icon ? "/icon" : "/export/" + section + "/icon";
    std::vector<ExportSettingsIssue> issues;
    auto icon = load_icon_image(generic(p.dir), rel, pointer, &issues);
    if (!icon.ok()) return icon.error();
    for (const ExportSettingsIssue& i : issues) warnings.push_back(i.to_string());
    return std::move(icon.value());
}

// ---- mobile: templates shared by the Android and iOS exports ----------------------------------------

// The files of the project template platforms/<dir>: from the engine checkout in source mode, from this binary otherwise.
Result<std::vector<TemplateFile>> load_templates(const MobileSetup& m, const std::string& dir) {
    std::vector<TemplateFile> out;
    if (m.prebuilt) {
        const std::string prefix = "platforms/" + dir + "/";
        for (const std::string& path : bundled_list(prefix)) {
            auto data = bundled_read(path);
            if (!data) return err("export: cannot read the built-in template " + path);
            out.push_back({path.substr(prefix.size()), std::move(*data)});
        }
        if (out.empty())
            return err("export: this factoria has no built-in " + dir + " project template",
                       "this is an engine bug; report it, or use --engine-root with a source checkout");
        return out;
    }
    const stdfs::path tpl = m.engine / "platforms" / dir;
    std::error_code ec;
    for (stdfs::recursive_directory_iterator it(tpl, ec), end; !ec && it != end; it.increment(ec)) {
        if (!it->is_regular_file(ec)) continue;
        auto data = read_file(it->path());
        if (!data) return err("export: cannot read template " + generic(it->path()));
        out.push_back({generic(stdfs::relative(it->path(), tpl, ec)), std::move(*data)});
    }
    return out;
}

// Template sections: the lines between one that is only "{{#source}}" and one that is only "{{/source}}" are kept in
// source mode and dropped in prebuilt mode. The marker lines themselves are never written.
Result<std::string> select_sections(const std::string& text, bool source, const std::string& where) {
    std::string out;
    bool inSource = false, bad = false;
    for (std::size_t pos = 0; pos < text.size();) {
        const std::size_t nl = text.find('\n', pos);
        const std::size_t end = nl == std::string::npos ? text.size() : nl + 1;
        const std::string line = text.substr(pos, end - pos);
        pos = end;
        const std::string_view t = trim(line);
        if (t == "{{#source}}" || t == "{{/source}}") {
            bad = bad || inSource != (t == "{{/source}}");  // nested, or closed without being open
            inSource = !inSource;
        } else if (!inSource || source) {
            out += line;
        }
    }
    if (bad || inSource)
        return err("export: bad section markers in template " + where, "this is an engine bug; report it");
    return out;
}

}  // namespace fa::export_detail

namespace fa {
using namespace export_detail;

namespace {

bool is_inside(const stdfs::path& child, const stdfs::path& parent) {
    auto c = child.begin(), p = parent.begin();
    for (; p != parent.end(); ++p, ++c)
        if (c == child.end() || *c != *p) return false;
    return true;
}

bool is_reverse_dns(const std::string& id) {
    static const std::regex re("^[A-Za-z][A-Za-z0-9_]*(\\.[A-Za-z][A-Za-z0-9_]*)+$");
    return std::regex_match(id, re);
}

bool is_java_keyword(const std::string& s) {
    static const std::set<std::string> kw = {
        "abstract",  "assert",   "boolean",  "break",    "byte",    "case",         "catch",     "char",       "class",
        "const",     "continue", "default",  "do",       "double",  "else",         "enum",      "extends",    "final",
        "finally",   "float",    "for",      "goto",     "if",      "implements",   "import",    "instanceof", "int",
        "interface", "long",     "native",   "new",      "package", "private",      "protected", "public",     "return",
        "short",     "static",   "strictfp", "super",    "switch",  "synchronized", "this",      "throw",      "throws",
        "transient", "try",      "void",     "volatile", "while",   "true",         "false",     "null"};
    return kw.count(s) > 0;
}

// ---- project -----------------------------------------------------------------------------------

// export.pack.vendorSdks of a windows export: which installed vendor SDKs ship (Project::vendorSdks). "list" with an SDK that
// is not installed fails here, before any asset work; "auto" ships the installed ones the project's render settings can use
// and remembers the others for an info line. An installed SDK is checked against its pinned SHA-256 first (a file that is
// damaged or was changed fails the export here, naming `factoria setup <id> --force`).
static Result<void> resolve_vendor_sdks(const ExportOptions& o, const Json& projectJson, Project& p) {
    const PackExportSettings& pack = p.settings.pack;
    if (pack.vendorSdks == "none") return {};
    const SetupContext defaultContext;
    const SetupContext& ctx = o.setup ? *o.setup : defaultContext;
    if (pack.vendorSdks == "list") {
        for (const std::string& id : pack.vendorSdkIds) {
            const VendorSdk* sdk = find_vendor_sdk(id);
            if (!sdk) continue;  // parse_export_settings checked the ids
            if (installed_vendor_sdk_dir(ctx, *sdk).empty())
                return err(
                    "export: factoria.json#/export/pack/vendorSdks asks for the vendor SDK '" + id +
                        "', which is not installed on this computer",
                    "Run `factoria setup " + id +
                        "` (it shows the license and asks you to accept it), then export again; or remove '" + id +
                        "' from export.pack.vendorSdks (\"auto\" ships the installed SDKs the project uses, \"none\" "
                        "ships none).");
            if (auto ok = verify_installed_vendor_sdk(ctx, *sdk); !ok.ok()) return ok.error();
            p.vendorSdks.push_back(id);
        }
        return {};
    }
    std::vector<std::pair<std::string, std::string>> reasons;
    for (const std::string& id : vendor_sdks_used_by_project(projectJson, &reasons)) {
        const VendorSdk* sdk = find_vendor_sdk(id);
        if (!sdk) continue;
        if (!installed_vendor_sdk_dir(ctx, *sdk).empty()) {
            // Before any asset work: a damaged install is an error here, not a game that crashes where the DLL loads.
            if (auto ok = verify_installed_vendor_sdk(ctx, *sdk); !ok.ok()) return ok.error();
            p.vendorSdks.push_back(id);
            continue;
        }
        std::string why;
        for (const auto& [rid, rwhy] : reasons)
            if (rid == id) why = rwhy;
        p.vendorSdksMissing.emplace_back(id, why);
    }
    return {};
}

Result<Project> load_and_validate(const ExportOptions& o, const std::string& platform,
                                  std::vector<std::string>& warnings) {
    Project p;
    std::error_code ec;
    if (o.projectDir.empty())
        return err("export: no project directory given", "pass the folder that contains factoria.json");
    p.dir = stdfs::weakly_canonical(o.projectDir, ec);
    if (!stdfs::is_directory(p.dir, ec)) return err("export: project directory '" + o.projectDir + "' does not exist");
    stdfs::path file = p.dir / "factoria.json";
    auto text = read_file(file);
    if (!text)
        return err("export: " + generic(file) + " not found",
                   "pass the game folder (the one containing factoria.json); create a game with `factoria new <dir>`");
    auto parsed = parse_json(*text, generic(file));
    if (!parsed.ok()) return parsed.error();
    const Json& j = parsed.value();
    if (!j.is_object()) return err(generic(file) + "#/: expected a JSON object");

    p.name = j.value("name", std::string());
    if (p.name.empty())
        return err(generic(file) + "#/name: missing or empty", "set \"name\": \"My Game\" in factoria.json");
    if (j.contains("id")) {
        if (!j["id"].is_string()) return err(generic(file) + "#/id: expected a string");
        p.id = j["id"].get<std::string>();
    }
    const bool mobile = platform == "android" || platform == "ios" || platform == "visionos";
    if (p.id.empty()) {
        if (mobile)
            return err(generic(file) + "#/id: missing (required for " + platform + " bundles)",
                       "add a reverse-DNS id, e.g. \"id\": \"com.example." + slugify(p.name, '_') + "\"");
    } else if (!is_reverse_dns(p.id)) {
        return err(
            generic(file) + "#/id: '" + p.id + "' is not a reverse-DNS identifier",
            "use letters, digits and underscores in at least two dot-separated parts, each starting with a letter "
            "(e.g. com.example.spacedodge)");
    }
    if (mobile) {
        std::string bad;
        std::string seg;
        for (std::size_t i = 0; i <= p.id.size(); ++i) {
            if (i == p.id.size() || p.id[i] == '.') {
                if (is_java_keyword(seg)) bad = seg;
                seg.clear();
            } else {
                seg += p.id[i];
            }
        }
        if (!bad.empty())
            return err(generic(file) + "#/id: segment '" + bad +
                           "' is a Java keyword and cannot be used in an Android package name",
                       "rename that part of the id, e.g. '" + bad + "_game'");
    }
    if (j.contains("version") && j["version"].is_string()) p.version = j["version"].get<std::string>();
    if (j.contains("mainScene") && j["mainScene"].is_string()) p.mainScene = j["mainScene"].get<std::string>();
    if (const Json::json_pointer keep("/net/server/keep"); j.contains(keep) && j.at(keep).is_array())
        for (const Json& name : j.at(keep))
            if (name.is_string()) p.serverKeep.push_back(name.get<std::string>());
    if (j.contains("feedbackFile") && j["feedbackFile"].is_string())
        p.feedbackFile = j["feedbackFile"].get<std::string>();
    if (j.contains("display") && j["display"].is_object() && j["display"].contains("orientation") &&
        j["display"]["orientation"].is_string())
        p.orientation = j["display"]["orientation"].get<std::string>();
    if (p.orientation != "landscape" && p.orientation != "portrait" && p.orientation != "any") {
        warnings.push_back("display.orientation '" + p.orientation +
                           "' is not landscape|portrait|any; using landscape");
        p.orientation = "landscape";
    }
    if (j.contains("platforms") && j["platforms"].is_array()) {
        p.hasPlatformsField = true;
        for (auto& e : j["platforms"])
            if (e.is_string()) p.platforms.push_back(e.get<std::string>());
        // "platforms" lists the stores and operating systems of a game; the web is a way to put it on a page, not a store.
        // visionOS is not one of its values: a game that lists "ios" is not told to add it.
        if (platform != "web" && platform != "visionos" &&
            std::find(p.platforms.begin(), p.platforms.end(), platform) == p.platforms.end())
            warnings.push_back("factoria.json \"platforms\" does not list '" + platform +
                               "'; exporting anyway (add it to silence this warning)");
    }
    if (!stdfs::exists(p.dir / p.mainScene, ec))
        return err(generic(file) + "#/mainScene: '" + p.mainScene + "' does not exist in the project",
                   "create the scene or fix the path (project-relative, forward slashes)");
    // `icon` and `export` (docs/EXPORTING.md, "Platform settings"): a wrong value is an error, an unknown key a warning.
    auto settings = load_export_settings(generic(p.dir), &warnings);
    if (!settings.ok()) return settings.error();
    p.settings = std::move(settings.value());
    if (platform == "windows")
        if (auto r = resolve_vendor_sdks(o, j, p); !r.ok()) return r.error();
    // Native plugins: the export needs each one's build for this platform (docs/EXTENDING.md, "Native plugins").
    auto project = j.contains("plugins") ? load_project(generic(p.dir)) : Result<ProjectSettings>(ProjectSettings{});
    if (!project.ok()) return project.error();
    for (const PluginSettings& plugin : project->plugins) {
        if (auto folder = plugin_folder(generic(p.dir), plugin); folder.ok())
            p.pluginFolders.push_back(fs::path_from_utf8(folder.value()));
        const std::vector<std::string> platforms = project->plugin_platforms(plugin);
        if (std::find(platforms.begin(), platforms.end(), platform) == platforms.end()) continue;
        auto build = plugin_build(generic(p.dir), plugin, platform);
        if (!build.ok()) {
            if (!o.allowMissingPlugins) {
                Error e = build.error();
                e.hint += std::string(e.hint.empty() ? "" : " ") +
                          "To export without this plugin, pass --allow-missing-plugins "
                          "(the export command's \"allowMissingPlugins\": true); the game then runs without it" +
                          (plugin.optional
                               ? "."
                               : ", and scripts that call it fail (the plugin is not \"optional\" in factoria.json).");
                return e;
            }
            p.pluginsLeftOut.push_back(plugin.name);
            warnings.push_back("plugin '" + plugin.name + "' is left out of the " + platform +
                               " export because its build is missing (" + build.error().message + "); " +
                               (plugin.optional ? "it is declared optional, so the game runs without it"
                                                : "it is NOT declared \"optional\", so scripts that call it fail") +
                               " (allowMissingPlugins / --allow-missing-plugins is on)");
            continue;
        }
        p.plugins.push_back({plugin.name, fs::path_from_utf8(build.value())});
    }
    // export.steam (docs/exporting/EXPORTING_STORES.md, "Steam"): whether the game requires Steam, resolved here for what
    // the pack ships. A development export never requires it; an explicit true without an app id was refused by the parser.
    {
        std::vector<std::string> shipped;
        for (const Project::Plugin& plugin : p.plugins) shipped.push_back(plugin.name);
        p.shipsSteamPlugin = project_ships_steam_plugin(generic(p.dir), *project, platform, &shipped);
        const SteamExportSettings& steam = p.settings.steam;
        p.requireSteam = steam.require_steam_for(o.release, p.shipsSteamPlugin);
        if (o.release && p.shipsSteamPlugin && !steam.require_steam.has_value() && !steam.app_id)
            warnings.push_back(
                "requireSteam not applied: no export.steam.appId. A release export that ships the Steam plugin makes "
                "the "
                "game restart through Steam when it is started outside it, but that needs the game's app id: add "
                "\"export\": {\"steam\": {\"appId\": <your app id>}} to factoria.json (the number in the store page "
                "address, store.steampowered.com/app/<number>), or \"requireSteam\": false to silence this warning");
        else if (steam.require_steam.value_or(false) && !p.requireSteam && o.release)
            warnings.push_back("export.steam.requireSteam is true, but the " + platform +
                               " export ships no Steam plugin (no plugin named \"steam\" or made from "
                               "platforms/plugins/steam is built "
                               "for " +
                               platform +
                               "): the game is not made to require Steam. Add the plugin (`factoria call "
                               "platform.add_backend '{\"backend\": \"steam\"}'`), or remove requireSteam");
    }
    if (platform != "web" && p.settings.icon_for(platform).empty())  // a web export has no icon to set
        warnings.push_back("No icon is set for " + platform +
                           ", so the app gets the platform's default icon. Set \"icon\" in "
                           "factoria.json (a square PNG or JPG, 1024x1024 recommended), or \"export." +
                           (platform == "visionos" ? std::string("ios") : platform) + ".icon\" for this platform only");
    return p;
}

// ---- the size report ---------------------------------------------------------------------------------

namespace {

std::string size_text(std::uint64_t bytes) {
    char buf[32];
    if (bytes >= 1024ull * 1024)
        std::snprintf(buf, sizeof buf, "%.1f MB", static_cast<double>(bytes) / (1024.0 * 1024.0));
    else if (bytes >= 1024)
        std::snprintf(buf, sizeof buf, "%.1f KB", static_cast<double>(bytes) / 1024.0);
    else
        std::snprintf(buf, sizeof buf, "%llu B", static_cast<unsigned long long>(bytes));
    return buf;
}

std::string seconds_text(double s) {
    char buf[32];
    if (s < 1.0)
        std::snprintf(buf, sizeof buf, "under 1 s");
    else if (s < 90.0)
        std::snprintf(buf, sizeof buf, "%.0f s", s);
    else
        std::snprintf(buf, sizeof buf, "%.1f min", s / 60.0);
    return buf;
}

// The speeds of the download times, in Mbit/s.
constexpr double kSpeeds[] = {1, 5, 20, 100};

}  // namespace

// The folder a file is counted in: its directory cut to two levels ("assets/audio/sfx/hit.ogg" -> "assets/audio").
static std::string report_folder(const std::string& path) {
    const std::size_t first = path.find('/');
    if (first == std::string::npos) return "(top level)";
    const std::size_t second = path.find('/', first + 1);
    return second == std::string::npos ? path.substr(0, first) : path.substr(0, second);
}

// The project's own commands (the modules under tools/, subfolders included) are for the people and AIs who work on the
// game: `factoria export` leaves tools/ out, so a shipped game has no `project.<name>` command and a script that calls
// one fails when it runs there. Warns, for each shipped script, about every literal `fa.call("project.<name>")` whose
// command a tool defines (docs/EXPORTING.md).
static void report_tool_only_calls(const Project& p, const std::vector<std::string>& files, ExportReport& report) {
    using namespace tooling_detail;
    const std::map<std::string, std::string> toolFile =
        tool_commands(p.dir);  // command name -> the tool file that defines it
    if (toolFile.empty()) return;
    for (const std::string& f : files) {
        if (to_lower(fs::extension(f)) != ".js") continue;
        const stdfs::path file = p.dir / fs::path_from_utf8(f);
        std::error_code sec;
        const auto size = stdfs::file_size(os_path(file), sec);
        if (sec || size > kMaxScanScriptBytes) continue;
        const auto text = read_file(file);
        if (!text) continue;
        for (const ProjectCall& call : literal_project_calls(*text)) {
            const auto tool = toolFile.find(call.name);
            if (tool == toolFile.end()) continue;
            report.warnings.push_back(tool_only_call_message(f, call, tool->second));
        }
    }
}

// A shipped game runs on the player, which has the engine's runtime commands and none of the developer-tool ones (anim.set_keys,
// scene.format, ...: Engine::runtime_command_names). A script that calls one by name fails when it runs there, so the
// export stops, with file, line and column. Only `fa.call("<literal>")` is checked (a name built at run time is not), in the
// files that ship (tools/ and tests/ do not). Commands of the project's native plugins count as the player's.
static Result<void> check_script_commands(const Project& p, const std::vector<std::string>& files) {
    using namespace tooling_detail;
    PlayerCommandContext context;
    bool contextRead = false;
    std::vector<PlayerCommandIssue> issues;
    for (const std::string& f : files) {
        if (to_lower(fs::extension(f)) != ".js") continue;
        const stdfs::path file = p.dir / fs::path_from_utf8(f);
        std::error_code sec;
        const auto size = stdfs::file_size(os_path(file), sec);
        if (sec || size > kMaxScanScriptBytes) continue;
        const auto text = read_file(file);
        if (!text) continue;
        if (text->find("call") == std::string::npos) continue;
        if (!contextRead) {
            context.plugins = declared_plugin_names(generic(p.dir));
            context.toolCommands = tool_commands(p.dir);
            contextRead = true;
        }
        for (PlayerCommandIssue& issue : player_command_issues(f, *text, context)) issues.push_back(std::move(issue));
    }
    if (issues.empty()) return {};
    constexpr std::size_t kShown = 8;
    std::string message = "export: " + std::to_string(issues.size()) +
                          (issues.size() == 1 ? " script call names" : " script calls name") +
                          " a command the exported player does not have:";
    for (std::size_t i = 0; i < issues.size() && i < kShown; ++i)
        message += "\n  " + issues[i].message + "\n    -> " + issues[i].hint;
    if (issues.size() > kShown) message += "\n  ... and " + std::to_string(issues.size() - kShown) + " more";
    return err(message,
               "The player runs the game's scripts with the runtime commands only; the commands that write project "
               "files or author assets are for the editor, the CLI and MCP. Fix each call above and export again "
               "(docs/EXPORTING.md, \"What is shipped (and what is not)\"). Scripts under tools/ and tests/ are not "
               "shipped and not checked; a name made at run time, fa.call(name), is not checked either.");
}

// What the pack (or the game folder) holds, folder by folder: fills report.largestFolders and warns about the folders that
// are almost always material for making the game, never something it loads (docs/EXPORTING.md, "What is shipped").
static void report_packed_sizes(const Project& p, const std::vector<std::string>& files, ExportReport& report) {
    std::map<std::string, ExportSize> folders;
    std::map<std::string, ExportSize> suspect;  // the packed "store", "screenshots" or "src" folders, by their path
    for (const std::string& f : files) {
        const auto staged = p.staged.find(f);
        std::error_code ec;
        const auto n = stdfs::file_size(os_path(staged != p.staged.end() ? staged->second : p.dir / f), ec);
        const std::uint64_t bytes = ec ? 0 : static_cast<std::uint64_t>(n);
        ExportSize& row = folders[report_folder(f)];
        row.name = report_folder(f);
        ++row.files;
        row.bytes += bytes;
        // The first folder on the path that has one of the three names (a folder called src deep in assets/ counts too).
        std::size_t start = 0;
        for (std::size_t slash = f.find('/'); slash != std::string::npos; slash = f.find('/', start)) {
            const std::string name = f.substr(start, slash - start);
            if (name == "store" || name == "screenshots" || name == "src") {
                ExportSize& s = suspect[f.substr(0, slash)];
                s.name = f.substr(0, slash);
                ++s.files;
                s.bytes += bytes;
                break;
            }
            start = slash + 1;
        }
    }
    for (auto& [name, row] : folders) report.largestFolders.push_back(row);
    std::sort(report.largestFolders.begin(), report.largestFolders.end(), [](const ExportSize& a, const ExportSize& b) {
        return std::make_pair(b.bytes, a.name) < std::make_pair(a.bytes, b.name);
    });
    if (report.largestFolders.size() > 5) report.largestFolders.resize(5);
    for (const auto& [name, s] : suspect)
        report.warnings.push_back(
            "The folder " + name + "/ (" + std::to_string(s.files) + " file(s), " + size_text(s.bytes) +
            ") is packed into the game. A folder of that name usually holds store pictures, screenshots or the "
            "sources of the assets, which the game never loads: if so, add \"" +
            name +
            "\" to \"export.exclude\" in "
            "factoria.json (docs/EXPORTING.md, \"What is shipped (and what is not)\")");
}

// ---- game file collection ----------------------------------------------------------------------

bool excluded_top_level(const std::string& name, const std::string& feedbackFile) {
    // steam_appid.txt makes a game run as the app it names, whoever starts it (the Steam plugin reads it in development):
    // a shipped game gets its app id from the Steam client.
    static const std::set<std::string> folders = {"build", "types", "node_modules"};
    // The development files, compared ignoring case: Windows and macOS open design.md and Agents.md as DESIGN.md and AGENTS.md.
    static const std::set<std::string> files = {"agents.md",
                                                "claude.md",
                                                "jsconfig.json",
                                                "engine_feedback.json",
                                                "engine_feedback.archive.json",
                                                "steam_appid.txt",
                                                "review.md",
                                                "design.md",
                                                "readme.md"};
    // DESIGN.md is the look of the game, read by ui.lint and the AI agents, never by the game.
    // REVIEW.md is the note the art critics and game reviewers read first (docs/AI_PROVIDERS.md, "Reviews").
    // The project's own README is documentation for whoever works on the game, and no game reads it.
    const std::string lower = to_lower(name);
    return folders.count(name) > 0 || files.count(lower) > 0 || tooling_detail::dev_only_path(name) ||
           lower == to_lower(feedbackFile) ||
           lower == to_lower(stdfs::path(feedback_archive_path(feedbackFile)).filename().string());
}

// true for a file or folder (project-relative `rel`, `name` its last part) the export leaves out by its name alone: dot
// names, export.exclude, the top-level development files, and scripts/autoplay.js (the bot play.auto runs, docs/SCRIPTING.md,
// "The bot"). Folders that hold the output or a native plugin are another check (collect_game_files).
static bool left_out_by_name(const Project& p, const stdfs::path& rel, const std::string& name) {
    if (!name.empty() && name[0] == '.') return true;
    const std::string relText = generic(rel);
    if (tooling_detail::export_excluded(p.settings.exclude, relText)) return true;  // export.exclude (a folder too)
    if (!rel.has_parent_path() && excluded_top_level(name, p.feedbackFile)) return true;
    return tooling_detail::dev_only_path(relText);
}

// true for a file no export carries, wherever it is in the project: an Alembic source (.abc, any capitalization; what it
// imports to is what a game loads) and the temporary file of a write that was killed before it finished.
static bool never_shipped_file(const stdfs::path& file) {
    return to_lower(fs::path_to_utf8(file.extension())) == ".abc" ||
           !tooling_detail::temp_write_target(fs::path_to_utf8(file.filename())).empty();
}

// Project-relative paths (forward slashes, sorted) of every file that ships.
std::vector<std::string> collect_game_files(const Project& p, const stdfs::path& outDirAbs,
                                            std::vector<std::string>* earlierExports = nullptr) {
    std::vector<std::string> out;
    std::error_code ec;
    for (stdfs::recursive_directory_iterator it(p.dir, ec), end; !ec && it != end; it.increment(ec)) {
        const stdfs::path& full = it->path();
        stdfs::path rel = stdfs::relative(full, p.dir, ec);
        bool skip = left_out_by_name(p, rel, full.filename().string());
        if (!skip && (!outDirAbs.empty() || !p.pluginFolders.empty()) && it->is_directory(ec)) {
            std::error_code ec2;
            const stdfs::path dir = stdfs::weakly_canonical(full, ec2);
            if (!outDirAbs.empty() && is_inside(dir, outDirAbs)) skip = true;  // never copy the export into itself
            // A native plugin's folder: its build is copied or linked for the platform, its sources do not ship.
            for (const stdfs::path& f : p.pluginFolders) skip = skip || dir == stdfs::weakly_canonical(f, ec2);
        }
        // An earlier export kept inside the project (dist/, out/): its folder holds the marker an export writes, and what it
        // holds is not the game: it never ships.
        if (!skip && it->is_directory(ec) && stdfs::exists(os_path(full / kExportMarkerFile), ec)) {
            skip = true;
            if (earlierExports) earlierExports->push_back(generic(rel));
        }
        if (skip) {
            if (it->is_directory(ec)) it.disable_recursion_pending();
            continue;
        }
        if (it->is_regular_file(ec) && !never_shipped_file(full)) out.push_back(generic(rel));
    }
    std::sort(out.begin(), out.end());
    return out;
}

// The files the secret scan looks at: what ships, without the release keystore a project keeps inside its folder (an
// export leaves that one out, with a warning of its own).
static std::vector<std::string> files_for_secret_scan(const Project& p, const stdfs::path& outDirAbs,
                                                      std::vector<std::string>* earlierExports = nullptr) {
    std::vector<std::string> files = collect_game_files(p, outDirAbs, earlierExports);
    if (const std::string keystore = p.settings.android.signing.keystore;
        !keystore.empty() && !stdfs::path(keystore).is_absolute())
        files.erase(std::remove(files.begin(), files.end(), generic(stdfs::path(keystore).lexically_normal())),
                    files.end());
    return files;
}

// The error of a release export that would ship secrets, with the way out of each one.
static Error secret_scan_release_failure(const SecretScanResult& found) {
    return Error{
        secret_scan_release_error(found),
        "Each line says how to fix it: leave the file out with export.exclude, or accept a false positive with "
        "export.secretScan.allow. Rotate a real secret: it is in the repository history and on every machine "
        "that built the game (docs/exporting/EXPORTING_CONTENTS.md, \"Nothing private in the pack\"). There is "
        "no switch to skip the scan."};
}

std::atomic<std::uint64_t> g_scriptCheckScans{0};

struct ScriptCheckEntry {
    std::string key;
    std::chrono::steady_clock::time_point at;
    Result<void> result;
};
std::mutex g_scriptCheckMutex;
std::map<std::string, ScriptCheckEntry> g_scriptCheckEntries;  // by project folder

// check_script_commands on the project's shipped files; with `maxAgeMs` > 0, the result of the last check of this project
// when it is that young, forget_script_check() was not called since, and factoria.json and the output folder are as they
// were (one stat, no walk of the project). Wall-clock time: editor tooling, not simulation.
static Result<void> check_script_commands_of(const Project& p, const stdfs::path& outDirAbs, std::uint32_t maxAgeMs) {
    std::string key;
    if (maxAgeMs > 0) {
        std::error_code ec;
        const stdfs::path json = os_path(p.dir / "factoria.json");
        const auto size = stdfs::file_size(json, ec);
        const auto time = ec ? stdfs::file_time_type{} : stdfs::last_write_time(json, ec);
        key = generic(outDirAbs) + "|" + std::to_string(ec ? 0 : static_cast<std::uint64_t>(size)) + "@" +
              std::to_string(ec ? 0 : static_cast<long long>(time.time_since_epoch().count()));
        std::lock_guard<std::mutex> lock(g_scriptCheckMutex);
        if (const auto it = g_scriptCheckEntries.find(generic(p.dir));
            it != g_scriptCheckEntries.end() && it->second.key == key &&
            std::chrono::steady_clock::now() - it->second.at <= std::chrono::milliseconds(maxAgeMs))
            return it->second.result;
    }
    ++g_scriptCheckScans;
    Result<void> result = check_script_commands(p, collect_game_files(p, outDirAbs));
    if (maxAgeMs > 0) {
        std::lock_guard<std::mutex> lock(g_scriptCheckMutex);
        if (g_scriptCheckEntries.size() > 16) g_scriptCheckEntries.clear();
        g_scriptCheckEntries[generic(p.dir)] =
            ScriptCheckEntry{std::move(key), std::chrono::steady_clock::now(), result};
    }
    return result;
}

std::atomic<std::uint64_t> g_playableCheckRuns{0};

struct PlayableCheckEntry {
    std::string key;      // playable_check_key of the files
    std::string jsonKey;  // size and time of factoria.json (export.exclude changes what is read)
    std::chrono::steady_clock::time_point at;
    Result<void> result;
    std::vector<std::string> warnings;
};
std::map<std::string, PlayableCheckEntry> g_playableCheckEntries;  // by project folder, under g_scriptCheckMutex

// export.licenseCheck (docs/EXPORTING.md, "Asset source and licence check"): the licence check of assets.check_licenses on the files
// that ship, the game counting as commercial. "error" stops the export on a licence that forbids the use (a non-commercial one);
// a missing record, an unclear text and the notes on share-alike and no-derivatives are warnings in every mode; a project
// with no provenance record at all is not checked (nothing says it started on licences), so an old project still exports quietly. "warn" turns the stopping findings into warnings too, "off" skips the check.
static Result<void> check_licenses_of(const Project& p, const stdfs::path& outDirAbs,
                                      std::vector<std::string>& warnings) {
    if (p.settings.licenseCheck == "off") return {};
    Json manifest = Json::object();
    if (auto text = read_file(p.dir / assets::kManifestFile)) {
        auto parsed = parse_json(*text, assets::kManifestFile);
        if (parsed.ok()) {
            manifest = *parsed;
        } else {
            // Reading it as empty would check no licence at all: a non-commercial asset would pass.
            const std::string what = std::string(assets::kManifestFile) +
                                     " cannot be read, so no licence was checked: " + parsed.error().message;
            if (p.settings.licenseCheck == "error")
                return err(
                    "export: " + what,
                    "fix the JSON of assets.json (the message names the line), or restore it from version control; "
                    "to export anyway, set \"export\": {\"licenseCheck\": \"warn\"} in factoria.json");
            warnings.push_back("licence check: " + what + " (export.licenseCheck is \"warn\")");
            return {};
        }
    }
    // A project that records no provenance at all has not started on licences: the export says nothing about the files it
    // lacks (assets.check_licenses lists them), instead of a warning on every export of every older project.
    bool anyRecord = false;
    if (auto records = manifest.find("assets"); records != manifest.end() && records->is_object())
        for (const auto& [path, entry] : records->items())
            anyRecord = anyRecord || (entry.is_object() && entry.contains("provenance"));
    if (!anyRecord) return {};
    const std::vector<LicenseFinding> findings = check_asset_licenses(manifest, collect_game_files(p, outDirAbs), true);
    if (findings.empty()) return {};
    std::vector<LicenseFinding> errors, others;
    for (const LicenseFinding& f : findings) (f.severity == "error" ? errors : others).push_back(f);
    if (p.settings.licenseCheck == "error" && !errors.empty())
        return err(
            "export: " + std::to_string(errors.size()) + (errors.size() == 1 ? " asset has" : " assets have") +
                " a licence that does not allow a game that is sold:\n" + format_license_findings(errors),
            "replace the asset or record the licence you bought (assets.set_provenance with licenseId "
            "LicenseRef-Proprietary); assets.check_licenses {\"for\":\"noncommercial\"} checks a free game. To export "
            "anyway, set \"export\": {\"licenseCheck\": \"warn\"} in factoria.json");
    for (const LicenseFinding& f : errors)
        warnings.push_back("licence check: " + f.path + ": " + f.message + " (export.licenseCheck is \"warn\")");
    // One line per kind: an old project can have hundreds of assets without a record.
    std::map<std::string, std::vector<const LicenseFinding*>> byKind;
    for (const LicenseFinding& f : others) byKind[f.kind].push_back(&f);
    for (const auto& [kind, list] : byKind) {
        std::string names;
        for (std::size_t i = 0; i < list.size() && i < 3; ++i) names += (i ? ", " : "") + list[i]->path;
        if (list.size() > 3) names += ", ...";
        warnings.push_back("licence check (" + kind + "): " + std::to_string(list.size()) + " asset" +
                           (list.size() == 1 ? "" : "s") + " (" + names + "): " + list.front()->message +
                           "; assets.check_licenses lists every one with its fix");
    }
    return {};
}

// check_playable_features on the project's shipped files. With `maxAgeMs` > 0 (the editor's repeated plans) the result of the last
// check of this project is reused while it is that young, and after that while the output folder, the scenes, prefabs, scripts and
// factoria.json keep their names, sizes and times (a walk and a stat per file, no read); forget_script_check() drops it. 0 = read everything now.
static Result<void> check_playable_features_of(const Project& p, const stdfs::path& outDirAbs, std::uint32_t maxAgeMs,
                                               std::vector<std::string>& warnings) {
    const std::string folder = generic(p.dir);
    std::string jsonKey;
    {
        std::error_code ec;
        const stdfs::path json = os_path(p.dir / "factoria.json");
        const auto size = stdfs::file_size(json, ec);
        const auto time = ec ? stdfs::file_time_type{} : stdfs::last_write_time(json, ec);
        jsonKey = generic(outDirAbs) + "|" + std::to_string(ec ? 0 : static_cast<std::uint64_t>(size)) + "@" +
                  std::to_string(ec ? 0 : static_cast<long long>(time.time_since_epoch().count()));
    }
    const auto reuse = [&](const PlayableCheckEntry& e) {
        warnings.insert(warnings.end(), e.warnings.begin(), e.warnings.end());
        return e.result;
    };
    if (maxAgeMs > 0) {
        std::lock_guard<std::mutex> lock(g_scriptCheckMutex);
        if (const auto it = g_playableCheckEntries.find(folder);
            it != g_playableCheckEntries.end() && it->second.jsonKey == jsonKey &&
            std::chrono::steady_clock::now() - it->second.at <= std::chrono::milliseconds(maxAgeMs))
            return reuse(it->second);
    }
    const std::vector<std::string> files = collect_game_files(p, outDirAbs);
    std::string key;
    if (maxAgeMs > 0) {
        key = generic(outDirAbs) + "|" + playable_check_key(p, files);
        std::lock_guard<std::mutex> lock(g_scriptCheckMutex);
        if (const auto it = g_playableCheckEntries.find(folder);
            it != g_playableCheckEntries.end() && it->second.key == key) {
            it->second.jsonKey = jsonKey;
            it->second.at = std::chrono::steady_clock::now();
            return reuse(it->second);
        }
    }
    ++g_playableCheckRuns;
    std::vector<std::string> found;
    Result<void> result = check_playable_features(p, files, found);
    if (maxAgeMs > 0) {
        std::lock_guard<std::mutex> lock(g_scriptCheckMutex);
        if (g_playableCheckEntries.size() > 16) g_playableCheckEntries.clear();
        g_playableCheckEntries[folder] =
            PlayableCheckEntry{std::move(key), std::move(jsonKey), std::chrono::steady_clock::now(), result, found};
    }
    warnings.insert(warnings.end(), found.begin(), found.end());
    return result;
}

// The folders of an export that the build of the app works in (relative, forward slashes). An export over such an export
// keeps them, and the report does not list them.
//   Gradle (Android): the Gradle daemon, alive for 15 minutes after a build (platforms/android/gradle.properties), keeps
//     files in them open, which on Windows stops a delete; they also make the next build incremental.
//   Xcode (the iOS development app only, `live`): ./build_ios.sh builds in build/, and keeping it spares "Run again" a
//     build of the whole engine. Any other iOS export starts clean.
enum class BuildFolders { None, Gradle, Xcode };
BuildFolders build_folders(const std::string& platform, bool live) {
    if (platform == "android") return BuildFolders::Gradle;
    return platform == "ios" && live ? BuildFolders::Xcode : BuildFolders::None;
}
bool build_working_dir(BuildFolders kept, const std::string& rel) {
    if (kept != BuildFolders::Gradle) return kept == BuildFolders::Xcode && rel == "build";
    if (rel == ".gradle" || rel == ".kotlin" || rel == "build" || rel == "app/build") return true;
    if (rel.rfind("plugins/", 0) != 0) return false;
    const std::size_t slash = rel.find('/', 8);  // plugins/<name>/build
    return slash != std::string::npos && slash > 8 && rel.compare(slash, std::string::npos, "/build") == 0;
}
// A folder with a Gradle working folder inside: app, plugins, plugins/<name>.
bool holds_gradle_working_dir(const std::string& rel) {
    return rel == "app" || rel == "plugins" ||
           (rel.rfind("plugins/", 0) == 0 && rel.size() > 8 && rel.find('/', 8) == std::string::npos);
}

// The files a game that runs from an export holds open for as long as it runs, so that Windows refuses to delete them:
// its executable and libraries (Windows maps them) and its pack. Its loose files are read and closed again.
bool held_while_running(const std::string& rel) {
    const std::string ext = to_lower(fs::extension(rel));
    if (ext == ".exe" || ext == ".dll" || ext == ".pak" || ext == ".so" || ext == ".dylib") return true;
    if (rel.find(".app/Contents/MacOS/") != std::string::npos) return true;  // a macOS bundle's executable
    return rel.find('/') == std::string::npos && ext.empty();                // a Linux player at the top
}

// What a kept Xcode build folder must not carry over: the CMake cache (an option this export no longer passes, such as
// a removed plugin, would stay set), the project made from it, and the apps already assembled (Xcode leaves in a bundle
// the files it no longer copies). The object files stay, and Xcode puts the app together again.
void remove_stale_xcode_output(const stdfs::path& build, std::error_code& ec) {
    std::vector<stdfs::path> stale = {build / "CMakeCache.txt", build / "FactorIA.xcodeproj"};
    // build/<config>/*.app with the downloaded engine; build/player/<config>/*.app when it is built from source.
    std::error_code lec;
    for (stdfs::recursive_directory_iterator it(os_path(build), lec), end; !lec && it != end; it.increment(lec)) {
        std::error_code tec;
        if (!it->is_directory(tec) || tec) continue;
        if (it->path().extension() == ".app") {
            stale.push_back(it->path());
            it.disable_recursion_pending();
        } else if (it.depth() >= 3) {
            it.disable_recursion_pending();
        }
    }
    for (const stdfs::path& path : stale) {
        std::error_code rec;
        fs::remove_tree(path, rec);
        if (rec && !ec) ec = rec;
    }
}

// Deletes the previous export in `outRoot`, keeping the build's working folders (and the folders around them).
void remove_output(const stdfs::path& outRoot, BuildFolders kept, std::error_code& ec) {
    ec.clear();
    if (kept == BuildFolders::None) {
        fs::remove_tree(outRoot, ec);
        return;
    }
    std::error_code sec;
    if (!stdfs::is_directory(stdfs::symlink_status(os_path(outRoot), sec))) {
        fs::remove_tree(outRoot, ec);
        return;
    }
    std::function<void(const stdfs::path&, const std::string&)> clear = [&](const stdfs::path& dir,
                                                                            const std::string& relDir) {
        std::error_code lec;
        std::vector<stdfs::path> names;
        for (stdfs::directory_iterator it(os_path(dir), lec), end; !lec && it != end; it.increment(lec))
            names.push_back(it->path().filename());
        if (lec && !ec) ec = lec;
        for (const stdfs::path& name : names) {
            const std::string rel = relDir.empty() ? fs::path_to_utf8(name) : relDir + "/" + fs::path_to_utf8(name);
            const stdfs::path path = dir / name;
            std::error_code tec;
            const bool folder = stdfs::is_directory(stdfs::symlink_status(os_path(path), tec));
            if (folder && build_working_dir(kept, rel)) continue;
            // The marker stays beside a kept build/, so that an export that fails now does not leave a folder the next
            // one refuses to replace.
            if (kept == BuildFolders::Xcode && rel == kExportMarkerFile) continue;
            if (folder && kept == BuildFolders::Gradle && holds_gradle_working_dir(rel)) {
                clear(path, rel);  // the folder itself stays
                continue;
            }
            std::error_code rec;
            fs::remove_tree(path, rec);
            if (rec && !ec) ec = rec;
        }
    };
    clear(outRoot, "");
    if (kept == BuildFolders::Xcode) remove_stale_xcode_output(outRoot / "build", ec);
}

// The files of an export, relative to its root. A build that ran in it (Gradle: .gradle/, build/, app/build/,
// plugins/<name>/build/; Xcode: build/) left thousands of products: they are not part of the export and are left out.
std::vector<std::string> list_files(const stdfs::path& root, BuildFolders kept) {
    std::vector<std::string> out;
    std::error_code ec;
    const stdfs::path osRoot = os_path(root);
    for (stdfs::recursive_directory_iterator it(osRoot, ec), end; !ec && it != end; it.increment(ec)) {
        const std::string rel = generic(it->path().lexically_relative(osRoot));
        if (kept != BuildFolders::None && it->is_directory(ec) && build_working_dir(kept, rel)) {
            it.disable_recursion_pending();
            continue;
        }
        if (it->is_regular_file(ec)) out.push_back(rel);
    }
    std::sort(out.begin(), out.end());
    return out;
}

// ---- mobile: choosing the mode (the modes are described in export_internal.h) ------------------------

bool android_libs_present(const stdfs::path& libs) {
    std::error_code ec;
    for (const char* abi : kAndroidAbis)
        if (!stdfs::is_regular_file(libs / "jniLibs" / abi / "libfactoria_player.so", ec)) return false;
    return true;
}

bool ios_libs_present(const stdfs::path& libs) {
    std::error_code ec;
    for (const char* slice : kIosSlices)
        if (!stdfs::is_regular_file(libs / slice / kIosMarkerLib, ec)) return false;
    return true;
}

Result<stdfs::path> engine_checkout(const std::string& root, const char* need, const std::string& requestedBy,
                                    bool prebuilt = true) {
    std::error_code ec;
    stdfs::path r = stdfs::weakly_canonical(root, ec);
    if (!stdfs::exists(r / "CMakeLists.txt", ec) || !stdfs::exists(r / need, ec))
        return err("export: engine checkout not found at '" + generic(r) + "' (missing " + need +
                       (requestedBy.empty() ? "" : "; requested with " + requestedBy) + ")",
                   std::string("point it at the FactorIA repository folder (the one with CMakeLists.txt and "
                               "platforms/)") +
                       (prebuilt ? ", or leave --engine-root and $FACTORIA_ENGINE_DIR unset to use the prebuilt "
                                   "players of the FactorIA download"
                                 : ": there are no prebuilt visionOS players, the engine is compiled from it"));
    return r;
}

// visionOS has no prebuilt players: the engine checkout that was asked for, else the one factoria was built from.
Result<MobileSetup> resolve_visionos(const ExportOptions& o) {
    constexpr const char* kNeed = "platforms/visionos/Info.plist.in";
    std::string root = o.engineRoot, via = "--engine-root";
    if (root.empty()) {
        if (const char* env = std::getenv("FACTORIA_ENGINE_DIR"); env && *env) root = env, via = "$FACTORIA_ENGINE_DIR";
    }
    MobileSetup s;
    if (!root.empty()) {
        auto engine = engine_checkout(root, kNeed, via, false);
        if (!engine.ok()) return engine.error();
        s.engine = *engine;
        return s;
    }
    const std::string builtFrom = o.buildSourceRoot.empty() ? std::string(FA_SOURCE_ROOT) : o.buildSourceRoot;
    if (auto engine = engine_checkout(builtFrom, kNeed, {}); engine.ok()) {
        s.engine = *engine;
        return s;
    }
    return err(
        "export: cannot export for visionos: there are no prebuilt visionOS players, the engine is compiled from "
        "source, and no engine checkout was found (the one factoria was built from, '" +
            builtFrom + "', has no " + kNeed + ")",
        "set FACTORIA_ENGINE_DIR (or pass --engine-root) to a FactorIA source checkout");
}

// Picks the mode. In order:
//   1. an engine checkout was asked for (--engine-root, else $FACTORIA_ENGINE_DIR when no --mobile-dir was given): source;
//   2. a prebuilt players folder was given (--mobile-dir) or <factoria dir>/mobile holds them: prebuilt;
//   3. the checkout factoria was built from still exists (a development build): source;
//   4. otherwise an error that says what to do.
Result<MobileSetup> resolve_mobile(const ExportOptions& o, const std::string& platform) {
    const bool android = platform == "android";
    if (platform == "visionos") return resolve_visionos(o);
    const char* need = android ? "platforms/android/settings.gradle" : "platforms/ios/Info.plist.in";
    const std::string sub = android ? "android" : "ios";
    const stdfs::path mobile = o.mobileDir.empty() ? executable_dir() / "mobile" : stdfs::path(o.mobileDir);
    const stdfs::path libs = mobile / sub;

    std::string root = o.engineRoot, via = "--engine-root";
    if (root.empty() && o.mobileDir.empty()) {
        if (const char* env = std::getenv("FACTORIA_ENGINE_DIR"); env && *env) root = env, via = "$FACTORIA_ENGINE_DIR";
    }
    MobileSetup s;
    if (!root.empty()) {
        auto engine = engine_checkout(root, need, via);
        if (!engine.ok()) return engine.error();
        s.engine = *engine;
        return s;
    }
    if (android ? android_libs_present(libs) : ios_libs_present(libs)) {
        s.prebuilt = true;
        s.libs = libs;
        return s;
    }
    const std::string what = android
                                 ? "libfactoria_player.so in " + generic(libs / "jniLibs" / "<abi>")
                                 : std::string(kIosMarkerLib) + " in " + generic(libs / "<iphoneos|iphonesimulator>");
    if (!o.mobileDir.empty())
        return err("export: no prebuilt " + std::string(android ? "Android" : "iOS") + " player: " + what +
                       " not found",
                   "point --mobile-dir at the mobile/ folder of the FactorIA download, or omit it");
    const std::string builtFrom = o.buildSourceRoot.empty() ? std::string(FA_SOURCE_ROOT) : o.buildSourceRoot;
    if (auto engine = engine_checkout(builtFrom, need, {}); engine.ok()) {
        s.engine = *engine;
        return s;
    }
    // The mobile libraries `factoria setup players` downloaded for this factoria version (<home>/players/<version>/mobile).
    if (const std::string installed = installed_mobile_dir(); !installed.empty()) {
        const stdfs::path installedLibs = stdfs::path(installed) / sub;
        if (android ? android_libs_present(installedLibs) : ios_libs_present(installedLibs)) {
            s.prebuilt = true;
            s.libs = installedLibs;
            return s;
        }
    }
    return err(
        "export: cannot export for " + platform + ": no prebuilt player (" + what +
            " not found) and no engine "
            "source checkout (the one factoria was built from, '" +
            builtFrom + "', has no " + need + ")",
        "run `factoria setup players` (the editor: Set up in the Export panel) to download the prebuilt players of "
        "this FactorIA version" +
            std::string(android ? "" : " (the iOS ones come from the macOS package)") +
            ", use the FactorIA download from https://github.com/OxtailGames/FactorIA/releases, whose mobile/ folder "
            "holds them, or set FACTORIA_ENGINE_DIR (or pass --engine-root) to a FactorIA source checkout to compile "
            "the "
            "engine from source");
}

// ---- license notices -----------------------------------------------------------------------------

// The runtime inside the game is FactorIA (MIT) plus third-party code whose licenses ask for their notices in every
// copy: FACTORIA_NOTICES.txt goes where it ships with the game (next to the executable, or inside the app bundle/APK).
stdfs::path notices_dir(const Project& p, const std::string& platform, const stdfs::path& outRoot) {
    if (platform == "macos") return outRoot / (fs_safe_name(p.name) + ".app") / "Contents" / "Resources";
    if (platform == "android") return outRoot / "app" / "src" / "main" / "assets";
    if (platform == "ios" || platform == "visionos") {
        // An iOS export with export.protect has game.pak and no game/ folder: the notices sit next to it.
        std::error_code ec;
        return stdfs::exists(os_path(outRoot / "game.pak"), ec) ? outRoot : outRoot / "game";
    }
    return outRoot;
}

Result<void> write_notices(const Project& p, const std::string& platform, const stdfs::path& outRoot,
                           ExportReport& report) {
    const stdfs::path dir = notices_dir(p, platform, outRoot);
    if (auto r = write_text(dir / kExportNoticesFile,
                            third_party_notices(NoticeScope::Game, std::set<std::string>(report.builtinFonts.begin(),
                                                                                         report.builtinFonts.end())));
        !r.ok())
        return r;
    report.notices = generic((dir.lexically_relative(outRoot) / kExportNoticesFile).lexically_normal());
    report.nextSteps.push_back(report.notices +
                               " holds the licenses of the FactorIA runtime inside the game: keep it in "
                               "what you distribute (docs/EXPORTING.md, \"License notices\")");
    return {};
}

// AI_CONTENT_DISCLOSURE.md at the top of the export when any asset of the project is recorded as made with AI
// (provenance in assets.json): the text for the AI questions of Steam's content survey. `projectFiles` are the project's
// files before the asset steps swapped some for their converted forms.
Result<void> write_ai_disclosure(const Project& p, const std::vector<std::string>& projectFiles,
                                 const stdfs::path& outRoot, ExportReport& report) {
    auto text = read_file(p.dir / assets::kManifestFile);
    if (!text) return {};
    auto manifest = parse_json(*text, assets::kManifestFile);
    if (!manifest.ok() || !has_ai_content(*manifest)) return {};
    if (auto r = write_text(outRoot / kAiDisclosureFile, ai_content_disclosure(*manifest, projectFiles)); !r.ok())
        return r;
    report.nextSteps.push_back(std::string(kAiDisclosureFile) +
                               " answers the AI-generated content questions of store forms (Steam); "
                               "check its section on assets without provenance first");
    return {};
}

// ---- the output folder: only one an export wrote is replaced ---------------------------------------

// kExportMarkerFile, written first into every export folder (so an export that stopped halfway is replaced too).
std::string marker_text(const Project& p, const std::string& platform) {
    return "Written by `factoria export` (" + platform + " export of \"" + replace_all(p.name, "\n", " ") +
           "\").\n"
           "The next export of this game deletes this folder and writes it again. A folder of that name without this\n"
           "file is never deleted: the export stops with an error instead (docs/EXPORTING.md). The game does not need\n"
           "this file; leave it out of what you ship if you like.\n";
}

// export_project deletes <out>/<slug>-<platform> before writing it, so the plan accepts it only when an export wrote
// it: the marker is there, or FACTORIA_NOTICES.txt is where this platform's export puts it (exports made before the
// marker existed). Absent or empty is fine too. Anything else, e.g. a folder of the user's that happens to have the
// name, is an error that says how to proceed.
Result<void> check_replaceable(const Project& p, const std::string& platform, const stdfs::path& outRoot) {
    std::error_code ec;
    if (!stdfs::exists(stdfs::symlink_status(os_path(outRoot), ec))) return {};
    const std::string where = "'" + generic(outRoot) + "'";
    const std::string choose = "choose another output folder (--out, the `out` argument of project.export, or "
                               "Choose... in the editor's Export "
                               "window)";
    if (!stdfs::is_directory(os_path(outRoot), ec))
        return err("export: " + where +
                       " already exists and is not a folder; an export would delete it, so it is left "
                       "as it is",
                   choose + ", or move or delete that file yourself");
    if (stdfs::is_regular_file(os_path(outRoot / kExportMarkerFile), ec)) return {};
    if (stdfs::is_regular_file(os_path(notices_dir(p, platform, outRoot) / kExportNoticesFile), ec)) return {};
    if (bool empty = stdfs::is_empty(os_path(outRoot), ec); empty && !ec) return {};
    return err(
        "export: the output folder " + where + " already exists and was not written by an export (it has no " +
            kExportMarkerFile + " file); an export would delete it, so it is left as it is",
        choose + ", or move or delete that folder yourself if nothing in it is needed. A folder an older "
                 "factoria exported has no marker either: delete it once and export again; later exports replace it on "
                 "their own");
}

// ---- plan: every check, before anything is written ------------------------------------------------

struct Plan {
    std::string platform;
    Project project;
    stdfs::path outParent, outRoot;  // absolute; outRoot = outParent/<slug>-<platform>, replaced by the export (absent,
                                     // empty or an earlier export: check_replaceable)
    stdfs::path player;              // desktop
    stdfs::path vulkanPlayer;  // linux: the Vulkan variant next to the player (export.linux.vulkanPlayer), or empty
    WebPlayer web;             // web
    stdfs::path webZip;        // web: <outParent>/<slug>-web.zip, next to the export folder (empty with singleFile)
    stdfs::path webPage;       // web, singleFile: <outRoot>/<slug>.html
    MobileSetup mobile;        // android/ios
    Image icon;                // linux/windows/macos/ios, only when the plan is made for an export: the platform's icon
    AndroidPlan android;       // android
    AppImagePlan appimage;     // linux, format "appimage"
    MsixPlan msix;             // windows, format "msix"
    std::vector<std::string> warnings;
    bool playable = false;  // platform "playable": built as web singleFile (plan.platform is "web" inside the export)
    PlayableTarget playableTarget;  // playable: the network the page is made for and whether its package is a zip
};

// The data tables of the project (docs/DATA_TABLES.md, "Checks"): the error an export gives when one of them has errors.
std::optional<Error> data_table_error(const Project& p) {
    std::vector<ValidationIssue> tableErrors, tableWarnings;
    assets_detail::check_table_documents(generic(p.dir), tableErrors, tableWarnings);
    if (tableErrors.empty()) return std::nullopt;
    return Error{"export: the data tables have " + std::to_string(tableErrors.size()) +
                     " error(s), the first: " + tableErrors[0].to_string(),
                 "Run `factoria validate` (or data.check) to list them all, fix them, and export again."};
}

// The options an export works with: platform "playable" builds like web with singleFile forced (export_web writes the page of
// platforms/web/playable.html instead of shell.html), so everything below sees a one-file web export.
ExportOptions effective_options(const ExportOptions& requested) {
    ExportOptions o = requested;
    if (!o.platform.empty() && normalize_export_platform(o.platform) == "playable") {
        o.platform = "web";
        o.singleFile = true;
    }
    return o;
}

// With `forExport` the icon of a desktop or iOS export is decoded (it is used right away); a plan alone only checks
// that its file exists (plan_export runs every few seconds in the editor), with the same error the export would give.
Result<Plan> make_plan(const ExportOptions& requested, bool forExport = false, bool checkTables = false) {
    Plan plan;
    plan.platform = normalize_export_platform(requested.platform);
    if (plan.platform.empty())
        return err("export: unknown platform '" + requested.platform + "'",
                   "use one of: linux, windows, macos, android, ios, visionos, web, playable");
    plan.playable = plan.platform == "playable";
    {
        auto target =
            plan_playable(requested, plan.playable);  // before anything is read: the options contradict or do not
        if (!target.ok()) return target.error();
        plan.playableTarget = std::move(target.value());
    }
    const ExportOptions options = effective_options(requested);
    if (plan.playable) plan.platform = "web";
    if (options.singleFile && plan.platform != "web")
        return err("export: /singleFile applies to the web platform only (this export is for " + plan.platform + ")",
                   "pass platform \"web\" with singleFile, or leave singleFile out");
    // A live export is the development app of a phone (docs/LIVE_EDITS.md): both contradictions stop before any work.
    if (options.live && plan.platform != "android" && plan.platform != "ios")
        return err("export: /live applies to android and ios only (this export is for " + plan.platform + ")",
                   "on a computer run the development player on the project: factoria_player_dev <project> --live "
                   "<project>/.factoria/live-pairing.json (project.live writes that file; docs/LIVE_EDITS.md)");
    if (options.live && options.release)
        return err("export: /live with /release: a release export never carries the live link, with or without "
                   "export.protect",
                   "leave release out for a development app, or leave live out for the build you publish");
    if (options.server) {
        if (plan.platform != "linux" && plan.platform != "windows" && plan.platform != "macos")
            return err("export: /server applies to linux, windows and macos only (this export is for " + plan.platform +
                           ")",
                       "a dedicated server runs on a computer: pass platform \"linux\" (or windows, macos), or leave "
                       "server out");
        if (!options.format.empty() && to_lower(options.format) != "folder")
            return err("export: /server with /format '" + options.format + "': a dedicated server is a plain folder",
                       "leave format out (or export the client, without server, to get that format)");
    }
    auto project = load_and_validate(options, plan.platform, plan.warnings);
    if (!project.ok()) return project.error();
    plan.project = std::move(project.value());
    const Project& p = plan.project;

    std::error_code ec;
    const stdfs::path outParent = options.outDir.empty() ? p.dir / "build" / "export" : stdfs::path(options.outDir);
    plan.outParent = stdfs::weakly_canonical(stdfs::absolute(outParent, ec), ec);
    const std::string slug = slugify(p.name, '-').empty() ? "game" : slugify(p.name, '-');
    std::string folder = plan.playable ? std::string("playable") : plan.platform;
    // Each headset's app has a folder of its own: with one folder, an export would delete the app of the other.
    if (folder == "android")
        if (const std::string headset = export_detail::android_headset_of(options, p.settings.android);
            std::find(android_headsets().begin(), android_headsets().end(), headset) != android_headsets().end())
            folder += "-" + headset;
    if (options.server) folder += "-server";
    plan.outRoot = plan.outParent / (slug + "-" + folder);
    if (is_inside(p.dir, plan.outRoot) || plan.outRoot == p.dir)
        return err("export: output folder '" + generic(plan.outRoot) + "' would contain the project",
                   "choose another --out folder");
    if (auto r = check_replaceable(p, plan.platform, plan.outRoot); !r.ok()) return r.error();
    // The same result on every platform: a plan the editor repeats (scriptCheckMaxAgeMs) does not read the scripts again until
    // the result is old or forget_script_check() was called; an export always reads them.
    if (auto r = check_script_commands_of(p, plan.outParent == p.dir ? plan.outRoot : plan.outParent,
                                          forExport ? 0 : options.scriptCheckMaxAgeMs);
        !r.ok())
        return r.error();
    // Data tables (docs/DATA_TABLES.md, "Checks"): a game that ships a table with a bad cell, a row that points at nothing or a
    // missing asset fails here, with the same errors as `factoria validate`. Not on the editor's plans (they repeat every few seconds);
    // a dry run of project.export checks them (`checkTables`).
    if (forExport || checkTables)
        if (auto e = data_table_error(p)) return *e;
    if ((forExport || checkTables) && options.checkLicenses)
        if (auto r = check_licenses_of(p, plan.outParent == p.dir ? plan.outRoot : plan.outParent, plan.warnings);
            !r.ok())
            return r.error();
    // A playable ad runs on the small player: its scenes, prefabs and scripts are read against the feature tables
    // (export_playable_features.cpp). The editor's repeated plan (scriptCheckMaxAgeMs) shows the last result while the files are as
    // they were, so the Export panel shows the check before Export; an export always reads them.
    if (plan.playable)
        if (auto r = check_playable_features_of(p, plan.outParent == p.dir ? plan.outRoot : plan.outParent,
                                                forExport ? 0 : options.scriptCheckMaxAgeMs, plan.warnings);
            !r.ok())
            return r.error();
    // A release export puts the storage secret into the player slot, which holds a limited length: say it before any work.
    if (options.release && (p.settings.protect.encrypt_for(true) || p.settings.protect.sign_for(true)))
        if (auto secret = project_storage_secret(fs::path_to_utf8(p.dir)); !secret.ok())
            return err("export: " + secret.error().message, secret.error().hint);

    // Checked before the player: on a computer that cannot build an AppImage, a missing player is beside the point.
    const bool appimage = plan.platform == "linux" && to_lower(options.format) == "appimage";
    if (appimage) {
        auto image = plan_appimage(options, p, plan.outRoot);
        if (!image.ok()) return image.error();
        plan.appimage = std::move(image.value());
    }

    if (plan.platform == "android" || plan.platform == "ios" || plan.platform == "visionos") {
        auto setup = resolve_mobile(options, plan.platform);
        if (!setup.ok()) return setup.error();
        plan.mobile = std::move(setup.value());
        if (plan.mobile
                .prebuilt) {  // the engine compiled from source is this checkout's; prebuilt libraries have a fingerprint
            std::vector<stdfs::path> libs;  // the ones with a build fingerprint
            if (options.live) {
                std::vector<stdfs::path> needed;
                if (plan.platform == "android")
                    for (const char* abi : kAndroidAbis)
                        needed.push_back(plan.mobile.libs / "jniLibs" / abi / kAndroidDevLib);
                else
                    for (const char* slice : kIosSlices)
                        for (const char* lib : kIosDevLibs)
                            needed.push_back(plan.mobile.libs / slice / kIosDevDir / lib);
                for (const stdfs::path& lib : needed) {
                    std::error_code missing;
                    if (!stdfs::is_regular_file(os_path(lib), missing))
                        return err("export: the prebuilt players in '" + generic(plan.mobile.libs) +
                                       "' have no development player, which a live export needs (missing " +
                                       generic(lib) + ")",
                                   "use the mobile libraries of this FactorIA version (`factoria setup players`), or "
                                   "--engine-root <FactorIA checkout> to build them from source");
                    // libfa_live.a, the second iOS archive, carries no fingerprint of its own.
                    if (lib.filename() != stdfs::path(kIosDevLibs[1])) libs.push_back(lib);
                }
            } else if (plan.platform == "android")
                for (const char* abi : kAndroidAbis) {
                    libs.push_back(plan.mobile.libs / "jniLibs" / abi / "libfactoria_player.so");
                    if (p.settings.android.vulkanPlayer && android_vulkan_libs_present(plan.mobile.libs))
                        libs.push_back(plan.mobile.libs / "jniLibs" / abi / kAndroidVulkanLib);
                }
            else
                for (const char* slice : kIosSlices) libs.push_back(plan.mobile.libs / slice / kIosMarkerLib);
            for (const stdfs::path& lib : libs)
                if (auto r = check_player_build(options, lib, plan.platform, plan.warnings); !r.ok()) return r.error();
        }
    } else if (plan.platform == "web") {
        auto web = find_web_player(
            options, options.buildSourceRoot.empty() ? std::string(FA_SOURCE_ROOT) : options.buildSourceRoot,
            plan.playable);
        if (!web.ok()) return web.error();
        plan.web = std::move(web.value());
        if (auto r = check_player_build(options, plan.web.wasm, plan.platform, plan.warnings,
                                        plan.playable ? "playable" : "full");
            !r.ok())
            return r.error();
        if (options
                .singleFile) {  // refused before anything is built; the pack is not written yet, so only the player counts here
            if (auto r = check_web_single_file(options, plan.web, 0, false); !r.ok()) return r.error();
            plan.webPage =
                plan.outRoot / (plan.playable ? playable_page_name(p, plan.playableTarget) : web_single_file_name(p));
            if (plan.playableTarget.zip) plan.webZip = plan.outParent / (slug + "-playable.zip");
        } else {
            plan.webZip = plan.outParent / (slug + "-web.zip");
        }
    } else {
        auto player = find_player(options, plan.platform);
        if (!player.ok()) return player.error();
        plan.player = std::move(player.value());
        if (auto r = check_player_build(options, plan.player, plan.platform, plan.warnings); !r.ok()) return r.error();
        // Linux: the Vulkan variant next to the player ships as the game's executable, the GL player as its fallback
        // (export.linux.vulkanPlayer; a player without the variant beside it ships alone, as before).
        if (plan.platform == "linux" && p.settings.linux.vulkanPlayer && !options.server) {
            std::error_code vulkanError;
            const stdfs::path vulkan = vulkan_player_beside(plan.player);
            if (stdfs::is_regular_file(os_path(vulkan), vulkanError)) {
                if (auto r = check_player_build(options, vulkan, plan.platform, plan.warnings); !r.ok())
                    return r.error();
                plan.vulkanPlayer = vulkan;
            }
        }
    }
    // --format wins over export.windows.format of factoria.json.
    const std::string windowsFormat = !options.format.empty() ? to_lower(options.format) : p.settings.windows.format;
    const bool msix = plan.platform == "windows" && windowsFormat == "msix" && !options.server;
    if (msix) {
        auto package = plan_msix(options, p, plan.outParent, plan.warnings);
        if (!package.ok()) return package.error();
        plan.msix = std::move(package.value());
    }
    if (plan.platform == "android") {  // the Android export loads its own icons (they are a set of layers)
        auto android = plan_android(options, p, plan.outRoot, plan.warnings, forExport);
        if (!android.ok()) return android.error();
        plan.android = std::move(android.value());
    } else {
        if (!options.format.empty() && !appimage && !msix && to_lower(options.format) != "folder")
            plan.warnings.push_back(
                "The format '" + options.format +
                "' only applies to android (apk, aab, gradle), linux (appimage) and windows (msix); " + plan.platform +
                " has a single format, so it is ignored");
        if (plan.platform == "web" || options.server) return plan;  // no icon: nothing shows it
        const std::string rel = p.settings.icon_for(plan.platform);
        std::error_code iconEc;
        if (forExport || (!rel.empty() && !stdfs::is_regular_file(p.dir / rel, iconEc))) {
            auto icon = load_platform_icon(p, plan.platform, plan.warnings);
            if (!icon.ok()) return icon.error();
            plan.icon = std::move(icon.value());
        }
    }
    return plan;
}

}  // namespace

namespace export_detail {

std::uint64_t script_check_scans() { return g_scriptCheckScans.load(); }
std::uint64_t playable_check_runs() { return g_playableCheckRuns.load(); }
std::vector<std::string> shipped_files(const Project& p, const stdfs::path& outDirAbs) {
    return collect_game_files(p, outDirAbs);
}

}  // namespace export_detail

void forget_script_check() {
    std::lock_guard<std::mutex> lock(g_scriptCheckMutex);
    g_scriptCheckEntries.clear();
    g_playableCheckEntries.clear();
}

namespace export_detail {

std::vector<std::string> list_game_files(const stdfs::path& dir, const std::string& feedbackFile) {
    Project p;
    p.dir = dir;
    p.feedbackFile = feedbackFile;
    if (auto settings = load_export_settings(generic(dir)); settings.ok()) p.settings.exclude = settings->exclude;
    if (auto project = load_project(generic(dir)); project.ok())
        for (const PluginSettings& plugin : project->plugins)
            if (auto folder = plugin_folder(generic(dir), plugin); folder.ok())
                p.pluginFolders.push_back(fs::path_from_utf8(folder.value()));
    return collect_game_files(p, {});
}

}  // namespace export_detail

stdfs::path executable_dir() {
    std::error_code ec;
#if defined(_WIN32)
    wchar_t buf[MAX_PATH * 4];
    DWORD n = GetModuleFileNameW(nullptr, buf, DWORD(sizeof(buf) / sizeof(buf[0])));
    if (n > 0) return stdfs::path(std::wstring(buf, n)).parent_path();
#elif defined(__APPLE__)
    char buf[4096];
    uint32_t size = sizeof(buf);
    if (_NSGetExecutablePath(buf, &size) == 0) return stdfs::weakly_canonical(buf, ec).parent_path();
#else
    stdfs::path p = stdfs::read_symlink("/proc/self/exe", ec);
    if (!ec) return p.parent_path();
#endif
    return stdfs::current_path(ec);
}

std::string normalize_export_platform(const std::string& name) {
    std::string n;
    for (char c : name) n += static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
    if (n.empty()) return host_platform();
    if (n == "win" || n == "win32" || n == "windows" || n == "win64") return "windows";
    if (n == "mac" || n == "macos" || n == "osx" || n == "darwin") return "macos";
    if (n == "linux") return "linux";
    if (n == "android") return "android";
    if (n == "ios" || n == "iphone") return "ios";
    if (n == "visionos" || n == "xros" || n == "visionpro" || n == "vision-pro") return "visionos";
    if (n == "web" || n == "html5" || n == "browser" || n == "wasm") return "web";
    if (n == "playable" || n == "playable-ad" || n == "playable_ad" || n == "ad") return "playable";
    return {};
}

std::vector<std::string> ExportReport::size_lines() const {
    std::vector<std::string> out;
    if (assetSourceStripped > 0)
        out.push_back("Embedded asset source (author, licence, prompt) removed from " +
                      std::to_string(assetSourceStripped) + " shipped file(s); export.keepAssetSource true keeps it.");
    if (rayShaderFiles > 0)
        out.push_back("Custom materials at ray hits: " + std::to_string(rayShaderFiles) + " shader file(s), " +
                      std::to_string((rayShaderBytes + 1023) / 1024) + " KiB, because " + rayShadersBecause +
                      " (export.rayTracingShaders \"off\" leaves them out).");
    if (!largestFolders.empty()) {
        std::string line = "Largest folders in the game:";
        for (const ExportSize& f : largestFolders)
            line += "\n  " + f.name + "  " + size_text(f.bytes) + " (" + std::to_string(f.files) + " files)";
        out.push_back(line);
    }
    if (!meshClusters.empty()) {
        std::uint64_t bytes = 0;
        for (const ExportClusters& c : meshClusters) bytes += c.bytes;
        std::string line = "Mesh clusters: " + std::to_string(meshClusters.size()) + " model(s), " + size_text(bytes) +
                           " (render.meshClusters)";
        for (const ExportClusters& c : meshClusters)
            line += "\n  " + c.file + ".fclu: " + size_text(c.bytes) + ", " + std::to_string(c.triangles) +
                    " triangles, " + std::to_string(c.clusters) + " clusters, " + std::to_string(c.levels) +
                    " levels, " + std::to_string(c.coarsestTriangles) + " triangles at the coarsest";
        out.push_back(line);
    }
    if (!geometry.empty()) {
        std::uint64_t before = 0, after = 0, changed = 0;
        double loadBefore = 0, loadAfter = 0;
        for (const ExportGeometry& g : geometry) {
            before += g.bytesBefore;
            after += g.bytesAfter;
            loadBefore += g.loadMsBefore;
            loadAfter += g.loadMsAfter;
            if (g.quantized || g.compressed) ++changed;
        }
        auto ms_text = [](double ms) {
            char buf[32];
            std::snprintf(buf, sizeof buf, "%.1f ms", ms);
            return std::string(buf);
        };
        std::string line = "Models: " + std::to_string(geometry.size()) + " glTF file(s), " + size_text(before) +
                           " -> " + size_text(after) + "; steps " + meshSteps +
                           " (export.meshes, or the import settings quantize and compress of a model); " +
                           std::to_string(changed) + " rewritten; load " + ms_text(loadBefore) + " -> " +
                           ms_text(loadAfter) + " on this machine (CPU time to decode every model)";
        // Most bytes saved first.
        std::vector<const ExportGeometry*> order;
        for (const ExportGeometry& g : geometry)
            if (g.quantized || g.compressed) order.push_back(&g);
        std::stable_sort(order.begin(), order.end(), [](const ExportGeometry* a, const ExportGeometry* b) {
            return a->bytesBefore - a->bytesAfter > b->bytesBefore - b->bytesAfter;
        });
        for (const ExportGeometry* g : order) {
            const int pct = g->bytesBefore ? int(std::lround(100.0 * (double(g->bytesAfter) - double(g->bytesBefore)) /
                                                             double(g->bytesBefore)))
                                           : 0;
            line += "\n  " + g->file + ": " + size_text(g->bytesBefore) + " -> " + size_text(g->bytesAfter) + " (" +
                    std::to_string(pct) + "%), load " + ms_text(g->loadMsBefore) + " -> " + ms_text(g->loadMsAfter) +
                    " on this machine";
        }
        out.push_back(line);
    }
    if (packBytes > 0) {
        const double ratio = packFileBytes ? double(packBytes) / double(packFileBytes) : 1.0;
        std::string line = "Game pack: " + size_text(packBytes) + " for " + size_text(packFileBytes) + " of files (" +
                           std::to_string(int(std::lround(ratio * 100.0))) + "%)";
        for (const ExportPackCodec& c : packCodecs)
            line += "\n  " + c.codec + "  " + std::to_string(c.files) + " files, " + size_text(c.bytes) +
                    (c.codec == "store" ? std::string() : " -> " + size_text(c.storedBytes));
        out.push_back(line);
        if (packOrder == "firstUse")
            out.push_back("Pack order: first use in play sessions for " + std::to_string(packOrderedFiles) + " of " +
                          std::to_string(packed.size()) + " files (the rest by path)");
        else
            out.push_back(
                "Pack order: by path (no play session recorded the order of first use yet, or export.pack.useLoadOrder "
                "is false: play the game once in the editor or with `factoria run`, then export again)");
    }
    if (protect.active()) {
        std::string line = std::string("Protection: pack ") +
                           (protect.encrypted && protect.signedPack ? "encrypted and signed"
                            : protect.encrypted                     ? "encrypted"
                                                                    : "signed") +
                           (protect.signedPack ? " (key id " + protect.keyId + ")" : std::string());
        if (protect.measured) {
            line += "; reading all of it once takes " + std::to_string(protect.protectedReadMs) + " ms for " +
                    size_text(protect.readBytes);
            if (protect.plainMeasured) line += " (" + std::to_string(protect.plainReadMs) + " ms without protection)";
            line += " on this machine";
        }
        out.push_back(line);
        if (protect.directStorageSkipped)
            out.push_back(
                "Protection and DirectStorage: an encrypted or signed pack is read on the CPU (its blocks are checked "
                "before they are used), so the DirectStorage GPU path is not used for it; export.pack.directStorage "
                "only ships its DLLs");
    }
    if (!webFiles.empty()) {
        std::string line = "Web download (raw / about gzip):";
        for (const ExportSize& f : webFiles)
            line += "\n  " + f.name + "  " + size_text(f.bytes) + " / " + size_text(f.gzipBytes);
        line += "\n  total  " + size_text(webBytes) + " / " + size_text(webGzipBytes);
        out.push_back(line);
        std::string times = "Download of the total, compressed, at";
        for (const double mbit : kSpeeds)
            times += " " + std::to_string(static_cast<int>(mbit)) +
                     " Mbit/s: " + seconds_text(static_cast<double>(webGzipBytes) * 8.0 / (mbit * 1e6)) +
                     (mbit == kSpeeds[3] ? "" : ",");
        out.push_back(times + " (a host that does not gzip sends the raw total)");
    }
    if (playable.is_object() && playable.contains("networkTable"))
        for (std::string& line : playable_table_lines(
                 Json::object({{"checkedOn", playable.value("checkedOn", "")}, {"table", playable["networkTable"]}})))
            out.push_back(std::move(line));
    return out;
}

Json ExportReport::to_json() const {
    Json j = Json::object();
    j["outputDir"] = outputDir;
    if (!mode.empty()) j["mode"] = mode;
    if (!format.empty()) j["format"] = format;
    if (!headset.empty()) j["headset"] = headset;
    if (!artifact.empty()) j["artifact"] = artifact;
    if (!platform.empty()) j["platform"] = platform;
    if (playable.is_object() && !playable.empty()) j["playable"] = playable;
    j["notices"] = notices;
    if (!pack.empty()) {
        j["pack"] = pack;
        j["packed"] = packed;
    }
    if (packBytes > 0) {
        Json codecs = Json::array();
        for (const ExportPackCodec& c : packCodecs)
            codecs.push_back(Json::object(
                {{"codec", c.codec}, {"files", c.files}, {"bytes", c.bytes}, {"storedBytes", c.storedBytes}}));
        j["packStats"] = Json::object({{"bytes", packBytes},
                                       {"fileBytes", packFileBytes},
                                       {"codecs", std::move(codecs)},
                                       {"order", packOrder},
                                       {"orderedFiles", packOrderedFiles}});
    }
    if (protect.active()) {
        Json pj = Json::object({{"encrypted", protect.encrypted},
                                {"signed", protect.signedPack},
                                {"keyId", protect.keyId},
                                {"storageSecretInPlayer", protect.storageSecretInPlayer},
                                {"keysCreated", Json::array()}});
        for (const std::string& c : protect.keysCreated) pj["keysCreated"].push_back(c);
        if (protect.measured) {
            const auto mb = [](std::uint64_t bytes) { return std::round(double(bytes) / 1048576.0 * 10.0) / 10.0; };
            Json cost = Json::object({{"readMB", mb(protect.readBytes)},
                                      {"decryptedMB", mb(protect.decryptedBytes)},
                                      {"hashedMB", mb(protect.hashedBytes)},
                                      {"protectedReadMs", protect.protectedReadMs}});
            if (protect.plainMeasured) cost["plainReadMs"] = protect.plainReadMs;
            pj["loadCost"] = std::move(cost);
        }
        if (protect.directStorageSkipped)
            pj["directStorage"] =
                "an encrypted or signed pack is read on the CPU: DirectStorage's GPU path is not used";
        j["protect"] = std::move(pj);
    }
    if (!scriptMap.empty()) j["scriptMap"] = scriptMap;
    if (!materials.empty()) j["materials"] = materials;
    if (rayShaderFiles > 0)
        j["rayShaders"] =
            Json::object({{"files", rayShaderFiles}, {"bytes", rayShaderBytes}, {"because", rayShadersBecause}});
    if (!builtinFonts.empty()) j["builtinFonts"] = builtinFonts;
    if (!pluginsLeftOut.empty()) j["pluginsLeftOut"] = pluginsLeftOut;
    if (!server.is_null()) j["server"] = server;
    j["assetSourceStripped"] = assetSourceStripped;
    j["files"] = files;
    auto size_rows = [](const std::vector<ExportSize>& rows) {
        Json a = Json::array();
        for (const ExportSize& r : rows) {
            Json o = Json::object({{"name", r.name}, {"files", r.files}, {"bytes", r.bytes}});
            if (r.gzipBytes) o["gzipBytes"] = r.gzipBytes;
            a.push_back(o);
        }
        return a;
    };
    if (!largestFolders.empty()) j["largestFolders"] = size_rows(largestFolders);
    if (!geometry.empty()) {
        Json rows = Json::array();
        for (const ExportGeometry& g : geometry) {
            Json r = Json::object({{"file", g.file},
                                   {"bytesBefore", g.bytesBefore},
                                   {"bytesAfter", g.bytesAfter},
                                   {"quantized", g.quantized},
                                   {"compressed", g.compressed},
                                   {"loadMsBefore", g.loadMsBefore},
                                   {"loadMsAfter", g.loadMsAfter}});
            if (!g.notes.empty()) r["notes"] = g.notes;
            rows.push_back(std::move(r));
        }
        j["geometry"] = Json::object({{"steps", meshSteps}, {"files", std::move(rows)}});
    }
    if (!meshClusters.empty()) {
        Json rows = Json::array();
        for (const ExportClusters& c : meshClusters)
            rows.push_back(Json::object({{"file", c.file},
                                         {"bytes", c.bytes},
                                         {"triangles", c.triangles},
                                         {"clusters", c.clusters},
                                         {"levels", c.levels},
                                         {"coarsestTriangles", c.coarsestTriangles}}));
        j["meshClusters"] = std::move(rows);
    }
    if (!webFiles.empty()) {
        j["webFiles"] = size_rows(webFiles);
        j["webBytes"] = webBytes;
        j["webGzipBytes"] = webGzipBytes;
        Json t = Json::array();
        for (const double mbit : kSpeeds)
            t.push_back(Json::object(
                {{"mbitPerSecond", mbit}, {"seconds", static_cast<double>(webGzipBytes) * 8.0 / (mbit * 1e6)}}));
        j["webDownloadSeconds"] = t;
    }
    j["secretScan"] = secretScan.to_json();
    j["nextSteps"] = nextSteps;
    j["warnings"] = warnings;
    return j;
}

Json ExportPlan::to_json() const {
    Json j = Json::object();
    j["platform"] = platform;
    j["outputDir"] = outputDir;
    if (live) j["live"] = true;
    if (!appId.empty()) j["appId"] = appId;
    if (!mode.empty()) j["mode"] = mode;
    if (!format.empty()) j["format"] = format;
    if (!headset.empty()) j["headset"] = headset;
    if (!artifact.empty()) j["artifact"] = artifact;
    if (!toolchain.jdk.empty() || !toolchain.sdk.empty())
        j["toolchain"] = Json::object({{"jdk", toolchain.jdk},
                                       {"jdkFrom", toolchain.jdkFrom},
                                       {"jdkMajor", toolchain.jdkMajor},
                                       {"sdk", toolchain.sdk},
                                       {"sdkFrom", toolchain.sdkFrom}});
    if (!player.empty()) j["player"] = player;
    j["warnings"] = warnings;
    return j;
}

// The folder collect_game_files must not walk into for an export whose output parent is `outParent`: the output folder
// when it sits in the project itself, else its parent (as export_project does).
static stdfs::path scan_output_exclusion(const Project& p, const stdfs::path& outParent, const stdfs::path& outRoot) {
    return outParent == p.dir ? outRoot : outParent;
}

// The scan of what `p` ships, leaving `outDirAbs` out; the folders of earlier exports it skipped are in the result.
static SecretScanResult run_secret_scan(const Project& p, const stdfs::path& outDirAbs) {
    std::vector<std::string> earlier;
    const std::vector<std::string> files = files_for_secret_scan(p, outDirAbs, &earlier);
    SecretScanResult found = scan_for_secrets(p.dir, files, p.settings.secretScanAllow);
    found.earlierExports = std::move(earlier);
    return found;
}

Result<SecretScanResult> scan_project_for_secrets(const std::string& projectDir, const std::string& outDir) {
    ExportOptions o;
    o.projectDir = projectDir;
    std::vector<std::string> ignored;
    auto project = load_and_validate(o, "linux", ignored);
    if (!project.ok()) return project.error();
    const Project& p = project.value();
    std::error_code ec;
    // The same folder an export writes to: the default is build/export; an output folder that is the project itself leaves
    // only the folders with the export marker out (the one export would write is not known before a platform is chosen).
    const stdfs::path outParent = outDir.empty() ? p.dir / "build" / "export" : stdfs::path(outDir);
    const stdfs::path outAbs = stdfs::weakly_canonical(stdfs::absolute(outParent, ec), ec);
    return run_secret_scan(p, outAbs == p.dir ? stdfs::path() : outAbs);
}

static ExportPlan export_plan_of(const ExportOptions& requested, const Plan& plan) {
    const ExportOptions options = effective_options(requested);
    ExportPlan out;
    out.live = options.live;
    out.platform = plan.playable ? "playable" : plan.platform;
    out.outputDir = generic(plan.outRoot);
    if (options.live) out.appId = plan.project.id;  // live is android and ios only
    if (plan.platform == "android" || plan.platform == "ios" || plan.platform == "visionos")
        out.mode = plan.mobile.prebuilt ? "prebuilt" : "source";
    else if (plan.platform == "web") {
        out.mode = plan.web.from;
        out.player = generic(plan.web.js);
        const bool oneFile =
            options.singleFile && !plan.playableTarget.zip;  // a playable zip is the artifact of google, tiktok
        out.format = oneFile ? "html" : "zip";
        out.artifact = generic(oneFile ? plan.webPage : plan.webZip);
    } else
        out.player = generic(plan.player);
    if (plan.appimage.enabled) {
        out.format = "appimage";
        out.artifact = generic(plan.appimage.artifact);
    }
    if (plan.msix.enabled) {
        out.format = "msix";
        out.artifact = generic(plan.msix.artifact);
    }
    if (plan.platform == "android") {
        out.format = plan.android.format;
        out.headset = plan.android.headset;
        out.artifact = generic(plan.android.artifact);
        if (plan.android.format != "gradle") out.toolchain = plan.android.toolchain;
        out.toolchain.problems.clear();
        out.toolchain.warnings.clear();  // the plan's warnings carry them
    }
    out.warnings = plan.warnings;
    return out;
}

Result<ExportPlan> plan_export(const ExportOptions& options) {
    auto planned = make_plan(options);
    if (!planned.ok()) return planned.error();
    return export_plan_of(options, planned.value());
}

Result<ExportPlan> plan_export_with_scan(const ExportOptions& options, SecretScanResult& scan) {
    // A dry run answers whether the export can run: the data tables count as in a real one (a plan of the editor does not).
    auto planned = make_plan(options, false, true);
    if (!planned.ok()) return planned.error();
    const Plan& plan = planned.value();
    scan = run_secret_scan(plan.project, scan_output_exclusion(plan.project, plan.outParent, plan.outRoot));
    forget_stripped_secret_findings(scan, options, plan.project);
    return export_plan_of(options, plan);
}

Result<ExportReport> export_project(const ExportOptions& requested) {
    const fs::UnflushedWrites remade;  // the output and its caches are made again by the next export
    const ExportOptions options = effective_options(requested);
    auto planned = make_plan(requested, true);  // every check first: a failed one leaves the previous export in place
    if (!planned.ok()) return planned.error();
    const Plan& plan = planned.value();
    Project p = plan.project;  // the asset steps fill p.staged
    const std::string& platform = plan.platform;
    const stdfs::path& outRoot = plan.outRoot;
    ExportReport report;
    report.warnings = plan.warnings;
    if (plan.playable) report.platform = "playable";
    report.pluginsLeftOut = p.pluginsLeftOut;

    // Nothing private in the pack: before anything is baked or written, so that a release export that finds a secret leaves
    // the previous export and the project as they were. Source art is a warning in both kinds of export; a secret is an
    // error in a release export and a warning in a development one.
    {
        SecretScanResult found = run_secret_scan(p, scan_output_exclusion(p, plan.outParent, outRoot));
        forget_stripped_secret_findings(found, options, p);
        report.secretScan = found;
        if (options.release && found.secrets() > 0) return secret_scan_release_failure(found);
        for (std::string& w : secret_scan_warnings(found)) report.warnings.push_back(std::move(w));
    }

    // A bake writes the source its file carries; one that cannot is a warning of this export, not a list that grows.
    assets_detail::EmbedWarningScope embedScope;
    // Image documents are the source of their PNGs: bake the ones not baked (or stale) so that the game ships the picture.
    // Before anything is written to the output, so that a document that does not load leaves the previous export in place.
    if (auto baked = bake_image_documents_if_needed(generic(p.dir)); !baked.ok()) return baked.error();
    // The same for audio documents: the shipped sound is what their chain renders.
    if (auto baked = bake_audio_documents_if_needed(generic(p.dir)); !baked.ok()) return baked.error();
    // And model documents: the shipped model is what their tree builds.
    if (auto baked = bake_model_documents_if_needed(generic(p.dir)); !baked.ok()) return baked.error();
    // And voxel documents: the shipped model is what their cells mesh to.
    if (auto baked = bake_voxel_documents_if_needed(generic(p.dir)); !baked.ok()) return baked.error();
    // And level documents that were baked: the shipped columns are what their brushes build.
    if (auto baked = bake_level_documents_if_needed(generic(p.dir), &embedScope.warnings); !baked.ok())
        return baked.error();
    // And rig documents: the shipped skinned model is the model fitted with its skeleton.
    if (auto baked = bake_rig_documents_if_needed(generic(p.dir)); !baked.ok()) return baked.error();
    for (std::string& w : embedScope.warnings) report.warnings.push_back(std::move(w));
    embedScope.warnings.clear();

    std::error_code ec;
    stdfs::create_directories(os_path(plan.outParent), ec);
    if (ec) return err("export: cannot create output directory '" + generic(plan.outParent) + "': " + ec.message());
    // Always a fresh <slug>-<platform> folder; the plan checked that an export wrote it. On Windows a game running from it
    // holds its exe, its libraries and its pack open, and a delete would stop half-way: look first, and delete nothing
    // then. An Android export and an iOS development app keep their build's working folders (build_folders).
    const BuildFolders kept = build_folders(platform, options.live);
    const auto probed = [kept](const stdfs::path& rel, bool folder) {
        const std::string r = fs::path_to_utf8(rel);
        return folder ? !build_working_dir(kept, r) : held_while_running(r);
    };
    bool markLost = false;
    const stdfs::path busy = fs::find_file_in_use(outRoot, probed, 100000, &markLost);
    if (!busy.empty() && markLost)
        return err("export: Windows did not take back the deletion mark that looked whether '" +
                       fs::path_to_utf8(busy) + "' is open in another program: that file may be deleted now",
                   "The rest of the previous export in " + fs::path_to_utf8(outRoot) +
                       " is as it was. Export again: the next export writes all of it.");
    if (!busy.empty())
        return err("export: '" + fs::path_to_utf8(busy) + "' is open in another program (the game running from " +
                       fs::path_to_utf8(outRoot) + "?): close it and export again",
                   "Windows does not let a program delete or replace a file that is open, and the export replaces that "
                   "folder. "
                   "Nothing was deleted: the previous export is as it was.");
    // Cancel is looked at between the steps: up to here the previous export is untouched.
    if (is_cancelled(options.cancel)) return err("export: cancelled: nothing was replaced");
    remove_output(outRoot, kept, ec);
    if (ec) {
        const bool held = fs::is_sharing_violation(ec) && ec != std::errc::permission_denied;
        return err(
            "export: cannot delete the previous export " + fs::path_to_utf8(outRoot) + ": " + ec.message(),
            held
                ? "A file in it is open in another program: close it and export again. Part of the previous export may "
                  "be gone already; the next export writes all of it."
                : "Check that the folder can be written (permissions, a read-only drive or folder), or delete it "
                  "yourself, "
                  "then export again.");
    }
    stdfs::create_directories(os_path(outRoot), ec);
    if (ec) return err("export: cannot create '" + generic(outRoot) + "': " + ec.message());
    if (auto r = write_text(outRoot / kExportMarkerFile, marker_text(p, platform)); !r.ok()) return r.error();

    std::vector<std::string> files = collect_game_files(p, scan_output_exclusion(p, plan.outParent, outRoot));
    // The release keystore never ships: a keystore kept inside the project folder would end up in the app.
    if (const std::string keystore = p.settings.android.signing.keystore;
        !keystore.empty() && !stdfs::path(keystore).is_absolute()) {
        const std::string rel = generic(stdfs::path(keystore).lexically_normal());
        const auto it = std::find(files.begin(), files.end(), rel);
        if (it != files.end()) {
            files.erase(it);
            if (platform == "android")
                report.warnings.push_back(
                    "The keystore '" + rel +
                    "' is inside the project folder. It is left out of the app, but keep it out of "
                    "your repository too (add it to .gitignore, or move it outside the project and use an absolute "
                    "path in "
                    "export.android.signing.keystore): anyone who gets it can sign apps as you");
        }
    }

    const std::vector<std::string> projectFiles = files;  // before the asset steps swap files for their converted forms
    const SetupContext thisMachine;
    if (auto assetsReady = prepare_game_assets(p, platform, files, report, options.setup ? *options.setup : thisMachine,
                                               options.vulkan, options.live, options.server);
        !assetsReady.ok()) {
        remove_output(outRoot, kept, ec);
        return assetsReady.error();
    }
    if (is_cancelled(options.cancel)) {
        remove_output(outRoot, kept, ec);
        return err("export: cancelled: the half-written export was deleted");
    }

    // The storage secret goes into the player slot of a protected release export, so the factoria.json that ships has none.
    if (storage_secret_leaves_pack(options, p)) {
        if (auto stripped = stage_storage_secret_strip(p, platform); !stripped.ok()) {
            remove_output(outRoot, kept, ec);
            return stripped.error();
        }
    }

    // export.steam as the export resolved it goes into the pack's factoria.json (after the strip above: it adds to that copy).
    if (auto steam = stage_steam_settings(p, platform); !steam.ok()) {
        remove_output(outRoot, kept, ec);
        return steam.error();
    }
    if (auto prediction = stage_network_prediction(p, files, platform); !prediction.ok()) {
        remove_output(outRoot, kept, ec);
        return prediction.error();
    }

    report_packed_sizes(p, files, report);
    report_tool_only_calls(p, projectFiles, report);
    Result<void> r;
    bool keepOutput = false;  // a failed Gradle build leaves its project in place, so that it can be opened and fixed
    if (platform == "android" || platform == "ios" || platform == "visionos") {
        // export.protect: an Android export packs the game into a protected game.pak and puts the keys in the player
        // here; an iOS or visionOS export does the same inside its own function (its keys reach the app through its build).
        ExportProtection androidProtection;
        if (platform == "android") {
            auto prepared = prepare_protection(options, p, report);
            if (!prepared.ok()) {
                remove_output(outRoot, kept, ec);
                return prepared.error();
            }
            androidProtection = std::move(prepared.value());
        }
        report.mode = plan.mobile.prebuilt ? "prebuilt" : "source";
        // The models over the skin budgets of this phone, as project.validate lists them.
        std::vector<ValidationIssue> heavy;
        const std::string root = fs::path_to_utf8(p.dir);
        // A headset on visionOS is held to the phones' budgets: factoria.json has none of its own.
        const std::string budgetPlatform = platform == "visionos" ? std::string("ios") : platform;
        assets_detail::check_skin_budgets(root, assets_detail::project_skin_budgets(root, {budgetPlatform}),
                                          projectFiles, heavy);
        for (const ValidationIssue& issue : heavy) report.warnings.push_back(issue.to_string());
        if (platform == "android")
            r = export_android(p, plan.mobile, plan.android, outRoot, files, androidProtection, report);
        else if (platform == "ios")
            r = export_ios(options, p, plan.mobile, outRoot, files, plan.icon, report);
        else
            r = export_visionos(options, p, plan.mobile, outRoot, files, plan.icon, report);
    } else if (platform == "web") {
        r = export_web(options, p, plan.web, outRoot, files, report, plan.playable);
    } else {
        r = export_desktop(options, p, platform, plan.player, plan.vulkanPlayer, outRoot, files, plan.icon, report);
    }
    if (r.ok() && is_cancelled(options.cancel)) r = err("export: cancelled: the half-written export was deleted");
    if (r.ok()) r = write_notices(p, platform, outRoot, report);  // before the build: the APK carries the notices
    if (r.ok()) r = write_ai_disclosure(p, projectFiles, outRoot, report);
    if (r.ok() && platform == "web" && !options.singleFile)
        r = zip_web(outRoot, plan.webZip, report);  // after the notices: they ship in the zip
    if (r.ok() && plan.playable && plan.playableTarget.zip)
        r = zip_playable(outRoot, plan.webZip,
                         report);  // the page and config.json only: the licenses are inside the page
    if (r.ok() && plan.playable) r = finish_playable(options, plan.playableTarget, p, outRoot, report);
    if (r.ok() &&
        plan.appimage
            .enabled) {  // the folder is complete by now: a failed appimagetool leaves it, like a failed Gradle build leaves its project
        r = build_appimage(options, p, plan.appimage, outRoot, report);
        keepOutput = !r.ok();
    }
    if (r.ok() && plan.msix.enabled) {  // the folder is complete: a failed package leaves it
        r = build_msix(options, p, plan.msix, outRoot, plan.icon, report);
        keepOutput = !r.ok();
    }
    if (r.ok() && platform == "android")
        r = build_android(options, p, plan.mobile, plan.android, outRoot, report, keepOutput);
    if (!r.ok()) {
        if (!keepOutput) remove_output(outRoot, kept, ec);
        return r.error();
    }
    if (options.live)
        report.nextSteps.insert(
            report.nextSteps.begin(),
            "This is the development app, with the live link (docs/LIVE_EDITS.md): `devices.deploy` "
            "installs it and gives it the pairing of project.live. Never publish it.");
    // A server is a bare program: only keys written into it (a protected release) break the signature it came with.
    if (platform == "macos" && options.server && report.protect.active()) {
        const std::string exe =
            desktop_exe_name(slugify(p.name, '-').empty() ? "game" : slugify(p.name, '-'), platform);
        if (std::string why = sign_app_ad_hoc(outRoot / exe); !why.empty())
            report.warnings.push_back("The server's program is not signed (" + why +
                                      "), and Apple silicon kills a program whose signature does not match. On the "
                                      "Mac: codesign --force --sign - " +
                                      exe);
    }
    if (platform == "macos" &&
        !options.server) {  // last: the signature seals every file of the bundle, the notices too
        const std::string app = fs_safe_name(p.name) + ".app";
        if (std::string why = sign_app_ad_hoc(outRoot / app); !why.empty()) {
            report.warnings.push_back(
                "The app bundle is not signed as a whole (" + why +
                "), so macOS will call it "
                "damaged once it is downloaded. On a Mac: codesign --force --sign - '" +
                app + "', or sign it with your Developer ID (next steps)" +
                (report.protect.active()
                     ? ". This matters more than usual here: the game's keys are written into the "
                       "player, which breaks the ad-hoc signature it came with (the hashes of its "
                       "pages), and on Apple silicon macOS kills a program whose signature does not "
                       "match, so the app does not start until it is signed on a Mac"
                     : std::string()));
        }
    }
    // Warnings the embedded-source readers collected after the first copy (the copy of the files, the packing).
    for (std::string& w : embedScope.warnings) report.warnings.push_back(std::move(w));
    embedScope.warnings.clear();
    report.outputDir = generic(outRoot);
    report.files = list_files(outRoot, kept);
    if (plan.playable)
        if (auto strict = playable_strict_error(options, report))
            return *strict;  // the files stay: the message says so
    return report;
}

void register_export_commands(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = "project.export";
    info.category = "project";
    info.readOnly = false;
    info.summary =
        "Package the game for a platform: a desktop bundle, an Android APK/AAB, an iOS project, or a web page (HTML5).";
    info.description =
        "Validates the project and writes a fresh <out>/<game-slug>-<platform>/ folder, replaced on every call but "
        "only "
        "when it is empty or an earlier export wrote it; any other existing folder of that name is an error that says "
        "how "
        "to proceed, never deleted. The project itself is not modified, except that a layered image document "
        "(*.image.json) whose PNG is missing or stale is baked first. linux/windows/macos: the game plus the "
        "factoria_player runtime next to the running factoria "
        "binary, so exporting for another OS than this machine's fails with a hint. android: a Gradle project that is "
        "then BUILT with its own wrapper (needs a JDK 17+ and the Android SDK, found automatically; the first build "
        "takes minutes): `format` \"apk\" (default) or \"aab\" leaves <slug>[-debug].apk/.aab, "
        "reported as `artifact`; \"gradle\" only writes the project. ios: the game plus an Xcode/CMake project. web: a "
        "folder with index.html, the player and game.pak, and a zip. `release` builds the release variant (android: "
        "signed with export.android.signing), `dryRun` "
        "true checks everything and writes nothing. Examples: "
        "{\"platform\":\"windows\",\"release\":true}, "
        "{\"platform\":\"android\",\"format\":\"aab\",\"release\":true}." FA_COMMAND_DETAILS
        "`singleFile` true (web) writes one html page; `platform` \"playable\" writes a playable ad for an ad network "
        "(`network`, `storeUrl`, `endCard`...: docs_read {\"name\":\"exporting\"}, \"Playable ads\"); the first "
        "Android build needs network. "
        "Every export leaves a .factoria-export file at the top of its folder, which is how a later call knows it may "
        "replace it; the image documents are described in docs/IMAGES.md. Checked first: factoria.json, the name, "
        "mainScene, the reverse-DNS id, the icon and the export settings. "
        "android: the first build downloads Gradle and the Android Gradle plugin; \"aab\" is the Google Play bundle, "
        "and \"gradle\" only writes the project and builds nothing. `release` builds the release variant "
        "(signed with export.android.signing; without a keystore it is an error unless `allowDebugKey` is "
        "true); on linux, windows and macos it packs the whole game into one archive, game.pak, next to the "
        "executable (no game/ folder; the pack is marked release, so the player runs only it and ignores a game/ "
        "folder, a project argument and --scene; no loose scripts: they become bytecode unless export.scriptBytecode "
        "is "
        "false; each file compressed with its type's codec, export.pack.codecs overrides it per extension; "
        "the files in the order play sessions first read them unless export.pack.useLoadOrder is false) and "
        "reports it as `pack` with the packed paths in `packed` and `packStats` {bytes, fileBytes, codecs: "
        "[{codec, files, bytes, storedBytes}], order: \"firstUse\"|\"path\", orderedFiles}. A release export of a "
        "desktop game, a web page, an android app or an ios app also SIGNS the pack, and encrypts it when "
        "factoria.json "
        "export.protect.encrypt is true "
        "(export.protect.sign false turns the signature off): the pack's key and the public key of its signature go "
        "into the exported player, which refuses a pack that was changed or is signed by anyone else; the keys are "
        "the project's (project.keys; made in the key store the first time, or FACTORIA_PACK_KEY / "
        "FACTORIA_PACK_SIGNING_SEED from the environment) and `protect` {encrypted, signed, keyId, keysCreated, "
        "loadCost, directStorage, storageSecretInPlayer} reports it; when the project has a storage secret "
        "(storage.encryptionSecret, 128 bytes at most) a protected release export also writes it into the player "
        "slot and leaves it out of the pack's factoria.json, which is then rewritten (key order and spacing differ "
        "from the project's file; storageSecretInPlayer true). A development export (no "
        "`release`) never encrypts or signs. "
        "An android release export protects the game as a desktop one does: game.pak goes (uncompressed) into "
        "the APK's assets in place of loose game files and the keys go into libfactoria_player.so of every ABI "
        "before Gradle signs the APK (a source build does it with a Gradle task that runs project.protect_player). "
        "An ios release export puts game.pak in the app instead of the game/ folder: the keys go to the build of the "
        "app as player_slot.bin, which a build phase writes into the linked player before Xcode signs it. "
        "Code-sign the player AFTER the export (it carries the keys). Those scripts have no line tables "
        "unless export.scriptDebugInfo is true, so the export (desktop release and web) also writes "
        "<out>/<slug>-<platform>.scriptmap.json NEXT TO the export folder (never inside the pack or the zip), reported "
        "as `scriptMap`: keep it, never ship it, and give it to `script.symbolicate` with a stack trace from a "
        "player's log "
        "(on the web, the browser's developer console). ios: the game "
        "plus an Xcode/CMake project and build_ios.sh. Android and iOS have a mode, reported as `mode`: "
        "\"prebuilt\" (the engine is the ready-made player in the mobile/ folder next to the factoria binary "
        "of the FactorIA download: no engine source, and for Android no NDK or CMake) or \"source\" (the "
        "engine is compiled from a source checkout, chosen by $FACTORIA_ENGINE_DIR or when factoria runs "
        "from a development build); with no players and no checkout the error says what to do. A failed "
        "Gradle build is an error that quotes what went wrong and where the log is "
        "(<out>/<slug>-android/build.log, <slug>-android-<headset>/build.log for a headset); the Gradle project stays "
        "on disk. linux with `format` "
        "\"appimage\" also builds the whole game as one <out>/<slug>-linux/<slug>-x86_64.AppImage (reported "
        "as `artifact`; needs Linux x86_64 or WSL and the tools of `setup.install` component appimage; the "
        "folder export stays). web: <slug>-web/ holds index.html (the loading page), factoria_player.js and "
        "factoria_player.wasm (the Emscripten player, found with `player`, else next to the factoria binary "
        "in web/, else installed by `setup.install` component players with platforms [\"web\"], else a web "
        "build of the engine source) and game.pak (the whole game, scripts as bytecode, always, whatever "
        "`release` says; with export.web allowedHosts or frameAncestors set the folder and the zip also hold "
        "_headers and vercel.json, the frame-ancestors header for Netlify, Cloudflare Pages and Vercel, but not with "
        "singleFile), and "
        "<out>/<slug>-web.zip next to the folder holds the same with index.html at its "
        "root: upload it to itch.io as an HTML5 game (`artifact`, format \"zip\"; `mode` says where the "
        "player came from: explicit, package, installed or build). windows with `format` \"msix\" (or "
        "export.windows.format) also writes <out>/<slug>-windows.msix next to the folder, the package of the "
        "Microsoft Store, from any computer (reported as `artifact`, format \"msix\"; identity in "
        "export.windows.msix; sign it with `sign.windows`, upload it with `publish.microsoft`). A browser "
        "needs the folder served over http, not opened as a file (nextSteps has the command; "
        "`project.serve_web` serves it for you, also to a phone), unless you pass singleFile: true, which "
        "writes <slug>-web/<slug>.html as ONE page with everything inlined that opens from a double click "
        "(`artifact`, format \"html\"; no zip; size limit singleFileMaxMb, default 64). macOS: sign and "
        "notarize the exported app with `sign.macos`. Every export also writes FACTORIA_NOTICES.txt, the "
        "licenses of the engine code inside the game, where it ships with it (`notices`). The built-in fonts "
        "that are files (builtin:serif, builtin:hand, builtin:blackletter, builtin:display) are copied to "
        "builtin-fonts/ only when a scene, prefab, script, data file or factoria.json names them in full, "
        "with their licenses in the notices (`builtinFonts` in the result). Returns {outputDir, mode "
        "(android/ios/web), format and artifact (android, web), pack (web too), notices, files[], "
        "nextSteps[], warnings[], secretScan{findings[]}}; before writing anything every export scans what it ships "
        "for secrets "
        "(keys, tokens, keystores, .env files: an ERROR with `release`, a warning otherwise) and for source art (.psd, "
        ".blend, "
        ".flp ...: a warning); each finding names the file, line and rule and gives the export.exclude line or the "
        "export.secretScan.allow entry that fixes it (docs/exporting/EXPORTING_CONTENTS.md, \"Nothing private in the "
        "pack\"). "
        "nextSteps lists what to do next (e.g. the adb install command). dryRun: "
        "true runs every check and writes nothing (no Gradle either): it returns {platform, outputDir (the "
        "folder an export would replace), mode, format, artifact (the file a build would write) and "
        "toolchain (android: the JDK and SDK found and where from), player (desktop), warnings[]} or the "
        "error the export would give (e.g. no JDK installed). Details: docs_read {\"name\":\"exporting\"}.";
    info.inputSchema = Json::parse(R"({
      "type":"object",
      "properties":{
        "platform":{"type":"string","description":"linux, windows, macos, android, ios, visionos, web or playable (aliases win, mac, osx, html5, xros, visionpro, playable-ad, ad also work). visionos (Apple Vision Pro): the game plus build_visionos.sh, an Xcode project compiled from a FactorIA source checkout (there are no prebuilt players): an immersive space for a game with xr.start, a window otherwise; export.visionos.immersion, and export.ios for signing and the icon (docs/EXPORTING.md, Apple Vision Pro). playable: a playable ad for an ad network: ONE html page (a zip with index.html for network google or tiktok) with the game inside and the ad wrapper around it (MRAID start and pause, the network's Install call, end card, Install button, hint hand; docs/exporting/EXPORTING_PLAYABLE.md); built like web with singleFile (a threaded player is refused, the size limit is singleFileMaxMb). Its options: network, storeUrl, iosUrl, androidUrl, endCard, maxSeconds, hintHand, hintPosition, installButton. web: a folder with index.html, the web player and game.pak, plus <slug>-web.zip next to it for itch.io. Default: the machine running factoria."},
        "out":{"type":"string","x-fa-path":"write","description":"Parent folder of the export, relative to the project folder and inside it (an absolute path only from the command line). Default: build/export."},
        "headset":{"type":"string","enum":["none","quest","pico","androidxr"],"description":"Android: the headset the app is made for (export.android.headset when absent; none = phones and tablets): its manifest, processors, SDK levels and shop checks (docs/EXPORTING.md, Android headsets). Other platforms ignore it."},
        "format":{"type":"string","enum":["apk","aab","gradle","appimage","msix","folder"],"description":"Windows: msix also writes <slug>-windows.msix next to the export folder, the Microsoft Store package (any host; identity in export.windows.msix); folder (the default unless export.windows.format says otherwise) writes only the folder. Android: apk (an installable app, the default unless export.android.format says otherwise), aab (the Google Play bundle) or gradle (only the Gradle project, nothing is built and no JDK or SDK is needed); apk and aab run Gradle and need a JDK 17+ and the Android SDK. Linux: appimage also builds <slug>-x86_64.AppImage, the whole game as one file (needs Linux x86_64 or WSL, and `setup.install` component appimage once). Other platforms ignore it."},
        "release":{"type":"boolean","description":"Android: build the release APK/AAB (signed with export.android.signing and the keystore passwords from FACTORIA_ANDROID_KEYSTORE_PASSWORD / FACTORIA_ANDROID_KEY_PASSWORD or ~/.factoria/export.json; without a keystore it is an error, see allowDebugKey). Desktop (linux, windows, macos): the game ships as ONE archive, game.pak, instead of the game/ folder, with the scripts compiled to bytecode unless export.scriptBytecode is false in factoria.json. iOS: only changes the build commands of the iOS script.","default":false},
        "server":{"type":"boolean","description":"linux, windows and macos only: export a dedicated server into <out>/<slug>-<platform>-server/, a plain folder whose player starts with no window, graphics or sound and hosts the game at once (factoria.json \"net\": {\"server\": {...}}; its command line takes --port, --address, --max-peers and --scene). A console program on Windows. Pictures and sounds become stand-ins of the same size and length, except the pictures a Terrain reads; the report's `server` {standIns, leftOut, keptForSimulation, savedBytes} lists them. Export the client separately, without it.","default":false},
        "live":{"type":"boolean","description":"android and ios only, never with release: export the development app, the player with the live link to this computer (project.live), so changed scripts, scenes and assets arrive in the running game (docs/LIVE_EDITS.md). Same app id as the normal debug export; Android draws with OpenGL and gets the INTERNET permission, iOS gets NSLocalNetworkUsageDescription. devices.deploy does the export, installs it and pairs it in one call.","default":false},
        "allowDebugKey":{"type":"boolean","description":"Android release build without a keystore (no export.android.signing in factoria.json): sign with the debug key instead of failing. Fine for trying the build on your own device; Google Play rejects such an app, so never upload it. Create a real keystore for the store (keytool -genkeypair, or the editor's Platform settings > Android).","default":false},
        "player":{"type":"string","x-fa-path":"read","description":"The player to bundle, an absolute path or one relative to the project folder; the CLI flag is --player. Desktop (linux, windows, macos): the factoria_player binary, e.g. one built for another OS. Web: the folder with factoria_player.js and factoria_player.wasm, or factoria_player.js. Default: the player next to this factoria for its own platform, or the one `factoria setup players` downloaded for another."},
        "singleFile":{"type":"boolean","description":"Web only: write ONE html file, <slug>-web/<slug>.html, with the player's JavaScript, the wasm (deflated), the icon and the game inlined (as base64), that runs offline from a double click (file://) in a browser with no server. No zip, no loose files besides FACTORIA_NOTICES.txt. Refused with an error that says how to fix it when the page would be over singleFileMaxMb, or when the web player needs a server (a threaded build with shared memory needs cross-origin isolation headers, which a file cannot have). The CLI flag is --single-file.","default":false},
        "network":{"type":"string","description":"Platform playable only: the ad network the page is made for, an id of the network table (google, meta, applovin, unity_ads, ironsource, mintegral, vungle, tiktok, moloco; upper case is accepted). It picks the Install call (ExitApi.exit(), FbPlayableAd.onCTAClick(), window.openAppStore(), parent.postMessage('download','*'), mraid.open), the meta tags and the package: a zip with index.html for google and tiktok (tiktok also gets config.json), one html file for the rest. Empty (default) = one page that finds out which network it runs in (ExitApi, FbPlayableAd, openAppStore, then mraid) and else opens storeUrl in a new tab. An unknown id is refused with the valid ones. Any other platform refuses it."},
        "storeUrl":{"type":"string","description":"Platform playable only: where Install goes, the game's store page (https://, http://, market: or itms-apps:// links; at most 2048 characters). iosUrl and androidUrl win on those devices; this one is the fallback. Without any of the three, Install has nothing to open on the networks that use mraid.open or window.open (the export warns)."},
        "iosUrl":{"type":"string","description":"Platform playable only: the App Store link Install opens on an iPhone or iPad (same rules as storeUrl). The page picks by the device's user agent."},
        "androidUrl":{"type":"string","description":"Platform playable only: the Google Play link Install opens on an Android device (same rules as storeUrl). The page picks by the device's user agent."},
        "endCard":{"type":"object","description":"Platform playable only: the card shown when the game calls playable.end(result) or after maxSeconds, with the game's icon, a title, a line of text and the Install button (it opens the store like the small button does).","properties":{"title":{"type":"string","description":"The headline; default: the game's name (at most 80 characters)."},"text":{"type":"string","description":"One line under the title (at most 300 characters); default: none."},"buttonText":{"type":"string","description":"The Install button's text (at most 40 characters); default \"Install\"."},"icon":{"type":"boolean","description":"Show the game's icon (factoria.json icon, as a 128 px PNG inside the page); default true. Without an icon in the project the card has none."}},"additionalProperties":false},
        "maxSeconds":{"type":"integer","minimum":0,"maximum":600,"description":"Platform playable only: show the end card this many seconds after the first touch, when the game has not ended by itself. 0 (default) = only when the game calls playable.end(). The count starts at the first touch, never before; a network that forbids a timer (ironsource) ignores it."},
        "hintHand":{"type":"boolean","description":"Platform playable only: an animated pointing hand over the game until the first touch. Default true.","default":true},
        "hintPosition":{"type":"object","description":"Platform playable only: where the hint hand points, as fractions of the page. Default {\"x\":0.5,\"y\":0.65} (the middle, a little low).","properties":{"x":{"type":"number","minimum":0,"maximum":1,"description":"Fraction of the page's width, 0 = left edge."},"y":{"type":"number","minimum":0,"maximum":1,"description":"Fraction of the page's height, 0 = top edge."}},"additionalProperties":false},
        "strict":{"type":"boolean","description":"Platform playable only, with `network`: when a check of that network finds an error (size over its limit, an outside address, a missing install call, a forbidden API, a missing orientation; a size over the limit of a network that measures a zip, on a one-html export, is only a warning), the export returns an error AFTER it wrote the files (they stay on disk and the message holds the findings and the table). Default false: the findings are warnings in the report's playable.checks and the table of networks is in the size report. Without `network` it has no effect (every network is checked and none is blamed).","default":false},
        "installButton":{"type":"boolean","description":"Platform playable only: a small Install button, always visible after the first touch (the first touch itself never opens the store). Default true.","default":true},
        "singleFileMaxMb":{"type":"number","minimum":1,"maximum":256,"description":"With singleFile: the biggest page to write, in megabytes (1 MB = 1048576 bytes; a fraction such as 1.5 is accepted, rounded to the nearest byte), from 1 to 256 (below 1 is refused); the size is worked out from the files BEFORE the page is built, so a game over it fails fast. Default 64. Browsers get slow with pages over about 100 MB, a page of 256 MB is about the biggest string a browser's JavaScript can hold, and base64 makes every byte a third bigger (the wasm is deflated first, so it is usually smaller than its file). The check of a plan only estimates the wasm; the export counts it exactly. The CLI flag is --single-file-max-mb."},
        "allowMissingPlugins":{"type":"boolean","description":"Leave out a native plugin whose build for the target platform is missing (plugins/<name>/<platform>/, see docs_read EXTENDING.md) instead of stopping the export. Works for optional and non-optional plugins: a warning names each one and the result lists them in pluginsLeftOut[]. The exported game runs without the plugin (scripts that call it fail unless it is \"optional\" in factoria.json and they check for it). A plugin is built only for the computer you build it on (platform.add_backend and CMake): get the other platforms' builds from CI or another machine. The CLI flag is --allow-missing-plugins.","default":false},
        "allowPlayerMismatch":{"type":"boolean","description":"Bundle the player (the desktop factoria_player, the web factoria_player.wasm, the prebuilt Android and iOS libraries) even when it was built from another commit than this factoria (its build fingerprint differs or is missing). By default that export stops with an error, because an old player may lack what the game uses (components, script API) or fail to start; the CLI flag is --allow-player-mismatch. Rebuild both from one checkout instead when you can.","default":false},
        "dryRun":{"type":"boolean","description":"Only check whether the export can run (project, player or mobile mode, output folder, and the scan for secrets: with release a secret is the error a real export gives): returns the plan or the error, writes nothing.","default":false}
      }})");
    registry.add(info, [projectDir](const Json& args) {
        ExportOptions o;
        o.projectDir = projectDir;
        o.platform = tooling_detail::arg_string(args, "platform", false);
        if (!o.platform.empty() && normalize_export_platform(o.platform).empty()) {
            const std::vector<std::string> platforms = {"linux", "windows", "macos",    "android",
                                                        "ios",   "web",     "playable", "visionos"};
            throw CommandError("invalid_argument", "Unknown platform '" + o.platform + "'.",
                               did_you_mean(o.platform, platforms));
        }
        // Inside the project only, like fs.*, for a caller that may not write elsewhere (MCP, the built-in agent): the export
        // folder is deleted and rewritten on every call (when an export wrote it). The command-line user may name any folder.
        if (std::string out = tooling_detail::arg_string(args, "out", false); !out.empty()) {
            auto dir = resolve_write_path(projectDir, out);
            if (!dir) throw CommandError("invalid_argument", dir.error().message, dir.error().hint);
            o.outDir = dir->string();
        }
        o.headset = tooling_detail::arg_string(args, "headset", false);
        if (!o.headset.empty() &&
            std::find(android_headsets().begin(), android_headsets().end(), o.headset) == android_headsets().end())
            throw CommandError("invalid_argument", "Unknown headset '" + o.headset + "'.",
                               did_you_mean(o.headset, android_headsets()));
        o.format = tooling_detail::arg_string(args, "format", false);
        if (!o.format.empty() &&
            std::find(all_export_formats().begin(), all_export_formats().end(), o.format) == all_export_formats().end())
            throw CommandError("invalid_argument", "Unknown format '" + o.format + "'.",
                               did_you_mean(o.format, all_export_formats()));
        o.release = tooling_detail::arg_bool(args, "release", false);
        o.live = tooling_detail::arg_bool(args, "live", false);
        o.server = tooling_detail::arg_bool(args, "server", false);
        o.singleFile = tooling_detail::arg_bool(args, "singleFile", false);
        o.network = tooling_detail::arg_string(args, "network", false);
        o.storeUrl = tooling_detail::arg_string(args, "storeUrl", false);
        o.iosUrl = tooling_detail::arg_string(args, "iosUrl", false);
        o.androidUrl = tooling_detail::arg_string(args, "androidUrl", false);
        if (auto it = args.find("endCard"); it != args.end()) {
            if (!it->is_object())
                throw CommandError("invalid_argument", "/endCard must be an object.",
                                   "e.g. {\"title\":\"Play now\",\"buttonText\":\"Install\"}");
            const std::vector<std::string> keys = {"title", "text", "buttonText", "icon"};
            for (const auto& [key, value] : it->items()) {
                (void)value;
                if (std::find(keys.begin(), keys.end(), key) == keys.end())
                    throw CommandError("invalid_argument", "/endCard/" + key + " is not an option of the end card.",
                                       did_you_mean(key, keys));
            }
            o.endCardTitle = tooling_detail::arg_string(*it, "title", false);
            o.endCardText = tooling_detail::arg_string(*it, "text", false);
            o.endCardButton = tooling_detail::arg_string(*it, "buttonText", false);
            o.endCardIcon = tooling_detail::arg_bool(*it, "icon", true);
        }
        if (auto it = args.find("maxSeconds"); it != args.end()) {
            const double v = it->is_number() ? it->get<double>() : -1.0;
            if (v != std::floor(v))
                throw CommandError("invalid_argument", "/maxSeconds must be a whole number of seconds.",
                                   "0 = the end card comes only when the game ends");
            o.maxSeconds = static_cast<int>(
                std::clamp(v, -1.0, 1000000.0));  // clamped: plan_playable refuses what is out of range
        }
        o.hintHand = tooling_detail::arg_bool(args, "hintHand", true);
        if (auto it = args.find("hintPosition"); it != args.end()) {
            if (!it->is_object())
                throw CommandError("invalid_argument", "/hintPosition must be an object {\"x\":0..1,\"y\":0..1}.",
                                   "e.g. {\"x\":0.5,\"y\":0.65}");
            for (const auto& [key, value] : it->items()) {
                if (key != "x" && key != "y")
                    throw CommandError("invalid_argument", "/hintPosition/" + key + " is not x or y.",
                                       did_you_mean(key, std::vector<std::string>{"x", "y"}));
                if (!value.is_number())
                    throw CommandError("invalid_argument", "/hintPosition/" + key + " must be a number from 0 to 1.",
                                       "a fraction of the page: 0.5 is the middle");
                (key == "x" ? o.hintX : o.hintY) = value.get<double>();
            }
        }
        o.installButton = tooling_detail::arg_bool(args, "installButton", true);
        o.strict = tooling_detail::arg_bool(args, "strict", false);
        if (o.singleFile && !o.platform.empty() && normalize_export_platform(o.platform) != "web" &&
            normalize_export_platform(o.platform) != "playable")
            throw CommandError("invalid_argument",
                               "/singleFile applies to platform \"web\" only, but /platform is \"" + o.platform + "\".",
                               "pass platform \"web\" together with singleFile, or leave singleFile out");
        if (o.singleFile && o.platform.empty())
            throw CommandError("invalid_argument",
                               "/singleFile needs /platform \"web\": the default platform is this computer's.",
                               "pass {\"platform\":\"web\",\"singleFile\":true}");
        if (auto it = args.find("singleFileMaxMb"); it != args.end()) {
            if (!o.singleFile)
                throw CommandError("invalid_argument", "/singleFileMaxMb only has a meaning with /singleFile: true.",
                                   "add \"singleFile\":true, or remove singleFileMaxMb");
            if (!it->is_number() || !(it->get<double>() >= 1.0 && it->get<double>() <= 256.0))
                throw CommandError("invalid_argument", "/singleFileMaxMb must be a number of megabytes from 1 to 256.",
                                   "the default is 64; a page over about 100 MB is slow to open in a browser (and over "
                                   "256 MB it cannot be held as text), so serve a normal web export instead");
            o.singleFileMaxBytes = static_cast<std::uint64_t>(std::llround(it->get<double>() * 1048576.0));
        }
        o.allowDebugKey = tooling_detail::arg_bool(args, "allowDebugKey", false);
        o.allowPlayerMismatch = tooling_detail::arg_bool(args, "allowPlayerMismatch", false);
        o.allowMissingPlugins = tooling_detail::arg_bool(args, "allowMissingPlugins", false);
        if (std::string player = tooling_detail::arg_string(args, "player", false); !player.empty()) {
            const stdfs::path p(player);
            o.playerBinary = (p.is_absolute() ? p : stdfs::path(projectDir) / p).lexically_normal().string();
        }
        if (tooling_detail::arg_bool(args, "dryRun", false)) {
            // The scan is part of what a real export checks first (a release stops on a secret): a dry run reports it too,
            // on the same plan.
            SecretScanResult found;
            auto plan = plan_export_with_scan(o, found);
            if (!plan.ok()) throw CommandError("failed", plan.error().message, plan.error().hint);
            if (o.release && found.secrets() > 0) {
                const Error e = secret_scan_release_failure(found);
                throw CommandError("failed", e.message, e.hint);
            }
            Json out = plan->to_json();
            out["secretScan"] = found.to_json();
            for (std::string& w : secret_scan_warnings(found)) out["warnings"].push_back(std::move(w));
            return out;
        }
        auto r = export_project(o);
        if (!r.ok()) throw CommandError("failed", r.error().message, r.error().hint);
        return r->to_json();
    });
    // project.export writes the export folder (inside the project for an agent), builds an Android/iOS project with Gradle/CMake (process) and the first Android build downloads Gradle (network).
    declare_command_capabilities(registry,
                                 {{"project.export", CapabilitySet{Capability::Read, Capability::WriteProject,
                                                                   Capability::Process, Capability::Network}}});
}

}  // namespace fa
