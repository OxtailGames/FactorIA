#include "map_read_common.h"

#include <algorithm>
#include <cctype>
#include <cmath>
#include <format>

#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/scene/tilemap.h"

namespace fa::maps {

const char* orientation_name(Orientation o) {
    switch (o) {
        case Orientation::Orthogonal: return "orthogonal";
        case Orientation::Isometric: return "isometric";
        case Orientation::Staggered: return "staggered";
        case Orientation::Hexagonal: return "hexagonal";
    }
    return "orthogonal";
}

const char* property_type_name(PropertyType t) {
    switch (t) {
        case PropertyType::String: return "string";
        case PropertyType::Int: return "int";
        case PropertyType::Float: return "float";
        case PropertyType::Bool: return "bool";
        case PropertyType::Color: return "color";
        case PropertyType::File: return "file";
        case PropertyType::Object: return "object";
        case PropertyType::Enum: return "enum";
        case PropertyType::Array: return "array";
        case PropertyType::Class: return "class";
    }
    return "string";
}

std::string MapWarning::to_string() const {
    std::string where = file;
    if (line > 0) where += std::format(":{}:{}", line, column);
    if (!pointer.empty()) where += " at " + pointer;
    std::string out = where.empty() ? message : where + ": " + message;
    if (!hint.empty()) out += " (hint: " + hint + ")";
    return out;
}

const MapTile* MapTileset::find_tile(int id) const {
    auto it = std::lower_bound(tiles.begin(), tiles.end(), id, [](const MapTile& t, int v) { return t.id < v; });
    return it != tiles.end() && it->id == id ? &*it : nullptr;
}

const MapTileset* MapModel::tileset_of(std::int32_t tile) const {
    if (tile <= 0) return nullptr;
    const std::int64_t gid = tile & kTileIndexMask;
    auto it = std::upper_bound(tilesets.begin(), tilesets.end(), gid,
                               [](std::int64_t v, const MapTileset& t) { return v < t.firstGid; });
    if (it == tilesets.begin()) return nullptr;
    --it;
    return gid < std::int64_t(it->firstGid) + it->tileCount ? &*it : nullptr;
}

const MapLayer* MapModel::find_layer(std::string_view n) const {
    for (const auto& l : layers)
        if (l.name == n) return &l;
    return nullptr;
}

Result<std::vector<MapModel>> read_map_file(std::string_view path, const MapReadOptions& options) {
    const std::string ext = detail::lower_extension(path);
    if (ext == ".ldtk") return read_ldtk_project(path, options);
    if (ext == ".tmx" || ext == ".tmj" || ext == ".json") {
        auto m = read_tiled_map(path, options);
        if (!m.ok()) return m.error();
        std::vector<MapModel> out;
        out.push_back(std::move(*m));
        return out;
    }
    return Error{
        std::format("{}: maps in '{}' files are not supported", path, ext.empty() ? "extensionless" : ext),
        "Use .ldtk (LDtk) or .tmx / .tmj (Tiled); tilesets (.tsx, .tsj) are read through the map that names them."};
}

}  // namespace fa::maps

