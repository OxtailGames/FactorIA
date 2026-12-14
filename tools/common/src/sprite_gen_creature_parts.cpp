// sprite.generate kind "creature_parts": a creature drawn as one picture per bone of a 2D rig template (rig2d_templates:
// quadruped, bird, humanoids, chain), so rig2d.create can put the folder together and anim2d.generate can move it.
//
// Every part is a rounded cone (a capsule whose radius changes from the joint to the tip) laid along its bone's rest direction. The
// picture is centred on the bone's segment and is `kExtentPercent` percent as long as the bone (a quarter more than its segment, so
// neighbours overlap at the joints), which is what rig2d.create reads back: for a folder with no positions it lays each picture on its
// bone's segment in a figure whose height is the median of picture size over bone length, and it finds each joint where a picture
// overlaps its parent's. Everything is integer arithmetic (sixty-fourths of a pixel) and fa::Rng, so the same seed and parameters give
// the same pictures on every platform.
#include <algorithm>
#include <cmath>
#include <cstdint>

#include "fa/core/det_math.h"
#include "rig2d_internal.h"
#include "sprite_gen_internal.h"

namespace fa::assets_detail {

namespace {

constexpr std::int64_t kSub = 64;    // sub-pixels per pixel
constexpr int kExtentPercent = 130;  // the picture's long side over the bone's length
constexpr int kMargin = 1;           // transparent pixels around the shape, for the outline
constexpr double kPi = 3.14159265358979323846;

const Rig2DTemplate& template_of(const SpriteInput& in) {
    const Rig2DTemplate* t = find_rig2d_template(in.s("template"));
    return *t;  // the enum's values are the template ids
}

void dimensions(const SpriteInput& in, int& w, int& h) {
    const Rig2DTemplate& t = template_of(in);
    h = in.i("size");
    w = std::max(1, int(std::lround(double(h) * t.aspect)));
}

std::vector<std::string> part_names(const SpriteInput& in) {
    std::vector<std::string> names;
    for (const Rig2DBoneDef& b : template_of(in).bones) names.push_back(b.name);
    return names;
}

// Diameter of a part at its joint and at its tip, in thousandths of the figure's height.
struct Dia {
    int a = 80, b = 60;
};

int body_of(const std::string& id) {
    if (id == "humanoid_side") return 150;
    if (id == "humanoid_front") return 190;
    if (id == "quadruped") return 230;
    if (id == "bird") return 270;
    return 100;
}

bool starts(const std::string& s, const char* prefix) { return s.rfind(prefix, 0) == 0; }

// The digit a numbered role ends in (tail_2 -> 2), 1 when there is none.
int number_of(const std::string& role) {
    return !role.empty() && role.back() >= '1' && role.back() <= '9' ? role.back() - '0' : 1;
}

Dia dia_of(const Rig2DTemplate& t, const Rig2DBoneDef& d) {
    const std::string& id = t.id;
    const std::string& r = d.role;
    const int body = body_of(id);
    const bool animal = id == "quadruped" || id == "bird";
    if (r == "hips") return {body, body};
    if (r == "spine") return {body * 9 / 10, body * 9 / 10};
    if (r == "chest") return {body, body * 85 / 100};
    if (r == "neck") return {body * 45 / 100, body * 40 / 100};
    if (r == "head") {
        if (id == "quadruped") return {140, 90};
        if (id == "bird") return {110, 60};
        if (id == "humanoid_front") return {160, 150};
        return {150, 140};
    }
    if (r == "arm_upper" || r == "leg_upper") return animal ? Dia{80, 62} : Dia{70, 58};
    if (r == "arm_lower" || r == "leg_lower") return animal ? Dia{62, 46} : Dia{58, 46};
    if (r == "hand" || r == "foot") return {50, 42};
    if (r == "ear") return {50, 12};
    if (starts(r, "hair")) return number_of(r) == 1 ? Dia{70, 45} : Dia{45, 12};
    if (r == "cape_1" || r == "cape_2") return {150, 150};
    if (starts(r, "tail")) {
        const int n = number_of(r);
        if (id == "bird") return {110, 40};
        return n == 1 ? Dia{70, 55} : n == 2 ? Dia{55, 40} : Dia{40, 12};
    }
    if (r == "wing") return {100, 80};
    if (r == "wing_tip") return {80, 20};
    if (starts(r, "chain")) return {70, 60};
    return {80, 60};
}

// Limbs, tail, wings and the like take the second colour; the body and head the first.
bool is_extremity(const Rig2DBoneDef& d) {
    const std::string& r = d.role;
    return starts(r, "arm") || starts(r, "leg") || r == "hand" || r == "foot" || starts(r, "wing") ||
           starts(r, "tail") || starts(r, "hair") || starts(r, "cape") || r == "ear" || starts(r, "chain");
}

struct Look {
    PixelPalette palette;
    int base = 0, baseFar = 0, alt = 0, altFar = 0, ink = 0, white = 0;
};

struct Pt {
    std::int64_t x = 0, y = 0;
};

// One part. `jitter0` and `jitter1` (percent) change its diameter at the joint and at the tip.
SpriteMade draw_part(const Rig2DTemplate& t, const Rig2DBoneDef& d, const SpriteInput& in, const Look& look,
                     int jitter0, int jitter1, bool far) {
    const int size = in.i("size"), bulk = in.i("bulk");
    const int lengthPm = int(std::lround(d.length * 1000.0));
    const int extent = std::max(6, int((std::int64_t(lengthPm) * size * kExtentPercent + 50000) / 100000));
    const std::int64_t reach =
        std::int64_t(extent - 2 * kMargin) * kSub;  // the shape's length along the bone, in sub-pixels
    const Dia dia = dia_of(t, d);
    const auto radius = [&](int pm, int jitter) {
        const std::int64_t r = std::int64_t(pm) * size * bulk * jitter * kSub / (2LL * 1000 * 100 * 100);
        return std::clamp<std::int64_t>(r, kSub, reach / 2);
    };
    const std::int64_t r0 = radius(dia.a, jitter0), r1 = radius(dia.b, jitter1);

    // the bone's direction on the screen (y down), as 1024ths
    const double rad = d.angle * kPi / 180.0;
    const std::int64_t ux = std::llround(det::f64::cos(rad) * 1024.0), uy = -std::llround(det::f64::sin(rad) * 1024.0);
    const Pt a{-ux * (reach / 2 - r0) / 1024, -uy * (reach / 2 - r0) / 1024};
    const Pt b{ux * (reach / 2 - r1) / 1024, uy * (reach / 2 - r1) / 1024};

    // a canvas symmetric about the middle of the bone's segment, so rig2d.create's centring is exact
    const std::int64_t hx = std::max({std::abs(a.x) + r0, std::abs(b.x) + r1});
    const std::int64_t hy = std::max({std::abs(a.y) + r0, std::abs(b.y) + r1});
    const int w = int(2 * ((hx + kSub - 1) / kSub + kMargin)), h = int(2 * ((hy + kSub - 1) / kSub + kMargin));

    SpriteMade m;
    m.grid = IndexGrid(w, h);
    m.palette = look.palette;
    const bool altColour = is_extremity(d);
    const int colour = altColour ? (far ? look.altFar : look.alt) : (far ? look.baseFar : look.base);
    const Pt seg{b.x - a.x, b.y - a.y};
    const std::int64_t segLen2 = seg.x * seg.x + seg.y * seg.y;
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x) {
            const Pt p{(2LL * x + 1 - w) * kSub / 2, (2LL * y + 1 - h) * kSub / 2};
            std::int64_t tn = segLen2 > 0 ? (p.x - a.x) * seg.x + (p.y - a.y) * seg.y : 0;
            tn = std::clamp<std::int64_t>(tn, 0, segLen2);
            const Pt c{a.x + (segLen2 > 0 ? seg.x * tn / segLen2 : 0), a.y + (segLen2 > 0 ? seg.y * tn / segLen2 : 0)};
            const std::int64_t r = r0 + (segLen2 > 0 ? (r1 - r0) * tn / segLen2 : 0);
            const std::int64_t dx = p.x - c.x, dy = p.y - c.y;
            if (dx * dx + dy * dy <= r * r) m.grid.set(x, y, colour);
        }

