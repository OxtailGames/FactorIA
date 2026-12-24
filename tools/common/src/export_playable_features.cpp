// The export of a playable ad checks the game against the small web player (docs/exporting/EXPORTING_PLAYABLE.md, "What the export
// checks"): the scenes and prefabs, the scripts and factoria.json are read as text and compared with the three static tables that say
// which feature a component (fa/scene/component_features.h), a command (fa/runtime/command_features.h) and a script native
// (fa/script/native_features.h) needs. The CLI has every feature registered, so it cannot learn this from registration, and it
// builds no second TypeRegistry or World: it reads names out of JSON and source text.
//
// A field is checked for the Animator only (its `model`, a glTF skeleton). Not checked (the docs list them): the other fields of a component that is in the player but needs a 3D feature (Camera.projection
// "perspective", PostProcess ssao/ssr/taa/dof, a custom shader on Sprite.material, the 3D fields of SceneSettings), a command or native a script
// reaches through a name made at run time, and a script that is not shipped.
#include <algorithm>
#include <cstdint>
#include <string>
#include <vector>

#include "export_internal.h"
#include "fa/core/json.h"
#include "fa/core/strings.h"
#include "fa/runtime/command_features.h"
#include "fa/scene/component_features.h"
#include "fa/script/native_features.h"
#include "js_scan.h"
#include "util.h"

