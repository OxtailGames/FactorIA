// M125: the harness of rt_compare.h and its scene. The effects and the path tracer draw the fixture; each region of the picture
// has a tolerance. A hit of either has the real surface (textures, smooth and mapped normals, holes): what is left between
// them is mostly light the effects do not trace (bounces) and the noise of one ray.
#include <doctest.h>

#include <array>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <functional>
#include <string>
#include <vector>

#include "fa/core/strings.h"
#include "fa/render/renderer.h"
#include "fa/runtime/engine.h"
#include "fa/scene/foliage.h"
#include "fa/scene/voxel_doc.h"
#include "fa/scene/voxel_volume.h"
#include "rt_compare.h"

using namespace fa;
using rt_compare::Region;

namespace {

Image flat(int width, int height, std::uint8_t r, std::uint8_t g, std::uint8_t b) {
    Image i;
    i.width = width;
    i.height = height;
    for (int p = 0; p < width * height; ++p) i.rgba.insert(i.rgba.end(), {r, g, b, std::uint8_t(255)});
    return i;
}

}  // namespace

TEST_CASE("rt compare: the error of a region is the difference of its average colour and of its pixels") {
    const Image grey = flat(8, 4, 100, 100, 100);
    Image other = grey;
    // The left half: one pixel column 20 up in red, its neighbour 20 down. The average stays, the pixels differ.
    for (int y = 0; y < 4; ++y) {
        other.rgba[std::size_t(y * 8 + 0) * 4] = 120;
        other.rgba[std::size_t(y * 8 + 1) * 4] = 80;
    }
    const Region left{"left", 0.0f, 0.0f, 0.5f, 1.0f, 1.0, 1.0};
    auto e = rt_compare::region_error(other, grey, left);
    CHECK(e.pixels == 16);
    CHECK(e.mean_diff == doctest::Approx(0.0));
    CHECK(e.pixel_diff == doctest::Approx(8.0 * 20.0 / 48.0));
    const Region right{"right", 0.5f, 0.0f, 1.0f, 1.0f, 1.0, 1.0};
    e = rt_compare::region_error(other, grey, right);
    CHECK(e.mean_diff == doctest::Approx(0.0));
    CHECK(e.pixel_diff == doctest::Approx(0.0));
    // A whole channel off: both numbers say by how much.
    e = rt_compare::region_error(flat(8, 4, 100, 90, 100), grey, right);
    CHECK(e.mean_diff == doctest::Approx(10.0));
    CHECK(e.pixel_diff == doctest::Approx(10.0 / 3.0));

    std::string report;
    CHECK_FALSE(rt_compare::compare(other, grey, std::vector<Region>{left, right}, report));
    CHECK(report.find("left") != std::string::npos);
    CHECK(report.find("OUT OF TOLERANCE") != std::string::npos);
    report.clear();
    CHECK(rt_compare::compare(other, grey, std::vector<Region>{right}, report));
    // Nothing compared is not a pass.
    CHECK_FALSE(rt_compare::compare(flat(4, 4, 100, 100, 100), grey, std::vector<Region>{right}, report));
    CHECK_FALSE(rt_compare::compare(grey, grey, std::vector<Region>{{"empty", 0.5f, 0.5f, 0.5f, 0.5f, 1, 1}}, report));
}

