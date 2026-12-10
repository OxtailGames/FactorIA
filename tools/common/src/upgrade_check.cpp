// project.upgrade_check (fa/tooling/upgrade_check.h).
#include "fa/tooling/upgrade_check.h"

#include <filesystem>

#include "fa/core/engine_version.h"
#include "fa/core/fs.h"
#include "util.h"

namespace fa {

namespace {

namespace stdfs = std::filesystem;

}  // namespace

bool parse_engine_version(std::string_view text, std::array<int, 3>& out) {
    out = {0, 0, 0};
    if (text.empty()) return false;
    std::size_t part = 0;
    std::size_t digits = 0;
    int value = 0;
    for (std::size_t i = 0; i <= text.size(); ++i) {
        if (i == text.size() || text[i] == '.') {
            if (digits == 0 || part > 2) return false;
            out[part++] = value;
            value = 0;
            digits = 0;
        } else if (text[i] >= '0' && text[i] <= '9') {
            if (++digits > 4) return false;
            value = value * 10 + (text[i] - '0');
        } else {
            return false;
        }
    }
    return true;
}

int compare_engine_versions(std::string_view a, std::string_view b) {
    std::array<int, 3> x{}, y{};
    parse_engine_version(a, x);
    parse_engine_version(b, y);
    return x < y ? -1 : (x > y ? 1 : 0);
}

Result<Json> upgrade_check(const UpgradeCheckOptions& options) {
    const std::string installed = FA_ENGINE_VERSION;
    if (options.projectDir.empty())
        return Error{"project.upgrade_check: no project directory given", "pass the folder that contains factoria.json"};
    const stdfs::path file = fs::path_from_utf8(options.projectDir) / "factoria.json";
    auto text = tooling_detail::read_file(file);
    if (!text)
        return Error{"project.upgrade_check: " + fs::path_to_utf8(file) + " not found",
                     "run it on a game folder (the one with factoria.json); create a game with `factoria new <dir>`"};
    Json project = Json::parse(*text, nullptr, false);
    if (!project.is_object())
        return Error{"project.upgrade_check: " + fs::path_to_utf8(file) + "#/: expected a JSON object",
                     "fix factoria.json first (`factoria validate` shows where)"};

    // The project's "engine" key is the version it was made with; a project that has none is checked from the first one.
    std::string from = "0.1";
    bool fromKnown = false;
    if (auto it = project.find("engine"); it != project.end()) {
        std::array<int, 3> parsed{};
        if (!it->is_string() || !parse_engine_version(it->get<std::string>(), parsed))
            return Error{"project.upgrade_check: " + fs::path_to_utf8(file) +
                             "#/engine: expected a version such as \"0.52\" or \"0.52.1\"",
                         "set \"engine\" to the engine version the game was made with (`factoria --version`)"};
        from = it->get<std::string>();
        fromKnown = true;
    }
    std::string to = options.to.empty() ? installed : options.to;
    std::array<int, 3> parsed{};
    if (!parse_engine_version(to, parsed))
        return Error{"project.upgrade_check: /to \"" + to + "\" is not a version",
                     "pass a version such as \"0.53\" or \"0.53.0\", or leave `to` out for this engine (" + installed +
                         ")"};
    if (compare_engine_versions(to, installed) > 0)
        return Error{"project.upgrade_check: /to " + to + " is newer than this engine (" + installed + ")",
                     "install the newer factoria first, or check against " + installed};
    if (compare_engine_versions(from, to) > 0)
        return Error{"project.upgrade_check: " + fs::path_to_utf8(file) + "#/engine " + from +
                         " is newer than the version to check against (" + to + ")",
                     "the game was made with a newer engine: install factoria " + from +
                         " or newer, or lower \"engine\" in factoria.json if that is a mistake"};

    Json report = Json::object();
    report["from"] = from;
    report["to"] = to;
    report["installed"] = installed;
    report["summary"] = Json::object({{"breaking", 0}, {"new", 0}, {"deprecated", 0}, {"kit", 0}});
    report["components"] = Json::array();
    report["commands"] = Json::array();
    report["script"] = Json::array();
    report["menuKit"] = Json::object({{"files", Json::array()}});
    report["edits"] = Json::array();
    Json next = Json::array();
    if (!fromKnown) next.push_back("factoria.json has no \"engine\" key: set it to the version the game was made with");
    report["nextSteps"] = next;
    return report;
}

void register_upgrade_commands(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = "project.upgrade_check";
    info.category = "project";
    info.readOnly = true;
    info.summary = "List what changes for this game when it moves to a newer engine version (read-only).";
    info.description =
        "Compares the engine version the game was made with (factoria.json \"engine\", e.g. \"0.52\") with `to` (default: "
        "the installed engine) and reports what the game meets. Never edits the project. Returns {from, to, installed, "
        "summary{breaking, new, deprecated, kit}, components[], commands[], script[], menuKit{files[{file, status, "
        "edit}]}, edits[{file?, what, how}], nextSteps[]}: components[], commands[] and script[] list the items added "
        "or deprecated between the two versions (name, kind added|field_added|deprecated|removed, since, use?) and the "
        "edits the game needs; menuKit says which copied menu-kit files differ from the kit. It only knows what "
        "the engine records: additions (tools/common/api_since.json) and deprecations (\"deprecated\" there); a rename "
        "or removal that was never recorded cannot be found. THIS BUILD fills from, to and installed only; the other "
        "sections are empty until the full report lands with M89. Errors: a game made with a NEWER engine than `to`, "
        "a version that is not \"0.52\" or \"0.52.1\". Examples: {} or {\"to\":\"0.53\"}.";
    info.inputSchema = Json::object(
        {{"type", "object"},
         {"properties",
          Json::object(
              {{"to", Json::object({{"type", "string"},
                                    {"description", "The version to check the game against, \"0.52\" or \"0.52.1\" "
                                                    "(not newer than the installed engine). Default: the installed "
                                                    "engine."}})}})}});
    registry.add(info, [projectDir](const Json& args) {
        UpgradeCheckOptions o;
        o.projectDir = projectDir;
        for (auto it = args.begin(); it != args.end(); ++it)
            if (it.key() != "to")
                throw CommandError("invalid_argument", "Unknown argument '" + it.key() + "'.",
                                   "project.upgrade_check takes only `to` (a version such as \"0.53\").");
        o.to = tooling_detail::arg_string(args, "to", false);
        auto r = upgrade_check(o);
        if (!r.ok()) throw CommandError("failed", r.error().message, r.error().hint);
        return *r;
    });
    declare_command_capabilities(registry, {{"project.upgrade_check", capability_sets::reads()}});
}

}  // namespace fa
