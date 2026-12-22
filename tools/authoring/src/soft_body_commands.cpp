// softbody.outline_from_sprite: the outline of a SoftBody2D traced around the opaque pixels of the entity's Sprite, with the
// kernel that cuts foliage cards (fa/scene/card_cut.h). It changes the scene, so the editor's snapshot undo covers it.
#include <algorithm>
#include <cmath>
#include <format>
#include <functional>
#include <map>
#include <set>
#include <utility>
#include <vector>

#include "authoring_internal.h"
#include "fa/core/det_math.h"
#include "fa/core/image.h"
#include "fa/scene/bounds.h"
#include "fa/scene/card_cut.h"
#include "fa/scene/nine_slice.h"
#include "fa/scene/soft_body2d.h"
#include "fa/scene/sprite_animator.h"

namespace fa {

namespace {

// Vertices asked for when the caller says nothing: SoftBody2D.pointCount's default.
constexpr int kDefaultOutlinePoints = 24;

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

double round_to(double v, double step) { return std::round(v / step) * step; }

// The pieces a picture falls into. `visible` is row major, w x h. Holes count as part of the piece around them (the outline
// fills them), and texels that only touch at a corner are two pieces, as in the card cut.
std::vector<std::int64_t> picture_parts(const std::vector<std::uint8_t>& visible, int w, int h) {
    // Flood the transparent texels from the border: what is not reached is inside a piece.
    std::vector<std::uint8_t> state(visible.size(), 0);  // 0 = not seen, 1 = outside, 2 = counted
    std::vector<std::size_t> stack;
    auto flood = [&](std::uint8_t mark, auto&& wanted, bool corners) {
        std::int64_t count = 0;
        while (!stack.empty()) {
            const std::size_t at = stack.back();
            stack.pop_back();
            ++count;
            const int x = int(at % std::size_t(w)), y = int(at / std::size_t(w));
            for (int dy = -1; dy <= 1; ++dy)
                for (int dx = -1; dx <= 1; ++dx) {
                    if ((dx == 0 && dy == 0) || (!corners && dx != 0 && dy != 0)) continue;
                    const int nx = x + dx, ny = y + dy;
                    if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
                    const std::size_t n = std::size_t(ny) * std::size_t(w) + std::size_t(nx);
                    if (state[n] != 0 || !wanted(n)) continue;
                    state[n] = mark;
                    stack.push_back(n);
                }
        }
        return count;
    };
    auto transparent = [&](std::size_t i) { return visible[i] == 0; };
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x) {
            if (x != 0 && y != 0 && x != w - 1 && y != h - 1) continue;
            const std::size_t i = std::size_t(y) * std::size_t(w) + std::size_t(x);
            if (state[i] == 0 && transparent(i)) state[i] = 1, stack.push_back(i);
        }
    // The background may pass between two opaque texels that only touch at a corner.
    flood(1, transparent, true);
    std::vector<std::int64_t> parts;
    auto inside = [&](std::size_t i) { return state[i] != 1; };
    for (std::size_t i = 0; i < visible.size(); ++i) {
        if (state[i] != 0 || visible[i] == 0) continue;
        state[i] = 2;
        stack.push_back(i);
        parts.push_back(flood(2, inside, false));
    }
    return parts;
}

// The outline of the one polygon of a card cut, in order, in texels.
std::vector<Vec2> boundary_loop(const CardCutResult& cut) {
    std::set<std::pair<std::uint32_t, std::uint32_t>> edges;
    for (std::size_t t = 0; t + 2 < cut.indices.size(); t += 3)
        for (int k = 0; k < 3; ++k)
            edges.insert({cut.indices[t + std::size_t(k)], cut.indices[t + std::size_t((k + 1) % 3)]});
    std::map<std::uint32_t, std::uint32_t> next;  // the edges only one triangle has
    for (const auto& [a, b] : edges)
        if (!edges.contains({b, a})) next[a] = b;
    std::vector<Vec2> loop;
    if (next.empty()) return loop;
    const std::uint32_t first = next.begin()->first;
    std::uint32_t at = first;
    do {
        loop.push_back({cut.positions[std::size_t(at) * 2], cut.positions[std::size_t(at) * 2 + 1]});
        const auto it = next.find(at);
        if (it == next.end()) break;
        at = it->second;
    } while (at != first && loop.size() <= next.size());
    return loop;
}

// `loop` with points added along its edges, the longest first, until it has `count`: a soft body bends at its points, so a
// picture with long straight sides (a square) gets some along them too. The shape is the same.
std::vector<Vec2> spread_points(const std::vector<Vec2>& loop, int count) {
    const std::size_t n = loop.size();
    std::vector<int> pieces(n, 1);
    std::vector<float> lengths(n);
    for (std::size_t i = 0; i < n; ++i) lengths[i] = length(loop[(i + 1) % n] - loop[i]);
    for (int total = int(n); total < count; ++total) {
        std::size_t best = 0;
        for (std::size_t i = 1; i < n; ++i)
            if (lengths[i] / float(pieces[i]) > lengths[best] / float(pieces[best]) * 1.0001f) best = i;
        ++pieces[best];
    }
    std::vector<Vec2> out;
    for (std::size_t i = 0; i < n; ++i) {
        const Vec2 a = loop[i], b = loop[(i + 1) % n];
        for (int k = 0; k < pieces[i]; ++k) out.push_back(a + (b - a) * (float(k) / float(pieces[i])));
    }
    return out;
}

// `loop` (fractions of the picture) as a 9-slice draws it: `local` maps a point. An edge bends where it crosses a border of
// the slice, so it gets a point there; when they do not all fit in `count`, those that bend it most stay.
template <class Map>
std::vector<Vec2> slice_loop(const std::vector<Vec2>& loop, const NineSliceMap& nine, int count, const Map& local) {
    struct Point {
        Vec2 at;
        float bend;  // distance to the straight edge; negative: a point of the loop itself
    };
    std::vector<Point> out;
    std::vector<float> bends;
    for (std::size_t i = 0; i < loop.size(); ++i) {
        const Vec2 a = loop[i], b = loop[(i + 1) % loop.size()], from = local(a), side = local(b) - from;
        out.push_back({from, -1.0f});
        std::vector<float> cuts;
        for (int k = 1; k <= 2; ++k) {
            const float x = nine.x.uv[k], y = nine.y.uv[k];
            if ((a.x < x) != (b.x < x)) cuts.push_back((x - a.x) / (b.x - a.x));
            if ((a.y < y) != (b.y < y)) cuts.push_back((y - a.y) / (b.y - a.y));
        }
        std::sort(cuts.begin(), cuts.end());
        for (std::size_t k = 0; k < cuts.size(); ++k) {
            if (k > 0 && cuts[k] - cuts[k - 1] < 1e-4f) continue;
            const Vec2 at = local(a + (b - a) * cuts[k]);
            const float len = length(side), bend = len > 0 ? std::abs(cross(side, at - from)) / len : length(at - from);
            if (bend < 0.01f) continue;
            out.push_back({at, bend});
            bends.push_back(bend);
        }
    }
    const std::size_t room = std::size_t(std::max(0, count - int(loop.size())));
    std::sort(bends.begin(), bends.end(), std::greater<>());
    const float least = bends.size() > room ? (room > 0 ? bends[room - 1] : 1e30f) : 0.0f;
    std::size_t left = room;
    std::vector<Vec2> points;
    for (const Point& p : out) {
        if (p.bend >= 0 && (p.bend < least || left == 0)) continue;
        if (p.bend >= 0) --left;
        points.push_back(p.at);
    }
    return points;
}

Json outline_from_sprite(Engine::Impl& I, const Json& args) {
    World& w = I.world;
    const Entity e = need_entity(w, args, "entity");
    const std::string id = w.id_of(e);
    const int points =
        int(std::clamp(args.value("points", double(kDefaultOutlinePoints)), 4.0, double(kSoftBody2DMaxPoints)));
    const int alpha = int(std::clamp(args.value("alpha", 128.0), 1.0, 255.0));
    const Sprite* sprite = w.get<Sprite>(e);
    if (!sprite || sprite->texture.empty())
        throw CommandError("invalid_argument", std::format("'{}' has no Sprite with a texture to trace.", id),
                           "Add a Sprite with a `texture`, or write SoftBody2D.points by hand.");
    if (!w.has<SoftBody2D>(e) && (w.has<RigidBody2D>(e) || w.has<Collider2D>(e)))
        throw CommandError(
            "invalid_argument",
            std::format("'{}' has a RigidBody2D or a Collider2D, so it cannot be a soft body too.", id),
            "Remove them first (scene.remove_component): a SoftBody2D is simulated and collides by itself.");

    auto image = load_image(sprite->texture, w.import_limits());
    if (!image.ok())
        throw CommandError("invalid_argument",
                           std::format("Sprite.texture of '{}' cannot be read: {}", id, image.error().message),
                           image.error().hint);
    const int tw = image->width, th = image->height;

    // What the sprite shows: the frame of its animator, its region, or the whole picture.
    Rect r = sprite->region;
    Vec2 pivot = sprite->pivot;
    if (const SpriteAnimator* anim = w.get<SpriteAnimator>(e)) {
        const SpriteAnimPlan plan = sprite_animator_plan(*anim, sprite->texture);
        r = sprite_frame_rect(plan, anim->frame, tw, th);
        pivot = sprite_effective_pivot(*sprite, *anim, plan);
    }
    if (r.w <= 0 || r.h <= 0) r = Rect{0, 0, float(tw), float(th)};
    const int x0 = int(std::floor(std::clamp(r.x, 0.0f, float(tw))));
    const int y0 = int(std::floor(std::clamp(r.y, 0.0f, float(th))));
    const int x1 = int(std::ceil(std::clamp(r.x + r.w, float(x0), float(tw))));
    const int y1 = int(std::ceil(std::clamp(r.y + r.h, float(y0), float(th))));
    if (x1 <= x0 || y1 <= y0)
        throw CommandError("invalid_argument", std::format("Sprite.region of '{}' is outside its picture.", id),
                           std::format("The picture is {} x {} pixels.", tw, th));
    if (x1 - x0 > kCardCutMaxSide || y1 - y0 > kCardCutMaxSide)
        throw CommandError(
            "invalid_argument",
            std::format("The picture of '{}' is {} x {} pixels, too big to trace.", id, x1 - x0, y1 - y0),
            std::format("Use a region of at most {} pixels a side.", kCardCutMaxSide));

    const int rw = x1 - x0, rh = y1 - y0;
    std::vector<std::uint8_t> visible(std::size_t(rw) * std::size_t(rh));
    for (int y = 0; y < rh; ++y)
        for (int x = 0; x < rw; ++x)
            visible[std::size_t(y) * std::size_t(rw) + std::size_t(x)] =
                image->rgba[(std::size_t(y0 + y) * std::size_t(tw) + std::size_t(x0 + x)) * 4 + 3] >= alpha ? 1 : 0;
    std::vector<std::int64_t> parts = picture_parts(visible, rw, rh);
    if (parts.empty())
        throw CommandError(
            "invalid_argument",
            std::format("The picture of '{}' has no pixel with alpha {} or more: there is nothing to trace.", id,
                        alpha),
            "Lower `alpha`, or check Sprite.region.");
    if (parts.size() > 1) {
        std::sort(parts.begin(), parts.end(), std::greater<>());
        throw CommandError(
            "invalid_argument",
            std::format(
                "The picture of '{}' is in {} separate opaque parts (the two largest have {} and {} pixels), and "
                "a soft body has one outline.",
                id, parts.size(), parts[0], parts[1]),
            "Point Sprite.region at one of them, give each part its own entity, or raise `alpha` to drop faint "
            "specks.");
    }

    CardCutParams params;
    params.alpha = alpha;
    params.budget = points;
    auto cut = cut_card(image->rgba.data(), tw, th, params, x0, y0, x1, y1);
    if (!cut.ok()) throw CommandError("invalid_argument", cut.error().message, cut.error().hint);
    std::vector<Vec2> loop = boundary_loop(*cut);
    if (cut->polygons != 1 || loop.size() < std::size_t(kSoftBody2DMinPoints) || loop.size() > std::size_t(points))
        throw CommandError("internal", std::format("The outline of '{}' could not be traced.", id),
                           "Write SoftBody2D.points by hand, or try another `points` or `alpha`.");
    // Texels to the local space of the sprite: its size and pivot, mirrored by flipX / flipY, through the borders of a
    // 9-slice as the renderer draws them.
    Vec2 size = sprite->size;
    if (size.x <= 0) size.x = r.w;
    if (size.y <= 0) size.y = r.h;
    int meshColumns = 0, meshRows = 0;
    const Vec4 slice = sprite->slice;
    const bool sliced =
        !sprite_mesh_grid(*sprite, meshColumns, meshRows) && (slice.x > 0 || slice.y > 0 || slice.z > 0 || slice.w > 0);
    const NineSliceMap nine =
        nine_slice_map(sliced ? slice : Vec4{}, r.w, r.h, size.x, size.y, sprite->flipX, sprite->flipY);
    // Points are spaced along the outline as it is drawn: after the 9-slice stretched it.
    if (!sliced) loop = spread_points(loop, points);
    for (Vec2& p : loop) {
        p = {(p.x - r.x) / r.w, (p.y - r.y) / r.h};
        if (sprite->flipX) p.x = 1.0f - p.x;
        if (sprite->flipY) p.y = 1.0f - p.y;
    }
    auto local = [&](Vec2 p) {
        if (sliced) p = {nine_slice_at(nine.x, p.x), nine_slice_at(nine.y, p.y)};
        return Vec2{(p.x - pivot.x) * size.x, (1.0f - p.y - pivot.y) * size.y};
    };
    if (sliced)
        loop = slice_loop(loop, nine, points, local);
    else
        for (Vec2& p : loop) p = local(p);
    if (sliced) loop = spread_points(loop, points);
    Vec2 mean{};
    for (const Vec2& p : loop) mean += p;
    mean /= float(loop.size());
    // Counter-clockwise, y up.
    float twice = 0;
    for (std::size_t i = 0; i < loop.size(); ++i) twice += cross(loop[i], loop[(i + 1) % loop.size()]);
    if (twice < 0) std::reverse(loop.begin(), loop.end());

    std::vector<float> flat;
    flat.reserve(loop.size() * 2);
    for (const Vec2& p : loop) {
        flat.push_back(float(round_to(double(p.x - mean.x), 0.01)));
        flat.push_back(float(round_to(double(p.y - mean.y), 0.01)));
    }
    SoftBody2D probe;
    probe.shape = SoftBody2DShape::Polygon;
    probe.points.assign(flat);
    if (soft_body2d_outline(probe).empty())
        throw CommandError(
            "invalid_argument",
            std::format("The opaque part of '{}' is too small for an outline (under 1 square unit).", id),
            "Give the Sprite a bigger `size`.");

    // The outline is drawn centred on the mean of its points: move the entity there and take the pivot and the children back,
    // so that nothing moves on screen.
    Transform& t = *w.get<Transform>(e);
    const double angle = double(t.rotation.z) * 3.14159265358979323846 / 180.0;
    const double c = det::f64::cos(angle), s = det::f64::sin(angle);
    const double sx = double(t.scale.x) * double(mean.x), sy = double(t.scale.y) * double(mean.y);
    t.position.x = float(round_to(double(t.position.x) + c * sx - s * sy, 0.001));
    t.position.y = float(round_to(double(t.position.y) + s * sx + c * sy, 0.001));
    for (Entity child : w.children(e))
        if (Transform* ct = w.get<Transform>(child)) {
            ct->position.x -= mean.x;
            ct->position.y -= mean.y;
        }
    Sprite& out = *w.get<Sprite>(e);
    out.pivot = {float(round_to(double(pivot.x + mean.x / size.x), 1e-5)),
                 float(round_to(double(pivot.y + mean.y / size.y), 1e-5))};

    const bool added = !w.has<SoftBody2D>(e);
    if (added) w.add<SoftBody2D>(e);
    SoftBody2D& body = *w.get<SoftBody2D>(e);
    body.shape = SoftBody2DShape::Polygon;
    body.points.assign(flat);
    body.dents = {};  // they belong to the points they were made on

    Json result =
        Json::object({{"entity", id},
                      {"points", loop.size()},
                      {"centre", Json::array({round_to(double(mean.x), 0.01), round_to(double(mean.y), 0.01)})}});
    if (added) result["added"] = "SoftBody2D";
    return result;
}

}  // namespace