TEST_CASE("rt compare: the fixture scene by its ray traced effects and by the path tracer, region by region") {
    rt_compare::Project project("scene", 320, 180);
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(project.config(), nullptr, &err), err);
    const Json status = e.ray_tracing_status();
    if (!status.value("supported", false)) {
        MESSAGE("skipped: this machine's device cannot trace rays (" << status.value("reason", std::string()) << ")");
        e.shutdown();
        return;
    }
    CHECK(status.value("active", false));

    Image effects, traced, reseeded;
    REQUIRE_MESSAGE(rt_compare::picture(e, 8, effects, err), err);
    REQUIRE_MESSAGE(rt_compare::reference(e, 64, 0, project.dir / "traced.png", traced, err), err);
    REQUIRE_MESSAGE(rt_compare::reference(e, 64, 1, project.dir / "reseeded.png", reseeded, err), err);

    // The noise of the reference: another seed moves no region's average by more than this.
    const std::vector<Region> noise{{"sky", 0.02f, 0.00f, 0.98f, 0.06f, 0.5, 0.5},
                                    {"wall", 0.36f, 0.12f, 0.62f, 0.30f, 2.0, 14.0},
                                    {"floor", 0.10f, 0.80f, 0.90f, 0.98f, 2.0, 14.0},
                                    {"glass", 0.52f, 0.47f, 0.61f, 0.63f, 4.0, 30.0},
                                    {"picture", 0.00f, 0.00f, 1.00f, 1.00f, 1.0, 10.0}};
    std::string report;
    CHECK_MESSAGE(rt_compare::compare(reseeded, traced, noise, report), report);
    MESSAGE("two seeds of the reference:\n" << report);

    // The effects against the reference, as measured on an Apple M5 with some room (mean / pixel): wall 28 / 21, floor
    // 20 / 16, crate 21 / 16, fence 43 / 27, mirror 14 / 23, glass 20 / 47, skinned 21 / 14, panel 1 / 1, spot 7 / 6, the
    // whole picture 16 / 15. The wall and what stands behind the fence are darker in the effects because this setup traces
    // no bounce there; the sky is the raster's in both.
    const std::vector<Region> regions{
        {"sky", 0.02f, 0.00f, 0.98f, 0.06f, 1.0, 1.0},      {"wall", 0.36f, 0.12f, 0.62f, 0.30f, 66.0, 60.0},
        {"floor", 0.10f, 0.80f, 0.90f, 0.98f, 32.0, 26.0},  {"crate", 0.24f, 0.37f, 0.34f, 0.45f, 32.0, 26.0},
        {"fence", 0.29f, 0.48f, 0.45f, 0.62f, 56.0, 40.0},  {"mirror", 0.47f, 0.41f, 0.53f, 0.50f, 26.0, 38.0},
        {"glass", 0.52f, 0.47f, 0.61f, 0.63f, 34.0, 64.0},  {"skinned", 0.675f, 0.35f, 0.72f, 0.55f, 32.0, 26.0},
        {"panel", 0.745f, 0.30f, 0.79f, 0.35f, 8.0, 8.0},   {"spot", 0.74f, 0.62f, 0.83f, 0.68f, 14.0, 14.0},
        {"picture", 0.00f, 0.00f, 1.00f, 1.00f, 28.0, 27.0}};
    report.clear();
    CHECK_MESSAGE(rt_compare::compare(effects, traced, regions, report), report);
    MESSAGE("effects against the path tracer:\n" << report);

    // The comparison sees a light that is missing.
    const Entity spot = e.world().find("spot");
    REQUIRE(spot != kNullEntity);
    e.world().destroy(spot);
    Image without;
    REQUIRE_MESSAGE(rt_compare::picture(e, 8, without, err), err);
    report.clear();
    CHECK_FALSE(rt_compare::compare(without, effects,
                                    std::vector<Region>{{"spot", 0.74f, 0.62f, 0.83f, 0.68f, 5.0, 10.0}}, report));
    MESSAGE("without the spot light:\n" << report);
    e.shutdown();
}

namespace {

// One small scene of the lights' comparisons: a camera looking down at a white floor, nothing else unless `entities` says so.
// `settings` adds to the scene's settings (black surroundings by default), `camera` to the camera's components.
void write_scene(const rt_compare::Project& project, const Json& entities, const Json& settings = Json::object(),
                 const Json& camera = Json::object()) {
    Json scene;
    scene["format"] = "factoria.scene/1";
    scene["settings"] = {{"colorSpace", "linear"},
                         {"ambientLight", {0, 0, 0, 1}},
                         {"skyColor", {0, 0, 0, 1}},
                         {"horizonColor", {0, 0, 0, 1}}};
    scene["settings"].update(settings);
    Json eye = {{"Transform", {{"position", {0, 4.0, 4.0}}, {"rotation", {-45, 0, 0}}}},
                {"Camera", {{"projection", "perspective"}, {"fov", 55}, {"primary", true}}}};
    if (camera.is_object()) eye.update(camera);
    scene["entities"] = Json::array({{{"id", "camera"}, {"name", "Main Camera"}, {"components", eye}}});
    for (const Json& entity : entities) scene["entities"].push_back(entity);
    std::ofstream(project.dir / "scenes" / "main.scene.json", std::ios::binary | std::ios::trunc) << scene.dump(2);
    // A small downlight profile: a narrow beam with a dark ring and a second, weaker one.
    std::ofstream(project.dir / "assets" / "lamp.ies", std::ios::binary | std::ios::trunc)
        << "IESNA:LM-63-2002\n[TEST] rt-compare\nTILT=NONE\n1 1000 1 9 1 1 2 0.1 0.1 0\n1 1 10\n"
           "0 10 20 30 40 50 60 75 90\n0\n1000 900 600 150 20 400 120 10 0\n";
}

Json entity(const std::string& name, const Json& components) {
    return {{"id", name}, {"name", name}, {"components", components}};
}

Json floor_of(double roughness, double metalness) {
    return entity(
        "floor",
        {{"Transform", {{"scale", {14, 1, 14}}}},
         {"MeshRenderer",
          {{"mesh", "plane"}, {"color", {0.8, 0.8, 0.8, 1}}, {"roughness", roughness}, {"metallic", metalness}}}});
}

Json light(const Json& transform, const Json& fields) {
    return entity("light", {{"Transform", transform}, {"Light", fields}});
}

// The scene as `effects` draws it (no effect: the raster) and as the path tracer does. false: this device cannot trace.
bool draw_both(const std::string& name, const Json& entities, const Json& settings, const Json& camera,
               const Json& effects, Image& picture, Image& traced, int frames = 8,
               const std::function<void(const rt_compare::Project&)>& files = {}) {
    rt_compare::Project project(name, 160, 90);
    write_scene(project, entities, settings, camera);
    if (files) files(project);
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(project.config(), nullptr, &err), err);
    if (!e.ray_tracing_status().value("supported", false)) {
        MESSAGE("skipped: this machine's device cannot trace rays");
        e.shutdown();
        return false;
    }
    Json setting = {{"enabled", true},      {"shadows", "off"},      {"ao", false},
                    {"reflections", false}, {"translucency", false}, {"gi", "off"}};
    setting.update(effects);
    const CommandResult set = e.commands().call("render.ray_tracing", setting);
    REQUIRE_MESSAGE(set.ok, set.error.dump());
    REQUIRE_MESSAGE(rt_compare::picture(e, frames, picture, err), err);
    REQUIRE_MESSAGE(rt_compare::reference(e, 64, 0, project.dir / "traced.png", traced, err), err);
    e.shutdown();
    return true;
}

