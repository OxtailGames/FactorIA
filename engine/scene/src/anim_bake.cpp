#include "fa/scene/anim_bake.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <limits>

#include "fa/core/strings.h"
#include "fa/scene/animation.h"

namespace fa {

namespace {

std::uint64_t saturating_mul(std::uint64_t a, std::uint64_t b) {
    if (a != 0 && b > std::numeric_limits<std::uint64_t>::max() / a) return std::numeric_limits<std::uint64_t>::max();
    return a * b;
}

int skins_of(const SkeletonAsset& sk) { return int(std::max<std::size_t>(1, sk.skins.size())); }

std::size_t joints_of(const SkeletonAsset& sk, int skin) {
    return std::size_t(skin) < sk.skins.size() ? sk.skins[std::size_t(skin)].joints.size() : 0;
}

void pack_joint(const Mat4& m, float* out) {
    for (int r = 0; r < 3; ++r)
        for (int c = 0; c < 4; ++c) *out++ = m.at(c, r);
}

}  // namespace

float BakedClip::frame_time(int f) const {
    f = std::clamp(f, 0, std::max(frames - 1, 0));
    if (frames <= 1 || !(duration > 0.0f)) return 0.0f;
    return duration * float(f) / float(loop ? frames : frames - 1);
}

int BakedClip::frame_at_phase(float phase) const {
    if (frames <= 1 || !std::isfinite(phase)) return 0;
    if (loop) {
        const float p = phase - std::floor(phase);
        return std::min(int(p * float(frames)), frames - 1);
    }
    const float p = std::clamp(phase, 0.0f, 1.0f);
    return std::min(int(p * float(frames - 1) + 0.5f), frames - 1);
}

const float* BakedClip::frame_data(int f) const {
    f = std::clamp(f, 0, std::max(frames - 1, 0));
    return texels.data() + std::size_t(f) * std::size_t(paletteTexels) * 4;
}

int bake_frame_count(float duration, int fps, bool loop) {
    if (!(duration > 0.0f) || fps < 1) return 1;
    const double n = std::ceil(double(duration) * double(fps) - 1e-6) + (loop ? 0.0 : 1.0);
    if (n > double(kBakeMaxFrames)) return 0;
    return std::max(1, int(n));
}

std::uint64_t bake_texel_count(const SkeletonAsset& sk, int frames) {
    std::uint64_t perFrame = 0;
    for (int s = 0, n = skins_of(sk); s < n; ++s) perFrame += std::uint64_t(bake_skin_texels(joints_of(sk, s)));
    return saturating_mul(perFrame, std::uint64_t(std::max(frames, 0)));
}

// The bake itself, mutable so that the cache can stamp its generation on the one it made instead of copying it.
static Result<std::shared_ptr<BakedClip>> bake_clip_impl(const SkeletonAsset& sk, const AnimClip& clip, int fps,
                                                         bool loop, std::uint64_t maxTexels) {
    if (fps < kBakeMinFps || fps > kBakeMaxFps)
        return make_error(std::format("Baked animation: fps {} is outside {}..{}.", fps, kBakeMinFps, kBakeMaxFps),
                          "Use 30 for a walk or a run and 10 to 15 for a far crowd: the animation is sampled that many "
                          "times a second.");
    if (sk.nodes.empty())
        return make_error(std::format("Baked animation: the model '{}' has no skeleton.", sk.path),
                          "Bake a clip of a skinned glTF (a rig.bake .glb or an imported character).");
    const int frames = bake_frame_count(clip.duration, fps, loop);
    if (frames == 0)
        return make_error(std::format("Baked animation: clip '{}' lasts {} s, more than {} frames at {} fps.",
                                      clip.name, clip.duration, kBakeMaxFrames, fps),
                          "Bake it at a lower fps, or cut the clip into shorter ones.");
    const std::uint64_t total = bake_texel_count(sk, frames);
    if (maxTexels != 0 && total > maxTexels)
        return make_error(
            std::format("Baked animation: clip '{}' needs {} texels ({} frames of {}), over the budget of {} texels "
                        "(QualityLimits.bakedAnimationTexels, 16 bytes each).",
                        clip.name, total, frames, total / std::uint64_t(frames), maxTexels),
            "Bake at a lower fps, use a model with fewer joints, or raise the budget.");
    auto out = std::make_shared<BakedClip>();
    out->model = sk.path;
    out->clip = clip.name;
    out->fps = fps;
    out->duration = std::max(clip.duration, 0.0f);
    out->loop = loop;
    out->frames = frames;
    for (int s = 0, n = skins_of(sk); s < n; ++s) {
        out->skinTexels.push_back(bake_skin_texels(joints_of(sk, s)));
        out->paletteTexels += out->skinTexels.back();
    }
    out->texels.assign(std::size_t(total) * 4, 0.0f);
    const Pose rest = rest_pose(sk);
    for (int f = 0; f < frames; ++f) {
        Pose pose = rest;
        sample_clip(sk, clip, out->frame_time(f), pose);
        const std::vector<Mat4> globals = pose_globals(sk, pose);
        float* dst = out->texels.data() + std::size_t(f) * std::size_t(out->paletteTexels) * 4;
        for (int s = 0, n = skins_of(sk); s < n; ++s) {
            for (int j = 0, joints = out->skinTexels[std::size_t(s)] / 3; j < joints; ++j) {
                Mat4 m = Mat4::identity();  // a joint the skin lacks (or an empty skin) is the identity
                if (std::size_t(j) < joints_of(sk, s)) {
                    const SkelSkin& skin = sk.skins[std::size_t(s)];
                    m = globals[std::size_t(skin.joints[std::size_t(j)])] * skin.inverseBind[std::size_t(j)];
                }
                pack_joint(m, dst);
                dst += 12;
            }
        }
    }
    return out;
}

Result<std::shared_ptr<const BakedClip>> bake_clip(const SkeletonAsset& sk, const AnimClip& clip, int fps, bool loop,
                                                   std::uint64_t maxTexels) {
    auto out = bake_clip_impl(sk, clip, fps, loop, maxTexels);
    if (!out) return out.error();
    return std::shared_ptr<const BakedClip>(std::move(*out));
}

static Result<std::shared_ptr<BakedClip>> bake_named_clip_impl(const SkeletonAsset& sk, std::string_view clipName,
                                                               int fps, bool loop, std::uint64_t maxTexels) {
    const int i = sk.find_clip(clipName);
    if (i < 0) {
        const std::vector<std::string> names = sk.clip_names();
        return make_error(std::format("Baked animation: the model '{}' has no clip '{}'.", sk.path, clipName),
                          names.empty()
                              ? std::string("The model has no animations: bake a clip of a model that has some.")
                              : did_you_mean(clipName, names));
    }
    return bake_clip_impl(sk, sk.clips[std::size_t(i)], fps, loop, maxTexels);
}

Result<std::shared_ptr<const BakedClip>> bake_named_clip(const SkeletonAsset& sk, std::string_view clipName, int fps,
                                                         bool loop, std::uint64_t maxTexels) {
    auto out = bake_named_clip_impl(sk, clipName, fps, loop, maxTexels);
    if (!out) return out.error();
    return std::shared_ptr<const BakedClip>(std::move(*out));
}

Result<std::shared_ptr<const BakedClip>> BakedClipCache::get(const std::shared_ptr<const SkeletonAsset>& skeleton,
                                                             std::string_view clipName, int fps, bool loop,
                                                             std::uint64_t budgetTexels) {
    if (!skeleton) return make_error("Baked animation: no skeleton.", "Pass the skeleton of a loaded skinned model.");
    const std::string key = std::format("{}\n{}\n{}\n{}", skeleton->path, clipName, fps, loop ? 1 : 0);
    std::lock_guard<std::mutex> lock(mutex_);
    // An entry belongs to the skeleton object it was baked from: a model that was read again (the file changed, the import limits did) is
    // another object with the same path, and its clips may differ, so the old bake is replaced instead of returned.
    std::uint64_t replaced =
        0;  // texels of the stale entry this one replaces (they leave the budget when the new bake is made)
    if (auto it = entries_.find(key); it != entries_.end()) {
        const std::weak_ptr<const SkeletonAsset>& owner = it->second.skeleton;
        if (!owner.owner_before(skeleton) && !skeleton.owner_before(owner)) return it->second.clip;
        replaced = std::uint64_t(it->second.clip->texels.size() / 4);
    }
    const std::uint64_t held = texels_ - replaced;
    if (budgetTexels != 0 && held >= budgetTexels)
        return make_error(std::format("Baked animation: the cache already holds {} texels, the whole budget of {}.",
                                      held, budgetTexels),
                          "Raise QualityLimits.bakedAnimationTexels, or bake fewer clips and rates.");
    auto baked = bake_named_clip_impl(*skeleton, clipName, fps, loop, budgetTexels == 0 ? 0 : budgetTexels - held);
    if (!baked) return baked.error();
    std::shared_ptr<BakedClip> made = std::move(*baked);
    made->generation = ++generation_;
    texels_ = held + std::uint64_t(made->texels.size() / 4);
    entries_[key] = Entry{made, skeleton};
    return std::shared_ptr<const BakedClip>(std::move(made));
}

bool BakedClipCache::drop_unused() {
    std::lock_guard<std::mutex> lock(mutex_);
    bool any = false;
    for (auto it = entries_.begin(); it != entries_.end();) {
        if (it->second.clip.use_count() == 1) {
            texels_ -= std::uint64_t(it->second.clip->texels.size() / 4);
            it = entries_.erase(it);
            any = true;
        } else {
            ++it;
        }
    }
    if (any) ++generation_;
    return any;
}

void BakedClipCache::clear() {
    std::lock_guard<std::mutex> lock(mutex_);
    if (entries_.empty()) return;
    entries_.clear();
    texels_ = 0;
    ++generation_;
}

std::uint64_t BakedClipCache::generation() const {
    std::lock_guard<std::mutex> lock(mutex_);
    return generation_;
}
std::uint64_t BakedClipCache::texels() const {
    std::lock_guard<std::mutex> lock(mutex_);
    return texels_;
}
std::size_t BakedClipCache::size() const {
    std::lock_guard<std::mutex> lock(mutex_);
    return entries_.size();
}

}  // namespace fa
