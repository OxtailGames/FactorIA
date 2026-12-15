// sprite.generate: the family table, the parameter reader and the helpers the families share (sprite_gen_internal.h).
#include <algorithm>
#include <cmath>
#include <format>

#include "assets_internal.h"
#include "fa/core/strings.h"
#include "sprite_gen_internal.h"

namespace fa::assets_detail {

SpriteParamDef sprite_int_param(const char* name, int min, int max, int def, const char* doc) {
    SpriteParamDef p;
    p.name = name;
    p.type = "integer";
    p.min = min;
    p.max = max;
    p.defInt = def;
    p.doc = doc;
    return p;
}

SpriteParamDef sprite_enum_param(const char* name, std::vector<std::string> values, const char* def, const char* doc) {
    SpriteParamDef p;
    p.name = name;
    p.type = "enum";
    p.values = std::move(values);
    p.defString = def;
    p.doc = doc;
    return p;
}

SpriteParamDef sprite_bool_param(const char* name, bool def, const char* doc) {
    SpriteParamDef p;
    p.name = name;
    p.type = "boolean";
    p.defBool = def;
    p.doc = doc;
    return p;
}

// ---- the table --------------------------------------------------------------------------------------------------------------

const std::vector<const SpriteFamily*>& sprite_families() {
    static const std::vector<const SpriteFamily*> table = {
        &kCreatureFamily, &kFishFamily, &kShipFamily, &kPlantFamily, &kFaceFamily, &kCreaturePartsFamily,
    };
    return table;
}

const SpriteFamily* find_sprite_family(const std::string& id) {
    for (const SpriteFamily* f : sprite_families())
        if (f->id == id) return f;
    return nullptr;
}

std::vector<std::string> sprite_family_ids() {
    std::vector<std::string> ids;
    for (const SpriteFamily* f : sprite_families()) ids.push_back(f->id);
    return ids;
}

// ---- parameters -------------------------------------------------------------------------------------------------------------

Json sprite_resolve_params(const char* command, const SpriteFamily& family, const Json& given) {
    std::vector<std::string> names;
    for (const SpriteParamDef& d : family.params) names.push_back(d.name);
    if (given.is_object())
        for (auto it = given.begin(); it != given.end(); ++it)
            if (std::find(names.begin(), names.end(), it.key()) == names.end())
                arg_error(command, "/params/" + it.key(),
                          std::format("'{}' is not a parameter of kind '{}'.", it.key(), family.id),
                          did_you_mean(it.key(), names) + " sprite.generators lists the parameters of every kind.");
    Json out = Json::object();
    for (const SpriteParamDef& d : family.params) {
        const std::string pointer = "/params/" + d.name;
        const Json* v =
            given.is_object() && given.contains(d.name) && !given[d.name].is_null() ? &given[d.name] : nullptr;
        if (d.type == "integer") {
            if (!v) {
                out[d.name] = d.defInt;
                continue;
            }
            if (!v->is_number_integer())
                arg_error(command, pointer, "expected a whole number, got " + describe_json_value(*v) + ".",
                          std::format("{}: {} to {}, default {}. {}", d.name, d.min, d.max, d.defInt, d.doc));
            const long long n = v->get<long long>();
            if (n < d.min || n > d.max)
                arg_error(command, pointer, std::format("{} is outside {} to {}.", n, d.min, d.max),
                          std::format("Default {}. {}", d.defInt, d.doc));
            out[d.name] = int(n);
        } else if (d.type == "enum") {
            if (!v) {
                out[d.name] = d.defString;
                continue;
            }
            if (!v->is_string() || std::find(d.values.begin(), d.values.end(), v->get<std::string>()) == d.values.end())
                arg_error(command, pointer,
                          v->is_string()
                              ? "'" + v->get<std::string>() + "' is not one of " + join(d.values, ", ") + "."
                              : "expected one of " + join(d.values, ", ") + ", got " + describe_json_value(*v) + ".",
                          (v->is_string() ? did_you_mean(v->get<std::string>(), d.values) + " " : std::string()) +
                              "Default '" + d.defString + "'. " + d.doc);
            out[d.name] = *v;
        } else {
            if (!v) {
                out[d.name] = d.defBool;
                continue;
            }
            if (!v->is_boolean())
                arg_error(command, pointer, "expected true or false, got " + describe_json_value(*v) + ".",
                          std::format("Default {}. {}", d.defBool, d.doc));
            out[d.name] = *v;
        }
    }
    return out;
}

Json sprite_family_json(const SpriteFamily& family) {
    Json params = Json::array();
    for (const SpriteParamDef& d : family.params) {
        Json p = Json::object({{"name", d.name}, {"type", d.type}, {"doc", d.doc}});
        if (d.type == "integer") {
            p["min"] = d.min;
            p["max"] = d.max;
            p["default"] = d.defInt;
        } else if (d.type == "enum") {
            p["values"] = d.values;
            p["default"] = d.defString;
        } else {
            p["default"] = d.defBool;
        }
        params.push_back(std::move(p));
    }
    Json defaults = Json::object();
    for (const Json& p : params) defaults[p["name"].get<std::string>()] = p["default"];
    SpriteInput in;
    in.params = defaults;
    int w = 0, h = 0;
    if (family.dimensions) family.dimensions(in, w, h);
    return Json::object({{"kind", family.id},
                         {"output", family.makeParts ? "folder" : "picture"},
                         {"doc", family.doc},
                         {"defaultWidth", w},
                         {"defaultHeight", h},
                         {"params", params}});
}

std::vector<std::string> sprite_part_names(const SpriteFamily& family, const Json& resolvedParams) {
    if (!family.partNames) return {};
    SpriteInput in;
    in.params = resolvedParams;
    return family.partNames(in);
}

SpriteMade sprite_make(const SpriteFamily& family, const Json& resolvedParams, std::uint32_t seed) {
    SpriteInput in;
    in.params = resolvedParams;
    in.seed = seed;
    return family.make(in);
}

// ---- helpers ----------------------------------------------------------------------------------------------------------------

Rng sprite_rng(std::uint32_t seed, const char* salt) {
    std::uint64_t h = 1469598103934665603ULL;  // FNV-1a of the salt, then splitmix64 of the seed with it
    for (const char* c = salt; *c; ++c) h = (h ^ std::uint8_t(*c)) * 1099511628211ULL;
    std::uint64_t z = h + 0x9e3779b97f4a7c15ULL * (std::uint64_t(seed) + 1);
    z = (z ^ (z >> 30)) * 0xbf58476d1ce4e5b9ULL;
    z = (z ^ (z >> 27)) * 0x94d049bb133111ebULL;
    return Rng(z ^ (z >> 31));
}

int sprite_isqrt(std::int64_t v) {
    if (v <= 0) return 0;
    std::int64_t r = std::int64_t(std::sqrt(double(v)));  // an estimate; the two loops make it exact on every platform
    while (r * r > v) --r;
    while ((r + 1) * (r + 1) <= v) ++r;
    return int(r);
}

int sprite_add_ramps(PixelPalette& pal, const RampSpec& spec) {
    auto made = generate_ramps(spec);
    if (!made.ok()) fail("failed", "sprite.generate: the palette could not be made: " + made.error().message);
    const int first = int(pal.ramps.size());
    for (const Ramp& r : *made) {
        std::vector<int> indices;
        for (std::size_t s = 0; s < r.colours.size(); ++s) {
            PixelPalette::Entry e;
            e.name = std::format("ramp{}_{}", pal.ramps.size(), s);
            e.rgb = {r.colours[s].r, r.colours[s].g, r.colours[s].b};
            indices.push_back(int(pal.entries.size()));
            pal.entries.push_back(std::move(e));
        }
        pal.ramps.push_back(std::move(indices));
    }
    return first;
}

SpriteExtras sprite_add_extras(PixelPalette& pal) {
    const auto add = [&](const char* name, std::uint8_t r, std::uint8_t g, std::uint8_t b) {
        PixelPalette::Entry e;
        e.name = name;
        e.rgb = {r, g, b};
        pal.entries.push_back(std::move(e));
        return int(pal.entries.size()) - 1;
    };
    SpriteExtras x;
    x.white = add("white", 0xf2, 0xf2, 0xf2);
    x.ink = add("ink", 0x16, 0x16, 0x1e);
    x.gold = add("gold", 0xff, 0xd0, 0x40);
    x.ember = add("ember", 0xff, 0x70, 0x20);
    x.rose = add("rose", 0xb0, 0x40, 0x4a);
    return x;
}

std::vector<double> sprite_hues(Rng& rng, int base, int count) {
    const int start = base >= 0 ? base : rng.range_int(0, 359);
    std::vector<double> hues;
    for (int k = 0; k < count; ++k) hues.push_back(double((start + k * 360 / count) % 360));
    return hues;
}

int sprite_keep_component(IndexGrid& g, int sx, int sy) {
    std::vector<int> label(g.v.size(), -1);
    std::vector<int> sizes;
    std::vector<int> stack;
    for (int y = 0; y < g.h; ++y)
        for (int x = 0; x < g.w; ++x) {
            const std::size_t at = std::size_t(y) * g.w + x;
            if (g.v[at] < 0 || label[at] >= 0) continue;
            const int id = int(sizes.size());
            sizes.push_back(0);
            stack.assign(1, int(at));
            label[at] = id;
            while (!stack.empty()) {
                const int cur = stack.back();
                stack.pop_back();
                ++sizes[std::size_t(id)];
                const int cx = cur % g.w, cy = cur / g.w;
                for (int dy = -1; dy <= 1; ++dy)
                    for (int dx = -1; dx <= 1; ++dx) {
                        const int nx = cx + dx, ny = cy + dy;
                        if (!g.inside(nx, ny)) continue;
                        const std::size_t n = std::size_t(ny) * g.w + nx;
                        if (g.v[n] < 0 || label[n] >= 0) continue;
                        label[n] = id;
                        stack.push_back(int(n));
                    }
            }
        }
    if (sizes.size() < 2) return 0;
    int best = 0;
    if (g.inside(sx, sy) && label[std::size_t(sy) * g.w + sx] >= 0)
        best = label[std::size_t(sy) * g.w + sx];
    else
        for (std::size_t i = 1; i < sizes.size(); ++i)
            if (sizes[i] > sizes[std::size_t(best)]) best = int(i);
    int removed = 0;
    for (std::size_t i = 0; i < g.v.size(); ++i)
        if (g.v[i] >= 0 && label[i] != best) {
            g.v[i] = -1;
            ++removed;
        }
    return removed;
}

int sprite_fill_holes(IndexGrid& g, int colour) {
    std::vector<std::uint8_t> outside(g.v.size(), 0);
    std::vector<int> stack;
    const auto push = [&](int x, int y) {
        if (!g.inside(x, y)) return;
        const std::size_t at = std::size_t(y) * g.w + x;
        if (g.v[at] >= 0 || outside[at]) return;
        outside[at] = 1;
        stack.push_back(int(at));
    };
    for (int x = 0; x < g.w; ++x) {
        push(x, 0);
        push(x, g.h - 1);
    }
    for (int y = 0; y < g.h; ++y) {
        push(0, y);
        push(g.w - 1, y);
    }
    while (!stack.empty()) {
        const int cur = stack.back();
        stack.pop_back();
        const int cx = cur % g.w, cy = cur / g.w;
        push(cx + 1, cy);
        push(cx - 1, cy);
        push(cx, cy + 1);
        push(cx, cy - 1);
    }
    int filled = 0;
    for (std::size_t i = 0; i < g.v.size(); ++i)
        if (g.v[i] < 0 && !outside[i]) {
            g.v[i] = colour;
            ++filled;
        }
    return filled;
}

PixelMask sprite_mask_of(const IndexGrid& g, const std::vector<std::uint8_t>& skip) {
    PixelMask mask(g.v.size(), 0);
    for (std::size_t i = 0; i < g.v.size(); ++i) mask[i] = g.v[i] >= 0 && !(i < skip.size() && skip[i]) ? 1 : 0;
    return mask;
}

SpriteParamDef sprite_hue_param() {
    return sprite_int_param(
        "hue", -1, 359, -1,
        "Hue of the first colour ramp in degrees (0 pink-red, 90 yellow, 180 cyan, 270 blue); -1 takes it "
        "from the seed.");
}
SpriteParamDef sprite_shades_param() {
    return sprite_int_param("shades", 3, 5, 4,
                            "Colours in each ramp, darkest to lightest (the base colour is the middle one).");
}
SpriteParamDef sprite_outline_param() {
    return sprite_bool_param("outline", true,
                             "Draw a one-pixel outline around the shape, in the darkest colour of its ramp.");
}
SpriteParamDef sprite_shade_param() {
    return sprite_bool_param("shade", true,
                             "Shade the shape: a darker band away from the light and a lighter edge towards it.");
}

void sprite_finish(SpriteMade& made, const SpriteInput& in, double lightDegrees,
                   const std::vector<std::uint8_t>& skipShade) {
    if (in.b("shade")) {
        PixelShade s;
        s.lightDegrees = lightDegrees;
        s.shadowWidth = std::max(1, std::min(made.grid.w, made.grid.h) / 12);
        s.shadowLevels = 1;
        s.highlightWidth = 1;
        s.highlightLevels = 1;
        pixel_shade(made.grid, made.palette, s, sprite_mask_of(made.grid, skipShade));
    }
    if (in.b("outline")) {
        PixelOutline o;
        o.colour = PixelOutline::Colour::RampDarkest;
        pixel_outline(made.grid, made.palette, o);
    }
}

Image sprite_render(const SpriteMade& made, int scale) {
    const Image base = index_grid_image(made.grid, made.palette);
    if (scale <= 1) return base;
    Image out;
    out.width = base.width * scale;
    out.height = base.height * scale;
    out.rgba.resize(std::size_t(out.width) * out.height * 4);
    for (int y = 0; y < out.height; ++y)
        for (int x = 0; x < out.width; ++x)
            std::copy_n(&base.rgba[(std::size_t(y / scale) * base.width + x / scale) * 4], 4,
                        &out.rgba[(std::size_t(y) * out.width + x) * 4]);
    return out;
}

}  // namespace fa::assets_detail