// The average red, green and blue of a region of the picture.
std::array<double, 3> average(const Image& image, const Region& r) {
    std::array<double, 3> sum{};
    int pixels = 0;
    for (int y = int(r.y0 * float(image.height)); y < int(r.y1 * float(image.height)); ++y)
        for (int x = int(r.x0 * float(image.width)); x < int(r.x1 * float(image.width)); ++x, ++pixels)
            for (std::size_t c = 0; c < 3; ++c)
                sum[c] += double(image.rgba[(std::size_t(y) * std::size_t(image.width) + std::size_t(x)) * 4 + c]);
    for (double& s : sum) s /= double(std::max(pixels, 1));
    return sum;
}

// assets/<name>.gltf: a flat square of `n` x `n` quads, 1 x 1, that faces down and glows white. `morph`: its one morph
// target moves every vertex by it. `textured`: assets/corner.png colours the glow, white in one sixteenth of it and black
// elsewhere.
void write_glow(const rt_compare::Project& project, const std::string& name, int n, const Vec3& morph = {},
                bool textured = false) {
    std::vector<float> data;
    const auto push = [&](float x, float y, float z) { data.insert(data.end(), {x, y, z}); };
    const int corners = (n + 1) * (n + 1);
    for (int j = 0; j <= n; ++j)
        for (int i = 0; i <= n; ++i) push(float(i) / float(n) - 0.5f, 0.0f, float(j) / float(n) - 0.5f);
    for (int v = 0; v < corners; ++v) push(0.0f, -1.0f, 0.0f);
    for (int v = 0; v < corners; ++v) push(morph.x, morph.y, morph.z);
    for (int j = 0; j <= n; ++j)
        for (int i = 0; i <= n; ++i) data.insert(data.end(), {float(i) / float(n), float(j) / float(n)});
    std::vector<std::uint32_t> indices;
    for (int j = 0; j < n; ++j)
        for (int i = 0; i < n; ++i) {
            const std::uint32_t a = std::uint32_t(j * (n + 1) + i), b = a + 1, d = a + std::uint32_t(n + 1), c = d + 1;
            indices.insert(indices.end(), {a, b, c, a, c, d});
        }
    const std::size_t floats = data.size() * sizeof(float), ints = indices.size() * sizeof(std::uint32_t);
    std::vector<std::uint8_t> bytes(floats + ints);
    std::memcpy(bytes.data(), data.data(), floats);
    std::memcpy(bytes.data() + floats, indices.data(), ints);
    const std::size_t block = std::size_t(corners) * 3 * sizeof(float);
    const auto view = [](std::size_t at, std::size_t size) {
        return Json{{"buffer", 0}, {"byteOffset", at}, {"byteLength", size}};
    };
    const auto accessor = [](int bufferView, int component, std::size_t count, const char* type) {
        return Json{{"bufferView", bufferView}, {"componentType", component}, {"count", count}, {"type", type}};
    };
    Json positions = accessor(0, 5126, std::size_t(corners), "VEC3");
    positions["min"] = {-0.5, 0.0, -0.5};
    positions["max"] = {0.5, 0.0, 0.5};
    Json material = {{"pbrMetallicRoughness", {{"baseColorFactor", {0, 0, 0, 1}}, {"metallicFactor", 0}}},
                     {"emissiveFactor", {1, 1, 1}}};
    Json primitive = {
        {"attributes", {{"POSITION", 0}, {"NORMAL", 1}, {"TEXCOORD_0", 3}}}, {"indices", 4}, {"material", 0}};
    Json mesh = {{"primitives", Json::array({primitive})}};
    if (length(morph) > 0.0f) {
        mesh["primitives"][0]["targets"] = Json::array({{{"POSITION", 2}}});
        mesh["weights"] = {0};
        mesh["extras"] = {{"targetNames", {"move"}}};
    }
    Json gltf = {
        {"asset", {{"version", "2.0"}}},
        {"scene", 0},
        {"scenes", Json::array({{{"nodes", {0}}}})},
        {"nodes", Json::array({{{"mesh", 0}}})},
        {"meshes", Json::array({mesh})},
        {"buffers",
         Json::array({{{"byteLength", bytes.size()},
                       {"uri", "data:application/octet-stream;base64," + base64_encode(bytes.data(), bytes.size())}}})},
        {"bufferViews", Json::array({view(0, block), view(block, block), view(2 * block, block),
                                     view(3 * block, floats - 3 * block), view(floats, ints)})},
        {"accessors",
         Json::array({positions, accessor(1, 5126, std::size_t(corners), "VEC3"),
                      accessor(2, 5126, std::size_t(corners), "VEC3"), accessor(3, 5126, std::size_t(corners), "VEC2"),
                      accessor(4, 5125, indices.size(), "SCALAR")})}};
    if (textured) {
        material["emissiveTexture"] = {{"index", 0}};
        gltf["textures"] = Json::array({{{"source", 0}}});
        gltf["images"] = Json::array({{{"uri", "corner.png"}}});
        Image corner = flat(64, 64, 0, 0, 0);
        for (int y = 0; y < 16; ++y)
            for (int x = 0; x < 16; ++x)
                for (std::size_t c = 0; c < 3; ++c) corner.rgba[std::size_t(y * 64 + x) * 4 + c] = 255;
        const std::vector<std::uint8_t> png = encode_png(corner);
        std::ofstream(project.dir / "assets" / "corner.png", std::ios::binary | std::ios::trunc)
            .write(reinterpret_cast<const char*>(png.data()), std::streamsize(png.size()));
    }
    gltf["materials"] = Json::array({material});
    std::ofstream(project.dir / "assets" / (name + ".gltf"), std::ios::binary | std::ios::trunc) << gltf.dump();
}