    // eyes (kept out of the shading): one on the side of a head seen from the side, a pair on one seen from the front
    std::vector<std::uint8_t> skip(m.grid.v.size(), 0);
    if (d.role == "head" && in.b("eyes")) {
        const Pt at{a.x + seg.x * 65 / 100, a.y + seg.y * 65 / 100};
        const std::int64_t rAt = r0 + (r1 - r0) * 65 / 100;
        Pt perp{uy, -ux};  // "up" of the bone on the screen
        if (perp.x - perp.y < 0) perp = {-perp.x, -perp.y};
        const bool pair = t.facing == "front";
        const bool big = rAt >= 4 * kSub;
        const auto dot = [&](int px, int py, int col) {
            if (!m.grid.inside(px, py) || m.grid.at(px, py) < 0) return;
            m.grid.set(px, py, col);
            skip[std::size_t(py) * w + px] = 1;
        };
        for (int k = 0; k < (pair ? 2 : 1); ++k) {
            const std::int64_t off = rAt * 45 / 100 * (k == 0 ? 1 : -1);
            const std::int64_t ex = at.x + perp.x * off / 1024 + std::int64_t(w) * kSub / 2;
            const std::int64_t ey = at.y + perp.y * off / 1024 + std::int64_t(h) * kSub / 2;
            const int px = int(ex / kSub), py = int(ey / kSub);
            if (big)
                for (int oy = -1; oy <= 0; ++oy)
                    for (int ox = -1; ox <= 0; ++ox) dot(px + ox, py + oy, look.white);
            dot(px, py, look.ink);
        }
    }
    sprite_finish(m, in, 135, skip);
    return m;
}

std::vector<SpritePart> make_parts(const SpriteInput& in) {
    Rng rng = sprite_rng(in.seed, "creature_parts");
    const Rig2DTemplate& t = template_of(in);
    const int colors = in.i("colors"), steps = in.i("shades");

    Look look;
    RampSpec spec;
    spec.hues = sprite_hues(rng, in.i("hue"), colors);
    spec.steps = steps;
    const int firstRamp = sprite_add_ramps(look.palette, spec);
    const SpriteExtras ex = sprite_add_extras(look.palette);
    look.ink = ex.ink;
    look.white = ex.white;
    look.base = sprite_ramp_index(look.palette, firstRamp, steps / 2);
    look.baseFar = sprite_ramp_index(look.palette, firstRamp, steps / 2 - 1);
    const int altRamp = colors > 1 ? firstRamp + 1 : firstRamp;
    const int altStep = colors > 1 ? steps / 2 : steps / 2 + 1;
    look.alt = sprite_ramp_index(look.palette, altRamp, altStep);
    look.altFar = sprite_ramp_index(look.palette, altRamp, altStep - 1);

    // The jitter is drawn once per bone that is not a right-hand twin, in the template's order; the twin reuses its left bone's.
    struct Jitter {
        int a = 100, b = 100;
    };
    std::vector<Jitter> jitter(t.bones.size());
    std::vector<SpritePart> parts;
    for (std::size_t i = 0; i < t.bones.size(); ++i) {
        const Rig2DBoneDef& d = t.bones[i];
        int twin = -1;
        if (d.side == Rig2DSide::Right) {
            const std::string left = d.name.substr(0, d.name.size() - 2) + "_l";
            twin = t.index(left);
        }
        if (twin >= 0) {
            jitter[i] = jitter[std::size_t(twin)];
        } else {
            jitter[i].a = rng.range_int(85, 115);
            jitter[i].b = rng.range_int(85, 115);
        }
        const bool far = t.facing == "side" && d.side == Rig2DSide::Right;
        SpritePart part;
        part.name = d.name;
        part.made = draw_part(t, d, in, look, jitter[i].a, jitter[i].b, far);
        parts.push_back(std::move(part));
    }
    return parts;
}

}  // namespace

