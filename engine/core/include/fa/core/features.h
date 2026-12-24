// Feature profiles: which big parts of the engine a player carries (docs/design/ARCHITECTURE_CORE.md, "Feature profiles").
//
// The full player has every feature. The small "playable" player (web preset `web-playable`, the page of a playable ad) is
// built without the ones a 2D game of a few megabytes never uses: 3D, ray tracing, vendor upscalers, 3D physics, the
// generative audio... A feature is cut at the point where the engine DECIDES to use it, not inside the feature's own code:
//
//     if (player_features().has(Feature::Terrain)) draw_terrain(...);
//
// When the build fixes the profile (-DFA_FEATURES_FIXED=<mask>, set by CMake for every target when FA_PLAYER_PROFILE=playable)
// has() is constexpr, the condition is a compile-time false, and the compiler and wasm-ld drop draw_terrain and everything
// only it reaches. Everywhere else (CLI, editor, tests) the profile is a run-time value, `full()` unless a test or a tool
// sets another with set_player_features(), so one check serves the player, the export warnings and the tests.
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/types.h"

namespace fa {

// A part of the engine a profile can leave out. Append at the end (the order is the bit and the order of every list); keep
// kFeatureCount, the two tables in features.cpp and the test that counts them in step.
enum class Feature : std::uint8_t {
    Mesh3D,           // 3D meshes, lights, decals, probes, perspective cameras
    Lighting3D,       // shadows, global illumination, ambient occlusion, reflections and the sky of a 3D scene
    Terrain,          // terrain, foliage and the big-world streaming of M75
    RayTracing,       // ray-traced shadows, reflections, GI and the path tracer
    Upscalers,        // vendor upscalers, frame generation and latency tools (DLSS, FSR, XeSS, MetalFX, Reflex)
    Physics3D,        // 3D physics, 3D colliders, character controllers and 3D navigation
    PostFx3D,         // the 3D post effects (SSAO, SSR, TAA, depth of field, volumetrics); bloom and colour filter stay
    ComputeShaders,   // compute shaders (compute.* commands)
    CustomShaders,    // custom shaders written by the game
    KTX2,             // KTX2 / Basis Universal textures
    ComplexText,      // complex text layout (shaping, bidirectional text, ligatures); plain left-to-right text stays
    GenerativeAudio,  // songs and sound-effect patches synthesised at run time (.song.json, .sfx)
    Soundfont,        // SoundFont instruments
    Mp3,              // MP3 decoding; WAV and OGG stay
    Video,            // MPEG video playback
    DevCommands,      // the development commands (wfc, shot, play.auto, test runners, validators, plugins)
    PlatformServices,  // achievements, purchases and cloud saves
    XR                 // headsets: OpenXR runtimes and their sessions
};

inline constexpr std::size_t kFeatureCount = 18;

// A set of features: a bit mask in feature order.
class FeatureSet {
public:
    constexpr FeatureSet() = default;

    // Bits beyond kFeatureCount are dropped.
    static constexpr FeatureSet from_mask(std::uint64_t mask) { return FeatureSet(mask & kAllBits); }
    static constexpr FeatureSet none() { return FeatureSet(0); }
    // Every feature: the player of an installed game, the editor, the CLI.
    static constexpr FeatureSet full() { return FeatureSet(kAllBits); }
    // What the small player of a playable ad carries: none of the optional features (a 2D renderer, 2D physics, WAV and OGG
    // audio, scripts, UI). Every Feature is optional today; when one becomes part of the playable core, keep it in this set.
    static constexpr FeatureSet playable() { return FeatureSet(0); }

    constexpr bool has(Feature f) const { return (bits_ >> static_cast<unsigned>(f)) & 1u; }
    constexpr FeatureSet with(Feature f) const { return FeatureSet(bits_ | bit(f)); }
    constexpr FeatureSet without(Feature f) const { return FeatureSet(bits_ & ~bit(f)); }
    constexpr std::uint64_t mask() const { return bits_; }
    constexpr bool empty() const { return bits_ == 0; }
    constexpr std::size_t count() const {
        std::size_t n = 0;
        for (std::uint64_t b = bits_; b != 0; b &= b - 1) ++n;
        return n;
    }
    constexpr bool operator==(const FeatureSet& o) const { return bits_ == o.bits_; }
    constexpr bool operator!=(const FeatureSet& o) const { return bits_ != o.bits_; }

