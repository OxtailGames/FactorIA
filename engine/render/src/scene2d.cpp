// Gathers sprites, shapes, tilemaps, text and debug draw into quad lists.
#include <algorithm>
#include <cmath>

#include "fa/core/features.h"
#include "fa/core/log.h"
#include "fa/scene/bones2d.h"
#include "fa/scene/character_appearance.h"
#include "fa/scene/bounds.h"
#include "fa/scene/camera_geometry.h"
#include "fa/scene/model_kernel.h"
#include "fa/scene/nine_slice.h"
#include "fa/scene/soft_body2d.h"
#include "fa/scene/soft_body2d_draw.h"
#include "fa/scene/sprite_cut.h"
#include "fa/scene/sprite_stack.h"
#include "fa/scene/text_fit.h"
#include "fa/scene/tilemap.h"
#include "fa/scene/ui_rect.h"
#include "fa/scene/wind.h"
#include "color_space.h"
#include "fa/render/text_reveal.h"
#include "frame.h"
#include "render_jobs.h"
#include "render_scene.h"
#include "scene2d.h"
#include "sprite_buffer_draw.h"
#include "sprite_fx.h"
#include "water2d.h"

namespace fa::render {

bool entity_active(const World& w, Entity e) { return w.active_in_hierarchy(e) && !w.pending_destroy(e); }

bool entity_active(const World& w, const Frame& f, Entity e) { return entity_active_in_scope(w, f.scopeRoot, e); }

// The Sprite of a CharacterAppearance that is dressed only drives its SpriteAnimator: its layers (children) are what shows. In mode
// `rig` the prefab's own `<bone>_art` of a bone that a layer gives a picture to is not drawn either (the field is never touched:
// the store of the World says so, character_rig_hidden).
static bool is_dressed_driver(const World& world, Entity e) { return character_sprite_hidden(world, e); }

// The sort block of a Sprite that is a layer of a dressed CharacterAppearance (QuadItem::block), else 0. The layers are children at the
// owner's position, so they share the owner's secondary key; the block keeps one character's layers together (a character at the same
// y never interleaves) and in the order of their slots, which a position or a rotated or mirrored parent cannot change. The layers of a
// rig kit hang from their bone, not from the owner: their block comes from the store (the owner and the rank of the slot), and they
// sit on the same position of the y sort as the `<bone>_art` they replace, so only a tie there is broken by it.
static std::uint64_t dressed_layer_block(const World& world, Entity e) {
    const Entity owner = world.parent(e);
    if (owner != kNullEntity) {
        const CharacterAppearance* c = world.get<CharacterAppearance>(owner);
        if (c && c->rt->dressed) {
            const auto& layers = c->rt->layers;
            for (std::size_t i = 0; i < layers.size(); ++i)
                if (layers[i].entity == e) return (std::uint64_t(owner.index) + 1) << 32 | std::uint64_t(i + 1);
            return 0;
        }
    }
    return character_rig_block(world, e);
}

Color inherited_tint(const World& world, const Frame& f, Entity e, bool worldSpace) {
    if (!f.anyTint) return Color{1, 1, 1, 1};
    Color out = worldSpace ? f.sceneTint2d : Color{1, 1, 1, 1};
    for (Entity x = e; x != kNullEntity; x = world.parent(x)) {
        if (const Tint* t = world.get<Tint>(x)) out = out * t->color;
        if (world.any_ui_motion_pose())
            out.a *= world.ui_motion_pose(x).alpha;  // a UiMotion transition (docs/UI.md, "Motion")
    }
    return out;
}

std::optional<Color> inherited_flash(const World& world, const Frame& f, Entity e) {
    if (!f.anyFlash) return std::nullopt;
    for (Entity x = e; x != kNullEntity; x = world.parent(x))
        if (auto c = world.feel().flash_of(x)) return c;
    return std::nullopt;
}

Color flash_mix(const Color& base, const Color& flash) {
    const float a = std::clamp(flash.a, 0.0f, 1.0f);
    return Color{base.r + (flash.r - base.r) * a, base.g + (flash.g - base.g) * a, base.b + (flash.b - base.b) * a,
                 base.a};
}

float matrix_scale_x(const Mat4& m) {
    return std::sqrt(m.at(0, 0) * m.at(0, 0) + m.at(0, 1) * m.at(0, 1) + m.at(0, 2) * m.at(0, 2));
}

namespace {

float secondary_key(const Frame& f, const Mat4& m, bool ySort) {
    if (f.cam.perspective) return length(m.translation() - f.cam.position);
    return ySort ? m.translation().y : 0.0f;
}

void line_quad(const QuadEmitter& em, Vec2 a, Vec2 b, float t) {
    Vec2 d = b - a;
    float len = length(d);
    if (len < 1e-6f) return;
    Vec2 n = perp(d / len) * (t * 0.5f);
    auto v = [&](Vec2 p) {
        Vec3 w = em.xf(p.x, p.y);
        return Vertex2D{w.x, w.y, w.z, 0, 0, em.color, kModeTextured, 0};
    };
    em.list.quad(v(a + n), v(a - n), v(b - n), v(b + n));
}

// Rounded rectangle / circle drawn by the SDF shader path (mode kModeShape): corner radius, soft edge, gradient. `cx, cy` is
// the centre and `hw, hh` the half size in local units. The quad is padded by half the softness: the soft edge fades from
// inside the outline to that far outside it. Vertex fields: see Vertex2D and the header of shaders/quad.glsl.
// `color2` is the packed gradient end colour; `rampRow` >= 0 reads the gradient from that row of the ramp texture instead
// (gradient_ramp.h: the item's texture is the ramp texture, color2 holds the row).
void sdf_shape(QuadEmitter& em, const Shape2D& s, float cx, float cy, float hw, float hh, float radius, float t,
               std::uint32_t color2, int rampRow) {
    const float soft = std::max(0.0f, s.softness);
    const float pad = soft * 0.5f;
    hw = std::max(hw, 1e-3f);
    hh = std::max(hh, 1e-3f);
    em.mode = float(kModeShape);
    if (!s.filled) {
        em.aux = -2.0f - std::clamp(t, 0.0f, std::min(hw, hh));  // outline of that thickness, growing inward
    } else if (s.gradient == ShapeGradient::Linear) {
        float a = std::fmod(radians(s.gradientAngle), kTau);
        if (a < 0.0f) a += kTau;
        em.aux = a;
    } else if (s.gradient == ShapeGradient::Radial) {
        em.aux = 10.0f;
    } else {
        em.aux = -1.0f;
    }
    std::uint32_t c2 = color2;
    if (rampRow >= 0 && em.aux > -0.5f) {
        em.aux += 20.0f;  // the shader reads the gradient from the ramp texture, row = color2.r
        c2 = std::uint32_t(rampRow);
    }
    const std::uint16_t rb = float_to_half_bits(radius), sb = float_to_half_bits(soft);
    const float ux = (hw + pad) / hw, uy = (hh + pad) / hh;
    // rect() gives its (x0, y1) corner the uv (u0, v0): v0 is the uv of the top edge, so uv.y grows upwards like local y.
    const std::size_t first = em.list.raw.size();
    em.rect(cx - hw - pad, cy - hh - pad, cx + hw + pad, cy + hh + pad, -ux, uy, ux, -uy);
    for (std::size_t i = first; i < em.list.raw.size(); ++i) {
        Vertex2D& v = em.list.raw[i];
        v.color2 = c2;
        v.halfW = hw;
        v.halfH = hh;
        v.radius = rb;
        v.softness = sb;
    }
}

constexpr int kMaxPolygonTips = kShape2DMaxTips;       // Shape2D.sides / .points limit (the one the field range uses)
constexpr int kMaxPolygonVerts = 2 * kMaxPolygonTips;  // a star has a tip and a notch per point

// A closed polygon (any winding, local units) drawn filled, as a triangle fan from `centre` (which must see every vertex:
// convex shapes and stars), or as an outline that grows INWARD like the rectangle's: every edge moves `t` towards the
// inside and the corners are mitred, so the tips stay sharp and the silhouette equals the filled one. `t` is capped at
// the distance from `centre` to the nearest edge, where the regular shapes (triangle about its incentre, diamond,
// polygon, star) are entirely stroke instead of inverting.
void polygon_shape(const QuadEmitter& em, const Vec2* p, int n, Vec2 centre, bool filled, float t) {
    auto v = [&](Vec2 q) {
        Vec3 w = em.xf(q.x, q.y);
        return Vertex2D{w.x, w.y, w.z, 0, 0, em.color, kModeTextured, 0};
    };
    if (filled) {
        for (int i = 0; i < n; ++i) {
            const Vertex2D b = v(p[(i + 1) % n]);
            em.list.quad(v(centre), v(p[i]), b, b);
        }
        return;
    }
    float area2 = 0.0f;  // signed: > 0 = counter-clockwise, whose inside is on the left of every edge
    for (int i = 0; i < n; ++i) area2 += cross(p[i], p[(i + 1) % n]);
    Vec2 inward[kMaxPolygonVerts];  // unit normal of edge i -> i+1, pointing into the shape
    float cap = 1e30f;
    for (int i = 0; i < n; ++i) {
        const Vec2 e = p[(i + 1) % n] - p[i];
        const float len = length(e);
        if (len < 1e-6f) return;  // a zero-size shape has no outline
        inward[i] = perp(e) * ((area2 >= 0.0f ? 1.0f : -1.0f) / len);
        cap = std::min(cap, std::fabs(dot(centre - p[i], inward[i])));
    }
    t = std::min(t, cap);
    Vec2 inner[kMaxPolygonVerts];
    for (int i = 0; i < n; ++i) {
        const Vec2 a = inward[(i + n - 1) % n], b = inward[i];
        inner[i] = p[i] + (a + b) * (t / std::max(1.0f + dot(a, b), 1e-3f));
    }
    for (int i = 0; i < n; ++i) {
        const int j = (i + 1) % n;
        em.list.quad(v(p[i]), v(p[j]), v(inner[j]), v(inner[i]));
    }
}

// The outline of a soft body, concave too: filled by ear clipping, or an outline growing inward by `t` with mitred
// corners. An outline that crosses itself is filled as a fan from its centre until it untangles (no hole).
void soft_shape(const QuadEmitter& em, std::vector<Vec2>& p, bool filled, float t) {
    const std::size_t n = p.size();
    auto v = [&](Vec2 q) {
        const Vec3 w = em.xf(q.x, q.y);
        return Vertex2D{w.x, w.y, w.z, 0, 0, em.color, kModeTextured, 0};
    };
    if (soft_body2d_area(p) < 0.0f) std::reverse(p.begin(), p.end());
    if (filled) {
        if (!soft_body2d_self_intersects(p)) {
            const std::vector<std::uint32_t> tris = triangulate_polygon(p, {});
            if (tris.size() == (n - 2) * 3) {
                for (std::size_t i = 0; i + 2 < tris.size(); i += 3) {
                    const Vertex2D c = v(p[tris[i + 2]]);
                    em.list.quad(v(p[tris[i]]), v(p[tris[i + 1]]), c, c);
                }
                return;
            }
        }
        Vec2 centre{0, 0};
        for (const Vec2& q : p) centre += q;
        centre = centre / float(n);
        for (std::size_t i = 0; i < n; ++i) {
            const Vertex2D b = v(p[(i + 1) % n]);
            em.list.quad(v(centre), v(p[i]), b, b);
        }
        return;
    }
    std::vector<Vec2> inward(n), inner(n);
    for (std::size_t i = 0; i < n; ++i) {
        const Vec2 edge = p[(i + 1) % n] - p[i];
        const float len = length(edge);
        inward[i] = len > 1e-6f ? perp(edge) / len : Vec2{0, 0};
    }
    for (std::size_t i = 0; i < n; ++i) {
        const Vec2 a = inward[(i + n - 1) % n], b = inward[i];
        Vec2 miter = (a + b) * (1.0f / std::max(1.0f + dot(a, b), 1e-3f));
        if (const float m = length(miter); m > 4.0f) miter = miter * (4.0f / m);  // a needle corner
        inner[i] = p[i] + miter * t;
    }
    for (std::size_t i = 0; i < n; ++i) {
        const std::size_t j = (i + 1) % n;
        em.list.quad(v(p[i]), v(p[j]), v(inner[j]), v(inner[i]));
    }
}

// Screen-space anchoring: moves the entity's translation to the anchor point (the safe area when `safeArea`).
// `mirrored` (ui_mirrored, ui.mirrorRtl): the mirror image, anchor.x and the translation x flipped; the caller flips the pivot.
void apply_anchor(Mat4& m, Vec2 anchor, bool safeArea, const World& world, const Frame& f, bool mirrored = false) {
    if (mirrored) {
        anchor.x = 1.0f - anchor.x;
        m.at(3, 0) = -m.at(3, 0);
    }
    const Vec2 a = anchor_point(anchor, safeArea, Vec2{float(f.targetW), float(f.targetH)},
                                f.canvas ? EdgeInsets{} : world.safe_insets());  // a canvas has no notch
    m.at(3, 0) += a.x;
    m.at(3, 1) += a.y;
}

bool axis_aligned(const Mat4& m) {
    return std::fabs(m.at(0, 1)) < 1e-4f && std::fabs(m.at(1, 0)) < 1e-4f && std::fabs(m.at(0, 2)) < 1e-4f &&
           std::fabs(m.at(1, 2)) < 1e-4f && std::fabs(m.at(2, 0)) < 1e-4f && std::fabs(m.at(2, 1)) < 1e-4f;
}

// The matrix a world-space visual is drawn with: its DRAWN matrix (game feel pose included) moved by Parallax.offset (screen space ignores it). A
// screen-space visual is authored in UI units, so its matrix is scaled by the interface scale (ui_rect.h) here, before the
// anchor point (not scaled) is added: sizes, offsets and glyphs all grow, the anchor stays.
Mat4 draw_matrix(const World& world, Entity e, bool screen) {
    return screen ? Mat4::scale({ui_scale_clamped(world.ui_scale()), ui_scale_clamped(world.ui_scale()), 1.0f}) *
                        ui_surface_matrix(world, e, true)  // the drawn matrix; on a canvas, the chain below the canvas
                  : drawn_visual_matrix(world, e);
}

// A screen-space visual under a widget that turns or scales (the widget itself or one above it): drawn through the same map as the
// widgets (ui_transform of the parent chain, ui_rect.h "Rotation and scale"), so the card is rigid. In layout space the visual sits
// at the parents' layout translation (positions and layout offsets summed) + its anchor point + its own local matrix (position,
// layout offset, rotation and scale, with the game feel and interpolation pose: World::drawn_local_matrix, built from the
// Transform, never from the inverse of the parent's matrix); the parents' map then turns that point about each parent's origin.
// ui_transform (and so the widgets' hit areas) reads the raw Transform, this the DRAWN one: while a shake or squash pose runs
// the visual moves by it and its widget's hit area does not, which is the same for a widget drawn by the renderer.
// Under ui.mirrorRtl (`mirrored`) the whole card is its mirror image, like ui_transform's: the anchor's x, the translation sum
// and the local matrix are reflected across the vertical axis (the visual's own rotation changes sign), the caller flips the pivot.
// False (and `m` untouched, the old path) when no WIDGET above the visual turns or scales: a plain group that scales multiplies
// the child's own offset and leaves the anchor where it is, so a HUD group that animates its scale stays on screen.
bool turned_parent_matrix(const World& world, Entity e, const Frame& f, Vec2 anchor, bool safeArea, bool mirrored,
                          Mat4& m) {
    const Entity parent = world.parent(e);
    if (!parent || !ui_widget_ancestor_turns(world, e)) return false;
    const Vec2 design{float(f.targetW), float(f.targetH)};
    const UiAffine g = ui_transform(world, parent, design);
    if (g.is_identity()) return false;
    Vec3 sum = ui_layout_translation(world, parent);  // positions + the layout's offsets, root down
    if (mirrored) {
        anchor.x = 1.0f - anchor.x;
        sum.x = -sum.x;
    }
    const Vec2 a = anchor_point(anchor, safeArea, ui_layout_screen(world, design), ui_layout_insets(world, e));
    Mat4 g4 = Mat4::identity();
    g4.at(0, 0) = g.a;
    g4.at(0, 1) = g.b;
    g4.at(1, 0) = g.c;
    g4.at(1, 1) = g.d;
    g4.at(3, 0) = g.tx;
    g4.at(3, 1) = g.ty;
    Mat4 local = world.drawn_local_matrix(e);
    if (mirrored) {
        const Mat4 flip = Mat4::scale({-1.0f, 1.0f, 1.0f});
        local = flip * local * flip;
    }
    const float k = ui_scale_clamped(world.ui_scale());
    m = Mat4::scale({k, k, 1.0f}) * g4 * Mat4::translate(Vec3{sum.x + a.x, sum.y + a.y, sum.z}) * local;
    return true;
}

// The light frame of a lit quad: `right` and `up` are the directions the picture's right and top edges point to, in the
// entity's local space (y up). The shader needs the angle of the right axis in the world and whether up lies to its left
// (a right-handed frame) or to its right (the picture is mirrored): em.mode = kModeLit (+1 mirrored), em.aux = angle.
void set_light_frame(QuadEmitter& em, const Mat4& m, Vec2 right, Vec2 up) {
    const Vec3 t = m.transform_dir({right.x, right.y, 0.0f});
    const Vec3 b = m.transform_dir({up.x, up.y, 0.0f});
    em.mode = float(kModeLit) + (t.x * b.y - t.y * b.x < 0.0f ? 1.0f : 0.0f);
    em.aux = std::atan2(t.y, t.x);
}

// Where the tile image's right and top edges point to after the tile flags (see tilemap.h), in the tile's local space (y up).
// The image is transposed, then mirrored in x, then in y; the mirrors and the transpose are done in y-down picture
// coordinates, as the flags are defined.
void tile_axes(int flags, Vec2& right, Vec2& up) {
    Vec2 v[2] = {{1, 0}, {0, -1}};  // picture right and up, y down
    for (Vec2& a : v) {
        if (flags & kTileTranspose) a = {a.y, a.x};
        if (flags & kTileFlipX) a.x = -a.x;
        if (flags & kTileFlipY) a.y = -a.y;
    }
    right = {v[0].x, -v[0].y};
    up = {v[1].x, -v[1].y};
}

// The source position (fractions of the tile image, y down) shown at a corner of the tile (fractions of the tile, y down).
Vec2 tile_source(int flags, float px, float py) {
    if (flags & kTileFlipY) py = 1.0f - py;
    if (flags & kTileFlipX) px = 1.0f - px;
    if (flags & kTileTranspose) std::swap(px, py);
    return {px, py};
}

}  // namespace

namespace {

// What an item adds to the plain picture (M74, docs/rendering/RENDERING_2D_EMISSION.md): the emission (a colour picked as sRGB, times its
// HDR intensity, in the scene's colour space) with its map, and for a lit item the light layers that reach it. The rim is set by the caller.
QuadFx item_fx(const Frame& f, Assets& assets, const Color& emissive, float intensity, const std::string& emissiveMap,
               bool lit, std::int32_t layers) {
    QuadFx fx;
    if (lit) fx.layers = layers;
    const float k = std::isfinite(intensity) ? std::clamp(intensity, 0.0f, 1000.0f) : 0.0f;
    const Color e = to_scene(emissive, f.linear);
    fx.emissive[0] = std::max(e.r, 0.0f) * k;
    fx.emissive[1] = std::max(e.g, 0.0f) * k;
    fx.emissive[2] = std::max(e.b, 0.0f) * k;
    if (fx.has_emissive() && !emissiveMap.empty()) {
        TextureAsset* t = assets.streamed_texture(
            emissiveMap);  // a missing file is logged once (with suggestions) and shows its checker
        if (t) fx.emissiveMap = t;
    }
    return fx;
}

// Collects the Light2D entities of the frame into f.lights2d, at most kMaxLights2D: directional lights first, then the
// point lights that light the view. A point light whose radius does not reach the camera's visible rectangle shades nothing
// on screen: it is left out and counted as dropped. Among those in view the ones with more of their radius inside the
// rectangle come first, then the more intense ones, then the nearest to the camera, so the lights over the budget are the
// ones that matter least. Counts what it kept and dropped in the frame's stats, then gives the lights with castShadows
// their shadow rows (light2d.cpp).
void gather_lights(World& world, Frame& f) {
    f.lights2d.clear();
    f.shadowData.clear();
    f.shadowRows = 0;
    f.ambient2d = to_scene(world.settings().ambientLight, f.linear);
    struct Candidate {
        Light2DData data;
        bool directional = false;
        bool inView = true;
        float inside = 1.0f;  // share of the light's bounding square (2 * radius) that is inside the view
        float intensity = 0.0f;
        float dist2 = 0.0f;  // squared distance to the camera
        const std::string* cookie =
            nullptr;  // Light2D.cookie of a point light that has one (the component outlives this function)
    };
    std::vector<Candidate> found;
    const Vec2 cam = f.cam.position.xy();
    const Rect view = f.cam.visible;
    const bool useView = !f.cam.perspective && view.w > 0.0f && view.h > 0.0f;
    world.each<Light2D>([&](Entity e, Light2D& l) {
        if (!entity_active(world, e) || l.intensity <= 0.0f) return;
        Candidate c{};
        c.intensity = l.intensity;
        const Color lc = to_scene(l.color, f.linear);  // picked as sRGB; the light adds up in linear light
        c.data.color[0] = lc.r * l.intensity;
        c.data.color[1] = lc.g * l.intensity;
        c.data.color[2] = lc.b * l.intensity;
        c.data.color[3] = std::max(l.falloff, 0.01f);
        c.data.layers = l.lightLayers;
        if (l.type == Light2DType::Directional) {
            const float d = radians(l.direction), el = radians(std::clamp(l.elevation, 0.0f, 90.0f));
            c.data.pos[0] = -std::cos(d) * std::cos(el);  // towards the light = against its travel direction
            c.data.pos[1] = -std::sin(d) * std::cos(el);
            c.data.pos[2] = std::sin(el);
            c.data.pos[3] = -1.0f;
            c.directional = true;
        } else {
            if (l.radius <= 0.0f) return;
            const Vec3 p = world.world_matrix(e).translation();
            c.data.pos[0] = p.x;
            c.data.pos[1] = p.y;
            c.data.pos[2] = std::max(l.height, 0.0f);
            c.data.pos[3] = l.radius;
            c.data.extra[1] = l.castShadows ? 1.0f : 0.0f;
            c.data.shadowSize = std::isfinite(l.size) ? std::max(l.size, 0.0f) : 0.0f;
            if (!l.cookie.empty()) {
                // Loaded below, only for the lights that are kept (a light out of view or over the budget never loads its picture).
                c.cookie = &l.cookie;
                c.data.cookieRot = radians(l.cookieRotationDeg);
                c.data.cookieScale = std::isfinite(l.cookieScale) ? std::clamp(l.cookieScale, 0.01f, 100.0f) : 1.0f;
            }
            c.dist2 = (p.x - cam.x) * (p.x - cam.x) + (p.y - cam.y) * (p.y - cam.y);
            if (useView) {
                // The light must reach the rectangle itself; "inside" is its bounding square against the view.
                const float cx = std::clamp(p.x, view.x, view.x + view.w),
                            cy = std::clamp(p.y, view.y, view.y + view.h);
                const float dx = p.x - cx, dy = p.y - cy;
                c.inView = dx * dx + dy * dy < l.radius * l.radius;
                const float ox =
                    std::max(0.0f, std::min(p.x + l.radius, view.x + view.w) - std::max(p.x - l.radius, view.x));
                const float oy =
                    std::max(0.0f, std::min(p.y + l.radius, view.y + view.h) - std::max(p.y - l.radius, view.y));
                c.inside = ox * oy / (4.0f * l.radius * l.radius);
            }
        }
        found.push_back(c);
    });
    std::stable_sort(found.begin(), found.end(), [](const Candidate& a, const Candidate& b) {
        if (a.directional != b.directional) return a.directional;
        if (a.directional) return false;
        if (a.inView != b.inView) return a.inView;
        if (a.inside != b.inside) return a.inside > b.inside;
        if (a.intensity != b.intensity) return a.intensity > b.intensity;
        return a.dist2 < b.dist2;
    });
    int inViewCount = 0;
    for (const Candidate& c : found) inViewCount += (c.directional || c.inView) ? 1 : 0;
    const int total = int(found.size());
    // The off-view lights come last and shade nothing on screen, so they never take a place.
    found.resize(std::size_t(std::min(inViewCount, kMaxLights2D)));
    for (Candidate& c : found) {
        if (c.cookie) {
            // A cookie that cannot be loaded is logged by the assets (with suggestions); the light then shines without it.
            TextureAsset* ct = f.assets->texture(*c.cookie);
            if (ct && !ct->placeholder) c.data.cookieTex = ct;
        }
        f.lights2d.push_back(c.data);
    }
    if (f.stats) {
        f.stats->lights2d += int(f.lights2d.size());
        f.stats->lights2dDropped += total - int(f.lights2d.size());
    }
    if (inViewCount > kMaxLights2D && f.warnedLights2d && !*f.warnedLights2d) {
        *f.warnedLights2d = true;
        FA_WARN("render",
                "{} Light2D lights are in view but a frame shades at most {}; the others (the ones with the least of "
                "their radius in view, then the dimmest) are left out. Use fewer or smaller lights, or move them out "
                "of view",
                inViewCount, kMaxLights2D);
    }
    assign_shadow_rows(world, f);
}

}  // namespace

namespace {
// The plan of an animator for this frame: the sheet entry of its texture is looked up once per texture per frame.
SpriteAnimPlan animator_plan(Frame& f, const SpriteAnimator& a, const std::string& texture) {
    if (texture.empty()) return resolve_sprite_animator(a, texture, nullptr);
    auto it = f.sheets.find(texture);
    if (it == f.sheets.end()) it = f.sheets.emplace(texture, assets::sheet(texture)).first;
    return resolve_sprite_animator(a, texture, it->second);
}
}  // namespace

void apply_sprite_frames(World& world, Frame& f) {
    world.each<SpriteAnimator, Sprite>([&](Entity e, SpriteAnimator& a, Sprite& s) {
        if (!entity_active(world, f, e)) return;
        const SpriteAnimPlan plan = animator_plan(f, a, s.texture);
        // dt 0: a clip a script just changed starts over and `frame` is settled; time does not move and no event runs.
        sprite_animator_step(a, plan, 0.0f);
        TextureAsset* tex = f.assets->streamed_texture(s.texture);
        s.region = sprite_frame_rect(plan, a.frame, tex->width, tex->height);
    });
}

namespace {

// A Sprite gather_2d draws, with what only the calling thread may look up: its textures (a texture may be loaded), the
// pivot of its SpriteAnimator (the frame's sheet lookups) and its clip.
struct SpritePrep {
    Entity e;
    const Sprite* s = nullptr;
    TextureAsset* tex = nullptr;
    TextureAsset* normal = nullptr;  // Sprite.normalMap when lit (null = flat), or the map normalFrom generated
    QuadFx fx;    // M74: emission, light layers and the rim's colour (its width is made in emit_sprite)
    Color color;  // Sprite.color with the inherited Tint
    Rect clip;
    Vec2 pivot{0.5f, 0.5f};
    MaterialRef
        material;  // Sprite.material with its materialParams (Assets::sprite_material); empty = the built-in look
    bool screen = false, mirrored = false, lit = false;
    int instances =
        0;  // > 0: a material with buffers draws the sprite's one quad this many times (sprite_buffer_draw.h)
    std::uint32_t slotIndex = 0;  // the Scene2D slot of the entity (Entity::index)
    bool share = false;           // the first drawing of a shareable Sprite: Scene2D keeps where its items end up
    std::uint64_t block = 0;      // QuadItem::block: the layer of a dressed CharacterAppearance
    // M111.4c: the polygon of Sprite.cutBudget the sprite is drawn as instead of its quad (Assets::sprite_cut; null = the quad). Only
    // set for the plain rectangle: no flip, slice, mesh grid, skin, buffers, material or SpriteFx (sprite_cut_for).
    const SpriteCutShape* cut = nullptr;
};

// What drawing a Sprite had to report: gather_2d logs it afterwards, in the order of the sprites, so the warnings (each
// once) are the same whichever thread drew which sprite.
struct SpriteNotes {
    std::string meshColorsProblem;  // vertexColors that do not fit the mesh
    bool meshTooBig = false;        // meshColumns x meshRows over kMaxSpriteMeshCells
    std::string skinProblem;        // build_skin_mesh's
    Vec3 pos{};  // where the Sprite is drawn (its matrix's translation), for the perspective sort key
};

// Sprites are drawn as jobs from this many on, kSpriteGrain per chunk: one costs ~0.3 us (a mesh or skinned one more),
// handing out a chunk a few microseconds.
constexpr std::size_t kParallelSprites = 512;
constexpr std::size_t kSpriteGrain = 128;
constexpr std::size_t kParallelTiles = 16384;  // Tilemap cells in view (see gather_2d)
constexpr std::size_t kTileChunk = 4096;

// Draws one prepared Sprite into `list` (a chunk's own list): reads the World and the Frame, writes `list` and `notes`.
// `warnMesh`: the Sprite mesh warning has not been given yet (so a problem is worth noting).
void emit_sprite(const World& world, const Frame& f, const SpritePrep& prep, bool warnMesh, QuadList& list,
                 SpriteNotes& notes) {
    const Sprite& s = *prep.s;
    const Entity e = prep.e;
    TextureAsset* tex = prep.tex;
    const Color spriteColor = prep.color;
    const bool screen = prep.screen, mirrored = prep.mirrored, lit = prep.lit;
    Rect r = s.region;
    if (r.w <= 0 || r.h <= 0) r = Rect{0, 0, float(tex->width), float(tex->height)};
    Vec2 size = s.size;
    if (size.x <= 0 || size.y <= 0) {
        if (s.texture.empty())
            size = {size.x > 0 ? size.x : 32.0f, size.y > 0 ? size.y : 32.0f};
        else
            size = {size.x > 0 ? size.x : r.w, size.y > 0 ? size.y : r.h};
    }
    Mat4 m = draw_matrix(world, e, screen);
    if (screen && !turned_parent_matrix(world, e, f, s.anchor, s.safeArea, mirrored, m))
        apply_anchor(m, s.anchor, s.safeArea, world, f, mirrored);
    notes.pos = m.translation();
    list.begin_item(s.layer, secondary_key(f, m, !screen), tex, s.pixelArt ? SamplerKind::Nearest : SamplerKind::Linear,
                    s.blend, prep.clip);
    if (prep.block) list.set_block(prep.block);
    if (!screen)
        list.set_motion_source(e.bits(),
                               m);  // M76-P1d: the velocity image follows the sprite's translation, rotation and scale
    if (s.reactive >= 0.0f)
        list.set_reactive(
            s.reactive);  // M76-P1d: the reactive mask instead of the velocity; 0 opts out (even an Additive sprite)
    if (lit) list.set_lit(prep.normal);
    {
        QuadFx fx = prep.fx;
        if (fx.has_rim() && lit && !s.texture.empty()) {
            // The rim looks at the picture's alpha this far away: Sprite.rimWidth of the smaller side, in uv units of the region shown.
            const Vec2 lo = tex->uv(r.x, r.y), hi = tex->uv(r.x + r.w, r.y + r.h);
            const float rimWorld = std::clamp(s.rimWidth, 0.01f, 1.0f) * std::min(std::abs(size.x), std::abs(size.y));
            fx.rimUv[0] = rimWorld / std::max(std::abs(size.x), 1e-4f) * std::abs(hi.x - lo.x);
            fx.rimUv[1] = rimWorld / std::max(std::abs(size.y), 1e-4f) * std::abs(hi.y - lo.y);
        } else {
            std::fill(std::begin(fx.rim), std::end(fx.rim), 0.0f);
        }
        list.set_fx(fx);
    }
    list.set_material(prep.material);
    // A draw from buffers (Sprite.instances, or a material with buffers): the sprite is its one plain quad, the
    // template the material's vertex() moves for each instance; the mesh grid, the skin, the 9-slice and a repeat do
    // not apply.
    const bool buffered = prep.instances > 0;
    if (buffered) list.set_buffer_draw(prep.instances);
    if (const auto flash = inherited_flash(world, f, e)) list.set_flash(pack_color(*flash));
    // SpriteFx (M105): the row of the active effects, over the frame of the picture the sprite shows. A plain rectangle grows by the
    // reach of the outer effects (outline, glow, shadow), a soft body's sprite too; the other shapes (9-slice, mesh, skin, buffers)
    // keep their quad and clip them.
    float fxPadX = 0.0f, fxPadY = 0.0f;  // world units around the plain rectangle
    if (const SpriteFx* own = world.get<SpriteFx>(e)) {
        SpriteFx windyFx;  // the SpriteFx with the scene's wind added, when there is one
        const SpriteFx* sfx =
            sprite_fx_in_wind(*own, scene_wind_field(world.settings(), f.clock), notes.pos, f.reduceMotion, windyFx);
        if (sprite_fx_mask(*sfx, f.reduceMotion) != 0) {
            SpriteFxFrame frame;
            const bool textured = !s.texture.empty();
            const Vec2 lo = textured ? tex->uv(r.x, r.y) : Vec2{0.0f, 0.0f};
            const Vec2 hi = textured ? tex->uv(r.x + r.w, r.y + r.h) : Vec2{1.0f, 1.0f};
            const float pxW = textured ? r.w : std::max(std::abs(size.x), 1e-3f);
            const float pxH = textured ? r.h : std::max(std::abs(size.y), 1e-3f);
            frame.lo[0] = lo.x;
            frame.lo[1] = lo.y;
            frame.hi[0] = hi.x;
            frame.hi[1] = hi.y;
            frame.uvPerPx[0] = std::abs(hi.x - lo.x) / pxW;
            frame.uvPerPx[1] = std::abs(hi.y - lo.y) / pxH;
            frame.flipX = s.flipX;
            frame.flipY = s.flipY;
            frame.time = f.clock;
            frame.worldX = notes.pos.x;
            frame.reduceMotion = f.reduceMotion;
            std::vector<float> row;
            if (const int n = pack_sprite_fx(*sfx, frame, row)) {
                list.set_sprite_fx(row.data(), n);
                const float margin = sprite_fx_margin_px(*sfx, pxW, pxH, f.reduceMotion);
                fxPadX = margin * std::abs(size.x) / pxW;
                fxPadY = margin * std::abs(size.y) / pxH;
            }
        }
    }
    const bool nine =
        !buffered && !s.texture.empty() && (s.slice.x > 0 || s.slice.y > 0 || s.slice.z > 0 || s.slice.w > 0);
    const Vec2 spritePivot = prep.pivot;
    const float pivotX = mirrored ? 1.0f - spritePivot.x : spritePivot.x;
    const float bx0 = -pivotX * size.x, bx1 = (1 - pivotX) * size.x, by0 = -spritePivot.y * size.y,
                by1 = (1 - spritePivot.y) * size.y;
    // A deformable sprite (meshColumns x meshRows cells, vertexOffsets) and the shear (skew). Both leave the pivot where it is.
    int meshCols = 0, meshRows = 0;
    std::vector<float> meshOffsets, meshColors;
    if (buffered) {
        // no grid
    } else if (sprite_mesh_grid(s, meshCols, meshRows)) {
        meshOffsets = sprite_vertex_offsets(s, meshCols, meshRows);
        meshColors = sprite_vertex_colors(s, meshCols, meshRows);
        if (meshColors.empty() && warnMesh) notes.meshColorsProblem = sprite_vertex_colors_problem(s);
    } else if (s.meshColumns > 0 && s.meshRows > 0 && warnMesh) {
        notes.meshTooBig = true;
    }
    // A skinned sprite (SpriteSkin) or a soft body's: the mesh is built on the CPU from the bones or the outline into the same
    // vertex stream, so it batches like a mesh sprite. World space only; a screen-space sprite draws as the plain mesh/quad.
    SkinMesh skinMesh;
    bool skinned = false, soft = false;
    const int gridCols = meshCols, gridRows = meshRows;
    if (!buffered && !screen) {
        const bool hasSkin = world.has<SpriteSkin>(e);
        if (hasSkin || world.has<SoftBody2D>(e)) {
            const bool textured = !s.texture.empty();
            const SkinBox box{bx0, by0, bx1, by1, textured ? r.w : 0.0f, textured ? r.h : 0.0f, fxPadX, fxPadY};
            skinned = build_skin_mesh(world, e, s, box, skinMesh, &notes.skinProblem, world.interp().blend(e));
            soft = skinned && !hasSkin;
            if (skinned) meshCols = 0;  // the skin replaces the plain mesh
        }
    }
    const bool skewed = s.skew.x != 0.0f || s.skew.y != 0.0f;
    const Mat4 shear = skewed ? sprite_shear_matrix(s.skew) : Mat4::identity();

    // One copy of the sprite drawn with matrix `mm`.
    auto draw = [&](const Mat4& placed) {
        const Mat4 mm = skewed ? placed * shear : placed;
        QuadEmitter em{list, mm, screen, pack_color(spriteColor), kModeTextured, 0};
        if (lit) set_light_frame(em, mm, {s.flipX ? -1.0f : 1.0f, 0.0f}, {0.0f, s.flipY ? -1.0f : 1.0f});
        if (skinned) {
            // The cells of the deformed skin mesh: each vertex shows the fraction of the region it was cut from.
            const Vec2 lo = tex->uv(r.x, r.y), hi = tex->uv(r.x + r.w, r.y + r.h);
            float u0 = lo.x, u1 = hi.x, v0 = lo.y, v1 = hi.y;
            if (s.texture.empty()) {
                u0 = v0 = 0;
                u1 = v1 = 1;
            }
            if (s.flipX) std::swap(u0, u1);
            if (s.flipY) std::swap(v0, v1);
            auto vert = [&](std::uint32_t i) {
                const Vec2 pos = skinMesh.position[i], fr = skinMesh.uv[i];
                const Vec3 p = em.xf(pos.x, pos.y);
                std::uint32_t col = em.color;
                if (soft && !meshColors.empty()) {  // the Sprite's own grid: the mesh was cut from it
                    const std::size_t k =
                        (std::size_t(std::lround(fr.y * float(gridRows))) * std::size_t(gridCols + 1) +
                         std::size_t(std::lround(fr.x * float(gridCols)))) *
                        4;
                    col = pack_color(spriteColor *
                                     Color{meshColors[k], meshColors[k + 1], meshColors[k + 2], meshColors[k + 3]});
                }
                return Vertex2D{p.x, p.y, p.z, u0 + (u1 - u0) * fr.x, v0 + (v1 - v0) * fr.y, col, em.mode, em.aux};
            };
            for (const auto& q : skinMesh.quads) {
                if (soft && lit) {
                    // The normal map turns with each cell: its right and top edges are what the light reads.
                    const Vec2 tl = skinMesh.position[q[0]], bl = skinMesh.position[q[1]];
                    const Vec2 br = skinMesh.position[q[2]], tr = skinMesh.position[q[3]];
                    const Vec2 right = (tr - tl) + (br - bl), up = (tl - bl) + (tr - br);
                    set_light_frame(em, mm, right * (s.flipX ? -1.0f : 1.0f), up * (s.flipY ? -1.0f : 1.0f));
                }
                list.quad(vert(q[0]), vert(q[1]), vert(q[2]), vert(q[3]));
            }
            return;
        }
        if (meshCols > 0) {
            // A grid of cells: vertex (c, r) lies c / meshCols across and r / meshRows down the sprite box (row 0 = the top
            // edge), moved by its offset; each cell is a quad that shows the matching part of the region.
            const Vec2 lo = tex->uv(r.x, r.y), hi = tex->uv(r.x + r.w, r.y + r.h);
            float u0 = lo.x, u1 = hi.x, v0 = lo.y, v1 = hi.y;
            if (s.texture.empty()) {
                u0 = v0 = 0;
                u1 = v1 = 1;
            }
            if (s.flipX) std::swap(u0, u1);
            if (s.flipY) std::swap(v0, v1);
            const std::size_t stride = std::size_t(meshCols) + 1;
            auto vert = [&](int c, int rw) {
                const float fx = float(c) / float(meshCols), fy = float(rw) / float(meshRows);
                float x = bx0 + (bx1 - bx0) * fx, y = by1 + (by0 - by1) * fy;
                if (!meshOffsets.empty()) {
                    const std::size_t k = (std::size_t(rw) * stride + std::size_t(c)) * 2;
                    x += meshOffsets[k];
                    y += meshOffsets[k + 1];
                }
                const Vec3 p = em.xf(x, y);
                std::uint32_t col = em.color;
                if (!meshColors.empty()) {
                    const std::size_t k = (std::size_t(rw) * stride + std::size_t(c)) * 4;
                    col = pack_color(spriteColor *
                                     Color{meshColors[k], meshColors[k + 1], meshColors[k + 2], meshColors[k + 3]});
                }
                return Vertex2D{p.x, p.y, p.z, u0 + (u1 - u0) * fx, v0 + (v1 - v0) * fy, col, em.mode, em.aux};
            };
            for (int rw = 0; rw < meshRows; ++rw)
                for (int c = 0; c < meshCols; ++c)
                    list.quad(vert(c, rw), vert(c, rw + 1), vert(c + 1, rw + 1), vert(c + 1, rw));
            return;
        }
        if (nine) {
            // 9-slice: the borders keep their texture size (1 pixel = 1 unit), the rest stretches. Geometry is laid out
            // unflipped from the top row down, then mirrored about the sprite box for flipX / flipY.
            float border[4], uvBorder[4];
            nine_slice_fit(s.slice, r.w, r.h, size.x, size.y, border, uvBorder);
            const float xs[4] = {bx0, bx0 + border[0], bx1 - border[2], bx1};
            const float ys[4] = {by1, by1 - border[1], by0 + border[3], by0};
            const float us[4] = {0, uvBorder[0], 1 - uvBorder[2], 1}, vs[4] = {0, uvBorder[1], 1 - uvBorder[3], 1};
            auto mx = [&](float x) { return s.flipX ? bx0 + bx1 - x : x; };
            auto my = [&](float y) { return s.flipY ? by0 + by1 - y : y; };
            for (int j = 0; j < 3; ++j)
                for (int i = 0; i < 3; ++i) {
                    if (xs[i + 1] <= xs[i] || ys[j + 1] >= ys[j]) continue;         // an empty border
                    const Vec2 lo = tex->uv(r.x + us[i] * r.w, r.y + vs[j] * r.h);  // inside the atlas when packed
                    const Vec2 hi = tex->uv(r.x + us[i + 1] * r.w, r.y + vs[j + 1] * r.h);
                    em.rect(mx(xs[i]), my(ys[j + 1]), mx(xs[i + 1]), my(ys[j]), lo.x, lo.y, hi.x, hi.y);
                }
            return;
        }
        if (prep.cut && !nine && fxPadX <= 0.0f && fxPadY <= 0.0f) {
            // Cut to the picture (Sprite.cutBudget): the polygon's vertices are fractions of the region, laid out like the mesh grid's
            // (row 0 = the top edge); each quad holds two of its triangles, in the sprite's item and batch.
            const SpriteCutShape& c = *prep.cut;
            const Vec2 lo = tex->uv(r.x, r.y), hi = tex->uv(r.x + r.w, r.y + r.h);
            auto vert = [&](std::uint32_t i) {
                const float fx = c.positions[std::size_t(i) * 2], fy = c.positions[std::size_t(i) * 2 + 1];
                const Vec3 p = em.xf(bx0 + (bx1 - bx0) * fx, by1 + (by0 - by1) * fy);
                return Vertex2D{p.x,      p.y,     p.z,   lo.x + (hi.x - lo.x) * fx, lo.y + (hi.y - lo.y) * fy,
                                em.color, em.mode, em.aux};
            };
            for (std::size_t q = 0; q + 3 < c.quads.size(); q += 4)
                list.quad(vert(c.quads[q]), vert(c.quads[q + 1]), vert(c.quads[q + 2]), vert(c.quads[q + 3]));
            return;
        }
        const Vec2 lo = tex->uv(r.x, r.y), hi = tex->uv(r.x + r.w, r.y + r.h);  // inside the atlas when packed
        float u0 = lo.x, u1 = hi.x, v0 = lo.y, v1 = hi.y;
        if (s.texture.empty()) {
            u0 = v0 = 0;
            u1 = v1 = 1;
        }
        if (s.flipX) std::swap(u0, u1);
        if (s.flipY) std::swap(v0, v1);
        if (fxPadX > 0.0f || fxPadY > 0.0f) {
            // Room for the outer effects: the rectangle grows and the uvs go on linearly past the frame (the shader masks what is
            // outside it, so what the neighbours of an atlas hold is never drawn).
            const float w = bx1 - bx0, h = by1 - by0;
            const float du = (u1 - u0) * fxPadX / w, dv = (v1 - v0) * fxPadY / h;
            em.rect(bx0 - fxPadX, by0 - fxPadY, bx1 + fxPadX, by1 + fxPadY, u0 - du, v0 - dv, u1 + du, v1 + dv);
            return;
        }
        em.rect(bx0, by0, bx1, by1, u0, v0, u1, v1);
    };

    const Parallax* par = screen || buffered ? nullptr : world.get<Parallax>(e);
    if (par && (par->repeatX || par->repeatY) && !f.cam.perspective) {
        // A repeating background: copies every `step` world units along x and/or y, only those the camera can see.
        float minX = 1e30f, maxX = -1e30f, minY = 1e30f, maxY = -1e30f;
        for (int c = 0; c < 4; ++c) {
            const Vec3 p = m.transform_point({(c & 1) ? bx1 : bx0, (c & 2) ? by1 : by0, 0.0f});
            minX = std::min(minX, p.x);
            maxX = std::max(maxX, p.x);
            minY = std::min(minY, p.y);
            maxY = std::max(maxY, p.y);
        }
        const Rect view = f.cam.visible;
        auto range = [&](bool on, float requested, float lo, float hi, float viewLo, float viewHi, float& step, int& n0,
                         int& n1) {
            step = 0.0f;
            n0 = n1 = 0;
            if (!on) return;
            step = requested > 0.0f ? requested : hi - lo;
            if (step < 1e-3f) {
                step = 0.0f;
                return;
            }
            n0 = int(std::ceil((viewLo - hi) / step));
            n1 = int(std::floor((viewHi - lo) / step));
            n1 = std::min(n1, n0 + 63);  // at most 64 copies per axis
        };
        float stepX, stepY;
        int x0, x1, y0, y1;
        range(par->repeatX, par->repeatSize.x, minX, maxX, view.x, view.x + view.w, stepX, x0, x1);
        range(par->repeatY, par->repeatSize.y, minY, maxY, view.y, view.y + view.h, stepY, y0, y1);
        for (int iy = y0; iy <= y1; ++iy)
            for (int ix = x0; ix <= x1; ++ix) {
                Mat4 mm = m;
                mm.at(3, 0) += float(ix) * stepX;
                mm.at(3, 1) += float(iy) * stepY;
                draw(mm);
            }
    } else {
        draw(m);
    }
    list.end_item();
}

}  // namespace

namespace {

// Draws the Shape2D `s` of entity `e` into `list`, in the space it says. Reads the World and the Frame (its mask is not looked at:
// the caller has decided that the camera draws it). Writes where the shape is drawn to `*pos` (when it is drawn). Returns false
// when it draws nothing (inactive, transparent, clipped away): nothing is counted then; true counts it in the stats, even when
// its quads are none (a line of no length).
bool emit_shape(World& world, Frame& f, Entity e, Shape2D& s, QuadList& list, Vec3* pos) {
    Assets& assets = *f.assets;
    // Invisible only when every colour the shape draws with is transparent: a gradient fill also uses color2 (the
    // documented vignette starts at alpha 0 and ends opaque).
    // A soft body's shape is its outline as it is now: one colour, without the rectangle's and circle's extras.
    const SoftBody2D* soft = s.space == RenderSpace::World ? world.get<SoftBody2D>(e) : nullptr;
    SoftBody2DPose softPose;
    if (!entity_active(world, f, e)) return false;
    if (soft && !soft_body2d_pose(world, e, *soft, world.interp().blend(e), softPose)) soft = nullptr;
    const bool usesColor2 = !soft && s.filled && s.gradient != ShapeGradient::None;
    const Color tint = inherited_tint(world, f, e, s.space != RenderSpace::Screen);
    Color color1 = s.color * tint, color2 = s.color2 * tint;
    // A flash (feel.h) is mixed into the colours here: the SDF shape mode has no room for it in the shader.
    const std::optional<Color> flash = inherited_flash(world, f, e);
    if (flash) {
        color1 = flash_mix(color1, *flash);
        color2 = flash_mix(color2, *flash);
    }
    // A gradient with stops or an easing is read from a row of the ramp texture (gradient_ramp.h); only the shapes the SDF
    // path draws (rectangle, circle) have a gradient.
    GradientSpec spec;
    int rampRow = -1;
    const bool rampShape = usesColor2 && (s.shape == ShapeType::Rectangle || s.shape == ShapeType::Circle);
    if (rampShape) {
        std::string problem;
        if (gradient_spec(s, tint, spec, &problem)) {
            if (!problem.empty() && f.warnedGradientStops && !*f.warnedGradientStops) {
                *f.warnedGradientStops = true;
                FA_WARN("render", "{} (entity '{}'; reported once per scene)", problem, world.info(e).name);
            }
            if (flash)
                for (int i = 0; i < spec.count; ++i)
                    spec.color[std::size_t(i)] = flash_mix(spec.color[std::size_t(i)], *flash);
            if (f.ramps) rampRow = f.ramps->acquire(spec);
            if (rampRow <
                0) {  // no ramp room (all rows used by this frame's shapes): the first and last stop, blended linearly
                color1 = spec.color[0];
                color2 = spec.color[std::size_t(spec.count - 1)];
            }
        }
    }
    bool visible = color1.a > 0.0f || (usesColor2 && color2.a > 0.0f);
    if (rampRow >= 0)
        for (int i = 0; i < spec.count; ++i) visible = visible || spec.color[std::size_t(i)].a > 0.0f;
    if (!visible) return false;
    bool screen = s.space == RenderSpace::Screen;
    Mat4 m = draw_matrix(world, e, screen);
    Rect clip;
    if (screen && !screen_clip(world, e, f, clip)) return false;
    if (screen && !turned_parent_matrix(world, e, f, s.anchor, s.safeArea, ui_mirrored(world, e), m))
        apply_anchor(m, s.anchor, s.safeArea, world, f, screen && ui_mirrored(world, e));
    if (screen && ui_mirrored(world, e))
        m = m * Mat4::scale({-1.0f, 1.0f, 1.0f});  // every shape is symmetric about its box, but a line
    if (pos) *pos = m.translation();
    if (rampRow >= 0)
        list.begin_item(s.layer, secondary_key(f, m, false), f.ramps->texture(), SamplerKind::LinearClamp, s.blend,
                        clip);
    else
        list.begin_item(s.layer, secondary_key(f, m, false), assets.white(), SamplerKind::Nearest, s.blend, clip);
    if (!screen) list.set_motion_source(e.bits(), m);  // M76-P1d
    if (s.lit && !screen) {
        list.set_lit(nullptr);
        QuadFx fx;
        fx.layers = s.lightLayers;
        list.set_fx(fx);
    }
    list.set_material(assets.sprite_material(s.material, s.materialParams));  // may load it: on this thread
    QuadEmitter em{list, m, screen, pack_color(color1), kModeTextured, 0};
    // Bounding box [bx0,bx1] x [by0,by1] in local units (y up; screen space flips it): pivot (0,0) = bottom-left.
    float bx0 = -s.pivot.x * s.size.x, bx1 = bx0 + s.size.x;
    float by0 = -s.pivot.y * s.size.y, by1 = by0 + s.size.y;
    float hw = s.size.x * 0.5f, hh = s.size.y * 0.5f;
    float t = std::max(0.0f, s.thickness);
    // Rounded corners, a soft edge or a gradient go through the SDF shader; plain shapes keep the batched fast path.
    const bool fx = s.softness > 0.0f || (s.filled && s.gradient != ShapeGradient::None);
    if (soft) {
        soft_shape(em, softPose.now, s.filled, t);
        list.end_item();
        ++f.stats->shapes;
        return true;
    }
    switch (s.shape) {
        case ShapeType::Rectangle:
            if (fx || s.cornerRadius > 0.0f) {
                sdf_shape(em, s, bx0 + hw, by0 + hh, hw, hh, std::min(s.cornerRadius, std::min(hw, hh)), t,
                          pack_color(color2), rampRow);
            } else if (s.filled) {
                em.rect(bx0, by0, bx1, by1, 0, 0, 1, 1);
            } else {
                t = std::min(t, std::min(hw, hh));
                em.rect(bx0, by1 - t, bx1, by1, 0, 0, 1, 1);
                em.rect(bx0, by0, bx1, by0 + t, 0, 0, 1, 1);
                em.rect(bx0, by0 + t, bx0 + t, by1 - t, 0, 0, 1, 1);
                em.rect(bx1 - t, by0 + t, bx1, by1 - t, 0, 0, 1, 1);
            }
            break;
        case ShapeType::Circle: {
            float r = hw;  // diameter = size.x; the pivot refers to the circle's bounding square
            float cx = bx0 + r, cy = -s.pivot.y * s.size.x + r;
            if (fx) {
                sdf_shape(em, s, cx, cy, r, r, r, t, pack_color(color2), rampRow);
                break;
            }
            em.mode = float(s.filled ? kModeCircle : kModeRing);
            em.aux = s.filled ? 0.0f : std::clamp(1.0f - t / std::max(r, 1e-4f), 0.0f, 1.0f);
            em.rect(cx - r, cy - r, cx + r, cy + r, -1, -1, 1, 1);
            break;
        }
        case ShapeType::Line: line_quad(em, {0, 0}, s.size, std::max(t, 0.5f)); break;
        case ShapeType::Triangle: {
            const Vec2 pts[3] = {{bx0 + hw, by1}, {bx0, by0}, {bx1, by0}};  // apex, bottom-left, bottom-right
            // The incentre is equally far from all three edges, so the inward outline is as thick on every side.
            const float a = distance(pts[1], pts[2]), b = distance(pts[2], pts[0]), c = distance(pts[0], pts[1]);
            const float perimeter = a + b + c;
            const Vec2 incentre = perimeter > 1e-6f ? (pts[0] * a + pts[1] * b + pts[2] * c) / perimeter : pts[0];
            polygon_shape(em, pts, 3, incentre, s.filled, t);
            break;
        }
        case ShapeType::Diamond: {
            // Rhombus whose 4 points are the middles of the size box's edges.
            const float cx = bx0 + hw, cy = by0 + hh;
            const Vec2 pts[4] = {{cx, by1}, {bx0, cy}, {cx, by0}, {bx1, cy}};  // top, left, bottom, right
            polygon_shape(em, pts, 4, {cx, cy}, s.filled, t);
            break;
        }
        case ShapeType::Polygon:
        case ShapeType::Star: {
            // Vertices on the ellipse inscribed in the size box, counter-clockwise, the first one pointing up. A star
            // alternates tips (full radius) and notches (`innerRadius` of it).
            const bool star = s.shape == ShapeType::Star;
            const int n = std::clamp(star ? s.points : s.sides, kShape2DMinTips, kMaxPolygonTips) * (star ? 2 : 1);
            const float notch = std::clamp(s.innerRadius, 0.0f, 1.0f), cx = bx0 + hw, cy = by0 + hh;
            Vec2 pts[kMaxPolygonVerts];
            for (int i = 0; i < n; ++i) {
                const float ang = radians(90.0f) + kTau * float(i) / float(n), k = star && (i & 1) ? notch : 1.0f;
                pts[i] = {cx + hw * k * std::cos(ang), cy + hh * k * std::sin(ang)};
            }
            polygon_shape(em, pts, n, {cx, cy}, s.filled, t);
            break;
        }
    }
    list.end_item();
    ++f.stats->shapes;
    return true;
}

}  // namespace

namespace {

// The part of gather_2d that every camera does for itself: Tilemaps (only the cells in the camera's rectangle) and Text (the glyph
// raster, the pixel snapping and the lit facing depend on the camera), see scene2d.h.
void gather_tilemaps_and_text(World& world, Frame& f) {
    Assets& assets = *f.assets;
    auto pick = [&](RenderSpace sp) -> QuadList& { return sp == RenderSpace::Screen ? f.screen : f.world; };

    // ---- tilemaps ----
    world.each<Tilemap>([&](Entity e, Tilemap& tm) {
        if (!f.wantWorld || !entity_active(world, f, e) || tm.tileSize.x <= 0 || tm.tileSize.y <= 0) return;
        if (!f.mask.draws(world, e) || f.editor_hidden(e))
            return;  // Camera.showTags / hideTags; a layer the editor hides
        // The same size 2D physics collides with (rows form: the rows; flat form: width/height). The tiles are read in
        // place from the component each frame: nothing is copied out of the Json.
        const TilemapSize grid = tilemap_size(tm);
        if (grid.empty()) return;
        const Color tmColor = tm.color * inherited_tint(world, f, e);
        if (f.anyTint && tmColor.a <= 0.0f) return;  // a Tint that hides the map
        const int w = grid.width, h = grid.height;
        TextureAsset* tex = assets.texture(tm.tileset);
        float tw = tm.tileSize.x, th = tm.tileSize.y;
        // columns = 0 (the default) means: as many whole tiles as fit across the tileset image.
        int cols = std::max(1, tileset_columns(tm, tex->width));
        Mat4 m = draw_matrix(world, e, false);
        QuadList& list = f.world;
        list.begin_item(tm.layer, secondary_key(f, m, false), tex, SamplerKind::Nearest);
        if (tm.lit) list.set_lit(tm.normalMap.empty() ? nullptr : assets.texture(tm.normalMap));
        list.set_fx(item_fx(f, assets, tm.emissive, tm.emissiveIntensity, std::string(), tm.lit, tm.lightLayers));
        // One material for the whole component; the bands below only hold quads that join this item (add_quads_of).
        list.set_material(assets.sprite_material(tm.material, tm.materialParams));
        list.set_motion_source(e.bits(), m);  // M76-P1d: a map moved by its Transform has its own velocity
        float texW = float(std::max(1, tex->width)), texH = float(std::max(1, tex->height));
        if (const SpriteFx* own = world.get<SpriteFx>(e)) {
            SpriteFx windyFx;  // the SpriteFx with the scene's wind added, when there is one
            const SpriteFx* sfx = sprite_fx_in_wind(*own, scene_wind_field(world.settings(), f.clock), m.translation(),
                                                    f.reduceMotion, windyFx);
            // SpriteFx on a map: the effects work on each tile (its cell of the tileset), never past the tile's edge.
            SpriteFxFrame frame;
            frame.grid = true;
            frame.origin[0] = float(tm.margin) / texW;
            frame.origin[1] = float(tm.margin) / texH;
            frame.stride[0] = (tw + float(tm.spacing)) / texW;
            frame.stride[1] = (th + float(tm.spacing)) / texH;
            frame.size[0] = tw / texW;
            frame.size[1] = th / texH;
            frame.uvPerPx[0] = 1.0f / texW;
            frame.uvPerPx[1] = 1.0f / texH;
            frame.time = f.clock;
            frame.worldX = m.translation().x;
            frame.reduceMotion = f.reduceMotion;
            std::vector<float> row;
            if (const int n = pack_sprite_fx(*sfx, frame, row)) list.set_sprite_fx(row.data(), n);
        }
        bool cull = !f.cam.perspective;
        Rect view = f.cam.visible;
        view.x -= 1;
        view.y -= 1;
        view.w += 2;
        view.h += 2;
        // An isometric map is drawn row by row from the top corner: back to front, so a tile covers the edge of the ones
        // behind it. Its tiles are diamonds placed by tilemap_cell_center(); the picture hangs from the diamond's top corner
        // by groundOffset (a taller picture shows the side of a block, or a tree that rises above the ground).
        const bool iso = tilemap_isometric(tm);
        const float isoHw = tw * 0.5f, isoHh = tilemap_ground_height(tm) * 0.5f;
        int c0 = 0, c1 = w - 1, r0 = 0, r1 = h - 1;
        if (iso && cull) {
            // The cells whose picture can reach the view: the view's corners in cell space, widened by the picture's extent.
            float lm[4];
            tilemap_local_to_cell(tm, lm);
            const Mat4 inv = m.inverse();
            float minA = 1e30f, maxA = -1e30f, minB = 1e30f, maxB = -1e30f;
            // The view grows by one picture (tw, th) in every direction, so a picture centred outside still counts.
            const Rect wide{view.x - tw, view.y - th, view.w + 2 * tw, view.h + 2 * th};
            for (int k = 0; k < 4; ++k) {
                const Vec3 q =
                    inv.transform_point({wide.x + ((k & 1) ? wide.w : 0.0f), wide.y + ((k & 2) ? wide.h : 0.0f), 0.0f});
                const float a = lm[0] * q.x + lm[1] * q.y, b = lm[2] * q.x + lm[3] * q.y;
                minA = std::min(minA, a);
                maxA = std::max(maxA, a);
                minB = std::min(minB, b);
                maxB = std::max(maxB, b);
            }
            if (std::isfinite(minA + maxA + minB + maxB)) {
                c0 = std::max(0, int(std::floor(minA)) - 1);
                c1 = std::min(w - 1, int(std::ceil(maxA)) + 1);
                r0 = std::max(0, int(std::floor(minB)) - 1);
                r1 = std::min(h - 1, int(std::ceil(maxB)) + 1);
            }
        }
        // Animated tiles: the frame every animated tile index shows now (the engine clock, so a paused or recorded game shows
        // the same frame). Null when the map has none; the cells are then drawn as they are.
        TileAnimTable animScratch;
        const TileAnimTable* anim =
            tile_anim_table(f.tileAnims, e.bits(), tm.tileAnimations, world.time() * 1000.0, animScratch);
        // The rows r0..r1, in order, into `out` (the list of this pass, or a chunk's own list whose quads join it).
        auto emit_rows = [&](QuadList& out, int rowFrom, int rowTo) {
            QuadEmitter em{out, m, false, pack_color(tmColor), kModeTextured, 0};
            for (int r = rowFrom; r <= rowTo; ++r) {
                for (int c = c0; c <= c1; ++c) {
                    const int value = tilemap_tile_at(tm, grid, c, r);
                    if (value < 0) continue;
                    const int idx = anim ? anim->frame_of(tile_index(value)) : tile_index(value),
                              flags = tile_flags(value);
                    float x0, x1, y0, y1;
                    if (iso) {
                        x0 = float(c - r) * isoHw - isoHw;
                        x1 = x0 + tw;
                        y1 = -float(c + r) * isoHh + tm.groundOffset;
                        y0 = y1 - th;
                    } else {
                        x0 = float(c) * tw;
                        y1 = -float(r) * th;
                        x1 = x0 + tw;
                        y0 = y1 - th;
                    }
                    if (cull) {
                        Vec3 a = em.xf(x0, y0), b = em.xf(x1, y1);
                        Rect box{std::min(a.x, b.x), std::min(a.y, b.y), std::fabs(a.x - b.x), std::fabs(a.y - b.y)};
                        if (!box.overlaps(view)) continue;
                    }
                    float px = float(tm.margin) + float(idx % cols) * (tw + float(tm.spacing));
                    float py = float(tm.margin) + float(idx / cols) * (th + float(tm.spacing));
                    if (tm.lit) {  // a turned tile turns its normals with it
                        Vec2 right, up;
                        tile_axes(flags, right, up);
                        set_light_frame(em, m, right, up);
                    }
                    if (flags == 0) {
                        em.rect(x0, y0, x1, y1, px / texW, py / texH, (px + tw) / texW, (py + th) / texH);
                    } else {
                        // Corners top-left, bottom-left, bottom-right, top-right of the tile show these spots of its image.
                        static const float kCorner[4][2] = {{0, 0}, {0, 1}, {1, 1}, {1, 0}};
                        Vec2 uv[4];
                        for (int k = 0; k < 4; ++k) {
                            const Vec2 s = tile_source(flags, kCorner[k][0], kCorner[k][1]);
                            uv[k] = {(px + s.x * tw) / texW, (py + s.y * th) / texH};
                        }
                        em.rect_uv(x0, y0, x1, y1, uv);
                    }
                }
            }
        };
        // A big map is cut into bands of rows drawn as jobs (render_jobs.h) once kParallelTiles cells are in view, each
        // band about kTileChunk cells: a cell costs ~20 ns to cull and emit. The bands join the item in row order.
        const std::size_t rows = r1 >= r0 ? std::size_t(r1 - r0 + 1) : 0,
                          rowCells = c1 >= c0 ? std::size_t(c1 - c0 + 1) : 0;
        const rjobs::Split rowSplit =
            rjobs::split(rows, std::max<std::size_t>(1, kTileChunk / std::max<std::size_t>(1, rowCells)),
                         rows * rowCells >= kParallelTiles ? 2 : rows + 1);
        if (rowSplit.chunks <= 1) {
            emit_rows(list, r0, r1);
        } else {
            std::vector<QuadList> bands(rowSplit.chunks);
            rjobs::run("render.gather_tilemap", rowSplit, [&](const jobs::Chunk& ch) {
                QuadList& band = bands[ch.index];
                band.begin_item(tm.layer, 0.0f, tex, SamplerKind::Nearest);
                emit_rows(band, r0 + int(ch.begin), r0 + int(ch.end) - 1);
            });
            for (const QuadList& band : bands) list.add_quads_of(band);
        }
        list.end_item();
    });

    // ---- text ----
    // Text.lit: the 3D lights, gathered the first time a lit Text is drawn this frame.
    struct TextLight {
        int type;
        Vec3 pos;
        Vec3 dir;
        Vec3 color;
        float range, cosOuter;
    };
    std::vector<TextLight> textLights;
    bool textLightsGathered = false;
    // What a flat surface at `pos` facing `normal` receives: SceneSettings.ambientLight + the Lambert term of every Light with the
    // mesh shader's fall-off (mesh_common.glsl), once per Text. The colours (ambientLight, Light.color) are the authored sRGB values,
    // not converted to the scene's space: the factor multiplies the text's own authored tint, and the shader converts the product
    // (one light, or the ambient alone, then gives the same linear result as the mesh path). With several lights the sum is taken
    // on the authored values, which comes out a little brighter than the mesh path's sum of linear light.
    auto text_light_factor = [&](Vec3 pos, Vec3 normal) {
        if (!textLightsGathered) {
            textLightsGathered = true;
            world.each<Light>([&](Entity le, Light& l) {
                if (!entity_active(world, le)) return;
                const Mat4 lm = world.world_matrix(le);
                const Vec3 d = normalize(lm.transform_dir(kForward));
                textLights.push_back({int(l.type == LightType::Directional ? 0
                                          : l.type == LightType::Spot
                                              ? 2
                                              : 1),  // the 2D lighting has no area light: it counts as a point light
                                      lm.translation(), d, Vec3{l.color.r, l.color.g, l.color.b} * l.intensity, l.range,
                                      std::cos(radians(l.spotAngle))});
            });
        }
        const Color amb = world.settings().ambientLight;
        Vec3 total{amb.r, amb.g, amb.b};
        for (const TextLight& l : textLights) {
            Vec3 toLight = -l.dir;
            float atten = 1.0f;
            if (l.type != 0) {
                const Vec3 d = l.pos - pos;
                const float dist = length(d);
                toLight = d / std::max(dist, 1e-4f);
                const float range = std::max(l.range, 1e-3f), q = dist / range;
                const float x = std::clamp(1.0f - q * q, 0.0f, 1.0f);
                atten = x * x;
                if (l.type == 2) {
                    const float ca = dot(-toLight, l.dir);
                    const float t =
                        std::clamp((ca - l.cosOuter) / std::max(0.25f * (1.0f - l.cosOuter), 1e-6f), 0.0f, 1.0f);
                    atten *= t * t * (3.0f - 2.0f * t);
                }
            }
            total += l.color * (std::max(dot(normal, toLight), 0.0f) * atten);
        }
        return Color{std::min(total.x, 1.0f), std::min(total.y, 1.0f), std::min(total.z, 1.0f), 1.0f};
    };
    world.each<Text>([&](Entity e, Text& t) {
        if (!entity_active(world, f, e) || t.text.empty() || t.color.a <= 0.0f || t.fontSize <= 0.0f) return;
        Color textTint = inherited_tint(world, f, e, t.space != RenderSpace::Screen);
        if (textTint.a <= 0.0f) return;
        if (t.space == RenderSpace::Screen ? !f.wantScreen || other_surface(world, e, f) : !f.wantWorld) return;
        if (t.space == RenderSpace::World && !f.mask.draws(world, e)) return;  // Camera.showTags / hideTags
        bool screen = t.space == RenderSpace::Screen;
        Mat4 m = draw_matrix(world, e, screen);
        if (t.lit && !screen && !f.cam.studio) {
            // The text is a flat surface whose front is its local +Z; seen from behind, the side facing the camera is lit.
            Vec3 n = normalize(m.transform_dir(Vec3{0, 0, 1}));
            const Vec3 pos = m.translation();
            if (dot(n, f.cam.position - pos) < 0.0f) n = -n;
            textTint = textTint * text_light_factor(pos, n);
        }
        Rect clip;
        if (screen && !screen_clip(world, e, f, clip)) return;
        float scale = matrix_scale_x(m);
        float ppu;
        if (screen)
            ppu = f.screenScale;
        else if (f.cam.perspective) {
            float dist = std::max(0.1f, length(m.translation() - f.cam.position));
            ppu = (float(f.targetH) * f.cam.viewport.h * 0.5f) / (std::tan(radians(f.cam.fov) * 0.5f) * dist);
        } else
            ppu = f.cam.pixelsPerUnit;
        float eff = ppu * scale * (screen ? 1.0f : f.renderScale);
        // Layout in LOCAL units (the entity scale is applied by the matrix), so the raster size uses eff. Screen-space Text
        // follows the player's text size option; world-space Text is part of the world and does not.
        // align start / end are the edges of the current language's direction; the font layer only knows left / right.
        Text resolved;
        const Text* drawn = &t;
        const bool mirrored = screen && ui_mirrored(world, e);
        const TextDirection dir = world.language().empty() ? t.direction : text_paragraph_direction(t, world.rtl());
        if (t.align == Align::Start || t.align == Align::End || mirrored || dir != t.direction) {
            resolved = t;
            if (t.align == Align::Start || t.align == Align::End)
                resolved.align =
                    (t.align == Align::Start) != text_starts_right(t, world.rtl()) ? Align::Left : Align::Right;
            if (mirrored) resolved.pivot.x = 1.0f - t.pivot.x;
            resolved.direction = dir;
            drawn = &resolved;
        }
        // The size comes from fit_text (text_fit.h): the player's text size capped by maxTextScale, shrunk by autoShrink.
        const TextExtent extent = frame_text_extent(f, screen ? f.uiScale : 1.0f);
        const float px = t.autoShrink
                             ? fit_text(text_fit_spec(t), t.text, t.font, f.textScale, extent).px
                             : t.fontSize * (screen ? effective_text_scale(f.textScale, t.maxTextScale) : 1.0f);
        TextLayout lay = f.fonts->layout(*drawn, px, eff);
        if (lay.quads.empty() && lay.icons.empty()) return;
        if (t.visibleCharacters == 0) return;
        if (screen && !turned_parent_matrix(world, e, f, t.anchor, t.safeArea, mirrored, m))
            apply_anchor(m, t.anchor, t.safeArea, world, f, mirrored);
        // Pixel-snap the anchor for crisp glyphs when the transform is axis aligned. A world-space text snaps on the grid of the
        // camera's own pixels (its visible rectangle's corner is the origin of the grid), so it is a screen-space snap: a floating-
        // origin rebase moves the position and the corner by the same whole offset and the snapped pixel does not change.
        if ((screen || !f.cam.perspective) && axis_aligned(m)) {
            float ox = screen ? 0.0f : f.cam.visible.x, oy = screen ? 0.0f : f.cam.visible.y;
            float k = screen ? 1.0f : f.cam.pixelsPerUnit;
            m.at(3, 0) = std::round((m.at(3, 0) - ox) * k) / k + ox;
            m.at(3, 1) = std::round((m.at(3, 1) - oy) * k) / k + oy;
        }
        TextMotion motion{f.time, f.reduceMotion};
        motion.fx = world.get<SpriteFx>(e);
        motion.fxClock = f.clock;
        motion.fxWorldX = m.translation().x;
        TextRevealPlan
            revealPlan;  // the timed reveal (Text.revealSpeed): only while it runs; a finished or plain text has none
        if (float elapsed = 0; text_reveal_draw_time(t, elapsed)) {
            revealPlan = text_reveal_plan(t);
            if (elapsed < revealPlan.end) {
                motion.revealStart = &revealPlan.start;
                motion.revealElapsed = elapsed;
                motion.revealDuration =
                    t.revealStyle == TextRevealStyle::None ? 0.0f : std::max(0.0f, t.revealGlyphDuration);
                motion.revealStyle = t.revealStyle;
            }
        }
        f.stats->textGlyphs += emit_text(pick(t.space), m, screen, lay, t.color * textTint, *f.fonts, assets, t.layer,
                                         secondary_key(f, m, false), clip, t.visibleCharacters, textTint,
                                         assets.sprite_material(t.material, t.materialParams), motion);
    });
}

}  // namespace

// ---------------------------------------------------------------------------
// Scene2D: the camera-independent part of the gather, once per frame (scene2d.h)
// ---------------------------------------------------------------------------
Scene2D::Slot& Scene2D::slot_of(std::vector<Slot>& table, const World& world, Entity e) {
    if (single_) return scratch_ = Slot{};
    // Sized once from the world's index range; an entity created during the gather grows it.
    if (table.empty()) table.resize(world.index_bound());
    if (e.index >= table.size()) table.resize(std::size_t(e.index) + 1);
    return table[e.index];
}

float Scene2D::sort_key(const Slot& s, const Frame& f) const {
    if (f.cam.perspective) return length(s.pos - f.cam.position);
    return s.ySort ? s.pos.y : 0.0f;
}

namespace {

// Whether what an entity draws can be copied from the quads another camera made: not when it follows a Parallax layer (its matrix
// holds the shift of the camera that drew it, and its repeat the camera's rectangle) or shows a render target's texture (the
// target's own camera sees the checker where the others see the target), nor when a texture of its material's params
// does (the same rule: the material's use holds the texture that the camera which resolved it was shown).
bool camera_independent(const World& world, Entity e, bool screen, const std::string& tex, const std::string& tex2,
                        const Json& materialParams) {
    return !screen && !world.has<Parallax>(e) && !Assets::is_target_id(tex) && !Assets::is_target_id(tex2) &&
           !Assets::params_name_target(materialParams);
}

}  // namespace

namespace {

// M111.4c: the polygon Sprite.cutBudget cuts out of `s`'s picture, or null when the sprite is drawn as its quad: it has no budget, its
// picture is not a project file or its region is not whole pixels inside it, or it is not the plain rectangle (flip, 9-slice, mesh
// grid, skin, buffers, a material or a SpriteFx, which can draw or move pixels where the picture has none). The decision is the same
// every frame for the same sprite; Assets::sprite_cut does the cut once.
const SpriteCutShape* sprite_cut_for(const World& world, Entity e, const Sprite& s, const SpritePrep& p,
                                     Assets& assets) {
    const int budget = sprite_cut_budget(s.cutBudget);
    if (budget < 0 || s.texture.empty() || !p.tex || p.instances > 0 || p.material.use) return nullptr;
    if (s.flipX || s.flipY || s.slice.x > 0 || s.slice.y > 0 || s.slice.z > 0 || s.slice.w > 0) return nullptr;
    if (s.meshColumns > 0 || s.meshRows > 0) return nullptr;
    if (world.has<SpriteSkin>(e) || world.has<SpriteFx>(e)) return nullptr;
    Rect r = s.region;
    if (r.w <= 0 || r.h <= 0) r = Rect{0, 0, float(p.tex->width), float(p.tex->height)};
    auto whole = [](float v) { return std::isfinite(v) && v >= 0.0f && v < 65536.0f && v == std::floor(v); };
    if (!whole(r.x) || !whole(r.y) || !whole(r.w) || !whole(r.h)) return nullptr;
    // The filtering reach around the visible texels: one texel for a nearest-neighbour picture, and for a linear one two texels for each
    // texel of the picture that one texel of the sprite's size covers (the mip level and the bilinear taps of a shrunk picture reach that
    // far past the edge), at most 8. The size is the sprite's in world units, at one pixel per unit: a camera that shrinks it further
    // (a zoom out, a small render scale) is not in the key, so a sprite shown much smaller than its size may lose a faint edge texel.
    int margin = 1;
    if (!s.pixelArt) {
        const float sx = s.size.x > 0.0f ? s.size.x : r.w, sy = s.size.y > 0.0f ? s.size.y : r.h;
        const float reduction = std::max(r.w / std::max(sx, 1e-3f), r.h / std::max(sy, 1e-3f));
        margin = std::isfinite(reduction) ? std::clamp(int(std::ceil(std::min(reduction, 8.0f))) * 2, 2, 8) : 8;
    }
    return assets.sprite_cut_of(e.index, s.texture, *p.tex, int(r.x), int(r.y), int(r.w), int(r.h), budget, margin);
}

}  // namespace

void Scene2D::gather_sprites(World& world, Frame& f) {
    Assets& assets = *f.assets;
    using State = Slot::State;
    // One step per Sprite this camera draws, in the order of the Sprites: copied from a donor (prep < 0) or built (preps[prep]).
    struct Step {
        std::uint32_t slot;
        int prep;
    };
    std::vector<SpritePrep> preps;
    std::vector<Step> steps;
    std::size_t copies = 0;
    // M109: the Sprite of a Billboard draws as a mesh in the 3D pipeline (RenderScene::add_billboards), not here. Only a world-space
    // sprite of a player that has the mesh pipeline.
    const bool billboards = world.any<Billboard>() && feature_on(player_features(), Feature::Mesh3D);
    world.each<Sprite>([&](Entity e, Sprite& s) {
        if (billboards && s.space == RenderSpace::World && s.color.a > 0.0f && world.get<Billboard>(e)) return;
        Slot& sl = slot_of(sprites_, world, e);
        if (sl.state == State::Skip) return;
        if (sl.state == State::Todo &&
            (!entity_active(world, f, e) || s.color.a <= 0.0f || is_dressed_driver(world, e))) {
            sl.state = State::Skip;
            return;
        }
        const bool screen = s.space == RenderSpace::Screen;
        if (screen ? !f.wantScreen || other_surface(world, e, f) : !f.wantWorld) return;
        if (!screen && !f.mask.draws(world, e)) return;  // Camera.showTags / hideTags
        if (sl.state == State::Share && sl.donor != &f.world) {
            steps.push_back({e.index, -1});
            ++copies;
            return;
        }
        SpritePrep p;
        p.color = s.color * inherited_tint(world, f, e, !screen);
        if (p.color.a <= 0.0f) {
            sl.state = State::Skip;  // the Tint of the ancestors hides it from every camera
            return;
        }
        p.e = e;
        p.s = &s;
        p.tex = assets.streamed_texture(s.texture);
        p.screen = screen;
        if (p.screen && !screen_clip(world, e, f, p.clip)) return;
        p.material = assets.sprite_material(s.material, s.materialParams);  // may load it: here, not in the jobs
        // A material with "buffers" draws the sprite's quad Sprite.instances times; one that does not fit its buffers
        // draws nothing (said once, with the entity). Checked here, on the main thread: the buffers are looked up in
        // the renderer's Compute.
        // Without CustomShaders (M89) there is no material (Assets answers none) and instances draws the one normal quad.
        if (feature_on(player_features(), Feature::CustomShaders) &&
            (s.instances > 0 ||
             (p.material.use && !p.material.use->error && !p.material.use->material->buffers.empty()))) {
            const MeshBufferUse bu = resolve_sprite_buffers(assets, f.compute, e, s, p.material.use);
            if (bu.skip) {
                sl.state = State::Skip;
                return;
            }
            if (bu.active) p.instances = bu.instances;
        }
        p.mirrored = p.screen && ui_mirrored(world, e);
        p.lit = s.lit && !p.screen;
        if (p.lit) {
            // Sprite.normalFrom: the file's normals, or the map made from the sprite's own picture or from the grey heightMap (once,
            // cached per picture and strength: Assets::generated_normal).
            if (s.normalFrom == SpriteNormalFrom::Sprite)
                p.normal = assets.generated_normal(s.texture, false, s.normalStrength);
            else if (s.normalFrom == SpriteNormalFrom::Height)
                p.normal = assets.generated_normal(s.heightMap, true, s.normalStrength);
            else if (!s.normalMap.empty())
                p.normal = assets.streamed_texture(s.normalMap);
        }
        p.fx = item_fx(f, assets, s.emissive, s.emissiveIntensity, s.emissiveMap, p.lit, s.lightLayers);
        if (p.lit && s.rimIntensity > 0.0f && std::isfinite(s.rimIntensity)) {
            const Color rc = to_scene(s.rimColor, f.linear);
            const float k = std::min(s.rimIntensity, 16.0f);
            p.fx.rim[0] = std::max(rc.r, 0.0f) * k;
            p.fx.rim[1] = std::max(rc.g, 0.0f) * k;
            p.fx.rim[2] = std::max(rc.b, 0.0f) * k;
        }
        p.cut = sprite_cut_for(world, e, s, p, assets);
        p.pivot = s.pivot;
        if (const SpriteAnimator* anim = world.get<SpriteAnimator>(e))
            p.pivot = sprite_effective_pivot(s, *anim, animator_plan(f, *anim, s.texture));
        p.slotIndex = e.index;
        p.block = dressed_layer_block(world, e);
        if (sl.state == State::Todo) {
            if (camera_independent(world, e, screen, s.texture, p.lit ? s.normalMap : std::string(),
                                   s.materialParams) &&
                !Assets::is_target_id(s.emissiveMap))
                p.share = true;
            else
                sl.state = State::Direct;
        }
        steps.push_back({e.index, int(preps.size())});
        preps.push_back(p);
    });
    if (steps.empty()) return;

    // The Sprites to build go into this camera's lists as before (as jobs from kParallelSprites on, joined in chunk order). When some
    // Sprites are copied from a donor the two kinds must interleave in the order of the Sprites, so the built ones go into scratch
    // lists first and are merged below.
    const bool merge = copies > 0;
    QuadList scratchWorld, scratchScreen;
    QuadList& outWorld = merge ? scratchWorld : f.world;
    QuadList& outScreen = merge ? scratchScreen : f.screen;
    struct Range {
        std::uint32_t first = 0, count = 0;  // items of the Sprite, in the list its quads were made into
    };
    std::vector<Range> ranges(preps.size());
    if (!preps.empty()) {
        const bool warnMesh = f.warnedSpriteMesh && !*f.warnedSpriteMesh;
        std::vector<SpriteNotes> notes(preps.size());
        auto build = [&](std::size_t i, QuadList& worldList, QuadList& screenList) {
            QuadList& list = preps[i].screen ? screenList : worldList;
            ranges[i].first = std::uint32_t(list.items.size());
            emit_sprite(world, f, preps[i], warnMesh, list, notes[i]);
            ranges[i].count = std::uint32_t(list.items.size()) - ranges[i].first;
        };
        const rjobs::Split spriteSplit = rjobs::split(preps.size(), kSpriteGrain, kParallelSprites);
        if (spriteSplit.chunks <= 1) {
            for (std::size_t i = 0; i < preps.size(); ++i) build(i, outWorld, outScreen);
        } else {
            std::vector<QuadList> worldParts(spriteSplit.chunks), screenParts(spriteSplit.chunks);
            std::vector<std::pair<std::size_t, std::size_t>> chunkRange(spriteSplit.chunks);
            rjobs::run("render.gather_sprites", spriteSplit, [&](const jobs::Chunk& c) {
                chunkRange[c.index] = {c.begin, c.end};
                for (std::size_t i = c.begin; i < c.end; ++i) build(i, worldParts[c.index], screenParts[c.index]);
            });
            for (std::size_t k = 0; k < spriteSplit.chunks; ++k) {
                const std::uint32_t baseWorld = std::uint32_t(outWorld.items.size()),
                                    baseScreen = std::uint32_t(outScreen.items.size());
                for (std::size_t i = chunkRange[k].first; i < chunkRange[k].second; ++i)
                    ranges[i].first += preps[i].screen ? baseScreen : baseWorld;
                outWorld.append(worldParts[k]);
                outScreen.append(screenParts[k]);
            }
        }
        for (std::size_t i = 0; i < preps.size(); ++i) {
            const SpriteNotes& n = notes[i];
            const Entity e = preps[i].e;
            const Sprite& s = *preps[i].s;
            if (f.warnedSpriteMesh && !*f.warnedSpriteMesh) {
                if (!n.meshColorsProblem.empty()) {
                    *f.warnedSpriteMesh = true;
                    FA_WARN("render", "on '{}': {}. The colours are ignored.", world.info(e).name, n.meshColorsProblem);
                } else if (n.meshTooBig) {
                    *f.warnedSpriteMesh = true;
                    FA_WARN("render",
                            "Sprite meshColumns {} x meshRows {} on '{}' is more than {} cells (at most {} columns, {} "
                            "rows): it is "
                            "drawn as a plain quad. Use fewer cells; 16 x 1 bends a page, 8 x 8 a flag.",
                            s.meshColumns, s.meshRows, world.info(e).name, kMaxSpriteMeshCells, kMaxSpriteMeshSide,
                            kMaxSpriteMeshSide);
                }
            }
            if (!n.skinProblem.empty()) {
                SpriteSkin* skin = world.get<SpriteSkin>(e);
                if (skin && !skin->warned) {
                    skin->warned = true;
                    FA_WARN("render", "{} (reported once)", n.skinProblem);
                }
            }
        }
        // What the first camera built is kept for the others: where its items are in the list that is this camera's.
        auto keep = [&](std::size_t i, std::size_t firstInWorld) {
            if (single_ || !preps[i].share) return;
            Slot& sl = sprites_[preps[i].slotIndex];
            sl.state = State::Share;
            sl.donor = &f.world;
            sl.first = std::uint32_t(firstInWorld);
            sl.count = ranges[i].count;
            sl.pos = notes[i].pos;
            sl.ySort = true;
            sl.counted = true;
        };
        if (!merge) {
            for (std::size_t i = 0; i < preps.size(); ++i) keep(i, ranges[i].first);
        } else {
            for (const Step& st : steps) {
                if (st.prep < 0) {
                    const Slot& sl = sprites_[st.slot];
                    const float key = sort_key(sl, f);
                    f.world.append_items(*sl.donor, sl.first, sl.count, &key);
                } else if (!preps[std::size_t(st.prep)].screen) {
                    const Range& r = ranges[std::size_t(st.prep)];
                    keep(std::size_t(st.prep), f.world.append_items(scratchWorld, r.first, r.count));
                }
            }
            f.screen.append(scratchScreen);
        }
        work_.spritesBuilt += int(preps.size());
    } else {
        // Every Sprite of this camera is a copy.
        for (const Step& st : steps) {
            const Slot& sl = sprites_[st.slot];
            const float key = sort_key(sl, f);
            f.world.append_items(*sl.donor, sl.first, sl.count, &key);
        }
    }
    work_.spritesCopied += int(copies);
    f.stats->sprites += int(steps.size());
}

namespace {

// Stacks are built from jobs from this many on, kStackGrain per chunk: one is a handful of quads (up to 256), a few microseconds.
constexpr std::size_t kParallelStacks = 32;
constexpr std::size_t kStackGrain = 8;

// What the gather found out for one SpriteStack that this camera builds (on the thread that gathers: it may load the sheets), so the
// jobs only emit quads.
struct StackPrep {
    Entity e;
    const SpriteStack* s = nullptr;
    TextureAsset* tex = nullptr;
    TextureAsset* normal = nullptr;  // the normal sheet of a lit stack (null = flat)
    QuadFx fx;
    Color color;
    SpriteStackLayout lay;
    std::uint32_t slotIndex = 0;
    bool share = false;  // the same for every camera: the first camera's items are kept for the others
};

// M107: draws the SpriteStack of `p` into `list` as ONE item of `lay.slices` quads, the bottom slice first. Slice k is the
// k-th cell of the sheet, drawn with the entity's matrix lifted by k * spacing along the world's +Y (the screen's up axis before the
// entity's rotation: the lift is a translation applied after the matrix, so a turning stack turns its slices and keeps the lift
// upright). Every slice has the sort key of the BASE (the entity's position), so the stack sorts as one and batches with its
// neighbours of the same sheet. A linear sampler (pixelArt false) reads half a texel inside each cell, so the filter does not mix in the
// cell next to it. Writes the base position to `pos`. Runs in a job: it reads the world and `f` and writes `list` only.
void emit_stack(const World& world, const Frame& f, const StackPrep& p, QuadList& list, Vec3& pos) {
    const SpriteStack& s = *p.s;
    const SpriteStackLayout& lay = p.lay;
    TextureAsset* tex = p.tex;
    const Mat4 m = draw_matrix(world, p.e, false);
    pos = m.translation();
    list.begin_item(s.layer, secondary_key(f, m, true), tex, s.pixelArt ? SamplerKind::Nearest : SamplerKind::Linear,
                    BlendMode::Alpha, Rect{});
    list.set_motion_source(
        p.e.bits(), m);  // the base's motion for every slice (docs/rendering/RENDERING_PASSES.md, "Sprite stacks")
    if (s.lit) list.set_lit(p.normal);
    list.set_fx(p.fx);
    if (const auto flash = inherited_flash(world, f, p.e)) list.set_flash(pack_color(*flash));
    const float x0 = -s.pivot.x * lay.size.x, x1 = x0 + lay.size.x, y0 = -s.pivot.y * lay.size.y, y1 = y0 + lay.size.y;
    const std::uint32_t packed = pack_color(p.color);
    for (int k = 0; k < lay.slices; ++k) {
        const Mat4 mm = Mat4::translate(Vec3{0.0f, float(k) * lay.spacing, 0.0f}) * m;
        QuadEmitter em{list, mm, false, packed, kModeTextured, 0};
        if (s.lit) set_light_frame(em, mm, {s.flipX ? -1.0f : 1.0f, 0.0f}, {0.0f, s.flipY ? -1.0f : 1.0f});
        float u0 = 0, u1 = 1, v0 = 0, v1 = 1;
        if (!s.texture.empty()) {
            const Rect c = lay.cell(k);
            const float insetX = !s.pixelArt && c.w >= 2.0f ? 0.5f : 0.0f,
                        insetY = !s.pixelArt && c.h >= 2.0f ? 0.5f : 0.0f;
            const Vec2 lo = tex->uv(c.x + insetX, c.y + insetY),
                       hi = tex->uv(c.x + c.w - insetX, c.y + c.h - insetY);  // inside the atlas when packed
            u0 = lo.x;
            u1 = hi.x;
            v0 = lo.y;
            v1 = hi.y;
        }
        if (s.flipX) std::swap(u0, u1);
        if (s.flipY) std::swap(v0, v1);
        em.rect(x0, y0, x1, y1, u0, v0, u1, v1);
    }
    list.end_item();
}

}  // namespace

void Scene2D::gather_stacks(World& world, Frame& f) {
    if (!f.wantWorld || !world.any<SpriteStack>()) return;
    Assets& assets = *f.assets;
    using State = Slot::State;
    const Json noParams = Json::object();
    // One step per stack this camera draws, in the order of the stacks: copied from a donor (prep < 0) or built (preps[prep]).
    struct Step {
        std::uint32_t slot;
        int prep;
    };
    std::vector<StackPrep> preps;
    std::vector<Step> steps;
    std::size_t copies = 0;
    int slicesDrawn = 0;
    world.each<SpriteStack>([&](Entity e, SpriteStack& s) {
        Slot& sl = slot_of(stacks_, world, e);
        if (sl.state == State::Skip) return;
        if (sl.state == State::Todo && (!entity_active(world, f, e) || s.color.a <= 0.0f)) {
            sl.state = State::Skip;
            return;
        }
        if (!f.mask.draws(world, e)) return;  // Camera.showTags / hideTags
        if (sl.state == State::Share && sl.donor != &f.world) {
            steps.push_back({e.index, -1});
            ++copies;
            slicesDrawn += sl.slices;
            return;
        }
        StackPrep p;
        p.color = s.color * inherited_tint(world, f, e, true);
        if (p.color.a <= 0.0f) {
            sl.state = State::Skip;  // the Tint of the ancestors hides it from every camera
            return;
        }
        p.e = e;
        p.s = &s;
        p.tex = assets.streamed_texture(s.texture);  // may load it: here, on the thread that gathers
        if (s.lit && !s.normalMap.empty()) p.normal = assets.streamed_texture(s.normalMap);
        p.fx = item_fx(f, assets, Color{0, 0, 0, 1}, 0.0f, std::string(), s.lit, s.lightLayers);
        p.lay = sprite_stack_layout(s, p.tex->width, p.tex->height);
        p.slotIndex = e.index;
        if (sl.state == State::Todo) {
            if (camera_independent(world, e, false, s.texture, s.lit ? s.normalMap : std::string(), noParams))
                p.share = true;
            else
                sl.state = State::Direct;
        }
        slicesDrawn += p.lay.slices;
        steps.push_back({e.index, int(preps.size())});
        preps.push_back(p);
    });
    if (steps.empty()) return;

    // The stacks to build go into this camera's list (as jobs from kParallelStacks on, joined in chunk order). When some stacks are copied
    // from a donor the two kinds must interleave in the order of the stacks, so the built ones go into a scratch list first and are merged.
    const bool merge = copies > 0;
    QuadList scratch;
    QuadList& out = merge ? scratch : f.world;
    struct Range {
        std::uint32_t first = 0, count = 0;  // items of the stack, in the list its quads were made into
    };
    std::vector<Range> ranges(preps.size());
    std::vector<Vec3> poses(preps.size());
    auto build = [&](std::size_t i, QuadList& list) {
        ranges[i].first = std::uint32_t(list.items.size());
        emit_stack(world, f, preps[i], list, poses[i]);
        ranges[i].count = std::uint32_t(list.items.size()) - ranges[i].first;
    };
    const rjobs::Split split = rjobs::split(preps.size(), kStackGrain, kParallelStacks);
    if (split.chunks <= 1) {
        for (std::size_t i = 0; i < preps.size(); ++i) build(i, out);
    } else {
        std::vector<QuadList> parts(split.chunks);
        std::vector<std::pair<std::size_t, std::size_t>> chunkRange(split.chunks);
        rjobs::run("render.gather_stacks", split, [&](const jobs::Chunk& c) {
            chunkRange[c.index] = {c.begin, c.end};
            for (std::size_t i = c.begin; i < c.end; ++i) build(i, parts[c.index]);
        });
        for (std::size_t k = 0; k < split.chunks; ++k) {
            const std::uint32_t base = std::uint32_t(out.items.size());
            for (std::size_t i = chunkRange[k].first; i < chunkRange[k].second; ++i) ranges[i].first += base;
            out.append(parts[k]);
        }
    }
    // What the first camera built is kept for the others: where its items are in the list that is this camera's.
    auto keep = [&](std::size_t i, std::size_t firstInWorld) {
        if (single_ || !preps[i].share) return;
        Slot& sl = stacks_[preps[i].slotIndex];
        sl.state = State::Share;
        sl.donor = &f.world;
        sl.first = std::uint32_t(firstInWorld);
        sl.count = ranges[i].count;
        sl.pos = poses[i];
        sl.ySort = true;
        sl.counted = true;
        sl.slices = preps[i].lay.slices;
    };
    if (!merge) {
        for (std::size_t i = 0; i < preps.size(); ++i) keep(i, ranges[i].first);
    } else {
        for (const Step& st : steps) {
            if (st.prep < 0) {
                const Slot& sl = stacks_[st.slot];
                const float key = sort_key(sl, f);
                f.world.append_items(*sl.donor, sl.first, sl.count, &key);
            } else {
                const Range& r = ranges[std::size_t(st.prep)];
                keep(std::size_t(st.prep), f.world.append_items(scratch, r.first, r.count));
            }
        }
    }
    work_.stacksBuilt += int(preps.size());
    work_.stacksCopied += int(copies);
    f.stats->sprites += int(steps.size());
    f.stats->stacks += int(steps.size());
    f.stats->stackSlices += slicesDrawn;
}

void Scene2D::gather_shapes(World& world, Frame& f) {
    using State = Slot::State;
    world.each<Shape2D>([&](Entity e, Shape2D& s) {
        Slot& sl = slot_of(shapes_, world, e);
        if (sl.state == State::Skip) return;
        const bool screen = s.space == RenderSpace::Screen;
        if (screen ? !f.wantScreen || other_surface(world, e, f) : !f.wantWorld) return;
        if (!screen && !f.mask.draws(world, e)) return;  // Camera.showTags / hideTags
        QuadList& list = screen ? f.screen : f.world;
        if (sl.state == State::Share && sl.donor != &list) {
            const float key = sort_key(sl, f);
            list.append_items(*sl.donor, sl.first, sl.count, &key);
            if (sl.counted) ++f.stats->shapes;
            ++work_.shapesCopied;
            return;
        }
        const std::size_t first = list.items.size();
        Vec3 pos{};
        const bool counted = emit_shape(world, f, e, s, list, &pos);
        ++work_.shapesBuilt;
        if (screen) return;  // a screen-space Shape2D is built by the one frame that draws the screen
        if (!counted) {
            sl.state = State::Skip;  // whatever stopped it drawing (inactive, transparent) holds for every camera
        } else if (camera_independent(world, e, false, std::string(), std::string(), s.materialParams)) {
            sl.state = State::Share;
            sl.donor = &list;
            sl.first = std::uint32_t(first);
            sl.count = std::uint32_t(list.items.size() - first);
            sl.pos = pos;
            sl.ySort = false;
            sl.counted = true;
        } else {
            sl.state = State::Direct;
        }
    });
}

void Scene2D::gather(World& world, Frame& f) {
    const Color& st = world.settings().tint2D;
    f.sceneTint2d = (st.r == 1.0f && st.g == 1.0f && st.b == 1.0f && st.a == 1.0f) ? Color{1, 1, 1, 1} : st;
    f.anyTint = world.any<Tint>() || world.any_ui_motion_pose() || f.sceneTint2d.r != 1.0f || f.sceneTint2d.g != 1.0f ||
                f.sceneTint2d.b != 1.0f || f.sceneTint2d.a != 1.0f;
    f.anyFlash = world.feel().any_flash();
    f.reduceMotion = world.feel().reduce_motion();
    if (f.wantWorld) {
        // The layers are drawn shifted for THIS camera; the caller puts the first camera's offset back after its gathers (the rule
        // of a run with no renderer, see Renderer::update).
        update_parallax(world, f.cam.parallaxFrom ? *f.cam.parallaxFrom : f.cam.position.xy());
        gather_lights(world, f);
    }

    // A SpriteSkin that has not recorded its bind pose yet does it now, at the pose the bones have (the engine already did it at
    // the start of the step; this covers a scene drawn without stepping, e.g. a screenshot of a freshly loaded scene).
    if (!begun_ && world.any<SpriteSkin>()) bind_pending_skins(world);
    begun_ = true;

    gather_sprites(world, f);
    gather_stacks(world, f);
    gather_shapes(world, f);
    gather_tilemaps_and_text(world, f);
    gather_water_fx(world, f);
}

void gather_2d(World& world, Frame& f) {
    Scene2D scene;
    scene.set_single_destination(true);
    scene.gather(world, f);
}

// ---------------------------------------------------------------------------
// Debug draw
// ---------------------------------------------------------------------------
void gather_debug(DebugDrawData& dd, Frame& f) {
    if (dd.empty()) return;
    Assets& assets = *f.assets;
    const bool persp = f.cam.perspective;
    const float px = persp ? 1.0f : 1.0f / std::max(f.cam.pixelsPerUnit, 1e-4f);  // one screen pixel in world units
    QuadList& wl = f.debugWorld;

    auto gl_line = [&](Vec3 a, Vec3 b, const Color& c) {
        std::uint32_t col = pack_color(c);
        f.debugLines.push_back({a.x, a.y, a.z, 0, 0, col, kModeTextured, 0});
        f.debugLines.push_back({b.x, b.y, b.z, 0, 0, col, kModeTextured, 0});
    };
    auto quad_line = [&](Vec3 a, Vec3 b, const Color& c, float thick) {
        wl.begin_item(0, 0, assets.white(), SamplerKind::Nearest);
        QuadEmitter em{wl, Mat4::identity(), false, pack_color(c), kModeTextured, 0};
        float t = std::max(thick * px, px);
        Vec2 d = (b - a).xy();
        float len = length(d);
        if (len > 1e-6f) {
            Vec2 n = perp(d / len) * (t * 0.5f);
            auto v = [&](Vec2 p, float z) { return Vertex2D{p.x, p.y, z, 0, 0, em.color, kModeTextured, 0}; };
            wl.quad(v(a.xy() + n, a.z), v(a.xy() - n, a.z), v(b.xy() - n, b.z), v(b.xy() + n, b.z));
        }
        wl.end_item();
    };
    auto line = [&](Vec3 a, Vec3 b, const Color& c, float thick) {
        if (persp)
            gl_line(a, b, c);
        else
            quad_line(a, b, c, thick);
    };

    // The world-space drawings go into every camera's frame, the screen-space text only into the frame of the screen.
    if (f.wantWorld) {
        for (const auto& l : dd.lines) line(l.a, l.b, l.c, l.thickness);
        for (const auto& r : dd.rects) {
            if (r.filled) {
                wl.begin_item(0, 0, assets.white(), SamplerKind::Nearest);
                QuadEmitter em{wl, Mat4::identity(), false, pack_color(r.c), kModeTextured, 0};
                em.rect(r.r.x, r.r.y, r.r.x + r.r.w, r.r.y + r.r.h, 0, 0, 1, 1);
                wl.end_item();
            } else {
                Vec3 a{r.r.x, r.r.y, 0}, b{r.r.x + r.r.w, r.r.y, 0}, c{r.r.x + r.r.w, r.r.y + r.r.h, 0},
                    d{r.r.x, r.r.y + r.r.h, 0};
                line(a, b, r.c, 1);
                line(b, c, r.c, 1);
                line(c, d, r.c, 1);
                line(d, a, r.c, 1);
            }
        }
        for (const auto& c : dd.circles) {
            if (c.filled && !persp) {
                wl.begin_item(0, 0, assets.white(), SamplerKind::Nearest);
                QuadEmitter em{wl, Mat4::identity(), false, pack_color(c.c), kModeCircle, 0};
                em.rect(c.center.x - c.radius, c.center.y - c.radius, c.center.x + c.radius, c.center.y + c.radius, -1,
                        -1, 1, 1);
                wl.end_item();
            } else {
                const int seg = 48;
                for (int i = 0; i < seg; ++i) {
                    float a0 = float(i) / seg * kTau, a1 = float(i + 1) / seg * kTau;
                    line({c.center.x + std::cos(a0) * c.radius, c.center.y + std::sin(a0) * c.radius, 0},
                         {c.center.x + std::cos(a1) * c.radius, c.center.y + std::sin(a1) * c.radius, 0}, c.c, 1);
                }
            }
        }
    }
    // Text (screen space, top-left origin).
    if (f.wantScreen) {
        for (const auto& t : dd.texts) {
            Text tx;
            tx.text = t.text;
            tx.fontSize = t.size;
            tx.color = t.c;
            tx.pivot = {0, 1};
            TextLayout lay =
                f.fonts->layout(tx, t.size, f.screenScale);  // a developer overlay: the text scale does not apply
            f.debugScreen.begin_item(0, 0, f.fonts->atlas(), SamplerKind::Linear);
            QuadEmitter em{f.debugScreen, Mat4::translate({std::round(t.pos.x), std::round(t.pos.y), 0}),
                           true,          pack_color(t.c),
                           kModeGlyph,    0};
            for (const auto& q : lay.quads) em.rect(q.x0, q.y0, q.x1, q.y1, q.u0, q.v0, q.u1, q.v1);
            f.debugScreen.end_item();
            f.stats->textGlyphs += int(lay.quads.size());
        }
    }
}

}  // namespace fa::render