Json placed(const std::string& name, const Json& position, const Json& scale, const Json& renderer) {
    return entity(name, {{"Transform", {{"position", position}, {"scale", scale}}}, {"MeshRenderer", renderer}});
}

// The floor under `entities` by the path tracer, with the emitters sampled and then found by its bounces alone (`lights`
// off): the same light twice, so a point of an emitter that the bounces leave to sampling and sampling cannot give shows as a
// darker first average.
void check_sampled_and_found(const std::string& name, const Json& entities,
                             const std::function<void(const rt_compare::Project&)>& files = {},
                             const std::function<void(World&)>& setup = {}) {
    rt_compare::Project project(name, 160, 90);
    Json all = Json::array({floor_of(1.0, 0.0)});
    for (const Json& e : entities) all.push_back(e);
    write_scene(project, all);
    if (files) files(project);
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(project.config(), nullptr, &err), err);
    if (!e.ray_tracing_status().value("supported", false)) {
        MESSAGE("skipped: this machine's device cannot trace rays");
        e.shutdown();
        return;
    }
    if (setup) setup(e.world());
    Image sampled, found;
    REQUIRE_MESSAGE(rt_compare::reference(e, 256, 0, project.dir / "sampled.png", sampled, err), err);
    REQUIRE_MESSAGE(e.set_path_tracer(Json::object({{"lights", false}}), "rt_compare").empty(), "lights off");
    REQUIRE_MESSAGE(rt_compare::reference(e, 256, 0, project.dir / "found.png", found, err), err);
    e.shutdown();
    const Region floor{"floor", 0.15f, 0.45f, 0.85f, 0.95f, 0, 0};
    const std::array<double, 3> a = average(sampled, floor), b = average(found, floor);
    MESSAGE(name << ", the floor (red, green, blue): sampled " << a[0] << " " << a[1] << " " << a[2] << ", found "
                 << b[0] << " " << b[1] << " " << b[2]);
    CHECK_MESSAGE(b[0] > 12.0, name << ": the emitters do not light the floor");
    for (std::size_t c = 0; c < 3; ++c) CHECK(a[c] == doctest::Approx(b[c]).epsilon(0.05));
}

// assets/glow.voxel.json: a slab of 2 by 1.5 m, three cells of 0.1 m high. Palette 1 glows green, 2 glows red, 3 is black.
void write_voxels(const rt_compare::Project& project, const std::function<void(VoxelGrid&)>& fill) {
    VoxelDoc doc = *make_voxel_doc({20, 3, 15});
    doc.frames = {VoxelFrame{}};
    VoxelGrid grid(20, 3, 15);
    fill(grid);
    doc.grids = {grid};
    doc.voxelSize = 0.1f;
    doc.palette[1] = VoxelColor{0, 255, 0, 255};
    doc.palette[2] = VoxelColor{255, 0, 0, 255};
    doc.palette[3] = VoxelColor{0, 0, 0, 255};
    doc.materials[1].emissive = 1.0f;
    doc.materials[2].emissive = 1.0f;
    std::ofstream(project.dir / "assets" / "glow.voxel.json", std::ios::binary | std::ios::trunc)
        << voxel_doc_to_json(doc).dump(2);
    clear_voxel_doc_cache();
}

}  // namespace

