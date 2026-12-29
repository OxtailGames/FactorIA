// The voxel document commands (M107, docs/modeling/MODELING_VOXELS.md): voxel.create, voxel.info, voxel.check, voxel.set, voxel.box, voxel.sphere,
// voxel.fill, voxel.extrude_face, voxel.mirror, voxel.paint, voxel.boolean, voxel.from_heightmap, voxel.from_model, voxel.set_palette,
// voxel.add_layer, voxel.add_frame, voxel.resize and voxel.restore. They edit a `*.voxel.json` file (engine/scene/include/fa/scene/voxel_doc.h) with
// the edit kernel of voxel_ops.h and write it back in the canonical form of voxel_doc_to_json. Each one takes the document `path`, an
// optional `layer` (index or name) and `frame` (default 0: a write to a layer or frame that does not exist is an error), `dryRun` (compute
// and report, write nothing) and returns {path, changed, restore}: `restore` is a {command, args} call of voxel.restore that puts the
// edit back (the list of changed cells with their previous values for a cell edit, only the changed palette entries for a palette edit,
// the whole previous document when the edit replaces the file). The commands that act on a running VoxelVolume (voxel.get_at, set_at,
// dig...) belong to the runtime; these take a file, those an entity.
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <functional>
#include <map>
#include <set>
#include <span>

#include "authoring_internal.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/strings.h"
#include "fa/scene/gltf_mesh.h"
#include "fa/scene/voxel_doc.h"
#include "fa/scene/voxel_from_model.h"
#include "fa/scene/voxel_ops.h"

