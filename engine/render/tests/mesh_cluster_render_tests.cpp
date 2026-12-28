// render.meshClusters (M129.3a): the GPU chooses, culls and draws the clusters of a model's .fclu file. The pictures are
// compared with those of the whole mesh, and the lists with the reference choice of the CPU (clusters::choose_clusters).

#include <doctest.h>

#include <algorithm>
#include <array>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <numbers>
#include <string>
#include <thread>
#include <vector>

#include "fa/core/image.h"
#include "fa/scene/mesh_cluster_file.h"
#include "fa/scene/mesh_cluster_model.h"
#include "fa/scene/mesh_clusters.h"
#include "gpu/recording_device.h"
#include "render_internal.h"
#include "renderer_clusters.h"
#include "renderer_gpu_scene.h"
#include "renderer_test_access.h"
#include "test_util.h"

using namespace fa;
using namespace fa::test;

namespace {

constexpr float kHalfTurn = std::numbers::pi_v<float>;

// A closed bumpy sphere of radius about 1 as a glTF with rings x sectors quads.
struct Shape {
    int rings = 96, sectors = 192;
    float bump = 0.05f;
    bool doubleSided = false;
    bool twoParts = false;  // the lower half has a material of its own: a clip mask, both faces
    bool attributes = false;  // tangents, vertex colours and a normal map on the upper half
};

void write_textures() {
    Image mask;
    mask.width = mask.height = 64;
    mask.rgba.assign(64 * 64 * 4, 255);
    Image normals = mask;
    for (int y = 0; y < 64; ++y)
        for (int x = 0; x < 64; ++x) {
            const std::size_t at = std::size_t(y * 64 + x) * 4;
            mask.rgba[at] = 90;
            mask.rgba[at + 1] = 180;
            mask.rgba[at + 3] = ((x / 8 + y / 8) % 2) ? 255 : 0;
            const float a = float(x) / 64.0f * 4.0f * kHalfTurn;
            normals.rgba[at] = std::uint8_t(128.0f + 90.0f * std::sin(a));
            normals.rgba[at + 1] = 128;
            normals.rgba[at + 2] = 220;
        }
    REQUIRE(save_png(mask, "assets/mc_mask.png").ok());
    REQUIRE(save_png(normals, "assets/mc_normal.png").ok());
}

// Writes assets/<name>.gltf and its cluster file in the project's cache; returns the asset's path.
std::string write_model(const std::string& name, const Shape& shape, bool clusters = true) {
    std::vector<float> pos, nrm, uv, tan, col;
    std::vector<std::uint32_t> upper, lower;
    for (int r = 0; r <= shape.rings; ++r) {
        const float v = float(r) / float(shape.rings), phi = v * kHalfTurn;
        for (int s = 0; s <= shape.sectors; ++s) {
            const float u = float(s) / float(shape.sectors);
            // The seam and the poles repeat their positions exactly: the surface is closed.
            const float theta = float(s % shape.sectors) / float(shape.sectors) * 2.0f * kHalfTurn;
            const float ring = (r == 0 || r == shape.rings) ? 0.0f : std::sin(phi);
            const float radius = 1.0f + shape.bump * std::sin(9.0f * theta) * std::sin(7.0f * phi) * ring;
            const Vec3 n{ring * std::cos(theta), std::cos(phi), -ring * std::sin(theta)};
            pos.insert(pos.end(), {n.x * radius, n.y * radius, n.z * radius});
            nrm.insert(nrm.end(), {n.x, n.y, n.z});
            uv.insert(uv.end(), {u * 4.0f, v * 2.0f});
            tan.insert(tan.end(), {-std::sin(theta), 0.0f, -std::cos(theta), 1.0f});
            col.insert(col.end(), {0.5f + 0.5f * u, 0.7f, 1.0f - 0.5f * v, 1.0f});
        }
    }
    const std::uint32_t row = std::uint32_t(shape.sectors) + 1;
    for (int r = 0; r < shape.rings; ++r)
        for (int s = 0; s < shape.sectors; ++s) {
            const std::uint32_t a = std::uint32_t(r) * row + std::uint32_t(s), b = a + row;
            auto& out = shape.twoParts && r >= shape.rings / 2 ? lower : upper;
            if (r > 0) out.insert(out.end(), {a, b, a + 1});
            if (r + 1 < shape.rings) out.insert(out.end(), {a + 1, b, b + 1});
        }

    std::string bin;
    Json views = Json::array(), accessors = Json::array();
    const auto add = [&](const void* data, std::size_t bytes, int componentType, std::size_t count, const char* type) {
        views.push_back(Json{{"buffer", 0}, {"byteOffset", bin.size()}, {"byteLength", bytes}});
        accessors.push_back(
            Json{{"bufferView", views.size() - 1}, {"componentType", componentType}, {"count", count}, {"type", type}});
        bin.append(static_cast<const char*>(data), bytes);
        return int(accessors.size()) - 1;
    };
    const std::size_t vertices = pos.size() / 3;
    const float reach = 1.0f + shape.bump;
    Json attributes{{"POSITION", add(pos.data(), pos.size() * 4, 5126, vertices, "VEC3")}};
    accessors[0]["min"] = {-reach, -reach, -reach};
    accessors[0]["max"] = {reach, reach, reach};
    attributes["NORMAL"] = add(nrm.data(), nrm.size() * 4, 5126, vertices, "VEC3");
    attributes["TEXCOORD_0"] = add(uv.data(), uv.size() * 4, 5126, vertices, "VEC2");
    if (shape.attributes) {
        attributes["TANGENT"] = add(tan.data(), tan.size() * 4, 5126, vertices, "VEC4");
        attributes["COLOR_0"] = add(col.data(), col.size() * 4, 5126, vertices, "VEC4");
    }
    Json first{{"pbrMetallicRoughness",
                Json{{"baseColorFactor", {0.3, 0.8, 0.4, 1}}, {"metallicFactor", 0.1}, {"roughnessFactor", 0.6}}},
               {"doubleSided", shape.doubleSided}};
    Json materials = Json::array(), primitives = Json::array();
    Json images = Json::array(), textures = Json::array();
    if (shape.attributes || shape.twoParts) {
        write_textures();
        images = {Json{{"uri", "mc_normal.png"}}, Json{{"uri", "mc_mask.png"}}};
        textures = {Json{{"source", 0}}, Json{{"source", 1}}};
    }
    if (shape.attributes) first["normalTexture"] = Json{{"index", 0}};
    materials.push_back(first);
    primitives.push_back(Json{{"attributes", attributes},
                              {"indices", add(upper.data(), upper.size() * 4, 5125, upper.size(), "SCALAR")},
                              {"material", 0}});
    if (shape.twoParts) {
        materials.push_back(Json{{"pbrMetallicRoughness", Json{{"baseColorTexture", Json{{"index", 1}}}}},
                                 {"alphaMode", "MASK"},
                                 {"alphaCutoff", 0.5},
                                 {"doubleSided", true}});
        primitives.push_back(Json{{"attributes", attributes},
                                  {"indices", add(lower.data(), lower.size() * 4, 5125, lower.size(), "SCALAR")},
                                  {"material", 1}});
    }
    Json gltf{{"asset", Json{{"version", "2.0"}}},
              {"scene", 0},
              {"scenes", Json::array({Json{{"nodes", {0}}}})},
              {"nodes", Json::array({Json{{"mesh", 0}}})},
              {"materials", materials},
              {"meshes", Json::array({Json{{"primitives", primitives}}})},
              {"buffers", Json::array({Json{{"byteLength", bin.size()}, {"uri", name + ".bin"}}})},
              {"bufferViews", views},
              {"accessors", accessors}};
    if (!images.empty()) {
        gltf["images"] = images;
        gltf["textures"] = textures;
    }
    const std::string path = "assets/" + name + ".gltf";
    REQUIRE(fs::write_text("assets/" + name + ".bin", bin).ok());
    REQUIRE(fs::write_text(path, gltf.dump()).ok());
    if (clusters) {
        auto made = clusters::cluster_model(path, clusters::Mode::On, ImportLimits{});
        REQUIRE_MESSAGE(made.ok(), (made.ok() ? "" : made.error().message));
        REQUIRE_MESSAGE(!made->file.empty(), made->why);
    }
    return path;
}

// The renderer is every test's: as it was when the test ends.
struct ClustersOff {
    ~ClustersOff() {
        gfx().renderer.set_mesh_clusters(false, 1.0f);
        gfx().renderer.set_gpu_driven(false);
        gfx().renderer.clear_asset_cache();
    }
};

bool able(Gfx& g) {
    const gpu::Features features = RendererTestAccess::device(g.renderer)->features();
    if (features.compute && features.drawIndirect) return true;
    MESSAGE("no compute or indirect draws here: meshes are drawn whole");
    return false;
}

Entity add_mesh(World& w, const std::string& mesh, Vec3 pos, float scale = 1.0f) {
    Entity e = make(w, "m", pos);
    w.get<Transform>(e)->scale = {scale, scale, scale};
    auto& m = w.add<MeshRenderer>(e);
    m.mesh = mesh;
    m.color = Color::white();
    return e;
}

Entity add_camera(World& w, Vec3 pos) {
    Entity cam = make(w, "cam", pos);
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 50;
    c.clearColor = Color{1, 0, 1, 1};
    w.settings().ambientLight = Color{0.3f, 0.3f, 0.35f, 1};
    return cam;
}

void add_sun(World& w, Vec3 rotation = {-40, 30, 0}) {
    Entity sun = make(w, "sun", {0, 8, 0});
    w.get<Transform>(sun)->rotation = rotation;
    auto& l = w.add<Light>(sun);
    l.type = LightType::Directional;
    l.castShadows = true;
}

Image frames(Gfx& g, World& w, int n = 3) {
    Image img;
    for (int i = 0; i < n; ++i) img = g.render(w);
    return img;
}

// The picture with the clusters, once the models' are on the GPU (read and decoded on a job thread).
Image clustered(Gfx& g, World& w, float pixelError = 1.0f) {
    g.renderer.set_gpu_driven(true);
    g.renderer.set_mesh_clusters(true, pixelError);
    Image img;
    for (int i = 0; i < 3000; ++i) {
        img = g.render(w);
        if (g.renderer.stats().clusterInstances > 0) return frames(g, w, 6);
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
    }
    FAIL("the clusters never arrived");
    return img;
}

Image whole(Gfx& g, World& w) {
    g.renderer.set_gpu_driven(true);
    g.renderer.set_mesh_clusters(false, 1.0f);
    return frames(g, w, 6);
}

bool magenta(const Image& img, int x, int y) {
    const std::uint8_t* p = &img.rgba[std::size_t(y * img.width + x) * 4];
    return p[0] > 240 && p[1] < 15 && p[2] > 240;
}

// Background pixels of `got` where `want` shows the mesh with its eight neighbours: a hole or a crack.
int holes(const Image& want, const Image& got) {
    int n = 0;
    for (int y = 1; y + 1 < want.height; ++y)
        for (int x = 1; x + 1 < want.width; ++x) {
            if (!magenta(got, x, y)) continue;
            bool inside = true;
            for (int dy = -1; dy <= 1; ++dy)
                for (int dx = -1; dx <= 1; ++dx) inside = inside && !magenta(want, x + dx, y + dy);
            n += inside ? 1 : 0;
        }
    return n;
}

// Pixels of `got` whose colour is not within `tolerance` (of 255) of any pixel of `want` at most one pixel away.
int off_pixels(const Image& want, const Image& got, int tolerance) {
    int n = 0;
    for (int y = 0; y < got.height; ++y)
        for (int x = 0; x < got.width; ++x) {
            const std::uint8_t* p = &got.rgba[std::size_t(y * got.width + x) * 4];
            bool near1 = false;
            for (int dy = -1; dy <= 1 && !near1; ++dy)
                for (int dx = -1; dx <= 1 && !near1; ++dx) {
                    const int u = std::clamp(x + dx, 0, got.width - 1), v = std::clamp(y + dy, 0, got.height - 1);
                    const std::uint8_t* q = &want.rgba[std::size_t(v * want.width + u) * 4];
                    near1 = std::abs(p[0] - q[0]) <= tolerance && std::abs(p[1] - q[1]) <= tolerance &&
                            std::abs(p[2] - q[2]) <= tolerance;
                }
            n += near1 ? 0 : 1;
        }
    return n;
}

int covered(const Image& img) {
    int n = 0;
    for (int y = 0; y < img.height; ++y)
        for (int x = 0; x < img.width; ++x) n += magenta(img, x, y) ? 0 : 1;
    return n;
}

struct Recorded {
    Renderer renderer;
    gpu::RecordingDevice* dev = nullptr;
    Recorded() {
        gpu::DeviceInit init;
        auto made = gpu::make_device(gpu::Backend::Recording, init);
        REQUIRE_MESSAGE(made.ok(), (made.ok() ? "" : made.error().message));
        dev = dynamic_cast<gpu::RecordingDevice*>(made.value().get());
        REQUIRE(dev);
        RendererDeviceAccess::set_next_device(std::move(made.value()));
        RendererDesc d;
        d.designWidth = 160;
        d.designHeight = 96;
        d.headless = true;
        d.backend = GpuBackend::Recording;
        std::string error;
        const bool ok = renderer.init(d, gfx().gpu.environment(), &error);
        RendererDeviceAccess::set_next_device(nullptr);
        REQUIRE_MESSAGE(ok, error);
    }
    ~Recorded() { renderer.shutdown(); }
    void frame(World& w) {
        renderer.update(w);
        renderer.begin_frame();
        renderer.render_world(w, 0.0f);
        renderer.end_frame();
    }
    void until_clustered(World& w) {
        for (int i = 0; i < 3000; ++i) {
            frame(w);
            if (renderer.stats().clusterInstances > 0) return;
            std::this_thread::sleep_for(std::chrono::milliseconds(2));
        }
        FAIL("the clusters never arrived");
    }
    int count(gpu::CommandKind kind) const {
        int n = 0;
        for (const gpu::RecordedCommand& c : dev->commands()) n += c.kind == kind ? 1 : 0;
        return n;
    }
    long long written() const {
        long long bytes = 0;
        for (const gpu::RecordedCommand& c : dev->commands())
            if (c.kind == gpu::CommandKind::WriteBuffer) bytes += c.args[0];
        return bytes;
    }
};

}  // namespace

