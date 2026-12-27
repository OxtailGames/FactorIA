// M126.2: probe volumes, the bake of a placed layout (fa/scene/probe_volume.h): probes inside geometry are moved out or
// flagged, then the light, the sky visibility and the depth moments of each are traced with the lightmap baker's rays.
#include "fa/scene/probe_volume.h"

#include <algorithm>
#include <atomic>
#include <cmath>
#include <string>
#include <utility>

#include "fa/core/command.h"
#include "fa/core/jobs.h"

#include "bake_rays.h"

namespace fa {

namespace {

using bake_detail::Rays;

constexpr int kSettleRays = 96;         // directions that decide whether a probe is inside geometry
constexpr int kDepthSubsamples = 3;     // rays per axis of one depth texel
constexpr float kClearance = 0.1f;      // of a cell: a probe is kept this far from a front face in front of it
constexpr float kMaxClearance = 0.2f;   // metres
constexpr float kExitMargin = 0.05f;    // of a cell: how far past the back face a probe is moved
constexpr float kMaxExitMargin = 0.1f;  // metres
constexpr float kRayFar = 1e30f;
constexpr std::uint64_t kProbeSeed = 0x70726f6265766f6cull;

Error cancelled() { return make_error("cancelled", "the bake was cancelled before it finished; nothing was returned"); }

struct Surroundings {
    int back = 0;
    float backT = kRayFar, frontT = kRayFar;  // of the nearest back face and the nearest front face
    Vec3 backDir{}, frontDir{};
    bool inside(float tolerance) const { return float(back) > tolerance * float(kSettleRays); }
};

Surroundings look(const Rays& rays, const std::vector<Vec3>& dirs, Vec3 p) {
    Surroundings s;
    for (const Vec3& d : dirs) {
        float t = 0;
        bool back = false;
        if (!rays.closest(p, d, kRayFar, t, back)) continue;
        if (back) {
            ++s.back;
            if (t < s.backT) {
                s.backT = t;
                s.backDir = d;
            }
        } else if (t < s.frontT) {
            s.frontT = t;
            s.frontDir = d;
        }
    }
    return s;
}

struct Settled {
    Vec3 offset{};
    bool valid = true;
};

// Moves a probe out of the geometry it is inside, or off a surface it almost touches, by at most kProbeMoveLimit of its cell.
Settled settle(const Rays& rays, const std::vector<Vec3>& dirs, Vec3 home, float cell, float tolerance) {
    Settled out;
    const Surroundings here = look(rays, dirs, home);
    const float limit = kProbeMoveLimit * cell;
    if (here.inside(tolerance)) {
        const Vec3 move = here.backDir * (here.backT + std::min(kExitMargin * cell, kMaxExitMargin));
        if (here.backT < kRayFar && length(move) <= limit && !look(rays, dirs, home + move).inside(tolerance))
            out.offset = move;
        else
            out.valid = false;
        return out;
    }
    const float clear = std::min(kClearance * cell, kMaxClearance);
    if (here.frontT < clear) {
        const Vec3 move = here.frontDir * -(clear - here.frontT);
        if (length(move) <= limit) {
            const Surroundings there = look(rays, dirs, home + move);
            if (!there.inside(tolerance)) out.offset = move;
        }
    }
    return out;
}

// Runs fn(i, rays) for i in [0, count) on the job pool in batches, with progress and cancel between them.
template <class Fn>
Result<std::uint64_t> batches(std::size_t count, std::uint64_t& done, std::uint64_t total,
                              const BakeProgressFn& progress, std::uint64_t raysBefore, Fn&& fn) {
    const std::atomic<bool>* flag = command_cancel_flag();
    auto is_cancelled = [flag] { return flag != nullptr && flag->load(std::memory_order_relaxed); };
    const std::size_t batch = std::max<std::size_t>(128, (count + 19) / 20);
    std::uint64_t rays = 0;
    for (std::size_t b0 = 0; b0 < count; b0 += batch) {
        if (is_cancelled()) return cancelled();
        const std::size_t n = std::min(batch, count - b0);
        auto parts = jobs::parallel_map_chunks<std::uint64_t>("probe volume bake", n, 1, [&](const jobs::Chunk& c) {
            std::uint64_t r = 0;
            for (std::size_t i = c.begin; i < c.end; ++i) {
                if (is_cancelled()) break;
                fn(b0 + i, r);
            }
            return r;
        });
        if (!parts) return parts.error();
        for (std::uint64_t r : parts.value()) rays += r;
        if (is_cancelled()) return cancelled();
        done += n;
        report_command_progress("probe volume " + std::to_string(done * 100 / std::max<std::uint64_t>(1, total)) + "%");
        if (progress) {
            BakeProgress p;
            p.phase = BakePhase::Probes;
            p.done = done;
            p.total = total;
            p.rays = raysBefore + rays;
            progress(p);
        }
    }
    return rays;
}

// The coarsest brick that touches a lattice point (any of the eight unit cells around it), or null.
const ProbeBrick* coarsest_brick_at(const ProbeVolumeData& v, const ProbeCell& c) {
    const ProbeBrick* best = nullptr;
    for (int k = 0; k < 8; ++k) {
        const ProbeCell cell{c[0] - (k & 1), c[1] - ((k >> 1) & 1), c[2] - ((k >> 2) & 1)};
        const Vec3 middle{(float(cell[0]) + 0.5f + kProbeLatticeShift) * v.minSpacing,
                          (float(cell[1]) + 0.5f + kProbeLatticeShift) * v.minSpacing,
                          (float(cell[2]) + 0.5f + kProbeLatticeShift) * v.minSpacing};
        const std::int32_t i = v.brick_at(middle);
        if (i >= 0 && (best == nullptr || v.bricks[std::size_t(i)].level > best->level))
            best = &v.bricks[std::size_t(i)];
    }
    return best;
}

// Makes the light continuous where bricks of two levels meet: a probe of the finer brick that lies on a coarser one takes
// what the coarser brick interpolates there, so both sides of the face read the same. Such a face is at least `density` cells
// from any geometry, so nothing fine is lost.
void stitch_levels(ProbeVolumeData& v) {
    const std::size_t sets = v.sets();
    for (int level = v.maxLevel - 1; level >= 0; --level) {
        for (std::size_t i = 0; i < v.cells.size(); ++i) {
            if (int(v.levels[i]) != level || !v.valid[i]) continue;
            const ProbeCell c = v.cells[i];
            const ProbeBrick* coarse = coarsest_brick_at(v, c);
            if (coarse == nullptr || int(coarse->level) <= level) continue;
            const float step = float(1 << coarse->level);
            int at[3];
            float f[3];
            for (int a = 0; a < 3; ++a) {
                const float local = float(c[std::size_t(a)] - coarse->at[std::size_t(a)]) / step;
                at[a] = std::clamp(int(std::floor(local)), 0, kProbeBrickCells - 1);
                f[a] = local - float(at[a]);
            }
            std::uint32_t from[8];
            float weight[8];
            float sum = 0;
            for (int k = 0; k < 8; ++k) {
                const int x = at[0] + (k & 1), y = at[1] + ((k >> 1) & 1), z = at[2] + ((k >> 2) & 1);
                from[k] = coarse->probes[std::size_t(x + kProbeBrickSide * (y + kProbeBrickSide * z))];
                weight[k] =
                    ((k & 1) ? f[0] : 1.0f - f[0]) * ((k & 2) ? f[1] : 1.0f - f[1]) * ((k & 4) ? f[2] : 1.0f - f[2]);
                if (!v.valid[from[k]] || from[k] == i) weight[k] = 0;
                sum += weight[k];
            }
            if (!(sum > 0.0f)) continue;
            for (std::size_t h = 0; h < sets; ++h) {
                ShL2 sh;
                for (int k = 0; k < 8; ++k)
                    if (weight[k] > 0)
                        for (int n = 0; n < 9; ++n) sh.c[n] += v.sh[from[k] * sets + h].c[n] * (weight[k] / sum);
                v.sh[i * sets + h] = sh;
            }
            if (!v.sky.empty()) {
                std::array<float, 9> sky{};
                for (int k = 0; k < 8; ++k)
                    if (weight[k] > 0)
                        for (std::size_t n = 0; n < 9; ++n) sky[n] += v.sky[from[k]][n] * (weight[k] / sum);
                v.sky[i] = sky;
            }
        }
    }
}

// Drops the bricks wholly inside closed geometry, and the probes nothing uses any more: fills the lattice, the bricks and
// the probes of `out`.
void keep_probes(const Rays& rays, const ProbeBrickLayout& layout, const std::vector<Settled>& settled,
                 ProbeVolumeData& out) {
    std::vector<std::uint32_t> remap(layout.probes.size(), 0);
    std::vector<std::uint8_t> used(layout.probes.size(), 0);
    out.bricks.clear();
    for (const ProbeBrick& b : layout.bricks) {
        bool anyValid = false;
        for (std::uint32_t p : b.probes) anyValid = anyValid || settled[p].valid;
        if (!anyValid) {
            const std::int32_t span = std::int32_t(kProbeBrickCells) << b.level;
            const ProbeCell last{b.at[0] + span, b.at[1] + span, b.at[2] + span};
            if (!rays.overlaps_box(layout.position(b.at), layout.position(last))) continue;
        }
        out.bricks.push_back(b);
        for (std::uint32_t p : b.probes) used[p] = 1;
    }
    out.cells.clear();
    out.levels.clear();
    out.offsets.clear();
    out.valid.clear();
    for (std::size_t i = 0; i < layout.probes.size(); ++i) {
        if (!used[i]) continue;
        remap[i] = std::uint32_t(out.cells.size());
        out.cells.push_back(layout.probes[i]);
        out.levels.push_back(layout.levels[i]);
        out.offsets.push_back(settled[i].offset);
        out.valid.push_back(settled[i].valid ? 1 : 0);
    }
    for (ProbeBrick& b : out.bricks)
        for (std::uint32_t& p : b.probes) p = remap[p];

    out.minSpacing = layout.minSpacing;
    out.maxLevel = layout.maxLevel;
    out.finestLevel = layout.finestLevel;
    out.find_bounds();
}

std::vector<Vec3> settle_directions() {
    std::vector<Vec3> dirs(kSettleRays);
    for (int i = 0; i < kSettleRays; ++i)
        dirs[std::size_t(i)] =
            bake_detail::probe_direction(kProbeSeed, std::uint32_t(i), std::uint32_t(kSettleRays));
    return dirs;
}

std::uint64_t saturating_mul(std::uint64_t a, std::uint64_t b) {
    return a != 0 && b > ~std::uint64_t(0) / a ? ~std::uint64_t(0) : a * b;
}

}  // namespace

std::uint64_t probe_volume_ray_estimate(const ProbeBrickLayout& layout, const BakeSettings& st, std::size_t lights,
                                        std::size_t sets) {
    const std::uint64_t fixed = 3 * kSettleRays + std::uint64_t(kProbeDepthTexels * kProbeDepthTexels) *
                                                      std::uint64_t(kDepthSubsamples * kDepthSubsamples);
    const std::uint64_t path = saturating_mul(std::uint64_t(std::max(st.bounces, 0)) + 1, std::uint64_t(lights) + 1);
    const std::uint64_t set = saturating_mul(std::uint64_t(std::max(st.samples, 1)), path) +
                              saturating_mul(std::uint64_t(lights), std::uint64_t(std::max(st.shadowSamples, 1)));
    return saturating_mul(std::uint64_t(layout.probes.size()),
                          fixed + saturating_mul(std::uint64_t(std::max<std::size_t>(sets, 1)), set));
}

Result<void> bake_probe_volume(const BakeScene& scene, const std::vector<ProbeHourScene>& hours,
                               const ProbeBrickLayout& layout, const BakeSettings& settings,
                               const ProbeVolumeBakeSettings& volume, const BakeProgressFn& progress,
                               ProbeVolumeData& out) {
    if (!std::isfinite(volume.bounce) || volume.bounce < 0.0f || volume.bounce > 1.0f)
        return make_error("ProbeVolume.bounce must be 0..1", "1 keeps every bounce the bake traces");
    if (!(volume.backfaceTolerance >= 0.02f && volume.backfaceTolerance <= 0.9f))
        return make_error("ProbeVolume.backfaceTolerance must be 0.02..0.9", "0.25 is usual");
    if (!(volume.maxDistance >= 1.0f && volume.maxDistance <= 1000.0f))
        return make_error("ProbeVolume.maxDistance must be 1..1000 metres", "30 suits rooms");
    if (hours.size() > kMaxProbeHours)
        return make_error("a probe volume has at most " + std::to_string(kMaxProbeHours) + " hours",
                          "list fewer hours in ProbeVolume.hours");
    if (layout.probes.size() > kMaxVolumeProbes || layout.bricks.size() > kMaxVolumeBricks ||
        layout.levels.size() != layout.probes.size())
        return make_error("the layout of the probe volume is over its limits or not whole",
                          "use the layout place_probe_bricks returns");
    for (const ProbeBrick& b : layout.bricks) {
        if (b.level > kMaxProbeLevel)
            return make_error("a brick of the layout has a level over 6", "use a layout of place_probe_bricks");
        for (std::uint32_t p : b.probes)
            if (p >= layout.probes.size())
                return make_error("a brick of the layout names a probe that does not exist",
                                  "use a layout of place_probe_bricks");
    }
    for (std::size_t h = 0; h < hours.size(); ++h) {
        BakeScene only;
        only.lights = hours[h].lights;
        only.sky = hours[h].sky;
        if (auto r = validate_bake(only, settings); !r) return r.error();
    }

    auto built = Rays::build(scene, settings);
    if (!built) return built.error();
    Rays rays = std::move(built.value());
    const std::size_t sets = hours.empty() ? 1 : hours.size();
    std::size_t lights = rays.light_count();
    for (const ProbeHourScene& h : hours) lights = std::max(lights, h.lights.size());
    const std::uint64_t estimate = probe_volume_ray_estimate(layout, settings, lights, sets);
    if (estimate > settings.maxRays)
        return make_error("the probe volume needs up to " + std::to_string(estimate) + " rays, over the limit of " +
                              std::to_string(settings.maxRays) + " (/maxRays)",
                          "use a larger minSpacing, fewer samples or hours, or raise maxRays");
    const std::uint64_t memory =
        saturating_mul(std::uint64_t(layout.probes.size()),
                       std::uint64_t(sets) * sizeof(ShL2) + std::uint64_t(kProbeDepthFloats) * sizeof(float) + 160);
    if (memory > settings.maxMemoryBytes)
        return make_error("the probe volume needs about " + std::to_string(memory >> 20) + " MB, over the budget of " +
                              std::to_string(settings.maxMemoryBytes >> 20) + " MB (/maxMemoryBytes)",
                          "use a larger minSpacing or fewer hours, or raise maxMemoryBytes; nothing was allocated");

    const std::vector<Vec3> settleDirs = settle_directions();

    // 1. Move the probes that are inside geometry.
    const std::uint64_t total = std::uint64_t(layout.probes.size()) * (2 + sets);
    std::uint64_t done = 0, traced = 0;
    std::vector<Settled> settled(layout.probes.size());
    {
        auto r = batches(layout.probes.size(), done, total, progress, traced, [&](std::size_t i, std::uint64_t& n) {
            settled[i] = settle(rays, settleDirs, layout.position(layout.probes[i]), layout.spacing(layout.levels[i]),
                                volume.backfaceTolerance);
            n += kSettleRays;
        });
        if (!r) return r.error();
        traced += r.value();
    }

    keep_probes(rays, layout, settled, out);
    out.maxDistance = volume.maxDistance;
    out.skySeparate = volume.skySeparate;
    out.hours.clear();
    for (const ProbeHourScene& h : hours) out.hours.push_back(h.hour);
    const std::size_t count = out.cells.size();
    out.sh.assign(count * sets, ShL2{});
    out.sky.assign(volume.skySeparate ? count : 0, std::array<float, 9>{});
    out.depth.assign(count * std::size_t(kProbeDepthFloats), 0.0f);

    auto probe_key = [&](std::size_t i) {
        std::uint64_t key = bake_detail::key_of(kProbeSeed, settings.seed);
        for (std::int32_t c : out.cells[i]) key = bake_detail::key_of(key, std::uint64_t(std::uint32_t(c)));
        return key;
    };

    // 3. The light and the sky visibility, one set per hour.
    const std::uint32_t samples = std::uint32_t(std::max(settings.samples, 1));
    for (std::size_t h = 0; h < sets; ++h) {
        if (!hours.empty()) rays.set_lights(hours[h].lights, hours[h].sky);
        auto r = batches(count, done, total, progress, traced, [&](std::size_t i, std::uint64_t& n) {
            if (!out.valid[i]) return;
            const Vec3 p = out.position(i);
            const std::uint64_t key = probe_key(i);
            const float weight = 4.0f * kPi / float(samples);
            ShL2 sh;
            std::array<float, 9> sky{};
            for (std::uint32_t s = 0; s < samples; ++s) {
                const Vec3 d = bake_detail::probe_direction(key, s, samples);
                const bake_detail::ProbeRay ray =
                    rays.probe_ray(p, d, bake_detail::key_of(key, 0x10000 + s), volume.skySeparate, volume.bounce, n);
                float y[9];
                sh_basis(d, y);
                for (int k = 0; k < 9; ++k) {
                    sh.c[k] += ray.radiance * (y[k] * weight);
                    sky[std::size_t(k)] += ray.sky * y[k] * weight;
                }
            }
            if (settings.shIncludeDirect) rays.add_direct(p, key, sh, n);
            out.sh[i * sets + h] = sh;
            if (h == 0 && volume.skySeparate) out.sky[i] = sky;
        });
        if (!r) return r.error();
        traced += r.value();
    }
    stitch_levels(out);

    // 4. The depth moments: the mean distance and mean squared distance of every direction of the octahedral map.
    auto r = batches(count, done, total, progress, traced, [&](std::size_t i, std::uint64_t& n) {
        if (!out.valid[i]) return;
        const Vec3 p = out.position(i);
        float* depth = out.depth.data() + i * std::size_t(kProbeDepthFloats);
        for (int ty = 0; ty < kProbeDepthTexels; ++ty) {
            for (int tx = 0; tx < kProbeDepthTexels; ++tx) {
                float sum = 0, squares = 0;
                for (int sy = 0; sy < kDepthSubsamples; ++sy) {
                    for (int sx = 0; sx < kDepthSubsamples; ++sx) {
                        const float u =
                            (float(tx) + (float(sx) + 0.5f) / float(kDepthSubsamples)) / float(kProbeDepthTexels);
                        const float v =
                            (float(ty) + (float(sy) + 0.5f) / float(kDepthSubsamples)) / float(kProbeDepthTexels);
                        const Vec3 d = probe_oct_decode(Vec2{u * 2.0f - 1.0f, v * 2.0f - 1.0f});
                        float t = 0;
                        bool back = false;
                        ++n;
                        if (!rays.closest(p, d, volume.maxDistance, t, back)) t = volume.maxDistance;
                        const float m = std::min(t, volume.maxDistance) / volume.maxDistance;
                        sum += m;
                        squares += m * m;
                    }
                }
                const float inv = 1.0f / float(kDepthSubsamples * kDepthSubsamples);
                float* texel = depth + 2 * (ty * kProbeDepthTexels + tx);
                texel[0] = sum * inv;
                texel[1] = squares * inv;
            }
        }
    });
    if (!r) return r.error();
    return {};
}


Result<ProbeVolumeData> settle_probe_volume(const BakeScene& scene, const ProbeBrickLayout& layout,
                                            const ProbeVolumeBakeSettings& volume) {
    if (!(volume.backfaceTolerance >= 0.02f && volume.backfaceTolerance <= 0.9f))
        return make_error("ProbeVolume.backfaceTolerance must be 0.02..0.9", "0.25 is usual");
    if (!(volume.maxDistance >= 1.0f && volume.maxDistance <= 1000.0f))
        return make_error("ProbeVolume.maxDistance must be 1..1000 metres", "30 suits rooms");
    if (layout.probes.size() > kMaxVolumeProbes || layout.bricks.size() > kMaxVolumeBricks ||
        layout.levels.size() != layout.probes.size())
        return make_error("the layout of the probe volume is over its limits or not whole",
                          "use the layout place_probe_bricks returns");
    for (const ProbeBrick& b : layout.bricks) {
        if (b.level > kMaxProbeLevel)
            return make_error("a brick of the layout has a level over 6", "use a layout of place_probe_bricks");
        for (std::uint32_t p : b.probes)
            if (p >= layout.probes.size())
                return make_error("a brick of the layout names a probe that does not exist",
                                  "use a layout of place_probe_bricks");
    }
    auto built = Rays::build(scene, BakeSettings{});
    if (!built) return built.error();
    const Rays rays = std::move(built.value());
    const std::vector<Vec3> dirs = settle_directions();
    std::vector<Settled> settled(layout.probes.size());
    auto done = jobs::parallel_map_chunks<int>("probe volume settle", layout.probes.size(), 64,
                                               [&](const jobs::Chunk& c) {
                                                   for (std::size_t i = c.begin; i < c.end; ++i)
                                                       settled[i] = settle(
                                                           rays, dirs, layout.position(layout.probes[i]),
                                                           layout.spacing(layout.levels[i]), volume.backfaceTolerance);
                                                   return 0;
                                               });
    if (!done) return done.error();
    ProbeVolumeData out;
    keep_probes(rays, layout, settled, out);
    out.maxDistance = volume.maxDistance;
    out.skySeparate = false;
    out.sh.assign(out.cells.size(), ShL2{});
    out.depth.assign(out.cells.size() * std::size_t(kProbeDepthFloats), 0.0f);
    return out;
}

}  // namespace fa