namespace fa {

namespace {

constexpr const char* kSuffix = ".voxel.json";
constexpr const char* kExample = "assets/voxels/tree.voxel.json";

Json parse_schema(const char* text) {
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

bool present(const Json& a, const char* key) { return a.contains(key) && !a[key].is_null(); }

bool flag(const Json& a, const char* key, bool dflt = false) {
    if (!present(a, key)) return dflt;
    if (!a[key].is_boolean())
        bad(std::string("/") + key, "must be true or false, got " + describe_json_value(a[key]) + ".",
            "Write true or false.");
    return a[key].get<bool>();
}

// A whole number lo..hi (checked before it is narrowed).
int int_value(const Json& v, const std::string& pointer, long long lo, long long hi) {
    if (!v.is_number_integer())
        bad(pointer, "must be a whole number, got " + describe_json_value(v) + ".",
            "Write an integer from " + std::to_string(lo) + " to " + std::to_string(hi) + ".");
    const long long n = v.get<long long>();
    if (n < lo || n > hi)
        bad(pointer, "is " + std::to_string(n) + ", outside " + std::to_string(lo) + " to " + std::to_string(hi) + ".",
            "Write a value inside that range.");
    return int(n);
}

int int_arg(const Json& a, const char* key, long long lo, long long hi, int dflt) {
    if (!present(a, key)) return dflt;
    return int_value(a[key], std::string("/") + key, lo, hi);
}

double number_arg(const Json& a, const char* key, double lo, double hi, double dflt) {
    if (!present(a, key)) return dflt;
    if (!a[key].is_number())
        bad(std::string("/") + key, "must be a number, got " + describe_json_value(a[key]) + ".",
            "Write a number from " + std::to_string(lo) + " to " + std::to_string(hi) + ".");
    const double v = a[key].get<double>();
    if (!std::isfinite(v) || v < lo || v > hi)
        bad(std::string("/") + key,
            "is " + a[key].dump() + ", outside " + std::to_string(lo) + " to " + std::to_string(hi) + ".",
            "Write a value inside that range.");
    return v;
}

// A palette index 0..255 (`lo` 1 refuses 0 = empty).
std::uint8_t color_arg(const Json& a, const char* key, int lo, int dflt) {
    if (!present(a, key)) {
        if (dflt < 0)
            bad(std::string("/") + key, "is missing.", "Pass the palette index 1 to 255 (0 empties the cell), e.g. 3.");
        return std::uint8_t(dflt);
    }
    return std::uint8_t(int_value(a[key], std::string("/") + key, lo, 255));
}

constexpr long long kCoordLimit = 1LL << 24;

VoxelCoord coord_value(const Json& v, const std::string& pointer) {
    if (!v.is_array() || v.size() != 3)
        bad(pointer, "must be a cell [x, y, z], got " + describe_json_value(v) + ".",
            "Write three whole numbers, e.g. [4, 0, 7].");
    return {int_value(v[0], pointer + "/0", -kCoordLimit, kCoordLimit),
            int_value(v[1], pointer + "/1", -kCoordLimit, kCoordLimit),
            int_value(v[2], pointer + "/2", -kCoordLimit, kCoordLimit)};
}

VoxelCoord coord_arg(const Json& a, const char* key, bool required, VoxelCoord dflt = {}) {
    if (!present(a, key)) {
        if (required) bad(std::string("/") + key, "is missing.", "Pass a cell [x, y, z], e.g. [4, 0, 7].");
        return dflt;
    }
    return coord_value(a[key], std::string("/") + key);
}

std::string choice_arg(const Json& a, const char* key, const std::vector<std::string>& values,
                       const std::string& dflt) {
    if (!present(a, key)) return dflt;
    std::string list;
    for (const std::string& v : values) list += (list.empty() ? "" : ", ") + v;
    if (!a[key].is_string())
        bad(std::string("/") + key, "must be one of " + list + ", got " + describe_json_value(a[key]) + ".",
            "Write one of: " + list + ".");
    const std::string s = a[key].get<std::string>();
    if (std::find(values.begin(), values.end(), s) == values.end())
        bad(std::string("/") + key, "'" + s + "' is not valid.",
            did_you_mean(s, values) + " Choose one of: " + list + ".");
    return s;
}

// A project path argument. A file that is only READ (`forRead`: info, check, `other`, `image`, `model`) needs no capability and refuses an
// absolute path; a file that is WRITTEN goes through resolve_caller_project_path (writeProject); the `path` of a dryRun writes nothing, so
// it needs no writeProject but is judged by the rules of the real call (inside the project, not .git or .factoria/).
std::string project_path(const Json& a, const char* key, const char* command, const char* example,
                         bool forRead = true) {
    if (!present(a, key) || !a[key].is_string() || a[key].get<std::string>().empty())
        bad(std::string("/") + key, "is missing or not a string.",
            std::string("Pass a project path, e.g. \"") + example + "\".");
    const std::string raw = a[key].get<std::string>();
    const std::string pointer = std::string("/") + key;
    if (!forRead) {
        if (!(a.contains("dryRun") && a["dryRun"].is_boolean() && a["dryRun"].get<bool>()))
            return resolve_caller_project_path(raw, command);
        auto judged =
            fs::resolve_for_write(raw, fs::WriteRoot::Project, caller_capabilities().has(Capability::WriteAnywhere));
        if (!judged.ok()) {
            const std::string code(fs::path_error_code(judged.error()));
            throw CommandError(code.empty() ? "invalid_argument" : code, judged.error().message, judged.error().hint);
        }
        return fs::project_spelling(judged.value());
    }
    if (fs::is_absolute(raw))
        bad(pointer, "'" + raw + "' is an absolute path.",
            std::string("Use a path inside the project, e.g. \"") + example + "\".");
    auto norm = fs::normalize_checked(raw);
    if (!norm.ok()) bad(pointer, norm.error().message, norm.error().hint);
    return norm.value();
}

std::string doc_path(const Json& a, const char* command, const char* key = "path", bool forRead = false) {
    const std::string path = project_path(a, key, command, kExample, forRead);
    if (!ends_with(to_lower(path), kSuffix))
        bad(std::string("/") + key, "'" + path + "' is not a " + kSuffix + " file name.",
            std::string("The file name ends in ") + kSuffix + ", e.g. " + kExample + ".");
    return path;
}

Json parse_text(const std::string& path, const std::string& text) {
    auto j = parse_json(text, path);
    if (!j.ok()) throw CommandError("invalid_argument", j.error().message, j.error().hint);
    return j.value();
}

VoxelDoc load_doc(const std::string& path) {
    if (!fs::exists(path))
        throw CommandError("not_found", "Voxel document '" + path + "' does not exist.",
                           "voxel.create {path, size} makes a new one; list the project's voxel files with fs.list.");
    auto text = fs::read_text(path);
    if (!text.ok()) throw CommandError("failed", path + ": " + text.error().message, text.error().hint);
    auto doc = parse_voxel_doc(parse_text(path, *text), path);
    if (!doc.ok())
        throw CommandError("invalid_argument", doc.error().message,
                           doc.error().hint.empty() ? "Fix the file, or rewrite it with voxel.create {overwrite: true}."
                                                    : doc.error().hint);
    return std::move(doc.value());
}

void save_doc(const std::string& path, const VoxelDoc& doc) {
    if (auto w = fs::write_text(path, dump_json(voxel_doc_to_json(doc), JsonFormat{})); !w.ok())
        failed(path + ": " + w.error().message, w.error().hint);
}

[[noreturn]] void op_failed(const Error& e, const std::string& pointer) {
    throw CommandError("invalid_argument", e.message, e.hint,
                       pointer.empty() ? Json(nullptr) : Json::object({{"pointer", pointer}}));
}

// Layer by index or by name; a missing one is an error with the valid ones.
std::size_t layer_arg(const Json& a, const VoxelDoc& doc) {
    if (!present(a, "layer")) return 0;
    std::vector<std::string> names;
    for (const VoxelLayer& l : doc.layers) names.push_back(l.name);
    if (a["layer"].is_string()) {
        const std::string s = a["layer"].get<std::string>();
        for (std::size_t i = 0; i < names.size(); ++i)
            if (names[i] == s) return i;
        bad("/layer", "there is no layer named '" + s + "'.",
            did_you_mean(s, names) + " The layers are: " + join(names, ", ") + ".");
    }
    if (!a["layer"].is_number_integer())
        bad("/layer", "must be a layer index or name, got " + describe_json_value(a["layer"]) + ".",
            "Write 0 for the first layer or its name.");
    const long long n = a["layer"].get<long long>();
    if (n < 0 || n >= (long long)doc.layers.size())
        bad("/layer",
            "layer " + std::to_string(n) + " does not exist; the document has " + std::to_string(doc.layers.size()) +
                " (0 to " + std::to_string(doc.layers.size() - 1) + ").",
            "Use a layer from 0 to " + std::to_string(doc.layers.size() - 1) +
                ", or add one with voxel.add_layer. The layers are: " + join(names, ", ") + ".");
    return std::size_t(n);
}

std::size_t frame_arg(const Json& a, const VoxelDoc& doc, const char* key = "frame") {
    if (!present(a, key)) return 0;
    const std::string ptr = std::string("/") + key;
    if (!a[key].is_number_integer())
        bad(ptr, "must be a frame index, got " + describe_json_value(a[key]) + ".", "Write 0 for the first frame.");
    const long long n = a[key].get<long long>();
    if (n < 0 || n >= (long long)doc.frames.size())
        bad(ptr,
            "frame " + std::to_string(n) + " does not exist; the document has " + std::to_string(doc.frames.size()) +
                " (0 to " + std::to_string(doc.frames.size() - 1) + ").",
            "Use a frame from 0 to " + std::to_string(doc.frames.size() - 1) + ", or add one with voxel.add_frame.");
    return std::size_t(n);
}

// ---- colours and the restore payloads ----

std::string hex_text(VoxelColor c) {
    static const char* digits = "0123456789abcdef";
    std::string s = "#";
    for (std::uint8_t v : {c.r, c.g, c.b}) {
        s += digits[v >> 4];
        s += digits[v & 15];
    }
    if (c.a != 255) {
        s += digits[c.a >> 4];
        s += digits[c.a & 15];
    }
    return s;
}

VoxelColor hex_color(const Json& v, const std::string& pointer) {
    auto digit = [](char ch) {
        return ch >= '0' && ch <= '9'   ? ch - '0'
               : ch >= 'a' && ch <= 'f' ? ch - 'a' + 10
               : ch >= 'A' && ch <= 'F' ? ch - 'A' + 10
                                        : -1;
    };
    const std::string s = v.is_string() ? v.get<std::string>() : std::string();
    bool ok = (s.size() == 7 || s.size() == 9) && s[0] == '#';
    for (std::size_t i = 1; ok && i < s.size(); ++i) ok = digit(s[i]) >= 0;
    if (!ok)
        bad(pointer, "must be a colour \"#rrggbb\" or \"#rrggbbaa\", got " + describe_json_value(v) + ".",
            "Write e.g. \"#c0392b\".");
    auto byte = [&](std::size_t i) { return std::uint8_t(digit(s[i]) * 16 + digit(s[i + 1])); };
    return {byte(1), byte(3), byte(5), s.size() == 9 ? byte(7) : std::uint8_t(255)};
}

Json material_json(const VoxelMaterial& m) {
    return Json::object({{"emissive", m.emissive},
                         {"roughness", m.roughness},
                         {"metalness", m.metalness},
                         {"transparency", m.transparency}});
}

Json restore_call(Json args) { return Json::object({{"command", "voxel.restore"}, {"args", std::move(args)}}); }

// A cell edit that changes more cells than this returns the previous document as its restore instead of the list of cells (a box of 16 M
// cells would be a list of 16 M arrays); the document is small, its cells are run-length coded.
constexpr std::size_t kRestoreCellsMax = 100000;
// A file that does not parse is kept as raw text in the restore of an overwrite up to this size.
constexpr std::size_t kRestoreTextMax = std::size_t{8} << 20;

Json cells_json(std::span<const VoxelChange> changes, bool before) {
    Json arr = Json::array();
    for (const VoxelChange& c : changes)
        arr.push_back(Json::array({c.at.x, c.at.y, c.at.z, int(before ? c.before : c.after)}));
    return arr;
}

// The shared tail of a cell edit: report, and write unless dryRun.
Json finish_cells(const std::string& path, const VoxelDoc& doc, std::size_t layer, std::size_t frame, bool dryRun,
                  const std::vector<VoxelChange>& changes, Json extra = Json::object()) {
    const bool write = !dryRun && !changes.empty();
    if (write) save_doc(path, doc);
    Json out = Json::object({{"path", path},
                             {"layer", layer},
                             {"frame", frame},
                             {"changed", changes.size()},
                             {"written", write},
                             {"dryRun", dryRun}});
    if (dryRun || changes.empty()) {
        out["restore"] = nullptr;
    } else if (changes.size() > kRestoreCellsMax) {
        VoxelDoc prior = doc;
        voxel_apply_changes(prior.grid(frame, layer), changes, true);
        out["restore"] = restore_call(Json::object({{"path", path}, {"doc", voxel_doc_to_json(prior)}}));
    } else {
        out["restore"] = restore_call(
            Json::object({{"path", path}, {"layer", layer}, {"frame", frame}, {"cells", cells_json(changes, true)}}));
    }
    for (auto it = extra.begin(); it != extra.end(); ++it) out[it.key()] = it.value();
    return out;
}

// Loads the document and its target grid, runs `op` on it and reports.
template <class Op>
Json edit_grid(const Json& a, const char* command, Op op) {
    const std::string path = doc_path(a, command);
    const bool dryRun = flag(a, "dryRun");
    VoxelDoc doc = load_doc(path);
    const std::size_t layer = layer_arg(a, doc), frame = frame_arg(a, doc);
    VoxelGrid& grid = doc.grid(frame, layer);
    Json extra = Json::object();
    auto changes = op(doc, grid, extra);
    if (!changes.ok()) op_failed(changes.error(), "");
    return finish_cells(path, doc, layer, frame, dryRun, *changes, std::move(extra));
}

const char* kLayerFrame =
    R"("layer":{"description":"The layer to edit: its index or its name. Default 0 (the first). A layer that does not exist is an error; add one with voxel.add_layer."},
               "frame":{"type":"integer","minimum":0,"default":0,"description":"The animation frame to edit, default 0. A frame that does not exist is an error; add one with voxel.add_frame."},
               "dryRun":{"type":"boolean","default":false,"description":"Compute and report what would change; write nothing and return no restore."})";
const char* kDocPathRead =
    R"("path":{"type":"string","x-fa-path":"read","description":"The voxel document (*.voxel.json), inside the project, e.g. assets/voxels/tree.voxel.json."})";
const char* kDocPath =
    R"("path":{"type":"string","x-fa-path":"write","description":"The voxel document (*.voxel.json), inside the project, e.g. assets/voxels/tree.voxel.json."})";

std::string schema_text(const std::string& required, const std::string& props, bool layerFrame = true,
                        bool dryRun = true, bool readPath = false) {
    return std::string(R"({"type":"object","additionalProperties":false,"required":[)") + required +
           R"(],"properties":{)" + (readPath ? kDocPathRead : kDocPath) + (props.empty() ? "" : "," + props) +
           (layerFrame ? std::string(",") + kLayerFrame
            : !dryRun
                ? std::string()
                : std::string(",") +
                      R"("dryRun":{"type":"boolean","default":false,"description":"Compute and report what would change; write nothing and return no restore."})") +
           "}}";
}

// The restore call of a command that replaces the file `path`: the document it holds now ({doc}), null when it does not exist (restore deletes
// the new file), its raw text when it does not parse ({text}: a corrupt file is exactly what overwrite is for), or null with `restoreSkipped`
// in `out` when that text is over kRestoreTextMax.
Json restore_of_file(const std::string& path, Json& out) {
    if (!fs::exists(path)) return restore_call(Json::object({{"path", path}, {"doc", nullptr}}));
    auto text = fs::read_text(path);
    if (!text.ok()) throw CommandError("failed", path + ": " + text.error().message, text.error().hint);
    if (auto j = parse_json(*text, path); j.ok())
        if (auto d = parse_voxel_doc(j.value(), path); d.ok())
            return restore_call(Json::object({{"path", path}, {"doc", voxel_doc_to_json(*d)}}));
    if (text->size() <= kRestoreTextMax) return restore_call(Json::object({{"path", path}, {"text", *text}}));
    out["restoreSkipped"] = "The old file does not parse and is over " + std::to_string(kRestoreTextMax) +
                            " bytes, so its text is not kept in the restore.";
    return nullptr;
}

void delete_doc(const std::string& path) {
    std::error_code ec;
    fs::remove_file(fs::resolve(path), ec);
    if (ec) failed("Cannot delete '" + path + "': " + ec.message(), "Close whatever has the file open and try again.");
}

std::string side_hint() {
    return "Each side is 1 to " + std::to_string(kVoxelMaxSide) + " cells and the whole grid at most " +
           std::to_string(kVoxelMaxCells) + ".";
}

// ---- the commands ----

Json cmd_create(const Json& a) {
    const std::string path = doc_path(a, "voxel.create");
    const bool overwrite = flag(a, "overwrite"), dryRun = flag(a, "dryRun");
    VoxelCoord size{16, 16, 16};
    if (present(a, "size")) size = coord_value(a["size"], "/size");
    if (!voxel_grid_size_ok(size.x, size.y, size.z))
        bad("/size",
            "[" + std::to_string(size.x) + ", " + std::to_string(size.y) + ", " + std::to_string(size.z) +
                "] is not an allowed grid size.",
            side_hint());
    auto made = make_voxel_doc(size);
    if (!made.ok()) op_failed(made.error(), "/size");
    VoxelDoc doc = std::move(made.value());
    doc.voxelSize = float(number_arg(a, "voxelSize", 0.0001, 1000, kVoxelDefaultSize));
    doc.pivot = present(a, "pivot") ? Vec3{float(coord_arg(a, "pivot", false).x), float(coord_arg(a, "pivot", false).y),
                                           float(coord_arg(a, "pivot", false).z)}
                                    : Vec3{float(size.x / 2), 0, float(size.z / 2)};
    if (present(a, "palette")) {
        if (!a["palette"].is_array() || a["palette"].size() > 255)
            bad("/palette", "must be a list of at most 255 colours, got " + describe_json_value(a["palette"]) + ".",
                "Write [\"#c0392b\", \"#2ecc71\"]: the colours of the palette indices 1, 2, ...");
        for (std::size_t i = 0; i < a["palette"].size(); ++i)
            doc.palette[i + 1] = hex_color(a["palette"][i], "/palette/" + std::to_string(i));
    }
    const bool existed = fs::exists(path);
    if (existed && !overwrite)
        bad("/path", "'" + path + "' already exists.",
            "Pass overwrite: true to replace it, or edit it with the voxel.* commands.");
    Json out = Json::object({{"path", path},
                             {"size", Json::array({size.x, size.y, size.z})},
                             {"changed", 1},
                             {"written", !dryRun},
                             {"dryRun", dryRun}});
    out["restore"] = dryRun ? Json(nullptr) : restore_of_file(path, out);
    if (!dryRun) save_doc(path, doc);
    return out;
}

Json palette_json(const VoxelDoc& doc) {
    Json pal = voxel_doc_to_json(doc)["palette"];
    return pal;
}

Json cmd_info(const Json& a) {
    const std::string path = doc_path(a, "voxel.info", "path", true);
    const VoxelDoc doc = load_doc(path);
    Json layers = Json::array();
    for (std::size_t l = 0; l < doc.layers.size(); ++l) {
        std::size_t filled = 0;
        for (std::size_t f = 0; f < doc.frames.size(); ++f) filled += doc.grid(f, l).filled();
        layers.push_back(Json::object(
            {{"index", l}, {"name", doc.layers[l].name}, {"visible", doc.layers[l].visible}, {"filledCells", filled}}));
    }
    Json frames = Json::array();
    for (std::size_t f = 0; f < doc.frames.size(); ++f)
        frames.push_back(Json::object({{"index", f}, {"duration", doc.frames[f].duration}}));
    std::size_t used[256] = {};
    for (const VoxelGrid& g : doc.grids)
        for (std::uint8_t c : g.cells) ++used[c];
    Json usage = Json::object();
    for (int i = 1; i < 256; ++i)
        if (used[i]) usage[std::to_string(i)] = used[i];
    return Json::object({{"path", path},
                         {"size", Json::array({doc.size.x, doc.size.y, doc.size.z})},
                         {"voxelSize", doc.voxelSize},
                         {"pivot", Json::array({doc.pivot.x, doc.pivot.y, doc.pivot.z})},
                         {"palette", palette_json(doc)},
                         {"layers", layers},
                         {"frames", frames},
                         {"cellsPerPaletteIndex", usage}});
}

Json cmd_check(const Json& a) {
    const std::string path = doc_path(a, "voxel.check", "path", true);
    Json errors = Json::array(), warnings = Json::array();
    if (!fs::exists(path)) {
        errors.push_back(Json::object({{"pointer", ""},
                                       {"message", "The file does not exist."},
                                       {"fix", "voxel.create {path, size} makes it."}}));
        return Json::object({{"ok", false}, {"path", path}, {"errors", errors}, {"warnings", warnings}});
    }
    auto text = fs::read_text(path);
    if (!text.ok()) throw CommandError("failed", path + ": " + text.error().message, text.error().hint);
    auto json = parse_json(*text, path);
    if (!json.ok()) {
        errors.push_back(
            Json::object({{"pointer", ""}, {"message", json.error().message}, {"fix", json.error().hint}}));
    } else if (auto doc = parse_voxel_doc(json.value(), path); !doc.ok()) {
        errors.push_back(Json::object({{"pointer", ""}, {"message", doc.error().message}, {"fix", doc.error().hint}}));
    } else {
        const VoxelDoc& d = *doc;
        std::set<int> undefined;
        std::size_t filled = 0;
        for (std::size_t l = 0; l < d.layers.size(); ++l) {
            std::size_t layerFilled = 0;
            for (std::size_t f = 0; f < d.frames.size(); ++f)
                for (std::uint8_t c : d.grid(f, l).cells)
                    if (c) {
                        ++layerFilled;
                        if (d.palette[c] == VoxelColor{}) undefined.insert(c);
                    }
            filled += layerFilled;
            if (layerFilled == 0)
                warnings.push_back(Json::object({{"pointer", "/layers/" + std::to_string(l)},
                                                 {"message", "Layer '" + d.layers[l].name + "' has no cells."},
                                                 {"fix", "Delete it by hand or draw into it."}}));
        }
        if (filled == 0)
            warnings.push_back(Json::object({{"pointer", "/frames"},
                                             {"message", "The document has no filled cell."},
                                             {"fix", "Draw with voxel.box, voxel.sphere or voxel.set."}}));
        for (int c : undefined)
            warnings.push_back(
                Json::object({{"pointer", "/palette"},
                              {"message", "Cells use palette index " + std::to_string(c) +
                                              ", which has no colour (it draws black)."},
                              {"fix", "voxel.set_palette {colors: {\"" + std::to_string(c) + "\": \"#rrggbb\"}}."}}));
    }
    return Json::object({{"ok", errors.empty()}, {"path", path}, {"errors", errors}, {"warnings", warnings}});
}

Json cmd_replace_color(const Json& a) {
    return edit_grid(a, "voxel.replace_color", [&](VoxelDoc&, VoxelGrid& g, Json&) {
        return voxel_replace_color(g, color_arg(a, "from", 1, -1), color_arg(a, "to", 0, -1));
    });
}

Json cmd_set(const Json& a) {
    return edit_grid(a, "voxel.set", [&](VoxelDoc&, VoxelGrid& grid, Json&) {
        if (!present(a, "cells") || !a["cells"].is_array())
            bad("/cells", "is missing or not a list.",
                "Pass [[x, y, z, color], ...]: color 1 to 255, 0 empties the cell. Or pass `at` and `color` for one "
                "cell.");
        std::vector<VoxelCell> cells;
        cells.reserve(a["cells"].size());
        for (std::size_t i = 0; i < a["cells"].size(); ++i) {
            const Json& c = a["cells"][i];
            const std::string p = "/cells/" + std::to_string(i);
            if (!c.is_array() || c.size() != 4)
                bad(p, "must be [x, y, z, color], got " + describe_json_value(c) + ".", "Write e.g. [3, 0, 2, 5].");
            VoxelCell cell;
            cell.at = {int_value(c[0], p + "/0", -kCoordLimit, kCoordLimit),
                       int_value(c[1], p + "/1", -kCoordLimit, kCoordLimit),
                       int_value(c[2], p + "/2", -kCoordLimit, kCoordLimit)};
            cell.value = std::uint8_t(int_value(c[3], p + "/3", 0, 255));
            cells.push_back(cell);
        }
        return voxel_set(grid, cells);
    });
}

Json cmd_box(const Json& a) {
    return edit_grid(a, "voxel.box", [&](VoxelDoc&, VoxelGrid& g, Json&) {
        return voxel_box(g, coord_arg(a, "from", true), coord_arg(a, "to", true), color_arg(a, "color", 0, -1));
    });
}

Json cmd_sphere(const Json& a) {
    return edit_grid(a, "voxel.sphere", [&](VoxelDoc&, VoxelGrid& g, Json&) {
        return voxel_sphere(g, coord_arg(a, "center", true), int_arg(a, "radius", 0, 512, 1),
                            color_arg(a, "color", 0, -1));
    });
}

Json cmd_fill(const Json& a) {
    return edit_grid(a, "voxel.fill", [&](VoxelDoc&, VoxelGrid& g, Json&) {
        const VoxelCoord at = coord_arg(a, "at", true);
        if (!g.in_bounds(at.x, at.y, at.z))
            bad("/at",
                "[" + std::to_string(at.x) + ", " + std::to_string(at.y) + ", " + std::to_string(at.z) +
                    "] is outside the grid (" + std::to_string(g.sx) + " x " + std::to_string(g.sy) + " x " +
                    std::to_string(g.sz) + ").",
                "Start the fill on a cell inside the grid.");
        return voxel_fill(g, at, color_arg(a, "color", 0, -1));
    });
}

Json cmd_extrude(const Json& a) {
    static const std::vector<std::string> faces{"+x", "-x", "+y", "-y", "+z", "-z"};
    return edit_grid(a, "voxel.extrude_face", [&](VoxelDoc&, VoxelGrid& g, Json&) {
        const std::string f = choice_arg(a, "face", faces, "+y");
        const VoxelFace face = VoxelFace(std::find(faces.begin(), faces.end(), f) - faces.begin());
        return voxel_extrude(g, coord_arg(a, "cell", true), face,
                             int_arg(a, "layers", -kVoxelMaxSide, kVoxelMaxSide, 1), flag(a, "sameColorOnly", true));
    });
}

Json cmd_mirror(const Json& a) {
    static const std::vector<std::string> axes{"x", "y", "z"}, modes{"low_to_high", "high_to_low", "flip"};
    return edit_grid(a, "voxel.mirror", [&](VoxelDoc&, VoxelGrid& g, Json&) {
        const std::string ax = choice_arg(a, "axis", axes, ""), mo = choice_arg(a, "mode", modes, "low_to_high");
        if (ax.empty()) bad("/axis", "is missing.", "Pass \"x\", \"y\" or \"z\".");
        return voxel_mirror(g, VoxelAxis(std::find(axes.begin(), axes.end(), ax) - axes.begin()),
                            VoxelMirrorMode(std::find(modes.begin(), modes.end(), mo) - modes.begin()));
    });
}

Json cmd_paint(const Json& a) {
    static const std::vector<std::string> shapes{"box", "sphere", "cells"};
    return edit_grid(a, "voxel.paint", [&](VoxelDoc&, VoxelGrid& g, Json&) -> Result<std::vector<VoxelChange>> {
        const std::string shape = choice_arg(a, "shape", shapes, "");
        if (shape.empty())
            bad("/shape", "is missing.", "Pass \"box\" (from, to), \"sphere\" (center, radius) or \"cells\" (cells).");
        const std::uint8_t color = color_arg(a, "color", 1, -1), only = color_arg(a, "onlyIndex", 0, 0);
        if (shape == "box")
            return voxel_paint_box(g, coord_arg(a, "from", true), coord_arg(a, "to", true), color, only);
        if (shape == "sphere")
            return voxel_paint_sphere(g, coord_arg(a, "center", true), int_arg(a, "radius", 0, 512, 1), color, only);
        if (!present(a, "cells") || !a["cells"].is_array())
            bad("/cells", "is missing or not a list.", "Pass [[x, y, z], ...].");
        std::vector<VoxelCoord> cells;
        for (std::size_t i = 0; i < a["cells"].size(); ++i)
            cells.push_back(coord_value(a["cells"][i], "/cells/" + std::to_string(i)));
        return voxel_paint_cells(g, cells, color, only);
    });
}

Json cmd_boolean(const Json& a) {
    static const std::vector<std::string> modes{"union", "subtract", "intersect"};
    return edit_grid(a, "voxel.boolean", [&](VoxelDoc&, VoxelGrid& g, Json& extra) {
        const std::string otherPath = doc_path(a, "voxel.boolean", "other", true);
        const std::string mode = choice_arg(a, "mode", modes, "union");
        const VoxelDoc other = load_doc(otherPath);
        const std::size_t of = frame_arg(a, other, "otherFrame");
        extra["other"] = otherPath;
        return voxel_boolean(g, voxel_doc_flatten(other, int(of)), coord_arg(a, "offset", false),
                             VoxelBoolean(std::find(modes.begin(), modes.end(), mode) - modes.begin()));
    });
}

// An import reads other files: within the project's limits, the default ones without a world.
ImportLimits limits_of(const World* world) { return world ? world->import_limits() : ImportLimits{}; }


Json cmd_from_heightmap(const Json& a, const World* world) {
    return edit_grid(a, "voxel.from_heightmap", [&](VoxelDoc& doc, VoxelGrid& g, Json&) {
        const std::string imgPath = project_path(a, "image", "voxel.from_heightmap", "assets/maps/hill.png");
        const int maxHeight = int_arg(a, "maxHeight", 1, kVoxelMaxSide, g.sy);
        std::uint8_t color = 0;
        bool nearest = false;
        if (present(a, "color") && a["color"].is_string()) {
            if (a["color"].get<std::string>() != "nearest")
                bad("/color", "'" + a["color"].get<std::string>() + "' is not valid.",
                    "Write a palette index 1 to 255, or \"nearest\".");
            nearest = true;
        } else {
            color = color_arg(a, "color", 1, 1);
        }
        auto img = load_image(imgPath, limits_of(world));
        if (!img.ok())
            bad("/image", img.error().message,
                img.error().hint.empty() ? "Use a png, jpg, tga or bmp inside the project." : img.error().hint);
        return voxel_from_heightmap(g, *img, maxHeight, color, nearest ? &doc.palette : nullptr);
    });
}

Json cmd_from_model(const Json& a, const World* world) {
    const std::string path = doc_path(a, "voxel.from_model");
    const std::string modelPath = project_path(a, "model", "voxel.from_model", "assets/models/crate.glb");
    const std::string lower = to_lower(modelPath);
    if (!ends_with(lower, ".glb") && !ends_with(lower, ".gltf"))
        bad("/model", "'" + modelPath + "' is not a .glb or .gltf file.",
            "Only glTF models are read; convert other formats with the model import tools first.");
    const bool overwrite = flag(a, "overwrite"), dryRun = flag(a, "dryRun");
    VoxelizeOptions opt;
    if (present(a, "resolution")) opt.resolution = int_arg(a, "resolution", 1, kVoxelMaxSide, 0);
    if (present(a, "voxelSize")) opt.voxelSize = float(number_arg(a, "voxelSize", 1e-6, 1e6, 0));
    if (opt.resolution.has_value() == opt.voxelSize.has_value())
        bad(opt.resolution ? "/voxelSize" : "/resolution", "pass exactly one of `resolution` and `voxelSize`.",
            "resolution = cells along the model's longest side (e.g. 32); voxelSize = the size of one cell in the "
            "model's units.");
    opt.solid = flag(a, "solid", true);
    opt.maxColors = int_arg(a, "maxColors", 1, 255, 255);
    if (fs::exists(path) && !overwrite)
        bad("/path", "'" + path + "' already exists.", "Pass overwrite: true to replace it, or choose another path.");

    auto gltf = read_gltf_mesh(modelPath, limits_of(world));
    if (!gltf.ok()) bad("/model", gltf.error().message, gltf.error().hint);
    MeshData mesh = std::move(gltf->data);
    for (const MeshSubmesh& sm : mesh.submeshes) {
        const std::string& t = sm.material.texture;
        if (t.empty()) continue;
        auto norm = fs::normalize_checked(t);
        if (fs::is_absolute(t) || !norm.ok() || norm.value() != t)
            bad("/model", "the model names the texture '" + t + "', which is not a normalized path inside the project.",
                "Fix the texture path in the model (re-export it with its textures next to it, inside the project).");
    }
    std::map<std::string, std::shared_ptr<const Image>> textures;
    Json warnings = Json::array();  // textures that did not load: their cells take the material colour instead
    for (const std::string& t : voxelize_texture_paths(mesh)) {
        auto img = load_image(t, limits_of(world));
        if (img.ok())
            textures[t] = std::make_shared<const Image>(std::move(img.value()));
        else
            warnings.push_back(
                "The texture '" + t + "' was not loaded (" + img.error().message +
                "); the cells that use it take the material's base colour. " +
                (img.error().hint.empty() ? "Put the texture in the project next to the model." : img.error().hint));
    }
    // A texture inside the file: decode it and give its materials a private key.
    for (std::size_t e = 0; e < gltf->embedded.size(); ++e) {
        const GltfEmbeddedImage& emb = gltf->embedded[e];
        if (!emb.is(MeshMap::BaseColor)) continue;  // the voxels take their colours from the base colour
        bool used = false;  // some submesh of the material that owns this image has no texture file of its own
        for (std::size_t s = 0; s < mesh.submeshes.size() && s < gltf->submeshMaterial.size(); ++s)
            if (gltf->submeshMaterial[s] == emb.material && mesh.submeshes[s].material.texture.empty()) used = true;
        if (!used) continue;
        auto img = decode_image(emb.bytes.data(), emb.bytes.size(), limits_of(world));
        if (!img.ok()) {
            warnings.push_back("The texture embedded in the model (image " + std::to_string(e) + ") was not decoded (" +
                               img.error().message + "); the cells that use it take the material's base colour.");
            continue;
        }
        const std::string key = "embedded:" + std::to_string(e);
        textures[key] = std::make_shared<const Image>(std::move(img.value()));
        for (std::size_t s = 0; s < mesh.submeshes.size() && s < gltf->submeshMaterial.size(); ++s)
            if (gltf->submeshMaterial[s] == emb.material && mesh.submeshes[s].material.texture.empty())
                mesh.submeshes[s].material.texture = key;
    }
    auto input = voxelize_input_from_mesh(mesh, textures);
    if (!input.ok()) bad("/model", input.error().message, input.error().hint);
    auto res = voxelize(*input, opt);
    if (!res.ok()) bad("/model", res.error().message, res.error().hint);

    auto made = make_voxel_doc({res->grid.sx, res->grid.sy, res->grid.sz});
    if (!made.ok()) op_failed(made.error(), "/model");
    VoxelDoc doc = std::move(made.value());
    doc.voxelSize = res->voxelSize;
    doc.pivot = Vec3{float(res->grid.sx / 2), 0, float(res->grid.sz / 2)};
    doc.palette = res->palette;
    doc.grid(0, 0) = res->grid;
    Json notes = Json::object();
    const Json restoreCall = dryRun ? Json(nullptr) : restore_of_file(path, notes);
    if (!dryRun) save_doc(path, doc);
    Json out = Json::object({{"path", path},
                             {"model", modelPath},
                             {"size", Json::array({doc.size.x, doc.size.y, doc.size.z})},
                             {"voxelSize", doc.voxelSize},
                             {"changed", res->stats.filledCells},
                             {"triangles", res->stats.triangles},
                             {"colorsUsed", res->stats.colorsUsed},
                             {"written", !dryRun},
                             {"dryRun", dryRun}});
    out["restore"] = restoreCall;
    if (!warnings.empty()) out["warnings"] = warnings;
    for (auto it = notes.begin(); it != notes.end(); ++it) out[it.key()] = it.value();
    return out;
}

// The palette entries `colors` (index -> colour text) and `materials` (index -> properties) say, as their previous values.
std::size_t apply_palette(VoxelDoc& doc, const Json& colors, const Json& materials, Json& prevColors,
                          Json& prevMaterials) {
    std::size_t changed = 0;
    auto index = [](const std::string& key, const std::string& ptr) {
        int n = 0;
        bool ok = !key.empty() && key.size() <= 3;
        for (char c : key) ok = ok && c >= '0' && c <= '9';
        if (ok) n = std::stoi(key);
        if (!ok || n < 1 || n > 255)
            bad(ptr, "'" + key + "' is not a palette index.",
                "The keys are the palette indices 1 to 255 as text: \"3\". Index 0 is empty and has no colour.");
        return n;
    };
    std::set<int> seenColors, seenMaterials;
    if (!colors.is_null()) {
        if (!colors.is_object())
            bad("/colors", "must be an object {\"<index>\": \"#rrggbb\"}, got " + describe_json_value(colors) + ".",
                "Write {\"1\": \"#c0392b\", \"2\": \"#2ecc71\"}.");
        for (auto it = colors.begin(); it != colors.end(); ++it) {
            const int i = index(it.key(), "/colors/" + it.key());
            if (!seenColors.insert(i).second)
                bad("/colors/" + it.key(),
                    "palette index " + std::to_string(i) + " is given twice (\"" + it.key() +
                        "\" and another spelling of it).",
                    "Write each index once, as plain text: \"" + std::to_string(i) + "\".");
            const VoxelColor c = hex_color(it.value(), "/colors/" + it.key());
            prevColors[it.key()] = hex_text(doc.palette[std::size_t(i)]);
            if (!(doc.palette[std::size_t(i)] == c)) ++changed;
            doc.palette[std::size_t(i)] = c;
        }
    }
    if (!materials.is_null()) {
        if (!materials.is_object())
            bad("/materials",
                "must be an object {\"<index>\": {\"emissive\": 0.5}}, got " + describe_json_value(materials) + ".",
                "Write {\"2\": {\"emissive\": 0.6}}.");
        static const std::vector<std::string> keys{"emissive", "roughness", "metalness", "transparency"};
        for (auto it = materials.begin(); it != materials.end(); ++it) {
            const std::string ptr = "/materials/" + it.key();
            const int i = index(it.key(), ptr);
            if (!seenMaterials.insert(i).second)
                bad(ptr,
                    "palette index " + std::to_string(i) + " is given twice (\"" + it.key() +
                        "\" and another spelling of it).",
                    "Write each index once, as plain text: \"" + std::to_string(i) + "\".");
            if (!it.value().is_object())
                bad(ptr, "must be an object of properties, got " + describe_json_value(it.value()) + ".",
                    "Write {\"emissive\": 0.6}; the properties are emissive, roughness, metalness, transparency (0 to "
                    "1).");
            VoxelMaterial m = doc.materials[std::size_t(i)];
            for (auto p = it.value().begin(); p != it.value().end(); ++p) {
                if (std::find(keys.begin(), keys.end(), p.key()) == keys.end())
                    bad(ptr + "/" + p.key(), "'" + p.key() + "' is not a material property.",
                        did_you_mean(p.key(), keys) +
                            " The properties are: emissive, roughness, metalness, transparency.");
                if (!p.value().is_number() || p.value().get<double>() < 0 || p.value().get<double>() > 1)
                    bad(ptr + "/" + p.key(),
                        "must be a number from 0 to 1, got " + describe_json_value(p.value()) + ".",
                        "Write a value from 0 to 1.");
                const float v = p.value().get<float>();
                (p.key() == "emissive"    ? m.emissive
                 : p.key() == "roughness" ? m.roughness
                 : p.key() == "metalness" ? m.metalness
                                          : m.transparency) = v;
            }
            prevMaterials[it.key()] = material_json(doc.materials[std::size_t(i)]);
            if (!(doc.materials[std::size_t(i)] == m)) ++changed;
            doc.materials[std::size_t(i)] = m;
        }
    }
    return changed;
}

Json cmd_set_palette(const Json& a) {
    const std::string path = doc_path(a, "voxel.set_palette");
    const bool dryRun = flag(a, "dryRun");
    VoxelDoc doc = load_doc(path);
    if (!present(a, "colors") && !present(a, "materials"))
        bad("/colors", "pass `colors`, `materials` or both.",
            "E.g. {\"colors\": {\"1\": \"#c0392b\"}, \"materials\": {\"1\": {\"emissive\": 0.5}}}.");
    Json prevColors = Json::object(), prevMaterials = Json::object();
    const std::size_t changed =
        apply_palette(doc, present(a, "colors") ? a["colors"] : Json(nullptr),
                      present(a, "materials") ? a["materials"] : Json(nullptr), prevColors, prevMaterials);
    const bool write = !dryRun && changed > 0;
    if (write) save_doc(path, doc);
    Json out = Json::object(
        {{"path", path}, {"changed", changed}, {"written", write}, {"dryRun", dryRun}, {"palette", palette_json(doc)}});
    Json args = Json::object({{"path", path}});
    if (!prevColors.empty()) args["colors"] = prevColors;
    if (!prevMaterials.empty()) args["materials"] = prevMaterials;
    out["restore"] = (dryRun || changed == 0) ? Json(nullptr) : restore_call(args);
    return out;
}

void check_doc_cells(const VoxelDoc& doc, std::size_t frames, std::size_t layers, const char* pointer) {
    const std::size_t grid = std::size_t(doc.size.x) * std::size_t(doc.size.y) * std::size_t(doc.size.z);
    if (frames > std::size_t(kVoxelMaxFrames) || layers > std::size_t(kVoxelMaxLayers) ||
        frames * layers * grid > kVoxelDocMaxCells)
        bad(pointer,
            "the document would hold " + std::to_string(frames) + " frames x " + std::to_string(layers) +
                " layers of " + std::to_string(grid) + " cells, over the limits.",
            "A document has at most " + std::to_string(kVoxelMaxFrames) + " frames, " +
                std::to_string(kVoxelMaxLayers) + " layers and " + std::to_string(kVoxelDocMaxCells) +
                " cells in all.");
}

Json cmd_add_layer(const Json& a) {
    const std::string path = doc_path(a, "voxel.add_layer");
    const bool dryRun = flag(a, "dryRun");
    VoxelDoc doc = load_doc(path);
    check_doc_cells(doc, doc.frames.size(), doc.layers.size() + 1, "/path");
    std::string name;
    for (std::size_t n = doc.layers.size() + 1; name.empty(); ++n) {
        const std::string candidate = "Layer " + std::to_string(n);
        bool taken = false;
        for (const VoxelLayer& l : doc.layers) taken = taken || l.name == candidate;
        if (!taken) name = candidate;
    }
    if (present(a, "name")) {
        if (!a["name"].is_string() || a["name"].get<std::string>().empty())
            bad("/name", "must be a non-empty text.", "Write e.g. \"leaves\".");
        name = a["name"].get<std::string>();
    }
    for (const VoxelLayer& l : doc.layers)
        if (l.name == name)
            bad("/name", "a layer named '" + name + "' already exists.",
                "Layer names are unique; choose another name.");
    const int at = int_arg(a, "at", 0, int(doc.layers.size()), int(doc.layers.size()));
    VoxelLayer layer;
    layer.name = name;
    layer.visible = flag(a, "visible", true);
    const std::size_t oldL = doc.layers.size(), newL = oldL + 1;
    std::vector<VoxelGrid> grids;
    grids.reserve(doc.frames.size() * newL);
    for (std::size_t f = 0; f < doc.frames.size(); ++f)
        for (std::size_t l = 0; l < newL; ++l) {
            if (l == std::size_t(at))
                grids.emplace_back(doc.size.x, doc.size.y, doc.size.z);
            else
                grids.push_back(std::move(doc.grids[f * oldL + (l < std::size_t(at) ? l : l - 1)]));
        }
    doc.layers.insert(doc.layers.begin() + at, layer);
    doc.grids = std::move(grids);
    if (!dryRun) save_doc(path, doc);
    Json out = Json::object(
        {{"path", path}, {"layer", at}, {"name", name}, {"changed", 1}, {"written", !dryRun}, {"dryRun", dryRun}});
    out["restore"] = dryRun ? Json(nullptr) : restore_call(Json::object({{"path", path}, {"removeLayer", at}}));
    return out;
}

Json cmd_add_frame(const Json& a) {
    const std::string path = doc_path(a, "voxel.add_frame");
    const bool dryRun = flag(a, "dryRun");
    VoxelDoc doc = load_doc(path);
    check_doc_cells(doc, doc.frames.size() + 1, doc.layers.size(), "/path");
    const int at = int_arg(a, "at", 0, int(doc.frames.size()), int(doc.frames.size()));
    VoxelFrame frame;
    frame.duration = float(number_arg(a, "duration", 0.001, 3600, kVoxelDefaultDuration));
    const std::size_t L = doc.layers.size();
    std::vector<VoxelGrid> fresh;
    if (present(a, "copyFrom")) {
        const std::size_t src = frame_arg(a, doc, "copyFrom");
        for (std::size_t l = 0; l < L; ++l) fresh.push_back(doc.grid(src, l));
    } else {
        for (std::size_t l = 0; l < L; ++l) fresh.emplace_back(doc.size.x, doc.size.y, doc.size.z);
    }
    doc.grids.insert(doc.grids.begin() + std::ptrdiff_t(std::size_t(at) * L), std::make_move_iterator(fresh.begin()),
                     std::make_move_iterator(fresh.end()));
    doc.frames.insert(doc.frames.begin() + at, frame);
    if (!dryRun) save_doc(path, doc);
    Json out = Json::object({{"path", path}, {"frame", at}, {"changed", 1}, {"written", !dryRun}, {"dryRun", dryRun}});
    out["restore"] = dryRun ? Json(nullptr) : restore_call(Json::object({{"path", path}, {"removeFrame", at}}));
    return out;
}

// ---- layer, frame and document settings: voxel.set_layer, set_frame, remove_layer, remove_frame, set_info. The restore of remove_layer and
// remove_frame is the whole previous document ({doc}): a removal drops cells, so only the document puts them back. The restore of set_layer,
// set_frame and set_info is LIGHT: the same command with the old values (an undo stack that holds one per click stays small).

Json light_restore_result(Json out, const char* command, Json args, bool dryRun, bool changed) {
    out["restore"] =
        (dryRun || !changed) ? Json(nullptr) : Json::object({{"command", command}, {"args", std::move(args)}});
    return out;
}

Json doc_restore_result(Json out, const std::string& path, const Json& before, bool dryRun, bool changed) {
    out["restore"] =
        (dryRun || !changed) ? Json(nullptr) : restore_call(Json::object({{"path", path}, {"doc", before}}));
    return out;
}

std::size_t required_layer(const Json& a, const VoxelDoc& doc) {
    if (!present(a, "layer")) bad("/layer", "is missing.", "Pass the layer's index or name; voxel.info lists them.");
    return layer_arg(a, doc);
}

std::size_t required_frame(const Json& a, const VoxelDoc& doc) {
    if (!present(a, "frame")) bad("/frame", "is missing.", "Pass the frame's index; voxel.info lists them.");
    return frame_arg(a, doc);
}

Json cmd_set_layer(const Json& a) {
    const std::string path = doc_path(a, "voxel.set_layer");
    const bool dryRun = flag(a, "dryRun");
    VoxelDoc doc = load_doc(path);
    const std::size_t at = required_layer(a, doc);
    if (!present(a, "name") && !present(a, "visible"))
        bad("/name", "nothing to change: pass `name`, `visible` or both.",
            "E.g. {\"layer\": 0, \"name\": \"trunk\", \"visible\": false}.");
    const Json oldName = doc.layers[at].name;
    const bool oldVisible = doc.layers[at].visible;
    bool changed = false;
    if (present(a, "name")) {
        if (!a["name"].is_string() || a["name"].get<std::string>().empty())
            bad("/name", "must be a non-empty text.", "Write e.g. \"leaves\".");
        const std::string name = a["name"].get<std::string>();
        for (std::size_t i = 0; i < doc.layers.size(); ++i)
            if (i != at && doc.layers[i].name == name)
                bad("/name", "a layer named '" + name + "' already exists (layer " + std::to_string(i) + ").",
                    "Layer names are unique; choose another name.");
        changed = changed || doc.layers[at].name != name;
        doc.layers[at].name = name;
    }
    if (present(a, "visible")) {
        if (!a["visible"].is_boolean())
            bad("/visible", "must be true or false, got " + describe_json_value(a["visible"]) + ".",
                "Write true or false.");
        const bool v = a["visible"].get<bool>();
        changed = changed || doc.layers[at].visible != v;
        doc.layers[at].visible = v;
    }
    const bool write = !dryRun && changed;
    if (write) save_doc(path, doc);
    return light_restore_result(
        Json::object({{"path", path},
                      {"layer", at},
                      {"name", doc.layers[at].name},
                      {"visible", doc.layers[at].visible},
                      {"changed", changed ? 1 : 0},
                      {"written", write},
                      {"dryRun", dryRun}}),
        "voxel.set_layer", Json::object({{"path", path}, {"layer", at}, {"name", oldName}, {"visible", oldVisible}}),
        dryRun, changed);
}

Json cmd_set_frame(const Json& a) {
    const std::string path = doc_path(a, "voxel.set_frame");
    const bool dryRun = flag(a, "dryRun");
    VoxelDoc doc = load_doc(path);
    const std::size_t at = required_frame(a, doc);
    if (!present(a, "duration"))
        bad("/duration", "nothing to change: pass `duration`.", "E.g. {\"frame\": 0, \"duration\": 0.2} (seconds).");
    // The document's parser accepts every duration above 0 up to 3600, so a hand-written 0.0005 must be settable back by a restore.
    const float d = float(number_arg(a, "duration", 0.0, 3600, kVoxelDefaultDuration));
    if (!(d > 0.0f))
        bad("/duration", "is " + a["duration"].dump() + ", it must be above 0 and at most 3600.",
            "Write the seconds the frame shows, e.g. 0.1.");
    const float oldDuration = doc.frames[at].duration;
    const bool changed = doc.frames[at].duration != d;
    doc.frames[at].duration = d;
    const bool write = !dryRun && changed;
    if (write) save_doc(path, doc);
    return light_restore_result(
        Json::object({{"path", path},
                      {"frame", at},
                      {"duration", d},
                      {"changed", changed ? 1 : 0},
                      {"written", write},
                      {"dryRun", dryRun}}),
        "voxel.set_frame", Json::object({{"path", path}, {"frame", at}, {"duration", oldDuration}}), dryRun, changed);
}

// Removes layer or frame `index` (every grid of it), keeping at least one of each.
Json remove_layer_or_frame(const Json& a, bool layer) {
    const char* command = layer ? "voxel.remove_layer" : "voxel.remove_frame";
    const std::string path = doc_path(a, command);
    const bool dryRun = flag(a, "dryRun");
    VoxelDoc doc = load_doc(path);
    const std::size_t count = layer ? doc.layers.size() : doc.frames.size();
    const std::size_t index = layer ? required_layer(a, doc) : required_frame(a, doc);
    if (count < 2)
        bad(layer ? "/layer" : "/frame", std::string("the document has only one ") + (layer ? "layer" : "frame") + ".",
            "A document keeps at least one layer and one frame; add another first, or edit this one.");
    const Json before = voxel_doc_to_json(doc);
    const std::string name = layer ? doc.layers[index].name : std::string();
    const std::size_t L = doc.layers.size();
    std::vector<VoxelGrid> grids;
    for (std::size_t f = 0; f < doc.frames.size(); ++f)
        for (std::size_t l = 0; l < L; ++l)
            if (!((layer && l == index) || (!layer && f == index))) grids.push_back(std::move(doc.grids[f * L + l]));
    if (layer)
        doc.layers.erase(doc.layers.begin() + std::ptrdiff_t(index));
    else
        doc.frames.erase(doc.frames.begin() + std::ptrdiff_t(index));
    doc.grids = std::move(grids);
    if (!dryRun) save_doc(path, doc);
    Json out = Json::object(
        {{"path", path}, {layer ? "layer" : "frame", index}, {"changed", 1}, {"written", !dryRun}, {"dryRun", dryRun}});
    if (layer) out["name"] = name;
    return doc_restore_result(std::move(out), path, before, dryRun, true);
}

Json cmd_remove_layer(const Json& a) { return remove_layer_or_frame(a, true); }
Json cmd_remove_frame(const Json& a) { return remove_layer_or_frame(a, false); }

Json cmd_set_info(const Json& a) {
    const std::string path = doc_path(a, "voxel.set_info");
    const bool dryRun = flag(a, "dryRun");
    VoxelDoc doc = load_doc(path);
    if (!present(a, "voxelSize") && !present(a, "pivot"))
        bad("/voxelSize", "nothing to change: pass `voxelSize`, `pivot` or both.",
            "E.g. {\"voxelSize\": 0.05, \"pivot\": [8, 0, 8]}.");
    const float oldSize = doc.voxelSize;
    const Vec3 oldPivot = doc.pivot;
    bool changed = false;
    if (present(a, "voxelSize")) {
        const float v = float(number_arg(a, "voxelSize", 0.0001, 1000, kVoxelDefaultSize));
        changed = changed || doc.voxelSize != v;
        doc.voxelSize = v;
    }
    if (present(a, "pivot")) {
        const Json& p = a["pivot"];
        if (!p.is_array() || p.size() != 3)
            bad("/pivot", "must be [x, y, z] in cells, got " + describe_json_value(p) + ".", "Write e.g. [8, 0, 8].");
        float v[3];
        for (std::size_t i = 0; i < 3; ++i) {
            if (!p[i].is_number())
                bad("/pivot/" + std::to_string(i), "must be a number, got " + describe_json_value(p[i]) + ".",
                    "Write the pivot in cells, e.g. 8 or 7.5.");
            const double d = p[i].get<double>();
            if (!(d >= -16777216.0 && d <= 16777216.0))
                bad("/pivot/" + std::to_string(i), "is outside -16777216 to 16777216 cells.",
                    "Write a pivot near the model.");
            v[i] = float(d);
        }
        const Vec3 np{v[0], v[1], v[2]};
        changed = changed || doc.pivot.x != np.x || doc.pivot.y != np.y || doc.pivot.z != np.z;
        doc.pivot = np;
    }
    const bool write = !dryRun && changed;
    if (write) save_doc(path, doc);
    return light_restore_result(
        Json::object({{"path", path},
                      {"voxelSize", doc.voxelSize},
                      {"pivot", Json::array({doc.pivot.x, doc.pivot.y, doc.pivot.z})},
                      {"changed", changed ? 1 : 0},
                      {"written", write},
                      {"dryRun", dryRun}}),
        "voxel.set_info",
        Json::object(
            {{"path", path}, {"voxelSize", oldSize}, {"pivot", Json::array({oldPivot.x, oldPivot.y, oldPivot.z})}}),
        dryRun, changed);
}

// voxel.resize: new sizeX/Y/Z for the document; every grid of every layer and frame is cut or padded, the cells kept on the side `anchor` names.
Json cmd_resize(const Json& a) {
    static const std::vector<std::string> sides{"min", "center", "max"};
    static const std::vector<std::string> axes{"x", "y", "z"};
    const std::string path = doc_path(a, "voxel.resize");
    const bool dryRun = flag(a, "dryRun");
    if (!present(a, "size"))
        bad("/size", "is missing.", "Pass the new size in cells [x, y, z], e.g. [24, 32, 24]. " + side_hint());
    const VoxelCoord size = coord_value(a["size"], "/size");
    if (!voxel_grid_size_ok(size.x, size.y, size.z))
        bad("/size",
            "[" + std::to_string(size.x) + ", " + std::to_string(size.y) + ", " + std::to_string(size.z) +
                "] is not an allowed grid size.",
            side_hint());
    std::string anchor[3] = {"min", "min", "min"};
    if (present(a, "anchor")) {
        const Json& an = a["anchor"];
        auto side = [&](const Json& v, const std::string& ptr) {
            if (!v.is_string() || std::find(sides.begin(), sides.end(), v.get<std::string>()) == sides.end())
                bad(ptr, "must be \"min\", \"center\" or \"max\", got " + describe_json_value(v) + ".",
                    v.is_string() ? did_you_mean(v.get<std::string>(), sides)
                                  : "Write the side whose cells stay where they are: min, center or max.");
            return v.get<std::string>();
        };
        if (an.is_string()) {
            for (std::string& s : anchor) s = side(an, "/anchor");
        } else if (an.is_object()) {
            for (auto it = an.begin(); it != an.end(); ++it) {
                const auto axis = std::find(axes.begin(), axes.end(), it.key());
                if (axis == axes.end())
                    bad("/anchor/" + it.key(), "is not an axis.",
                        did_you_mean(it.key(), axes) + " The axes are x, y, z.");
                anchor[axis - axes.begin()] = side(it.value(), "/anchor/" + it.key());
            }
        } else {
            bad("/anchor",
                "must be \"min\", \"center\", \"max\" or {\"x\": ..., \"y\": ..., \"z\": ...}, got " +
                    describe_json_value(an) + ".",
                "Write \"min\" to keep the cells at the low end of each axis, or an object to choose per axis.");
        }
    }
    VoxelDoc doc = load_doc(path);
    const int oldSize[3] = {doc.size.x, doc.size.y, doc.size.z}, newSize[3] = {size.x, size.y, size.z};
    doc.size = size;  // the limits are checked for the new size (a throw drops the document unwritten)
    check_doc_cells(doc, doc.frames.size(), doc.layers.size(), "/size");
    doc.size = {oldSize[0], oldSize[1], oldSize[2]};
    int shift[3];
    for (int i = 0; i < 3; ++i) {
        const int d = newSize[i] - oldSize[i];
        const int floorHalf = d >= 0 ? d / 2 : -((-d + 1) / 2);
        shift[i] = anchor[i] == "min" ? 0 : anchor[i] == "max" ? d : floorHalf;
    }
    Json out = Json::object({{"path", path},
                             {"oldSize", Json::array({oldSize[0], oldSize[1], oldSize[2]})},
                             {"size", Json::array({size.x, size.y, size.z})},
                             {"shift", Json::array({shift[0], shift[1], shift[2]})},
                             {"dryRun", dryRun}});
    if (size == doc.size) {
        out["changed"] = 0;
        out["droppedCells"] = 0;
        out["written"] = false;
        out["restore"] = nullptr;
        return out;
    }
    const Json before = voxel_doc_to_json(doc);
    std::size_t dropped = 0;
    for (VoxelGrid& g : doc.grids) {
        VoxelGrid next(size.x, size.y, size.z);
        for (int y = 0; y < g.sy; ++y)
            for (int z = 0; z < g.sz; ++z)
                for (int x = 0; x < g.sx; ++x) {
                    const std::uint8_t v = g.get(x, y, z);
                    if (!v) continue;
                    if (!next.set(x + shift[0], y + shift[1], z + shift[2], v)) ++dropped;
                }
        g = std::move(next);
    }
    doc.size = size;
    doc.pivot = Vec3{doc.pivot.x + float(shift[0]), doc.pivot.y + float(shift[1]), doc.pivot.z + float(shift[2])};
    if (!dryRun) save_doc(path, doc);
    out["changed"] = 1;
    out["droppedCells"] = dropped;
    out["written"] = !dryRun;
    out["restore"] = dryRun ? Json(nullptr) : restore_call(Json::object({{"path", path}, {"doc", before}}));
    return out;
}

// voxel.restore: exactly one of `doc` (replace the file; null deletes it), `text` (the raw bytes of the file), `cells`, `colors`/`materials`,
// `removeLayer`, `removeFrame`.
Json cmd_restore(const Json& a) {
    const std::string path = doc_path(a, "voxel.restore");
    const bool dryRun = flag(a, "dryRun");
    std::vector<std::string> given;
    for (const char* k : {"doc", "text", "cells", "removeLayer", "removeFrame"})
        if (a.contains(k)) given.push_back(k);
    if (a.contains("colors") || a.contains("materials")) given.push_back(a.contains("colors") ? "colors" : "materials");
    if (given.size() != 1)
        bad(given.empty() ? "/doc" : "/" + given[1],
            given.empty() ? "nothing to restore." : "`" + given[0] + "` and `" + given[1] + "` were both given.",
            "Pass exactly one of `doc`, `text`, `cells`, `colors`/`materials`, `removeLayer` or `removeFrame`: the "
            "`restore` object another voxel command returned.");
    if (a.contains("doc") || a.contains("text")) {
        Json out = Json::object({{"path", path}, {"changed", 1}, {"written", !dryRun}, {"dryRun", dryRun}});
        Json prior = nullptr;
        if (a.contains("text")) {
            if (!a["text"].is_string())
                bad("/text", "must be the text of the file.",
                    "Use the `restore` object another voxel command returned.");
            if (!dryRun) {
                prior = restore_of_file(path, out);
                if (auto w = fs::write_text(path, a["text"].get<std::string>()); !w.ok())
                    failed(path + ": " + w.error().message, w.error().hint);
            }
        } else {
            if (!a["doc"].is_null()) {
                auto parsed = parse_voxel_doc(a["doc"], path);
                if (!parsed.ok()) op_failed(parsed.error(), "/doc");
                if (!dryRun) {
                    prior = restore_of_file(path, out);
                    save_doc(path, *parsed);
                }
            } else if (!dryRun) {
                prior = restore_of_file(path, out);
                if (fs::exists(path)) delete_doc(path);
            }
        }
        out["restore"] = prior;
        return out;
    }
    VoxelDoc doc = load_doc(path);
    if (present(a, "cells")) {
        const std::size_t layer = layer_arg(a, doc), frame = frame_arg(a, doc);
        VoxelGrid& grid = doc.grid(frame, layer);
        if (!a["cells"].is_array())
            bad("/cells", "must be a list [[x, y, z, color], ...].",
                "Use the `restore` of another voxel command as it is.");
        std::vector<VoxelCell> cells;
        for (std::size_t i = 0; i < a["cells"].size(); ++i) {
            const Json& c = a["cells"][i];
            const std::string p = "/cells/" + std::to_string(i);
            if (!c.is_array() || c.size() != 4)
                bad(p, "must be [x, y, z, color].", "Use the `restore` of another voxel command as it is.");
            cells.push_back({{int_value(c[0], p + "/0", -kCoordLimit, kCoordLimit),
                              int_value(c[1], p + "/1", -kCoordLimit, kCoordLimit),
                              int_value(c[2], p + "/2", -kCoordLimit, kCoordLimit)},
                             std::uint8_t(int_value(c[3], p + "/3", 0, 255))});
        }
        auto changes = voxel_set(grid, cells);
        if (!changes.ok()) op_failed(changes.error(), "/cells");
        Json out = finish_cells(path, doc, layer, frame, dryRun, *changes);
        return out;
    }
    if (present(a, "colors") || present(a, "materials")) {
        Json prevColors = Json::object(), prevMaterials = Json::object();
        const std::size_t changed =
            apply_palette(doc, present(a, "colors") ? a["colors"] : Json(nullptr),
                          present(a, "materials") ? a["materials"] : Json(nullptr), prevColors, prevMaterials);
        if (!dryRun && changed) save_doc(path, doc);
        Json out = Json::object(
            {{"path", path}, {"changed", changed}, {"written", !dryRun && changed > 0}, {"dryRun", dryRun}});
        Json args = Json::object({{"path", path}});
        if (!prevColors.empty()) args["colors"] = prevColors;
        if (!prevMaterials.empty()) args["materials"] = prevMaterials;
        out["restore"] = (dryRun || changed == 0) ? Json(nullptr) : restore_call(args);
        return out;
    }
    const bool layer = present(a, "removeLayer");
    if (layer || present(a, "removeFrame")) {
        const char* key = layer ? "removeLayer" : "removeFrame";
        const std::size_t count = layer ? doc.layers.size() : doc.frames.size();
        if (count < 2)
            bad(std::string("/") + key, std::string("the document has only one ") + (layer ? "layer" : "frame") + ".",
                "A document keeps at least one layer and one frame.");
        const int index = int_value(a[key], std::string("/") + key, 0, int(count) - 1);
        const Json before = voxel_doc_to_json(doc);
        const std::size_t L = doc.layers.size();
        std::vector<VoxelGrid> grids;
        for (std::size_t f = 0; f < doc.frames.size(); ++f)
            for (std::size_t l = 0; l < L; ++l)
                if (!((layer && l == std::size_t(index)) || (!layer && f == std::size_t(index))))
                    grids.push_back(std::move(doc.grids[f * L + l]));
        if (layer)
            doc.layers.erase(doc.layers.begin() + index);
        else
            doc.frames.erase(doc.frames.begin() + index);
        doc.grids = std::move(grids);
        if (!dryRun) save_doc(path, doc);
        Json out = Json::object({{"path", path}, {"changed", 1}, {"written", !dryRun}, {"dryRun", dryRun}});
        out["restore"] = dryRun ? Json(nullptr) : restore_call(Json::object({{"path", path}, {"doc", before}}));
        return out;
    }
    bad("/doc", "nothing to restore: pass one of `doc`, `cells`, `colors`/`materials`, `removeLayer` or `removeFrame`.",
        "Run the `restore` object another voxel command returned.");
}

}  // namespace

void register_voxel_commands(CommandRegistry& registry, const World* world) {
    auto add = [&](const char* name, const char* summary, const char* description, const std::string& schema,
                   bool readOnly, std::function<Json(const Json&)> fn) {
        registry.add({name, summary, description, parse_schema(schema.c_str()), readOnly, "scene"}, std::move(fn));
    };
    const std::string colorProp =
        R"("color":{"type":"integer","minimum":0,"maximum":255,"description":"The palette index to write: 1 to 255 is the colour palette[index], 0 empties the cells."})";
    const std::string restoreText =
        " Result: {path, layer, frame, changed (cells that changed), written, dryRun, restore}; `restore` is a "
        "{command, args} call of "
        "voxel.restore with the previous value of every changed cell (null on dryRun or when nothing changed); an edit "
        "of more than 100000 cells returns the previous document instead ({doc}, run-length coded and compact).";

    add("voxel.create", "Write a new voxel document (*.voxel.json): an empty grid, one layer and one frame.",
        "Creates the model file the voxel commands edit (docs/modeling/MODELING_VOXELS.md): `size` cells x, y, z (each "
        "1 to "
        "1024, at most 16777216 "
        "in all; +Y is up), `voxelSize` world units per cell (default 0.1), `pivot` in cells (default the middle of "
        "the base) and an "
        "optional `palette` of colours for the indices 1, 2, ... It refuses to replace a file unless `overwrite` is "
        "true. Result: {path, "
        "size, changed, written, dryRun, restore}; restore deletes the new file or puts the replaced document back. "
        "Example: voxel.create "
        "{\"path\":\"assets/voxels/tree.voxel.json\",\"size\":[16,24,16],\"palette\":[\"#5d4037\",\"#2e7d32\"]}",
        R"({"type":"object","additionalProperties":false,"required":["path"],"properties":{)" + std::string(kDocPath) +
            R"(,
           "size":{"type":"array","items":{"type":"integer","minimum":1,"maximum":1024},"minItems":3,"maxItems":3,"default":[16,16,16],"description":"Cells along x, y, z. Each 1 to 1024 and at most 16777216 cells in all."},
           "voxelSize":{"type":"number","default":0.1,"description":"World units of one cell side, 0.0001 to 1000."},
           "pivot":{"type":"array","items":{"type":"integer"},"minItems":3,"maxItems":3,"description":"Where the model's origin sits, in cells. Default the middle of the base [sx/2, 0, sz/2]."},
           "palette":{"type":"array","items":{"type":"string"},"maxItems":255,"description":"Colours of the palette indices 1, 2, ...: \"#rrggbb\" or \"#rrggbbaa\"."},
           "overwrite":{"type":"boolean","default":false,"description":"Replace the file if it exists."},
           "dryRun":{"type":"boolean","default":false,"description":"Only report what would be written."}}})",
        false, cmd_create);
    add("voxel.info", "Read a voxel document: size, palette, layers, frames and how many cells use each colour.",
        "Result: {path, size, voxelSize, pivot, palette, layers: [{index, name, visible, filledCells}], frames: "
        "[{index, duration}], "
        "cellsPerPaletteIndex}. Example: voxel.info {\"path\":\"assets/voxels/tree.voxel.json\"}",
        schema_text("\"path\"", "", false, false, true), true, cmd_info);
    add("voxel.check", "Check a voxel document and list its problems with the fix.",
        "Result: {ok, path, errors: [{pointer, message, fix}], warnings}. Errors are what the game's parser refuses; "
        "warnings are cells that "
        "use a palette index with no colour, empty layers and an empty document. Example: voxel.check "
        "{\"path\":\"assets/voxels/tree.voxel.json\"}",
        schema_text("\"path\"", "", false, false, true), true, cmd_check);
    add("voxel.set", "Write a list of cells of a voxel document.",
        ("Each cell is [x, y, z, color]: color 1 to 255 sets the palette index, 0 removes the cell. A cell outside the "
         "grid is skipped; a "
         "cell listed twice ends with the last value." +
         restoreText +
         " Example: voxel.set {\"path\":\"assets/voxels/tree.voxel.json\",\"cells\":[[3,0,2,1],[3,1,2,1]]}")
            .c_str(),
        schema_text(
            "\"path\",\"cells\"",
            R"("cells":{"type":"array","items":{"type":"array","items":{"type":"integer"},"minItems":4,"maxItems":4},"description":"The cells to write: [[x, y, z, color], ...]. Color 0 removes the cell."})"),
        false, cmd_set);
    add("voxel.replace_color", "Change every cell of one palette index to another index (0 removes them).",
        ("Every cell of the layer and frame holding `from` gets `to`." + restoreText +
         " Example: voxel.replace_color {\"path\":\"assets/voxels/tree.voxel.json\",\"from\":2,\"to\":5}")
            .c_str(),
        schema_text(
            "\"path\",\"from\",\"to\"",
            R"("from":{"type":"integer","minimum":1,"maximum":255,"description":"The palette index to replace."},"to":{"type":"integer","minimum":0,"maximum":255,"description":"The palette index to write; 0 removes the cells."})"),
        false, cmd_replace_color);
    add("voxel.box", "Fill the box between two cells (both inclusive) with a colour.",
        ("Corners in any order; the part outside the grid is skipped. Color 0 erases the box." + restoreText +
         " Example: voxel.box "
         "{\"path\":\"assets/voxels/tree.voxel.json\",\"from\":[0,0,0],\"to\":[15,0,15],\"color\":2}")
            .c_str(),
        schema_text(
            "\"path\",\"from\",\"to\",\"color\"",
            R"("from":{"type":"array","items":{"type":"integer"},"minItems":3,"maxItems":3,"description":"One corner cell [x, y, z]."},"to":{"type":"array","items":{"type":"integer"},"minItems":3,"maxItems":3,"description":"The opposite corner cell [x, y, z]."},)" +
                colorProp),
        false, cmd_box);
    add("voxel.sphere", "Fill the cells within a radius of a centre cell with a colour.",
        ("A cell is in when its squared distance from the centre is at most radius squared; radius 0 is the centre "
         "cell." +
         restoreText +
         " Example: voxel.sphere "
         "{\"path\":\"assets/voxels/tree.voxel.json\",\"center\":[8,16,8],\"radius\":5,\"color\":3}")
            .c_str(),
        schema_text(
            "\"path\",\"center\",\"color\"",
            R"("center":{"type":"array","items":{"type":"integer"},"minItems":3,"maxItems":3,"description":"The centre cell [x, y, z]."},"radius":{"type":"integer","minimum":0,"maximum":512,"default":1,"description":"Radius in cells."},)" +
                colorProp),
        false, cmd_sphere);
    add("voxel.fill", "Flood fill: recolour the connected cells that hold the same value as the start cell.",
        ("The region is the cells 6-connected to `at` with the same value (empty cells count), bounded by the grid. "
         "Nothing changes when "
         "the colour is already that value." +
         restoreText + " Example: voxel.fill {\"path\":\"assets/voxels/tree.voxel.json\",\"at\":[4,0,4],\"color\":5}")
            .c_str(),
        schema_text(
            "\"path\",\"at\",\"color\"",
            R"("at":{"type":"array","items":{"type":"integer"},"minItems":3,"maxItems":3,"description":"The start cell [x, y, z], inside the grid."},)" +
                colorProp),
        false, cmd_fill);
    add("voxel.extrude_face", "Push out or cut in the connected face of a filled cell (the face tool).",
        ("`cell` must be filled with its `face` exposed. The region is the connected cells of that face (same colour "
         "only with "
         "sameColorOnly, the default). layers > 0 adds that many layers outwards, layers < 0 removes the region and "
         "|layers| - 1 layers behind it." +
         restoreText +
         " Example: voxel.extrude_face "
         "{\"path\":\"assets/voxels/tree.voxel.json\",\"cell\":[4,2,4],\"face\":\"+y\",\"layers\":3}")
            .c_str(),
        schema_text(
            "\"path\",\"cell\"",
            R"("cell":{"type":"array","items":{"type":"integer"},"minItems":3,"maxItems":3,"description":"A filled cell [x, y, z] on the face."},"face":{"type":"string","enum":["+x","-x","+y","-y","+z","-z"],"default":"+y","description":"Which face of the cell: its outward direction. +y is up."},"layers":{"type":"integer","default":1,"description":"Layers to add (positive) or to cut (negative); 0 does nothing."},"sameColorOnly":{"type":"boolean","default":true,"description":"Only the connected cells of the same colour; false takes any colour."})"),
        false, cmd_extrude);
    add("voxel.mirror", "Mirror a layer along an axis: copy one half onto the other, or flip it.",
        ("`mode` low_to_high copies the low coordinates onto the high ones (the middle plane of an odd side stays), "
         "high_to_low the other way, flip swaps the halves." +
         restoreText + " Example: voxel.mirror {\"path\":\"assets/voxels/tree.voxel.json\",\"axis\":\"x\"}")
            .c_str(),
        schema_text(
            "\"path\",\"axis\"",
            R"("axis":{"type":"string","enum":["x","y","z"],"description":"The axis to mirror along."},"mode":{"type":"string","enum":["low_to_high","high_to_low","flip"],"default":"low_to_high","description":"Which half is copied, or flip."})"),
        false, cmd_mirror);
    add("voxel.paint", "Recolour filled cells (never adds a cell) inside a box, a sphere or a list of cells.",
        ("`shape` box (from, to), sphere (center, radius) or cells (cells). `onlyIndex` limits it to the cells that "
         "hold that palette index." +
         restoreText +
         " Example: voxel.paint "
         "{\"path\":\"assets/voxels/"
         "tree.voxel.json\",\"shape\":\"sphere\",\"center\":[8,16,8],\"radius\":6,\"color\":4,\"onlyIndex\":3}")
            .c_str(),
        schema_text(
            "\"path\",\"shape\",\"color\"",
            R"("shape":{"type":"string","enum":["box","sphere","cells"],"description":"Where to paint."},"from":{"type":"array","items":{"type":"integer"},"minItems":3,"maxItems":3,"description":"box: one corner [x, y, z]."},"to":{"type":"array","items":{"type":"integer"},"minItems":3,"maxItems":3,"description":"box: the opposite corner."},"center":{"type":"array","items":{"type":"integer"},"minItems":3,"maxItems":3,"description":"sphere: the centre cell."},"radius":{"type":"integer","minimum":0,"maximum":512,"default":1,"description":"sphere: radius in cells."},"cells":{"type":"array","items":{"type":"array","items":{"type":"integer"},"minItems":3,"maxItems":3},"description":"cells: [[x, y, z], ...]."},"color":{"type":"integer","minimum":1,"maximum":255,"description":"The palette index to paint."},"onlyIndex":{"type":"integer","minimum":0,"maximum":255,"default":0,"description":"Paint only the cells holding this index; 0 = every filled cell."})"),
        false, cmd_paint);
    add("voxel.boolean", "Combine another voxel document into a layer: union, subtract or intersect.",
        ("The other document's frame (its visible layers flattened) is placed with its cell (0,0,0) at `offset`. "
         "union: its filled cells overwrite; subtract: they empty "
         "the cells; intersect: only the cells under its filled ones stay. Palette indices are copied as they are, so "
         "use the same palette." +
         restoreText +
         " Example: voxel.boolean "
         "{\"path\":\"assets/voxels/tree.voxel.json\",\"other\":\"assets/voxels/leaf.voxel.json\",\"offset\":[4,10,4]}")
            .c_str(),
        schema_text(
            "\"path\",\"other\"",
            R"("other":{"type":"string","x-fa-path":"read","description":"The other voxel document (*.voxel.json)."},"otherFrame":{"type":"integer","minimum":0,"default":0,"description":"Which frame of the other document."},"offset":{"type":"array","items":{"type":"integer"},"minItems":3,"maxItems":3,"default":[0,0,0],"description":"Where its cell (0,0,0) lands in this document."},"mode":{"type":"string","enum":["union","subtract","intersect"],"default":"union","description":"How the two combine."})"),
        false, cmd_boolean);
    add("voxel.from_heightmap", "Raise columns from a picture: brighter pixels make taller columns.",
        ("Pixel (x, y) is the column x, z = y (the top row of the picture is z = 0). Height = luminance / 255 x "
         "maxHeight cells; the covered columns are replaced. `color` is a palette index, or \"nearest\" for the "
         "palette colour closest to the pixel." +
         restoreText +
         " Example: voxel.from_heightmap "
         "{\"path\":\"assets/voxels/hill.voxel.json\",\"image\":\"assets/maps/hill.png\",\"maxHeight\":12,\"color\":2}")
            .c_str(),
        schema_text(
            "\"path\",\"image\"",
            R"("image":{"type":"string","x-fa-path":"read","description":"The picture (png, jpg, tga, bmp), a project path."},"maxHeight":{"type":"integer","minimum":1,"maximum":1024,"description":"Cells of a white pixel. Default the grid's height."},"color":{"description":"A palette index 1 to 255 (default 1), or \"nearest\" for the palette colour nearest to each pixel."})"),
        false, [world](const Json& a) { return cmd_from_heightmap(a, world); });
    add("voxel.from_model", "Voxelise a glTF model into a new voxel document, with its colours.",
        "Reads a .glb or .gltf (vertex colours, material colours and base textures), fills the cells its triangles "
        "touch and, with `solid`, "
        "its inside; colours are reduced to at most `maxColors` palette entries. Pass exactly one of `resolution` "
        "(cells along the longest side) "
        "and `voxelSize` (a cell in the model's units). The document gets one layer and one frame and its pivot at the "
        "middle of the base. "
        "Refuses to replace a file unless `overwrite`. Result: {path, model, size, voxelSize, changed (filled cells), "
        "triangles, colorsUsed, "
        "written, dryRun, restore, warnings (optional: textures that did not load, whose cells take the material's "
        "base colour)}. Example: voxel.from_model "
        "{\"path\":\"assets/voxels/crate.voxel.json\",\"model\":\"assets/models/crate.glb\",\"resolution\":32}",
        R"({"type":"object","additionalProperties":false,"required":["path","model"],"properties":{)" +
            std::string(kDocPath) + R"(,
           "model":{"type":"string","x-fa-path":"read","description":"The model to voxelise (.glb or .gltf), a project path."},
           "resolution":{"type":"integer","minimum":1,"maximum":1024,"description":"Cells along the model's longest side. Give this or voxelSize."},
           "voxelSize":{"type":"number","description":"Size of one cell in the model's units. Give this or resolution."},
           "solid":{"type":"boolean","default":true,"description":"Fill the inside too (a model with holes leaks); false keeps the shell."},
           "maxColors":{"type":"integer","minimum":1,"maximum":255,"default":255,"description":"At most this many palette colours."},
           "overwrite":{"type":"boolean","default":false,"description":"Replace the file if it exists."},
           "dryRun":{"type":"boolean","default":false,"description":"Voxelise and report; write nothing."}}})",
        false, [world](const Json& a) { return cmd_from_model(a, world); });
    add("voxel.set_palette",
        "Set palette colours and colour properties (emissive, roughness, metalness, transparency).",
        "`colors` maps a palette index (text \"1\" to \"255\") to \"#rrggbb\" or \"#rrggbbaa\"; `materials` maps an "
        "index to the properties to change "
        "(0 to 1 each). Result: {path, changed (entries that differ now), written, dryRun, palette, restore}; restore "
        "holds the previous values of the entries named. "
        "Example: voxel.set_palette "
        "{\"path\":\"assets/voxels/"
        "tree.voxel.json\",\"colors\":{\"1\":\"#5d4037\"},\"materials\":{\"2\":{\"emissive\":0.6}}}",
        schema_text(
            "\"path\"",
            R"("colors":{"type":"object","additionalProperties":{"type":"string"},"description":"Palette index (as text) -> colour \"#rrggbb\" or \"#rrggbbaa\"."},"materials":{"type":"object","additionalProperties":{"type":"object"},"description":"Palette index (as text) -> {emissive, roughness, metalness, transparency}, each 0 to 1; only the keys given change."})",
            false),
        false, cmd_set_palette);
    add("voxel.add_layer", "Add an empty layer to a voxel document (in every frame).",
        "`name` (unique; default \"Layer N\"), `at` the position (default last; later layers draw over earlier ones). "
        "Result: {path, layer, name, changed, written, dryRun, restore}. "
        "Example: voxel.add_layer {\"path\":\"assets/voxels/tree.voxel.json\",\"name\":\"leaves\"}",
        schema_text(
            "\"path\"",
            R"("name":{"type":"string","description":"The layer's name, unique in the document."},"at":{"type":"integer","minimum":0,"description":"Position of the new layer. Default last."},"visible":{"type":"boolean","default":true,"description":"Whether the layer shows."})",
            false),
        false, cmd_add_layer);
    add("voxel.add_frame", "Add an animation frame to a voxel document: empty, or a copy of another frame.",
        "`copyFrom` copies the cells of that frame; `at` the position (default last); `duration` seconds. Result: "
        "{path, frame, changed, written, dryRun, restore}. "
        "Example: voxel.add_frame {\"path\":\"assets/voxels/tree.voxel.json\",\"copyFrom\":0,\"duration\":0.2}",
        schema_text(
            "\"path\"",
            R"("copyFrom":{"type":"integer","minimum":0,"description":"A frame to copy. Omit for an empty frame."},"at":{"type":"integer","minimum":0,"description":"Position of the new frame. Default last."},"duration":{"type":"number","default":0.1,"description":"Seconds the frame shows, 0.001 to 3600."})",
            false),
        false, cmd_add_frame);
    add("voxel.set_layer", "Rename a layer of a voxel document or show or hide it.",
        "`layer` is an index or a name; `name` (unique, not empty) and `visible` are each optional but one is needed. "
        "Result: {path, layer, name, visible, changed, written, dryRun, restore}; restore is a light one: "
        "{command: \"voxel.set_layer\", args} with the previous name and visibility. "
        "Example: voxel.set_layer {\"path\":\"assets/voxels/tree.voxel.json\",\"layer\":\"leaves\",\"visible\":false}",
        schema_text(
            "\"path\",\"layer\"",
            R"("layer":{"description":"The layer's index or name."},"name":{"type":"string","description":"The new name, unique in the document."},"visible":{"type":"boolean","description":"Whether the layer shows."})",
            false),
        false, cmd_set_layer);
    add("voxel.set_frame", "Change the duration of an animation frame of a voxel document.",
        "`frame` is the index, `duration` the seconds it shows (above 0, up to 3600). Result: {path, frame, duration, "
        "changed, "
        "written, dryRun, restore}; restore is {command: \"voxel.set_frame\", args} with the previous duration. "
        "Example: voxel.set_frame {\"path\":\"assets/voxels/tree.voxel.json\",\"frame\":1,\"duration\":0.2}",
        schema_text(
            "\"path\",\"frame\",\"duration\"",
            R"("frame":{"type":"integer","minimum":0,"description":"The frame's index."},"duration":{"type":"number","description":"Seconds the frame shows, above 0 to 3600."})",
            false),
        false, cmd_set_frame);
    add("voxel.remove_layer", "Remove a layer (with its cells in every frame) from a voxel document.",
        "`layer` is an index or a name. The last layer cannot be removed. Result: {path, layer, name, changed, "
        "written, dryRun, "
        "restore}; restore holds the whole previous document ({doc}), so undoing brings the layer back with its cells "
        "and position. "
        "Example: voxel.remove_layer {\"path\":\"assets/voxels/tree.voxel.json\",\"layer\":\"fruit\"}",
        schema_text("\"path\",\"layer\"", R"("layer":{"description":"The layer's index or name."})", false), false,
        cmd_remove_layer);
    add("voxel.remove_frame", "Remove an animation frame (with its cells in every layer) from a voxel document.",
        "`frame` is the index. The last frame cannot be removed. Result: {path, frame, changed, written, dryRun, "
        "restore}; restore "
        "holds the whole previous document ({doc}), so undoing brings the frame back with its cells and position. "
        "Example: voxel.remove_frame {\"path\":\"assets/voxels/tree.voxel.json\",\"frame\":1}",
        schema_text("\"path\",\"frame\"",
                    R"("frame":{"type":"integer","minimum":0,"description":"The frame's index."})", false),
        false, cmd_remove_frame);
    add("voxel.set_info", "Change the voxel size or the pivot of a voxel document.",
        "`voxelSize` is the world units of one cell side (0.0001 to 1000); `pivot` is where the model's origin sits, "
        "in cells "
        "[x, y, z] (numbers, not only whole). The cells do not move. One of them is needed. Result: {path, voxelSize, "
        "pivot, "
        "changed, written, dryRun, restore}; restore is {command: \"voxel.set_info\", args} with the previous "
        "voxelSize and pivot. "
        "Example: voxel.set_info {\"path\":\"assets/voxels/tree.voxel.json\",\"voxelSize\":0.05,\"pivot\":[8,0,8]}",
        schema_text(
            "\"path\"",
            R"("voxelSize":{"type":"number","description":"World units of one cell side, 0.0001 to 1000."},"pivot":{"type":"array","items":{"type":"number"},"minItems":3,"maxItems":3,"description":"Where the model's origin sits, in cells [x, y, z]."})",
            false),
        false, cmd_set_info);
    add("voxel.resize",
        "Change the size of a voxel document: cut or pad every layer and frame, keeping the cells on a side.",
        "`size` is the new [x, y, z] in cells (each 1 to 1024, at most 16777216 in all; the whole document at most "
        "67108864 cells). `anchor` says which side keeps its cells: \"min\" (default; the cells stay at the low end, "
        "the new space is added or cut at the high end), \"center\" or \"max\", for all three axes or per axis "
        "{\"y\":\"max\"}. A cell that falls outside the new grid is dropped (counted in droppedCells). The pivot "
        "moves by the same shift as the cells, so the model keeps its place around its origin. Applies to every layer "
        "and frame. Result: {path, oldSize, size, shift, changed (1, or 0 when the size is the same), droppedCells, "
        "written, dryRun, restore}; restore holds the whole previous document ({doc}). Example: voxel.resize "
        "{\"path\":\"assets/voxels/tree.voxel.json\",\"size\":[16,32,16],\"anchor\":{\"y\":\"min\",\"x\":\"center\","
        "\"z\":\"center\"}}",
        schema_text(
            "\"path\",\"size\"",
            R"("size":{"type":"array","items":{"type":"integer","minimum":1,"maximum":1024},"minItems":3,"maxItems":3,"description":"The new size in cells [x, y, z]. Each 1 to 1024 and at most 16777216 cells in all."},"anchor":{"description":"Which side keeps its cells: \"min\" (default), \"center\" or \"max\", for all axes, or an object {\"x\":..., \"y\":..., \"z\":...} with the axes to change from min."})",
            false),
        false, cmd_resize);
    add("voxel.restore", "Put back a voxel document edit: run the `restore` another voxel command returned.",
        "Pass exactly one of: `doc` (the whole document to write; null deletes the file), `text` (the raw bytes of the "
        "file, kept when an overwrite replaced a file that did not parse), `cells` ([[x, y, z, color], ...] with "
        "`layer` and `frame`), "
        "`colors` / `materials` (palette entries as voxel.set_palette takes them), `removeLayer` or `removeFrame` (an "
        "index). The file is written in "
        "its canonical form: a hand-written file comes back with the same cells and settings, re-serialized, not "
        "byte for byte. Result: {path, changed, written, dryRun, restore} where `restore` undoes this restore. "
        "Example: voxel.restore {\"path\":\"assets/voxels/tree.voxel.json\",\"cells\":[[3,0,2,0]]}",
        schema_text(
            "\"path\"",
            R"("text":{"type":"string","description":"The raw text to write as the file, verbatim."},"doc":{"description":"The whole document (a factoria.voxel/1 object) to write, or null to delete the file."},"cells":{"type":"array","items":{"type":"array","items":{"type":"integer"},"minItems":4,"maxItems":4},"description":"Cells to put back: [[x, y, z, color], ...]."},"colors":{"type":"object","description":"Palette colours to put back (index as text -> colour)."},"materials":{"type":"object","description":"Palette material properties to put back (index as text -> properties)."},"removeLayer":{"type":"integer","minimum":0,"description":"Remove this layer (undo of voxel.add_layer)."},"removeFrame":{"type":"integer","minimum":0,"description":"Remove this frame (undo of voxel.add_frame)."})"),
        false, cmd_restore);

    // Declared for what they do by default (a dry run, or the file's own checks); a call that writes a file asks for writeProject itself
    // (resolve_caller_project_path), so `dryRun` needs none.
    declare_command_capabilities(registry, {{"voxel.create", capability_sets::changes_state()},
                                              {"voxel.info", capability_sets::reads()},
                                              {"voxel.check", capability_sets::reads()},
                                              {"voxel.set", capability_sets::changes_state()},
                                              {"voxel.replace_color", capability_sets::changes_state()},
                                              {"voxel.box", capability_sets::changes_state()},
                                              {"voxel.sphere", capability_sets::changes_state()},
                                              {"voxel.fill", capability_sets::changes_state()},
                                              {"voxel.extrude_face", capability_sets::changes_state()},
                                              {"voxel.mirror", capability_sets::changes_state()},
                                              {"voxel.paint", capability_sets::changes_state()},
                                              {"voxel.boolean", capability_sets::changes_state()},
                                              {"voxel.from_heightmap", capability_sets::changes_state()},
                                              {"voxel.from_model", capability_sets::changes_state()},
                                              {"voxel.set_palette", capability_sets::changes_state()},
                                              {"voxel.add_layer", capability_sets::changes_state()},
                                              {"voxel.add_frame", capability_sets::changes_state()},
                                              {"voxel.resize", capability_sets::changes_state()},
                                              {"voxel.set_layer", capability_sets::changes_state()},
                                              {"voxel.set_frame", capability_sets::changes_state()},
                                              {"voxel.remove_layer", capability_sets::changes_state()},
                                              {"voxel.remove_frame", capability_sets::changes_state()},
                                              {"voxel.set_info", capability_sets::changes_state()},
                                              {"voxel.restore", capability_sets::changes_state()}});
}

}  // namespace fa