TEST_CASE("mesh clusters: a dolly from 1 to 500 m shows no crack, and the far mesh is drawn with few triangles") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!able(g)) return;
    const ClustersOff restore;
    g.renderer.clear_asset_cache();
    Shape shape;
    shape.rings = 192;
    shape.sectors = 384;
    const std::string mesh = write_model("mc_dolly", shape);
    World w;
    const Entity cam = add_camera(w, {0, 0, 3});
    add_sun(w);
    add_mesh(w, mesh, {0, 0, 0});
    clustered(g, w);
    long long nearTriangles = 0, farTriangles = 0;
    int worstOff = 0;
    for (const float distance : {2.4f, 3.0f, 4.0f, 6.0f, 9.0f, 14.0f, 22.0f, 40.0f, 90.0f, 200.0f, 500.0f}) {
        w.get<Transform>(cam)->position = {0, 0, distance};
        const Image want = whole(g, w);
        const Image got = clustered(g, w);
        CAPTURE(distance);
        CHECK(holes(want, got) == 0);
        worstOff = std::max(worstOff, off_pixels(want, got, 40));
        CHECK(off_pixels(want, got, 40) <= 4 + covered(want) / 100);
        if (distance == 2.4f) nearTriangles = g.renderer.stats().clusterTriangles;
        if (distance == 500.0f) farTriangles = g.renderer.stats().clusterTriangles;
    }
    MESSAGE("triangles of the camera's cut: " << nearTriangles << " at 2.4 m, " << farTriangles
                                              << " at 500 m; most pixels off: " << worstOff);
    CHECK(nearTriangles > 0);
    CHECK(farTriangles * 8 < nearTriangles);
    // Inside the near plane of the camera's dolly: at 1 m the surface fills the screen.
    w.get<Transform>(cam)->position = {0, 0, 1.2f};
    const Image got = clustered(g, w);
    CHECK(covered(got) == got.width * got.height);
}

