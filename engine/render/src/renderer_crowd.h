// The Crowd component drawn (M115.2, docs/animation/ANIMATION_3D.md, "Many characters of one model"): per camera, the live agents of every Crowd
// (collect_crowd_instances) become MeshItems that need no entity, in the tier the crowd system wrote into CrowdRuntime::tier:
//   Full     the agent has a pose of its own: a live Animator proxy sampled from the clip at the agent's phase (kCrowdMaxFull nearest per camera;
//            the others, and those outside the view, are drawn as Baked),
//   Baked    a frame of the baked clip (baked_animation.h): the agents that stand in the same frame of a clip share one palette,
//   Impostor a card of the crowd's animated impostor atlas (renderer_impostor.h), the frame floor(phase * atlas.frames); a crowd with no usable
//            atlas draws its far agents as Baked.
// The MeshItem of the Crowd entity's own MeshRenderer is the model of the agents (its mesh, material and flags): it is taken out of the frame, so
// the entity itself draws nothing. The agents are never in the ray tracing scene (rt_scene.cpp leaves `baked` items and cards out).
//
// What it keeps between frames: per Crowd entity the skeleton, the clips of Crowd.clips (live and baked) and the atlas; the baked clips in one
// BakedClipCache whose total is at most QualityLimits::bakedAnimationTexels texels (the budget is shared by every baked clip); the live proxies of the last frames.
#pragma once

#include <array>
#include <cstdint>
#include <functional>
#include <map>
#include <memory>
#include <set>
#include <string>
#include <unordered_map>
#include <utility>
#include <vector>

#include "baked_animation.h"
#include "fa/core/json.h"
#include "fa/scene/anim_bake.h"
#include "fa/scene/anim3d.h"
#include "fa/scene/crowd_render.h"
#include "fa/scene/skeleton.h"
#include "mesh_batch.h"
#include "render_internal.h"
#include "renderer_impostor.h"

namespace fa {
class World;
}

namespace fa::render {

// The most agents of one camera that get a pose of their own (the nearest ones in the view): a deterministic work count, a pose is a sampled
// skeleton. The rest of the Full tier is drawn from baked frames.
inline constexpr int kCrowdMaxFull = 256;
// Frames a live proxy is kept after the last one that asked (the items that point at it live for one frame).
inline constexpr std::uint64_t kCrowdLiveKeepFrames = 3;

// What a gather handed to the frame, in agents.
struct CrowdCounts {
    int full = 0;       // agents with a live pose
    int baked = 0;      // agents drawn from a baked frame
    int impostors = 0;  // agents drawn as a card
    int dropped =
        0;  // agents left out: past QualityLimits::maxCrowdAgents, or a Crowd whose model or clips cannot be drawn
    int bakedFrames = 0;  // distinct baked palettes the baked agents point at
};

// A crowd the tests hand over by hand (RendererTestAccess::submit_baked): the entity whose MeshRenderer is the model, and its baked clips.
struct InjectedCrowd {
    Entity crowd;
    std::vector<std::shared_ptr<const BakedClip>> clips;
};

class CrowdRenderer {
public:
    CrowdRenderer() = default;
    CrowdRenderer(const CrowdRenderer&) = delete;
    CrowdRenderer& operator=(const CrowdRenderer&) = delete;

    struct View {
        World* world = nullptr;
        Assets* assets = nullptr;
        gpu::Device* device = nullptr;
        ImpostorRenderer* impostors = nullptr;
        ImpostorDraws* impostorDraws = nullptr;
        BakedFrames* frames = nullptr;
        Vec3 camera{}, right{1, 0, 0}, up{0, 1, 0};
        Mat4 viewProj;
        bool z01 = false;
        bool linear = false;
        float dt =
            0.0f;  // the seconds since the frame before (the previous pose of a live agent is sampled that long ago)
        std::uint64_t serial = 0;      // Renderer::Impl::frameSerial
        std::int64_t maxAgents = 0;    // QualityLimits::maxCrowdAgents: the nearest ones stay (0 or less = no limit)
        std::uint64_t bakeTexels = 0;  // QualityLimits::bakedAnimationTexels (0 = no limit)
        // True when this camera would draw the entity (its tag filter and scope): a Crowd entity it does not draw is quiet, one it draws whose
        // MeshRenderer gives no item warns once. Null = every entity (tests).
        std::function<bool(Entity)> cameraDraws;
        const std::vector<InjectedCrowd>* injected = nullptr;         // tests: crowds made by hand ...
        const std::vector<CrowdInstance>* injectedRecords = nullptr;  // ... and their agents
    };