TEST_CASE("rt compare: each type of light, a cookie, a profile and the fog are the same by raster and by path tracer") {
    // With a floor alone and black surroundings the path tracer has the direct light only, the raster's.
    const Json up = {{"position", {0.5, 2.2, 0.0}}};
    const Json down = {{"position", {0.5, 2.8, 0.0}}, {"rotation", {-90, 0, 0}}};
    struct Case {
        const char* name;
        Json light;
        Json camera;
        double maxMean, maxPixel;
    };
    const Json colour = {1.0, 0.8, 0.6, 1};
    const std::vector<Case> cases{
        {"point", light(up, {{"type", "point"}, {"intensity", 3.0}, {"range", 8.0}, {"color", colour}}), {}, 3, 5},
        {"spot",
         light(down, {{"type", "spot"}, {"intensity", 5.0}, {"range", 8.0}, {"spotAngle", 40.0}, {"color", colour}}),
         {},
         3,
         5},
        {"spotcookie",
         light(down, {{"type", "spot"},
                      {"intensity", 6.0},
                      {"range", 8.0},
                      {"spotAngle", 40.0},
                      {"cookie", "assets/checker.png"}}),
         {},
         3,
         6},
        {"pointcookie",
         light(up, {{"type", "point"}, {"intensity", 3.0}, {"range", 8.0}, {"cookie", "assets/checker.png"}}),
         {},
         3,
         6},
        {"ies",
         light(down, {{"type", "point"}, {"intensity", 4.0}, {"range", 8.0}, {"ies", "assets/lamp.ies"}}),
         {},
         3,
         5},
        {"area",
         light(down, {{"type", "area"}, {"size", {2.0, 1.0}}, {"intensity", 2.0}, {"range", 9.0}, {"color", colour}}),
         {},
         6,
         8},
        {"suncookie",
         light({{"rotation", {-55, 30, 0}}},
               {{"type", "directional"}, {"intensity", 1.0}, {"size", {3.0, 3.0}}, {"cookie", "assets/checker.png"}}),
         {},
         3,
         6},
        {"fog",
         light(up, {{"type", "point"}, {"intensity", 4.0}, {"range", 9.0}, {"color", colour}}),
         {{"PostProcess",
           {{"fogEnabled", true},
            {"fogColor", {0.4, 0.5, 0.7, 1}},
            {"fogDensity", 0.12},
            {"fogHeightDensity", 0.1},
            {"fogHeightFalloff", 0.8}}}},
         3,
         5},
    };
    const Region floor{"floor", 0.15f, 0.35f, 0.85f, 0.95f, 0, 0};
    for (const Case& c : cases) {
        Image raster, traced;
        if (!draw_both(c.name, Json::array({floor_of(1.0, 0.0), c.light}), Json::object(), c.camera, Json::object(),
                       raster, traced))
            return;
        const Region region{c.name, floor.x0, floor.y0, floor.x1, floor.y1, c.maxMean, c.maxPixel};
        std::string report;
        const std::array<double, 3> lit = average(traced, region);
        CHECK_MESSAGE(lit[0] > 8.0, c.name << ": the light does not reach the floor: " << lit[0]);
        CHECK_MESSAGE(rt_compare::compare(raster, traced, std::vector<Region>{region}, report), report);
        MESSAGE(report);
    }
}

TEST_CASE("rt compare: an emissive surface lights a floor the same when the path tracer samples it as when only "
          "bounces find it") {
    // With lights off the path tracer finds the panel by its bounces alone; with them on it also samples it from the light
    // grid and weights the two, so an emitter counted twice (or lost) shows as another average.
    check_sampled_and_found("emitterweights", Json::array({placed("panel", {0.5, 2.8, 0.0}, {2.0, 0.1, 1.5},
                                                                  {{"mesh", "cube"},
                                                                   {"color", {0, 0, 0, 1}},
                                                                   {"emissive", {1.0, 0.8, 0.6, 1}},
                                                                   {"emissiveStrength", 3.0}})}));
}

TEST_CASE("rt compare: instances of one emissive mesh past the light grid's cap keep their light") {
    // 1080 instances too small to see, nearer to the camera than the 20 that light the floor: the grid keeps 1024 emitters,
    // the nearest, so none of the 20 is sampled.
    const Json foliage =
        entity("foliage",
               {{"Transform", Json::object()},
                {"Foliage",
                 {{"meshes", {"assets/glow.gltf"}}, {"instances", "assets/glow.foliage"}, {"castShadows", false}}}});
    check_sampled_and_found("emittercap", Json::array({foliage}), [](const rt_compare::Project& project) {
        write_glow(project, "glow", 1);
        std::vector<FoliageInstance> instances;
        for (int i = 0; i < 1080; ++i) {
            FoliageInstance speck;
            speck.position = {float(i % 40) * 0.01f, 0.01f, 2.0f + float(i / 40) * 0.01f};
            speck.scale = 0.001f;
            instances.push_back(speck);
        }
        for (int i = 0; i < 20; ++i) {
            FoliageInstance big;
            big.position = {float(i % 5) * 1.1f - 2.2f, 1.8f, -2.0f - float(i / 5) * 0.9f};
            big.scale = 0.8f;
            instances.push_back(big);
        }
        const auto bytes = encode_foliage(instances, 1);
        REQUIRE(bytes.ok());
        std::ofstream(project.dir / "assets" / "glow.foliage", std::ios::binary | std::ios::trunc)
            .write(reinterpret_cast<const char*>(bytes.value().data()), std::streamsize(bytes.value().size()));
    });
}