    // The features in the set, in enum order.
    std::vector<Feature> list() const;
    // "full", "none", or the names in enum order joined with "," ("Terrain,Video"); parse() reads it back.
    std::string to_string() const;

    // The name of a feature ("Mesh3D"): the spelling of the enum, what errors and the export report print.
    static std::string_view name(Feature f);
    // One line saying what the feature is, a noun phrase that fits "the 'playable' profile has no <doc>".
    static std::string_view doc(Feature f);
    // Every feature, in enum order.
    static const std::array<Feature, kFeatureCount>& all_features();
    // Finds a feature by name, in any case; false (and `out` untouched) when there is none.
    static bool from_name(std::string_view text, Feature& out);

    // Reads a list of names separated by commas, semicolons or spaces, left to right: a name adds a feature, `-name` removes
    // one, and `full`, `playable` and `none` replace the set. "playable,Video" = the playable set plus video;
    // "full,-RayTracing" = everything but ray tracing. An unknown name, or a list with nothing in it, is an error that says
    // what is valid.
    static Result<FeatureSet> parse(std::string_view text);

private:
    constexpr explicit FeatureSet(std::uint64_t bits) : bits_(bits) {}
    static constexpr std::uint64_t bit(Feature f) { return std::uint64_t{1} << static_cast<unsigned>(f); }
    static constexpr std::uint64_t kAllBits = (std::uint64_t{1} << kFeatureCount) - 1;
    std::uint64_t bits_ = 0;
};

static_assert(kFeatureCount <= 64, "FeatureSet is a 64-bit mask");

// The profile of this build. The two forms have different mangled names (an inline namespace each), so a test file that defines
// FA_FEATURES_FIXED while the library does not never meets the other one at link time.
#ifdef FA_FEATURES_FIXED
inline namespace features_fixed {
inline constexpr bool kFeaturesFixed = true;
// The profile the build fixed: constexpr, so `if (player_features().has(X))` is decided by the compiler.
constexpr FeatureSet player_features() noexcept {
    return FeatureSet::from_mask(static_cast<std::uint64_t>(FA_FEATURES_FIXED));
}
// Whether `f` is on: the profile of the build, ignoring `fs`. The answer does not depend on `fs`, so an optimising compiler folds
// the guard to a constant even when `fs` is a parameter of a function it does not inline into its caller (an unoptimised build keeps
// the branch; docs/design/ARCHITECTURE_CORE.md, "Feature profiles").
constexpr bool feature_on(FeatureSet /*fs*/, Feature f) noexcept { return player_features().has(f); }
}  // namespace features_fixed
#else
inline namespace features_runtime {
inline constexpr bool kFeaturesFixed = false;
// The profile of this process: full() until set_player_features() says another. Cheap (one atomic load).
FeatureSet player_features();
// Whether `f` is in `fs`. Use it, not `fs.has(f)`, for a guard on a FeatureSet parameter (a registration function that
// takes the profile to register for): in a playable tree it answers from the build's own profile, so the guard folds.
constexpr bool feature_on(FeatureSet fs, Feature f) noexcept { return fs.has(f); }
}  // namespace features_runtime
#endif

// The error for a name (a component, a command) that exists in the full engine but not in a player whose profile lacks
// `feature`: message "<name> is not in this player: the 'playable' profile has no <doc of the feature>", hint "Export with the
// full web player (platform web) or remove <removeFrom>." (`removeFrom` finishes that sentence: "it from scenes/a.scene.json#/x",
// "the call to <name>"). For DevCommands (no export has them) the hint says so and does not offer the full web player. It names no similar name: a near spelling would be something the full player has. One function, so the
// scene loader, the command registry and the editor words it the same way.
Error feature_unavailable_error(std::string_view name, Feature feature, std::string_view removeFrom);

// Sets the run-time profile (a test, a tool that checks a project against the playable player). Returns false and changes
// nothing in a build that fixed its profile.
bool set_player_features(const FeatureSet& features);

}  // namespace fa