    // Takes the items of the Crowd entities out of `meshes` and appends the agents' (with `meshBlended` in step).
    CrowdCounts gather(const View& view, std::vector<MeshItem>& meshes, std::vector<char>& meshBlended);
    // Frees the live proxies of frames that are gone.
    void end_frame(std::uint64_t serial);
    void clear();
    std::size_t live_proxies() const { return live_.size(); }
    // The Crowd entities whose model is kept, and the baked clips the cache holds (tests: a removed Crowd frees both).
    std::size_t models() const { return models_.size(); }
    std::size_t baked_clips() const { return clips_.size(); }

private:
    struct Model {
        // What it was resolved from (compared without building a string every frame): Crowd.model, Crowd.clips and the texel budget.
        std::string modelPath;
        Json clipsJson;
        std::uint64_t bakeTexels = 0;
        std::uint64_t assetsGeneration = 0;
        std::uint64_t limitsGeneration = 0;
        std::uint64_t id = 0;  // unique per resolution (a live proxy of an older one is never reused)
        std::uint64_t retryAt = 0;
        bool ok = false;
        std::shared_ptr<const SkeletonAsset> skeleton;
        std::vector<std::shared_ptr<const BakedClip>> baked;  // by CrowdInstance::clipIndex (idle, walk, run)
        std::array<std::shared_ptr<const AnimClip>, 3>
            live;  // the same clips for the Full tier (empty: Full agents are drawn baked)
    };
    struct LiveKey {
        std::uint64_t model;
        int slot;
        std::uint32_t timeBits;
        bool operator<(const LiveKey& o) const {
            if (model != o.model) return model < o.model;
            if (slot != o.slot) return slot < o.slot;
            return timeBits < o.timeBits;
        }
    };
    struct LiveEntry {
        std::unique_ptr<Animator> animator;
        std::uint64_t used = 0;
    };
    // One Crowd of one gather: its component, its model, the item of its entity's MeshRenderer and the cards of its far agents.
    struct Slot {
        Entity crowd;
        const Crowd* comp = nullptr;
        Model* model = nullptr;
        bool usable = false;
        bool hasProto = false;
        bool hidden =
            false;  // its entity has a MeshRenderer, but this camera does not draw it (tags, scope, a mesh still loading)
        MeshItem proto;
        float scale = 1.0f;
        BakedModel bm;
        int impostor = 0;  // 0 not asked yet, 1 the atlas is ready, 2 none
        ImpostorUse use;
        std::vector<CrowdInstance> cards;
    };
    struct FullAgent {
        float d2;
        std::uint32_t at;
    };

    Model& resolve(const View& view, Entity crowd, const Crowd& comp, const std::string& id);
    const Animator* live_proxy(const View& view, Model& model, int slot, float time);
    void warn_once(const std::string& key, const std::string& message);

    BakedClipCache clips_;
    std::unordered_map<std::uint64_t, Model> models_;  // by Crowd entity bits
    std::map<LiveKey, LiveEntry> live_;
    std::set<std::string> warned_;
    std::uint64_t nextModelId_ = 1;
    // Scratch of gather(), reused from camera to camera and frame to frame (clear() gives the memory back).
    std::vector<CrowdInstance> records_;
    std::vector<Slot>
        slots_;  // sorted by the Crowd entity's bits: one vector whose capacity stays from gather to gather
    std::vector<std::pair<float, std::uint32_t>> order_;
    std::vector<std::uint32_t> kept_;
    std::vector<CrowdInstance> next_, bakedRecs_;
    std::vector<FullAgent> full_;
    std::vector<MeshItem> agents_, cards_;
    std::vector<ImpostorInstance> instances_;
    std::vector<Slot*> withCards_;
};

}  // namespace fa::render
