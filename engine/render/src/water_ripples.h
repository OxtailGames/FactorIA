// The ripples bodies leave on the 3D water (M109 W2d, docs/rendering/RENDERING_3D_WATER.md, "Ripples"): a height field of waves on a grid of
// kRippleCells x kRippleCells cells of kRippleCellSize metres, in a region that follows the camera, and the sources that feed it (the bodies that
// cross or touch a surface). It is VISUAL ONLY: it never touches water.sample or the physics, which stay deterministic and the same on every
// machine; the shader of the water (shaders/water_ripples.glsl) bends the normal of the surface by the slope of this field.
//
// The field is a damped wave equation stepped at a fixed rate (kRippleStep) of the engine clock (World::time): no rand(), no wall clock, the same
// splashes and the same clock give the same heights bit for bit. It runs on the CPU and is uploaded as one RGBA32F image (a texel per cell: height,
// slope x, slope z): a 128 x 128 grid is 16k cells (a few tens of microseconds per step), the upload is the same kind of image the skin palettes
// use, and it works on every backend (GL 3.3, GLES 3, WebGL 2, D3D11, Metal) where a render-to-texture ping-pong would need a float colour target.
//
// The region is placed in ABSOLUTE metres (World::origin() plus the local position, as the waves are) and its corner is a multiple of
// kRippleSnapCells cells: the pattern does not swim when the camera moves (the data scrolls by whole cells) nor when the world origin is rebased.
#pragma once

#include <cstdint>
#include <unordered_map>
#include <vector>

#include "fa/core/math.h"
#include "fa/scene/water.h"

namespace fa {
class World;
}

namespace fa::render {

inline constexpr int kRippleCells = 128;           // a side of the grid
inline constexpr float kRippleCellSize = 0.25f;    // metres of one cell: the region is 32 m wide
inline constexpr double kRippleStep = 1.0 / 60.0;  // seconds of the fixed step of the simulation
inline constexpr int kRippleMaxSteps =
    30;  // the most steps one frame makes (a longer pause drops the rest: nobody sees it)
inline constexpr int kRippleSnapCells = 8;       // the corner of the region is a multiple of this many cells (2 m)
inline constexpr float kRippleMaxHeight = 0.3f;  // metres: the field never holds more (a huge splash does not blow up)
inline constexpr int kRippleTexelRows = kRippleCells * kRippleCells / 1024;  // rows of the 1024-wide image of the field
inline constexpr float kRippleMaxSplash = 0.08f;  // the most one push adds to the velocity of a cell (m per step)
inline constexpr int kRippleMaxBodies =
    256;  // the bodies near the region whose shape and water are looked at in one frame (the first by entity id)
inline constexpr double kRippleBodyMargin =
    24.0;  // metres: a body whose origin is further than this from the edge of the region is not looked at

class WaterRippleField {
public:
    // Places the region so that it is around (x, z) (absolute metres); its corner is a multiple of kRippleSnapCells cells, and the heights scroll
    // with the grid (what is no longer inside is dropped, the new cells start flat). The first call places it.
    void follow(double x, double z);
    // A push at the absolute point (x, z): `amount` is added to the velocity of the cells within `radius` metres (a smooth bump). Outside the
    // region nothing happens. Returns true when the region was touched.
    bool splash(double x, double z, float radius, float amount);
    // Advances to the engine clock `time`: as many kRippleStep steps as fit since the last call (at most kRippleMaxSteps). A clock that went
    // back (a scene was loaded) clears the field. An asleep field (nothing moving) only follows the clock.
    int run_to(double time);
    // One step of the wave equation.
    void step();
    // Anything above the noise floor is moving (the renderer uploads and binds the image only then).
    bool active() const { return energy_ > 0.0f; }
    // The image the shader reads: kRippleCells * kRippleCells RGBA32F texels, row-major (index = z * kRippleCells + x): the height (m), the slope
    // d height / dx and d height / dz (dimensionless) and 0.
    void pack(std::vector<float>& texels) const;
    // Forgets everything (the region stays where it is).
    void clear();

    // The absolute metres of the corner of cell (0, 0): a multiple of kRippleSnapCells * kRippleCellSize.
    double origin_x() const { return double(cellX_) * double(kRippleCellSize); }
    double origin_z() const { return double(cellZ_) * double(kRippleCellSize); }
    bool placed() const { return placed_; }
    // The height (m) of the cell that holds the absolute point, 0 outside the region (tests, tools).
    float height_at(double x, double z) const;
    // The highest |height| in the region.
    float max_height() const;

private:
    std::vector<float> h_, v_;         // the height and its velocity per step, kRippleCells^2 each
    long long cellX_ = 0, cellZ_ = 0;  // the corner of the region, in whole cells of the absolute grid
    bool placed_ = false;
    double clock_ = -1.0;  // the engine clock the field has been stepped to
    float energy_ = 0.0f;  // > 0 while something moves
};

// The bodies of a World that touch a Water with `ripples`: remembers each one's last place to tell what it did (entered, left, moved through the
// surface). `emit` gives the field its splashes; nothing is made while no body is near the region.
class WaterRippleSources {
public:
    // Looks at the entities that have a RigidBody3D (its Collider3D gives the size) and the CharacterController3D ones near the region of
    // `field`, in entity id order, against the Water components `cache` answers for. `time` = World::time(). Every such entity costs a sort
    // step and one world position; only the ones whose origin is within kRippleBodyMargin of the region get their shape and their water
    // looked at, and at most kRippleMaxBodies of those. Returns the splashes made.
    int emit(World& world, WaterCache& cache, WaterRippleField& field, double time);
    // Forgets the bodies seen (a scene load, ripples off).
    void clear() { seen_.clear(); }
    std::size_t tracked() const { return seen_.size(); }

private:
    struct Seen {
        double time = 0.0;
        double x = 0.0, y = 0.0, z = 0.0;        // absolute metres
        int side = 0;                            // 1 above the surface, 0 touching it, -1 under it
        std::uint64_t tick = ~std::uint64_t(0);  // the frame it was last seen in (none yet)
    };
    std::unordered_map<std::uint64_t, Seen> seen_;  // by Entity::bits()
    std::uint64_t tick_ = 0;
};

// The splash a body entering (or, `leaving`, leaving) the surface makes at `vertical` and `horizontal` m/s: the strength of the push, at most
// kRippleMaxSplash. The wake of a body that moves at `speed` m/s for `dt` seconds. Pure; tests use them.
float ripple_splash_amount(float vertical, float horizontal, bool leaving);
// The push of a script's request (water.ripple, WaterRippleRequest::strength 0..1): strength * kRippleMaxSplash, 0 for a non-finite one.
float ripple_request_amount(float strength);
// Takes the requests the World's queue holds (fa/scene/water.h) and pushes the field with each one at its place, at `time` (World::time()):
// the ones older than kWaterRippleMaxAge, or for a Water that is gone, inactive or has `ripples` off, are dropped. Returns the splashes made.
int apply_ripple_requests(World& world, WaterRippleField& field, double time);
float ripple_wake_amount(float speed, float vertical, double dt);

}  // namespace fa::render
