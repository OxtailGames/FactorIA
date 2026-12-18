#include "baked_animation.h"

#include <algorithm>
#include <cmath>
#include <map>
#include <unordered_map>

#include "color_space.h"
#include "fa/scene/crowd_render.h"
#include "mesh_batch.h"

namespace fa::render {

namespace {

// Rebuilds the palettes of one frame of a baked clip as the Animator that is drawn: palette (skin 0) and, with more than one skin, skinPalettes.
std::unique_ptr<Animator> make_proxy(const BakedClip& clip, int frame) {
    auto a = std::make_unique<Animator>();
    const float* t = clip.frame_data(frame);
    std::vector<std::vector<Mat4>> skins;
    for (int texels : clip.skinTexels) {
        std::vector<Mat4> pal(std::size_t(texels / 3));
        for (Mat4& m : pal) {
            for (int r = 0; r < 3; ++r)
                for (int c = 0; c < 4; ++c) m.at(c, r) = *t++;
        }
        skins.push_back(std::move(pal));
    }
    if (skins.empty()) skins.emplace_back();
    a->palette = skins[0];
    if (skins.size() > 1) a->skinPalettes = std::move(skins);
    return a;
}

}  // namespace

Color crowd_agent_tint(const Color& proto, std::uint32_t tint, bool linear) {
    const Color c = to_scene(Color::hex(tint & 0xFFFFFFu), linear);
    return Color{proto.r * c.r, proto.g * c.g, proto.b * c.b, 1.0f};
}

Mat4 crowd_agent_matrix(const Vec3& position, float yaw, float scale) {
    const bool finite = std::isfinite(position.x) && std::isfinite(position.y) && std::isfinite(position.z);
    const float yawDeg = std::isfinite(yaw) ? yaw * (180.0f / 3.14159265358979f) : 0.0f;
    return Mat4::translate(finite ? position : Vec3{0, 0, 0}) * Mat4::rotate_y_deg(yawDeg) *
           Mat4::scale(Vec3{scale, scale, scale});
}

float crowd_proto_scale(const Mat4& model) {
    const float s = length(Vec3{model.at(0, 0), model.at(0, 1), model.at(0, 2)});
    return std::isfinite(s) && s > 1e-6f ? s : 1.0f;
}

const Animator* BakedFrames::proxy(const std::shared_ptr<const BakedClip>& clip, int frame, std::uint64_t serial) {
    const int f = std::clamp(frame, 0, std::max(clip->frames - 1, 0));
    auto [it, fresh] = entries_.try_emplace(Key{clip.get(), clip->generation, f});
    Entry& e = it->second;
    if (fresh) {
        e.clip = clip;
        e.animator = make_proxy(*clip, f);
    }
    e.used = serial;
    return e.animator.get();
}

void BakedFrames::end_frame(std::uint64_t serial) {
    for (auto it = entries_.begin(); it != entries_.end();) {
        if (it->second.used + kBakedKeepFrames < serial)
            it = entries_.erase(it);
        else
            ++it;
    }
}

std::uint64_t BakedFrames::texels() const {
    std::uint64_t total = 0;
    for (const auto& [key, e] : entries_) total += std::uint64_t(e.clip->paletteTexels);
    return total;
}

BakedCounts append_baked_instances(std::vector<MeshItem>& items, const BakedView& view, BakedFrames& frames,
                                   const CrowdInstance* records, std::size_t count, const BakedResolver& resolve) {
    BakedCounts counts;
    if (!records || count == 0) return counts;
    // Group by (crowd, clip), in the order of the first record of each group; the records of a group keep their order.
    struct Group {
        const BakedModel* model = nullptr;
        std::shared_ptr<const BakedClip> clip;
        std::vector<std::uint32_t> at;
    };
    std::vector<Group> groups;
    std::map<std::pair<std::uint64_t, std::size_t>, std::size_t> groupOf;  // (crowd bits, clip index) -> groups
    std::unordered_map<std::uint64_t, const BakedModel*> models;
    for (std::size_t i = 0; i < count; ++i) {
        const CrowdInstance& r = records[i];
        if (r.tier >= std::uint8_t(CrowdTier::Culled)) continue;
        if (!std::isfinite(r.position.x) || !std::isfinite(r.position.y) || !std::isfinite(r.position.z)) {
            ++counts.skipped;
            continue;
        }
        const std::uint64_t crowdKey = std::uint64_t(r.crowd.bits());
        auto m = models.find(crowdKey);
        if (m == models.end()) m = models.emplace(crowdKey, resolve ? resolve(r.crowd) : nullptr).first;
        const BakedModel* model = m->second;
        if (!model || model->clips.empty() || !model->proto.mesh) {
            ++counts.skipped;
            continue;
        }
        const std::size_t clipIndex = std::min<std::size_t>(r.clipIndex, model->clips.size() - 1);
        if (!model->clips[clipIndex]) {
            ++counts.skipped;
            continue;
        }
        const auto key = std::make_pair(crowdKey, clipIndex);
        auto g = groupOf.find(key);
        if (g == groupOf.end()) {
            g = groupOf.emplace(key, groups.size()).first;
            groups.push_back(Group{model, model->clips[clipIndex], {}});
        }
        groups[g->second].at.push_back(std::uint32_t(i));
    }
    std::size_t total = 0;
    for (const Group& g : groups) total += g.at.size();
    items.reserve(items.size() + total);
    std::unordered_map<const Animator*, bool> distinct;
    for (const Group& g : groups) {
        const BakedClip& clip = *g.clip;
        // One proxy per frame, asked of the store once per group.
        std::vector<const Animator*> byFrame(std::size_t(std::max(clip.frames, 1)), nullptr);
        auto frame_proxy = [&](int f) {
            const Animator*& p = byFrame[std::size_t(std::clamp(f, 0, clip.frames - 1))];
            if (!p) p = frames.proxy(g.clip, f, view.serial);
            return p;
        };
        for (std::uint32_t at : g.at) {
            const CrowdInstance& r = records[at];
            const float phase = std::isfinite(r.clipTime) ? r.clipTime : 0.0f;
            const int f = clip.frame_at_phase(phase);
            const int before = f > 0 ? f - 1 : (clip.loop ? clip.frames - 1 : 0);
            MeshItem item = g.model->proto;
            // The scale of the Crowd entity (its world matrix is the proto's model): one number, as a crowd's agents are uniform.
            const float scale = crowd_proto_scale(item.model);
            item.model = crowd_agent_matrix(r.position, r.yaw, scale);
            if (r.hasPrev) {
                item.prevModel = crowd_agent_matrix(r.prevPosition, r.prevYaw, scale);
                item.hasPrevModel = true;
            }
            item.tint = crowd_agent_tint(g.model->proto.tint, r.tint, view.linear);
            item.entity =
                kNullEntity;  // not an entity: no history of its own (fill_prev_models), the palettes of the frame before are prevAnim
            item.baked = true;
            item.anim = frame_proxy(f);
            item.prevAnim = frame_proxy(before);
            item.skinLayout = skin_layout_key(item.anim);
            item.dist = length(r.position - view.camera);
            item.visible = box_in_frustum(view.viewProj, view.z01, item.bmin, item.bmax, item.model);
            distinct.emplace(item.anim, true);
            items.push_back(std::move(item));
            ++counts.drawn;
        }
    }
    counts.frames = int(distinct.size());
    return counts;
}

}  // namespace fa::render