const SpriteFamily kCreaturePartsFamily = {
    "creature_parts",
    "A creature drawn as a SET of pictures, one per bone of a 2D rig template, ready for rig2d.create and "
    "anim2d.generate. `out` is a "
    "FOLDER under assets/ (for example assets/creatures/beetle): it gets `<bone>.png` for every bone of the template "
    "(`arm_upper_l.png`, "
    "`head.png`, `tail_2.png`...), the names rig2d.create reads. Each part is a rounded cone laid along its bone's "
    "rest direction, "
    "a quarter longer than the bone so neighbours overlap at the joints; the body and head take the first colour ramp, "
    "limbs, tail, wings "
    "and ears the second, far-side limbs of a side view are a darker step, and the head has an eye. Seed and params "
    "change the colours "
    "and the thickness of every part. One call makes one creature: `count` and `seeds` are refused, call once per seed "
    "with another "
    "`out`.",
    {sprite_enum_param(
         "template", rig2d_template_ids(), "quadruped",
         "The 2D rig template (rig2d.templates lists them): which bones, so which pictures, the folder gets."),
     sprite_int_param(
         "size", 32, 128, 64,
         "Height of the whole figure in pixels; every part is sized from it by its bone's length (a hand of the "
         "humanoid is a few pixels at 32). sprite.generators' default width and height are the figure's box."),
     sprite_int_param(
         "bulk", 60, 140, 100,
         "How thick the parts are, in percent of the usual: low gives wiry limbs, high gives a heavy animal."),
     sprite_int_param(
         "colors", 1, 2, 2,
         "1: one colour ramp (limbs, tail, wings and ears are a lighter step of it); 2: a second ramp, half way "
         "around the hue circle, for them."),
     sprite_shades_param(), sprite_hue_param(),
     sprite_bool_param("eyes", true, "Draw an eye on the head (a pair on a head seen from the front)."),
     sprite_outline_param(), sprite_shade_param()},
    nullptr,
    &dimensions,
    1,
    &make_parts,
    &part_names};

}  // namespace fa::assets_detail
