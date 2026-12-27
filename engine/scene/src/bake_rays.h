// The ray tracer of the lightmap baker (lightmap_bake.cpp), for the other bake that traces the same scene: probe volumes.
#pragma once

#include <cstddef>
#include <cstdint>
#include <memory>
#include <vector>

#include "fa/scene/lightmap_bake.h"

namespace fa::bake_detail {

// One ray from a probe.
struct ProbeRay {
    Vec3 radiance{};         // what comes back along it, without the part `sky` stands for
    float sky = 0.0f;        // how much of the sky its direction sees: 1 for a miss, the albedo of the first surface when the
                             // bounce off it reaches the sky
    float distance = -1.0f;  // of the first hit; -1 for none
    bool back = false;       // the first hit is a back face
};

class Rays {
public:
    static Result<Rays> build(const BakeScene& scene, const BakeSettings& settings);
    Rays(Rays&&) noexcept;
    ~Rays();
    // Other lights and another sky over the same geometry (another hour of the day).
    void set_lights(const std::vector<BakeLight>& lights, const BakeSky& sky);
    std::size_t light_count() const;
    // The nearest hit of a ray (unit `dir`), and whether it meets the back of the surface.
    bool closest(Vec3 origin, Vec3 dir, float tmax, float& t, bool& back) const;
    // `separateSky` keeps the direct view of the sky and its first bounce out of the radiance; `bounce` scales the light
    // beyond the first bounce.
    ProbeRay probe_ray(Vec3 origin, Vec3 dir, std::uint64_t key, bool separateSky, float bounce,
                       std::uint64_t& rays) const;
    // True when a triangle that casts shadows meets the box.
    bool overlaps_box(Vec3 lo, Vec3 hi) const;
    // The direct light of the Baked lights at a point, added to its SH.
    void add_direct(Vec3 point, std::uint64_t key, ShL2& sh, std::uint64_t& rays) const;

private:
    struct State;
    explicit Rays(std::unique_ptr<State> state);
    std::unique_ptr<State> state_;
};

// The baker's counter-based random numbers and its stratified directions over the sphere.
std::uint64_t key_of(std::uint64_t key, std::uint64_t value);
Vec3 probe_direction(std::uint64_t key, std::uint32_t sample, std::uint32_t count);

}  // namespace fa::bake_detail
