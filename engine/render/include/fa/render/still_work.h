#pragma once
// What a picture of a still world has left to do. Several techniques spread their work over frames (histories that fill
// in, captures a few a frame, samples that accumulate): a host that draws only when something changed draws this many
// more frames after the first one of a change, and then stops. Every count has an end. Renderer::still_work() answers.
#include <algorithm>
#include <cmath>

namespace fa::render {

struct StillWork {
    int antialiasing = 0;  // temporal antialiasing and temporal upscaling: the history fills in
    int probes = 0;        // realtime reflection probes: each captured again, twice (one shows in another)
    int gi = 0;            // realtime GI: captures until the grids' hysteresis has let go of the old light
    int gi2d = 0;          // 2D GI: the history its bounce reads
    int pathTracer = 0;    // frames of samples still to accumulate
    int rayTracing = 0;    // the temporal denoiser of the ray traced effects
    int exposure = 0;      // automatic exposure (only a frame drawn with time passing adapts)
    int history = 0;       // CRT persistence, LCD ghosting, a custom post effect that reads its last frame

    // Something loads or streams a step a frame (mesh clusters, displaced meshes, the fields and pages of the software
    // rays): how many frames is not known, only that it ends.
    bool loading = false;

    int frames() const { return std::max({antialiasing, probes, gi, gi2d, pathTracer, rayTracing, exposure, history}); }
};

// The end of any count but the path tracer's, which has its own (maxSamples): two minutes at 60 frames a second. Only
// very large GI grids come near it.
inline constexpr int kStillFramesMax = 7200;
// The part of an old value that no longer shows: two steps of an 8 bit channel.
inline constexpr double kStillResidual = 1.0 / 128.0;
// A realtime probe is captured this many times, so what it reflects of the others is new too.
inline constexpr int kStillProbeRounds = 2;
// Where the path tracer's picture stops being asked for when PathTracerSettings::maxSamples is 0 (no end).
inline constexpr int kStillPathSamples = 1024;
// MetalFX and the vendors' upscalers keep a history nothing tells the length of.
inline constexpr int kStillUpscaleFrames = 64;
// A custom post effect that reads its last frame may do anything with it: two seconds at 60 frames a second.
inline constexpr int kStillCustomFrames = 120;

// Frames until an average that keeps `keep` of its old value every frame has all but let go of it.
inline int still_frames(double keep) {
    if (!(keep > 0.0)) return 0;
    if (keep >= 1.0) return kStillFramesMax;
    const double n = std::ceil(std::log(kStillResidual) / std::log(keep));
    return int(std::min(n, double(kStillFramesMax)));
}

}  // namespace fa::render
