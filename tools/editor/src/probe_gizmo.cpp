// The viewport gizmo of LightProbeGroup and ProbeVolume (View button > Show light probes, the Lightmap section's "Show probes", and showGizmo on each
// component). A baked ProbeVolume draws its bricks as wire boxes coloured by level (green, yellow, orange, red, finest first, as the
// probeVolumes debug view), 512 at most in all. A group draws one small sphere per probe, coloured by the light it baked (the SH's irradiance for an upward normal), a grey one before the first
// bake or when the group was edited after it, and a red cross for a probe that lies inside geometry (the renderer ignores it). At most 2048
// probes are drawn in all (a stride over every group), none behind the camera. Nothing here reads a file on the UI thread except
// Renderer::light_probes, which loads the probe file the renderer itself needs, once. refresh_probe_cache also tells the Lightmap section
// which groups changed since the bake.
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>

#include "editor_internal.h"
#include "fa/scene/lightmap_bake.h"
#include "fa/scene/light_probes.h"
#include "fa/scene/probe_volume.h"

namespace fa::editor {

namespace {

constexpr std::size_t kMaxDrawnProbes =
    2048;  // all groups together: a big scene is drawn with a stride (a hint, not a plot)
constexpr std::size_t kMaxDrawnBricks = 512;  // all volumes together, the same way

// The bricks of the baked volumes whose entity shows its gizmo, as wire boxes.
void draw_volume_bricks(SceneOverlay& dl, World& w, const ProbeSet& baked, Vec3 eye, Vec3 forward,
                        const std::function<Vec2(Vec3)>& project_world) {
    std::vector<const ProbeVolumeData*> shown;
    std::size_t total = 0;
    for (const ProbeVolumeData& v : baked.volumes) {
        const Entity e = w.find_by_id(v.id);
        if (e.is_null() || !w.active_in_hierarchy(e)) continue;
        const auto* c = w.get<ProbeVolumeComponent>(e);
        if (!c || !c->showGizmo) continue;
        shown.push_back(&v);
        total += v.bricks.size();
    }
    const std::size_t stride = std::max<std::size_t>(1, (total + kMaxDrawnBricks - 1) / kMaxDrawnBricks);
    const Color byLevel[4] = {Color::rgba8(40, 205, 70, 170), Color::rgba8(230, 205, 40, 170),
                              Color::rgba8(240, 140, 40, 170), Color::rgba8(230, 50, 45, 170)};
    for (const ProbeVolumeData* v : shown) {
        for (std::size_t i = 0; i < v->bricks.size(); i += stride) {
            const ProbeBrick& b = v->bricks[i];
            const float side = float(kProbeBrickCells) * v->spacing(int(b.level));
            const Vec3 lo{(float(b.at[0]) + kProbeLatticeShift) * v->minSpacing,
                          (float(b.at[1]) + kProbeLatticeShift) * v->minSpacing,
                          (float(b.at[2]) + kProbeLatticeShift) * v->minSpacing};
            std::array<Vec3, 8> corner;
            std::array<Vec2, 8> at;
            std::array<bool, 8> ahead{};
            for (int k = 0; k < 8; ++k) {
                corner[std::size_t(k)] = lo + Vec3{(k & 1) ? side : 0.0f, (k & 2) ? side : 0.0f, (k & 4) ? side : 0.0f};
                ahead[std::size_t(k)] = dot(corner[std::size_t(k)] - eye, forward) > 0.01f;
                if (ahead[std::size_t(k)]) at[std::size_t(k)] = project_world(corner[std::size_t(k)]);
            }
            for (int k = 0; k < 8; ++k)
                for (int bit = 1; bit <= 4; bit <<= 1) {
                    const int to = k | bit;
                    if (to == k || !ahead[std::size_t(k)] || !ahead[std::size_t(to)]) continue;
                    dl.line(at[std::size_t(k)], at[std::size_t(to)], byLevel[std::min(int(b.level), 3)], 1.0f);
                }
        }
    }
}

std::uint64_t group_key(const LightProbeGroup& g, Vec3 pos) {
    std::uint64_t h = 1469598103934665603ull;
    auto mix = [&](const void* p, std::size_t n) {
        const auto* b = static_cast<const unsigned char*>(p);
        for (std::size_t i = 0; i < n; ++i) h = (h ^ b[i]) * 1099511628211ull;
    };
    const float f[] = {g.size.x,   g.size.y,   g.size.z, g.spacing, g.offset.x,
                       g.offset.y, g.offset.z, pos.x,    pos.y,     pos.z};
    mix(f, sizeof f);
    const char grid = g.grid ? 1 : 0;
    mix(&grid, 1);
    const std::string pts = g.points.dump();
    mix(pts.data(), pts.size());
    return h;
}

Color probe_color(const ShL2& sh) {
    const Vec3 l = sh_irradiance(sh, Vec3{0, 1, 0});
    auto ch = [](float v) {  // a soft shoulder, then a gamma 2.2 for the screen
        v = std::max(v, 0.0f);
        v = v / (1.0f + v);
        return std::uint8_t(std::clamp(std::pow(v * 2.0f, 1.0f / 2.2f), 0.0f, 1.0f) * 255.0f + 0.5f);
    };
    return Color::rgba8(ch(l.x), ch(l.y), ch(l.z), 255);
}

}  // namespace

void Editor::refresh_probe_cache(Renderer& r) {
    const std::uint64_t frame = uiFrame_;
    if (frame == probeCacheFrame_) return;
    probeCacheFrame_ = frame;
    World& w = world();
    baked_probes_ = r.light_probes(w);
    const ProbeSet* baked = baked_probes_ && baked_probes_->baked() ? baked_probes_ : nullptr;
    probeStaleGroups_ = 0;
    probeGroupsBaked_ = 0;
    std::vector<std::string> seen;
    w.each<LightProbeGroup>([&](Entity e, LightProbeGroup& g) {
        if (!w.active_in_hierarchy(e)) return;
        const std::string id = w.id_of(e);
        const Vec3 pos = w.world_position(e);
        seen.push_back(id);
        ProbeGizmoCache& c = probeGizmo_[id];
        const std::uint64_t key = group_key(g, pos);
        if (c.key != key || !c.built) {
            c.key = key;
            c.built = true;
            c.set = ProbeSet{};
            c.error = add_probe_group(c.set, id, g, pos) ? std::string() : std::string("x");
        }
        c.showGizmo = g.showGizmo;
        c.stale = false;
        c.baked.clear();
        if (!c.error.empty() || c.set.size() == 0) return;
        // A group of this entity (its grid, its points) is as baked when the file holds one of the same id, kind and layout.
        bool anyStale = false;
        for (const ProbeGroup& sg : c.set.groups) {
            const ProbeGroup* bg = baked ? find_same_probe_group(*baked, c.set, sg) : nullptr;
            c.baked.push_back(bg);
            if (baked && !bg) anyStale = true;
        }
        c.stale = anyStale;
        if (anyStale)
            ++probeStaleGroups_;
        else if (baked)
            ++probeGroupsBaked_;
    });
    // Forget the groups that are gone, so the cache never grows with the scenes a session opens.
    for (auto it = probeGizmo_.begin(); it != probeGizmo_.end();) {
        if (std::find(seen.begin(), seen.end(), it->first) == seen.end())
            it = probeGizmo_.erase(it);
        else
            ++it;
    }
}

void Editor::draw_probe_gizmos(SceneOverlay& dl, Renderer& r, Vec3 eye, Vec3 forward,
                               const std::function<Vec2(Vec3)>& project_world) {
    if (!showProbes_) return;
    refresh_probe_cache(r);
    if (baked_probes_ && !baked_probes_->volumes.empty())
        draw_volume_bricks(dl, world(), *baked_probes_, eye, forward, project_world);
    const ProbeSet* baked = baked_probes_ && baked_probes_->baked() ? baked_probes_ : nullptr;
    // One budget for the whole scene: a stride over every drawn probe, so many groups do not each add their own 2048.
    std::size_t total = 0;
    for (const auto& [id, c] : probeGizmo_)
        if (c.showGizmo && c.error.empty()) total += c.set.size();
    const std::size_t stride = std::max<std::size_t>(1, (total + kMaxDrawnProbes - 1) / kMaxDrawnProbes);
    for (const auto& [id, c] : probeGizmo_) {
        if (!c.showGizmo || !c.error.empty() || c.set.size() == 0) continue;
        for (std::size_t gi = 0; gi < c.set.groups.size(); ++gi) {
            const ProbeGroup& sg = c.set.groups[gi];
            const ProbeGroup* bg = gi < c.baked.size() ? c.baked[gi] : nullptr;
            for (std::int32_t k = 0; k < sg.count; k += std::int32_t(stride)) {
                const std::size_t i = std::size_t(sg.first) + std::size_t(k);
                const Vec3 pos = c.set.positions[i];
                if (dot(pos - eye, forward) <= 0.01f) continue;  // behind the camera
                const Vec2 p = project_world(pos);
                const std::size_t bi = bg ? std::size_t(bg->first) + std::size_t(k) : 0;
                if (bg && baked && !baked->valid[bi]) {
                    dl.line(Vec2(p.x - 4, p.y - 4), Vec2(p.x + 4, p.y + 4), Color::rgba8(255, 70, 60, 255), 2.0f);
                    dl.line(Vec2(p.x - 4, p.y + 4), Vec2(p.x + 4, p.y - 4), Color::rgba8(255, 70, 60, 255), 2.0f);
                    continue;
                }
                const Color col = bg && baked ? probe_color(baked->sh[bi]) : Color::rgba8(150, 150, 150, 255);
                dl.circle_filled(p, 4.5f, col);
                dl.circle(p, 4.5f, Color::rgba8(0, 0, 0, 200));
            }
        }
    }
}

}  // namespace fa::editor