TEST_CASE("mesh clusters: clip, both faces, a mirrored instance, a normal map, vertex colours and two materials") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!able(g)) return;
    const ClustersOff restore;
    g.renderer.clear_asset_cache();
    Shape shape;
    shape.twoParts = true;
    shape.attributes = true;
    const std::string mesh = write_model("mc_mixed", shape);
    World w;
    const Entity cam = add_camera(w, {0, 0.4f, 4.6f});
    add_sun(w, {-12, 40, 0});  // low: a caster's cut coarser than its receiver's would stripe it
    add_mesh(w, mesh, {-1.3f, 0, 0});
    const Entity mirrored = add_mesh(w, mesh, {1.3f, 0, 0});
    w.get<Transform>(mirrored)->scale = {-1.0f, 1.0f, 1.0f};
    w.get<Transform>(mirrored)->rotation = {0, 35, 0};
    const Image want = whole(g, w);
    // A thousandth of a pixel: the finest clusters, so what differs is how they are drawn.
    const Image finest = clustered(g, w, 0.001f);
    CHECK(g.renderer.stats().clusterInstances == 2);
    CHECK(holes(want, finest) == 0);
    CHECK(off_pixels(want, finest, 12) <= covered(want) / 200);
    const Image allowed = clustered(g, w, 1.0f);
    CHECK(holes(want, allowed) <= 2);  // the mask's own holes may move by a pixel
    CHECK(off_pixels(want, allowed, 48) <= covered(want) / 33);
    MESSAGE("pixels off: finest " << off_pixels(want, finest, 12) << ", 1 px " << off_pixels(want, allowed, 48)
                                  << " of " << covered(want));
    // The same scene captured twice gives the same picture.
    const Image again = frames(g, w, 1);
    CHECK(diff_images(allowed, again, 0.0f).maxError == 0.0);
    // Far away under the same low sun: coarse casters and receivers, no stripes and nothing detached.
    w.get<Transform>(cam)->position = {0, 1.2f, 14};
    const Image farWant = whole(g, w);
    const Image farGot = clustered(g, w, 1.0f);
    MESSAGE("pixels off far away: " << off_pixels(farWant, farGot, 48) << " of " << covered(farWant));
    CHECK(off_pixels(farWant, farGot, 48) <= covered(farWant) / 20);
}

