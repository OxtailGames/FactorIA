// level.texture (M113.3b), see fa/tooling/level_texture.h. The calling AI reads the skeleton (no `plan`), writes a plan, and the
// command builds it with no randomness of its own: a role becomes a material file whose graph mixes a base texture and an overlay by
// the world height, the textures come from assets.generate_texture (so assets.json keeps the recipe and assets.regenerate remakes
// them), the slots of the level point at the materials and the `texturing` section of the document records the brief and the plan.
#include "fa/tooling/level_texture.h"

#include <algorithm>
#include <cctype>
#include <cmath>
#include <cstdint>
#include <map>
#include <memory>
#include <optional>
#include <set>
#include <string>
#include <vector>

#include "assets_internal.h"
#include "fa/core/capability.h"
#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/strings.h"
#include "fa/scene/level_doc.h"
#include "fa/scene/level_ops.h"
#include "fa/scene/level_roles.h"
#include "util.h"

namespace fa {
namespace {

namespace ad = assets_detail;

constexpr std::size_t kMaxFiles = 128;           // files one call writes (textures, materials, snippets, the recipe)
constexpr std::int64_t kMaxPixels = 64ll << 20;  // texels of all the textures of one call
constexpr std::size_t kMaxDecals = 8;
constexpr std::size_t kMaxPlanBytes = 64 * 1024;
constexpr std::size_t kMaxBrief = 2000;
constexpr std::size_t kRestoreTextMax = 8u << 20;  // as level.restore: the text of an old file kept in `restore`
constexpr const char* kExample = "levels/hall.level.json";

[[noreturn]] void bad(const std::string& pointer, const std::string& message, const std::string& hint) {
    throw CommandError("invalid_argument", "level.texture " + pointer + ": " + message, hint,
                       Json::object({{"pointer", pointer}}));
}

double r3(double v) { return std::round(v * 1000.0) / 1000.0; }
double r4(double v) { return std::round(v * 10000.0) / 10000.0; }

std::string join(const std::vector<std::string>& v) {
    std::string out;
    for (const std::string& s : v) out += (out.empty() ? "" : ", ") + s;
    return out;
}

// ---- the roles ----
struct RoleName {
    LevelRole role;
    std::string name;
    double suggested;  // metres per tile
};
const std::vector<RoleName>& role_table() {
    static const std::vector<RoleName> table = [] {
        std::vector<RoleName> t;
        for (int i = 0; i < int(level_role_names().size()); ++i) {
            const LevelRole r = LevelRole(i);
            const std::string n = level_role_name(r);
            const double s = n == "tread" || n == "riser" || n == "trim" ? 1.0 : n == "ground" ? 4.0 : 2.0;
            t.push_back({r, n, s});
        }
        return t;
    }();
    return table;
}
std::vector<std::string> role_names() {
    std::vector<std::string> out;
    for (const RoleName& r : role_table()) out.push_back(r.name);
    return out;
}
const RoleName* find_role(const std::string& name) {
    for (const RoleName& r : role_table())
        if (r.name == name) return &r;
    return nullptr;
}
const std::vector<std::string>& trim_kinds() {
    static const std::vector<std::string> kinds = {"skirting", "crown", "outerCorner", "openingFrame"};
    return kinds;
}
double trim_default_height(const std::string& kind) {
    return kind == "skirting" ? 0.12 : kind == "crown" ? 0.1 : kind == "outerCorner" ? 0.08 : 0.07;
}

// ---- what assets.generate_texture takes ----
struct TextureApi {
    std::vector<std::string> presets;
    std::vector<std::string> keys;  // the keys a look may pass through (without path, width, height, overwrite...)
    Json keyInfo = Json::object();
};
TextureApi texture_api(const CommandRegistry& registry) {
    TextureApi api;
    const CommandInfo* info = registry.info("assets.generate_texture");
    if (!info || !info->inputSchema.contains("properties"))
        throw CommandError("unavailable",
                           "level.texture needs the command assets.generate_texture, which is not registered.",
                           "Run it from the factoria CLI, the editor or the MCP server of a project.");
    const Json& props = info->inputSchema["properties"];
    static const std::set<std::string> skip = {"path",   "preset",    "width",          "height",  "overwrite",
                                               "author", "normalMap", "normalStrength", "tileable"};
    for (auto it = props.begin(); it != props.end(); ++it) {
        if (it.key() == "preset") {
            if (it.value().contains("enum"))
                for (const Json& p : it.value()["enum"])
                    if (p.is_string()) api.presets.push_back(p.get<std::string>());
            continue;
        }
        if (skip.count(it.key())) continue;
        api.keys.push_back(it.key());
        Json k = Json::object();
        if (it.value().contains("type")) k["type"] = it.value()["type"];
        if (it.value().contains("enum")) k["enum"] = it.value()["enum"];
        if (it.value().contains("description") && it.value()["description"].is_string()) {
            std::string d = it.value()["description"].get<std::string>();
            if (d.size() > 220) d = d.substr(0, 217) + "...";
            k["description"] = d;
        }
        api.keyInfo[it.key()] = k;
    }
    return api;
}

// ---- a look: what one slot is made of ----
struct Mask {
    bool on = false;
    bool low = false;  // true: the overlay is BELOW `height` (lowMask), false: above it (heightMask)
    double height = 0, blend = 0.5;
    Json tex = Json::object();
};
struct Look {
    std::string slot, pointer, key;  // key: the role name or the trim kind
    std::string external;            // a material that already exists ("" = made here)
    Json tex = Json::object();       // preset + the keys of assets.generate_texture
    Mask mask;
    double metresPerTile = 2;
    double height = 0, depth = 0;  // trims only: recorded for the later parts that build trim geometry
    int px = 256;
    int variant = 0;
    std::string baseRel, overRel, matRel;
};

std::string shader_of(const std::string& matRel) {
    const std::string suffix = ".material.json";
    return matRel.substr(0, matRel.size() - suffix.size()) + ".surface.glsl";
}
std::vector<std::string> files_of(const Look& l) {
    std::vector<std::string> f;
    if (!l.external.empty()) return f;
    f.push_back(l.baseRel);
    if (l.mask.on) f.push_back(l.overRel);
    f.push_back(l.matRel);
    f.push_back(shader_of(l.matRel));
    return f;
}

struct Context {
    const TextureApi* api = nullptr;
    double density = 128;
    std::int64_t seed = 1;
};

void check_keys(const Json& obj, const std::string& pointer, const std::vector<std::string>& allowed) {
    for (auto it = obj.begin(); it != obj.end(); ++it) {
        if (std::find(allowed.begin(), allowed.end(), it.key()) != allowed.end()) continue;
        std::string hint = did_you_mean(it.key(), allowed);
        if (it.key() == "width" || it.key() == "height" || it.key() == "path")
            hint = "The size comes from the one texel density of the level and metresPerTile; the file names are made "
                   "by the "
                   "command.";
        if (it.key() == "normalMap" || it.key() == "normalStrength")
            hint = "A level material takes the base colour only; make a normal map with assets.generate_texture.";
        bad(pointer + "/" + it.key(), "unknown key '" + it.key() + "'.", hint + " Keys here: " + join(allowed) + ".");
    }
}

double number_in(const Json& v, const std::string& pointer, double lo, double hi) {
    if (!v.is_number())
        bad(pointer, "must be a number, got " + describe_json_value(v) + ".",
            "Pass a number from " + std::to_string(lo) + " to " + std::to_string(hi) + ".");
    const double d = v.get<double>();
    if (!(d >= lo && d <= hi))
        bad(pointer, "is " + std::to_string(d) + ", outside " + std::to_string(lo) + " to " + std::to_string(hi) + ".",
            "Pass a number in that range.");
    return d;
}

std::string checked_preset(const Json& v, const std::string& pointer, const TextureApi& api) {
    if (!v.is_string())
        bad(pointer, "must be a preset name (text), got " + describe_json_value(v) + ".",
            "Presets: " + join(api.presets) + ". Call level.texture without `plan` to see them with their keys.");
    const std::string p = v.get<std::string>();
    if (std::find(api.presets.begin(), api.presets.end(), p) == api.presets.end())
        bad(pointer, "unknown preset '" + p + "'.",
            did_you_mean(p, api.presets) + " Presets: " + join(api.presets) + ".");
    return p;
}

// The generate_texture arguments of `entry`: its texture keys, the preset and a seed.
Json texture_args(const Json& entry, const std::string& pointer, const Context& ctx, std::int64_t defaultSeed) {
    Json tex = Json::object();
    tex["preset"] = checked_preset(entry.value("preset", Json()), pointer + "/preset", *ctx.api);
    for (const std::string& k : ctx.api->keys)
        if (entry.contains(k)) tex[k] = entry[k];
    if (!tex.contains("seed")) tex["seed"] = defaultSeed;
    return tex;
}

Mask parse_mask(const Json& entry, const std::string& pointer, const Context& ctx, std::int64_t seed) {
    Mask m;
    const bool low = entry.contains("lowMask");
    if (low && entry.contains("heightMask"))
        bad(pointer + "/heightMask", "lowMask and heightMask are both set.",
            "Use one: heightMask puts the overlay above `height`, lowMask below it.");
    const std::string key = low ? "lowMask" : "heightMask";
    const Json& v = entry[key];
    const std::string p = pointer + "/" + key;
    if (!v.is_object())
        bad(p, "must be an object {height, blend, preset ...}, got " + describe_json_value(v) + ".",
            "Example: {\"height\": 0.9, \"blend\": 0.3, \"preset\": \"brick\"}.");
    if (entry.contains("material"))
        bad(p, "a role that uses an existing material has no mask.", "Use `preset` for the base, or drop the mask.");
    std::vector<std::string> allowed = ctx.api->keys;
    allowed.insert(allowed.end(), {"height", "blend", "preset"});
    check_keys(v, p, allowed);
    if (!v.contains("height"))
        bad(p + "/height", "missing: the world height in metres where the overlay starts.",
            "The overlay is " + std::string(low ? "below" : "above") +
                " this y; floors of a level usually sit at y 0.");
    m.on = true;
    m.low = low;
    m.height = number_in(v["height"], p + "/height", -10000.0, 10000.0);
    m.blend = v.contains("blend") ? number_in(v["blend"], p + "/blend", 0.01, 100.0) : 0.5;
    m.tex = texture_args(v, p, ctx, seed + 101);
    return m;
}

bool material_file_ok(const std::string& path) { return ends_with(to_lower(path), ".material.json"); }

// The look of one role or trim entry of the plan.
Look parse_look(const Json& entry, const std::string& pointer, const std::string& key, const std::string& slot,
                const Context& ctx, double suggested, std::int64_t seedOffset, bool trim) {
    if (!entry.is_object())
        bad(pointer, "must be an object {preset, color ...} or {material}, got " + describe_json_value(entry) + ".",
            "Call level.texture without `plan` to see a filled example.");
    Look l;
    l.key = key;
    l.slot = slot;
    l.pointer = pointer;
    std::vector<std::string> allowed = ctx.api->keys;
    allowed.insert(allowed.end(), {"preset", "material", "metresPerTile", "lowMask", "heightMask"});
    if (trim) allowed.insert(allowed.end(), {"height", "depth"});
    check_keys(entry, pointer, allowed);
    const bool hasPreset = entry.contains("preset"), hasMaterial = entry.contains("material");
    if (hasPreset == hasMaterial)
        bad(pointer, hasPreset ? "has both `preset` and `material`." : "has neither `preset` nor `material`.",
            "Use {\"preset\": \"brick\", ...} to make textures, or {\"material\": \"assets/x.material.json\"} for one "
            "that exists.");
    l.metresPerTile = entry.contains("metresPerTile")
                          ? number_in(entry["metresPerTile"], pointer + "/metresPerTile", 0.05, 100.0)
                          : suggested;
    if (trim) {
        l.height = entry.contains("height") ? number_in(entry["height"], pointer + "/height", 0.005, 5.0)
                                            : trim_default_height(key);
        l.depth = entry.contains("depth") ? number_in(entry["depth"], pointer + "/depth", 0.0, 2.0) : 0.02;
    }
    if (hasMaterial) {
        if (!entry["material"].is_string() || !material_file_ok(entry["material"].get<std::string>()))
            bad(pointer + "/material",
                "must be the path of a *.material.json, got " + describe_json_value(entry["material"]) + ".",
                "Example: \"assets/materials/brick.material.json\".");
        l.external = entry["material"].get<std::string>();
        auto norm = fs::normalize_checked(l.external);
        if (!norm.ok() || norm->empty() || !fs::exists(*norm))
            bad(pointer + "/material", "'" + l.external + "' does not exist.",
                "Make it with material.graph.generate or pass a preset instead.");
        l.external = *norm;
        for (const char* m : {"lowMask", "heightMask"})
            if (entry.contains(m))
                bad(pointer + "/" + m, "a role that uses an existing material has no mask.",
                    "Use `preset` for the base, or drop the mask.");
        for (const std::string& k : ctx.api->keys)
            if (entry.contains(k))
                bad(pointer + "/" + k, "a texture key next to `material`.",
                    "Keys of assets.generate_texture go with `preset`.");
        return l;
    }
    const std::int64_t seed = ctx.seed + seedOffset;
    l.tex = texture_args(entry, pointer, ctx, seed);
    if (entry.contains("lowMask") || entry.contains("heightMask")) l.mask = parse_mask(entry, pointer, ctx, seed);
    return l;
}

// Sizes and file names, once the folder is known. One texel density: the texture is metresPerTile * density pixels wide.
void layout_look(Look& l, const std::string& folder, const std::string& stem, double density) {
    const double wanted = l.metresPerTile * density;
    l.px = int(std::clamp(std::round(wanted), 8.0, 2048.0));
    l.metresPerTile = r4(double(l.px) / density);  // keeps the density exact when the size was clamped
    l.baseRel = folder + "/" + stem + ".png";
    l.overRel = folder + "/" + stem + "_overlay.png";
    l.matRel = folder + "/" + stem + ".material.json";
}

// "#rrggbb" scaled by `f`; any other spelling is left as it is.
Json shifted_colour(const Json& v, double f) {
    if (!v.is_string()) return v;
    const std::string s = v.get<std::string>();
    if (s.size() != 7 || s[0] != '#') return v;
    std::string out = "#";
    for (int i = 0; i < 3; ++i) {
        int c = 0;
        for (int k = 0; k < 2; ++k) {
            const char ch = s[std::size_t(1 + i * 2 + k)];
            const int d = ch >= '0' && ch <= '9'   ? ch - '0'
                          : ch >= 'a' && ch <= 'f' ? ch - 'a' + 10
                          : ch >= 'A' && ch <= 'F' ? ch - 'A' + 10
                                                   : -1;
            if (d < 0) return v;
            c = c * 16 + d;
        }
        c = std::clamp(int(std::lround(c * f)), 0, 255);
        static const char* hex = "0123456789abcdef";
        out += hex[c / 16];
        out += hex[c % 16];
    }
    return out;
}

// Variant k (1-based) of a look: k = 1 is the look as planned; the others change the seed and the brightness of the colours.
Look vary(const Look& base, int k, const std::string& folder, double density) {
    static const double factor[] = {1.0, 0.82, 1.18, 0.65};
    Look l = base;
    l.variant = k;
    if (k > 1) {
        for (Json* t : {&l.tex, &l.mask.tex}) {
            if (t->contains("seed") && (*t)["seed"].is_number_integer())
                (*t)["seed"] = (*t)["seed"].get<std::int64_t>() + std::int64_t(k - 1) * 1009;
            for (const char* c : {"color", "accent"})
                if (t->contains(c)) (*t)[c] = shifted_colour((*t)[c], factor[k - 1]);
        }
    }
    layout_look(l, folder + "/options", base.key + "_" + std::to_string(k), density);
    l.metresPerTile = base.metresPerTile;  // the same tile size as the plan: the size came from it already
    return l;
}

// ---- writing a look ----
Json material_json(const Look& l) {
    Json textures = Json::object(
        {{"albedoTex", Json::object({{"default", l.baseRel}, {"sampler", "linearRepeat"}, {"doc", "Base colour."}})}});
    Json nodes = Json::array(), links = Json::array();
    const auto node = [&](const char* id, const char* type, int x, int y) {
        Json n = Json::object({{"id", id}, {"type", type}, {"pos", Json::array({x, y})}});
        nodes.push_back(n);
        return &nodes.back();
    };
    const auto link = [&](const std::string& from, const std::string& to) {
        links.push_back(Json::object({{"from", from}, {"to", to}}));
    };
    Json* base = node("base", "texture", 0, 0);
    (*base)["texture"] = "albedoTex";
    std::string albedo = "base.rgb";
    if (l.mask.on) {
        textures["overlayTex"] =
            Json::object({{"default", l.overRel}, {"sampler", "linearRepeat"}, {"doc", "Overlay colour."}});
        Json* over = node("overlay", "texture", 0, 200);
        (*over)["texture"] = "overlayTex";
        node("pos", "position.world", 0, 400);
        node("split", "math.split", 200, 400);
        Json* mask = node("mask", "math.smoothstep", 400, 400);
        (*mask)["inputs"] = Json::object({{"edge0", r4(l.mask.height)}, {"edge1", r4(l.mask.height + l.mask.blend)}});
        link("pos.position", "split.value");
        link("split.y", "mask.x");
        std::string t = "mask.result";
        if (l.mask.low) {
            node("inv", "math.oneminus", 600, 400);
            link("mask.result", "inv.x");
            t = "inv.result";
        }
        node("mix", "math.lerp", 800, 200);
        link("base.rgb", "mix.a");
        link("overlay.rgb", "mix.b");
        link(t, "mix.t");
        albedo = "mix.result";
    }
    Json* out = node("out", "output", 1000, 0);
    (*out)["inputs"] = Json::object({{"roughness", 0.8}});
    link(albedo, "out.albedo");
    return Json::object({{"format", "factoria.material/1"},
                         {"doc", "Made by level.texture for the '" + l.key + "' surfaces of a level."},
                         {"shader", shader_of(l.matRel)},
                         {"textures", textures},
                         {"graph", Json::object({{"nodes", nodes}, {"links", links}})}});
}

[[noreturn]] void nested_failed(const std::string& pointer, const char* command, const CommandResult& r) {
    throw CommandError(
        r.error.value("code", std::string("failed")),
        "level.texture " + pointer + ": " + command + " failed: " + r.error.value("message", std::string("no message")),
        r.error.value("hint", std::string()) + " Nothing of the level changed; the files already written are harmless "
                                               "and the same plan makes them again.",
        Json::object({{"pointer", pointer}}));
}

void make_texture(CommandRegistry& registry, const std::string& pointer, Json args, const std::string& rel, int px) {
    args["path"] = rel;
    args["width"] = px;
    args["height"] = px;
    if (!args.contains("tileable")) args["tileable"] = true;
    args["overwrite"] = true;
    CommandResult r = registry.call("assets.generate_texture", args);
    if (!r.ok) nested_failed(pointer, "assets.generate_texture", r);
}

void generate_look(CommandRegistry& registry, const std::string& projectDir, const Look& l) {
    if (!l.external.empty()) return;
    make_texture(registry, l.pointer, l.tex, l.baseRel, l.px);
    if (l.mask.on)
        make_texture(registry, l.pointer + (l.mask.low ? "/lowMask" : "/heightMask"), l.mask.tex, l.overRel, l.px);
    const Json mat = material_json(l);
    if (!tooling_detail::write_file(ad::project_write_file(projectDir, l.matRel), mat.dump(2) + "\n"))
        throw CommandError("failed", "level.texture " + l.pointer + ": cannot write " + l.matRel + ".",
                           "Close whatever has the file open and call again.", Json::object({{"pointer", l.pointer}}));
    CommandResult r = registry.call("material.graph.generate", Json::object({{"material", l.matRel}, {"force", true}}));
    if (!r.ok) nested_failed(l.pointer, "material.graph.generate", r);
}

LevelMaterial slot_of(const Look& l) {
    LevelMaterial m;
    m.name = l.slot;
    m.material = l.external.empty() ? l.matRel : l.external;
    m.texture = l.external.empty() ? l.baseRel : std::string();
    m.color = LevelColor{255, 255, 255, 255};
    m.roughness = 0.8f;
    m.metresPerTile = float(l.metresPerTile);
    return m;
}

Json record_of(const Look& l, std::size_t faces, double area) {
    Json r = Json::object({{"slot", l.slot},
                           {"material", l.external.empty() ? l.matRel : l.external},
                           {"metresPerTile", l.metresPerTile},
                           {"faces", faces},
                           {"area", r3(area)}});
    if (l.external.empty()) {
        r["texture"] = l.baseRel;
        r["size"] = l.px;
        r["preset"] = l.tex.value("preset", std::string());
        r["seed"] = l.tex.value("seed", Json(0));
        if (l.mask.on) {
            r["overlay"] = l.overRel;
            r[l.mask.low ? "lowMask" : "heightMask"] =
                Json::object({{"height", l.mask.height},
                              {"blend", l.mask.blend},
                              {"preset", l.mask.tex.value("preset", std::string())}});
        }
    }
    if (l.variant > 0) r["variant"] = l.variant;
    return r;
}

// ---- the level ----
std::string level_path_arg(const Json& a) {
    if (!a.contains("path") || !a["path"].is_string() || a["path"].get<std::string>().empty())
        bad("/path", "missing: the level document.",
            std::string("Pass the project path of a *.level.json, e.g. ") + kExample + ".");
    auto norm = fs::normalize_checked(a["path"].get<std::string>());
    if (!norm.ok() || norm->empty())
        bad("/path", "'" + a["path"].get<std::string>() + "' is not a path inside the project.",
            "Use a project-relative path such as " + std::string(kExample) + ".");
    if (!ends_with(to_lower(*norm), ".level.json"))
        bad("/path", "'" + *norm + "' is not a .level.json file name.",
            std::string("The file name ends in .level.json, e.g. ") + kExample + ".");
    return *norm;
}

struct Level {
    std::string path;
    LevelDoc doc;
    LevelRoles roles;
    std::vector<LevelFaceRole> faces;
};
Level load_level(const std::string& path) {
    if (!fs::exists(path))
        throw CommandError("not_found", "Level document '" + path + "' does not exist.",
                           "Level documents are *.level.json files; make one with level.create.");
    auto loaded = load_level_doc(path);
    if (!loaded.ok())
        throw CommandError("invalid_argument", loaded.error().message,
                           loaded.error().hint.empty() ? "Fix the file." : loaded.error().hint);
    Level lv;
    lv.path = path;
    lv.doc = std::move(loaded.value());
    auto analysed = level_surface_roles(lv.doc);
    if (!analysed.ok())
        throw CommandError("failed", path + ": " + analysed.error().message,
                           analysed.error().hint.empty() ? "Run level.check on the level." : analysed.error().hint);
    lv.roles = std::move(analysed.value());
    lv.faces = level_face_roles(lv.doc, lv.roles);
    return lv;
}

struct RoleStats {
    std::size_t faces = 0, surfaces = 0;
    double area = 0;
    std::map<std::string, std::size_t> slots;
};
std::map<std::string, RoleStats> role_stats(const Level& lv) {
    std::map<std::string, RoleStats> out;
    for (const LevelFaceRole& f : lv.faces) {
        if (!f.role) continue;
        RoleStats& s = out[level_role_name(*f.role)];
        ++s.faces;
        s.surfaces += f.surfaces;
        s.area += f.area;
        ++s.slots[f.slot];
    }
    return out;
}

// Points every face whose role is `role` at `slot`; returns the faces changed.
std::size_t assign_role(Level& lv, LevelRole role, const std::string& slot) {
    std::map<std::size_t, std::vector<std::string>> byBrush;
    for (const LevelFaceRole& f : lv.faces)
        if (f.role && *f.role == role) byBrush[f.brushIndex].push_back(f.faceKey);
    std::size_t n = 0;
    for (auto& [brush, keys] : byBrush) {
        auto r = level_assign_face_material(lv.doc, brush, keys, slot);
        if (!r.ok())
            throw CommandError("failed",
                               "level.texture: cannot assign slot '" + slot + "' on brush '" +
                                   lv.doc.brushes[brush].id + "': " + r.error().message,
                               r.error().hint);
        n += keys.size();
    }
    return n;
}

void set_slot(Level& lv, const Look& look, const std::string& pointer) {
    auto r = level_set_material_slot(lv.doc, slot_of(look));
    if (!r.ok()) bad(pointer, "cannot set the slot '" + look.slot + "': " + r.error().message, r.error().hint);
}

Json canonical_doc_text_json(const std::string& path) {
    // the old file as `restore` keeps it: the document when it is in canonical form, else its text (as level.restore takes them)
    const auto restore = [](Json args) {
        return Json::object({{"command", "level.restore"}, {"args", std::move(args)}});
    };
    if (!fs::exists(path)) return restore(Json::object({{"path", path}, {"doc", nullptr}}));
    auto text = fs::read_text(path);
    if (!text.ok()) throw CommandError("failed", path + ": " + text.error().message, text.error().hint);
    if (auto j = parse_json(*text, path); j.ok())
        if (auto d = parse_level_doc(j.value(), path); d.ok() && level_doc_to_json(*d).dump(2) + "\n" == *text)
            return restore(Json::object({{"path", path}, {"doc", level_doc_to_json(*d)}}));
    if (text->size() <= kRestoreTextMax) return restore(Json::object({{"path", path}, {"text", *text}}));
    return nullptr;
}

std::string folder_of(const std::string& levelPath) {
    const std::size_t slash = levelPath.rfind('/');
    const std::string dir = slash == std::string::npos ? "" : levelPath.substr(0, slash);
    std::string stem = slash == std::string::npos ? levelPath : levelPath.substr(slash + 1);
    stem = stem.substr(0, stem.size() - std::string(".level.json").size());
    const bool underAssets = dir == "assets" || dir.rfind("assets/", 0) == 0;
    return (underAssets ? dir : std::string("assets/textures/levels")) + "/" + stem;
}
std::string stem_of(const std::string& levelPath) {
    const std::size_t slash = levelPath.rfind('/');
    std::string stem = slash == std::string::npos ? levelPath : levelPath.substr(slash + 1);
    return stem.substr(0, stem.size() - std::string(".level.json").size());
}

// ---- the skeleton (no plan) ----
Json example_plan(const std::map<std::string, RoleStats>& present, const TextureApi& api) {
    const auto has = [&](const char* p) {
        return std::find(api.presets.begin(), api.presets.end(), p) != api.presets.end();
    };
    const auto pick = [&](std::initializer_list<const char*> want) {
        for (const char* w : want)
            if (has(w)) return std::string(w);
        return api.presets.empty() ? std::string("value") : api.presets.front();
    };
    Json roles = Json::object();
    for (const RoleName& r : role_table()) {
        if (!present.count(r.name)) continue;
        Json e = Json::object();
        if (r.name == "wall") {
            e["preset"] = pick({"plaster", "concrete"});
            e["color"] = "#d8cfc0";
            if (has("brick")) e["lowMask"] = Json::object({{"height", 0.9}, {"blend", 0.3}, {"preset", "brick"}});
        } else if (r.name == "floor") {
            e["preset"] = pick({"tiles", "planks", "stone"});
        } else if (r.name == "ceiling") {
            e["preset"] = pick({"plaster", "concrete"});
        } else if (r.name == "ground") {
            e["preset"] = pick({"dirt", "grass", "cobble"});
        } else if (r.name == "tread" || r.name == "riser") {
            e["preset"] = pick({"concrete", "stone"});
        } else {
            e["preset"] = pick({"metal", "wood", "stone"});
        }
        roles[r.name] = e;
    }
    Json plan = Json::object({{"seed", 1}, {"roles", roles}});
    plan["trims"] = Json::object(
        {{"skirting", Json::object({{"preset", pick({"wood", "planks", "concrete"})}, {"height", 0.12}})}});
    plan["decals"] = Json::array({Json::object(
        {{"name", "stain"}, {"on", "wall"}, {"preset", pick({"dirt", "fbm"})}, {"size", Json::array({1.0, 0.6})}})});
    return plan;
}

Json skeleton(const Level& lv, const std::string& brief, double density, const TextureApi& api) {
    const auto stats = role_stats(lv);
    Json roles = Json::object();
    for (const RoleName& r : role_table()) {
        const auto it = stats.find(r.name);
        if (it == stats.end()) continue;
        Json slots = Json::object();
        for (const auto& [s, n] : it->second.slots) slots[s] = n;
        roles[r.name] =
            Json::object({{"faces", it->second.faces},
                          {"surfaces", it->second.surfaces},
                          {"area", r3(it->second.area)},
                          {"slots", slots},
                          {"suggestedMetresPerTile", r.suggested},
                          {"suggestedTextureSize", int(std::clamp(std::round(r.suggested * density), 8.0, 2048.0))}});
    }
    Json slots = Json::array();
    for (const LevelMaterial& m : lv.doc.materials)
        slots.push_back(Json::object(
            {{"name", m.name}, {"material", m.material}, {"texture", m.texture}, {"metresPerTile", m.metresPerTile}}));
    std::map<std::string, std::pair<std::size_t, double>> trimCount;
    for (const LevelTrim& t : lv.roles.trims) {
        auto& e = trimCount[level_trim_kind_name(t.kind)];
        ++e.first;
        e.second += t.length;
    }
    Json trims = Json::object();
    for (const auto& [k, v] : trimCount) trims[k] = Json::object({{"count", v.first}, {"totalLength", r3(v.second)}});
    Json places = Json::array();
    for (const auto& [k, v] : trimCount)
        places.push_back(Json::object({{"on", k}, {"count", v.first}, {"totalLength", r3(v.second)}}));
    for (const char* k : {"wall", "floor", "ceiling"})
        if (stats.count(k))
            places.push_back(
                Json::object({{"on", k}, {"count", stats.at(k).surfaces}, {"area", r3(stats.at(k).area)}}));
    Json out = Json::object(
        {{"path", lv.path},
         {"brief", brief},
         {"stage", "skeleton"},
         {"texelsPerMetre", density},
         {"roles", roles},
         {"slots", slots},
         {"slotCap", kLevelMaxMaterials},
         {"presets", Json(api.presets)},
         {"presetKeys", api.keyInfo},
         {"trims", trims},
         {"decalPlaces", places},
         {"planShape",
          Json::object(
              {{"seed", "integer, optional (default 1; the `seed` argument)"},
               {"roles", "{<role>: {preset, color?, accent?, scale?, seed?, metresPerTile?, <preset keys>, "
                         "lowMask?|heightMask? {height, blend, preset, ...}} | {material: \"<path>.material.json\"}}"},
               {"trims",
                "{skirting|crown|outerCorner|openingFrame: {preset ... | material, height?, depth?, metresPerTile?}}"},
               {"decals", "[{name, on: a trim kind or wall|floor|ceiling, preset ..., size: [w, h] metres}]"}})},
         {"example", example_plan(stats, api)},
         {"notes", Json(lv.roles.notes)}});
    out["nextSteps"] =
        Json::array({"Write a plan from this skeleton and the brief, then call level.texture again with {path, brief, "
                     "plan}. Add `options: 3` "
                     "to get 3 looks per role as one review.sheet picture for the person to choose, or `dryRun: true` "
                     "to see the files first.",
                     "A role missing from the plan keeps its slot. The same plan and seed write the same files."});
    return out;
}

// ---- the plan ----
struct Decal {
    std::string name, on, pointer, texture;
    Json tex;
    int px = 256;
    Json size;
};
struct Plan {
    std::vector<Look> roles;
    std::vector<Look> trims;
    std::vector<Decal> decals;
    Json json;
    std::int64_t seed = 1;  // the seed the plan used: its own `seed`, else the argument
    std::vector<std::string> warnings;
};

Plan parse_plan(const Json& plan, const Level& lv, const Context& baseCtx, const std::string& folder) {
    if (!plan.is_object())
        bad("/plan", "must be an object {roles, trims?, decals?}, got " + describe_json_value(plan) + ".",
            "Call level.texture without `plan` to see the shape and an example.");
    if (plan.dump().size() > kMaxPlanBytes)
        bad("/plan", "is larger than " + std::to_string(kMaxPlanBytes) + " bytes.",
            "A plan names a few roles; keep it short.");
    check_keys(plan, "/plan", {"seed", "roles", "trims", "decals"});
    Context ctx = baseCtx;
    if (plan.contains("seed")) {
        if (!plan["seed"].is_number_integer())
            bad("/plan/seed", "must be a whole number, got " + describe_json_value(plan["seed"]) + ".", "E.g. 1.");
        ctx.seed = std::int64_t(number_in(plan["seed"], "/plan/seed", 0.0, 1.0e9));
    }
    Plan p;
    p.json = plan;
    p.seed = ctx.seed;
    const auto stats = role_stats(lv);
    if (plan.contains("roles")) {
        if (!plan["roles"].is_object())
            bad("/plan/roles", "must be an object {<role>: {...}}, got " + describe_json_value(plan["roles"]) + ".",
                "Roles: " + join(role_names()) + ".");
        const std::vector<std::string> names = role_names();
        for (auto it = plan["roles"].begin(); it != plan["roles"].end(); ++it) {
            const std::string pointer = "/plan/roles/" + it.key();
            const RoleName* rn = find_role(it.key());
            if (!rn)
                bad(pointer, "unknown role '" + it.key() + "'.",
                    did_you_mean(it.key(), names) + " Roles: " + join(names) + ".");
            if (!stats.count(it.key()))
                p.warnings.push_back(pointer + ": the level has no '" + it.key() +
                                     "' surface; the slot is made but no face uses it.");
            const std::int64_t offset = std::int64_t(rn->role);
            Look l = parse_look(it.value(), pointer, it.key(), it.key(), ctx, rn->suggested, offset, false);
            p.roles.push_back(std::move(l));
        }
    }
    if (plan.contains("trims")) {
        if (!plan["trims"].is_object())
            bad("/plan/trims", "must be an object {skirting: {...}}, got " + describe_json_value(plan["trims"]) + ".",
                "Kinds: " + join(trim_kinds()) + ".");
        std::int64_t i = 20;
        for (auto it = plan["trims"].begin(); it != plan["trims"].end(); ++it) {
            const std::string pointer = "/plan/trims/" + it.key();
            if (std::find(trim_kinds().begin(), trim_kinds().end(), it.key()) == trim_kinds().end())
                bad(pointer, "unknown trim kind '" + it.key() + "'.",
                    did_you_mean(it.key(), trim_kinds()) + " Kinds: " + join(trim_kinds()) + ".");
            p.trims.push_back(parse_look(it.value(), pointer, it.key(), "trim_" + it.key(), ctx, 1.0, i++, true));
        }
    }
    if (plan.contains("decals")) {
        if (!plan["decals"].is_array())
            bad("/plan/decals",
                "must be a list of {name, on, preset, size}, got " + describe_json_value(plan["decals"]) + ".",
                "Example: [{\"name\": \"stain\", \"on\": \"wall\", \"preset\": \"dirt\", \"size\": [1, 0.6]}].");
        if (plan["decals"].size() > kMaxDecals)
            bad("/plan/decals",
                "has " + std::to_string(plan["decals"].size()) + " decals; the most is " + std::to_string(kMaxDecals) +
                    ".",
                "Make two calls' worth of decals with assets.generate_texture.");
        std::vector<std::string> on = trim_kinds();
        on.insert(on.end(), {"wall", "floor", "ceiling"});
        std::set<std::string> seen;
        std::size_t i = 0;
        for (const Json& d : plan["decals"]) {
            const std::string pointer = "/plan/decals/" + std::to_string(i++);
            if (!d.is_object())
                bad(pointer, "must be an object {name, on, preset, size}, got " + describe_json_value(d) + ".",
                    "Example: {\"name\": \"stain\", \"on\": \"wall\", \"preset\": \"dirt\", \"size\": [1, 0.6]}.");
            std::vector<std::string> allowed = baseCtx.api->keys;
            allowed.insert(allowed.end(), {"name", "on", "preset", "size"});
            check_keys(d, pointer, allowed);
            Decal dc;
            dc.pointer = pointer;
            if (d.contains("name") && !d["name"].is_string())
                bad(pointer + "/name", "must be text, got " + describe_json_value(d["name"]) + ".",
                    "It names the file, e.g. \"stain\".");
            if (d.contains("on") && !d["on"].is_string())
                bad(pointer + "/on", "must be text, got " + describe_json_value(d["on"]) + ".",
                    "A trim kind or wall, floor or ceiling.");
            const std::string name = d.value("name", std::string());
            const bool nameOk = !name.empty() && name.size() <= 40 && std::all_of(name.begin(), name.end(), [](char c) {
                return std::isalnum(static_cast<unsigned char>(c)) || c == '_' || c == '-';
            });
            if (!nameOk)
                bad(pointer + "/name", "must be 1 to 40 letters, digits, '_' or '-'.",
                    "It names the file, e.g. \"stain\".");
            if (!seen.insert(to_lower(name)).second)
                bad(pointer + "/name",
                    "'" + name +
                        "' is used twice (names that differ only in case name the same file on Windows and macOS).",
                    "Give each decal its own name.");
            dc.name = name;
            dc.on = d.value("on", std::string());
            if (std::find(on.begin(), on.end(), dc.on) == on.end())
                bad(pointer + "/on", "unknown place '" + dc.on + "'.",
                    did_you_mean(dc.on, on) + " Places: " + join(on) + ".");
            if (!d.contains("size") || !d["size"].is_array() || d["size"].size() != 2)
                bad(pointer + "/size", "must be [width, height] in metres.", "Example: [1, 0.6].");
            const double w = number_in(d["size"][0], pointer + "/size/0", 0.05, 100.0),
                         h = number_in(d["size"][1], pointer + "/size/1", 0.05, 100.0);
            dc.size = Json::array({w, h});
            dc.tex = texture_args(d, pointer, ctx, ctx.seed + 40 + std::int64_t(i));
            dc.px = int(std::clamp(std::round(std::max(w, h) * ctx.density), 8.0, 2048.0));
            dc.texture = folder + "/decal_" + name + ".png";
            p.decals.push_back(std::move(dc));
        }
    }
    if (p.roles.empty() && p.trims.empty() && p.decals.empty())
        bad("/plan", "names no role, trim or decal.",
            "Add at least one entry under `roles`, e.g. {\"roles\": {\"wall\": {\"preset\": \"plaster\"}}}.");
    return p;
}

std::size_t new_slots(const LevelDoc& doc, const std::vector<const Look*>& looks) {
    std::set<std::string> fresh;
    for (const Look* l : looks)
        if (level_material_index(doc, l->slot) < 0) fresh.insert(l->slot);
    return fresh.size();
}

void check_caps(const std::vector<std::string>& files, std::int64_t pixels, const std::string& pointer) {
    if (files.size() > kMaxFiles)
        bad(pointer,
            "would write " + std::to_string(files.size()) + " files; the most is " + std::to_string(kMaxFiles) + ".",
            "Texture fewer roles in one call.");
    if (pixels > kMaxPixels)
        bad(pointer,
            "would make " + std::to_string(pixels) + " texels of texture; the most is " + std::to_string(kMaxPixels) +
                ".",
            "Raise metresPerTile or texture fewer roles in one call.");
}

// The texture keys of every look and decal are checked as assets.generate_texture checks them, before anything is written (a
// dry run too), with the pointer of the plan entry.
void check_texture_keys(const Plan& plan) {
    const auto check = [](const Json& tex, int px, const std::string& pointer) {
        Json a = tex;
        a["width"] = px;
        a["height"] = px;
        a["tileable"] = true;
        ad::check_procedural_texture_args(a, "level.texture", pointer);
    };
    for (const std::vector<Look>* looks : {&plan.roles, &plan.trims})
        for (const Look& l : *looks) {
            if (!l.external.empty()) continue;
            check(l.tex, l.px, l.pointer);
            if (l.mask.on) check(l.mask.tex, l.px, l.pointer + (l.mask.low ? "/lowMask" : "/heightMask"));
        }
    for (const Decal& d : plan.decals) check(d.tex, d.px, d.pointer);
}

// Another level of the project that already keeps its textures in `folder` (the texture folder is named after the level's
// file stem, so two levels with one stem in different folders, or that differ in case on Windows and macOS, share it).
std::string level_sharing_folder(const std::string& projectDir, const std::string& path, const std::string& folder) {
    std::error_code ec;
    const std::filesystem::path root = fs::resolve(projectDir);
    const std::string want = to_lower(folder);
    std::string found;
    for (std::filesystem::recursive_directory_iterator
             it(root, std::filesystem::directory_options::skip_permission_denied, ec),
         end;
         !ec && it != end; it.increment(ec)) {
        const std::string name = fs::path_to_utf8(it->path().filename());
        if (it->is_directory(ec) &&
            ((it.depth() == 0 && name == "build") || name == "node_modules" || starts_with(name, "."))) {
            it.disable_recursion_pending();
            continue;
        }
        if (!it->is_regular_file(ec) || !ends_with(to_lower(name), ".level.json")) continue;
        std::string rel = fs::path_to_utf8(std::filesystem::relative(it->path(), root, ec));
        std::replace(rel.begin(), rel.end(), '\\', '/');
        if (to_lower(rel) == to_lower(path) || to_lower(folder_of(rel)) != want) continue;
        // only a level that has been textured there owns the folder
        const auto text = tooling_detail::read_file(ad::project_file(projectDir, rel));
        if (!text) continue;
        const Json doc = Json::parse(*text, nullptr, false);
        if (doc.is_object() && doc.contains("texturing") && doc["texturing"].is_object() &&
            doc["texturing"].contains("folder") && doc["texturing"]["folder"].is_string() &&
            to_lower(doc["texturing"]["folder"].get<std::string>()) == want) {
            found = rel;
            break;
        }
    }
    return found;
}

// ---- the command ----
Json build(CommandRegistry& registry, const std::string& projectDir, const Json& a) {
    ad::check_arg_keys("level.texture", a, "",
                       {"path", "brief", "plan", "options", "seed", "texelsPerMetre", "dryRun"});
    ad::ProjectRootGuard root(projectDir);
    const std::string path = level_path_arg(a);
    std::string brief;
    if (a.contains("brief") && !a["brief"].is_null()) {
        if (!a["brief"].is_string() || a["brief"].get<std::string>().size() > kMaxBrief)
            bad("/brief", "must be text of at most " + std::to_string(kMaxBrief) + " characters.",
                "Say in a sentence or two what the level should look like.");
        brief = a["brief"].get<std::string>();
    }
    std::int64_t seed = 1;
    if (a.contains("seed") && !a["seed"].is_null()) {
        if (!a["seed"].is_number_integer()) bad("/seed", "must be a whole number.", "E.g. 1.");
        seed = std::int64_t(number_in(a["seed"], "/seed", 0.0, 1.0e9));
    }
    double styleDensity = 0;
    if (a.contains("texelsPerMetre") && !a["texelsPerMetre"].is_null())
        styleDensity = number_in(a["texelsPerMetre"], "/texelsPerMetre", 8.0, 2048.0);
    int options = 0;
    if (a.contains("options") && !a["options"].is_null()) {
        if (!a["options"].is_number_integer())
            bad("/options", "must be a whole number from 2 to 4, got " + describe_json_value(a["options"]) + ".",
                "Pass 2, 3 or 4 variants per role.");
        options = int(number_in(a["options"], "/options", 0.0, 1000.0));
        if (options < 2 || options > 4)
            bad("/options", "is " + std::to_string(options) + "; use 2 to 4.",
                "More than 4 looks per role is a wall of choices; use 3.");
        if (!a.contains("plan"))
            bad("/options", "needs a `plan` to make variants of.",
                "Call level.texture without `plan` first, then again with {plan, options: 3}.");
    }
    const bool dryRun = tooling_detail::arg_bool(a, "dryRun", false);

    Level lv = load_level(path);
    const TextureApi api = texture_api(registry);
    if (styleDensity > 0) lv.doc.texelsPerMetre = float(styleDensity);
    const double density = double(level_texel_target(lv.doc));
    if (!a.contains("plan") || a["plan"].is_null()) return skeleton(lv, brief, density, api);

    Context ctx;
    ctx.api = &api;
    ctx.density = density;
    ctx.seed = seed;
    const std::string folder = folder_of(path);
    if (const std::string other = level_sharing_folder(projectDir, path, folder); !other.empty())
        bad("/path",
            "'" + path + "' would keep its textures in '" + folder + "', where the level '" + other +
                "' keeps its own: the two would overwrite each other.",
            "Rename one of the level files so the names differ, or move it under assets/ (a level under assets/ keeps "
            "its textures beside it).");
    Plan plan = parse_plan(a["plan"], lv, ctx, folder);
    for (Look& l : plan.roles) layout_look(l, folder, l.key, density);
    for (Look& l : plan.trims) layout_look(l, folder, "trim_" + l.key, density);
    check_texture_keys(plan);

    const auto stats = role_stats(lv);
    std::vector<std::string> files;
    std::int64_t pixels = 0;
    const auto count_look = [&](const Look& l) {
        for (const std::string& f : files_of(l)) files.push_back(f);
        if (l.external.empty()) pixels += std::int64_t(l.px) * l.px * (l.mask.on ? 2 : 1);
    };
    Json warnings = Json::array();
    for (const std::string& w : plan.warnings) warnings.push_back(w);

    // ---- options: variants as one picture, the level untouched ----
    if (options > 0) {
        if (!plan.trims.empty() || !plan.decals.empty())
            warnings.push_back("/plan: `options` makes variants of the roles only; the trims and decals of the plan "
                               "are ignored here and are made by the call without `options`.");
        std::vector<Look> variants;
        for (const Look& l : plan.roles) {
            if (!l.external.empty()) {
                warnings.push_back(l.pointer + ": uses an existing material, so it has no variants.");
                continue;
            }
            for (int k = 1; k <= options; ++k) variants.push_back(vary(l, k, folder, density));
        }
        if (variants.empty())
            bad("/options", "no role of the plan has a preset to make variants of.",
                "Give a role {\"preset\": ...}; a role with {\"material\"} has one look only.");
        for (const Look& l : variants) count_look(l);
        files.push_back(folder + "/options/options.json");
        check_caps(files, pixels, "/options");
        std::sort(files.begin(), files.end());
        files.erase(std::unique(files.begin(), files.end()), files.end());
        Json result = Json::object({{"path", path},
                                    {"stage", "options"},
                                    {"dryRun", dryRun},
                                    {"options", options},
                                    {"files", Json(files)},
                                    {"texelsPerMetre", density},
                                    {"warnings", warnings}});
        if (dryRun) return result;
        Json recipeItems = Json::array();
        std::vector<Json> sheetItems;
        int n = 0;
        for (const Look& l : variants) {
            generate_look(registry, projectDir, l);
            ++n;
            const auto it = stats.find(l.key);
            const std::size_t faces = it == stats.end() ? 0 : it->second.faces;
            const double area = it == stats.end() ? 0 : it->second.area;
            const std::string label = l.key + " " + std::to_string(l.variant) + "/" + std::to_string(options) + ": " +
                                      l.tex.value("preset", std::string()) + " seed " +
                                      std::to_string(l.tex.value("seed", std::int64_t(0)));
            sheetItems.push_back(Json::object({{"image", l.baseRel}, {"label", label}, {"candidate", false}}));
            const LevelMaterial m = slot_of(l);
            recipeItems.push_back(Json::object({{"n", n},
                                                {"role", l.key},
                                                {"variant", l.variant},
                                                {"label", label},
                                                {"slot", Json::object({{"name", m.name},
                                                                       {"material", m.material},
                                                                       {"texture", m.texture},
                                                                       {"metresPerTile", m.metresPerTile}})},
                                                {"record", record_of(l, faces, area)}}));
        }
        Json recipe = Json::object({{"format", "factoria.level-texture-options/1"},
                                    {"level", path},
                                    {"brief", brief},
                                    {"texelsPerMetre", density},
                                    {"items", recipeItems}});
        // a second call over the same folder rewrites the recipe and the pictures: the id tells a sheet of the first call from the second's
        const std::string recipeId = sha256_hex(recipe.dump()).substr(0, 16);
        recipe["id"] = recipeId;
        if (!tooling_detail::write_file(ad::project_write_file(projectDir, folder + "/options/options.json"),
                                        recipe.dump(2) + "\n"))
            throw CommandError("failed", "level.texture: cannot write " + folder + "/options/options.json.",
                               "Close whatever has the file open and call again.");
        Json meta = Json::object({{"kind", kLevelTextureSheetKind},
                                  {"level", path},
                                  {"recipe", folder + "/options/options.json"},
                                  {"recipeId", recipeId}});
        ReviewOutcome sheet = review_sheet(
            projectDir,
            Json::object({{"items", Json(sheetItems)}, {"label", "Look of " + stem_of(path)}, {"meta", meta}}));
        if (!sheet.ok)
            throw CommandError(sheet.code.empty() ? "failed" : sheet.code,
                               "level.texture: review.sheet failed: " + sheet.message, sheet.hint);
        result["sheet"] = sheet.value.value("sheet", Json());
        result["manifest"] = sheet.value.value("manifest", Json());
        result["items"] = sheet.value.value("items", Json::array());
        if (sheet.value.contains("$image")) result["$image"] = sheet.value["$image"];
        result["nextSteps"] =
            Json::array({"Show the picture to the person and ask for ONE number, then review.pick {sheet, n}: the slot "
                         "of that role in the level becomes the chosen look. Pick one number per role: make the sheet "
                         "again for another role.",
                         "Nothing in the level changed yet (`texturing` and the slots are written by the pick)."});
        return result;
    }

    // ---- the build ----
    for (const Look& l : plan.roles) count_look(l);
    for (const Look& l : plan.trims) count_look(l);
    for (const Decal& d : plan.decals) {
        files.push_back(d.texture);
        pixels += std::int64_t(d.px) * d.px;
    }
    check_caps(files, pixels, "/plan");
    std::sort(files.begin(), files.end());
    files.erase(std::unique(files.begin(), files.end()), files.end());
    std::vector<const Look*> all;
    for (const Look& l : plan.roles) all.push_back(&l);
    for (const Look& l : plan.trims) all.push_back(&l);
    if (lv.doc.materials.size() + new_slots(lv.doc, all) > std::size_t(kLevelMaxMaterials))
        bad("/plan",
            "the level has " + std::to_string(lv.doc.materials.size()) + " material slots and the plan adds " +
                std::to_string(new_slots(lv.doc, all)) + "; the most is " + std::to_string(kLevelMaxMaterials) + ".",
            "Remove slots the level no longer uses (level.info lists them), or texture fewer roles and trims.");

    Json result = Json::object({{"path", path},
                                {"stage", "build"},
                                {"dryRun", dryRun},
                                {"folder", folder},
                                {"texelsPerMetre", density},
                                {"files", Json(files)}});
    Json roleRecords = Json::object(), trimRecords = Json::object(), decalRecords = Json::array();
    const auto trim_totals = [&](const std::string& kind) {
        std::pair<std::size_t, double> t{0, 0};
        for (const LevelTrim& tr : lv.roles.trims)
            if (kind == level_trim_kind_name(tr.kind)) {
                ++t.first;
                t.second += tr.length;
            }
        return t;
    };
    for (const Look& l : plan.roles) {
        const auto it = stats.find(l.key);
        roleRecords[l.key] =
            record_of(l, it == stats.end() ? 0 : it->second.faces, it == stats.end() ? 0 : it->second.area);
    }
    for (const Look& l : plan.trims) {
        const auto t = trim_totals(l.key);
        Json rec = record_of(l, 0, 0);
        rec.erase("faces");
        rec.erase("area");
        rec["count"] = t.first;
        rec["totalLength"] = r3(t.second);
        rec["height"] = l.height;
        rec["depth"] = l.depth;
        trimRecords[l.key] = rec;
    }
    for (const Decal& d : plan.decals) {
        std::size_t count = 0;
        if (std::find(trim_kinds().begin(), trim_kinds().end(), d.on) != trim_kinds().end())
            count = trim_totals(d.on).first;
        else if (stats.count(d.on))
            count = stats.at(d.on).surfaces;
        decalRecords.push_back(Json::object(
            {{"name", d.name}, {"on", d.on}, {"texture", d.texture}, {"size", d.size}, {"places", count}}));
    }
    result["roles"] = roleRecords;
    result["trims"] = trimRecords;
    result["decals"] = decalRecords;
    result["warnings"] = warnings;
    if (dryRun) return result;

    for (const Look& l : plan.roles) generate_look(registry, projectDir, l);
    for (const Look& l : plan.trims) generate_look(registry, projectDir, l);
    for (const Decal& d : plan.decals) make_texture(registry, d.pointer, d.tex, d.texture, d.px);

    // the document last: a failure above leaves files that the same plan writes again and a level that did not change
    Json restore = canonical_doc_text_json(path);
    for (const Look& l : plan.roles) {
        set_slot(lv, l, l.pointer);
        const RoleName* rn = find_role(l.key);
        assign_role(lv, rn->role, l.slot);
    }
    for (const Look& l : plan.trims) set_slot(lv, l, l.pointer);
    // A plan of some roles does not forget what an earlier call made for the others: their records, plan entries and files stay.
    const Json old = lv.doc.texturing.is_object() ? lv.doc.texturing : Json::object();
    const auto merged_object = [&](const Json& before, const Json& fresh) {
        Json out = before.is_object() ? before : Json::object();
        if (fresh.is_object())
            for (auto it = fresh.begin(); it != fresh.end(); ++it) out[it.key()] = it.value();
        return out;
    };
    const auto merged_decals = [&](const Json& before, const Json& fresh) {
        Json out = Json::array();
        std::set<std::string> names;
        if (fresh.is_array())
            for (const Json& d : fresh) names.insert(d.is_object() ? d.value("name", std::string()) : std::string());
        if (before.is_array())
            for (const Json& d : before)
                if (!d.is_object() || !names.count(d.value("name", std::string()))) out.push_back(d);
        if (fresh.is_array())
            for (const Json& d : fresh) out.push_back(d);
        return out;
    };
    Json mergedPlan = old.contains("plan") && old["plan"].is_object() ? old["plan"] : Json::object();
    mergedPlan["seed"] = plan.seed;
    if (plan.json.contains("roles"))
        mergedPlan["roles"] = merged_object(mergedPlan.value("roles", Json()), plan.json["roles"]);
    if (plan.json.contains("trims"))
        mergedPlan["trims"] = merged_object(mergedPlan.value("trims", Json()), plan.json["trims"]);
    if (plan.json.contains("decals"))
        mergedPlan["decals"] = merged_decals(mergedPlan.value("decals", Json()), plan.json["decals"]);
    std::set<std::string> allFiles(files.begin(), files.end());
    if (old.contains("files") && old["files"].is_array())
        for (const Json& f : old["files"])
            if (f.is_string()) allFiles.insert(f.get<std::string>());
    Json texturing = Json::object(
        {{"version", 1},
         {"brief",
          brief.empty() && old.contains("brief") && old["brief"].is_string() ? old["brief"].get<std::string>() : brief},
         {"seed", plan.seed},
         {"texelsPerMetre", density},
         {"folder", folder},
         {"plan", mergedPlan},
         {"roles", merged_object(old.value("roles", Json()), roleRecords)},
         {"trims", merged_object(old.value("trims", Json()), trimRecords)},
         {"decals", merged_decals(old.value("decals", Json()), decalRecords)},
         {"files", Json(std::vector<std::string>(allFiles.begin(), allFiles.end()))}});
    lv.doc.texturing = texturing;
    if (auto w = save_level_doc(path, lv.doc); !w.ok())
        throw CommandError("failed", path + ": " + w.error().message,
                           w.error().hint.empty() ? "Close whatever has the file open and call again."
                                                  : w.error().hint);
    result["slots"] = lv.doc.materials.size();
    if (restore.is_object())
        result["restore"] = restore;
    else
        result["restoreSkipped"] = "The old file is not in canonical form and is over " +
                                   std::to_string(kRestoreTextMax) + " bytes, so its text is not kept in the restore.";
    result["nextSteps"] =
        Json::array({"level.roles shows the roles again; level.info lists the slots. The recipe is in the `texturing` "
                     "section of the level; assets.regenerate remakes any texture of it.",
                     "To undo: run the command in `restore` (level.restore)."});
    return result;
}

}  // namespace

// ---- the pick ----
namespace {

struct PickItem {
    std::string level, role;
    LevelMaterial slot;
    Json record;
    std::string brief;
    double density = 128;
};

ReviewOutcome refuse(std::string message, std::string hint) {
    ReviewOutcome o;
    o.ok = false;
    o.code = "failed";
    o.message = std::move(message);
    o.hint = std::move(hint);
    return o;
}

// The recipe item the chosen swatch of the sheet stands for.
std::optional<PickItem> read_item(const std::string& projectDir, const Json& manifest, const Json& chosen,
                                  ReviewOutcome& why) {
    const Json meta = manifest.is_object() ? manifest.value("meta", Json()) : Json();
    const std::string recipe = meta.is_object() ? meta.value("recipe", std::string()) : std::string();
    if (recipe.empty()) {
        why = refuse("review.pick: the sheet does not name its recipe.",
                     "Nothing was changed. Make the sheet again with level.texture {options}.");
        return std::nullopt;
    }
    const auto bytes = tooling_detail::read_file(ad::project_file(projectDir, recipe));
    Json doc;
    if (bytes) doc = Json::parse(*bytes, nullptr, false);
    if (doc.is_discarded() || !doc.is_object() || !doc.contains("items") || !doc["items"].is_array()) {
        why = refuse("review.pick: the recipe '" + recipe + "' of the sheet is missing or broken.",
                     "Nothing was changed. Make the sheet again with level.texture {options}.");
        return std::nullopt;
    }
    if (meta.value("recipeId", Json()) != doc.value("id", Json())) {
        why = refuse("review.pick: the sheet is out of date: level.texture {options} was called again for this level "
                     "and made new pictures over the ones of this sheet.",
                     "Nothing was changed. Pick from the newest sheet (review.pick {sheet: \"latest\"}), or make the "
                     "sheet again with level.texture {options}.");
        return std::nullopt;
    }
    const int n = chosen.is_object() && chosen.value("n", Json()).is_number_integer() ? chosen["n"].get<int>() : 0;
    for (const Json& it : doc["items"]) {
        if (!it.is_object() || it.value("n", 0) != n) continue;
        PickItem p;
        p.level = doc.value("level", std::string());
        p.role = it.value("role", std::string());
        p.brief = doc.value("brief", std::string());
        p.density = doc.value("texelsPerMetre", 128.0);
        const Json s = it.value("slot", Json());
        p.slot.name = s.value("name", std::string());
        p.slot.material = s.value("material", std::string());
        p.slot.texture = s.value("texture", std::string());
        p.slot.color = LevelColor{255, 255, 255, 255};
        p.slot.roughness = 0.8f;
        p.slot.metresPerTile = float(std::clamp(s.value("metresPerTile", 2.0), 0.01, 1000.0));
        p.record = it.value("record", Json::object());
        if (!find_role(p.role) || p.slot.name.empty() || p.level.empty()) break;
        return p;
    }
    why = refuse("review.pick: the recipe has no usable entry for swatch " + std::to_string(n) + ".",
                 "Nothing was changed.");
    return std::nullopt;
}

}  // namespace

ReviewPickStep level_texture_pick_step(const std::string& projectDir) {
    struct State {
        std::string level, oldText;
        bool had = false;
    };
    auto state = std::make_shared<State>();
    ReviewPickStep step;
    step.check = [projectDir](const Json& manifest, const Json& chosen) -> ReviewOutcome {
        ad::ProjectRootGuard root(projectDir);
        ReviewOutcome why;
        const auto item = read_item(projectDir, manifest, chosen, why);
        if (!item) return why;
        if (!fs::exists(item->level))
            return refuse("review.pick: the level '" + item->level + "' of the sheet does not exist any more.",
                          "Nothing was changed.");
        auto doc = load_level_doc(item->level);
        if (!doc.ok())
            return refuse("review.pick: " + doc.error().message, "Nothing was changed. Fix the level first.");
        if (level_material_index(*doc, item->slot.name) < 0 && doc->materials.size() >= std::size_t(kLevelMaxMaterials))
            return refuse("review.pick: the level has all " + std::to_string(kLevelMaxMaterials) +
                              " material slots in use.",
                          "Nothing was changed. Remove slots the level no longer uses.");
        return ReviewOutcome{};
    };
    step.apply = [projectDir, state](const Json& manifest, const Json& chosen, const std::string&) -> ReviewOutcome {
        ad::ProjectRootGuard root(projectDir);
        ReviewOutcome why;
        const auto item = read_item(projectDir, manifest, chosen, why);
        if (!item) return why;
        try {
            *state = State{};
            state->level = item->level;
            if (auto t = fs::read_text(item->level); t.ok()) {
                state->oldText = *t;
                state->had = true;
            }
            Level lv = load_level(item->level);
            auto set = level_set_material_slot(lv.doc, item->slot);
            if (!set.ok()) return refuse("review.pick: " + set.error().message, "Nothing was changed.");
            const RoleName* rn = find_role(item->role);
            const std::size_t faces = assign_role(lv, rn->role, item->slot.name);
            Json tex = lv.doc.texturing.is_object() ? lv.doc.texturing : Json::object({{"version", 1}});
            if (!tex.contains("roles") || !tex["roles"].is_object()) tex["roles"] = Json::object();
            Json rec = item->record;
            rec["faces"] = faces;
            tex["roles"][item->role] = rec;
            tex["brief"] = item->brief;
            lv.doc.texturing = tex;
            if (auto w = save_level_doc(item->level, lv.doc); !w.ok())
                return refuse("review.pick: " + w.error().message, "Nothing was changed.");
            ReviewOutcome out;
            out.value = Json::object({{"level", item->level},
                                      {"role", item->role},
                                      {"slot", item->slot.name},
                                      {"material", item->slot.material},
                                      {"faces", faces}});
            return out;
        } catch (const CommandError& e) {
            return refuse(std::string("review.pick: ") + e.what(), e.hint.empty() ? "Nothing was changed." : e.hint);
        }
    };
    step.undo = [projectDir, state]() -> std::string {
        ad::ProjectRootGuard root(projectDir);
        if (state->level.empty() || !state->had) return std::string();
        if (auto w = fs::write_text(state->level, state->oldText); !w.ok())
            return "Could not put back " + state->level + ": " + w.error().message;
        return std::string();
    };
    return step;
}

void register_level_texture_commands(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = "level.texture";
    info.category = "scene";
    info.readOnly = false;
    info.summary = "Texture a greybox level by surface role: without `plan` a skeleton for the AI, with `plan` the "
                   "textures, materials and slots.";
    info.description =
        "Two calls. 1) {path, brief}: reads the level (never writes) and returns the roles present with faces and "
        "area, the slots, the "
        "texture presets and their keys, the trim and decal places, a suggested metresPerTile per role and the exact "
        "`plan` shape "
        "with a filled example. 2) {path, brief, plan}: writes one *.material.json per role (its graph mixes a base "
        "and an overlay by "
        "world height when the role has lowMask or heightMask), the textures through assets.generate_texture "
        "(assets.regenerate remakes "
        "them), points the slots of the level at them and records brief, plan and density in the level's `texturing`. "
        "The same plan "
        "and seed write the same bytes. `options` 2 to 4 makes that many looks per role as one review.sheet picture "
        "instead and "
        "changes nothing until review.pick. Example: level.texture {\"path\": \"levels/hall.level.json\", \"brief\": "
        "\"damp "
        "brick cellar\", \"plan\": {\"roles\": {\"wall\": {\"preset\": \"brick\"}}}}." FA_COMMAND_DETAILS
        "The command resolves no natural language: the calling AI turns the brief into the plan. Roles: floor, wall, "
        "ceiling, tread, "
        "riser, ground, trim. A role entry is {preset, color?, accent?, scale?, seed?, metresPerTile?, <any key of "
        "assets.generate_texture>, lowMask?|heightMask? {height, blend, preset ...}} or {material: an existing "
        "*.material.json}. "
        "`height` of a mask is a world y in metres (the overlay is below it for lowMask, above it for heightMask). "
        "`trims` takes "
        "skirting, crown, outerCorner and openingFrame (a slot `trim_<kind>` and a record of how many places the level "
        "has: trims are "
        "derived placements, not geometry); `decals` makes one texture each and records where it goes. Texture size "
        "comes from the "
        "level's ONE texel density (the `texelsPerMetre` argument when given, which is then kept in the level; else "
        "the level's own; else 128), clamped to 8..2048 pixels. Files go to "
        "<level folder>/<level name>/ when the level is under assets/, else assets/textures/levels/<level name>/. The "
        "document is "
        "written last; the result's `restore` is the level.restore call that undoes the build. Limits: 7 roles, 4 "
        "trims, 8 decals, 128 "
        "files and 64 million texels per call, 64 slots per level. Errors name the pointer into `plan` and suggest the "
        "nearest name. "
        "`dryRun` lists the files and writes nothing.";
    info.inputSchema = Json::parse(R"({"type":"object","additionalProperties":false,"required":["path"],"properties":{
        "path":{"type":"string","description":"Project path of the level document, e.g. levels/hall.level.json."},
        "brief":{"type":"string","description":"What the level should look like, in words (up to 2000 characters). Kept in the level's texturing section; the command does not interpret it."},
        "plan":{"type":"object","description":"The look per role: {seed?, roles: {wall: {preset, color?, accent?, scale?, metresPerTile?, lowMask?|heightMask?}}, trims?, decals?}. Left out: the command returns the skeleton and an example."},
        "options":{"type":"integer","minimum":2,"maximum":4,"description":"With a plan: make this many looks per role as swatches of one review.sheet and change nothing until review.pick."},
        "seed":{"type":"integer","minimum":0,"maximum":1000000000,"description":"The base seed of the plan when the plan has none (default 1). Each role adds its own offset."},
        "texelsPerMetre":{"type":"number","minimum":8,"maximum":2048,"description":"The texel density to use and keep in the level (default: the level's own, else 128)."},
        "dryRun":{"type":"boolean","description":"With a plan: check it and list the files and records without writing anything."}}})");
    ad::mark_paths(info.inputSchema, "write", {"path"});
    registry.add(info, [&registry, projectDir](const Json& a) { return build(registry, projectDir, a); });
    declare_command_capabilities(registry, {{"level.texture", capability_sets::writes_project()}});
}

}  // namespace fa
