// The level document commands (M113.1c, docs/modeling/MODELING_LEVELS.md): level.create, level.info, level.add_brush, level.set_brush,
// level.remove_brush, level.move, level.group, level.set_material, level.set_materials, level.clip, level.hollow, level.mirror,
// level.array and level.restore. They edit a `*.level.json` file (engine/scene/include/fa/scene/level_doc.h) with the operations of
// level_ops.h (the same the editor's Level tools use) and write it back in its canonical form through save_level_doc (a temporary
// file renamed over the target). Each takes the document `path` and `dryRun` (compute and report, write nothing) and returns
// {path, changed, written, dryRun, restore}: `restore` is a {command, args} call of level.restore that puts the file back byte for byte
// (one undo step). A file that does not parse is never overwritten by an edit.
#include <algorithm>
#include <cmath>
#include <functional>
#include <map>
#include <set>

#include "authoring_internal.h"
#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/strings.h"
#include "fa/scene/level_doc.h"
#include "fa/scene/level_ops.h"

namespace fa {

namespace {

constexpr const char* kSuffix = ".level.json";
constexpr const char* kExample = "assets/levels/hall.level.json";
// A file that is replaced is kept as raw text in the restore up to this size.
constexpr std::size_t kRestoreTextMax = std::size_t{8} << 20;
constexpr std::size_t kInfoBrushesDefault = 200;  // brushes listed by level.info when `limit` is not given
constexpr std::size_t kInfoBrushesMax = 1000;  // the most one level.info call lists (`offset` pages through the rest)
// A document with more brushes than this is restored by a patch (the brushes that differ, the order of the ids and the rest of the
// document) instead of by the whole document: an edit of a big level would otherwise carry ~200 bytes per brush in its result.
constexpr std::size_t kRestorePatchMinBrushes = 64;

Json parse_schema(const std::string& text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

// An invalid argument: the message starts with its JSON pointer into the arguments.
[[noreturn]] void bad(const std::string& pointer, const std::string& message, const std::string& hint) {
    throw CommandError("invalid_argument", pointer + ": " + message, hint, Json::object({{"pointer", pointer}}));
}

[[noreturn]] void failed(const std::string& message, const std::string& hint) {
    throw CommandError("failed", message, hint.empty() ? "Check that the folder is writable." : hint);
}

// An operation's error: its message starts with the JSON pointer of what is wrong (an argument, or a place of the document).
[[noreturn]] void op_failed(const Error& e) {
    Json details = nullptr;
    if (!e.message.empty() && e.message[0] == '/') {
        const auto colon = e.message.find(": ");
        details = Json::object({{"pointer", e.message.substr(0, colon)}});
    }
    throw CommandError("invalid_argument", e.message, e.hint, details);
}

bool present(const Json& a, const char* key) { return a.contains(key) && !a[key].is_null(); }

bool flag(const Json& a, const char* key, bool dflt = false) {
    if (!present(a, key)) return dflt;
    if (!a[key].is_boolean())
        bad(std::string("/") + key, "must be true or false, got " + describe_json_value(a[key]) + ".",
            "Write true or false.");
    return a[key].get<bool>();
}

double number_value(const Json& v, const std::string& pointer, double lo, double hi) {
    if (!v.is_number())
        bad(pointer, "must be a number, got " + describe_json_value(v) + ".",
            "Write a number from " + std::to_string(lo) + " to " + std::to_string(hi) + ".");
    const double n = v.get<double>();
    if (!std::isfinite(n) || n < lo || n > hi)
        bad(pointer, "is " + v.dump() + ", outside " + std::to_string(lo) + " to " + std::to_string(hi) + ".",
            "Write a value inside that range.");
    return n;
}

double number_arg(const Json& a, const char* key, double lo, double hi, double dflt) {
    if (!present(a, key)) return dflt;
    return number_value(a[key], std::string("/") + key, lo, hi);
}

int int_arg(const Json& a, const char* key, long long lo, long long hi, int dflt) {
    if (!present(a, key)) return dflt;
    const Json& v = a[key];
    if (!v.is_number_integer())
        bad(std::string("/") + key, "must be a whole number, got " + describe_json_value(v) + ".",
            "Write an integer from " + std::to_string(lo) + " to " + std::to_string(hi) + ".");
    const long long n = v.get<long long>();
    if (n < lo || n > hi)
        bad(std::string("/") + key,
            "is " + std::to_string(n) + ", outside " + std::to_string(lo) + " to " + std::to_string(hi) + ".",
            "Write a value inside that range.");
    return int(n);
}

Vec3 vec3_arg(const Json& a, const char* key, Vec3 dflt, double limit = 1.0e6) {
    if (!present(a, key)) return dflt;
    const std::string ptr = std::string("/") + key;
    if (!a[key].is_array() || a[key].size() != 3)
        bad(ptr, "must be [x, y, z], got " + describe_json_value(a[key]) + ".", "Write three numbers, e.g. [0, 2, 0].");
    return Vec3{float(number_value(a[key][0], ptr + "/0", -limit, limit)),
                float(number_value(a[key][1], ptr + "/1", -limit, limit)),
                float(number_value(a[key][2], ptr + "/2", -limit, limit))};
}

std::string string_arg(const Json& a, const char* key, bool required, const std::string& dflt = {}) {
    if (!present(a, key)) {
        if (required) bad(std::string("/") + key, "is missing.", std::string("Pass the ") + key + " as text.");
        return dflt;
    }
    if (!a[key].is_string())
        bad(std::string("/") + key, "must be text, got " + describe_json_value(a[key]) + ".", "Write a string.");
    return a[key].get<std::string>();
}

std::vector<std::string> strings_arg(const Json& a, const char* key, std::size_t maxCount = 8192) {
    std::vector<std::string> out;
    if (!present(a, key)) return out;
    const std::string ptr = std::string("/") + key;
    if (!a[key].is_array())
        bad(ptr, "must be a list of text, got " + describe_json_value(a[key]) + ".", "Write [\"b1\", \"b2\"].");
    if (a[key].size() > maxCount)
        bad(ptr, "has " + std::to_string(a[key].size()) + " entries, at most " + std::to_string(maxCount) + ".",
            "Split the call in several.");
    for (std::size_t i = 0; i < a[key].size(); ++i) {
        if (!a[key][i].is_string())
            bad(ptr + "/" + std::to_string(i), "must be text, got " + describe_json_value(a[key][i]) + ".",
                "Write a string.");
        out.push_back(a[key][i].get<std::string>());
    }
    return out;
}

std::string choice_arg(const Json& a, const char* key, const std::vector<std::string>& values,
                       const std::string& dflt) {
    if (!present(a, key)) return dflt;
    const std::string list = join(values, ", ");
    if (!a[key].is_string())
        bad(std::string("/") + key, "must be one of " + list + ", got " + describe_json_value(a[key]) + ".",
            "Write one of: " + list + ".");
    const std::string s = a[key].get<std::string>();
    if (std::find(values.begin(), values.end(), s) == values.end())
        bad(std::string("/") + key, "'" + s + "' is not valid.",
            did_you_mean(s, values) + " Choose one of: " + list + ".");
    return s;
}

// A project path argument (the rules of the other document commands): a write goes through resolve_caller_project_path, a dryRun is
// judged by the rules of the real call, a read refuses an absolute path.
std::string doc_path(const Json& a, const char* command, bool forRead) {
    if (!present(a, "path") || !a["path"].is_string() || a["path"].get<std::string>().empty())
        bad("/path", "is missing or not a string.", std::string("Pass a project path, e.g. \"") + kExample + "\".");
    const std::string raw = a["path"].get<std::string>();
    std::string path;
    if (!forRead) {
        if (!(a.contains("dryRun") && a["dryRun"].is_boolean() && a["dryRun"].get<bool>())) {
            path = resolve_caller_project_path(raw, command);
        } else {
            auto judged = fs::resolve_for_write(raw, fs::WriteRoot::Project,
                                                caller_capabilities().has(Capability::WriteAnywhere));
            if (!judged.ok()) {
                const std::string code(fs::path_error_code(judged.error()));
                throw CommandError(code.empty() ? "invalid_argument" : code, judged.error().message,
                                   judged.error().hint);
            }
            path = fs::project_spelling(judged.value());
        }
    } else {
        if (fs::is_absolute(raw))
            bad("/path", "'" + raw + "' is an absolute path.",
                std::string("Use a path inside the project, e.g. \"") + kExample + "\".");
        auto norm = fs::normalize_checked(raw);
        if (!norm.ok()) bad("/path", norm.error().message, norm.error().hint);
        path = norm.value();
    }
    if (!ends_with(to_lower(path), kSuffix))
        bad("/path", "'" + path + "' is not a " + kSuffix + " file name.",
            std::string("The file name ends in ") + kSuffix + ", e.g. " + kExample + ".");
    return path;
}

std::string read_doc_text(const std::string& path) {
    if (!fs::exists(path))
        throw CommandError("not_found", "Level document '" + path + "' does not exist.",
                           "level.create {path} makes a new one; list the project's level files with fs.list.");
    if (fs::file_size(path) > kLevelMaxFileBytes)
        throw CommandError("invalid_argument",
                           path + ": the file is larger than " + std::to_string(kLevelMaxFileBytes >> 20) + " MiB.",
                           "Split the level into several documents.");
    auto text = fs::read_text(path);
    if (!text.ok()) throw CommandError("failed", path + ": " + text.error().message, text.error().hint);
    return *text;
}

LevelDoc load_doc(const std::string& path) {
    const std::string text = read_doc_text(path);
    auto json = parse_json(text, path);
    if (!json.ok())
        throw CommandError("invalid_argument", json.error().message, json.error().hint + " The file was not changed.");
    auto doc = parse_level_doc(*json, path);
    if (!doc.ok())
        throw CommandError("invalid_argument", doc.error().message,
                           (doc.error().hint.empty() ? std::string("Fix the file by hand") : doc.error().hint) +
                               " The file was not changed; level.restore {path, text} puts known good text back.");
    return std::move(*doc);
}

std::string canonical_text(const LevelDoc& doc) { return level_doc_to_json(doc).dump(2) + "\n"; }

Json restore_call(Json args) { return Json::object({{"command", "level.restore"}, {"args", std::move(args)}}); }

// The restore of a big document as a patch: what `old` has that `next` (the document the command is about to write) does not have
// the same, in order. {base: the document without its brushes, order: the brush ids of `old`, brushes: the brushes of `old` that
// `next` lacks or has changed, expect: the hash of the text `next` is written as}. Null when it is not smaller than the document.
Json restore_patch_of(const LevelDoc& old, const LevelDoc& next) {
    Json oldJson = level_doc_to_json(old);
    const Json nextJson = level_doc_to_json(next);
    std::map<std::string, const Json*> nextById;
    for (const Json& b : nextJson["brushes"]) nextById[b.value("id", std::string())] = &b;
    Json order = Json::array(), changed = Json::array();
    for (const Json& b : oldJson["brushes"]) {
        const std::string id = b.value("id", std::string());
        order.push_back(id);
        auto it = nextById.find(id);
        if (it == nextById.end() || !(*it->second == b)) changed.push_back(b);
    }
    Json base = oldJson;
    base.erase("brushes");
    Json patch = Json::object({{"base", std::move(base)},
                               {"order", std::move(order)},
                               {"brushes", std::move(changed)},
                               {"expect", sha256_hex(canonical_text(next))}});
    return patch.dump().size() < oldJson.dump().size() ? patch : Json(nullptr);
}

// The restore call of a command that replaces the file `path` (with `next` when the caller knows the document it writes): null
// document when it does not exist (restore deletes the new file), its document when the file is in canonical form (a patch when
// it is big), otherwise its raw text (a hand-written file comes back byte for byte). Null with `restoreSkipped` in `out` when
// that text is over kRestoreTextMax.
Json restore_of_file(const std::string& path, Json& out, const LevelDoc* next = nullptr) {
    if (!fs::exists(path)) return restore_call(Json::object({{"path", path}, {"doc", nullptr}}));
    // The bytes, not read_text: it drops a UTF-8 byte order mark, and the file must come back with it.
    auto bytes = fs::read_bytes(path);
    if (!bytes.ok()) throw CommandError("failed", path + ": " + bytes.error().message, bytes.error().hint);
    const std::string text(bytes->begin(), bytes->end());
    if (auto j = parse_json(text, path); j.ok())
        if (auto d = parse_level_doc(j.value(), path); d.ok() && canonical_text(*d) == text) {
            if (next && d->brushes.size() > kRestorePatchMinBrushes) {
                Json patch = restore_patch_of(*d, *next);
                if (!patch.is_null()) return restore_call(Json::object({{"path", path}, {"patch", std::move(patch)}}));
            }
            return restore_call(Json::object({{"path", path}, {"doc", level_doc_to_json(*d)}}));
        }
    if (text.size() <= kRestoreTextMax) return restore_call(Json::object({{"path", path}, {"text", text}}));
    out["restoreSkipped"] = "The old file is not in canonical form and is over " + std::to_string(kRestoreTextMax) +
                            " bytes, so its text is not kept in the restore.";
    return nullptr;
}

void save_doc(const std::string& path, const LevelDoc& doc) {
    if (auto w = save_level_doc(path, doc); !w.ok()) failed(path + ": " + w.error().message, w.error().hint);
}

void delete_doc(const std::string& path) {
    std::error_code ec;
    fs::remove_file(fs::resolve(path), ec);
    if (ec) failed("Cannot delete '" + path + "': " + ec.message(), "Close whatever has the file open and try again.");
}

double q4(double v) {
    const double r = std::round(v * 10000.0) / 10000.0;
    return r == 0.0 ? 0.0 : r;
}
Json vec3_json(const Vec3& v) { return Json::array({q4(v.x), q4(v.y), q4(v.z)}); }

// ---- the shared flow of an edit ----
struct Edit {
    std::string path;
    LevelDoc doc;  // as loaded; the command edits `work`
    LevelDoc work;
    bool dryRun = false;
};

Edit begin_edit(const Json& a, const char* command) {
    Edit e;
    e.path = doc_path(a, command, false);
    e.dryRun = flag(a, "dryRun");
    e.doc = load_doc(e.path);
    e.work = e.doc;
    return e;
}

Json brush_ids(const LevelDoc& doc, const std::vector<std::size_t>& indices) {
    Json out = Json::array();
    for (std::size_t i : indices)
        if (i < doc.brushes.size()) out.push_back(doc.brushes[i].id);
    return out;
}

// Writes `e.work` (unless dryRun or nothing changed) and reports.
Json finish_edit(Edit& e, Json extra = Json::object()) {
    const bool changed = !(e.work == e.doc);
    const bool write = changed && !e.dryRun;
    Json out = Json::object({{"path", e.path}, {"changed", changed}, {"written", write}, {"dryRun", e.dryRun}});
    out["restore"] = nullptr;
    if (write) {
        out["restore"] = restore_of_file(e.path, out, &e.work);
        save_doc(e.path, e.work);
    }
    for (auto it = extra.begin(); it != extra.end(); ++it) out[it.key()] = it.value();
    return out;
}

// The brushes a command acts on: `ids` and/or `group` (its child groups included).
std::vector<std::size_t> select_arg(const Json& a, const LevelDoc& doc) {
    const std::vector<std::string> ids = strings_arg(a, "ids");
    const std::string group = string_arg(a, "group", false);
    if (ids.empty() && group.empty())
        bad("/ids", "no brush is named.",
            "Pass `ids` (a list of brush ids) or `group` (a group id); level.info lists them.");
    auto picked = level_select_brushes(doc, ids, group);
    if (!picked.ok()) op_failed(picked.error());
    if (picked->empty())
        bad("/group", "the group '" + group + "' has no brush.", "Put brushes in it with level.group {ids}.");
    return *picked;
}

LevelTransform transform_args(const Json& a, bool scaleDefault1) {
    (void)scaleDefault1;
    LevelTransform t;
    t.translate = vec3_arg(a, "translate", {0, 0, 0}, 1.0e5);
    t.rotate = vec3_arg(a, "rotate", {0, 0, 0}, 360.0);
    t.pivot = vec3_arg(a, "pivot", {0, 0, 0}, 1.0e5);
    if (present(a, "scale")) {
        if (a["scale"].is_number()) {
            const float s = float(number_value(a["scale"], "/scale", 0.001, 1000.0));
            t.scale = {s, s, s};
        } else {
            const Vec3 s = vec3_arg(a, "scale", {1, 1, 1}, 1000.0);
            t.scale = s;
        }
    }
    return t;
}

// ---- the brush fields of add_brush and set_brush ----
const std::vector<std::string>& brush_keys() {
    static const std::vector<std::string> keys = {
        "id",     "name",    "kind",  "mode",     "position",      "rotation", "size",   "flip",
        "params", "corners", "clips", "material", "faceMaterials", "group",    "locked", "tags"};
    return keys;
}

// An error of parse_level_doc on the document with the brush `index`, as an error on the arguments: the pointer loses "/brushes/<index>".
[[noreturn]] void brush_parse_failed(const Error& e, const std::string& file, std::size_t index) {
    std::string msg = e.message;
    const std::string prefix = file + ": ";
    if (msg.rfind(prefix, 0) == 0) msg.erase(0, prefix.size());
    std::string pointer = "/", rest = msg;
    if (!msg.empty() && msg[0] == '/') {
        const auto colon = msg.find(": ");
        pointer = msg.substr(0, colon);
        rest = colon == std::string::npos ? std::string() : msg.substr(colon + 2);
        const std::string token = "/brushes/" + std::to_string(index);
        if (pointer.rfind(token, 0) == 0 && (pointer.size() == token.size() || pointer[token.size()] == '/')) {
            pointer.erase(0, token.size());
            if (pointer.empty()) pointer = "/";
        }
    }
    throw CommandError("invalid_argument", pointer + ": " + rest, e.hint, Json::object({{"pointer", pointer}}));
}

// The brush `brushJson` as it would be at `index` of the document of `doc`.
LevelBrush parse_brush_in(const LevelDoc& doc, const Json& brushJson, std::size_t index, bool replace,
                          const std::string& file) {
    Json dj = level_doc_to_json(doc);
    if (replace)
        dj["brushes"][index] = brushJson;
    else
        dj["brushes"].insert(dj["brushes"].begin() + std::ptrdiff_t(index), brushJson);
    auto parsed = parse_level_doc(dj, file);
    if (!parsed.ok()) brush_parse_failed(parsed.error(), file, index);
    return parsed->brushes[index];
}

// ---- the commands ----
Json cmd_create(const Json& a) {
    const std::string path = doc_path(a, "level.create", false);
    const bool overwrite = flag(a, "overwrite"), dryRun = flag(a, "dryRun");
    LevelDoc doc = make_level_doc();
    doc.cellSize = float(number_arg(a, "cellSize", 1.0, 1024.0, kLevelDefaultCellSize));
    doc.gridSize = float(number_arg(a, "gridSize", 0.001, 100.0, kLevelDefaultGridSize));
    doc.texelsPerMetre = float(number_arg(a, "texelsPerMetre", 1.0, 8192.0, kLevelDefaultTexelsPerMetre));
    if (present(a, "guides")) {
        LevelGuides g;
        if (a["guides"].is_boolean()) {
            if (!a["guides"].get<bool>())
                doc.guides.reset();
            else
                doc.guides = g;
        } else if (a["guides"].is_object()) {
            g.jumpHeight =
                float(number_value(a["guides"].value("jumpHeight", g.jumpHeight), "/guides/jumpHeight", 0.0, 20.0));
            g.reach = float(number_value(a["guides"].value("reach", g.reach), "/guides/reach", 0.0, 100.0));
            if (a["guides"].contains("height"))
                g.height = float(number_value(a["guides"]["height"], "/guides/height", 0.01, 100.0));
            if (a["guides"].contains("radius"))
                g.radius = float(number_value(a["guides"]["radius"], "/guides/radius", 0.01, 50.0));
            if (a["guides"].contains("stepHeight"))
                g.stepHeight = float(number_value(a["guides"]["stepHeight"], "/guides/stepHeight", 0.01, 50.0));
            if (a["guides"].contains("slopeLimit"))
                g.slopeLimit = float(number_value(a["guides"]["slopeLimit"], "/guides/slopeLimit", 0.1, 89.0));
            doc.guides = g;
        } else {
            bad("/guides", "must be true or {jumpHeight, reach}, got " + describe_json_value(a["guides"]) + ".",
                "Write true for the default guides (jump 1.2 m, reach 4 m), or {\"jumpHeight\": 1.5, \"reach\": 5}.");
        }
    }
    if (auto issues = level_doc_issues(doc, 1); !issues.empty())
        op_failed(Error{issues.front().pointer + ": " + issues.front().message, issues.front().hint});
    if (fs::exists(path) && !overwrite)
        bad("/path", "'" + path + "' already exists.",
            "Pass overwrite: true to replace it, or edit it with the level.* commands.");
    Json out = Json::object({{"path", path}, {"changed", true}, {"written", !dryRun}, {"dryRun", dryRun}});
    out["restore"] = nullptr;
    if (!dryRun) {
        out["restore"] = restore_of_file(path, out);
        save_doc(path, doc);
    }
    return out;
}

Json cmd_info(const Json& a) {
    const std::string path = doc_path(a, "level.info", true);
    const LevelDoc doc = load_doc(path);
    const std::size_t offset = std::size_t(int_arg(a, "offset", 0, kLevelMaxBrushes, 0));
    const std::size_t limit = std::size_t(int_arg(a, "limit", 1, int(kInfoBrushesMax), int(kInfoBrushesDefault)));
    // `group` lists only that group's brushes (and its child groups'); the counts stay those of the whole document.
    std::vector<bool> inListing(doc.brushes.size(), true);
    const std::string onlyGroup = string_arg(a, "group", false);
    if (!onlyGroup.empty()) {
        auto picked = level_select_brushes(doc, {}, onlyGroup);
        if (!picked.ok()) op_failed(picked.error());
        std::fill(inListing.begin(), inListing.end(), false);
        for (std::size_t i : *picked) inListing[i] = true;
    }
    std::size_t adds = 0, matching = 0;
    Json brushes = Json::array();
    LevelBounds bounds;
    bool any = false;
    std::vector<int> uses(doc.materials.size(), 0);
    std::vector<int> inGroup(doc.groups.size(), 0);
    for (std::size_t bi = 0; bi < doc.brushes.size(); ++bi) {
        const LevelBrush& b = doc.brushes[bi];
        if (b.mode == LevelBrushMode::Add) ++adds;
        const LevelBounds bb = level_brush_bounds(b);
        if (!any) {
            bounds = bb;
            any = true;
        } else {
            for (int k = 0; k < 3; ++k) {
                bounds.min[k] = std::min(bounds.min[k], bb.min[k]);
                bounds.max[k] = std::max(bounds.max[k], bb.max[k]);
            }
        }
        if (int m = level_material_index(doc, b.material); m >= 0) ++uses[std::size_t(m)];
        for (const auto& kv : b.faceMaterials)
            if (int m = level_material_index(doc, kv.second); m >= 0) ++uses[std::size_t(m)];
        if (int g = level_group_index(doc, b.group); g >= 0) ++inGroup[std::size_t(g)];
        if (inListing[bi] && matching++ >= offset && brushes.size() < limit)
            brushes.push_back(Json::object({{"id", b.id},
                                            {"name", b.name},
                                            {"kind", level_kind_name(b.kind)},
                                            {"mode", level_mode_name(b.mode)},
                                            {"position", vec3_json(b.position)},
                                            {"size", vec3_json(b.size)},
                                            {"material", b.material},
                                            {"group", b.group},
                                            {"locked", b.locked}}));
    }
    Json materials = Json::array();
    for (std::size_t i = 0; i < doc.materials.size(); ++i)
        materials.push_back(Json::object({{"name", doc.materials[i].name},
                                          {"index", i},
                                          {"uses", uses[i]},
                                          {"texture", doc.materials[i].texture},
                                          {"material", doc.materials[i].material}}));
    Json groups = Json::array();
    for (std::size_t i = 0; i < doc.groups.size(); ++i)
        groups.push_back(Json::object({{"id", doc.groups[i].id},
                                       {"name", doc.groups[i].name},
                                       {"parent", doc.groups[i].parent},
                                       {"visible", doc.groups[i].visible},
                                       {"locked", doc.groups[i].locked},
                                       {"brushes", inGroup[i]}}));
    const LevelCellRange cells = level_cell_range(doc);
    Json out =
        Json::object({{"path", path},
                      {"cellSize", q4(doc.cellSize)},
                      {"gridSize", q4(doc.gridSize)},
                      {"texelsPerMetre", q4(doc.texelsPerMetre)},
                      {"counts", Json::object({{"brushes", doc.brushes.size()},
                                               {"add", adds},
                                               {"subtract", doc.brushes.size() - adds},
                                               {"groups", doc.groups.size()},
                                               {"materials", doc.materials.size()}})},
                      {"bounds", any ? Json::object({{"min", vec3_json(bounds.min)}, {"max", vec3_json(bounds.max)}})
                                     : Json(nullptr)},
                      {"cells", cells.empty ? Json(nullptr)
                                            : Json::object({{"x0", cells.x0},
                                                            {"z0", cells.z0},
                                                            {"x1", cells.x1},
                                                            {"z1", cells.z1},
                                                            {"count", cells.count()}})},
                      {"materials", materials},
                      {"groups", groups},
                      {"brushes", brushes},
                      {"brushesListed", brushes.size()},
                      {"brushesMatching", matching},
                      {"offset", offset}});
    {
        // The document parsed, but a hand-built or older one may still break a rule the editor and the writer check.
        Json issues = Json::array();
        for (const LevelIssue& issue : level_doc_issues(doc, 20))
            issues.push_back(
                Json::object({{"pointer", issue.pointer}, {"message", issue.message}, {"hint", issue.hint}}));
        out["issues"] = std::move(issues);
    }
    if (offset + brushes.size() < matching) out["nextOffset"] = offset + brushes.size();
    if (doc.guides) {
        out["guides"] = Json::object({{"jumpHeight", q4(doc.guides->jumpHeight)}, {"reach", q4(doc.guides->reach)}});
        if (doc.guides->height) out["guides"]["height"] = q4(*doc.guides->height);
        if (doc.guides->radius) out["guides"]["radius"] = q4(*doc.guides->radius);
        if (doc.guides->stepHeight) out["guides"]["stepHeight"] = q4(*doc.guides->stepHeight);
        if (doc.guides->slopeLimit) out["guides"]["slopeLimit"] = q4(*doc.guides->slopeLimit);
    }
    return out;
}

Json cmd_add_brush(const Json& a) {
    Edit e = begin_edit(a, "level.add_brush");
    Json brush = Json::object();
    for (const std::string& k : brush_keys())
        if (present(a, k.c_str())) brush[k] = a[k];
    if (!brush.contains("id")) brush["id"] = level_new_brush_id(e.doc);
    if (!brush.contains("kind")) brush["kind"] = "box";
    if (!brush.contains("size"))
        brush["size"] = brush["kind"] == "polygon" ? Json::array({0, 1, 0}) : Json::array({1, 1, 1});
    const long long at = present(a, "index") ? int_arg(a, "index", 0, kLevelMaxBrushes, 0) : -1;
    const std::size_t index =
        (at < 0 || at >= (long long)e.doc.brushes.size()) ? e.doc.brushes.size() : std::size_t(at);
    if (e.doc.brushes.size() >= std::size_t(kLevelMaxBrushes))
        bad("/", "the level has " + std::to_string(e.doc.brushes.size()) + " brushes, the most a document holds.",
            "Split the level into several documents, each on its own LevelGeometry entity.");
    LevelBrush parsed = parse_brush_in(e.doc, brush, index, false, e.path);
    auto added = level_add_brush(e.work, std::move(parsed), at);
    if (!added.ok()) op_failed(added.error());
    return finish_edit(e, Json::object({{"id", e.work.brushes[*added].id}, {"index", *added}}));
}

Json cmd_set_brush(const Json& a) {
    Edit e = begin_edit(a, "level.set_brush");
    const std::string id = string_arg(a, "id", true);
    const int at = level_brush_index(e.doc, id);
    if (at < 0) {
        std::vector<std::string> ids;
        for (const LevelBrush& b : e.doc.brushes) ids.push_back(b.id);
        bad("/id", "there is no brush '" + id + "'.", did_you_mean(id, ids) + " level.info lists the brushes.");
    }
    Json brush = level_doc_to_json(e.doc)["brushes"][std::size_t(at)];
    std::vector<std::string> changedKeys;
    for (const std::string& k : brush_keys()) {
        if (k == "id" || !a.contains(k)) continue;
        if (a[k].is_null())
            brush.erase(k);  // back to the default
        else
            brush[k] = a[k];
        changedKeys.push_back(k);
    }
    if (present(a, "newId")) brush["id"] = a["newId"];
    LevelBrush parsed = parse_brush_in(e.doc, brush, std::size_t(at), true, e.path);
    if (auto r = level_replace_brush(e.work, std::size_t(at), std::move(parsed)); !r.ok()) op_failed(r.error());
    return finish_edit(e, Json::object({{"id", e.work.brushes[std::size_t(at)].id}, {"fields", changedKeys}}));
}

Json cmd_remove_brush(const Json& a) {
    Edit e = begin_edit(a, "level.remove_brush");
    const std::vector<std::size_t> picked = select_arg(a, e.doc);
    const Json removed = brush_ids(e.doc, picked);
    if (auto r = level_remove_brushes(e.work, picked); !r.ok()) op_failed(r.error());
    return finish_edit(e, Json::object({{"removed", removed}, {"count", picked.size()}}));
}

Json cmd_move(const Json& a) {
    Edit e = begin_edit(a, "level.move");
    const std::vector<std::size_t> picked = select_arg(a, e.doc);
    if (!present(a, "translate") && !present(a, "rotate") && !present(a, "scale"))
        bad("/translate", "nothing to do: none of translate, rotate and scale is given.",
            "Pass translate [x, y, z] metres, rotate [pitch, yaw, roll] degrees and/or scale (a number or [x, y, z]).");
    const LevelTransform t = transform_args(a, true);
    if (auto r = level_transform_brushes(e.work, picked, t); !r.ok()) op_failed(r.error());
    return finish_edit(e, Json::object({{"moved", brush_ids(e.doc, picked)}, {"count", picked.size()}}));
}

Json cmd_group(const Json& a) {
    Edit e = begin_edit(a, "level.group");
    const std::string group = string_arg(a, "group", true);
    if (flag(a, "ungroup")) {
        for (const char* k : {"ids", "name", "parent", "visible", "locked"})
            if (present(a, k))
                bad(std::string("/") + k, "cannot be combined with ungroup.", "ungroup only dissolves the group.");
        if (auto r = level_ungroup(e.work, group); !r.ok()) op_failed(r.error());
        return finish_edit(e, Json::object({{"group", group}, {"ungrouped", true}}));
    }
    LevelGroupEdit edit;
    edit.id = group;
    if (present(a, "name")) edit.name = string_arg(a, "name", true);
    if (a.contains("parent")) edit.parent = a["parent"].is_null() ? std::string() : string_arg(a, "parent", true);
    if (present(a, "visible")) edit.visible = flag(a, "visible");
    if (present(a, "locked")) edit.locked = flag(a, "locked");
    std::vector<std::size_t> assign;
    if (present(a, "ids")) {
        auto picked = level_select_brushes(e.doc, strings_arg(a, "ids"));
        if (!picked.ok()) op_failed(picked.error());
        assign = *picked;
    }
    auto created = level_edit_group(e.work, edit, assign);
    if (!created.ok()) op_failed(created.error());
    return finish_edit(e,
                       Json::object({{"group", group}, {"created", *created}, {"assigned", brush_ids(e.doc, assign)}}));
}

Json cmd_set_material(const Json& a) {
    Edit e = begin_edit(a, "level.set_material");
    const std::vector<std::size_t> picked = select_arg(a, e.doc);
    if (!a.contains("slot") || !a["slot"].is_string())
        bad("/slot", "is missing.",
            "Pass the name of a material slot, e.g. \"brick\" (\"\" removes the face entries); level.info lists the "
            "slots.");
    const std::string slot = a["slot"].get<std::string>();
    const std::vector<std::string> faces = strings_arg(a, "faces", 64);
    for (std::size_t i : picked)
        if (auto r = level_assign_face_material(e.work, i, faces, slot); !r.ok()) op_failed(r.error());
    return finish_edit(e, Json::object({{"painted", brush_ids(e.doc, picked)}, {"slot", slot}}));
}

Json cmd_set_materials(const Json& a) {
    Edit e = begin_edit(a, "level.set_materials");
    if (!present(a, "materials") && !present(a, "rename"))
        bad("/materials", "nothing to do: neither materials nor rename is given.",
            "Pass materials {\"brick\": {\"color\": \"#a0522d\"}} to add or change slots, null to remove one, or "
            "rename {\"old\": \"new\"}.");
    Json report = Json::object();
    if (present(a, "rename")) {
        if (!a["rename"].is_object())
            bad("/rename", "must be an object {old: new}, got " + describe_json_value(a["rename"]) + ".",
                "Write {\"brick\": \"wall\"}.");
        for (auto it = a["rename"].begin(); it != a["rename"].end(); ++it) {
            if (!it.value().is_string())
                bad("/rename/" + it.key(), "must be the new name as text.",
                    "Write {\"" + it.key() + "\": \"newName\"}.");
            if (auto r = level_rename_material_slot(e.work, it.key(), it.value().get<std::string>()); !r.ok()) {
                Error err = r.error();
                if (err.message.rfind("/rename", 0) == 0) err.message = "/rename/" + it.key() + err.message.substr(7);
                op_failed(err);
            }
        }
    }
    const std::string replaceWith = string_arg(a, "replaceWith", false);
    if (present(a, "materials")) {
        if (!a["materials"].is_object())
            bad("/materials", "must be an object {slot: fields}, got " + describe_json_value(a["materials"]) + ".",
                "Write {\"brick\": {\"color\": \"#a0522d\", \"metresPerTile\": 2}}.");
        for (auto it = a["materials"].begin(); it != a["materials"].end(); ++it) {
            const std::string name = it.key();
            if (it.value().is_null()) {
                if (auto r = level_remove_material_slot(e.work, name, replaceWith); !r.ok()) {
                    Error err = r.error();
                    op_failed(err);
                }
                continue;
            }
            if (!it.value().is_object())
                bad("/materials/" + name,
                    "must be an object of slot fields or null, got " + describe_json_value(it.value()) + ".",
                    "Write {\"color\": \"#a0522d\"}; the fields are in docs/modeling/MODELING_LEVELS.md.");
            Json dj = level_doc_to_json(e.work);
            Json slot = dj["materials"].contains(name) ? dj["materials"][name] : Json::object();
            for (auto f = it.value().begin(); f != it.value().end(); ++f) {
                if (f.value().is_null())
                    slot.erase(f.key());
                else
                    slot[f.key()] = f.value();
            }
            dj["materials"][name] = slot;
            auto parsed = parse_level_doc(dj, e.path);
            if (!parsed.ok()) {
                std::string msg = parsed.error().message;
                const std::string prefix = e.path + ": ";
                if (msg.rfind(prefix, 0) == 0) msg.erase(0, prefix.size());
                throw CommandError("invalid_argument", msg, parsed.error().hint,
                                   Json::object({{"pointer", msg.substr(0, msg.find(": "))}}));
            }
            const int at = level_material_index(*parsed, name);
            if (auto r = level_set_material_slot(e.work, parsed->materials[std::size_t(at)]); !r.ok())
                op_failed(r.error());
        }
    }
    return finish_edit(e, Json::object({{"materials", e.work.materials.size()}}));
}

Json cmd_clip(const Json& a) {
    Edit e = begin_edit(a, "level.clip");
    const std::string id = string_arg(a, "id", true);
    const int at = level_brush_index(e.doc, id);
    if (at < 0) {
        std::vector<std::string> ids;
        for (const LevelBrush& b : e.doc.brushes) ids.push_back(b.id);
        bad("/id", "there is no brush '" + id + "'.", did_you_mean(id, ids) + " level.info lists the brushes.");
    }
    if (!present(a, "normal"))
        bad("/normal", "is missing.", "Pass the direction the plane faces, e.g. [0, 1, 0] for a horizontal cut.");
    const Vec3 n = vec3_arg(a, "normal", {0, 1, 0});
    float offset = float(number_arg(a, "offset", -1.0e6, 1.0e6, 0.0));
    if (present(a, "point")) {
        if (present(a, "offset"))
            bad("/point", "cannot be given together with offset.", "Pass either a point on the plane or its offset.");
        const Vec3 p = vec3_arg(a, "point", {0, 0, 0});
        offset = n.x * p.x + n.y * p.y + n.z * p.z;
    } else if (!present(a, "offset")) {
        bad("/offset", "is missing.", "Pass `offset` (dot(normal, p) = offset) or a `point` on the plane.");
    }
    const std::string keepName = choice_arg(a, "keep", {"below", "above", "both"}, "below");
    const LevelClipKeep keep = keepName == "above"  ? LevelClipKeep::Above
                               : keepName == "both" ? LevelClipKeep::Both
                                                    : LevelClipKeep::Below;
    auto result = level_clip_brush(e.work, std::size_t(at), n, offset, keep);
    if (!result.ok()) op_failed(result.error());
    return finish_edit(e, Json::object({{"brushes", brush_ids(e.work, *result)}, {"keep", keepName}}));
}

Json cmd_hollow(const Json& a) {
    Edit e = begin_edit(a, "level.hollow");
    const std::string id = string_arg(a, "id", true);
    const int at = level_brush_index(e.doc, id);
    if (at < 0) {
        std::vector<std::string> ids;
        for (const LevelBrush& b : e.doc.brushes) ids.push_back(b.id);
        bad("/id", "there is no brush '" + id + "'.", did_you_mean(id, ids) + " level.info lists the brushes.");
    }
    LevelHollowOptions opt;
    opt.thickness = float(number_arg(a, "thickness", 0.001, 1000.0, 0.25));
    opt.open = strings_arg(a, "open", 6);
    auto made = level_hollow_brush(e.work, std::size_t(at), opt);
    if (!made.ok()) op_failed(made.error());
    return finish_edit(e, Json::object({{"inner", e.work.brushes[*made].id}, {"brush", id}}));
}

Json cmd_mirror(const Json& a) {
    Edit e = begin_edit(a, "level.mirror");
    const std::vector<std::size_t> picked = select_arg(a, e.doc);
    const std::string axisName = choice_arg(a, "axis", {"x", "y", "z"}, "");
    if (axisName.empty())
        bad("/axis", "is missing.", "Pass \"x\", \"y\" or \"z\": the axis the mirror plane is perpendicular to.");
    const int axis = axisName == "x" ? 0 : axisName == "y" ? 1 : 2;
    const float at = float(number_arg(a, "at", -1.0e5, 1.0e5, 0.0));
    const bool copy = flag(a, "keepOriginal", true);
    auto result = level_mirror_brushes(e.work, picked, axis, at, copy);
    if (!result.ok()) op_failed(result.error());
    return finish_edit(e, Json::object({{"brushes", brush_ids(e.work, *result)}, {"copies", copy}}));
}

Json cmd_array(const Json& a) {
    Edit e = begin_edit(a, "level.array");
    const std::vector<std::size_t> picked = select_arg(a, e.doc);
    if (!present(a, "count"))
        bad("/count", "is missing.", "Pass how many copies to add, 1 to " + std::to_string(kLevelMaxArrayCount) + ".");
    const int count = int_arg(a, "count", 1, 1000000, 1);
    const LevelTransform step = transform_args(a, false);
    if (present(a, "intoGroup") && !a["intoGroup"].is_string())
        bad("/intoGroup", "must be a group id as text.", "Write \"row1\".");
    auto result = level_array_brushes(e.work, picked, count, step, string_arg(a, "intoGroup", false));
    if (!result.ok()) op_failed(result.error());
    return finish_edit(e, Json::object({{"brushes", brush_ids(e.work, *result)}, {"count", result->size()}}));
}

// The document a `patch` of restore_patch_of makes when applied to the file as the edit left it.
LevelDoc apply_restore_patch(const std::string& path, const Json& patch) {
    if (!patch.is_object() || !patch.contains("base") || !patch["base"].is_object() || !patch.contains("order") ||
        !patch["order"].is_array() || !patch.contains("brushes") || !patch["brushes"].is_array())
        bad("/patch", "must be {base, order, brushes, expect}, as the `restore` of a level command gives it.",
            "Pass the `restore` result of a level command as it is.");
    if (patch["order"].size() > std::size_t(kLevelMaxBrushes) ||
        patch["brushes"].size() > std::size_t(kLevelMaxBrushes))
        bad("/patch", "lists more brushes than a level holds.",
            "Pass the `restore` result of a level command as it is.");
    const LevelDoc current = load_doc(path);
    if (patch.contains("expect") &&
        (!patch["expect"].is_string() || patch["expect"].get<std::string>() != sha256_hex(canonical_text(current))))
        throw CommandError("failed", path + ": the file is not as the edit left it, so its patch does not fit.",
                           "Something changed the level after that edit: undo the later changes first, or put the "
                           "document back with level.restore {doc} or {text}.");
    const Json currentJson = level_doc_to_json(current);
    std::map<std::string, const Json*> byId;
    for (const Json& b : currentJson["brushes"]) byId[b.value("id", std::string())] = &b;
    std::map<std::string, const Json*> stored;
    for (std::size_t i = 0; i < patch["brushes"].size(); ++i) {
        const Json& b = patch["brushes"][i];
        if (!b.is_object() || !b.contains("id") || !b["id"].is_string())
            bad("/patch/brushes/" + std::to_string(i), "must be a brush with an id.",
                "Pass the `restore` result of a level command as it is.");
        stored[b["id"].get<std::string>()] = &b;
    }
    Json doc = patch["base"];
    Json brushes = Json::array();
    for (std::size_t i = 0; i < patch["order"].size(); ++i) {
        if (!patch["order"][i].is_string())
            bad("/patch/order/" + std::to_string(i), "must be a brush id.",
                "Pass the `restore` result of a level command as it is.");
        const std::string id = patch["order"][i].get<std::string>();
        if (auto it = stored.find(id); it != stored.end()) {
            brushes.push_back(*it->second);
        } else if (auto cur = byId.find(id); cur != byId.end()) {
            brushes.push_back(*cur->second);
        } else {
            throw CommandError("failed", path + ": the brush '" + id + "' of the patch is not in the file.",
                               "Something changed the level after that edit: put the document back with level.restore "
                               "{doc} or {text}.");
        }
    }
    doc["brushes"] = std::move(brushes);
    auto parsed = parse_level_doc(doc, path);
    if (!parsed.ok()) {
        // The merged document has no place in the arguments: point at the patch entry the brush came from (/patch/brushes/I when
        // the patch carries it, else its place in `order`), or at /patch.
        std::string pointer = "/patch";
        const std::string& message = parsed.error().message;
        if (const std::size_t at = message.find("/brushes/"); at != std::string::npos) {
            std::size_t n = 0, end = at + 9;
            while (end < message.size() && message[end] >= '0' && message[end] <= '9' && n < 100000)
                n = n * 10 + std::size_t(message[end++] - '0');
            if (end > at + 9 && n < patch["order"].size()) {
                pointer = "/patch/order/" + std::to_string(n);
                const std::string id = patch["order"][n].get<std::string>();
                for (std::size_t i = 0; i < patch["brushes"].size(); ++i)
                    if (patch["brushes"][i]["id"].get<std::string>() == id)
                        pointer = "/patch/brushes/" + std::to_string(i);
            }
        }
        bad(pointer, "the document this patch makes is not valid: " + message,
            parsed.error().hint.empty() ? "Pass the `restore` result of a level command as it is."
                                        : parsed.error().hint);
    }
    return std::move(*parsed);
}

Json cmd_restore(const Json& a) {
    const std::string path = doc_path(a, "level.restore", false);
    const bool dryRun = flag(a, "dryRun");
    const bool hasDoc = a.contains("doc"), hasText = present(a, "text"), hasPatch = present(a, "patch");
    const int given = int(hasDoc) + int(hasText) + int(hasPatch);
    if (given != 1)
        bad(given == 0 ? "/doc" : (hasPatch ? "/patch" : "/text"),
            given == 0 ? "nothing to restore." : "doc, text and patch cannot be given together.",
            "Pass exactly one of `doc` (the document to write; null deletes the file), `text` (the raw text of the "
            "file) or `patch` (what a level command of a big level returns in `restore`).");
    Json out = Json::object({{"path", path}, {"changed", true}, {"written", !dryRun}, {"dryRun", dryRun}});
    out["restore"] = nullptr;
    if (hasText && !a["text"].is_string())
        bad("/text", "must be text, got " + describe_json_value(a["text"]) + ".", "Pass the file's raw text.");
    LevelDoc doc;
    if (hasDoc && !a["doc"].is_null()) {
        auto parsed = parse_level_doc(a["doc"], path);
        if (!parsed.ok()) throw CommandError("invalid_argument", parsed.error().message, parsed.error().hint);
        doc = std::move(*parsed);
    }
    if (hasPatch) doc = apply_restore_patch(path, a["patch"]);
    if (dryRun) return out;
    const bool deletes = hasDoc && a["doc"].is_null();
    out["restore"] = restore_of_file(path, out, hasText || deletes ? nullptr : &doc);
    if (hasText) {
        if (auto w = fs::write_text(path, a["text"].get<std::string>()); !w.ok())
            failed(path + ": " + w.error().message, w.error().hint);
    } else if (deletes) {
        if (fs::exists(path))
            delete_doc(path);
        else {
            out["changed"] = false;
            out["written"] = false;
        }
    } else {
        save_doc(path, doc);
    }
    return out;
}

// ---- schemas ----
const char* kPathWrite =
    R"("path":{"type":"string","x-fa-path":"write","description":"The level document (*.level.json), inside the project, e.g. assets/levels/hall.level.json."})";
const char* kPathRead =
    R"("path":{"type":"string","x-fa-path":"read","description":"The level document (*.level.json), inside the project, e.g. assets/levels/hall.level.json."})";
const char* kDryRun =
    R"("dryRun":{"type":"boolean","default":false,"description":"Compute and report what would change; write nothing and return no restore."})";
const char* kSelect =
    R"("ids":{"type":"array","items":{"type":"string"},"description":"Ids of the brushes to act on (level.info lists them)."},"group":{"type":"string","description":"A group id: every brush of the group and of its child groups is acted on."})";
const char* kVec3 = R"("type":"array","items":{"type":"number"},"minItems":3,"maxItems":3)";

std::string schema(const std::string& required, const std::string& props, bool read = false) {
    return std::string(R"({"type":"object","additionalProperties":false,"required":[)") + required +
           R"(],"properties":{)" + (read ? kPathRead : kPathWrite) + (props.empty() ? "" : "," + props) +
           (read ? "" : std::string(",") + kDryRun) + "}}";
}

std::string vec3_prop(const char* name, const char* description) {
    return std::string("\"") + name + "\":{" + kVec3 + R"(,"description":")" + description + "\"}";
}

std::string brush_props(bool forSet) {
    const char* idDoc =
        forSet ? "The brush to change (its current id)."
               : "The brush id: 1 to 48 characters of A-Z a-z 0-9 _ - . ; default the next free \\\"b<N>\\\".";
    return std::string("\"id\":{\"type\":\"string\",\"description\":\"") + idDoc + "\"}," +
           R"("name":{"type":["string","null"],"description":"A label of at most 64 characters."},)"
           R"("kind":{"type":"string","enum":["box","wedge","cylinder","stairs","arch","polygon"],"description":"The shape (default box). Wedge: a box with the slope on the +y +z edge; cylinder: sides; stairs: steps; arch: a wall with a doorway; polygon: an outline in params.points extruded by size.y."},)"
           R"("mode":{"type":"string","enum":["add","subtract"],"description":"add builds solid; subtract cuts what the brushes before it in the list made (default add)."},)" +
           vec3_prop("position", "The centre of the bounds in metres, each -100000 to 100000 (default [0, 0, 0]).") +
           "," + vec3_prop("rotation", "[pitch, yaw, roll] in degrees (default [0, 0, 0]).") + "," +
           vec3_prop("size", "The bounds' x, y, z in metres, each 0.01 to 10000 (default [1, 1, 1]); a polygon uses "
                             "[0, height, 0].") +
           "," +
           R"("flip":{"type":["array","null"],"items":{"type":"string","enum":["x","y","z"]},"description":"Axes the brush is mirrored along, before the rotation."},)"
           R"("params":{"type":["object","null"],"description":"The parameters of the kind: sides (cylinder 3..64), steps (stairs 1..128), segments / openingWidth / openingHeight (arch), points ([[x, z], ...] of a polygon, counter-clockwise)."},)"
           R"("corners":{"type":["object","null"],"description":"Box and wedge: the offset of each corner from the bounds, e.g. {\"+x+y-z\": [0, -0.5, 0]}."},)"
           R"("clips":{"type":["array","null"],"items":{"type":"object"},"description":"Planes that cut the brush: [{normal: [x, y, z], offset}] in its local frame; level.clip makes one from a world plane."},)"
           R"("material":{"type":"string","description":"The material slot of every face without its own entry (default \"default\")."},)"
           R"("faceMaterials":{"type":["object","null"],"description":"Per face slot: {\"+y\": \"grass\"}; level.set_material edits it."},)"
           R"("group":{"type":["string","null"],"description":"The group the brush is in (\"\" or null: none)."},)"
           R"("locked":{"type":"boolean","description":"The editor does not edit a locked brush."},)"
           R"("tags":{"type":["array","null"],"items":{"type":"string"},"description":"At most 16 labels such as \"room\" or \"door\"."})";
}

}  // namespace