namespace fa::export_detail {

namespace {

using namespace tooling_detail;

constexpr std::uintmax_t kMaxSceneBytes =
    64u << 20;                              // a scene or prefab file over this is not read (reported as not checked)
constexpr int kMaxDepth = 64;               // levels of "children" followed
constexpr std::size_t kShown = 8;           // findings written out in the error; the rest is counted
constexpr std::size_t kMaxNotChecked = 16;  // "not checked" warnings written out; the rest is counted in one line

struct Findings {
    std::vector<std::string>
        lines;              // "<where>: <message>\n    -> <hint>", in the order found; only the first kShown are kept
    std::size_t total = 0;  // every finding, kept or not
    void add(const std::string& where, const Error& teach) {
        ++total;
        if (lines.size() < kShown) lines.push_back(where + ": " + teach.message + "\n    -> " + teach.hint);
    }
};

bool in_playable(Feature f) { return FeatureSet::playable().has(f); }

// The component a name stands for, spelled as the table spells it: the exact name, else any case (the loader accepts a name in
// another case, so such a scene would fail in the player the same way).
const ComponentFeature* component_row(const std::string& name) {
    for (const ComponentFeature& row : component_features())
        if (row.name == name) return &row;
    for (const ComponentFeature& row : component_features())
        if (iequals(row.name, name)) return &row;
    return nullptr;
}

void check_components(const Json& comps, const std::string& file, const std::string& ptr, Findings& out) {
    if (!comps.is_object()) return;
    for (auto it = comps.begin(); it != comps.end(); ++it) {
        const ComponentFeature* row = component_row(it.key());
        if (!row && iequals(it.key(), "Animator")) {
            // The Animator is in the playable player (its keyframed 2D clips are 2D game functionality); only a glTF `model` is not.
            const Json& fields = *it;
            const auto model = fields.is_object() ? fields.find("model") : fields.end();
            if (model != fields.end() && model->is_string() && !model->get<std::string>().empty()) {
                const std::string at = file + "#" + ptr + "/" + escape_token(it.key()) + "/model";
                out.add(at, feature_unavailable_error(
                                "An Animator with the glTF model '" + model->get<std::string>() + "'", Feature::Mesh3D,
                                "the `model` of the Animator at " + at + " (animate with `clips`, the 2D clip files)"));
            }
            continue;
        }
        if (!row || in_playable(row->feature)) continue;
        const std::string at = file + "#" + ptr + "/" + escape_token(it.key());
        out.add(at, component_unavailable_error(row->name, row->feature, at));
    }
}

// One entity node of a scene or prefab: its components, the components of its "overrides" (an instance of a prefab changes the
// prefab's children by name) and its children.
void check_entity(const Json& node, const std::string& file, const std::string& ptr, int depth, Findings& out) {
    if (!node.is_object() || depth > kMaxDepth) return;
    if (auto it = node.find("components"); it != node.end()) check_components(*it, file, ptr + "/components", out);
    if (auto it = node.find("overrides"); it != node.end() && it->is_object())
        for (auto ov = it->begin(); ov != it->end(); ++ov) {
            if (!ov->is_object()) continue;
            if (auto comps = ov->find("components"); comps != ov->end())
                check_components(*comps, file, ptr + "/overrides/" + escape_token(ov.key()) + "/components", out);
        }
    if (auto it = node.find("children"); it != node.end() && it->is_array()) {
        std::size_t i = 0;
        for (const Json& child : *it)
            check_entity(child, file, ptr + "/children/" + std::to_string(i++), depth + 1, out);
    }
}

void check_scene_file(const Project& p, const std::string& file, Findings& out, std::vector<std::string>& warnings) {
    std::error_code ec;
    const auto size = stdfs::file_size(os_path(p.dir / fs::path_from_utf8(file)), ec);
    if (ec) return;
    if (size > kMaxSceneBytes) {
        warnings.push_back(file + ": not checked against the playable player (the file is over " +
                           std::to_string(kMaxSceneBytes >> 20) + " MB)");
        return;
    }
    const auto text = read_file(p.dir / fs::path_from_utf8(file));
    if (!text) return;
    auto parsed = parse_json(*text, file);
    if (!parsed.ok()) {  // the loader and project.validate report a broken file; the check only says it did not look
        warnings.push_back(file + ": not checked against the playable player (" + parsed.error().message + ")");
        return;
    }
    const Json& root = parsed.value();
    if (!root.is_object()) return;
    if (file.size() >= 12 && file.compare(file.size() - 12, 12, ".prefab.json") == 0) {
        if (auto it = root.find("entity"); it != root.end()) check_entity(*it, file, "/entity", 0, out);
        return;
    }
    if (auto it = root.find("entities"); it != root.end() && it->is_array()) {
        std::size_t i = 0;
        for (const Json& e : *it) check_entity(e, file, "/entities/" + std::to_string(i++), 0, out);
    }
}

bool ends_with(const std::string& s, const char* suffix) {
    const std::size_t n = std::char_traits<char>::length(suffix);
    return s.size() >= n && s.compare(s.size() - n, n, suffix) == 0;
}

// The call a native stands for in a script, from the text of its table row: "physics.raycast3d()" -> "physics.raycast3d". A row
// that describes a form of a call that is also fine in 2D ("physics.shapeCast() with 3D vectors") has no such text: not checked.
std::string native_call_text(const ScriptNativeFeature& row) {
    const std::string api(row.api);
    if (!ends_with(api, "()")) return {};
    const std::string name = api.substr(0, api.size() - 2);
    for (char c : name)
        if (!js_ident_char(c) && c != '.') return {};
    return name;
}

// The first call `name(` in `bare` (comments and strings blanked) that is not the end of another name (`a.nav.bake(` and
// `mynav.bake(` are not `nav.bake(`), or npos.
std::size_t find_native_call(const std::string& bare, const std::string& name) {
    for (std::size_t at = bare.find(name); at != std::string::npos; at = bare.find(name, at + 1)) {
        if (at > 0 && (js_ident_char(bare[at - 1]) || bare[at - 1] == '.')) continue;
        std::size_t k = at + name.size();
        while (k < bare.size() && (bare[k] == ' ' || bare[k] == '\t')) ++k;
        if (k < bare.size() && bare[k] == '(') return at;
    }
    return std::string::npos;
}

void check_script_file(const Project& p, const std::string& file, Findings& out, std::vector<std::string>& warnings) {
    std::error_code ec;
    const auto size = stdfs::file_size(os_path(p.dir / fs::path_from_utf8(file)), ec);
    if (ec) return;
    if (size > kMaxScanScriptBytes) {  // said, not skipped silently: a 3D call in it would reach the player
        warnings.push_back(file + ": not checked against the playable player (the script is over " +
                           std::to_string(kMaxScanScriptBytes >> 10) + " KB)");
        return;
    }
    const auto text = read_file(p.dir / fs::path_from_utf8(file));
    if (!text) return;
    for (const LiteralCall& call : literal_calls(*text)) {
        Feature feature{};
        if (!command_feature_of(call.name, feature) || in_playable(feature)) continue;
        out.add(file + ":" + std::to_string(call.line) + ":" + std::to_string(call.column),
                feature_unavailable_error(call.name, feature, "the call to " + call.name));
    }
    std::string bare;  // computed when a script mentions a native at all
    for (const ScriptNativeFeature& row : script_native_features()) {
        if (in_playable(row.feature)) continue;
        const std::string name = native_call_text(row);
        if (name.empty() || text->find(name) == std::string::npos) continue;
        if (bare.empty()) bare = mask_source(*text).bare;
        const std::size_t at = find_native_call(bare, name);
        if (at == std::string::npos) continue;
        const SourcePos pos = source_pos(*text, at);
        out.add(file + ":" + std::to_string(pos.line) + ":" + std::to_string(pos.column),
                feature_unavailable_error(row.api, row.feature, "the call to " + std::string(row.api)));
    }
}

// factoria.json "world.floatingOrigin.enabled": the player without Terrain never rebases, so the setting does nothing there.
void check_project_settings(const Project& p, std::vector<std::string>& warnings) {
    const auto text = read_file(p.dir / "factoria.json");
    if (!text) return;
    auto parsed = parse_json(*text, "factoria.json");
    if (!parsed.ok() || !parsed.value().is_object()) return;
    const Json& root = parsed.value();
    const auto world = root.find("world");
    if (world == root.end() || !world->is_object()) return;
    const auto fo = world->find("floatingOrigin");
    if (fo == world->end() || !fo->is_object()) return;
    const auto enabled = fo->find("enabled");
    if (enabled == fo->end() || !enabled->is_boolean() || !enabled->get<bool>()) return;
    if (in_playable(Feature::Terrain)) return;
    warnings.push_back("factoria.json#/world/floatingOrigin/enabled: floating origin is not in the playable player "
                       "(the 'playable' profile has no " +
                       std::string(FeatureSet::doc(Feature::Terrain)) +
                       "), so the setting does nothing there and the player lists it as a startup problem. Set it to "
                       "false, or export with the "
                       "full web player (platform web)");
}

bool is_hdr_picture(const std::string& file) {
    const std::string ext = to_lower(fs::extension(file));
    return ext == ".exr" || ext == ".hdr";
}

// .hdr and .exr pictures are packed like any file, and the small player decodes neither.
void check_hdr_pictures(const std::vector<std::string>& files, std::vector<std::string>& warnings) {
    std::size_t count = 0;
    std::string first;
    for (const std::string& f : files)
        if (is_hdr_picture(f) && count++ == 0) first = f;
    if (count == 0) return;
    warnings.push_back(first + (count == 1 ? std::string() : " and " + std::to_string(count - 1) + " more") +
                       ": the playable player reads no .hdr or .exr picture, so " +
                       (count == 1 ? "it only makes" : "they only make") + " the page larger. Leave " +
                       (count == 1 ? "it" : "them") +
                       " out with export.exclude in factoria.json; a sprite or UI picture that needs one takes a PNG");
}

}  // namespace

std::string playable_check_key(const Project& p, const std::vector<std::string>& files) {
    std::uint64_t hash =
        1469598103934665603ull;  // FNV-1a over "<file>|<size>|<time>" of what check_playable_features reads
    auto add = [&](const std::string& text) {
        for (unsigned char c : text) hash = (hash ^ c) * 1099511628211ull;
        hash = (hash ^ 0xffu) * 1099511628211ull;
    };
    auto stat_of = [&](const std::string& rel) {
        std::error_code ec;
        const stdfs::path full = os_path(p.dir / fs::path_from_utf8(rel));
        const auto size = stdfs::file_size(full, ec);
        const auto time = ec ? stdfs::file_time_type{} : stdfs::last_write_time(full, ec);
        add(rel + "|" + std::to_string(ec ? 0 : static_cast<std::uint64_t>(size)) + "|" +
            std::to_string(ec ? 0 : static_cast<long long>(time.time_since_epoch().count())));
    };
    stat_of("factoria.json");  // the floating origin warning
    for (const std::string& f : files)
        if (ends_with(f, ".scene.json") || ends_with(f, ".prefab.json") || to_lower(fs::extension(f)) == ".js" ||
            is_hdr_picture(f))  // the warning names it
            stat_of(f);
    return std::to_string(hash) + "/" + std::to_string(files.size());
}

Result<void> check_playable_features(const Project& p, const std::vector<std::string>& files,
                                     std::vector<std::string>& warnings) {
    check_project_settings(p, warnings);
    check_hdr_pictures(files, warnings);
    Findings found;
    std::vector<std::string>
        notChecked;  // the files the check could not read: every one is counted, the first ones are listed
    for (const std::string& f : files) {  // sorted by collect_game_files: the findings come out in one order
        if (ends_with(f, ".scene.json") || ends_with(f, ".prefab.json"))
            check_scene_file(p, f, found, notChecked);
        else if (to_lower(fs::extension(f)) == ".js")
            check_script_file(p, f, found, warnings);
    }
    for (std::size_t i = 0; i < notChecked.size() && i < kMaxNotChecked; ++i) warnings.push_back(notChecked[i]);
    if (notChecked.size() > kMaxNotChecked)
        warnings.push_back("... and " + std::to_string(notChecked.size() - kMaxNotChecked) +
                           " more files were not checked against the playable player");
    if (found.total == 0) return {};
    std::string message = "export: " + std::to_string(found.total) +
                          (found.total == 1 ? " place in the game uses" : " places in the game use") +
                          " a part the playable player does not have:";
    for (const std::string& line : found.lines) message += "\n  " + line;
    if (found.total > found.lines.size())
        message += "\n  ... and " + std::to_string(found.total - found.lines.size()) + " more";
    return err(message,
               "The playable player is the small 2D web player (no 3D meshes, lights, terrain, 3D physics or video; "
               "docs/exporting/EXPORTING_PLAYABLE.md, \"What the export checks\"). Remove each one above, or export "
               "with platform "
               "web to use the full player, or add the file to export.exclude in factoria.json when it is not part of "
               "the game (an unused 3D "
               "test scene). A component's 3D fields, and a name a script builds at run time, are not checked.");
}

}  // namespace fa::export_detail