TEST_CASE("rt compare: a voxel chunk whose colours are not all under the light grid's cap keeps their light") {
    // Green on top and red underneath, which is what lights the floor: with 1023 glows nearer to the camera the grid's
    // 1024 take one colour of the chunk, the first of the palette, and leave the other.
    const Json foliage =
        entity("foliage",
               {{"Transform", Json::object()},
                {"Foliage",
                 {{"meshes", {"assets/glow.gltf"}}, {"instances", "assets/glow.foliage"}, {"castShadows", false}}}});
    const Json slab = entity("slab", {{"Transform", {{"position", {-1.0, 2.6, -1.5}}}},
                                      {"VoxelVolume", {{"document", "assets/glow.voxel.json"}}}});
    check_sampled_and_found("emittersplit", Json::array({foliage, slab}), [](const rt_compare::Project& project) {
        write_voxels(project, [](VoxelGrid& grid) {
            for (int x = 0; x < 20; ++x)
                for (int z = 0; z < 15; ++z) {
                    grid.set(x, 0, z, 2);
                    grid.set(x, 1, z, 3);
                    grid.set(x, 2, z, 1);
                }
        });
        write_glow(project, "glow", 1);
        std::vector<FoliageInstance> instances;
        for (int i = 0; i < 1023; ++i) {
            FoliageInstance speck;
            speck.position = {float(i % 40) * 0.01f - 0.2f, 2.9f, 2.8f + float(i / 40) * 0.01f};
            speck.scale = 0.001f;
            instances.push_back(speck);
        }
        const auto bytes = encode_foliage(instances, 1);
        REQUIRE(bytes.ok());
        std::ofstream(project.dir / "assets" / "glow.foliage", std::ios::binary | std::ios::trunc)
            .write(reinterpret_cast<const char*>(bytes.value().data()), std::streamsize(bytes.value().size()));
    });
}

TEST_CASE("rt compare: a voxel chunk drawn by a MeshRenderer that glows itself keeps its light") {
    // The black cells give off the MeshRenderer's own light and are in none of the palette's colours (one green cell is).
    // The volume stays under the floor; the MeshRenderer that names its chunk is the slab above it.
    const Json volume = entity("volume", {{"Transform", {{"position", {0.0, -5.0, 0.0}}}},
                                          {"VoxelVolume", {{"document", "assets/glow.voxel.json"}}}});
    const Json copy = placed("copy", {-1.0, 2.6, -1.5}, {1.0, 1.0, 1.0},
                             {{"mesh", "cube"}, {"emissive", {1, 1, 1, 1}}, {"emissiveStrength", 2.0}});
    check_sampled_and_found(
        "emittervoxelown", Json::array({volume, copy}),
        [](const rt_compare::Project& project) {
            write_voxels(project, [](VoxelGrid& grid) {
                for (int x = 0; x < 20; ++x)
                    for (int z = 0; z < 15; ++z) grid.set(x, 0, z, 3);
                grid.set(10, 1, 7, 2);
            });
        },
        [](World& world) {
            VoxelVolume& v = *world.get<VoxelVolume>(world.find("volume"));
            voxel_volume_ensure_built(v);
            world.get<MeshRenderer>(world.find("copy"))->mesh =
                "voxel:" + std::to_string(voxel_volume_info(v).id) + ":0:0:o";
        });
}

TEST_CASE("rt compare: a morphed emissive surface lights a floor the same sampled or found") {
    // The morph moves the panel 0.7 down from the base shape, whose triangles are all the light grid could sample.
    const Json panel = entity("panel", {{"Transform", {{"position", {0.5, 2.8, 0.0}}, {"scale", {2.0, 1.0, 1.5}}}},
                                        {"MeshRenderer", {{"mesh", "assets/glow.gltf"}, {"emissiveStrength", 3.0}}},
                                        {"MorphWeights", {{"weights", {1.0}}}}});
    check_sampled_and_found("emittermorph", Json::array({panel}), [](const rt_compare::Project& project) {
        write_glow(project, "glow", 4, Vec3{0.0f, -0.7f, 0.0f});
    });
}

TEST_CASE("rt compare: textured emissive meshes of many triangles light a floor the same sampled or found") {
    // A glow in one corner of the texture, on a mesh of 968 triangles (all of them sampled) and on one of 3200 (more than
    // the light grid keeps for an emitter: found by the bounces alone).
    const auto panel = [](const std::string& name, double x) {
        return placed(name, {x, 2.8, 0.0}, {2.0, 1.0, 1.5},
                      {{"mesh", "assets/" + name + ".gltf"}, {"emissiveStrength", 40.0}});
    };
    check_sampled_and_found("emittertextured", Json::array({panel("fine", -0.6), panel("finer", 1.6)}),
                            [](const rt_compare::Project& project) {
                                write_glow(project, "fine", 22, {}, true);
                                write_glow(project, "finer", 40, {}, true);
                            });
}

