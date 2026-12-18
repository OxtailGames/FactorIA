// The renderer's side of baked animation (M115.2, fa/scene/anim_bake.h, docs/animation/ANIMATION_3D.md, "Many characters of one model"): the agents
// of a crowd that play a frame of a baked clip are MeshItems that need no Animator of their own. Each (clip, frame) the frame draws has ONE proxy
// Animator that holds that frame's palettes; every item that shows the frame points at it, so upload_skin_palettes (which places an Animator's
// palettes once, whoever points at it) writes it once per camera job and the instances carry its base in their 4th row (m0.w), and the item's
// `prevAnim` is the proxy of the frame before, which the motion vectors read (m1.w). The agents of ten thousand characters that stand in thirty
// frames of a clip cost thirty palettes, not ten thousand.
//
// The proxies are kept from frame to frame (the baked frames survive while they are drawn) and freed after kBakedKeepFrames frames of not being
// drawn. The persistent part is on the CPU; the palette image of a camera job is still written whole each frame with the frames used.
#pragma once

#include <cstddef>
#include <cstdint>
#include <functional>
#include <map>
#include <memory>
#include <vector>

#include "fa/core/math.h"
#include "fa/scene/anim_bake.h"
#include "fa/scene/components.h"
#include "fa/scene/crowd_render.h"
#include "mesh_batch.h"

namespace fa::render {

// Frames a proxy lives without being drawn.
inline constexpr std::uint64_t kBakedKeepFrames = 8;

class BakedFrames {
public:
    // The proxy Animator of frame `frame` of `clip` (made now, or found), alive until kBakedKeepFrames frames after the last frame that asked.
    // `serial` = Renderer::Impl::frameSerial.
    const Animator* proxy(const std::shared_ptr<const BakedClip>& clip, int frame, std::uint64_t serial);
    // Frees the proxies nobody asked for in the last kBakedKeepFrames frames (and those of a clip that was baked again).
    void end_frame(std::uint64_t serial);
    void clear() { entries_.clear(); }
    std::size_t size() const { return entries_.size(); }
    // The texels the proxies hold (what a camera job's palette image would take if every one of them were drawn).
    std::uint64_t texels() const;

private:
    struct Key {
        const BakedClip* clip;
        std::uint64_t generation;
        int frame;
        bool operator<(const Key& o) const {
            if (clip != o.clip) return clip < o.clip;
            if (generation != o.generation) return generation < o.generation;
            return frame < o.frame;
        }
    };
    struct Entry {
        std::shared_ptr<const BakedClip> clip;  // keeps the key's address from being reused
        std::unique_ptr<Animator> animator;
        std::uint64_t used = 0;
    };
    std::map<Key, Entry> entries_;
};

// The model and clips of the agents of one Crowd entity (CrowdInstance::crowd), as the caller resolved them.
struct BakedModel {
    MeshItem
        proto;  // the item of the Crowd entity's MeshRenderer, as the gatherer made it: the mesh, material and flags the agents share
    std::vector<std::shared_ptr<const BakedClip>>
        clips;  // by CrowdInstance::clipIndex (an index past the list takes the last one)
};
// What append_instances answers.
struct BakedCounts {
    int drawn = 0;    // items appended
    int skipped = 0;  // records left out: no model, no clip, a position that is not finite
    int frames = 0;   // distinct (clip, frame) palettes the items point at
};
using BakedResolver = std::function<const BakedModel*(Entity crowd)>;

// What a camera sees: the frustum and the position the items are culled and sorted by.
struct BakedView {
    Vec3 camera{};
    Mat4 viewProj;
    bool z01 = false;
    bool linear =
        false;  // the scene is linear: the agents' tints (sRGB colours) are converted, as every other colour of the scene
    std::uint64_t serial = 0;
};

// The world matrix of an agent: at `position`, turned `yaw` radians about +Y (0 looks along +Z), scaled uniformly by `scale`. A position or yaw
// that is not finite counts as 0.
Mat4 crowd_agent_matrix(const Vec3& position, float yaw, float scale);
// The tint of an agent: its record's 0xRRGGBB (sRGB, converted to the scene's space when `linear`) times `proto`, the MeshRenderer.tint of the Crowd
// entity (already in the scene's space).
Color crowd_agent_tint(const Color& proto, std::uint32_t tint, bool linear);
// The uniform scale of a Crowd entity's world matrix (the length of its first column; 1 when that is not a positive finite number).
float crowd_proto_scale(const Mat4& model);

// Appends one MeshItem for each of the `count` records that is not Culled (CrowdTier) to `items`: a copy of the proto of its Crowd (`resolve`),
// placed at the position, turned by the yaw, with the tint, showing the baked frame its clipTime picks and the frame before it. The records are
// handled GROUPED by (crowd, clipIndex) in the order of their first appearance, so crowds of different models in one list each get their own
// items, in a fixed order whatever the order of the records. This is the draw P2c's crowd system calls for its baked tier (the records need no
// entities). A record with no model or no clip, or a position that is not finite, is skipped (counted in `skipped`).
BakedCounts append_baked_instances(std::vector<MeshItem>& items, const BakedView& view, BakedFrames& frames,
                                   const CrowdInstance* records, std::size_t count, const BakedResolver& resolve);

}  // namespace fa::render
