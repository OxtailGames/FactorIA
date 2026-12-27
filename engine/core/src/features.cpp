#include "fa/core/features.h"

#include <atomic>

#include "fa/core/strings.h"

namespace fa {

namespace {

struct FeatureText {
    Feature feature;
    const char* name;
    const char* doc;
};

// In enum order (a test checks it).
constexpr FeatureText kFeatureTable[kFeatureCount] = {
    {Feature::Mesh3D, "Mesh3D", "3D meshes, lights, decals, reflection probes and perspective cameras"},
    {Feature::Lighting3D, "Lighting3D", "3D lighting (shadows, global illumination, ambient occlusion, sky)"},
    {Feature::Terrain, "Terrain", "terrain, foliage and big-world streaming"},
    {Feature::RayTracing, "RayTracing", "ray tracing (ray-traced shadows, reflections, GI and the path tracer)"},
    {Feature::Upscalers, "Upscalers", "vendor upscalers, frame generation and latency tools"},
    {Feature::Physics3D, "Physics3D", "3D physics, 3D colliders, character controllers and 3D navigation"},
    {Feature::PostFx3D, "PostFx3D", "3D post effects (SSAO, SSR, TAA, depth of field, volumetrics)"},
    {Feature::ComputeShaders, "ComputeShaders", "compute shaders"},
    {Feature::CustomShaders, "CustomShaders", "custom shaders"},
    {Feature::KTX2, "KTX2", "KTX2 and Basis Universal textures"},
    {Feature::ComplexText, "ComplexText", "complex text layout (shaping, bidirectional text, ligatures)"},
    {Feature::GenerativeAudio, "GenerativeAudio", "generative audio (songs and sound-effect patches)"},
    {Feature::Soundfont, "Soundfont", "SoundFont instruments"},
    {Feature::Mp3, "Mp3", "MP3 decoding"},
    {Feature::Video, "Video", "MPEG video playback"},
    {Feature::DevCommands, "DevCommands",
     "development commands (wfc, shot, play.auto, test runners, validators, plugins)"},
    {Feature::PlatformServices, "PlatformServices", "platform services (achievements, purchases, cloud saves)"},
    {Feature::XR, "XR", "headsets (OpenXR runtimes and sessions)"},
};

const FeatureText& text_of(Feature f) {
    std::size_t i = static_cast<std::size_t>(f);
    return kFeatureTable[i < kFeatureCount ? i : 0];
}

std::vector<std::string> all_names() {
    std::vector<std::string> out;
    out.reserve(kFeatureCount);
    for (const FeatureText& t : kFeatureTable) out.push_back(t.name);
    return out;
}

}  // namespace

Error feature_unavailable_error(std::string_view name, Feature feature, std::string_view removeFrom) {
    std::string message = std::string(name) + " is not in this player: the 'playable' profile has no " +
                          std::string(FeatureSet::doc(feature));
    // The development commands are in no export (the small player and the full one alike): the full web player is no way out.
    if (feature == Feature::DevCommands)
        return make_error(std::move(message),
                          "This is a development command: it runs in the editor, `factoria call` and MCP, "
                          "and no exported game has it. Remove " +
                              std::string(removeFrom) + ".");
    return make_error(std::move(message),
                      "Export with the full web player (platform web) or remove " + std::string(removeFrom) + ".");
}

std::string_view FeatureSet::name(Feature f) { return text_of(f).name; }
std::string_view FeatureSet::doc(Feature f) { return text_of(f).doc; }

const std::array<Feature, kFeatureCount>& FeatureSet::all_features() {
    static const std::array<Feature, kFeatureCount> all = [] {
        std::array<Feature, kFeatureCount> a{};
        for (std::size_t i = 0; i < kFeatureCount; ++i) a[i] = kFeatureTable[i].feature;
        return a;
    }();
    return all;
}

bool FeatureSet::from_name(std::string_view text, Feature& out) {
    for (const FeatureText& t : kFeatureTable)
        if (iequals(t.name, text)) {
            out = t.feature;
            return true;
        }
    return false;
}

std::vector<Feature> FeatureSet::list() const {
    std::vector<Feature> out;
    for (Feature f : all_features())
        if (has(f)) out.push_back(f);
    return out;
}

std::string FeatureSet::to_string() const {
    if (*this == full()) return "full";
    if (empty()) return "none";
    std::string out;
    for (Feature f : list()) {
        if (!out.empty()) out += ",";
        out += name(f);
    }
    return out;
}

Result<FeatureSet> FeatureSet::parse(std::string_view text) {
    FeatureSet set;
    bool any = false;
    std::size_t i = 0;
    while (i < text.size()) {
        while (i < text.size() && (text[i] == ',' || text[i] == ';' || text[i] == ' ' || text[i] == '\t' ||
                                   text[i] == '\n' || text[i] == '\r'))
            ++i;
        std::size_t start = i;
        while (i < text.size() && text[i] != ',' && text[i] != ';' && text[i] != ' ' && text[i] != '\t' &&
               text[i] != '\n' && text[i] != '\r')
            ++i;
        if (start == i) break;
        std::string_view token = text.substr(start, i - start);
        any = true;
        bool remove = token.front() == '-';
        std::string_view word = remove ? token.substr(1) : token;
        if (!remove && iequals(word, "full")) {
            set = full();
        } else if (!remove && iequals(word, "playable")) {
            set = playable();
        } else if (!remove && iequals(word, "none")) {
            set = none();
        } else {
            Feature f{};
            if (!from_name(word, f)) {
                std::vector<std::string> names = all_names();
                names.push_back("full");
                names.push_back("playable");
                names.push_back("none");
                return Error{
                    "Unknown feature '" + std::string(word) + "' in the feature list '" + std::string(text) + "'",
                    did_you_mean(word, names, 20) +
                        " A list is names separated by commas, left to right: a name adds a feature, -name removes "
                        "one, and full, playable and none replace the set (for example \"full,-RayTracing\")."};
            }
            set = remove ? set.without(f) : set.with(f);
        }
    }
    if (!any)
        return Error{"The feature list is empty",
                     "Write one or more feature names separated by commas, or full, playable or none (for example "
                     "\"playable,Video\")."};
    return set;
}

#ifndef FA_FEATURES_FIXED
namespace {
std::atomic<std::uint64_t>& runtime_mask() {
    static std::atomic<std::uint64_t> mask{FeatureSet::full().mask()};
    return mask;
}
}  // namespace

inline namespace features_runtime {
FeatureSet player_features() { return FeatureSet::from_mask(runtime_mask().load(std::memory_order_relaxed)); }
}  // namespace features_runtime
#endif

bool set_player_features(const FeatureSet& features) {
#ifdef FA_FEATURES_FIXED
    (void)features;
    return false;
#else
    runtime_mask().store(features.mask(), std::memory_order_relaxed);
    return true;
#endif
}

}  // namespace fa