TEST_CASE("rt compare: emissive surfaces farther than their reach in the light grid keep their light") {
    // 900 squares of 0.2 m, 8 m above the floor: each one's reach in the grid is about 2.5 m, so no cell of the floor lists
    // any of them.
    Json squares = Json::array();
    for (int i = 0; i < 900; ++i)
        squares.push_back(entity(
            "square" + std::to_string(i),
            {{"Transform",
              {{"position", {double(i % 30) * 0.25 - 3.6, 8.0, double(i / 30) * 0.25 - 4.6}},
               {"rotation", {180, 0, 0}},
               {"scale", {0.2, 1.0, 0.2}}}},
             {"MeshRenderer",
              {{"mesh", "plane"}, {"color", {0, 0, 0, 1}}, {"emissive", {1, 1, 1, 1}}, {"emissiveStrength", 2.0}}}}));
    check_sampled_and_found("emitterfar", squares);
}

TEST_CASE("rt compare: a red emissive panel off screen tints a white wall seen in a mirror") {
    // The camera looks at a mirror that fills the view; the white wall it shows stands behind the camera and its only light
    // is the emissive panel beside it, outside what the mirror shows of the measured region. By path tracer the panel is
    // sampled from the wall; by the effects the wall a reflection ray hits takes the panel's light from the ray traced
    // probes (the probes give less of a small emitter's light than the path tracer, and the reflections' composite weighs a
    // mirror seen face on by 0.2, so only the tint is compared, not the amount).
    const auto box = [](const std::string& name, const Json& position, const Json& scale, const Json& renderer) {
        Json mesh = {{"mesh", "cube"}};
        mesh.update(renderer);
        return entity(name, {{"Transform", {{"position", position}, {"scale", scale}}}, {"MeshRenderer", mesh}});
    };
    const Json camera = {{"Transform", {{"position", {0, 2.0, 0}}, {"rotation", {0, 0, 0}}}}};
    const Json probes = {{"size", {14, 4, 8}},     {"spacing", 2.0},    {"raysPerProbe", 128},
                         {"rtProbesPerFrame", 64}, {"hysteresis", 0.8}, {"probesPerFrame", 16}};
    const auto scene = [&](const Json& emissive) {
        return Json::array(
            {box("mirror", {0, 2, -3}, {9, 5, 0.1},
                 {{"color", {0.95, 0.95, 0.95, 1}}, {"metallic", 1.0}, {"roughness", 0.0}}),
             box("wall", {0, 2, 5}, {22, 8, 0.2}, {{"color", {0.85, 0.85, 0.85, 1}}, {"roughness", 1.0}}),
             box("panel", {6.5, 2, 3.6}, {0.2, 3, 2},
                 {{"color", {0, 0, 0, 1}}, {"emissive", emissive}, {"emissiveStrength", 4.0}}),
             entity("probes", {{"Transform", {{"position", {0, 2, 1}}}}, {"RealtimeGI", probes}})});
    };
    const Region wall{"wall", 0.60f, 0.30f, 0.75f, 0.70f, 0, 0};
    const Json effects = {{"reflections", true}, {"gi", "probes"}};
    Json flat = effects;
    flat["surfaces"] = "flat";
    Image dark, darkTraced, red, redTraced, plain, plainTraced;
    if (!draw_both("mirrordark", scene({0, 0, 0, 1}), Json::object(), camera, effects, dark, darkTraced, 60)) return;
    if (!draw_both("mirrorred", scene({1, 0, 0, 1}), Json::object(), camera, effects, red, redTraced, 60)) return;
    if (!draw_both("mirrorflat", scene({1, 0, 0, 1}), Json::object(), camera, flat, plain, plainTraced, 60)) return;
    const std::array<double, 3> off = average(dark, wall), on = average(red, wall), traced = average(redTraced, wall);
    MESSAGE("the wall in the mirror (red, green): panel off " << off[0] << " " << off[1] << ", on " << on[0] << " "
                                                              << on[1] << ", flat surfaces " << average(plain, wall)[0]
                                                              << ", path tracer " << traced[0] << " " << traced[1]);
    CHECK(off[0] < 1.0);
    CHECK(on[0] > 3.0);
    CHECK(on[1] < 1.0);
    CHECK(traced[0] > 30.0);
    CHECK(traced[1] < 1.0);
    // Flat surfaces stay as they were: no probe light at a hit, so the wall is black.
    CHECK(average(plain, wall)[0] < 1.0);
}

