// Baked skeletal animation (M115.2, docs/animation/ANIMATION_3D.md, "Many characters of one model"): a clip of a skinned model sampled once at a
// fixed rate into skinning palettes, so that thousands of agents that play the same clip cost one table lookup each instead of a pose each. The
// baker is pure and deterministic (no clock, no random: the same skeleton, clip and rate always give the same bytes) and GPU-free; the renderer
// (engine/render/src/baked_animation.h) turns frames into instances.
#pragma once

#include <cstdint>
#include <map>
#include <memory>
#include <mutex>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/types.h"
#include "fa/scene/skeleton.h"

namespace fa {

// Limits of one baked clip, so a hostile or careless request never allocates a surprise.
inline constexpr int kBakeMinFps = 1;
inline constexpr int kBakeMaxFps = 120;
// The rate a crowd bakes its clips at (the renderer's baked tier and crowd.budget count with it): 30 samples a second is a walk or a run without visible steps.
inline constexpr int kBakeDefaultFps = 30;
inline constexpr int kBakeMaxFrames = 4096;
// Joints of one skin that are baked (kSkinMaxJoints, fa/scene/skeleton.h: a skin with more is drawn in bind pose).
inline constexpr int kBakeMaxJoints = kSkinMaxJoints;

// The layout of a palette in the skinning image of the renderer (render_internal.h): 3 RGBA32F texels per joint, the three rows of the 3x4 matrix
// (component c of texel r = m.at(c, r)); a skin has at least one joint (an empty one is the identity) and at most kBakeMaxJoints.
inline int bake_skin_texels(std::size_t joints) {
    return 3 * int(joints < 1 ? 1 : (joints > std::size_t(kBakeMaxJoints) ? std::size_t(kBakeMaxJoints) : joints));
}

// One clip of one model, baked. Frame f occupies texels [f * paletteTexels, (f + 1) * paletteTexels) of `texels` (4 floats each); within a frame
// the skins follow one another (skin 0 first, `skinTexels` gives each one's texel count), as an Animator's palettes do.
struct BakedClip {
    std::string model;  // the skeleton's path
    std::string clip;   // the clip's name
    int fps = 30;       // the rate it was asked for
    float duration = 0.0f;
    bool loop =
        true;  // frame times are duration * f / frames (the clip comes back to frame 0); else duration * f / (frames - 1)
    int frames = 1;
    int paletteTexels = 0;  // texels of one frame (the sum of skinTexels)
    std::vector<int> skinTexels;
    std::vector<float> texels;  // frames * paletteTexels * 4 floats
    std::uint64_t generation =
        0;  // BakedClipCache::generation() when it was made (a re-bake of the same key has a new one)

    // The clip time of frame `f` (clamped to a valid frame).
    float frame_time(int f) const;
    // The frame at `phase`, 0..1 of the clip (a looping clip wraps, a non-looping one clamps): what an agent of a crowd plays.
    int frame_at_phase(float phase) const;
    // The texels of frame `f` (clamped to a valid frame): paletteTexels * 4 floats.
    const float* frame_data(int f) const;
    std::size_t bytes() const { return texels.size() * sizeof(float); }
};

// The frames a clip of `duration` seconds takes at `fps` (at least 1; a looping clip does not repeat its first pose at the end), or 0 when that is
// more than kBakeMaxFrames.
int bake_frame_count(float duration, int fps, bool loop);
// The texels of a bake of `skeleton` with `frames` frames, 64-bit and saturating: what the budget is checked with before anything is allocated.
std::uint64_t bake_texel_count(const SkeletonAsset& skeleton, int frames);

// Bakes `clip` of `skeleton` at `fps`. Errors (with the fix): fps outside kBakeMinFps..kBakeMaxFps, a clip with more than kBakeMaxFrames frames, a
// bake of more than `maxTexels` texels (checked before allocating; 0 = no limit), a skeleton with no node.
Result<std::shared_ptr<const BakedClip>> bake_clip(const SkeletonAsset& skeleton, const AnimClip& clip, int fps,
                                                   bool loop, std::uint64_t maxTexels = 0);
// The same for the clip called `clipName` of `skeleton` (an unknown name lists the skeleton's clips, with a "did you mean").
Result<std::shared_ptr<const BakedClip>> bake_named_clip(const SkeletonAsset& skeleton, std::string_view clipName,
                                                         int fps, bool loop, std::uint64_t maxTexels = 0);

// Baked clips by (model, clip, fps, loop), made once and shared; a model read again (another SkeletonAsset object under the same path) gets its clips baked again. `generation()` rises every time an entry is added or dropped, so a user that keeps
// something derived from a clip (the renderer's frames) knows when to look again. Thread safe.
class BakedClipCache {
public:
    // The baked clip, from the cache or made now. `budgetTexels` is the most texels the cache may hold in all (0 = no limit): a clip that would pass
    // it is an error that names the number and the fix (the cache keeps what it has).
    Result<std::shared_ptr<const BakedClip>> get(const std::shared_ptr<const SkeletonAsset>& skeleton,
                                                 std::string_view clipName, int fps, bool loop,
                                                 std::uint64_t budgetTexels = 0);
    // Drops every entry nobody else holds (a clip a renderer still draws stays alive in its hands); true when anything went.
    bool drop_unused();
    void clear();
    std::uint64_t generation() const;
    std::uint64_t texels() const;  // held now
    std::size_t size() const;

private:
    mutable std::mutex mutex_;
    // One clip and the skeleton object it was baked from (weak: the cache does not keep a model alive; a skeleton that was read again is another
    // object, so its clips are baked again).
    struct Entry {
        std::shared_ptr<const BakedClip> clip;
        std::weak_ptr<const SkeletonAsset> skeleton;
    };
    std::map<std::string, Entry> entries_;  // key "model\nclip\nfps\nloop": a sorted map, so no hash order shows
    std::uint64_t generation_ = 0;
    std::uint64_t texels_ = 0;
};

}  // namespace fa