TEST_CASE("mesh clusters: the GPU lists the clusters the CPU rule chooses, for twenty views") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!able(g)) return;
    const ClustersOff restore;
    g.renderer.clear_asset_cache();
    Shape shape;
    shape.doubleSided = true;  // no normal cone test
    const std::string mesh = write_model("mc_lists", shape);

    // The file's clusters in the order the GPU keeps them: by level, keeping the file's order within one.
    const auto made = clusters::cluster_model(mesh, clusters::Mode::On, ImportLimits{}, {}, clusters::Make::Cached);
    REQUIRE(made.ok());
    const std::string file = made->file;
    const clusters::Reader read = [&](std::uint64_t offset, std::uint64_t n) { return fs::read_range(file, offset, n); };
    const auto info = clusters::read_cluster_info(read, std::uint64_t(fs::file_size(file)), file);
    REQUIRE(info.ok());
    std::vector<std::uint32_t> order;
    for (std::uint32_t level = 0; level < 64; ++level)
        for (std::uint32_t i = 0; i < info->clusters.size(); ++i) {
            const std::int32_t group = info->clusters[i].group;
            if ((group < 0 ? 0u : info->groups[std::size_t(group)].level) == level) order.push_back(i);
        }
    REQUIRE(order.size() == info->clusters.size());

    World w;
    w.settings().occlusionMode = OcclusionMode::Cpu;  // no depth pyramid: the mesh would hide its own back
    const Entity cam = add_camera(w, {0, 0, 4});
    add_mesh(w, mesh, {0, 0, 0});
    clustered(g, w);
    int differing = 0;
    std::size_t fewest = order.size(), most = 0;
    for (int view = 0; view < 20; ++view) {
        const float distance = 3.5f * std::pow(1.27f, float(view));
        const float yaw = float(view) * 37.0f, pitch = float(view % 5) * 11.0f - 22.0f;
        const float cy = std::cos(yaw * kHalfTurn / 180), sy = std::sin(yaw * kHalfTurn / 180);
        const float cp = std::cos(pitch * kHalfTurn / 180), sp = std::sin(pitch * kHalfTurn / 180);
        const Vec3 eye{distance * sy * cp, distance * -sp, distance * cy * cp};
        w.get<Transform>(cam)->position = eye;
        w.get<Transform>(cam)->rotation = {pitch, yaw, 0};
        frames(g, w, 2);
        std::vector<std::vector<std::array<std::uint32_t, 2>>> parts;
        REQUIRE(RendererTestAccess::gpu_scene(g.renderer)->read_cluster_list(*RendererTestAccess::gpu(g.renderer),
                                                                             parts));
        REQUIRE(parts.size() == 1);
        std::vector<std::uint32_t> got;
        for (const auto& pair : parts[0]) {
            REQUIRE(pair[1] < order.size());
            got.push_back(order[pair[1]]);
        }
        std::sort(got.begin(), got.end());
        clusters::View reference;
        reference.eye = eye;
        reference.pixelsPerUnit = 180.0f / (2.0f * std::tan(25.0f * kHalfTurn / 180.0f));
        reference.nearDistance = 0.1f;
        const auto want = clusters::choose_clusters(info->clusters, info->groups, reference, 1.0f);
        CAPTURE(view);
        CAPTURE(distance);
        CHECK(got == want);
        differing += got == want ? 0 : 1;
        fewest = std::min(fewest, got.size());
        most = std::max(most, got.size());
    }
    MESSAGE("views that differ: " << differing << "; clusters listed from " << fewest << " to " << most << " of "
                                  << order.size());
    CHECK(fewest * 4 < most);  // the views do ask for different detail
}

