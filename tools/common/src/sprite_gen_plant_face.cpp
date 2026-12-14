// sprite.generate kinds "plant" (a branching plant: a turtle that forks at every node, with leaves and flowers at the tips) and "face"
// (a front view of a head, mirrored).
#include <array>
#include <cstdlib>
#include <functional>

#include "sprite_gen_internal.h"

namespace fa::assets_detail {

namespace {

// ---- plant --------------------------------------------------------------------------------------------------------------------

// The sixteen directions of the turtle in steps of 22.5 degrees counter-clockwise from +x, as (cos, sin) in thousandths. A table, not
// sin and cos: the picture is the same on every platform. Direction 4 is straight up.
constexpr std::array<std::array<int, 2>, 16> kDirections = {{{1000, 0},
                                                             {924, 383},
                                                             {707, 707},
                                                             {383, 924},
                                                             {0, 1000},
                                                             {-383, 924},
                                                             {-707, 707},
                                                             {-924, 383},
                                                             {-1000, 0},
                                                             {-924, -383},
                                                             {-707, -707},
                                                             {-383, -924},
                                                             {0, -1000},
                                                             {383, -924},
                                                             {707, -707},
                                                             {924, -383}}};

int round_div(int v, int d) { return v >= 0 ? (v + d / 2) / d : -((-v + d / 2) / d); }

void plant_dimensions(const SpriteInput& in, int& w, int& h) { w = h = in.i("size"); }

SpriteMade make_plant(const SpriteInput& in) {
    Rng rng = sprite_rng(in.seed, "plant");
    const int n = in.i("size"), steps = in.i("shades"), depth = in.i("depth"), branching = in.i("branching"),
              spread = in.i("spread"), flowers = in.i("flowers");
    SpriteMade m;
    m.grid = IndexGrid(n, n);
    RampSpec wood;
    wood.hues = {55.0};
    wood.steps = steps;
    wood.satEnds = 0.3;
    wood.satMiddle = 0.5;
    wood.valueMin = 0.22;
    wood.valueMax = 0.7;
    RampSpec leaf;
    leaf.hues = {135.0};
    leaf.steps = steps;
    RampSpec bloom;
    bloom.hues = sprite_hues(rng, in.i("flowerHue"), 1);
    bloom.steps = steps;
    const int woodRamp = sprite_add_ramps(m.palette, wood), leafRamp = sprite_add_ramps(m.palette, leaf),
              bloomRamp = sprite_add_ramps(m.palette, bloom);
    const SpriteExtras ex = sprite_add_extras(m.palette);
    const int stem = sprite_ramp_index(m.palette, woodRamp, steps / 2),
              green = sprite_ramp_index(m.palette, leafRamp, steps / 2),
              petal = sprite_ramp_index(m.palette, bloomRamp, steps / 2);

    // The length of the trunk so that the first node, every child at 72% of its parent, reaches about the top of the picture.
    int sum = 0, factor = 1000;
    for (int d = 0; d <= depth; ++d) {
        sum += factor;
        factor = factor * 72 / 100;
    }
    const int trunk = std::max(3, (n - 4) * 1000 * 11 / 10 / sum);
    struct Tip {
        int x, y;
    };
    std::vector<Tip> tips;
    const std::function<void(int, int, int, int, int)> grow = [&](int x, int y, int dir, int len, int left) {
        const int ex2 = x + round_div(kDirections[std::size_t(dir)][0] * len, 1000),
                  ey2 = y - round_div(kDirections[std::size_t(dir)][1] * len, 1000);
        for (const PixelPoint& p : pixel_line({x, y}, {ex2, ey2})) {
            m.grid.set(p.x, p.y, stem);
            if (left == depth && n >= 24) m.grid.set(p.x + 1, p.y, stem);  // a thicker trunk
        }
        if (left == 0 || len < 2) {
            tips.push_back({ex2, ey2});
            return;
        }
        for (int c = 0; c < branching; ++c) {
            int turn = spread * (2 * c - (branching - 1));
            if (branching == 1) turn = rng.range_int(-1, 1) * spread;
            turn += rng.range_int(-1, 1);
            const int child = std::clamp(dir + turn, 1, 7);  // upwards only
            const int childLen = std::max(2, len * rng.range_int(62, 82) / 100);
            grow(ex2, ey2, child, childLen, left - 1);
        }
    };
    grow(n / 2, n - 2, 4, trunk, depth);

    std::vector<std::uint8_t> leafMask(m.grid.v.size(), 0);
    const int radius = n >= 48 ? 2 : (n >= 24 ? 1 : 0);
    for (const Tip& t : tips) {
        const bool bloomHere = rng.range_int(0, 99) < flowers;
        const int colour = bloomHere ? petal : green;
        const auto paint = [&](int x, int y, int c, bool shaded) {
            if (!m.grid.inside(x, y)) return;
            m.grid.set(x, y, c);
            leafMask[std::size_t(y) * n + x] = shaded ? 1 : 0;
        };
        for (int dy = -radius; dy <= radius; ++dy)
            for (int dx = -radius; dx <= radius; ++dx)
                if (std::abs(dx) + std::abs(dy) <= std::max(1, radius + (radius > 0 ? 0 : 0)))
                    paint(t.x + dx, t.y + dy, colour, true);
        if (bloomHere) paint(t.x, t.y, ex.gold, false);
    }
    std::vector<std::uint8_t> skip(m.grid.v.size(), 0);
    for (std::size_t i = 0; i < skip.size(); ++i) skip[i] = leafMask[i] ? 0 : 1;
    sprite_finish(m, in, 135, skip);
    return m;
}

// ---- face ---------------------------------------------------------------------------------------------------------------------

void face_dimensions(const SpriteInput& in, int& w, int& h) { w = h = in.i("size"); }

SpriteMade make_face(const SpriteInput& in) {
    Rng rng = sprite_rng(in.seed, "face");
    const int n = in.i("size"), steps = in.i("shades");
    std::string mood = in.s("mood"), hairStyle = in.s("hair");
    if (mood == "auto") mood = std::array<const char*, 3>{"happy", "neutral", "sad"}[std::size_t(rng.range_int(0, 2))];
    if (hairStyle == "auto")
        hairStyle = std::array<const char*, 3>{"none", "short", "long"}[std::size_t(rng.range_int(0, 2))];
    const int tone = in.i("skin") >= 0 ? in.i("skin") : rng.range_int(0, 5);

    SpriteMade m;
    m.grid = IndexGrid(n, n);
    RampSpec skin;
    skin.hues = {double(48 + rng.range_int(0, 24))};
    skin.steps = steps;
    skin.valueMax = 0.92 - 0.10 * tone;
    skin.valueMin = skin.valueMax - 0.34;
    skin.satEnds = 0.35;
    skin.satMiddle = 0.6;
    RampSpec hairSpec;
    hairSpec.hues = sprite_hues(rng, in.i("hairHue"), 1);
    hairSpec.steps = steps;
    hairSpec.valueMin = 0.12;
    hairSpec.valueMax = 0.62;
    RampSpec iris;
    iris.hues = {double(rng.range_int(0, 359))};
    iris.steps = steps;
    const int skinRamp = sprite_add_ramps(m.palette, skin), hairRamp = sprite_add_ramps(m.palette, hairSpec),
              irisRamp = sprite_add_ramps(m.palette, iris);
    const SpriteExtras ex = sprite_add_extras(m.palette);
    const int face = sprite_ramp_index(m.palette, skinRamp, steps / 2),
              hair = sprite_ramp_index(m.palette, hairRamp, steps / 2);

    // The head: an ellipse of `headW` pixels across, from row `top` to row `chin`, tested in doubled coordinates.
    const int top = std::max(2, n * 16 / 100), chin = n - 2, H = chin - top + 1;
    const int headW = std::max(4, (n - 2) * in.i("width") / 100);
    const std::int64_t A = headW, B = H,
                       ycD = top + chin;  // semi-axes in doubled units, the middle's row in doubled units
    const auto inside = [&](int x, int y, int grow) {
        const std::int64_t dx = 2 * x - (n - 1), dy = 2 * y - ycD, a = A + grow, b = B + grow;
        return dx * dx * b * b + dy * dy * a * a < a * a * b * b;
    };
    const int hairLine = top + H * 30 / 100;
    std::vector<int> fringe(std::size_t(n), 0);  // how far the hair comes down at each distance from the middle
    for (int& f : fringe) f = rng.range_int(0, std::max(1, H / 8));
    const auto ring = [&](int x) { return std::abs(2 * x - (n - 1)) / 2; };
    for (int y = 0; y < n; ++y)
        for (int x = 0; x < n; ++x) {
            const bool head = inside(x, y, 0), wide = inside(x, y, 2);
            if (head) m.grid.set(x, y, face);
            if (hairStyle == "none" || !wide) continue;
            const bool crown = y < hairLine + fringe[std::size_t(ring(x))];
            const bool curtain = hairStyle == "long" && !head && y <= chin - H / 6;
            if (crown || curtain) m.grid.set(x, y, hair);
        }
    sprite_finish(m, in, 135, {});

    // Features, drawn after the shading and the outline, symmetric: `e` counts the pixel columns away from the middle
    // (0 is the middle column of an odd picture; an even one starts at 1).
    const int e0 = n % 2 == 0 ? 1 : 0;
    const auto put = [&](int e, int y, int colour) {
        const int x = (n - 2 * e) / 2;
        for (const int px : {x, n - 1 - x})
            if (m.grid.at(px, y) >= 0) m.grid.set(px, y, colour);
    };
    const int eyeY = top + H * 42 / 100, eyeE = std::max(e0 + 1, headW * 17 / 100),
              ew = n >= 24 ? std::max(2, n / 12) : 1, eh = n >= 32 ? 2 : 1;
    const int ink = ex.ink, iride = sprite_ramp_index(m.palette, irisRamp, steps / 2);
    for (int dy = 0; dy < eh; ++dy)
        for (int k = 0; k < ew; ++k) {
            const bool pupil = k == (ew - 1) / 2;
            put(eyeE + k, eyeY + dy, ew == 1 ? ink : (pupil ? (dy == eh - 1 ? ink : iride) : ex.white));
        }
    const int darkHair = sprite_ramp_index(m.palette, hairRamp, 0);
    for (int k = 0; k < ew + 1; ++k) {
        int y = eyeY - 2;
        if (mood == "sad" && k <= 1) y -= 1;  // the inner end of a sad brow is raised
        put(eyeE + k, y, darkHair);
    }
    put(e0, eyeY + H * 18 / 100, sprite_ramp_index(m.palette, skinRamp, steps / 2 - 1));  // the nose
    const int mouthY = top + H * 76 / 100, mouthHalf = std::max(e0 + 1, headW / 6);
    for (int e = e0; e < mouthHalf; ++e) put(e, mouthY, ex.rose);
    if (mood != "neutral") put(mouthHalf, mouthY + (mood == "happy" ? -1 : 1), ex.rose);
    return m;
}

}  // namespace

const SpriteFamily kPlantFamily = {
    "plant",
    "A branching plant grown by a turtle: a trunk that forks at every node into shorter, slightly turned children (a "
    "small "
    "L-system with seeded jitter), leaves at the tips, some tips flowering. Wood, leaves and flowers each have their "
    "own ramp; "
    "the leaves are shaded from the upper left and the whole plant outlined.",
    {sprite_int_param(
         "size", 16, 96, 32,
         "Side of the picture in pixels (it is square); the plant grows from the middle of the bottom edge."),
     sprite_int_param("depth", 1, 6, 4, "Generations of forks: more of them is a bushier plant with finer twigs."),
     sprite_int_param("branching", 1, 3, 2, "Children at every fork (1 a wavering stem, 2 a tree, 3 a fan)."),
     sprite_int_param("spread", 1, 3, 2, "How far the children turn from their parent, in steps of 22.5 degrees."),
     sprite_int_param("flowers", 0, 100, 20, "Share of the tips that flower, in percent."),
     sprite_int_param(
         "flowerHue", -1, 359, -1,
         "Hue of the flowers in degrees (0 pink-red, 90 yellow, 180 cyan, 270 blue); -1 takes it from the seed."),
     sprite_shades_param(), sprite_outline_param(), sprite_shade_param()},
    &make_plant,
    &plant_dimensions};

const SpriteFamily kFaceFamily = {
    "face",
    "A face seen from the front, mirrored: a head shaped by `width`, skin in one of six tones, hair (none, short or "
    "long) with a "
    "seeded fringe, eyes with an iris, brows, a nose and a mouth that smiles, frowns or stays flat. Shaded from the "
    "upper left and "
    "outlined.",
    {sprite_int_param("size", 16, 64, 32, "Side of the picture in pixels (it is square)."),
     sprite_int_param("width", 55, 100, 78, "How wide the head is, in percent of the picture."),
     sprite_enum_param("mood", {"happy", "neutral", "sad", "auto"}, "auto",
                       "The mouth and the brows; auto lets the seed choose."),
     sprite_enum_param("hair", {"none", "short", "long", "auto"}, "auto", "The hair; auto lets the seed choose."),
     sprite_int_param("skin", -1, 5, -1, "Skin tone from 0 (lightest) to 5 (darkest); -1 takes it from the seed."),
     sprite_int_param(
         "hairHue", -1, 359, -1,
         "Hue of the hair in degrees (0 pink-red, 90 yellow, 180 cyan, 270 blue); -1 takes it from the seed."),
     sprite_shades_param(), sprite_outline_param(), sprite_shade_param()},
    &make_face,
    &face_dimensions};

}  // namespace fa::assets_detail
