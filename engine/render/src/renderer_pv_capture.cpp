// The captures of the ProbeVolumes in mode realtime (docs/design/ARCHITECTURE_PROBES.md): a probe is captured and filtered
// as a RealtimeGI's (six faces, then the same filter), in the same frame, out of the same budget after the grids, into
// an image the resolve of the volumes reads. A frame with nothing pending declares no job and draws nothing.
#include <algorithm>
#include <chrono>
#include <cmath>

#include "renderer_impl.h"

namespace fa {

namespace {

// Planning a capture walks the scene six times: past this the frame takes no more, and the rest wait. A safety net far
// above what the probe budget takes; a replay and a headless run have none.
constexpr double kPvPlanMs = 8.0;
constexpr float kPvNearPlane = 0.1f;

}  // namespace

void Renderer::Impl::pv_capture_plan(World& world) {
    ProbeSystem& ps = probes;
    ps.pvJobs.clear();
    ps.pvPlans.clear();
    ps.pvFrames.clear();
    ps.pvPicks.clear();
    ps.pvFrameCaptures = 0;
    if (!ps.pv.active() || !ps.pvLive.any()) {
        if (ps.pvCaptured.valid()) ps.gpu.destroy_atlas(ps.pvCaptured);
        return;
    }
    ps.pvChanges.everywhere = false;
    ps.pvChanges.boxes.clear();
    ps.pvLive.changes(world, ps.pvChanges, ps.pv.exact());
    if (ps.pvChanges.any()) ps.pv.changed(ps.pvChanges);
    if (!ps.pv.capturing() || !ps.atlas.valid()) return;

    const int height = ps.pv.source_height();
    if ((!ps.pvCaptured.valid() || ps.pvCaptured.height != height) &&
        !ps.gpu.make_atlas(ps.pvCaptured, kPvSourceWidth, "probe-volume-captured", height))
        return;  // the GPU said why; the volumes keep what they show

    const PvSet& set = ps.pvLive.last();
    int most = 0;
    for (std::size_t i = 0; i < set.live.size(); ++i)
        if (set.live[i]) most = std::max(most, ps.pvLive.settings(i).probesPerFrame);
    const int preset = qualityOn ? quality.realtimeGiProbesPerFrame : kGiMaxFrameProbes;
    const int grids = int(ps.gi.jobs.size()) / 6;  // captured first
    const int budget = std::min({most, preset, kGiMaxFrameProbes - grids});
    ps.pv.pick(ps.pvViews, budget, ps.pvPicks);

    const DVec3& origin = world.origin();
    const auto start = std::chrono::steady_clock::now();
    int index = int(ps.gi.jobs.size());  // the faces' images and distance images follow the grids'
    for (std::size_t n = 0; n < ps.pvPicks.size(); ++n) {
        if (n > 0 && !ps.pv.exact() &&
            std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - start).count() > kPvPlanMs)
            break;
        const PvCaptureJob& pick = ps.pvPicks[n];
        const PvLiveVolume& s = ps.pvLive.settings(std::size_t(pick.volume));
        const int res = s.resolution;
        std::array<gpu::View, 6> pictures{};
        bool ok = true;
        for (int face = 0; face < 6 && ok; ++face) {
            const std::uint64_t key = kGiViewKeyBit | std::uint64_t(index + face);
            TextureAsset* tex = view_image(key, res, res, true);
            const auto target = viewTargets.find(key);
            ok = tex && target != viewTargets.end() && target->second->main.color.id &&
                 ps.gpu.dist_image(index + face, res);
            if (ok) pictures[std::size_t(face)] = tex->view;
        }
        if (!ok) continue;  // out of GPU memory: the probe stays pending and is tried again

        ReflectionProbe rp;  // what probe_face_frame reads: the planes and the tags of the capture
        rp.nearPlane = kPvNearPlane;
        rp.farPlane = std::max(kPvNearPlane * 2.0f, s.maxDistance);
        rp.clear = ProbeClear::Sky;
        rp.showTags = s.showTags;
        rp.hideTags = s.hideTags;
        const Vec3 position{float(double(pick.at.x) - origin.x), float(double(pick.at.y) - origin.y),
                            float(double(pick.at.z) - origin.z)};
        for (int face = 0; face < 6; ++face, ++index) {
            const std::uint64_t key = kGiViewKeyBit | std::uint64_t(index);
            Frame& fr = ps.pvFrames.emplace_back();
            probe_face_frame(fr, world, rp, position, face, res);
            fr.giCapture = true;  // the face sees the volumes' own light times their bounce
            GiFacePlan& fp = ps.pvPlans.emplace_back();
            fp.distIndex = index;
            fp.maxDistance = rp.farPlane;
            JobPlan plan;
            plan.name = "pv:" + std::to_string(index);
            plan.gi = &fp;
            plan_view_job(world, fr, *viewTargets.find(key)->second, key, plan);
            ps.pvJobs.push_back({int(n), face, index, pictures[std::size_t(face)]});
        }
    }
}

void Renderer::Impl::pv_capture_finish() {
    ProbeSystem& ps = probes;
    if (ps.pvJobs.empty()) return;
    int calls = 0;
    bool skipping = false;
    for (std::size_t i = 0; i < ps.pvJobs.size(); ++i) {
        const ProbeSystem::PvJob& job = ps.pvJobs[i];
        const PvCaptureJob& pick = ps.pvPicks[std::size_t(job.pick)];
        const PvLiveVolume& s = ps.pvLive.settings(std::size_t(pick.volume));
        if (job.face == 0) skipping = !ps.gpu.prepare_scratch(kPvScratchSlot, s.resolution);
        if (skipping) continue;
        if (capture_deferred("pv:", job.distIndex)) {  // no uniform memory left: the probe stays pending
            if (job.face == 5) ++stats.capturesDeferred;
            continue;
        }
        const float maxDistance = ps.pvPlans[i].maxDistance;
        ps.gpu.face_gi(gpu, kPvScratchSlot, job.face, job.picture,
                       ps.pvPlans[i].drawn ? ps.gpu.dist_view(job.distIndex) : gpu::View{}, maxDistance, &calls);
        if (job.face != 5) continue;
        const float blend = pick.replace ? 1.0f : std::clamp(1.0f - s.hysteresis, 0.01f, 1.0f);
        const float meta[4] = {pick.offset.x, pick.offset.y, pick.offset.z, float(pick.volume + 1)};
        const GiTexel at = probe_volume_source_origin(pick.slot, ps.pv.pool(), false);
        ps.gpu.filter_block(gpu, ps.pvCaptured, kPvScratchSlot, at, s.resolution, blend, maxDistance, meta, &calls);
        ps.pv.captured(pick);
        ++ps.pvFrameCaptures;
    }
    ps.drawCalls += calls;
    ps.pvJobs.clear();
    ps.pvPlans.clear();
    ps.pvFrames.clear();
}

}  // namespace fa