TEST_CASE("mesh clusters: a camera cut with occlusion on has no hole in its first frame") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!able(g)) return;
    const ClustersOff restore;
    g.renderer.clear_asset_cache();
    const std::string mesh = write_model("mc_cut", Shape{});
    World w;
    w.settings().occlusionMode = OcclusionMode::Gpu;
    const Entity cam = add_camera(w, {0, 0, 5});
    add_sun(w);
    add_mesh(w, mesh, {0, 0, 0}, 1.6f);
    add_mesh(w, mesh, {0, 0, -4}, 1.0f);  // hidden by the first one
    for (int i = 0; i < 3; ++i) add_mesh(w, mesh, {float(i - 1) * 2.5f, 0, -30}, 1.0f);
    clustered(g, w);
    w.get<Transform>(cam)->position = {0, 0, -40};
    w.get<Transform>(cam)->rotation = {0, 180, 0};
    const Image want = whole(g, w);
    w.get<Transform>(cam)->position = {0, 0, 5};
    w.get<Transform>(cam)->rotation = {0, 0, 0};
    clustered(g, w);
    w.get<Transform>(cam)->position = {0, 0, -40};
    w.get<Transform>(cam)->rotation = {0, 180, 0};
    const Image first = frames(g, w, 1);
    CHECK(covered(want) > 100);
    CHECK(holes(want, first) == 0);
}