void register_level_doc_commands(Engine& engine, Engine::Impl& I) {
    (void)engine;
    auto add = [&](const char* name, const char* summary, const std::string& description, const std::string& schemaText,
                   bool readOnly, std::function<Json(const Json&)> fn) {
        I.commands.add({name, summary, description, parse_schema(schemaText), readOnly, "scene"}, std::move(fn));
    };
    const std::string resultText = " Result: {path, changed, written, dryRun, restore, ...}; `restore` is a {command, "
                                   "args} call of level.restore that puts the "
                                   "file back byte for byte (null on dryRun or when nothing changed). An edit that "
                                   "would make the document invalid changes nothing: "
                                   "the error names the JSON pointer of what is wrong.";

    add("level.create", "Write a new level document (*.level.json): an empty level with the \"default\" material slot.",
        "Creates the file the level.* commands edit (docs/modeling/MODELING_LEVELS.md). `cellSize` is the metres of "
        "one column of the "
        "built level (1 to 1024, default 16), `gridSize` the snap of the editor (default 0.25), `texelsPerMetre` the "
        "density of the "
        "lightmap (default 128) and `guides` the jump and reach the level.check tools measure with. It refuses to "
        "replace a file unless "
        "`overwrite` is true. Result: {path, changed, written, dryRun, restore}; restore deletes the new file or puts "
        "the replaced one "
        "back. Example: level.create {\"path\":\"assets/levels/hall.level.json\",\"cellSize\":16}",
        schema(
            "\"path\"",
            R"("cellSize":{"type":"number","minimum":1,"maximum":1024,"default":16,"description":"Metres of one column of the built level."},)"
            R"("gridSize":{"type":"number","minimum":0.001,"maximum":100,"default":0.25,"description":"The editor's snap in metres."},)"
            R"("texelsPerMetre":{"type":"number","minimum":1,"maximum":8192,"default":128,"description":"Lightmap texels per metre."},)"
            R"("guides":{"type":["boolean","object"],"description":"true for the default guides, or {jumpHeight (0..20 m, default 1.2), reach (0..100 m, default 4), and optional height (default 1.8), radius (0.4), stepHeight (0.3), slopeLimit (45) of the body level.check fits}."},)"
            R"("overwrite":{"type":"boolean","default":false,"description":"Replace the file if it exists."})"),
        false, cmd_create);
    add("level.info", "Read a level document: counts, bounds, columns, brushes, slots, groups.",
        "Result: {path, cellSize, gridSize, texelsPerMetre, counts: {brushes, add, subtract, groups, materials}, "
        "bounds: {min, max} "
        "(null for an empty level), cells: {x0, z0, x1, z1, count} (the columns that hold it), materials: [{name, "
        "index, uses}], "
        "groups: [{id, parent, brushes}], brushes: 200 (`limit`, at most 1000) from `offset` as {id, kind, mode, "
        "position, size, material, group} (`group` lists only that group's brushes), brushesMatching, nextOffset (when "
        "more follow), issues: the problems level_doc_issues finds, [] for a good document}. "
        "Example: level.info {\"path\":\"assets/levels/hall.level.json\"}",
        schema(
            "",
            R"("offset":{"type":"integer","minimum":0,"default":0,"description":"The first brush to list (of those that match `group`)."},)"
            R"("limit":{"type":"integer","minimum":1,"maximum":1000,"default":200,"description":"How many brushes to list."},)"
            R"("group":{"type":"string","description":"A group id: list only its brushes and those of its child groups."})",
            true),
        true, cmd_info);
    add("level.add_brush", "Add a brush to a level document.",
        "The brush fields go beside `path` (kind, mode, position, rotation, size, flip, params, corners, clips, "
        "material, faceMaterials, "
        "group, tags); every one is optional (a 1 m add box at the origin). `index` is where it goes in the build "
        "order (default the "
        "end: a subtract brush cuts what comes before it). Numbers are kept to 4 decimals." +
            resultText +
            " Also {id, index}. Example: level.add_brush "
            "{\"path\":\"assets/levels/hall.level.json\",\"position\":[0,1,0],\"size\":[8,2,8]}",
        schema(
            "",
            brush_props(false) +
                R"(,"index":{"type":"integer","minimum":0,"description":"Where the brush goes in the list (default the end)."})"),
        false, cmd_add_brush);
    add("level.set_brush", "Change fields of a brush.",
        "Each field you pass replaces that field of the brush `id` as a whole; null puts it back to its default "
        "(`group: null` takes "
        "it out of its group). `newId` renames it." +
            resultText +
            " Also {id, fields}. Example: level.set_brush "
            "{\"path\":\"assets/levels/hall.level.json\",\"id\":\"b1\",\"size\":[8,3,8]}",
        schema("\"id\"",
               brush_props(true) +
                   R"(,"newId":{"type":"string","description":"A new id for the brush (not used by another)."})"),
        false, cmd_set_brush);
    add("level.remove_brush", "Remove brushes from a level document.",
        "Removes the brushes named by `ids` and/or `group`. The brushes after them keep their order." + resultText +
            " Also {removed, count}. Example: level.remove_brush "
            "{\"path\":\"assets/levels/hall.level.json\",\"ids\":[\"b3\"]}",
        schema("", kSelect), false, cmd_remove_brush);
    add("level.move", "Move, rotate and scale brushes or a group around a pivot.",
        "Moves the brushes named by `ids` and/or `group` as one body: they are scaled and turned around `pivot` "
        "(default the world "
        "origin) and then moved by `translate`. `rotate` is [pitch, yaw, roll] degrees added to each brush's own "
        "rotation. `scale` is "
        "a positive number, or [x, y, z]: a scale that differs per axis needs brushes turned by multiples of 90 "
        "degrees around Y and "
        "no rotation in the same call (otherwise the box would shear); use level.mirror to mirror." +
            resultText +
            " Also {moved, count}. Example: level.move "
            "{\"path\":\"assets/levels/hall.level.json\",\"group\":\"tower\",\"translate\":[0,0,8]}",
        schema(
            "",
            std::string(kSelect) + "," + vec3_prop("translate", "Metres to move by [x, y, z].") + "," +
                vec3_prop("rotate", "[pitch, yaw, roll] degrees to turn by around the pivot.") + "," +
                R"("scale":{"type":["number","array"],"description":"A positive number, or [x, y, z] positive numbers: the factor around the pivot."},)" +
                vec3_prop("pivot", "The point to turn and scale around (default [0, 0, 0]).")),
        false, cmd_move);
    add("level.group", "Make, change or dissolve a group of brushes.",
        "`group` is the group id: it is made if it does not exist. `ids` puts brushes in it, `name`, `parent` (a group "
        "listed before it; "
        "\"\" for none), `visible` and `locked` set its fields. With `ungroup` the group is dissolved: its brushes and "
        "child groups "
        "move up to its parent. To take one brush out of its group use level.set_brush {group: null}." +
            resultText +
            " Also {group, created, assigned}. Example: level.group "
            "{\"path\":\"assets/levels/hall.level.json\",\"group\":\"tower\",\"ids\":[\"b1\",\"b2\"]}",
        schema(
            "\"group\"",
            R"("group":{"type":"string","description":"The group id (1 to 48 characters of A-Z a-z 0-9 _ - .)."},)"
            R"("ids":{"type":"array","items":{"type":"string"},"description":"Brushes to put in the group."},)"
            R"("name":{"type":"string","description":"A label of at most 64 characters."},)"
            R"("parent":{"type":["string","null"],"description":"The id of the parent group, listed before this one; \"\" or null for none."},)"
            R"("visible":{"type":"boolean","description":"The editor draws the group's brushes (the built level always has them all)."},)"
            R"("locked":{"type":"boolean","description":"The editor does not edit the group's brushes."},)"
            R"("ungroup":{"type":"boolean","default":false,"description":"Dissolve the group instead: its brushes and child groups move to its parent."})"),
        false, cmd_group);
    add("level.set_material", "Set the material slot of a brush or of some of its faces.",
        "Paints the brushes named by `ids` and/or `group`. Without `faces` the slot becomes the brush's `material` and "
        "its face entries are cleared. With `faces` (face "
        "keys such as "
        "\"+y\" or \"side2\", or the wildcards \"side\", \"tread\", \"riser\", \"clip\") only those faces get it; an "
        "empty `slot` removes "
        "their entries (they fall back to the brush's material). An unknown face or slot is an error that lists the "
        "valid ones." +
            resultText +
            " Also {painted, slot}. Example: level.set_material "
            "{\"path\":\"assets/levels/hall.level.json\",\"ids\":[\"b1\"],\"faces\":[\"+y\"],\"slot\":\"grass\"}",
        schema(
            "\"slot\"",
            std::string(kSelect) + "," +
                R"("faces":{"type":"array","items":{"type":"string"},"description":"Face keys or wildcards of the brushes (default: the whole brush)."},)"
                R"("slot":{"type":"string","description":"The material slot to use; \"\" removes the entries of `faces`."})"),
        false, cmd_set_material);
    add("level.set_materials", "Edit the material slots of a level document.",
        "`materials` is {slot: fields}: a slot that exists is changed field by field (null puts a field back to its "
        "default), a new "
        "one is added at the end of the table (at most 64). The fields are material (a *.material.json), texture, "
        "color (\"#rrggbb\"), "
        "roughness, metalness, metresPerTile, offset, rotation and scale. A slot given as null is removed: one that "
        "brushes use needs "
        "`replaceWith`, and \"default\" cannot be removed. `rename` is {old: new} and updates the brushes that use the "
        "slot." +
            resultText +
            " Example: level.set_materials "
            "{\"path\":\"assets/levels/"
            "hall.level.json\",\"materials\":{\"brick\":{\"color\":\"#a0522d\",\"metresPerTile\":2}}}",
        schema(
            "",
            R"("materials":{"type":"object","description":"{slot name: fields or null}: change, add or remove slots."},)"
            R"("rename":{"type":"object","description":"{old name: new name}: rename slots; the brushes that use them follow."},)"
            R"("replaceWith":{"type":"string","description":"The slot the faces of a removed slot use instead."})"),
        false, cmd_set_materials);
    add("level.clip", "Cut a brush with a plane.",
        "The plane is dot(normal, p) = offset in world space (or pass `point` on the plane instead of `offset`); "
        "`keep` says which side "
        "stays: \"below\" (dot <= offset, default), \"above\" or \"both\" (two brushes). The cut is a clip plane "
        "stored on the brush "
        "(`clips`, at most 8), exact for every kind of brush, and its face is named clip0, clip1, ... An error says "
        "when the plane "
        "misses the brush or would cut all of it." +
            resultText +
            " Also {brushes}. Example: level.clip "
            "{\"path\":\"assets/levels/hall.level.json\",\"id\":\"b1\",\"normal\":[1,1,0],\"offset\":3}",
        schema(
            "\"id\",\"normal\"",
            R"("id":{"type":"string","description":"The brush to cut."},)" +
                vec3_prop("normal", "The direction the plane faces (any length).") + "," +
                R"("offset":{"type":"number","description":"The plane is dot(normal, p) = offset."},)" +
                vec3_prop("point", "A point on the plane, instead of offset.") + "," +
                R"("keep":{"type":"string","enum":["below","above","both"],"default":"below","description":"The side that stays; both makes two brushes."})"),
        false, cmd_clip);
    add("level.hollow", "Make a room out of a box or a cylinder.",
        "Adds one \"subtract\" brush right after the brush `id`, inset by `thickness` metres on every side (the wall), "
        "with the same "
        "rotation and group. Because a subtract cuts everything before it in the list, the room is also cut out of "
        "earlier brushes "
        "under it. `open` lists sides left without a wall (\"+y\", \"-y\"; a box also \"+x\" \"-x\" \"+z\" \"-z\"). "
        "Only boxes and cylinders without "
        "clips or moved corners: the others are an error that says what to do." +
            resultText +
            " Also {inner, brush}. Example: level.hollow "
            "{\"path\":\"assets/levels/hall.level.json\",\"id\":\"b1\",\"thickness\":0.3,\"open\":[\"+y\"]}",
        schema(
            "\"id\"",
            R"("id":{"type":"string","description":"The brush to hollow."},)"
            R"("thickness":{"type":"number","minimum":0.001,"maximum":1000,"default":0.25,"description":"Metres of wall."},)"
            R"("open":{"type":"array","items":{"type":"string"},"description":"Sides without a wall: +x -x +y -y +z -z."})"),
        false, cmd_hollow);
    add("level.mirror", "Mirror brushes across a plane of the world.",
        "Mirrors the brushes named by `ids` and/or `group` across the plane perpendicular to `axis` at coordinate `at` "
        "(default 0): "
        "their position and rotation are mirrored and their `flip` toggled, so the faces keep their names. With "
        "`keepOriginal` "
        "(default true) the mirrored brushes are copies added at the end with new ids; otherwise they replace the "
        "originals." +
            resultText +
            " Also {brushes, copies}. Example: level.mirror "
            "{\"path\":\"assets/levels/hall.level.json\",\"group\":\"wing\",\"axis\":\"x\"}",
        schema(
            "\"axis\"",
            std::string(kSelect) +
                R"(,"axis":{"type":"string","enum":["x","y","z"],"description":"The axis the mirror plane is perpendicular to."},)"
                R"("at":{"type":"number","default":0,"description":"The coordinate of the plane on that axis, metres."},)"
                R"("keepOriginal":{"type":"boolean","default":true,"description":"Add mirrored copies; false moves the brushes."})"),
        false, cmd_mirror);
    add("level.array", "Repeat brushes with a step.",
        "Adds `count` copies (1 to 256) of the brushes named by `ids` and/or `group`: copy k is each brush moved by k "
        "times `translate`, "
        "turned by k times `rotate` around `pivot` (one axis only) and scaled by `scale` to the power k. Copies are "
        "added at the end "
        "with new ids; `intoGroup` puts them in a group (made if needed). The level may not pass 8192 brushes." +
            resultText +
            " Also {brushes, count}. Example: level.array "
            "{\"path\":\"assets/levels/hall.level.json\",\"ids\":[\"b1\"],\"count\":8,\"translate\":[0,0.2,1]}",
        schema(
            "\"count\"",
            std::string(kSelect) +
                R"(,"count":{"type":"integer","minimum":1,"maximum":256,"description":"How many copies."},)" +
                vec3_prop("translate", "The step's movement in metres per copy.") + "," +
                vec3_prop("rotate", "The step's turn in degrees per copy: [0, 22.5, 0] for a ring.") + "," +
                R"("scale":{"type":["number","array"],"description":"The step's scale per copy (a positive number or [x, y, z])."},)" +
                vec3_prop("pivot", "The point the step turns around (default [0, 0, 0]).") + "," +
                R"("intoGroup":{"type":"string","description":"Put the copies in this group; it is made if it does not exist."})"),
        false, cmd_array);
    add("level.restore", "Put back a level document: run the `restore` another level command returned.",
        "Pass exactly one of `doc` (the whole document to write; null deletes the file), `text` (the raw text of the "
        "file, verbatim: it "
        "brings back a file that did not parse byte for byte) or `patch` (the `restore` of an edit of a level of more "
        "than 64 "
        "brushes carries only the brushes the edit changed, in a `patch`; it fits only the file as that edit left it "
        "and "
        "otherwise fails and changes nothing). Result: {path, changed, written, dryRun, restore} where "
        "`restore` undoes this "
        "restore. Example: level.restore {\"path\":\"assets/levels/hall.level.json\",\"doc\":null}",
        schema(
            "",
            R"("doc":{"type":["object","null"],"description":"The whole document (a factoria.level/1 object) to write, or null to delete the file."},)"
            R"("text":{"type":"string","description":"The raw text to write as the file, verbatim."},)"
            R"("patch":{"type":"object","description":"What a level command returns in `restore` for a big level instead of the whole document: {base, order, brushes, expect}. It fits only the file as that command left it."})"),
        false, cmd_restore);

    // Editing commands declare writes_project even for a dryRun (which writes nothing): a caller that may not write the project
    // cannot call them at all, and resolve_caller_project_path checks the path again at the call.
    declare_command_capabilities(I.commands, {{"level.create", capability_sets::writes_project()},
                                              {"level.info", capability_sets::reads()},
                                              {"level.add_brush", capability_sets::writes_project()},
                                              {"level.set_brush", capability_sets::writes_project()},
                                              {"level.remove_brush", capability_sets::writes_project()},
                                              {"level.move", capability_sets::writes_project()},
                                              {"level.group", capability_sets::writes_project()},
                                              {"level.set_material", capability_sets::writes_project()},
                                              {"level.set_materials", capability_sets::writes_project()},
                                              {"level.clip", capability_sets::writes_project()},
                                              {"level.hollow", capability_sets::writes_project()},
                                              {"level.mirror", capability_sets::writes_project()},
                                              {"level.array", capability_sets::writes_project()},
                                              {"level.restore", capability_sets::writes_project()}});
}

namespace authoring {

Json level_restore_call(const std::string& path, Json& out, const LevelDoc* next) {
    return restore_of_file(path, out, next);
}

}  // namespace authoring

}  // namespace fa
