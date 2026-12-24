// USD (.usd, .usda, .usdc, .usdz) -> one .glb, its textures next to it and, when the stage has cameras or lights, a
// prefab: FactorIA's own readers (usd_usda.cpp, usd_usdc.cpp, usd_package.cpp) and composition (usd_stage.cpp), with no
// other program. What the stage means is in usd_import.h.
#include <format>

#include "assets_internal.h"
#include "fa/core/strings.h"
#include "scene_prefab.h"
#include "usd_import.h"

namespace fa::assets_detail {

namespace {

constexpr const char* kSkippable[] = {"meshes", "materials", "skins", "blendShapes", "animations", "cameras", "lights"};

Result<std::optional<GltfAxis>> axis_option(const std::string& text, const char* key) {
    if (text.empty()) return std::optional<GltfAxis>();
    constexpr const char* kNames[] = {"x", "-x", "y", "-y", "z", "-z"};
    for (int i = 0; i < 6; ++i)
        if (to_lower(text) == kNames[i] || to_lower(text) == std::string("+") + kNames[i])
            return std::optional<GltfAxis>(GltfAxis(i));
    return make_error(std::format("/{}: '{}' is not an axis.", key, text),
                      "Use \"x\", \"-x\", \"y\", \"-y\", \"z\" or \"-z\" (leave it out to use the file's).");
}

Result<usd::Options> read_options(const ImportRequest& request) {
    usd::Options out;
    out.scale = request.scale;
    if (!(out.scale > 0) || out.scale > 1e9)
        return make_error("/scale: it must be a number larger than 0.",
                          "Leave it out to use the file's unit; 0.01 makes the model a hundred times smaller.");
    auto up = axis_option(request.upAxis, "upAxis");
    if (!up.ok()) return up.error();
    auto front = axis_option(request.frontAxis, "frontAxis");
    if (!front.ok()) return front.error();
    out.up = *up;
    out.front = *front;
    if (out.up && out.front && int(*out.up) / 2 == int(*out.front) / 2)
        return make_error("/frontAxis: it lies on the same axis as upAxis.", "Up and front are two different axes.");
    for (std::size_t i = 0; i < request.skip.size(); ++i) {
        const std::string& what = request.skip[i];
        bool* flags[] = {&out.meshes,     &out.materials, &out.skins, &out.blendShapes,
                         &out.animations, &out.cameras,   &out.lights};
        std::size_t k = 0;
        while (k < std::size(kSkippable) && what != kSkippable[k]) ++k;
        if (k == std::size(kSkippable)) {
            const std::vector<std::string> names(std::begin(kSkippable), std::end(kSkippable));
            const std::string close = closest_match(what, names);
            return make_error(std::format("/skip/{}: '{}' is not a part of a USD file.", i, what),
                              (close.empty() ? std::string() : "Did you mean \"" + close + "\"? ") + "The parts are " +
                                  join(names, ", ") + ".");
        }
        *flags[k] = false;
    }
    out.variants = request.variants;
    out.clipName = fs::path_to_utf8(request.source.stem());
    return out;
}

}  // namespace

Result<ImportOutput> import_usd_bytes(const std::vector<std::uint8_t>& bytes, const ImportRequest& request) {
    const std::string name = fs::path_to_utf8(request.source.filename());
    auto options = read_options(request);
    if (!options.ok()) return options.error();
    usd::Budget budget{request.limits};
    usd::Files files(request.source.parent_path(), budget);
    const char* encoding = usd::is_zip(bytes) ? "usdz" : usd::is_usdc(bytes) ? "usdc" : "usda";
    auto root = files.open(std::make_shared<const std::vector<std::uint8_t>>(bytes), usd::Anchor{nullptr, ""}, name,
                           "file:" + name);
    if (!root.ok()) return root.error();
    auto built = usd::build_scene(files, budget, *root, *options, name);
    if (!built.ok()) return built.error();

    GltfSceneOptions write;
    write.limits = request.limits;
    auto glb = write_gltf_scene(built->scene, write);
    if (!glb.ok()) return make_error(std::format("'{}': {}", name, glb.error().message), glb.error().hint);

    ImportOutput out;
    const std::string folder = fs::parent(request.dest);
    out.files.push_back({request.dest, std::move(glb->bytes)});
    for (usd::Built::File& texture : built->textures)
        out.files.push_back({folder + "/" + texture.name, std::move(texture.bytes)});
    out.details = std::move(built->details);
    out.details["encoding"] = encoding;
    out.warnings = std::move(built->warnings);
    out.warnings.insert(out.warnings.end(), glb->warnings.begin(), glb->warnings.end());

    const GltfScene& scene = built->scene;
    if (scene.meshes.empty() && !scene.clips.empty())
        out.warnings.push_back("The file has animation and no mesh: an Animator plays the clips of the model it shows, "
                               "so these clips only serve as a source (retarget them, or export the mesh together with "
                               "its animation).");
    out.nextSteps = default_next_steps(request.dest);
    if (!scene.meshes.empty() && !scene.clips.empty()) {
        std::string names;
        for (const AnimClip& clip : scene.clips) names += (names.empty() ? "\"" : ", \"") + clip.name + "\"";
        out.nextSteps.push_back("Animate it: add an Animator with \"clip\": one of " + names + ".");
    }
    if (!scene.cameras.empty() || !scene.lights.empty()) {
        std::string stem = request.dest.substr(request.dest.find_last_of('/') + 1);
        stem = stem.substr(0, stem.find_last_of('.'));
        const std::string path = folder + "/" + stem + ".prefab.json";
        const std::string text = scene_prefab(scene, stem, request.dest).dump(2) + "\n";
        out.files.push_back({path, std::vector<std::uint8_t>(text.begin(), text.end())});
        out.details["prefab"] = path;
        out.nextSteps.push_back("Cameras and lights are not read from a model file: instantiate \"" + path +
                                "\" (the model with them as children).");
    }
    return out;
}

Result<ImportOutput> import_usd(const ImportRequest& request) {
    if (auto fits = check_file_size(request.source, request.limits); !fits.ok()) return fits.error();
    auto bytes = read_bytes(request.source);
    if (!bytes.ok()) return bytes.error();
    return import_usd_bytes(*bytes, request);
}

}  // namespace fa::assets_detail