TEST_CASE("mesh clusters: a list that does not fit draws the coarsest clusters, with no hole") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!able(g)) return;
    const ClustersOff restore;
    g.renderer.clear_asset_cache();
    const std::string mesh = write_model("mc_full", Shape{});
    World w;
    add_camera(w, {0, 0, 4});
    add_sun(w);
    add_mesh(w, mesh, {-1.1f, 0, 0});
    add_mesh(w, mesh, {1.1f, 0, 0});
    const Image want = whole(g, w);
    RendererTestAccess::gpu_scene(g.renderer)->set_cluster_list_cap(8);
    const Image got = clustered(g, w, 0.001f);
    RendererTestAccess::gpu_scene(g.renderer)->set_cluster_list_cap(render::kClusterListCap);
    CHECK(g.renderer.stats().clusterFallbacks > 0);
    CHECK(covered(got) > covered(want) * 9 / 10);
    CHECK(holes(want, got) == 0);
}

TEST_CASE("mesh clusters: a damaged file leaves the whole mesh") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!able(g)) return;
    const ClustersOff restore;
    g.renderer.clear_asset_cache();
    Shape shape;
    shape.rings = 48;
    shape.sectors = 96;
    const std::string mesh = write_model("mc_damaged", shape, false);
    REQUIRE(fs::write_text(mesh + ".fclu", "not a cluster file, but long enough to be read as the header of one").ok());
    World w;
    add_camera(w, {0, 0, 4});
    add_mesh(w, mesh, {0, 0, 0});
    const Image want = whole(g, w);
    g.renderer.set_mesh_clusters(true, 1.0f);
    Image got;
    for (int i = 0; i < 40; ++i) {
        got = g.render(w);
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
    }
    CHECK(g.renderer.stats().clusterInstances == 0);
    CHECK(g.renderer.stats().clusterBytes == 0);
    CHECK(diff_images(want, got, 0.0f).maxError == 0.0);
}