TEST_CASE("rt compare: a glowing surface beside a lamp adds no noise to what a mirror shows") {
    // The wall the mirror shows is lit by one lamp; a small bright cube off the measured region is an emitter of the light
    // grid. At a reflection's hit only lamps are lights, so one ray still evaluates the one lamp: the same picture frame
    // after frame, and the one without the cube.
    const Json camera = {{"Transform", {{"position", {0, 2.0, 0}}, {"rotation", {0, 0, 0}}}}};
    const Json mirror =
        placed("mirror", {0, 2, -3}, {9, 5, 0.1},
               {{"mesh", "cube"}, {"color", {0.95, 0.95, 0.95, 1}}, {"metallic", 1.0}, {"roughness", 0.0}});
    const Json wall = placed("wall", {0, 2, 5}, {22, 8, 0.2},
                             {{"mesh", "cube"}, {"color", {0.85, 0.85, 0.85, 1}}, {"roughness", 1.0}});
    const Json lamp = entity("lamp", {{"Transform", {{"position", {3.0, 2.0, 3.0}}}},
                                      {"Light", {{"type", "point"}, {"intensity", 3.0}, {"range", 12.0}}}});
    const Json bulb =
        placed("bulb", {-5.0, 2.0, 4.0}, {0.4, 0.4, 0.4},
               {{"mesh", "cube"}, {"color", {0, 0, 0, 1}}, {"emissive", {1, 1, 1, 1}}, {"emissiveStrength", 50.0}});
    const auto draw = [&](const std::string& name, const Json& entities, Image& first, Image& second) {
        rt_compare::Project project(name, 160, 90);
        write_scene(project, entities, Json::object(), camera);
        Engine e;
        std::string err;
        REQUIRE_MESSAGE(e.init(project.config(), nullptr, &err), err);
        if (!e.ray_tracing_status().value("supported", false)) {
            MESSAGE("skipped: this machine's device cannot trace rays");
            e.shutdown();
            return false;
        }
        const CommandResult set = e.commands().call("render.ray_tracing", {{"enabled", true},
                                                                           {"shadows", "off"},
                                                                           {"ao", false},
                                                                           {"reflections", true},
                                                                           {"translucency", false},
                                                                           {"gi", "off"}});
        REQUIRE_MESSAGE(set.ok, set.error.dump());
        REQUIRE_MESSAGE(rt_compare::picture(e, 60, first, err), err);
        REQUIRE_MESSAGE(rt_compare::picture(e, 1, second, err), err);
        e.shutdown();
        return true;
    };
    Image with, next, without, unused;
    if (!draw("bulbmirror", Json::array({mirror, wall, lamp, bulb}), with, next)) return;
    if (!draw("lampmirror", Json::array({mirror, wall, lamp}), without, unused)) return;
    const Region seen{"wall", 0.60f, 0.30f, 0.75f, 0.70f, 0.05, 0.05};
    CHECK(average(without, seen)[0] > 8.0);
    std::string report;
    CHECK_MESSAGE(rt_compare::compare(next, with, std::vector<Region>{seen}, report), report);
    CHECK_MESSAGE(rt_compare::compare(with, without, std::vector<Region>{seen}, report), report);
    MESSAGE(report);
}

TEST_CASE(
    "rt compare: the sky lights a floor the same by raster and by path tracer, environment map and physical sky") {
    // A 64x32 environment: red on one quarter of the horizon's circle, dim blue elsewhere, black under the horizon.
    const auto write_environment = [](const rt_compare::Project& project) {
        std::ofstream out(project.dir / "assets" / "env.hdr", std::ios::binary | std::ios::trunc);
        out << "#?RADIANCE\nFORMAT=32-bit_rle_rgbe\n\n-Y 32 +X 64\n";
        for (int y = 0; y < 32; ++y)
            for (int x = 0; x < 64; ++x) {
                const unsigned char red[4] = {192, 8, 8, 130};    // 3.0, 0.125, 0.125
                const unsigned char blue[4] = {16, 32, 96, 128};  // 0.06, 0.125, 0.375
                const unsigned char black[4] = {0, 0, 0, 0};
                const unsigned char* texel = y >= 16 ? black : x < 16 ? red : blue;
                out.write(reinterpret_cast<const char*>(texel), 4);
            }
    };
    struct Case {
        std::string name;
        Json settings;
        Json light;
        double maxMean, maxPixel;
    };
    const Json sun = light({{"rotation", {-50, 40, 0}}}, {{"type", "directional"}, {"intensity", 0.8}});
    const std::vector<Case> cases{
        {"environment", {{"environmentMap", "assets/env.hdr"}}, Json(), 8, 10},
        {"turned",
         {{"environmentMap", "assets/env.hdr"}, {"environmentRotation", 135.0}, {"environmentIntensity", 1.6}},
         Json(),
         8,
         10},
        {"physical", {{"skyModel", "physical"}}, sun, 8, 10},
    };
    const Region floor{"floor", 0.15f, 0.45f, 0.85f, 0.95f, 0, 0};
    for (const Case& c : cases) {
        Json entities = Json::array({floor_of(1.0, 0.0)});
        if (!c.light.is_null()) entities.push_back(c.light);
        Image raster, traced;
        if (!draw_both(c.name, entities, c.settings, Json::object(), Json::object(), raster, traced, 8,
                       write_environment))
            return;
        const Region region{c.name.c_str(), floor.x0, floor.y0, floor.x1, floor.y1, c.maxMean, c.maxPixel};
        const std::array<double, 3> a = average(raster, region), b = average(traced, region);
        MESSAGE(c.name << " floor: raster " << a[0] << " " << a[1] << " " << a[2] << ", path tracer " << b[0] << " "
                       << b[1] << " " << b[2]);
        CHECK_MESSAGE(b[2] > 8.0, c.name << ": the sky does not light the floor");
        std::string report;
        CHECK_MESSAGE(rt_compare::compare(raster, traced, std::vector<Region>{region}, report), report);
        MESSAGE(report);
    }
}