void register_soft_body_commands(Engine& engine, Engine::Impl& I) {
    (void)engine;
    I.commands.add(
        {"softbody.outline_from_sprite", "Trace a SoftBody2D outline around the opaque pixels of the entity's Sprite.",
         "Writes SoftBody2D.points (shape polygon) from the alpha of what the Sprite shows (its region or animator "
         "frame, "
         "with flipX / flipY, size and pivot), adding a SoftBody2D (preset jelly) when the entity has none. The "
         "outline "
         "covers every pixel with alpha >= `alpha`, holes filled, with `points` points spread along it. The entity "
         "moves "
         "to the centre of the outline and Sprite.pivot and the children are moved back, so nothing moves on screen; "
         "dents are cleared. An empty picture or one in several separate parts is an error. Result: {entity, points, "
         "centre: [x, y] (where the new origin was in the old local space), added?}. Example: "
         "softbody.outline_from_sprite "
         "{\"entity\":\"blob\",\"points\":20}",
         parse_schema(R"({"type":"object","required":["entity"],"properties":{
               "entity":{"type":"string","description":"The Sprite entity (id or name)."},
               "points":{"type":"integer","minimum":4,"maximum":64,"default":24,"description":"Points of the outline."},
               "alpha":{"type":"integer","minimum":1,"maximum":255,"default":128,"description":"A pixel belongs to the body when its alpha (0..255) is at least this."}}})"),
         false, "scene"},
        [&I](const Json& a) { return outline_from_sprite(I, a); });

    declare_command_capabilities(I.commands, {{"softbody.outline_from_sprite", capability_sets::changes_state()}});
}

}  // namespace fa