TEST_CASE("mesh clusters: adding and removing instances every frame does not grow their memory") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!able(g)) return;
    const ClustersOff restore;
    g.renderer.clear_asset_cache();
    Shape shape;
    shape.rings = 24;
    shape.sectors = 48;
    const std::string mesh = write_model("mc_churn", shape);
    World w;
    add_camera(w, {0, 10, 30});
    add_sun(w);
    std::vector<Entity> live;
    int next = 0;
    const auto add = [&] {
        live.push_back(add_mesh(w, mesh, {float(next % 20) - 10.0f, 0, -float((next / 20) % 20)}, 0.4f));
        ++next;
    };
    for (int i = 0; i < 400; ++i) add();
    clustered(g, w);
    long long bytes = 0;
    for (int frame = 0; frame < 100; ++frame) {
        for (int i = 0; i < 200; ++i) w.destroy(live[std::size_t(i)]);
        live.erase(live.begin(), live.begin() + 200);
        for (int i = 0; i < 200; ++i) add();
        g.render(w);
        if (frame == 20) bytes = g.renderer.stats().clusterBytes;
    }
    CHECK(g.renderer.stats().clusterInstances == 400);
    CHECK(bytes > 0);
    CHECK(g.renderer.stats().clusterBytes == bytes);
}

TEST_CASE("mesh clusters: a still scene uploads nothing again, and every indirect draw is one the device takes") {
    gfx();  // the project of the tests
    Recorded recorded;
    Shape shape;
    shape.rings = 48;
    shape.sectors = 96;
    const std::string mesh = write_model("mc_still", shape);
    World w;
    add_camera(w, {0, 2, 12});
    add_sun(w);
    for (int i = 0; i < 40; ++i) add_mesh(w, mesh, {float(i % 8) * 2.5f - 9.0f, 0, -float(i / 8) * 2.5f});
    add_mesh(w, "cube", {0, -2, 0});

    // Off: what render.gpuDriven alone records.
    recorded.renderer.set_gpu_driven(true);
    for (int i = 0; i < 6; ++i) recorded.frame(w);
    recorded.dev->clear_commands();
    recorded.frame(w);
    const int dispatchesOff = recorded.count(gpu::CommandKind::Dispatch);
    const long long writtenOff = recorded.written();
    CHECK(recorded.renderer.stats().clusterBytes == 0);
    CHECK(recorded.count(gpu::CommandKind::DispatchIndirect) == 0);

    recorded.renderer.set_mesh_clusters(true, 1.0f);
    recorded.until_clustered(w);
    for (int i = 0; i < 6; ++i) recorded.frame(w);
    const long long bytes = recorded.renderer.stats().clusterBytes;
    recorded.dev->clear_commands();
    recorded.frame(w);
    const long long first = recorded.written();
    CHECK(recorded.count(gpu::CommandKind::Dispatch) > dispatchesOff);
    CHECK(recorded.count(gpu::CommandKind::DrawIndexedIndirect) > 0);
    recorded.dev->clear_commands();
    recorded.frame(w);
    CHECK(recorded.written() == first);
    CHECK(first - writtenOff < 4096);  // the counters' zeroes and nothing of the model
    CHECK(recorded.renderer.stats().clusterBytes == bytes);

    recorded.renderer.set_mesh_clusters(false, 1.0f);
    for (int i = 0; i < 6; ++i) recorded.frame(w);
    recorded.dev->clear_commands();
    recorded.frame(w);
    CHECK(recorded.renderer.stats().clusterBytes == 0);
    CHECK(recorded.count(gpu::CommandKind::Dispatch) == dispatchesOff);
    CHECK(recorded.count(gpu::CommandKind::DispatchIndirect) == 0);
    const std::vector<std::string> errors = recorded.dev->errors();
    CHECK_MESSAGE(errors.empty(), (errors.empty() ? "" : errors.front()));
}