namespace fa::maps::detail {

// ---- Paths ------------------------------------------------------------------------------------------------------

bool is_absolute_path(std::string_view p) {
    if (p.empty()) return false;
    if (p[0] == '/' || p[0] == '\\') return true;
    return p.size() >= 2 && ((p[0] >= 'a' && p[0] <= 'z') || (p[0] >= 'A' && p[0] <= 'Z')) && p[1] == ':';
}

std::string normalize_path(std::string_view path) {
    std::string s(path);
    std::replace(s.begin(), s.end(), '\\', '/');
    std::string prefix;
    std::size_t at = 0;
    if (s.size() >= 2 && s[1] == ':' && std::isalpha(static_cast<unsigned char>(s[0]))) {
        prefix = s.substr(0, 2);
        at = 2;
    }
    // A UNC path (\\host\\share\\a.tmx) keeps its two leading slashes: it is the map's own path, never a reference.
    const bool unc = at == 0 && s.size() > 2 && s[0] == '/' && s[1] == '/' && s[2] != '/';
    if (unc) {
        prefix = "/";
        at = 1;
    }
    const bool absolute = at < s.size() && s[at] == '/';
    if (absolute) prefix += "/";
    std::vector<std::string> parts;
    while (at <= s.size()) {
        const std::size_t end = std::min(s.find('/', at), s.size());
        std::string seg = s.substr(at, end - at);
        if (seg.empty() || seg == ".") {
        } else if (seg == "..") {
            if (!parts.empty() && parts.back() != "..")
                parts.pop_back();
            else if (!absolute)
                parts.push_back("..");
        } else {
            parts.push_back(std::move(seg));
        }
        at = end + 1;
    }
    std::string out = prefix;
    for (std::size_t i = 0; i < parts.size(); ++i) {
        if (i) out += '/';
        out += parts[i];
    }
    return out;
}

std::string dir_of(std::string_view path) {
    std::string s = normalize_path(path);
    const std::size_t slash = s.rfind('/');
    if (slash == std::string::npos) return {};
    if (slash == 0) return "/";
    if (slash == 1 && s[0] == '/') return s;  // the root of a UNC path: "//host"
    return s.substr(0, slash);
}

std::string join_path(std::string_view dir, std::string_view rel) {
    if (dir.empty()) return normalize_path(rel);
    return normalize_path(std::string(dir) + "/" + std::string(rel));
}

std::string file_stem(std::string_view path) {
    std::string s = normalize_path(path);
    const std::size_t slash = s.rfind('/');
    if (slash != std::string::npos) s = s.substr(slash + 1);
    const std::size_t dot = s.rfind('.');
    return dot == std::string::npos || dot == 0 ? s : s.substr(0, dot);
}

std::string lower_extension(std::string_view path) {
    const std::size_t slash = path.find_last_of("/\\");
    const std::string_view name = slash == std::string_view::npos ? path : path.substr(slash + 1);
    const std::size_t dot = name.rfind('.');
    if (dot == std::string_view::npos) return {};
    std::string ext(name.substr(dot));
    for (char& c : ext) c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
    return ext;
}

namespace {
bool iequals_prefix(std::string_view s, std::string_view prefix) {
    if (s.size() < prefix.size()) return false;
    for (std::size_t i = 0; i < prefix.size(); ++i)
        if (std::tolower(static_cast<unsigned char>(s[i])) != std::tolower(static_cast<unsigned char>(prefix[i])))
            return false;
    return true;
}
}  // namespace

bool path_inside(std::string_view p, std::string_view root) {
    if (root.empty()) return !(p == ".." || p.starts_with("../")) && !is_absolute_path(p);
    if (root == "/") return !p.empty() && p[0] == '/';
    if (p.size() == root.size()) return iequals_prefix(p, root);
    return p.size() > root.size() && p[root.size()] == '/' && iequals_prefix(p, root);
}

// ---- Ctx --------------------------------------------------------------------------------------------------------

Ctx::Ctx(const MapReadOptions& options, MapModel& model, std::string mapFile)
    : opt_(options), model_(model), mapFile_(std::move(mapFile)) {
    root_ = normalize_path(options.rootDir.empty() ? dir_of(mapFile_) : options.rootDir);
}

namespace {
std::string location(const Where& at) {
    std::string w = at.file;
    if (at.line > 0) w += std::format(":{}:{}", at.line, at.column);
    if (!at.pointer.empty()) w += " at " + at.pointer;
    return w;
}
constexpr std::size_t kMaxWarnings = 500;
}  // namespace

void Ctx::warn(const Where& at, std::string message, std::string hint) {
    auto& w = model_.warnings;
    if (w.size() > kMaxWarnings) return;
    if (w.size() == kMaxWarnings) {
        w.push_back({at.file,
                     0,
                     0,
                     {},
                     std::format("more than {} warnings: the rest are not listed", kMaxWarnings),
                     "Fix the first ones and read the map again."});
        return;
    }
    w.push_back({at.file, at.line, at.column, at.pointer, std::move(message), std::move(hint)});
}

Error Ctx::error(const Where& at, const std::string& message, const std::string& hint) const {
    return Error{location(at) + ": " + message, hint};
}

std::string Ctx::resolve(std::string_view fromFile, std::string_view ref, const Where& at, const char* what) {
    if (ref.empty()) return {};
    if (ref.find('\0') != std::string_view::npos || ref.find("://") != std::string_view::npos ||
        is_absolute_path(ref)) {
        warn(at, std::format("{} '{}' is an absolute path or a URL, so it is not opened", what, ref),
             "Use a path relative to the map file, inside the project.");
        return {};
    }
    const std::string full = join_path(dir_of(fromFile), ref);
    if (!path_inside(full, root_)) {
        warn(at, std::format("{} '{}' leaves the project folder, so it is not opened", what, ref),
             "Move the file inside the project (or pass the project folder as the root of the import).");
        return {};
    }
    return full;
}

Result<std::string> Ctx::read(const std::string& path, const Where& at) {
    if (++b_->files > opt_.mapLimits.maxFiles)
        return error(at, std::format("the map names more than {} files", opt_.mapLimits.maxFiles),
                     "A map references a handful of tilesets: the file is damaged or hostile.");
    Result<std::string> text = Error{};
    if (opt_.readFile) {
        text = opt_.readFile(path);
    } else {
        const std::int64_t size = fs::file_size(path);
        if (size > 0 && static_cast<std::uint64_t>(size) > opt_.limits.maxFileBytes) {
            auto fit = check_import_limit(opt_.limits, ImportLimit::FileBytes, static_cast<std::uint64_t>(size), path);
            return fit.error();
        }
        text = fs::read_text(path);
    }
    if (!text.ok())
        return Error{
            error(at, std::format("cannot read '{}': {}", path, text.error().message), text.error().hint).message,
            "Check that the file exists next to the map and is not open elsewhere."};
    if (text->size() > opt_.limits.maxFileBytes) {
        auto fit = check_import_limit(opt_.limits, ImportLimit::FileBytes, text->size(), path);
        return fit.error();
    }
    return text;
}

Result<void> Ctx::count_properties(std::uint64_t n, const Where& at) {
    b_->props += n;
    if (b_->props > opt_.mapLimits.maxProperties)
        return error(at, std::format("more than {} custom properties", opt_.mapLimits.maxProperties),
                     "The file is damaged or hostile: a map has a few hundred properties at most.");
    return {};
}
void Ctx::uncount_properties(std::uint64_t n) { b_->props -= std::min(n, b_->props); }
Result<void> Ctx::count_objects(std::uint64_t n, const Where& at) {
    b_->objects += n;
    if (b_->objects > opt_.mapLimits.maxObjects)
        return error(at, std::format("more than {} objects", opt_.mapLimits.maxObjects),
                     "Split the map: an object layer this large is not a level.");
    return {};
}
Result<void> Ctx::count_cells(std::uint64_t n, const Where& at) {
    b_->cells += n;
    if (b_->cells > opt_.mapLimits.maxTotalCells)
        return error(at, std::format("the layers hold more than {} cells together", opt_.mapLimits.maxTotalCells),
                     "Split the map into smaller maps, or remove layers.");
    return {};
}

Result<void> Ctx::count_copies(std::uint64_t n, const Where& at) {
    b_->copies += n;
    if (b_->copies > opt_.mapLimits.maxTilesetCopies)
        return error(
            at, std::format("the levels together copy more than {} tileset entries", opt_.mapLimits.maxTilesetCopies),
            "Read fewer levels at once (the 'levels' option), or remove tilesets and tile data the project does not "
            "use.");
    return {};
}

// ---- JSON -------------------------------------------------------------------------------------------------------

const Json* jfind(const Json& obj, const char* key) {
    if (!obj.is_object()) return nullptr;
    auto it = obj.find(key);
    return it == obj.end() ? nullptr : &*it;
}

int to_int_clamped(double v) {
    if (std::isnan(v)) return 0;
    if (v >= 2147483647.0) return 2147483647;
    if (v <= -2147483648.0) return -2147483647 - 1;
    return static_cast<int>(v);
}

double jnum(const Json& obj, const char* key, double def) {
    const Json* v = jfind(obj, key);
    return v && v->is_number() ? v->get<double>() : def;
}
int jint(const Json& obj, const char* key, int def) {
    const Json* v = jfind(obj, key);
    return v && v->is_number() ? to_int_clamped(v->get<double>()) : def;
}
bool jbool(const Json& obj, const char* key, bool def) {
    const Json* v = jfind(obj, key);
    return v && v->is_boolean() ? v->get<bool>() : def;
}
std::string jstr(const Json& obj, const char* key, std::string def) {
    const Json* v = jfind(obj, key);
    return v && v->is_string() ? v->get<std::string>() : def;
}

// ---- Properties -------------------------------------------------------------------------------------------------

std::string normalize_tiled_color(std::string_view c) {
    std::string s(c);
    if (s.empty()) return s;
    if (s[0] != '#') s.insert(s.begin(), '#');
    for (char& ch : s) ch = static_cast<char>(std::tolower(static_cast<unsigned char>(ch)));
    if (s.size() == 9) return "#" + s.substr(3) + s.substr(1, 2);  // #aarrggbb -> #rrggbbaa
    return s;
}

int json_depth(const Json& v, int cap) {
    if (cap <= 0) return 0;
    if (!v.is_structured()) return 0;
    int deepest = 0;
    for (const auto& child : v) deepest = std::max(deepest, json_depth(child, cap - 1));
    return 1 + deepest;
}

namespace {

PropertyType infer_type(const Json& v) {
    if (v.is_boolean()) return PropertyType::Bool;
    if (v.is_number_integer()) return PropertyType::Int;
    if (v.is_number()) return PropertyType::Float;
    if (v.is_array()) return PropertyType::Array;
    if (v.is_object()) return PropertyType::Class;
    return PropertyType::String;
}

}  // namespace

Result<void> parse_tiled_properties(Ctx& ctx, const Json& node, const char* key, const Where& at, MapProperties& out) {
    const Json* list = jfind(node, key);
    if (!list) return {};
    const int maxDepth = ctx.lim().maxPropertyDepth;
    auto add = [&](const std::string& name, const std::string& typeName, const std::string& propType, const Json& value,
                   const std::string& pointer) -> Result<void> {
        Where here = at;
        here.pointer = pointer;
        if (auto c = ctx.count_properties(1, here); !c.ok()) return c.error();
        MapProperty p;
        p.name = name;
        p.value = value;
        if (json_depth(value, maxDepth + 1) > maxDepth) {
            ctx.warn(here, std::format("property '{}' nests deeper than {} levels, so it is left out", name, maxDepth),
                     "Flatten the class or list.");
            return {};
        }
        if (typeName == "int")
            p.type = PropertyType::Int;
        else if (typeName == "float")
            p.type = PropertyType::Float;
        else if (typeName == "bool")
            p.type = PropertyType::Bool;
        else if (typeName == "color") {
            p.type = PropertyType::Color;
            if (value.is_string()) p.value = normalize_tiled_color(value.get<std::string>());
        } else if (typeName == "file")
            p.type = PropertyType::File;
        else if (typeName == "object")
            p.type = PropertyType::Object;
        else if (typeName == "class")
            p.type = PropertyType::Class;
        else if (typeName.empty() || typeName == "string")
            p.type = infer_type(value) == PropertyType::String || typeName == "string" ? PropertyType::String
                                                                                       : infer_type(value);
        else {
            ctx.warn(here,
                     std::format("property '{}' has the unknown type '{}', read as {}", name, typeName,
                                 property_type_name(infer_type(value))),
                     "Known types: string, int, float, bool, color, file, object, class.");
            p.type = infer_type(value);
        }
        if (!propType.empty()) {
            p.typeName = propType;
            if (p.type == PropertyType::String || p.type == PropertyType::Int) p.type = PropertyType::Enum;
        }
        if (value.is_array()) p.type = PropertyType::Array;
        out.push_back(std::move(p));
        return {};
    };
    if (list->is_array()) {
        std::size_t i = 0;
        for (const Json& item : *list) {
            const std::string pointer = std::format("{}/{}/{}", at.pointer, key, i++);
            if (!item.is_object() || !item.contains("name")) {
                Where here = at;
                here.pointer = pointer;
                ctx.warn(here, "a property without a name is left out", "Every property has a name and a value.");
                continue;
            }
            static const Json kNull;
            const Json* v = jfind(item, "value");
            if (auto r =
                    add(jstr(item, "name"), jstr(item, "type"), jstr(item, "propertytype"), v ? *v : kNull, pointer);
                !r.ok())
                return r;
        }
    } else if (list->is_object()) {  // Tiled before 1.2: {"name": value} and a "<key>types" object next to it
        const Json* types = jfind(node, (std::string(key) + "types").c_str());
        for (auto it = list->begin(); it != list->end(); ++it) {
            std::string t = types && types->is_object() ? jstr(*types, it.key().c_str()) : std::string();
            if (auto r = add(it.key(), t, {}, it.value(), std::format("{}/{}/{}", at.pointer, key, it.key())); !r.ok())
                return r;
        }
    }
    return {};
}

std::int32_t tiled_gid_to_tile(std::uint32_t raw, bool* hexRotation) {
    if (hexRotation) *hexRotation = (raw & 0x10000000u) != 0;
    std::int32_t tile = static_cast<std::int32_t>(raw & 0x0FFFFFFFu);
    if (tile == 0) return 0;
    if (raw & 0x80000000u) tile |= kTileFlipX;
    if (raw & 0x40000000u) tile |= kTileFlipY;
    if (raw & 0x20000000u) tile |= kTileTranspose;
    return tile;
}

Result<void> finish_model(Ctx& ctx) {
    MapModel& m = ctx.model();
    std::stable_sort(m.tilesets.begin(), m.tilesets.end(),
                     [](const MapTileset& a, const MapTileset& b) { return a.firstGid < b.firstGid; });
    for (std::size_t i = 0; i < m.tilesets.size(); ++i) {
        const MapTileset& t = m.tilesets[i];
        const std::int64_t end = std::int64_t(t.firstGid) + t.tileCount;
        if (end > kTileIndexMask)
            return Error{std::format("{}: tileset '{}' reaches tile id {}, over the limit of {}", m.file, t.name,
                                     end - 1, kTileIndexMask),
                         "Use smaller tilesets."};
        if (i + 1 < m.tilesets.size()) {
            const MapTileset& n = m.tilesets[i + 1];
            if (n.firstGid < end)
                return Error{
                    std::format("{}: tilesets '{}' (tile ids {} to {}) and '{}' (starting at {}) overlap, so a tile id "
                                "would mean two tiles",
                                m.file, t.name, t.firstGid, end - 1, n.name, n.firstGid),
                    "Open the map in Tiled and save it again (Tiled assigns firstgid itself), or fix the firstgid or "
                    "tilecount of the tileset."};
        }
    }
    return {};
}

}  // namespace fa::maps::detail
