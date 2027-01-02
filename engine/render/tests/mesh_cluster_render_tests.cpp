// render.meshClusters (M129.3a): the GPU chooses, culls and draws the clusters of a model's .fclu file. The pictures are
// compared with those of the whole mesh, and the lists with the reference choice of the CPU (clusters::choose_clusters).

#include <doctest.h>

#include <algorithm>
#include <array>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <functional>
#include <iterator>
#include <map>
#include <numbers>
#include <random>
#include <string>
#include <system_error>
#include <thread>
#include <set>
#include <utility>
#include <vector>

#include "fa/core/engine_version.h"
#include "fa/core/image.h"
#include "fa/core/log.h"
#include "fa/core/pack.h"
#include "fa/scene/animation.h"
#include "fa/scene/mesh_cluster_file.h"
#include "fa/scene/mesh_cluster_model.h"
#include "fa/scene/mesh_clusters.h"
#include "cluster_pages.h"
#include "gpu/recording_device.h"
#include "render_features.h"
#include "render_internal.h"
#include "renderer_clusters.h"
#include "renderer_gpu_scene.h"
#include "renderer_test_access.h"
#include "renderer_visbuf.h"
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
    bool twoParts = false;    // the lower half has a material of its own: a clip mask, both faces
    bool attributes = false;  // tangents, vertex colours and a normal map on the upper half
    bool wind = false;        // wind weights (COLOR_1): the higher a vertex, the more it follows the trunk's sway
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
    std::vector<float> pos, nrm, uv, tan, col, sway;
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
            const float height = 0.5f + 0.5f * n.y;
            sway.insert(sway.end(), {height, 0.6f * height, 0.5f, float(s % shape.sectors) / float(shape.sectors)});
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
    if (shape.wind) {
        if (!shape.attributes) attributes["COLOR_0"] = add(col.data(), col.size() * 4, 5126, vertices, "VEC4");
        attributes["COLOR_1"] = add(sway.data(), sway.size() * 4, 5126, vertices, "VEC4");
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
    // The default 3D background is a gradient that covers clearColor: what a hole shows has to be magenta too.
    w.settings().skyColor = Color{1, 0, 1, 1};
    w.settings().horizonColor = Color{1, 0, 1, 1};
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

template <class G>
Image frames(G& g, World& w, int n = 3) {
    Image img;
    for (int i = 0; i < n; ++i) img = g.render(w);
    return img;
}

// Draws until every page the last picture asked for is on the GPU, as a capture of a game does.
template <class G>
Image served(G& g, World& w) {
    Image img = g.render(w);
    g.renderer.begin_cluster_capture();
    for (int round = 0; round < 64 && g.renderer.complete_mesh_clusters() > 0; ++round) img = g.render(w);
    g.renderer.end_cluster_capture();
    return img;
}

// The picture with the clusters, once the models' are on the GPU (read and decoded on a job thread) with the pages the
// views ask for.
template <class G>
Image clustered(G& g, World& w, float pixelError = 1.0f) {
    g.renderer.set_gpu_driven(true);
    g.renderer.set_mesh_clusters(true, pixelError);
    Image img;
    for (int i = 0; i < 3000; ++i) {
        img = g.render(w);
        if (g.renderer.stats().clusterInstances > 0) {
            served(g, w);
            return frames(g, w, 6);
        }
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
// `reach`: how far (pixels) from the clear colour in `want` a pixel of `got` is still an edge. A clip mask's holes are
// read at other derivatives on coarser clusters and move by up to two pixels.
int holes(const Image& want, const Image& got, int reach = 1) {
    int n = 0;
    for (int y = reach; y + reach < want.height; ++y)
        for (int x = reach; x + reach < want.width; ++x) {
            if (!magenta(got, x, y)) continue;
            bool inside = true;
            for (int dy = -reach; dy <= reach; ++dy)
                for (int dx = -reach; dx <= reach; ++dx) inside = inside && !magenta(want, x + dx, y + dy);
            n += inside ? 1 : 0;
        }
    return n;
}

// Pixels of the clear colour that no path of them joins to the border of the picture: a crack or a missing piece within
// a silhouette, whatever its shape.
int enclosed(const Image& image) {
    const int w = image.width, h = image.height;
    std::vector<char> open(std::size_t(w) * std::size_t(h), 0);
    std::vector<std::pair<int, int>> next;
    const auto reach = [&](int x, int y) {
        if (x < 0 || y < 0 || x >= w || y >= h || !magenta(image, x, y) || open[std::size_t(y * w + x)]) return;
        open[std::size_t(y * w + x)] = 1;
        next.emplace_back(x, y);
    };
    for (int x = 0; x < w; ++x) reach(x, 0), reach(x, h - 1);
    for (int y = 0; y < h; ++y) reach(0, y), reach(w - 1, y);
    while (!next.empty()) {
        const auto [x, y] = next.back();
        next.pop_back();
        reach(x - 1, y), reach(x + 1, y), reach(x, y - 1), reach(x, y + 1);
    }
    int n = 0;
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x) n += magenta(image, x, y) && !open[std::size_t(y * w + x)] ? 1 : 0;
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
    // storageBuffers: a device that binds only so many in a shader stage (0 = the desktop device of the recorder).
    explicit Recorded(int storageBuffers = 0) {
        gpu::DeviceInit init;
        if (storageBuffers) {
            auto desktop = gpu::make_device(gpu::Backend::Recording, init);
            REQUIRE(desktop.ok());
            init.recordingFeatures = desktop.value()->features();
            init.recordingLimits = desktop.value()->limits();
            init.recordingLimits.maxStorageBufferBindingsPerStage = storageBuffers;
            init.recordingDefaultCaps = false;
        }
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

// Frames until the store has nothing on the way, and what was warned about on the way.
void settle(Gfx& g, World& w) {
    for (int i = 0; i < 4; ++i) g.render(w);  // the GPU scene takes the meshes and asks for their clusters
    for (int i = 0; i < 3000; ++i) {
        g.render(w);
        if (!g.renderer.clusters_loading()) {
            g.render(w);
            return;
        }
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
    }
    FAIL("the clusters are still loading");
}

std::string warnings() {
    std::string out;
    for (const LogEntry& l : recent_logs(200, LogLevel::Warn)) out += l.message + "\n";
    return out;
}

bool has(const std::string& text, const std::string& part) { return text.find(part) != std::string::npos; }

void make_clusters(const std::string& mesh) {
    auto made = clusters::cluster_model(mesh, clusters::Mode::On, ImportLimits{});
    REQUIRE_MESSAGE(made.ok(), (made.ok() ? "" : made.error().message));
    REQUIRE_MESSAGE(!made->file.empty(), made->why);
}

Shape little(float bump = 0.05f) {
    Shape s;
    s.rings = 32;
    s.sectors = 64;
    s.bump = bump;
    return s;
}

// A package of `files` (path in it, path in the project) mounted until the end of the test.
struct MountedPack {
    std::filesystem::path file;
    explicit MountedPack(const std::vector<std::array<std::string, 2>>& files) {
        PackWriter writer;
        for (const auto& f : files) {
            auto bytes = fs::read_bytes(f[1]);
            REQUIRE_MESSAGE(bytes.ok(), f[1]);
            REQUIRE(writer.add_bytes(f[0], std::move(*bytes)).ok());
        }
        file = std::filesystem::temp_directory_path() /
               ("fa-mesh-clusters-" + std::to_string(std::chrono::steady_clock::now().time_since_epoch().count()) +
                ".fpack");
        REQUIRE(writer.write(file).ok());
        REQUIRE(fs::mount_pack(file).ok());
    }
    ~MountedPack() {
        fs::unmount_pack();
        std::error_code ec;
        std::filesystem::remove(file, ec);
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
    CHECK(holes(want, allowed, 2) == 0);  // the mask's own holes may move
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
    const clusters::Reader read = [&](std::uint64_t offset, std::uint64_t n) {
        return fs::read_range(file, offset, n);
    };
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
        served(g, w);
        frames(g, w, 2);
        std::vector<std::vector<std::array<std::uint32_t, 2>>> parts;
        REQUIRE(
            RendererTestAccess::gpu_scene(g.renderer)->read_cluster_list(*RendererTestAccess::gpu(g.renderer), parts));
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
        // The same list, but for a cluster whose error is within a thousandth of the threshold: the two compute it in
        // floating point of their own.
        const auto finer = clusters::choose_clusters(info->clusters, info->groups, reference, 0.999f);
        const auto coarser = clusters::choose_clusters(info->clusters, info->groups, reference, 1.001f);
        std::vector<std::uint32_t> differ;
        std::set_symmetric_difference(got.begin(), got.end(), want.begin(), want.end(), std::back_inserter(differ));
        for (const std::uint32_t c : differ) {
            const auto in = [c](const std::vector<std::uint32_t>& list) {
                return std::binary_search(list.begin(), list.end(), c);
            };
            CAPTURE(c);
            CHECK_FALSE((in(want) == in(finer) && in(want) == in(coarser)));
        }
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
    // The coarsest cut chosen on purpose (nothing is too coarse): its silhouette is inside the whole mesh's.
    const Image coarsest = clustered(g, w, 100000.0f);
    CHECK(covered(got) > covered(want) * 9 / 10);
    CHECK(holes(coarsest, got) == 0);
    CHECK(enclosed(got) == 0);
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
    clear_recent_logs();
    settle(g, w);  // the file has been read and refused
    const Image got = g.render(w);
    CHECK(has(warnings(), "mc_damaged"));
    CHECK(has(warnings(), "damaged"));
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

TEST_CASE("mesh clusters: a model nothing draws gives its memory back, and one refused for the budget comes later") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!able(g)) return;
    const ClustersOff restore;
    g.renderer.clear_asset_cache();
    const std::string a = write_model("mc_scene_a", little(0.05f)), b = write_model("mc_scene_b", little(0.08f));
    World w;
    add_camera(w, {0, 0, 4});
    add_sun(w);
    add_mesh(w, "cube", {3, 0, 0});  // something is drawn all the way through
    const Entity first = add_mesh(w, a, {0, 0, 0});
    clustered(g, w);
    render::GpuScene& scene = *RendererTestAccess::gpu_scene(g.renderer);
    const std::size_t one = scene.cluster_model_bytes();
    REQUIRE(one > 0);
    scene.set_cluster_budget(one * 3 / 2);  // one of the two at a time

    // Scenes A, B, A: each takes the room of the one that left.
    for (const std::string& next : {b, a}) {
        CAPTURE(next);
        w.get<MeshRenderer>(first)->mesh = next;
        frames(g, w, 2);
        clustered(g, w);
        CHECK(scene.cluster_models() == 1);
        CHECK(scene.cluster_model_bytes() <= one * 3 / 2);
    }

    // Both at once: one is refused and says so; it comes when the other leaves.
    clear_recent_logs();
    const Entity second = add_mesh(w, b, {1.2f, 0, 0});
    frames(g, w, 2);
    settle(g, w);
    CHECK(scene.cluster_models() == 1);
    CHECK(has(warnings(), "GPU budget"));
    w.destroy(first);
    for (int i = 0; i < 3000 && !(scene.cluster_models() == 1 && g.renderer.stats().clusterInstances == 1); ++i) {
        g.render(w);
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
    }
    CHECK(g.renderer.stats().clusterInstances == 1);

    // Nothing draws it any more: after a while it leaves.
    w.destroy(second);
    frames(g, w, int(render::kClusterKeepBuilds) + 10);
    CHECK(scene.cluster_models() == 0);
    CHECK(scene.cluster_model_bytes() == 0);
    scene.set_cluster_budget(render::kClusterBudgetBytes);

    // And clearing the asset cache takes them all at once.
    add_mesh(w, a, {0, 0, 0});
    clustered(g, w);
    CHECK(scene.cluster_models() == 1);
    g.renderer.clear_asset_cache();
    CHECK(scene.cluster_model_bytes() == 0);
}

TEST_CASE(
    "mesh clusters: a model larger than the whole budget sends nobody away, and no camera means nothing to wait for") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!able(g)) return;
    const ClustersOff restore;
    g.renderer.clear_asset_cache();
    Shape large = little();
    large.rings = 64;
    large.sectors = 128;
    const std::string smallKey = write_model("mc_scene_small", little()), huge = write_model("mc_scene_huge", large);
    World w;
    const Entity camera = add_camera(w, {0, 0, 4});
    add_sun(w);
    add_mesh(w, "cube", {3, 0, 0});
    const Entity first = add_mesh(w, smallKey, {0, 0, 0});
    clustered(g, w);
    render::GpuScene& scene = *RendererTestAccess::gpu_scene(g.renderer);
    const std::size_t one = scene.cluster_model_bytes();
    REQUIRE(one > 0);

    // The small one is not drawn now, long enough to be dropped if its room were of any use.
    w.destroy(first);
    frames(g, w, 8);
    REQUIRE(scene.cluster_models() == 1);
    scene.set_cluster_budget(one * 3 / 2);
    clear_recent_logs();
    const Entity second = add_mesh(w, huge, {0, 0, 0});
    settle(g, w);
    CHECK(has(warnings(), "GPU budget"));
    CHECK(scene.cluster_models() == 1);
    CHECK(scene.cluster_model_bytes() == one);
    scene.set_cluster_budget(render::kClusterBudgetBytes);

    // Asked for with a camera, then the camera goes: nothing can go up, so a capture has nothing to wait for.
    w.destroy(second);
    g.renderer.clear_asset_cache();
    frames(g, w, 2);
    add_mesh(w, smallKey, {0, 0, 0});
    for (int i = 0; i < 10 && !g.renderer.clusters_loading(); ++i) g.render(w);
    CHECK(g.renderer.clusters_loading());
    w.destroy(camera);
    add_mesh(w, "cube", {-3, 0, 0});  // the scene is built again
    frames(g, w, 2);
    CHECK_FALSE(g.renderer.clusters_loading());
}

TEST_CASE("mesh clusters: a reload drops the clusters of the model that changed and of no other") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!able(g)) return;
    const ClustersOff restore;
    g.renderer.clear_asset_cache();
    Shape shape = little();
    shape.attributes = true;  // a texture of its own: something else to reload
    const std::string mesh = write_model("mc_hot", shape);
    World w;
    add_camera(w, {0, 0, 4});
    add_sun(w);
    add_mesh(w, mesh, {0, 0, 0});
    clustered(g, w);
    render::GpuScene& scene = *RendererTestAccess::gpu_scene(g.renderer);
    const std::size_t before = scene.cluster_model_bytes();

    g.renderer.reload_asset("assets/mc_normal.png");
    g.render(w);
    CHECK(g.renderer.stats().clusterInstances == 1);
    CHECK(scene.cluster_model_bytes() == before);

    // The model itself, imported again with another shape: its new clusters replace the old ones.
    shape.rings = 48;
    shape.sectors = 96;
    shape.bump = 0.2f;
    write_model("mc_hot", shape);
    g.renderer.reload_asset(mesh);
    const Image want = whole(g, w);
    const Image got = clustered(g, w);
    CHECK(scene.cluster_models() == 1);
    CHECK(scene.cluster_model_bytes() != before);
    CHECK(holes(want, got) == 0);
    CHECK(holes(got, want) == 0);
}

TEST_CASE("mesh clusters: a missing or stale cluster file says how to fix it, and the fix is seen") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!able(g)) return;
    const ClustersOff restore;
    g.renderer.clear_asset_cache();
    write_model("mc_stale", little(0.05f));
    const std::string stale = write_model("mc_stale", little(0.2f), false);  // the cache is of the model before
    Shape dense;
    dense.rings = 260;
    dense.sectors = 200;  // over the triangles that make clusters expected
    const std::string missing = write_model("mc_dense", dense, false);
    World w;
    add_camera(w, {0, 0, 5});
    add_mesh(w, stale, {-1.2f, 0, 0});
    add_mesh(w, missing, {1.2f, 0, 0});
    g.renderer.set_gpu_driven(true);
    g.renderer.set_mesh_clusters(true, 1.0f);
    clear_recent_logs();
    settle(g, w);
    CHECK(g.renderer.stats().clusterInstances == 0);
    const std::string said = warnings();
    CAPTURE(said);
    CHECK(has(said, "mc_stale"));
    CHECK(has(said, "mc_dense"));
    CHECK(has(said, "`overwrite` true"));

    make_clusters(stale);  // only the cache is written: nothing is reloaded
    for (int i = 0; i < 3000; ++i) {
        g.render(w);  // the statistics are those of the last picture: another test's before the first
        if (g.renderer.stats().clusterInstances > 0) break;
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
    }
    CHECK(g.renderer.stats().clusterInstances == 1);
}

TEST_CASE("mesh clusters: a package draws the cluster file it carries, and reads nothing for a model without one") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!able(g)) return;
    const ClustersOff restore;
    g.renderer.clear_asset_cache();
    Shape dense;
    dense.rings = 260;
    dense.sectors = 200;  // over the triangles that make clusters expected: on a desktop it would be read and named
    const std::string with = write_model("mc_packed", little()), without = write_model("mc_bare", dense, false);
    const auto made = clusters::cluster_model(with, clusters::Mode::On, ImportLimits{}, {}, clusters::Make::Cached);
    REQUIRE(made.ok());
    const MountedPack pack({{with, with},
                            {"assets/mc_packed.bin", "assets/mc_packed.bin"},
                            {with + ".fclu", made->file},
                            {without, without},
                            {"assets/mc_bare.bin", "assets/mc_bare.bin"}});
    World w;
    add_camera(w, {0, 0, 4});
    const Entity e = add_mesh(w, without, {0, 0, 0});
    g.renderer.set_gpu_driven(true);
    g.renderer.set_mesh_clusters(true, 1.0f);
    clear_recent_logs();
    settle(g, w);
    CHECK_FALSE(has(warnings(), "mc_bare"));
    CHECK(g.renderer.stats().clusterInstances == 0);
    w.get<MeshRenderer>(e)->mesh = with;
    clustered(g, w);
    CHECK(g.renderer.stats().clusterInstances == 1);
    g.renderer.clear_asset_cache();
}

TEST_CASE("mesh clusters: a driver that binds too few storage buffers draws the whole meshes and reads nothing") {
    gfx();  // the project of the tests
    const std::string mesh = write_model("mc_bindings", little());
    World w;
    add_camera(w, {0, 0, 4});
    add_mesh(w, mesh, {0, 0, 0});
    {
        Recorded seven(render::kClusterStorageBuffers - 1);
        seven.renderer.set_gpu_driven(true);
        seven.renderer.set_mesh_clusters(true, 1.0f);
        clear_recent_logs();
        for (int i = 0; i < 3; ++i) seven.frame(w);
        CHECK_FALSE(seven.renderer.clusters_loading());
        CHECK(seven.renderer.stats().clusterBytes == 0);
        CHECK(seven.renderer.stats().clusterInstances == 0);
        CHECK(RendererTestAccess::gpu_scene(seven.renderer)->cluster_models() == 0);
        CHECK(has(warnings(), "storage buffers"));
    }
    Recorded eight(render::kClusterStorageBuffers);
    eight.renderer.set_gpu_driven(true);
    eight.renderer.set_mesh_clusters(true, 1.0f);
    eight.until_clustered(w);
}

TEST_CASE("mesh clusters: render.supports refuses the OpenGL drivers that cannot bind what the shaders name") {
    render::FeatureEnv env;
    env.backend = render::FeatureBackend::Gl;
    env.gpuBackend = gpu::Backend::Gl;
    env.compute = true;
    env.drawIndirect = true;
    const int row = render::find_feature("meshClusters");
    REQUIRE(row >= 0);
    std::string why;
    env.storageBuffers = 8;  // what OpenGL 4.3 promises: fewer than the slots the shaders name
    CHECK_FALSE(render::feature_supported(env, row, &why));
    CAPTURE(why);
    CHECK(has(why, std::to_string(render::kClusterGlBindings)));
    env.storageBuffers = render::kClusterGlBindings;
    CHECK(render::feature_supported(env, row, &why));
    env.backend = render::FeatureBackend::Metal;
    env.gpuBackend = gpu::Backend::Metal;
    env.storageBuffers = render::kClusterStorageBuffers;
    CHECK(render::feature_supported(env, row, &why));
}

TEST_CASE("mesh clusters: the error grows while a list overflows and comes back only when every list has room") {
    using render::ListFill;
    const std::vector<ListFill> one{{6, 8, true}, {10, 1000, true}};  // a small list nearly full beside a roomy one
    CHECK(render::next_error_scale(2.0f, one) == 2.0f);
    const std::vector<ListFill> roomy{{1, 8, true}, {10, 1000, true}, {8, 8, false}};  // the last cannot overflow
    CHECK(render::next_error_scale(2.0f, roomy) < 2.0f);
    CHECK(render::next_error_scale(1.0f, roomy) == 1.0f);
    const std::vector<ListFill> over{{9, 8, true}, {10, 1000, true}};
    CHECK(render::next_error_scale(2.0f, over) == 3.0f);
}

TEST_CASE("mesh clusters: the shadow maps do not shrink the camera's list") {
    std::vector<render::ListWant> wants{{1000, 1, true}};
    for (int i = 0; i < 100; ++i) wants.push_back({1000, 1, false});
    const std::vector<std::uint32_t> each = render::share_lists(wants, 10000);
    CHECK(each[0] == 1000);
    std::uint64_t all = 0;
    for (const std::uint32_t n : each) all += n;
    CHECK(all <= 10000);
    CHECK(each[1] == 90);
    CHECK(render::share_lists(wants, 200000)[1] == 1000);  // room for all: nobody is cut
    // Both want more than there is: the camera keeps three quarters.
    const std::vector<render::ListWant> tight{{3000, 2, true}, {6000, 1, false}};
    CHECK(render::share_lists(tight, 4000) == std::vector<std::uint32_t>{1500, 1000});
}

TEST_CASE("mesh clusters: an instance its parent shears loses no cluster that is on screen") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!able(g)) return;
    const ClustersOff restore;
    g.renderer.clear_asset_cache();
    const std::string mesh = write_model("mc_shear", Shape{});
    const auto made = clusters::cluster_model(mesh, clusters::Mode::On, ImportLimits{}, {}, clusters::Make::Cached);
    REQUIRE(made.ok());
    const std::string file = made->file;
    const clusters::Reader read = [&](std::uint64_t offset, std::uint64_t n) {
        return fs::read_range(file, offset, n);
    };
    const auto info = clusters::read_cluster_info(read, std::uint64_t(fs::file_size(file)), file);
    REQUIRE(info.ok());
    std::vector<std::uint32_t> order;
    for (std::uint32_t level = 0; level < 64; ++level)
        for (std::uint32_t i = 0; i < info->clusters.size(); ++i) {
            const std::int32_t group = info->clusters[i].group;
            if ((group < 0 ? 0u : info->groups[std::size_t(group)].level) == level) order.push_back(i);
        }
    REQUIRE(order.size() == info->clusters.size());
    std::vector<std::vector<std::uint8_t>> pages;
    for (std::uint32_t p = 0; p < info->pages.size(); ++p) {
        auto page = clusters::read_cluster_page(read, *info, p, file);
        REQUIRE(page.ok());
        pages.push_back(std::move(*page));
    }

    World w;
    w.settings().occlusionMode = OcclusionMode::Cpu;
    const Entity cam = add_camera(w, {0, 0, 8});
    const Entity parent = w.create("parent");
    w.add<Transform>(parent).scale = {4, 1, 1};
    const Entity child = add_mesh(w, mesh, {0, 0, 0});
    w.set_parent(child, parent);
    // Turned so that the three columns of the whole matrix are as long as each other while they lean on each other:
    // the longest column is 2.45 and the true stretch 4, and the normals do not turn with the surface.
    w.get<Transform>(child)->rotation = {0, 35.264f, 45};
    clustered(g, w, 0.001f);  // every cluster of the source
    const Mat4 model = w.world_matrix(child);

    const float tall = std::tan(25.0f * kHalfTurn / 180.0f), wide = tall * 320.0f / 180.0f;
    int checked = 0, lost = 0;
    for (int view = 0; view < 40; ++view) {
        // The instance slides over the right, left, top and bottom edges of the screen.
        const float along = 1.0f + float(view % 10) * 0.6f;
        const int side = view / 10;
        const Vec3 eye{side == 0   ? -(8 * wide) - 4.0f + along
                       : side == 1 ? 8 * wide + 4.0f - along
                                   : 0.0f,
                       side == 2   ? -(8 * tall) - 1.0f + along * 0.4f
                       : side == 3 ? 8 * tall + 1.0f - along * 0.4f
                                   : 0.0f,
                       8.0f};
        w.get<Transform>(cam)->position = eye;
        served(g, w);
        frames(g, w, 2);
        std::vector<std::vector<std::array<std::uint32_t, 2>>> parts;
        REQUIRE(
            RendererTestAccess::gpu_scene(g.renderer)->read_cluster_list(*RendererTestAccess::gpu(g.renderer), parts));
        std::vector<std::uint8_t> listed(order.size(), 0);
        for (const auto& list : parts)
            for (const auto& pair : list) listed[order[pair[1]]] = 1;
        for (std::uint32_t i = 0; i < info->clusters.size(); ++i) {
            if (info->clusters[i].group >= 0) continue;
            const auto c = clusters::decode_cluster(*info, pages[info->slots[i].page], i);
            REQUIRE(c.ok());
            bool seen = false;
            for (std::size_t t = 0; !seen && t + 2 < c->triangles.size(); t += 3) {
                Vec3 p[3];
                for (int k = 0; k < 3; ++k)
                    p[k] = model.transform_point(c->positions[c->triangles[t + std::size_t(k)]]);
                const Vec3 n = cross(p[1] - p[0], p[2] - p[0]), to = eye - p[0];
                if (!(dot(n, to) > 0.01f * length(n) * length(to))) continue;  // back facing, or edge on
                for (const Vec3& v : p) {
                    const float depth = eye.z - v.z;
                    seen = seen || (depth > 0.5f && std::abs(v.x - eye.x) < depth * wide * 0.99f &&
                                    std::abs(v.y - eye.y) < depth * tall * 0.99f);
                }
            }
            checked += seen ? 1 : 0;
            lost += seen && !listed[i] ? 1 : 0;
        }
    }
    CHECK(checked > 1000);
    CHECK(lost == 0);
}

// ---------------------------------------------------------------- the visibility buffer (render.clusterVisibility)

namespace {

bool resolves(Gfx& g) {
    return able(g) && render::cluster_visibility_supported(
                          render::feature_env_from_device(*RendererTestAccess::device(g.renderer)), nullptr);
}

// The renderer on the Vulkan backend, next to gfx()'s of the platform.
struct OnVulkan {
    Renderer renderer;
    Image render(World& world) {
        renderer.update(world);
        renderer.begin_frame();
        renderer.render_world(world, 0.0f);
        renderer.end_frame();
        Image img;
        std::string err;
        const bool captured = renderer.capture(img, &err);
        INFO("capture error: " << err);
        REQUIRE(captured);
        return img;
    }
    ~OnVulkan() { renderer.shutdown(); }
};

struct VisibilityBack {
    ~VisibilityBack() {
        gfx().renderer.set_cluster_visibility("auto");
        gfx().renderer.set_render_scale(1.0f);
        render::VisibilityBuffer* vis = RendererTestAccess::visibility(gfx().renderer);
        vis->set_list_entries(render::kVisListEntries);
        vis->set_draw_cap(render::kVisDraws);
    }
};

void write_checker() {
    Image img;
    img.width = img.height = 256;
    img.rgba.assign(256 * 256 * 4, 255);
    for (int y = 0; y < 256; ++y)
        for (int x = 0; x < 256; ++x) {
            const std::size_t at = std::size_t(y * 256 + x) * 4;
            const bool dark = ((x / 16) + (y / 16)) % 2 == 0;
            img.rgba[at] = dark ? 20 : 235;
            img.rgba[at + 1] = dark ? 30 : 225;
            img.rgba[at + 2] = dark ? 60 : 200;
        }
    REQUIRE(save_png(img, "assets/mc_checker.png").ok());
}

// Pixels whose colour is more than `tolerance` (of 255) from the same pixel.
int differing(const Image& want, const Image& got, int tolerance) {
    int n = 0;
    for (std::size_t at = 0; at + 3 < want.rgba.size(); at += 4) {
        bool off = false;
        for (std::size_t c = 0; c < 3; ++c) off = off || std::abs(want.rgba[at + c] - got.rgba[at + c]) > tolerance;
        n += off ? 1 : 0;
    }
    return n;
}

// A CPU rasteriser behind OpenGL (CI's llvmpipe) gives the pixels along the outlines other triangles in the ids than in
// the forward draw, and "auto" resolves through the buffer on no OpenGL device. There the comparison only refuses a
// wrong picture (a missing material, a flipped image, light from elsewhere); `strict` is the bound of every other device.
bool software_gl(Gfx& g) {
    const render::GpuInfo info = g.renderer.gpu_info();
    return info.software && RendererTestAccess::device(g.renderer)->backend() == gpu::Backend::Gl;
}
int allowed(Gfx& g, const Image& want, int strict) {
    return software_gl(g) ? std::max(strict, covered(want) / 12) : strict;
}

// What differs between the forward picture and the resolved one where they are further apart than a device should have
// them, for the log: the same scene with less of its light, with larger and smaller triangles, which of the two is the
// one of the whole mesh, and some of the pixels.
void explain(Gfx& g, World& w, const Image& want, const Image& got, int tolerance) {
    const auto both = [&](const char* name, float pixelError) {
        g.renderer.set_cluster_visibility("off");
        const Image forward = clustered(g, w, pixelError);
        g.renderer.set_cluster_visibility("on");
        const Image resolved = clustered(g, w, pixelError);
        MESSAGE(std::string(name) << ": off by more than 3: " << differing(forward, resolved, 3)
                                  << ", than 16: " << differing(forward, resolved, 16)
                                  << ", materials resolved: " << g.renderer.stats().clusterMaterialsResolved);
    };
    both("larger triangles", 4.0f);
    both("the finest triangles", 0.001f);
    w.each<Light>([](Entity, Light& l) { l.castShadows = false; });
    both("without shadows", 1.0f);
    w.each<Light>([](Entity, Light& l) { l.intensity = 0.0f; });
    both("without the sun", 1.0f);
    w.each<Light>([](Entity, Light& l) {
        l.castShadows = true;
        l.intensity = 1.0f;
    });
    const Image mesh = whole(g, w);
    MESSAGE("off by more than 16 from the whole mesh: forward " << differing(mesh, want, 16) << ", resolved "
                                                                << differing(mesh, got, 16));
    const auto rgb = [](const Image& img, int x, int y) {
        const std::uint8_t* p = &img.rgba[std::size_t(y * img.width + x) * 4];
        return std::to_string(p[0]) + "," + std::to_string(p[1]) + "," + std::to_string(p[2]);
    };
    const auto apart = [&](int x, int y, int gx, int gy) {
        int most = 0;
        for (std::size_t c = 0; c < 3; ++c)
            most = std::max(most, std::abs(want.rgba[std::size_t(y * want.width + x) * 4 + c] -
                                           got.rgba[std::size_t(gy * got.width + gx) * 4 + c]));
        return most;
    };
    int shown = 0, all = 0, neighbour = 0, outline = 0;
    for (int y = 1; y + 1 < want.height; ++y)
        for (int x = 1; x + 1 < want.width; ++x) {
            if (apart(x, y, x, y) <= tolerance) continue;
            bool near4 = false, edge = false;
            for (const auto& [dx, dy] : {std::pair{1, 0}, std::pair{-1, 0}, std::pair{0, 1}, std::pair{0, -1}}) {
                near4 = near4 || apart(x, y, x + dx, y + dy) <= 3;
                edge = edge || magenta(want, x + dx, y + dy);
            }
            neighbour += near4 ? 1 : 0;
            outline += edge ? 1 : 0;
            // Spread over the picture: every 23rd.
            if (all++ % 23 != 0 || shown++ >= 16) continue;
            std::string line = "(" + std::to_string(x) + "," + std::to_string(y) + ") " + rgb(want, x, y) + " -> " +
                               rgb(got, x, y) + (edge ? " outline" : "");
            line += "; whole mesh " + rgb(mesh, x, y);
            MESSAGE(line);
        }
    MESSAGE("pixels apart: " << all << ", next to the background: " << outline
                             << ", with the forward colour in a neighbour: " << neighbour);
}

struct VisScene {
    World w;
    Entity cam{}, moving{};
    VisScene() {
        write_checker();
        Shape mapped;
        mapped.attributes = true;
        const std::string bumpy = write_model("vis_mapped", mapped);
        Shape both;
        both.twoParts = true;  // the lower half is a clip mask: drawn forward in the same picture
        const std::string cut = write_model("vis_cut", both);
        Shape open;
        open.doubleSided = true;
        const std::string plain = write_model("vis_plain", open);
        cam = add_camera(w, {0, 0.8f, 5.5f});
        w.get<Transform>(cam)->rotation = {-8, 0, 0};
        add_sun(w, {-18, 40, 0});  // low, with shadows
        w.settings().fogDensity = 0.02f;
        w.settings().fogColor = Color{0.5f, 0.55f, 0.65f, 1};
        add_mesh(w, bumpy, {-2.3f, 0, 0});
        const Entity mirrored = add_mesh(w, bumpy, {2.3f, 0, 0});
        w.get<Transform>(mirrored)->scale = {-1.0f, 1.0f, 1.0f};
        add_mesh(w, cut, {0, 0, -0.5f});
        const Entity glow = add_mesh(w, plain, {-1.2f, 1.6f, -1.5f}, 0.7f);
        w.get<MeshRenderer>(glow)->emissive = Color{0.9f, 0.3f, 0.1f, 1};
        const Entity textured = add_mesh(w, plain, {1.2f, 1.6f, -1.5f}, 0.8f);
        w.get<MeshRenderer>(textured)->texture = "assets/mc_checker.png";
        w.get<MeshRenderer>(textured)->uvScale = {3, 2};
        moving = add_mesh(w, plain, {0, -1.3f, 0.5f}, 0.5f);
        // Ordinary meshes: a floor behind that takes the shadows and a post in front.
        const Entity floor = add_mesh(w, "cube", {0, -2.4f, -1});
        w.get<Transform>(floor)->scale = {14, 0.3f, 10};
        const Entity post = add_mesh(w, "cube", {-1.0f, -0.4f, 2.0f});
        w.get<Transform>(post)->scale = {0.25f, 2.5f, 0.25f};
        const Entity paint = make(w, "paint", {-2.3f, 0.1f, 0.8f});
        w.get<Transform>(paint)->scale = {0.9f, 0.9f, 1.5f};
        w.add<Decal>(paint).color = Color{0.05f, 0.2f, 0.9f, 1};
    }
};

}  // namespace

TEST_CASE("cluster visibility: the picture is the forward one, and a still scene draws it twice the same") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!resolves(g)) return;
    const ClustersOff restore;
    const VisibilityBack back;
    g.renderer.clear_asset_cache();
    VisScene s;
    g.renderer.set_cluster_visibility("off");
    const Image want = clustered(g, s.w);
    CHECK(g.renderer.stats().clusterMaterialsResolved == 0);
    CHECK(g.renderer.stats().clusterVisibilityBytes == 0);
    CHECK(RendererTestAccess::visibility(g.renderer)->bytes() == 0);
    g.renderer.set_cluster_visibility("on");
    const Image got = frames(g, s.w, 4);
    const RenderStats stats = g.renderer.stats();
    CHECK(stats.clusterMaterialsResolved >= 4);
    CHECK(stats.clusterTiles > 0);
    CHECK(stats.clusterTileFallbacks == 0);
    CHECK(stats.clusterVisibilityBytes > 0);
    CHECK(holes(want, got) == 0);
    MESSAGE("resolved " << stats.clusterMaterialsResolved << " materials over " << stats.clusterTiles
                        << " tiles; pixels of " << covered(want) << " off by more than 3: " << differing(want, got, 3)
                        << ", than 16: " << differing(want, got, 16));
    CHECK(differing(want, got, 3) <= allowed(g, want, covered(want) / 100));
    CHECK(differing(want, got, 16) <= allowed(g, want, covered(want) / 500));
    CHECK(diff_images(got, frames(g, s.w, 1), 0.0f).maxError == 0.0);

    // A share of the list too small for a material: it draws every tile, and the picture is the same.
    RendererTestAccess::visibility(g.renderer)->set_list_entries(64);
    const Image full = frames(g, s.w, 4);
    CHECK(g.renderer.stats().clusterTileFallbacks > 0);
    CHECK(diff_images(got, full, 0.0f).maxError == 0.0);
    RendererTestAccess::visibility(g.renderer)->set_list_entries(render::kVisListEntries);

    // Another size and back, and off and on while running.
    g.renderer.set_render_scale(0.5f);
    const Image tight = frames(g, s.w, 3);
    CHECK(g.renderer.stats().clusterMaterialsResolved >= 4);
    g.renderer.set_render_scale(1.0f);
    CHECK(diff_images(got, frames(g, s.w, 4), 0.0f).maxError == 0.0);
    g.renderer.set_cluster_visibility("off");
    CHECK(diff_images(want, frames(g, s.w, 3), 0.0f).maxError == 0.0);
    CHECK(RendererTestAccess::visibility(g.renderer)->bytes() == 0);
    // "auto" draws through the buffer where that was measured, forward elsewhere.
    g.renderer.set_cluster_visibility("auto");
    const bool measured = render::cluster_visibility_measured(RendererTestAccess::device(g.renderer)->backend());
    CHECK(diff_images(measured ? got : want, frames(g, s.w, 3), 0.0f).maxError == 0.0);
    CHECK((g.renderer.stats().clusterMaterialsResolved > 0) == measured);
    g.renderer.set_cluster_visibility("on");
    frames(g, s.w, 3);

    // The debug view of the tiles is another picture of the same frame.
    g.renderer.set_debug_view(DebugView::ClusterTiles);
    const Image tiles = frames(g, s.w, 2);
    CHECK(differing(got, tiles, 16) > covered(want) / 20);
    g.renderer.set_debug_view(DebugView::None);
}

TEST_CASE("cluster visibility: a checker at a grazing angle samples as the forward draw does, edges included") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!resolves(g)) return;
    const ClustersOff restore;
    const VisibilityBack back;
    g.renderer.clear_asset_cache();
    write_checker();
    Shape smooth;
    smooth.bump = 0.0f;
    const std::string mesh = write_model("vis_ground", smooth);
    World w;
    const Entity cam = add_camera(w, {0, 21.0f, 0});
    w.get<Transform>(cam)->rotation = {-12, 0, 0};
    add_sun(w);
    const Entity ground = add_mesh(w, mesh, {0, 0, 0}, 20.0f);
    w.get<MeshRenderer>(ground)->texture = "assets/mc_checker.png";
    w.get<MeshRenderer>(ground)->uvScale = {8, 8};
    g.renderer.set_cluster_visibility("off");
    const Image want = clustered(g, w, 0.001f);
    g.renderer.set_cluster_visibility("on");
    const Image got = frames(g, w, 4);
    CHECK(g.renderer.stats().clusterMaterialsResolved == 1);
    CHECK(holes(want, got) == 0);
    MESSAGE("grazing: pixels of " << covered(want) << " off by more than 8: " << differing(want, got, 8)
                                  << ", than 32: " << differing(want, got, 32));
    CHECK(differing(want, got, 8) <= allowed(g, want, covered(want) / 100));
    CHECK(differing(want, got, 32) <= allowed(g, want, covered(want) / 500));
}

TEST_CASE("cluster visibility: moving instances with motion blur and TAA are as in the forward draw") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!resolves(g)) return;
    const ClustersOff restore;
    const VisibilityBack back;
    g.renderer.clear_asset_cache();
    VisScene s;
    g.renderer.set_cluster_visibility("off");
    const Image coarse = clustered(g, s.w);
    // The velocity of the prepass is what it was: a moving instance smears the same, with and without the temporal
    // antialiasing. Both dither by the frame, so two forward runs are not the same picture either: the measure is theirs.
    PostProcess& post = s.w.add<PostProcess>(s.cam);
    post.motionBlurEnabled = true;
    post.motionBlurIntensity = 1.0f;
    const auto run = [&](const char* mode) {
        g.renderer.set_cluster_visibility(mode);
        Image img;
        for (int i = 0; i < 24; ++i) {
            s.w.get<Transform>(s.moving)->position = {-1.0f + 0.08f * float(i), -1.3f, 0.5f};
            img = g.render(s.w);
        }
        return img;
    };
    for (const bool temporal : {false, true}) {
        post.temporalAAEnabled = temporal;
        (void)run("off");
        const Image first = run("off");
        const Image second = run("off");
        const Image resolved = run("on");
        const int noise = differing(first, second, 24), off = differing(second, resolved, 24);
        MESSAGE("motion blur" << std::string(temporal ? " and TAA" : "") << ": off by more than 24: " << off
                              << " (forward to forward " << noise << ")");
        CHECK(off <= 2 * noise + allowed(g, coarse, covered(coarse) / 500));
    }
}

TEST_CASE("cluster visibility: an overflowing cluster list still has no hole") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!resolves(g)) return;
    const ClustersOff restore;
    const VisibilityBack back;
    g.renderer.clear_asset_cache();
    VisScene s;
    g.renderer.set_cluster_visibility("off");
    const Image coarse = clustered(g, s.w);
    const Image coarsest = clustered(g, s.w, 100000.0f);  // what an overflowing list draws
    CHECK(covered(coarsest) > covered(coarse) * 9 / 10);
    clustered(g, s.w);
    RendererTestAccess::gpu_scene(g.renderer)->set_cluster_list_cap(8);
    g.renderer.set_cluster_visibility("on");
    const Image got = frames(g, s.w, 6);
    RendererTestAccess::gpu_scene(g.renderer)->set_cluster_list_cap(render::kClusterListCap);
    CHECK(g.renderer.stats().clusterFallbacks > 0);
    CHECK(g.renderer.stats().clusterMaterialsResolved > 0);
    CHECK(holes(coarsest, got, 2) == 0);  // reach 2: half of one of its spheres is a clip mask
}

TEST_CASE("cluster visibility: a camera with a render target resolves, a split screen draws forward") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!resolves(g)) return;
    const ClustersOff restore;
    const VisibilityBack back;
    g.renderer.clear_asset_cache();
    VisScene s;
    // A second camera looks down into a texture that a box in the main picture shows (and that it does not see itself).
    const Entity other = add_camera(s.w, {0, 6, -1});
    s.w.get<Transform>(other)->rotation = {-90, 0, 0};
    Camera* second = s.w.get<Camera>(other);
    second->renderTarget = "side";
    second->renderTargetSize = {128, 128};
    const Entity screen = add_mesh(s.w, "cube", {1.0f, 0.2f, 3.5f}, 0.5f);
    s.w.get<MeshRenderer>(screen)->texture = "target:side";
    s.w.get<MeshRenderer>(screen)->unlit = true;
    g.renderer.set_cluster_visibility("off");
    const Image want = clustered(g, s.w);
    g.renderer.set_cluster_visibility("on");
    const Image got = frames(g, s.w, 4);
    CHECK(g.renderer.stats().clusterMaterialsResolved >= 8);  // both views
    CHECK(holes(want, got) == 0);
    MESSAGE("two views: off by more than 16: " << differing(want, got, 16) << " of " << covered(want));
    CHECK(differing(want, got, 16) <= allowed(g, want, covered(want) / 250));

    // Two halves of one screen: a camera that does not cover its target draws its clusters forward.
    s.w.set_active(screen, false);
    second->renderTarget.clear();
    second->viewport = Rect{0.5f, 0, 0.5f, 1};
    s.w.get<Camera>(s.cam)->viewport = Rect{0, 0, 0.5f, 1};
    g.renderer.set_cluster_visibility("off");
    const Image halves = frames(g, s.w, 4);
    g.renderer.set_cluster_visibility("on");
    const Image same = frames(g, s.w, 4);
    CHECK(g.renderer.stats().clusterMaterialsResolved == 0);
    CHECK(diff_images(halves, same, 0.0f).maxError == 0.0);
}

TEST_CASE("cluster visibility: a material that could pass the draws of an id is drawn forward") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!resolves(g)) return;
    const ClustersOff restore;
    const VisibilityBack back;
    g.renderer.clear_asset_cache();
    const std::string mesh = write_model("vis_many", Shape{});
    World w;
    add_camera(w, {0, 0, 9});
    add_sun(w);
    for (int i = 0; i < 12; ++i)  // a bucket of 16 instances
        add_mesh(w, mesh, {float(i % 4) * 2.2f - 3.3f, float(i / 4) * 2.2f - 2.2f, 0});
    // A list of 4 clusters overflows, so each visible instance draws its roots: 16 x roots at most, past a cap of 15 although
    // neither the list nor the roots of one instance are.
    RendererTestAccess::gpu_scene(g.renderer)->set_cluster_list_cap(4);
    g.renderer.set_cluster_visibility("off");
    const Image want = clustered(g, w);
    render::VisibilityBuffer* vis = RendererTestAccess::visibility(g.renderer);
    vis->set_draw_cap(15);
    g.renderer.set_cluster_visibility("on");
    const Image kept = frames(g, w, 6);
    CHECK(g.renderer.stats().clusterFallbacks > 0);
    CHECK(g.renderer.stats().clusterMaterialsResolved == 0);
    CHECK(diff_images(want, kept, 0.0f).maxError == 0.0);
    vis->set_draw_cap(render::kVisDraws);
    const Image got = frames(g, w, 6);
    CHECK(g.renderer.stats().clusterMaterialsResolved == 1);
    CHECK(holes(want, got) == 0);
    RendererTestAccess::gpu_scene(g.renderer)->set_cluster_list_cap(render::kClusterListCap);
}

TEST_CASE("cluster visibility: the images of old sizes are freed, and all of it when clusters or the setting go off") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!resolves(g)) return;
    const ClustersOff restore;
    const VisibilityBack back;
    g.renderer.clear_asset_cache();
    VisScene s;
    render::VisibilityBuffer* vis = RendererTestAccess::visibility(g.renderer);
    g.renderer.set_cluster_visibility("on");
    clustered(g, s.w);
    const std::size_t buffers = render::kVisSlots * render::kVisArgsBytes + std::size_t(render::kVisListEntries) * 4;
    const std::size_t full = vis->bytes();
    CHECK(full > buffers);
    g.renderer.set_render_scale(0.5f);
    frames(g, s.w, 1);
    const std::size_t both = vis->bytes();
    CHECK(both > full);  // the old size is kept for a few frames: two cameras, dynamic resolution
    frames(g, s.w, int(render::kVisIdleFrames) + 1);
    CHECK(vis->bytes() == buffers + (both - full));
    g.renderer.set_mesh_clusters(false, 1.0f);
    CHECK(vis->bytes() == 0);
    clustered(g, s.w);
    CHECK(vis->bytes() > buffers);
    g.renderer.set_cluster_visibility("off");
    CHECK(vis->bytes() == 0);
}

TEST_CASE("cluster visibility: past 32 materials the rest is drawn forward in the same picture") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!resolves(g)) return;
    const ClustersOff restore;
    const VisibilityBack back;
    g.renderer.clear_asset_cache();
    const std::string mesh = write_model("vis_slots", Shape{});
    World w;
    add_camera(w, {0, 0, 14});
    add_sun(w);
    for (int i = 0; i < 34; ++i) {  // a texture each, so a material each
        const std::string texture = "assets/vis_slot" + std::to_string(i) + ".png";
        Image img;
        img.width = img.height = 4;
        img.rgba.assign(4 * 4 * 4, 255);
        for (std::size_t at = 0; at < img.rgba.size(); at += 4) {
            img.rgba[at] = std::uint8_t(40 + (i % 6) * 40);
            img.rgba[at + 1] = std::uint8_t(40 + (i / 6) * 40);
        }
        REQUIRE(save_png(img, texture).ok());
        const Entity e = add_mesh(w, mesh, {float(i % 6) * 2.2f - 5.5f, float(i / 6) * 2.2f - 5.5f, 0});
        w.get<MeshRenderer>(e)->texture = texture;
    }
    g.renderer.set_cluster_visibility("off");
    const Image want = clustered(g, w);
    g.renderer.set_cluster_visibility("on");
    const Image got = frames(g, w, 6);
    CHECK(g.renderer.stats().clusterMaterialsResolved == int(render::kVisSlots));
    CHECK(holes(want, got) == 0);
    MESSAGE("34 materials: off by more than 16: " << differing(want, got, 16) << " of " << covered(want));
    if (differing(want, got, 16) > covered(want) / 250) explain(g, w, want, got, 16);
    CHECK(differing(want, got, 16) <= allowed(g, want, covered(want) / 250));
}

TEST_CASE("cluster visibility: a custom material is drawn forward in the same picture") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!resolves(g)) return;
    const MaterialScope materials;
    const ClustersOff restore;
    const VisibilityBack back;
    VisScene s;
    const std::string mesh = write_model("vis_glow", Shape{});
    const Entity glow = add_mesh(s.w, mesh, {0, 0.2f, 1.0f}, 0.6f);
    s.w.get<MeshRenderer>(glow)->material = "materials/glow.material.json";
    g.renderer.set_cluster_visibility("off");
    const Image want = clustered(g, s.w);
    // Not the material that stands for one that failed to load, which would be the same in both pictures.
    s.w.get<MeshRenderer>(glow)->material = "materials/no_such.material.json";
    CHECK(differing(want, frames(g, s.w, 4), 16) > covered(want) / 200);
    s.w.get<MeshRenderer>(glow)->material = "materials/glow.material.json";
    g.renderer.set_cluster_visibility("on");
    const Image got = frames(g, s.w, 4);
    CHECK(g.renderer.stats().clusterMaterialsResolved >= 4);
    CHECK(holes(want, got) == 0);
    CHECK(differing(want, got, 16) <= allowed(g, want, covered(want) / 500));
}

TEST_CASE("cluster visibility: a GL driver with few storage buffers in the fragment stage is refused with its count") {
    render::FeatureEnv env;
    env.backend = render::FeatureBackend::Gl;
    env.gpuBackend = gpu::Backend::Gl;
    env.compute = env.drawIndirect = true;
    env.storageBuffers = 16;
    env.fragmentStorageBuffers = 3;
    std::string why;
    CHECK_FALSE(render::cluster_visibility_supported(env, &why));
    CHECK_MESSAGE(why.find("reads 3 storage buffers in the fragment stage") != std::string::npos, why);
    env.fragmentStorageBuffers = 4;
    CHECK(render::cluster_visibility_supported(env, &why));
}

TEST_CASE("cluster visibility: a camera cut has no hole in its first frame") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!resolves(g)) return;
    const ClustersOff restore;
    const VisibilityBack back;
    g.renderer.clear_asset_cache();
    const std::string mesh = write_model("vis_jump", Shape{});
    World w;
    w.settings().occlusionMode = OcclusionMode::Gpu;
    const Entity cam = add_camera(w, {0, 0, 5});
    add_sun(w);
    add_mesh(w, mesh, {0, 0, 0}, 1.6f);
    add_mesh(w, mesh, {0, 0, -4}, 1.0f);  // hidden by the first one
    for (int i = 0; i < 3; ++i) add_mesh(w, mesh, {float(i - 1) * 2.5f, 0, -30}, 1.0f);
    g.renderer.set_cluster_visibility("on");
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
    CHECK(g.renderer.stats().clusterMaterialsResolved > 0);
    CHECK(covered(want) > 100);
    CHECK(holes(want, first) == 0);
}

TEST_CASE("cluster visibility: a resized window draws as the forward draw") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!resolves(g)) return;
    const ClustersOff restore;
    const VisibilityBack back;
    struct SizeBack {
        ~SizeBack() { gfx().renderer.set_target_size(320, 180); }
    } size;
    g.renderer.clear_asset_cache();
    VisScene s;
    g.renderer.set_cluster_visibility("on");
    clustered(g, s.w);
    for (const auto& [width, height] : {std::pair{411, 233}, std::pair{203, 301}, std::pair{320, 180}}) {
        g.renderer.set_target_size(width, height);
        g.renderer.set_cluster_visibility("off");
        const Image want = frames(g, s.w, 3);
        g.renderer.set_cluster_visibility("on");
        const Image got = frames(g, s.w, 3);
        INFO("window " << width << " x " << height);
        CHECK(got.width == width);
        CHECK(g.renderer.stats().clusterMaterialsResolved >= 4);
        CHECK(holes(want, got) == 0);
        CHECK(differing(want, got, 16) <= allowed(g, want, covered(want) / 250));
    }
}

TEST_CASE("cluster visibility: on Vulkan the picture is the forward one") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!gpu_backend_available(GpuBackend::Vulkan)) return;
    OnVulkan vk;
    RendererDesc d;
    d.designWidth = 320;
    d.designHeight = 180;
    d.headless = true;
    d.backend = GpuBackend::Vulkan;
    std::string error;
    if (!vk.renderer.init(d, g.gpu.environment(), &error)) {
        CHECK_MESSAGE(!std::getenv("FA_VULKAN_REQUIRE"), error);
        MESSAGE("no Vulkan device here: " << error);
        return;
    }
    std::string why;
    if (!render::cluster_visibility_supported(render::feature_env_from_device(*RendererTestAccess::device(vk.renderer)),
                                              &why)) {
        MESSAGE("no visibility buffer on this Vulkan device: " << why);
        return;
    }
    VisScene s;
    vk.renderer.set_cluster_visibility("auto");  // not measured there: forward
    clustered(vk, s.w);
    const Image want = frames(vk, s.w, 4);  // as many frames as the other, for what settles over time
    CHECK(vk.renderer.stats().clusterMaterialsResolved == 0);
    vk.renderer.set_cluster_visibility("on");
    const Image got = frames(vk, s.w, 4);
#if defined(__APPLE__)
    // MoltenVK: Metal's compiler dies on the resolve as SPIRV-Cross writes it, so the clusters stay forward.
    if (vk.renderer.stats().clusterMaterialsResolved == 0) {
        MESSAGE("MoltenVK did not build the resolve: drawn forward");
        CHECK(differing(want, got, 3) == 0);
        return;
    }
#endif
    CHECK(vk.renderer.stats().clusterMaterialsResolved >= 4);
    CHECK(vk.renderer.stats().clusterTiles > 0);
    CHECK(holes(want, got) == 0);
    MESSAGE("Vulkan: pixels of " << covered(want) << " off by more than 3: " << differing(want, got, 3)
                                 << ", than 16: " << differing(want, got, 16));
    CHECK_MESSAGE(differing(want, got, 3) <= covered(want) / 100, picture_difference(want, got, 3));
    CHECK_MESSAGE(differing(want, got, 16) <= covered(want) / 500, picture_difference(want, got, 16));
}

// ---------------------------------------------------------------------------------------------- pages that stream (M129.4a)

namespace {

using PositionKey = std::array<std::uint32_t, 3>;

// A model's cluster file with every cluster decoded: the ids of the positions of its triangles' corners.
struct Decoded {
    render::ClusterTables t;
    std::vector<std::vector<std::array<std::uint32_t, 3>>> triangles;  // one list a cluster of the file
};

Decoded decode(const std::string& mesh) {
    Decoded out;
    out.t = render::load_cluster_tables(mesh, ImportLimits{});
    REQUIRE_MESSAGE(out.t.why.empty(), out.t.why);
    const clusters::FileInfo& info = *out.t.info;
    const std::string file = out.t.file;
    const clusters::Reader read = [&](std::uint64_t offset, std::uint64_t n) {
        return fs::read_range(file, offset, n);
    };
    std::vector<std::vector<std::uint8_t>> pages;
    for (std::uint32_t p = 0; p < info.pages.size(); ++p) {
        auto page = clusters::read_cluster_page(read, info, p, file);
        REQUIRE(page.ok());
        pages.push_back(std::move(*page));
    }
    std::map<PositionKey, std::uint32_t> ids;
    for (std::uint32_t i = 0; i < info.clusters.size(); ++i) {
        const auto c = clusters::decode_cluster(info, pages[info.slots[i].page], i);
        REQUIRE(c.ok());
        out.triangles.emplace_back();
        for (std::size_t t = 0; t + 2 < c->triangles.size(); t += 3) {
            std::array<std::uint32_t, 3> corners{};
            for (std::size_t k = 0; k < 3; ++k) {
                PositionKey key{};
                std::memcpy(key.data(), &c->positions[c->triangles[t + k]], sizeof(key));
                corners[k] = ids.emplace(key, std::uint32_t(ids.size())).first->second;
            }
            out.triangles.back().push_back(corners);
        }
    }
    return out;
}

// Edges of the cut's triangles that are not matched by one the other way: a hole or a crack of a closed mesh.
int open_edges(const Decoded& d, const std::vector<std::uint32_t>& cut) {
    std::map<std::pair<std::uint32_t, std::uint32_t>, std::array<int, 2>> edges;  // uses by direction, uses
    for (const std::uint32_t c : cut)
        for (const auto& corners : d.triangles[c])
            for (std::size_t k = 0; k < 3; ++k) {
                const std::uint32_t u = corners[k], v = corners[(k + 1) % 3];
                if (u == v) continue;
                auto& e = edges[{std::min(u, v), std::max(u, v)}];
                e[0] += u < v ? 1 : -1;
                ++e[1];
            }
    int open = 0;
    for (const auto& [edge, e] : edges) open += e[0] != 0 || e[1] == 1 ? 1 : 0;
    return open;
}

// The choice of the CPU over these resident pages: a group whose finer clusters cannot be drawn says it is small enough.
std::vector<std::uint32_t> cut_of(const Decoded& d, const std::vector<std::uint8_t>& resident,
                                  const clusters::View& view, float pixelError) {
    std::vector<std::uint8_t> usable;
    render::usable_groups(d.t, resident, usable);
    std::vector<clusters::Group> groups = d.t.info->groups;
    for (std::size_t g = 0; g < groups.size(); ++g)
        if (!usable[g]) groups[g].error = 0;
    return clusters::choose_clusters(d.t.info->clusters, groups, view, pixelError);
}

clusters::View camera_at(Vec3 eye) {
    clusters::View view;
    view.eye = eye;
    view.pixelsPerUnit = 180.0f / (2.0f * std::tan(25.0f * kHalfTurn / 180.0f));
    view.nearDistance = 0.1f;
    return view;
}

Shape dense(float bump = 0.05f) {
    Shape s;
    s.rings = 192;
    s.sectors = 384;
    s.bump = bump;
    s.doubleSided = true;  // no normal cone test: the lists are the whole cut
    return s;
}

}  // namespace

TEST_CASE("mesh cluster streaming: any set of resident pages gives a cut with no open edge") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    const std::string mesh = write_model("mc_sets", dense());
    const Decoded d = decode(mesh);
    const std::size_t pages = d.t.pages.size();
    REQUIRE(pages > d.t.residentPages + 4u);
    const std::vector<std::uint8_t> all(pages, 1);
    REQUIRE(open_edges(d, cut_of(d, all, camera_at({0, 0, 3}), 0.01f)) == 0);  // the source is closed

    std::mt19937 rng(129);
    std::set<std::vector<std::uint32_t>> different;
    int bad = 0, unresident = 0, unclosed = 0;
    for (int set = 0; set < 60; ++set) {
        std::vector<std::uint8_t> resident(pages, 0);
        const std::uint32_t often = 1u + rng() % 19u;  // in twenty
        for (std::size_t p = 0; p < pages; ++p) resident[p] = p < d.t.residentPages || rng() % 20u < often ? 1 : 0;
        std::vector<std::uint8_t> usable;
        render::usable_groups(d.t, resident, usable);
        for (std::size_t group = 0; group < usable.size(); ++group)
            for (std::uint32_t k = d.t.parentsAt[group]; usable[group] && k < d.t.parentsAt[group + 1]; ++k)
                unclosed += usable[d.t.parents[k]] ? 0 : 1;
        for (const Vec3 eye : {Vec3{0, 0, 1.2f}, Vec3{2, 1, 1}, Vec3{0, 0, 30}})
            for (const float pixelError : {0.01f, 0.3f, 2.0f}) {
                const std::vector<std::uint32_t> cut = cut_of(d, resident, camera_at(eye), pixelError);
                bad += open_edges(d, cut) != 0 ? 1 : 0;
                for (const std::uint32_t c : cut) unresident += resident[d.t.info->slots[c].page] ? 0 : 1;
                different.insert(cut);
            }
    }
    CHECK(bad == 0);
    CHECK(unresident == 0);
    CHECK(unclosed == 0);
    CHECK(different.size() > 40);  // the sets do change the cuts
}

TEST_CASE("mesh cluster streaming: the GPU's cut over the resident pages is the CPU's, page by page") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!able(g)) return;
    const ClustersOff restore;
    g.renderer.clear_asset_cache();
    const std::string mesh = write_model("mc_partial", dense());
    const Decoded d = decode(mesh);
    World w;
    w.settings().occlusionMode = OcclusionMode::Cpu;
    add_camera(w, {0, 0, 3});
    add_mesh(w, mesh, {0, 0, 0});
    render::GpuScene& scene = *RendererTestAccess::gpu_scene(g.renderer);
    constexpr float kPixels = 0.05f;
    // Pages only come from complete_mesh_clusters() below.
    struct Capture {
        Renderer& r;
        explicit Capture(Renderer& renderer) : r(renderer) { r.begin_cluster_capture(); }
        ~Capture() { r.end_cluster_capture(); }
    } capture{g.renderer};
    g.renderer.set_gpu_driven(true);
    g.renderer.set_mesh_clusters(true, kPixels);
    for (int i = 0; i < 3000; ++i) {
        g.render(w);  // the statistics are those of the last picture: another test's before the first
        if (g.renderer.stats().clusterInstances > 0) break;
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
    }
    REQUIRE(g.renderer.stats().clusterInstances == 1);
    const clusters::View view = camera_at({0, 0, 3});
    std::size_t fewest = d.t.info->clusters.size(), most = 0;
    // The GPU's list against the CPU's choice over the pages that are resident now.
    const auto compare = [&] {
        frames(g, w, 2);
        const std::vector<std::uint8_t> resident = scene.cluster_resident(mesh);
        REQUIRE(resident.size() == d.t.pages.size());
        std::vector<std::vector<std::array<std::uint32_t, 2>>> parts;
        REQUIRE(scene.read_cluster_list(*RendererTestAccess::gpu(g.renderer), parts));
        REQUIRE(parts.size() == 1);
        std::vector<std::uint32_t> got;
        for (const auto& pair : parts[0]) got.push_back(d.t.recordId.at(pair[1]));
        std::sort(got.begin(), got.end());
        CHECK(open_edges(d, got) == 0);
        const auto in = [](const std::vector<std::uint32_t>& list, std::uint32_t c) {
            return std::binary_search(list.begin(), list.end(), c);
        };
        const auto want = cut_of(d, resident, view, kPixels);
        const auto finer = cut_of(d, resident, view, kPixels * 0.999f);
        const auto coarser = cut_of(d, resident, view, kPixels * 1.001f);
        std::vector<std::uint32_t> differ;
        std::set_symmetric_difference(got.begin(), got.end(), want.begin(), want.end(), std::back_inserter(differ));
        for (const std::uint32_t c : differ)
            CHECK_FALSE((in(want, c) == in(finer, c) && in(want, c) == in(coarser, c)));
        fewest = std::min(fewest, got.size());
        most = std::max(most, got.size());
    };
    compare();  // the roots only
    const std::size_t roots = scene.cluster_model_bytes();
    int rounds = 0;
    while (rounds < 32 && g.renderer.complete_mesh_clusters() > 0) {
        ++rounds;
        compare();
    }
    CHECK(rounds >= 1);
    CHECK(rounds < 32);
    // Everything the view asks for is there: the cut is that of the whole file.
    const std::vector<std::uint8_t> all(d.t.pages.size(), 1);
    CHECK(cut_of(d, scene.cluster_resident(mesh), view, kPixels) == cut_of(d, all, view, kPixels));
    // Half the room: leaves go first, and what is left is still a closed cut.
    const std::size_t whole = scene.cluster_model_bytes();
    REQUIRE(whole > roots + 8 * render::kClusterSlotBytes);
    for (const std::size_t budget : {roots + (whole - roots) / 2, roots + (whole - roots) / 4}) {
        CAPTURE(budget);
        scene.set_cluster_budget(budget);
        compare();
        CHECK(scene.cluster_model_bytes() <= budget);
    }
    scene.set_cluster_budget(render::kClusterBudgetBytes);
    MESSAGE("rounds " << rounds << ", clusters from " << fewest << " to " << most);
    CHECK(fewest * 2 < most);
}

namespace {

// Puts the shared renderer's budget back.
struct BudgetBack {
    render::GpuScene& scene;
    ~BudgetBack() { scene.set_cluster_budget(render::kClusterBudgetBytes); }
};

struct Sizes {
    std::size_t roots = 0, all = 0;  // bytes of slots: tables with the root pages, tables with every page
};

Sizes sizes_of(const std::vector<std::string>& meshes) {
    Sizes s;
    for (const std::string& mesh : meshes) {
        const render::ClusterTables t = render::load_cluster_tables(mesh, ImportLimits{});
        REQUIRE_MESSAGE(t.why.empty(), t.why);
        std::size_t slots = t.table_slots();
        for (std::uint32_t p = 0; p < t.pages.size(); ++p) {
            if (p == t.residentPages) s.roots += slots * render::kClusterSlotBytes;
            slots += t.page_slots(p);
        }
        s.all += slots * render::kClusterSlotBytes;
    }
    return s;
}

std::vector<std::string> a_row(const std::string& name, int count) {
    std::vector<std::string> meshes;
    for (int i = 0; i < count; ++i) {
        Shape s = dense(0.03f + 0.01f * float(i));
        s.rings = 128;
        s.sectors = 256;
        s.doubleSided = false;
        meshes.push_back(write_model(name + std::to_string(i), s));
    }
    return meshes;
}

// Frames until nothing more arrives or leaves for thirty of them.
Image at_rest(Gfx& g, World& w, render::GpuScene& scene, std::size_t budget) {
    Image img;
    std::uint64_t moved = ~std::uint64_t(0);
    int still = 0, over = 0;
    for (int i = 0; i < 3000 && still < 30; ++i) {
        img = g.render(w);
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
        const render::ClusterStreamStats s = scene.cluster_stream_stats();
        over += s.poolBytes > budget || s.bytes > budget ? 1 : 0;
        const std::uint64_t now = s.totalLoads + s.totalEvictions;
        still = now == moved && !g.renderer.clusters_loading() ? still + 1 : 0;
        moved = now;
    }
    CHECK(still == 30);  // a still camera comes to a fixed point
    CHECK(over == 0);
    return img;
}

std::vector<Vec3> stops() { return {{0, 0, 2.2f}, {10, 0.4f, 2.2f}, {5, 0, 12}, {2.5f, 0, 1.6f}, {0, 0, 2.2f}}; }

// A loop that draws on demand, as the editor: the frame a change caused, then frames only while streaming asks for them.
// The frames it asked for, or -1 when it never stopped asking; `img` is the last picture.
int drawn_on_demand(Gfx& g, World& w, Image& img) {
    img = g.render(w);
    for (int i = 0; i < 1500; ++i) {
        if (!g.renderer.cluster_streaming_pending()) return i;
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
        img = g.render(w);
    }
    return -1;
}

std::vector<std::uint8_t> resident_of(const render::GpuScene& scene, const std::vector<std::string>& meshes) {
    std::vector<std::uint8_t> out;
    for (const std::string& mesh : meshes) {
        const std::vector<std::uint8_t> r = scene.cluster_resident(mesh);
        out.insert(out.end(), r.begin(), r.end());
    }
    return out;
}

// Drawing on once streaming asks for nothing moves nothing: what the loop on demand left is where a loop that always
// draws ends.
void check_at_rest_on_demand(Gfx& g, World& w, render::GpuScene& scene, const std::vector<std::string>& meshes,
                             std::size_t budget) {
    Image img;
    const int asked = drawn_on_demand(g, w, img);
    MESSAGE("streaming asked for " << asked << " frames");
    CHECK(asked >= 0);
    CHECK(asked < 600);
    const std::vector<std::uint8_t> resident = resident_of(scene, meshes);
    const render::ClusterStreamStats then = scene.cluster_stream_stats();
    CHECK(then.bytes <= budget);
    Image later;
    for (int i = 0; i < 100; ++i) {
        later = g.render(w);
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
        REQUIRE_FALSE(g.renderer.cluster_streaming_pending());
    }
    CHECK(scene.cluster_stream_stats().totalLoads == then.totalLoads);
    CHECK(scene.cluster_stream_stats().totalEvictions == then.totalEvictions);
    CHECK(resident_of(scene, meshes) == resident);
    CHECK(later.rgba == img.rgba);
}

// The last page of the file of `mesh`, which holds the finest clusters, damaged as a disk loses a bit: the time stays.
std::vector<std::uint8_t> damage_last_page(const std::string& file) {
    std::vector<std::uint8_t> bytes = fs::read_bytes(file).value();
    bytes[bytes.size() - 9] ^= 0x40;
    std::error_code ec;
    const std::filesystem::file_time_type made = std::filesystem::last_write_time(fs::resolve(file), ec);
    REQUIRE_FALSE(ec);
    REQUIRE(fs::write_bytes(file, bytes.data(), bytes.size()).ok());
    std::filesystem::last_write_time(fs::resolve(file), made, ec);
    REQUIRE_FALSE(ec);
    bytes[bytes.size() - 9] ^= 0x40;
    return bytes;  // as they were
}

int times_said(const std::string& text, const std::string& part) {
    int n = 0;
    for (std::size_t at = text.find(part); at != std::string::npos; at = text.find(part, at + 1)) ++n;
    return n;
}

}  // namespace

TEST_CASE("mesh cluster streaming: a fly-through keeps the budget, holds no hole and comes to rest") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!able(g)) return;
    const ClustersOff restore;
    render::GpuScene& scene = *RendererTestAccess::gpu_scene(g.renderer);
    const BudgetBack back{scene};
    g.renderer.clear_asset_cache();
    const std::vector<std::string> meshes = a_row("mc_fly", 5);
    const Sizes size = sizes_of(meshes);
    World w;
    const Entity cam = add_camera(w, stops()[0]);
    add_sun(w);
    for (std::size_t i = 0; i < meshes.size(); ++i) add_mesh(w, meshes[i], {2.5f * float(i), 0, 0});
    const auto go = [&](Vec3 pos) { w.get<Transform>(cam)->position = pos; };

    // Everything resident as the views ask: the pictures to come back to.
    clustered(g, w);
    std::vector<Image> want;
    for (const Vec3 stop : stops()) {
        go(stop);
        frames(g, w, 2);
        served(g, w);
        want.push_back(frames(g, w, 4));
    }

    const std::size_t budget = size.roots + (size.all - size.roots) / 3;
    g.renderer.clear_asset_cache();
    scene.set_cluster_budget(budget);
    go(stops()[0]);
    settle(g, w);
    frames(g, w, 2);
    const std::uint64_t before = scene.cluster_stream_stats().totalEvictions;
    int over = 0, missing = 0;
    Vec3 from = stops()[0];
    const auto fly = [&](Vec3 to, std::size_t limit) {
        for (int i = 1; i <= 12; ++i) {
            const float t = float(i) / 12.0f;
            go({from.x + (to.x - from.x) * t, from.y + (to.y - from.y) * t, from.z + (to.z - from.z) * t});
            const Image got = g.render(w);
            std::this_thread::sleep_for(std::chrono::milliseconds(2));
            const render::ClusterStreamStats s = scene.cluster_stream_stats();
            over += s.poolBytes > limit || s.bytes > limit ? 1 : 0;
            missing += covered(got) > 0 ? 0 : 1;
        }
        from = to;
    };
    for (std::size_t i = 0; i < stops().size(); ++i) {
        CAPTURE(i);
        fly(stops()[i], budget);
        const Image got = at_rest(g, w, scene, budget);
        CHECK(holes(want[i], got) == 0);
        CHECK(holes(got, want[i]) == 0);
        const int off = off_pixels(want[i], got, 8);
        MESSAGE("stop " << i << ": " << off << " pixels off, " << scene.cluster_stream_stats().bytes / 1024 << " of "
                        << budget / 1024 << " KB, " << scene.cluster_stream_stats().refusedPages << " pages refused");
        CHECK(off <= got.width * got.height / 500);
    }
    CHECK(over == 0);
    CHECK(missing == 0);
    CHECK(scene.cluster_stream_stats().totalEvictions > before);

    // The budget lowered while the game runs: it holds from the next frame, and no hole opens.
    const std::size_t less = size.roots + (size.all - size.roots) / 12;
    scene.set_cluster_budget(less);
    g.render(w);
    CHECK(scene.cluster_stream_stats().poolBytes <= less);
    CHECK(scene.cluster_stream_stats().bytes <= less);
    CHECK(scene.cluster_models() == meshes.size());
    for (std::size_t i = 0; i < stops().size(); ++i) {
        CAPTURE(i);
        fly(stops()[i], less);
        const Image got = at_rest(g, w, scene, less);
        CHECK(holes(want[i], got) == 0);
    }
    CHECK(over == 0);
    MESSAGE("models of " << size.all / 1024 << " KB, roots " << size.roots / 1024 << " KB");
}

TEST_CASE("mesh cluster streaming: drawing only while it asks for frames ends where drawing on does") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!able(g)) return;
    const ClustersOff restore;
    render::GpuScene& scene = *RendererTestAccess::gpu_scene(g.renderer);
    const BudgetBack back{scene};
    struct ReadBackOn {
        render::GpuScene& scene;
        ~ReadBackOn() { scene.set_cluster_read_back(true); }
    } const readBack{scene};
    g.renderer.clear_asset_cache();
    const std::vector<std::string> meshes = a_row("mc_ask", 3);
    const Sizes size = sizes_of(meshes);
    World w;
    const Entity cam = add_camera(w, {0, 0, 2.2f});
    add_sun(w);
    for (std::size_t i = 0; i < meshes.size(); ++i) add_mesh(w, meshes[i], {2.5f * float(i), 0, 0});
    const auto go = [&](Vec3 pos) { w.get<Transform>(cam)->position = pos; };
    g.renderer.set_gpu_driven(true);
    g.renderer.set_mesh_clusters(false, 0.3f);
    const Image whole = frames(g, w, 6);
    CHECK_FALSE(g.renderer.cluster_streaming_pending());  // nothing clustered
    g.renderer.set_mesh_clusters(true, 0.3f);

    // All that is asked for fits; then not all of it, a third of the finer pages; then hardly any of them.
    const std::size_t tight = size.roots + (size.all - size.roots) / 3;
    const std::size_t tiny = size.roots + 4 * render::kClusterSlotBytes;
    for (const std::size_t budget : {std::size_t(render::kClusterBudgetBytes), tight, tiny}) {
        CAPTURE(budget);
        g.renderer.clear_asset_cache();
        scene.set_cluster_budget(budget);
        for (const Vec3 stop : {Vec3{0, 0, 2.2f}, Vec3{5, 0, 12}, Vec3{5, 0, 1.6f}}) {
            CAPTURE(stop.x);
            CAPTURE(stop.z);
            go(stop);
            check_at_rest_on_demand(g, w, scene, meshes, budget);
            CHECK(scene.cluster_models() == meshes.size());
        }
    }
    // Every page the view asks for is there: the picture of the whole mesh, but for the error allowed.
    scene.set_cluster_budget(render::kClusterBudgetBytes);
    go({0, 0, 2.2f});
    Image img;
    CHECK(drawn_on_demand(g, w, img) >= 0);
    CHECK(scene.cluster_stream_stats().missingPages == 0);
    CHECK(holes(whole, img) == 0);

    // A device that cannot read a buffer back: every page the budget holds, and then nothing.
    g.renderer.clear_asset_cache();
    scene.set_cluster_read_back(false);
    scene.set_cluster_budget(tight);
    check_at_rest_on_demand(g, w, scene, meshes, tight);
}

TEST_CASE("mesh cluster streaming: a capture is the same whatever was loaded before it, with two cameras") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!able(g)) return;
    const ClustersOff restore;
    render::GpuScene& scene = *RendererTestAccess::gpu_scene(g.renderer);
    const BudgetBack back{scene};
    g.renderer.clear_asset_cache();
    const std::vector<std::string> meshes = a_row("mc_cap", 3);
    const Sizes size = sizes_of(meshes);
    World w;
    const Entity cam = add_camera(w, {0, 0, 2});
    const Entity second = add_camera(w, {5, 0, 1.7f});
    w.get<Camera>(cam)->viewport = Rect{0, 0, 0.5f, 1};
    w.get<Camera>(second)->viewport = Rect{0.5f, 0, 0.5f, 1};
    add_sun(w);
    for (std::size_t i = 0; i < meshes.size(); ++i) add_mesh(w, meshes[i], {2.5f * float(i), 0, 0});
    const std::size_t budget = size.roots + (size.all - size.roots) / 5;  // not all the two cameras ask for
    const auto look = [&](Vec3 a, Vec3 b) {
        w.get<Transform>(cam)->position = a;
        w.get<Transform>(second)->position = b;
    };
    // The picture after `history`: a list of places the cameras were before.
    const auto taken = [&](const std::vector<std::pair<Vec3, Vec3>>& history, std::vector<std::uint8_t>& resident,
                           bool everything = false) {
        g.renderer.clear_asset_cache();
        scene.set_cluster_budget(everything ? render::kClusterBudgetBytes : budget);
        look({0, 0, 2}, {5, 0, 1.7f});
        g.renderer.set_gpu_driven(true);
        g.renderer.set_mesh_clusters(true, 0.3f);
        settle(g, w);
        if (everything) {  // every page the capture's view asks for, then the budget lowered around them
            look({1, 0.2f, 2}, {4, 0, 1.6f});
            frames(g, w, 2);
            served(g, w);
            scene.set_cluster_budget(budget);
        }
        for (const auto& [a, b] : history) {
            look(a, b);
            for (int i = 0; i < 40; ++i) {
                g.render(w);
                std::this_thread::sleep_for(std::chrono::milliseconds(2));
            }
        }
        look({1, 0.2f, 2}, {4, 0, 1.6f});
        frames(g, w, 2);
        served(g, w);
        const Image img = frames(g, w, 4);
        resident.clear();
        for (const std::string& mesh : meshes) {
            const std::vector<std::uint8_t> r = scene.cluster_resident(mesh);
            resident.insert(resident.end(), r.begin(), r.end());
        }
        CHECK(scene.cluster_stream_stats().bytes <= budget);
        return img;
    };
    std::vector<std::uint8_t> a, b, c, d;
    const Image one = taken({}, a);
    const Image two = taken({{{5, 0, 1.3f}, {0, 0, 1.3f}}}, b);
    const Image three = taken({{{2.5f, 0, 1.2f}, {2.5f, 0, 8}}, {{0, 0, 14}, {5, 0, 14}}}, c);
    const Image four = taken({}, d, true);
    CHECK(covered(one) > one.width * one.height / 20);
    CHECK(a == b);
    CHECK(a == c);
    CHECK(a == d);
    CHECK(one.rgba == two.rgba);
    CHECK(one.rgba == three.rgba);
    CHECK(one.rgba == four.rgba);
}

TEST_CASE("mesh cluster streaming: a damaged page leaves the model at the last good level, and says so once") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!able(g)) return;
    const ClustersOff restore;
    g.renderer.clear_asset_cache();
    const std::string mesh = write_model("mc_damaged_page", dense());
    const render::ClusterTables t = render::load_cluster_tables(mesh, ImportLimits{});
    REQUIRE_MESSAGE(t.why.empty(), t.why);
    REQUIRE(t.pages.size() > t.residentPages + 1u);
    World w;
    const Entity cam = add_camera(w, {0, 0, 3});
    add_sun(w);
    add_mesh(w, mesh, {0, 0, 0});
    g.renderer.set_gpu_driven(true);
    g.renderer.set_mesh_clusters(false, 1.0f);
    const Image want = frames(g, w, 6);
    // From far away the roots are all it takes; the file is damaged on disk while it is in use, in its last page, which
    // holds the finest clusters.
    w.get<Transform>(cam)->position = {0, 0, 60};
    clustered(g, w);
    std::vector<std::uint8_t> bytes = fs::read_bytes(t.file).value();
    bytes[bytes.size() - 9] ^= 0x40;
    // As a disk loses a bit: the file's time stays.
    std::error_code ec;
    const std::filesystem::file_time_type made = std::filesystem::last_write_time(fs::resolve(t.file), ec);
    REQUIRE_FALSE(ec);
    REQUIRE(fs::write_bytes(t.file, bytes.data(), bytes.size()).ok());
    std::filesystem::last_write_time(fs::resolve(t.file), made, ec);
    REQUIRE_FALSE(ec);
    clear_recent_logs();
    w.get<Transform>(cam)->position = {0, 0, 3};
    g.renderer.set_mesh_clusters(true, 0.01f);
    frames(g, w, 2);
    served(g, w);
    const Image got = frames(g, w, 6);
    frames(g, w, 40);  // past the next time the models are looked over
    Image rest;
    CHECK(drawn_on_demand(g, w, rest) >= 0);
    render::GpuScene& scene = *RendererTestAccess::gpu_scene(g.renderer);
    const std::vector<std::uint8_t> resident = scene.cluster_resident(mesh);
    REQUIRE(resident.size() == t.pages.size());
    CHECK(resident.back() == 0);
    CHECK(g.renderer.stats().clusterInstances == 1);
    CHECK(holes(want, got) == 0);
    const std::string said = warnings();
    const std::size_t first = said.find("stays as detailed as it is now");
    CHECK(first != std::string::npos);
    CHECK(said.find("stays as detailed as it is now", first + 1) == std::string::npos);
    // Nothing is read again and again.
    const std::uint64_t loads = scene.cluster_stream_stats().totalLoads;
    for (int i = 0; i < 20; ++i) {
        g.render(w);
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
    }
    CHECK(scene.cluster_stream_stats().totalLoads == loads);
    // The file made again: what was damaged is read anew.
    std::this_thread::sleep_for(std::chrono::milliseconds(50));  // past a file time's grain
    bytes[bytes.size() - 9] ^= 0x40;
    REQUIRE(fs::write_bytes(t.file, bytes.data(), bytes.size()).ok());
    frames(g, w, 40);
    CHECK(drawn_on_demand(g, w, rest) >= 0);
    CHECK(scene.cluster_resident(mesh).back() == 1);
}

TEST_CASE("mesh cluster streaming: after a long move, the first change after a stop is still streamed") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!able(g)) return;
    const ClustersOff restore;
    render::GpuScene& scene = *RendererTestAccess::gpu_scene(g.renderer);
    g.renderer.clear_asset_cache();
    const std::vector<std::string> meshes = a_row("mc_stop", 3);
    World w;
    const Entity cam = add_camera(w, {5, 0, 12});
    add_sun(w);
    for (std::size_t i = 0; i < meshes.size(); ++i) add_mesh(w, meshes[i], {2.5f * float(i), 0, 0});
    const auto go = [&](Vec3 pos) { w.get<Transform>(cam)->position = pos; };
    g.renderer.set_gpu_driven(true);
    g.renderer.set_mesh_clusters(true, 0.3f);
    const Vec3 closer{5, 0, 1.6f};

    // The pages of a loop that draws every frame.
    settle(g, w);
    Image img;
    CHECK(drawn_on_demand(g, w, img) >= 0);
    go(closer);
    const Image want = at_rest(g, w, scene, render::kClusterBudgetBytes);
    const std::vector<std::uint8_t> pages = resident_of(scene, meshes);

    g.renderer.clear_asset_cache();
    go({5, 0, 12});
    settle(g, w);
    CHECK(drawn_on_demand(g, w, img) >= 0);
    REQUIRE(resident_of(scene, meshes) != pages);
    // A game played for a while: the camera moves in every frame, far longer than a read is waited for. Then the loop
    // hears that nothing is on its way, and one change comes.
    for (int i = 1; i <= 300; ++i) {
        go({5.0f + 0.001f * float(i), 0, 12});
        g.render(w);
    }
    CHECK_FALSE(g.renderer.cluster_streaming_pending());
    go(closer);
    CHECK(drawn_on_demand(g, w, img) >= 0);
    CHECK(resident_of(scene, meshes) == pages);
    CHECK(img.rgba == want.rgba);
}

TEST_CASE("mesh cluster streaming: a file beside the model is the one watched, and is read anew when it changes") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!able(g)) return;
    const ClustersOff restore;
    render::GpuScene& scene = *RendererTestAccess::gpu_scene(g.renderer);
    g.renderer.clear_asset_cache();
    const std::string mesh = write_model("mc_beside", dense());
    const render::ClusterTables cached = render::load_cluster_tables(mesh, ImportLimits{});
    REQUIRE_MESSAGE(cached.why.empty(), cached.why);
    REQUIRE(cached.pages.size() > cached.residentPages + 1u);
    const std::string file = mesh + ".fclu";
    const std::vector<std::uint8_t> bytes = fs::read_bytes(cached.file).value();
    REQUIRE(fs::write_bytes(file, bytes.data(), bytes.size()).ok());
    const render::ClusterTables t = render::load_cluster_tables(mesh, ImportLimits{});
    REQUIRE(t.file == file);
    CHECK(t.fileTime == fs::modified_time(file));
    World w;
    const Entity cam = add_camera(w, {0, 0, 60});
    add_sun(w);
    add_mesh(w, mesh, {0, 0, 0});
    clustered(g, w);  // the roots
    const std::vector<std::uint8_t> good = damage_last_page(file);
    clear_recent_logs();
    w.get<Transform>(cam)->position = {0, 0, 3};
    g.renderer.set_mesh_clusters(true, 0.01f);
    frames(g, w, 2);
    served(g, w);
    frames(g, w, 40);  // past the next time the models are looked over
    Image rest;
    CHECK(drawn_on_demand(g, w, rest) >= 0);
    CHECK(times_said(warnings(), "stays as detailed as it is now") == 1);
    REQUIRE(scene.cluster_resident(mesh).size() == t.pages.size());
    CHECK(scene.cluster_resident(mesh).back() == 0);
    // The file made again is read anew.
    std::this_thread::sleep_for(std::chrono::milliseconds(50));  // past a file time's grain
    REQUIRE(fs::write_bytes(file, good.data(), good.size()).ok());
    frames(g, w, 40);
    CHECK(drawn_on_demand(g, w, rest) >= 0);
    CHECK(scene.cluster_resident(mesh).back() == 1);
    std::error_code ec;
    std::filesystem::remove(fs::resolve(file), ec);
}

TEST_CASE("mesh cluster streaming: a model with no room enters on demand once nobody draws what held it") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!able(g)) return;
    const ClustersOff restore;
    render::GpuScene& scene = *RendererTestAccess::gpu_scene(g.renderer);
    const BudgetBack back{scene};
    struct ReadBackOn {
        render::GpuScene& scene;
        ~ReadBackOn() { scene.set_cluster_read_back(true); }
    } const readBack{scene};
    g.renderer.clear_asset_cache();
    const std::vector<std::string> meshes = a_row("mc_age", 2);
    const std::size_t budget =
        sizes_of({meshes[0]}).roots + sizes_of({meshes[1]}).roots - render::kClusterSlotBytes;  // one of the two
    // Nothing is read back: only the store itself can ask for another frame.
    scene.set_cluster_read_back(false);
    scene.set_cluster_budget(budget);
    World w;
    add_camera(w, {1.25f, 0, 5});
    add_sun(w);
    const Entity first = add_mesh(w, meshes[0], {0, 0, 0});
    add_mesh(w, meshes[1], {2.5f, 0, 0});
    g.renderer.set_gpu_driven(true);
    g.renderer.set_mesh_clusters(true, 0.3f);
    settle(g, w);
    Image img;
    CHECK(drawn_on_demand(g, w, img) >= 0);
    REQUIRE(scene.cluster_models() == 1);
    REQUIRE(scene.cluster_resident(meshes[1]).empty());
    w.destroy(first);
    CHECK(drawn_on_demand(g, w, img) >= 0);
    CHECK(scene.cluster_models() == 1);
    CHECK_FALSE(scene.cluster_resident(meshes[1]).empty());
    CHECK(g.renderer.stats().clusterInstances == 1);
}

TEST_CASE("mesh cluster streaming: off takes no memory, and models come and go while their pages load") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!able(g)) return;
    const ClustersOff restore;
    render::GpuScene& scene = *RendererTestAccess::gpu_scene(g.renderer);
    const BudgetBack back{scene};
    g.renderer.clear_asset_cache();
    const std::vector<std::string> meshes = a_row("mc_churn", 3);
    const Sizes size = sizes_of(meshes);
    World w;
    add_camera(w, {2.5f, 0, 4});
    add_sun(w);
    std::vector<Entity> placed;
    for (std::size_t i = 0; i < meshes.size(); ++i) placed.push_back(add_mesh(w, meshes[i], {2.5f * float(i), 0, 0}));
    g.renderer.set_gpu_driven(true);
    g.renderer.set_mesh_clusters(false, 0.1f);
    const Image want = frames(g, w, 6);
    const render::ClusterStreamStats off = scene.cluster_stream_stats();
    CHECK(off.poolBytes == 0);
    CHECK(off.pages == 0);
    CHECK(scene.cluster_models() == 0);
    CHECK_FALSE(g.renderer.clusters_loading());

    const std::size_t budget = size.roots + (size.all - size.roots) / 2;
    scene.set_cluster_budget(budget);
    g.renderer.set_mesh_clusters(true, 0.1f);
    std::mt19937 rng(9);
    int over = 0;
    for (int i = 0; i < 120; ++i) {
        const std::size_t which = rng() % meshes.size();
        if (rng() % 3u == 0) {
            if (placed[which] != Entity{}) {
                w.destroy(placed[which]);
                placed[which] = Entity{};
            } else {
                placed[which] = add_mesh(w, meshes[which], {2.5f * float(which), 0, 0});
            }
        }
        if (i == 60) g.renderer.clear_asset_cache();  // a scene change, with pages in flight
        g.render(w);
        std::this_thread::sleep_for(std::chrono::milliseconds(1));
        const render::ClusterStreamStats s = scene.cluster_stream_stats();
        over += s.poolBytes > budget || s.bytes > budget ? 1 : 0;
    }
    CHECK(over == 0);
    for (std::size_t i = 0; i < meshes.size(); ++i)
        if (placed[i] == Entity{}) placed[i] = add_mesh(w, meshes[i], {2.5f * float(i), 0, 0});
    frames(g, w, 4);
    const Image got = at_rest(g, w, scene, budget);
    CHECK(scene.cluster_models() == meshes.size());
    CHECK(holes(want, got) == 0);
    CHECK(holes(got, want) == 0);
}

TEST_CASE("mesh cluster streaming: a budget too small for the roots refuses the model, and the debug view shows what "
          "is missing") {
    // The setting: unwritten is the platform's default, a written one is clamped to what the pool can be.
    CHECK(render::cluster_budget_bytes(0) == render::kClusterBudgetBytes);
    CHECK(render::cluster_budget_bytes(1) == std::size_t(render::kMeshClusterMinBudgetMB) << 20);
    CHECK(render::cluster_budget_bytes(64) == std::size_t(64) << 20);
    CHECK(render::cluster_budget_bytes(100000) == std::size_t(render::kMeshClusterMaxBudgetMB) << 20);

    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!able(g)) return;
    const ClustersOff restore;
    render::GpuScene& scene = *RendererTestAccess::gpu_scene(g.renderer);
    const BudgetBack back{scene};
    g.renderer.clear_asset_cache();
    const std::string mesh = write_model("mc_view", dense(0.04f));
    const Sizes size = sizes_of({mesh});
    World w;
    const Entity cam = add_camera(w, {0, 0, 30});
    add_sun(w);
    add_mesh(w, mesh, {0, 0, 0});

    // Not even the roots fit: the mesh stays whole, one message says what to do, and a larger budget takes it.
    clear_recent_logs();
    scene.set_cluster_budget(render::kClusterSlotBytes);
    g.renderer.set_gpu_driven(true);
    g.renderer.set_mesh_clusters(true, 1.0f);
    settle(g, w);
    CHECK(covered(frames(g, w)) > 0);
    CHECK(scene.cluster_models() == 0);
    CHECK(has(warnings(), "coarsest clusters and tables"));
    CHECK(has(warnings(), "render.meshClusterBudget"));
    scene.set_cluster_budget(render::kClusterBudgetBytes);
    for (int i = 0; i < 3000 && g.renderer.stats().clusterInstances == 0; ++i) {
        g.render(w);
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
    }
    CHECK(g.renderer.stats().clusterInstances == 1);

    // Near, with every page: the view is green and nothing is missing.
    w.get<Transform>(cam)->position = {0, 0, 2.2f};
    const auto count = [](const Image& img, bool red) {
        int n = 0;
        for (int y = 0; y < img.height; ++y)
            for (int x = 0; x < img.width; ++x) {
                const Color c = img.pixel(x, y);
                const bool is =
                    red ? c.r > 2 * c.g && c.r > 2 * c.b && c.r > 0.25f : c.g > 2 * c.r && c.g > 2 * c.b && c.g > 0.25f;
                n += is ? 1 : 0;
            }
        return n;
    };
    g.renderer.set_debug_view(DebugView::ClusterStreaming);
    frames(g, w, 2);
    served(g, w);
    const Image whole_view = frames(g, w, 4);
    CHECK(count(whole_view, false) > 500);
    CHECK(count(whole_view, true) == 0);
    RenderStats stats = g.renderer.stats();
    CHECK(stats.clusterMissingPages == 0);
    CHECK(stats.clusterResidentPages <= stats.clusterPages);
    CHECK(stats.clusterResidentBytes <= stats.clusterBudgetBytes);
    CHECK(stats.clusterBudgetBytes == static_cast<long long>(render::kClusterBudgetBytes));

    // With room for the roots only: red where finer clusters are wanted, and the statistics say so.
    g.renderer.clear_asset_cache();
    scene.set_cluster_budget(size.roots);
    settle(g, w);
    for (int i = 0; i < 100; ++i) {
        g.render(w);
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
    }
    const Image short_view = g.render(w);
    stats = g.renderer.stats();
    g.renderer.set_debug_view(DebugView::None);
    CHECK(count(short_view, true) > 500);
    CHECK(stats.clusterMissingPages > 0);
    CHECK(stats.clusterRefusedPages > 0);
    CHECK(stats.clusterResidentBytes <= static_cast<long long>(size.roots));
}

TEST_CASE("mesh clusters: virtual shadow pages are drawn from the cut, left alone when still, and old when finer "
          "clusters arrive") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!able(g) || !g.renderer.supports("virtualShadows")) return;
    const ClustersOff restore;
    g.renderer.clear_asset_cache();
    Shape shape;
    shape.rings = 192;
    shape.sectors = 384;
    const std::string mesh = write_model("mc_pages", shape);
    World w;
    const Entity cam = add_camera(w, {0, 3, 40});
    w.get<Transform>(cam)->rotation = {-4, 0, 0};
    add_sun(w, {-50, 30, 0});
    w.settings().shadowMethod = ShadowMethod::Virtual;
    w.settings().shadowDistance = 80;
    add_mesh(w, "plane", {0, -1.2f, 0}, 40.0f);
    const Entity first = add_mesh(w, mesh, {-1.5f, 0, 0});
    add_mesh(w, mesh, {1.5f, 0, 0});
    // Draws until ten frames in a row read no cluster and draw no shadow page.
    const auto quiet = [&] {
        int still = 0;
        for (int i = 0; i < 3000 && still < 10; ++i) {
            g.render(w);
            const bool busy = g.renderer.clusters_loading() || g.renderer.complete_shadow_pages() > 0 ||
                              g.renderer.stats().shadowPagesDrawn > 0;
            still = busy ? 0 : still + 1;
            std::this_thread::sleep_for(std::chrono::milliseconds(1));
        }
        REQUIRE(still == 10);
        return g.draw(w);
    };

    g.renderer.set_gpu_driven(true);
    g.renderer.set_mesh_clusters(false, 1.0f);
    const Image drawnWhole = quiet();
    clustered(g, w);
    const Image kept = quiet();
    REQUIRE(g.renderer.stats().clusterInstances > 0);
    CHECK(g.renderer.stats().shadowPagesResident > 0);
    CHECK(off_pixels(drawnWhole, kept, 24) < kept.width * kept.height / 200);

    w.get<Transform>(first)->position.y += 0.4f;
    g.render(w);
    CHECK(g.renderer.stats().shadowPagesDrawn > 0);
    const Image moved = quiet();
    w.bump_scene_generation();
    clustered(g, w);
    CHECK(off_pixels(quiet(), moved, 8) < moved.width * moved.height / 500);

    // What makes pages old when clusters arrive: the records of their model, once.
    render::GpuScene* records = RendererTestAccess::gpu_scene(g.renderer);
    const render::GpuRayLens lens{{0, 3, 40}, 1.0f, {}};
    render::GpuPageSync sync;
    std::vector<Vec3> boxes;
    CHECK(records->page_changes(sync, lens, 540, false, boxes));
    CHECK(records->page_changes(sync, lens, 540, false, boxes));
    CHECK(boxes.empty());
    {
        // A camera that trembles where the shadow's cut changes fineness redraws the pages once, not in every frame.
        render::GpuPageSync trembling = sync;
        render::GpuRayLens at = lens;
        for (int i = 0; i < 4000 && boxes.empty(); ++i) {
            at.position.z += 0.05f;
            records->page_changes(trembling, at, 540, false, boxes);
        }
        REQUIRE_FALSE(boxes.empty());
        const float there = at.position.z;
        for (int i = 0; i < 12; ++i) {
            if (i == 4) boxes.clear();  // the other instance has crossed too by now
            at.position.z = there - (i % 2 ? 0.0f : 0.05f);
            records->page_changes(trembling, at, 540, false, boxes);
        }
        CHECK(boxes.empty());
    }
    const int resident = g.renderer.stats().clusterResidentPages;
    w.get<Transform>(cam)->position = {-1.5f, 0.4f, 2.4f};
    served(g, w);
    frames(g, w, 6);
    REQUIRE(g.renderer.stats().clusterResidentPages > resident);
    CHECK(records->page_changes(sync, lens, 540, false, boxes));
    CHECK(boxes.size() == 4);  // the two instances: a pair of corners each
    boxes.clear();
    CHECK(records->page_changes(sync, lens, 540, false, boxes));
    CHECK(boxes.empty());
    // Seen from much nearer the clusters are cut finer, with no page of the file arriving.
    render::GpuRayLens nearer = lens;
    nearer.position = {-1.5f, 0.4f, 2.4f};
    CHECK(records->page_changes(sync, nearer, 540, false, boxes));
    CHECK(boxes.size() == 4);
    boxes.clear();
    CHECK(records->page_changes(sync, nearer, 540, false, boxes));
    CHECK(boxes.empty());
}

TEST_CASE("mesh clusters: a camera that stops drawing after its shadow pages asks for no more frames") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!able(g) || !g.renderer.supports("virtualShadows")) return;
    const ClustersOff restore;
    g.renderer.clear_asset_cache();
    const std::string mesh = write_model("mc_left", Shape{});
    World w;
    add_camera(w, {0, 1, 6});
    add_sun(w, {-50, 30, 0});
    w.settings().shadowMethod = ShadowMethod::Virtual;
    w.settings().shadowDistance = 40;
    add_mesh(w, "plane", {0, -1.2f, 0}, 40.0f);
    const Entity model = add_mesh(w, mesh, {0, 0, 0});
    const Entity other = make(w, "other", {8, 1, 6});
    auto& second = w.add<Camera>(other);
    second.projection = Projection::Perspective;
    second.primary = false;
    const Entity shown = make(w, "view", {170, 10, 0});
    auto& view = w.add<CameraView>(shown);
    view.camera = "other";
    view.size = {140, 90};
    view.pivot = {0, 1};
    g.renderer.set_gpu_driven(true);
    g.renderer.set_mesh_clusters(true, 1.0f);
    // True once a loop that draws on demand would stop.
    const auto rests = [&] {
        for (int i = 0; i < 600; ++i) {
            g.render(w);
            if (!g.renderer.clusters_loading() && !g.renderer.cluster_streaming_pending()) return true;
            std::this_thread::sleep_for(std::chrono::milliseconds(1));
        }
        return false;
    };
    settle(g, w);
    REQUIRE(rests());
    REQUIRE(g.renderer.stats().clusterInstances > 0);

    // Both cameras draw pages of the model that moved, and then only one goes on.
    w.get<Transform>(model)->position.y += 0.4f;
    g.render(w);
    CHECK(g.renderer.stats().shadowPagesDrawn > 0);
    w.destroy(shown);
    w.flush();
    CHECK(rests());
}

// ---------------------------------------------------------------- wind (COLOR_1 weights in the cluster pages)

namespace {

// Trees of one model in a wind, on a floor that takes their shadows.
struct WindScene {
    World w;
    Entity cam{};
    explicit WindScene(const std::string& name, const Shape& shape) {
        const std::string mesh = write_model(name, shape);
        cam = add_camera(w, {0, 1.2f, 7.0f});
        w.get<Transform>(cam)->rotation = {-10, 0, 0};
        add_sun(w, {-35, 40, 0});
        w.settings().wind = {15.0f, 0.0f, 0.0f};
        add_mesh(w, mesh, {-2.2f, 0, 0});
        const Entity mirrored = add_mesh(w, mesh, {2.2f, 0, 0});
        w.get<Transform>(mirrored)->scale = {-1.0f, 1.0f, 1.0f};
        add_mesh(w, mesh, {0, 0.6f, -4.0f}, 1.8f);
        add_mesh(w, mesh, {0.2f, -0.6f, 1.5f}, 0.5f);
        const Entity floor = add_mesh(w, "cube", {0, -2.4f, -1});
        w.get<Transform>(floor)->scale = {14, 0.3f, 10};
    }
};

}  // namespace

TEST_CASE("mesh clusters: a model with wind weights sways in its clusters as the whole mesh does") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!able(g)) return;
    const ClustersOff restore;
    const VisibilityBack back;
    Shape swaying;
    swaying.wind = true;
    WindScene s("wind_ball", swaying);
    g.renderer.set_cluster_visibility("off");
    for (const float z :
         {7.0f, 14.0f, 40.0f}) {  // near, mixed levels and coarse ones: the borders between them move alike
        s.w.get<Transform>(s.cam)->position = {0, 1.2f, z};
        const Image want = whole(g, s.w);
        const Image got = clustered(g, s.w);
        CHECK(g.renderer.stats().clusterInstances == 4);
        CHECK(g.renderer.stats().clusterTriangles > 0);
        INFO("camera at " << z);
        CHECK(holes(want, got) == 0);
        CHECK(off_pixels(want, got, 24) <= covered(want) / 100);
        if (z == 7.0f) {
            s.w.settings().wind = {0.0f, 0.0f, 0.0f};
            const Image calm = clustered(g, s.w);
            CHECK(differing(calm, got, 16) > covered(want) / 20);  // it did move
            s.w.settings().wind = {15.0f, 0.0f, 0.0f};
        }
    }
    s.w.get<Transform>(s.cam)->position = {0, 1.2f, 7.0f};
    if (!resolves(g)) return;
    g.renderer.set_cluster_visibility("off");
    const Image forward = clustered(g, s.w);
    g.renderer.set_cluster_visibility("on");
    const Image resolved = frames(g, s.w, 4);
    CHECK(g.renderer.stats().clusterMaterialsResolved >= 1);
    CHECK(holes(forward, resolved) == 0);
    CHECK(differing(forward, resolved, 16) <= allowed(g, forward, covered(forward) / 500));
}

TEST_CASE(
    "mesh clusters: cut leaf cards sway in their clusters as the whole mesh does, motion of the frame before too") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!able(g)) return;
    const ClustersOff restore;
    const VisibilityBack back;
    g.renderer.set_cluster_visibility("off");
    Shape cut;
    cut.wind = true;
    cut.twoParts = true;  // the lower half is a clip mask
    {
        WindScene s("wind_cut_ball", cut);
        for (const float z : {7.0f, 14.0f}) {
            s.w.get<Transform>(s.cam)->position = {0, 1.2f, z};
            const Image want = whole(g, s.w);
            const Image got = clustered(g, s.w);
            CHECK(g.renderer.stats().clusterInstances == 4);
            INFO("camera at " << z);
            CHECK(holes(want, got, 2) <= (software_gl(g) ? 4 : 0));
            CHECK(off_pixels(want, got, 24) <= covered(want) / 100);  // the masked half too: it covers a third
            s.w.settings().wind = {0.0f, 0.0f, 0.0f};
            const Image calm = clustered(g, s.w);
            // A lower floor than the opaque model's: `covered` counts the floor too, and the ball is small at 14 m.
            CHECK(differing(calm, got, 16) > covered(want) / 50);
            CHECK(off_pixels(whole(g, s.w), calm, 24) <= covered(want) / 100);  // still air: as the whole mesh
            s.w.settings().wind = {15.0f, 0.0f, 0.0f};
        }
    }
    // The motion vectors (motion blur draws them): the sway of the frame before. Two worlds, so that both run over the same times.
    std::vector<Image> moving;
    for (const bool clusters : {false, true}) {
        WindScene s("wind_cut_ball", cut);
        const Image sharp = clusters ? clustered(g, s.w) : whole(g, s.w);
        auto& p = s.w.add<PostProcess>(make(s.w, "post"));
        p.motionBlurEnabled = true;
        p.motionBlurIntensity = 1.0f;
        Image img, still;
        for (int i = 0; i < 6; ++i) {
            s.w.advance_clock(0.15);
            img = g.render(s.w);
        }
        p.motionBlurEnabled = false;
        still = g.render(s.w);  // the same instant without the blur
        CHECK(differing(sharp, still, 16) > 0);
        CHECK(differing(still, img, 16) > covered(still) / 500);
        moving.push_back(img);
    }
    CHECK(off_pixels(moving[0], moving[1], 24) <= covered(moving[0]) / 100);
}

TEST_CASE(
    "mesh clusters: a swaying model whose sphere at rest is outside the view is drawn when the wind brings it in") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!able(g)) return;
    const ClustersOff restore;
    const VisibilityBack back;
    g.renderer.set_cluster_visibility("off");
    Shape swaying;
    swaying.wind = true;
    const std::string mesh = write_model("wind_edge_ball", swaying);
    World w;
    const Entity cam = add_camera(w, {0, 0, 7.0f});
    add_sun(w, {-35, 40, 0});
    w.settings().wind = {75.0f, 0.0f, 0.0f};  // the lean at its cap: the top goes more than 2 m
    w.settings().windGust = 0.0f;
    const Image empty = frames(g, w);
    const Entity ball = add_mesh(w, mesh, {0, 0, 0});
    auto& m = *w.get<MeshRenderer>(ball);
    m.windFrequency = 0.0f;  // it leans and holds
    m.branchWind = 0.0f;
    m.leafWind = 0.0f;
    REQUIRE(differing(empty, clustered(g, w), 16) > 0);  // loaded, in view
    // Left of the view, the centre of the ball (radius 1) 1.6 outside that plane: no cluster of it at rest reaches in.
    const float k =
        std::tan(w.get<Camera>(cam)->fov * 0.5f * 3.14159265f / 180.0f) * float(empty.width) / float(empty.height);
    w.get<Transform>(ball)->position = {-(7.0f * k + 1.6f * std::sqrt(1.0f + k * k)), 0, 0};
    const Image in = clustered(g, w);
    CHECK(g.renderer.stats().clusterTriangles > 0);
    CHECK(differing(empty, in, 16) > 0);
    w.settings().wind = {0.0f, 0.0f, 0.0f};
    CHECK(differing(empty, frames(g, w, 6), 16) == 0);  // at rest none of it is in the view
}

namespace {

// The counting views (M88) of the shared renderer, their counts read back; it goes back to the picture at the end.
struct CountingViews {
    Renderer& r = gfx().renderer;
    CountingViews() { RendererTestAccess::force_debug_probe(r, true); }
    ~CountingViews() {
        r.set_debug_view(DebugView::None);
        RendererTestAccess::force_debug_probe(r, false);
    }
    // The red channel (the counts, or the texel density) of the view's image after a few frames of `w`.
    std::vector<float> of(World& w, DebugView view) {
        r.set_debug_view(view);
        frames(gfx(), w, 4);
        std::vector<float> rgba;
        int width = 0, height = 0;
        std::string err;
        const bool read = RendererTestAccess::read_debug_view(r, rgba, width, height, &err);
        INFO("read_debug_view: " << err);
        REQUIRE(read);
        std::vector<float> red(rgba.size() / 4);
        for (std::size_t i = 0; i < red.size(); ++i) red[i] = rgba[i * 4];
        return red;
    }
};

double sum_of(const std::vector<float>& v) {
    double s = 0;
    for (float x : v) s += double(x);
    return s;
}

// Pixels of `got` that are not within `tolerance` (a share of the value) of `want`.
std::size_t apart(const std::vector<float>& want, const std::vector<float>& got, float tolerance) {
    REQUIRE(want.size() == got.size());
    std::size_t n = 0;
    for (std::size_t i = 0; i < want.size(); ++i)
        n += std::abs(want[i] - got[i]) > tolerance * std::max(want[i], 1.0f) ? 1u : 0u;
    return n;
}

}  // namespace

TEST_CASE("mesh clusters: the counting debug views count what the GPU scene and the clusters draw") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!able(g)) return;
    ClustersOff off;
    VisibilityBack back;
    CountingViews views;
    write_checker();
    Shape mapped;
    mapped.attributes = true;
    const std::string bumpy = write_model("count_clusters", mapped);
    World w;
    add_camera(w, {0, 0, 5.0f});
    add_sun(w);
    // Two that overlap, the far one partly hidden (never wholly: occlusion culling must keep it), a textured one and a
    // cube of the GPU scene that is not cut in clusters.
    add_mesh(w, bumpy, {-0.8f, 0, 0});
    const Entity behind = add_mesh(w, bumpy, {0.1f, 0.3f, -1.5f});
    w.get<MeshRenderer>(behind)->texture = "assets/mc_checker.png";
    add_mesh(w, "cube", {1.9f, -0.9f, 0});

    g.renderer.set_cluster_visibility("off");
    g.renderer.set_gpu_driven(false);
    const std::vector<float> overdraw = views.of(w, DebugView::Overdraw);
    const std::vector<float> cost = views.of(w, DebugView::Cost);
    const std::vector<float> density = views.of(w, DebugView::UvDensity);
    REQUIRE(g.renderer.stats().clusterInstances == 0);
    const std::size_t some = overdraw.size() / 200;  // edges: the pages hold quantised positions
    REQUIRE(sum_of(overdraw) > double(overdraw.size()) / 20.0);

    // The same scene from the GPU scene's lists, the two models as clusters at their finest.
    views.r.set_debug_view(DebugView::None);
    clustered(g, w, 0.01f);
    const std::vector<float> overdrawClusters = views.of(w, DebugView::Overdraw);
    CHECK(g.renderer.stats().gpuOff.empty());
    CHECK(g.renderer.stats().clusterInstances == 2);
    CHECK(apart(overdraw, overdrawClusters, 0.0f) < some);
    CHECK(sum_of(overdrawClusters) == doctest::Approx(sum_of(overdraw)).epsilon(0.02));
    const std::vector<float> costClusters = views.of(w, DebugView::Cost);
    CHECK(apart(cost, costClusters, 0.0f) < some);
    const std::vector<float> densityClusters = views.of(w, DebugView::UvDensity);
    CHECK(apart(density, densityClusters, 0.1f) < some);

    // The whole meshes of the GPU scene (indirect draws, no clusters).
    g.renderer.set_mesh_clusters(false, 1.0f);
    const std::vector<float> overdrawGpu = views.of(w, DebugView::Overdraw);
    CHECK(g.renderer.stats().gpuOff.empty());
    CHECK(g.renderer.stats().clusterInstances == 0);
    CHECK(apart(overdraw, overdrawGpu, 0.0f) == 0);

    if (!resolves(g)) return;
    // Through the visibility buffer: the id raster rasterises the same layers, the resolve shades each pixel once.
    views.r.set_debug_view(DebugView::None);
    g.renderer.set_cluster_visibility("on");
    clustered(g, w, 0.01f);
    const std::vector<float> overdrawIds = views.of(w, DebugView::Overdraw);
    REQUIRE(g.renderer.stats().clusterMaterialsResolved > 0);
    CHECK(apart(overdrawClusters, overdrawIds, 0.0f) == 0);
    const std::vector<float> costResolved = views.of(w, DebugView::Cost);
    CHECK(sum_of(costResolved) < sum_of(costClusters) * 0.95);
    std::size_t dearer = 0, lost = 0;
    for (std::size_t i = 0; i < costResolved.size(); ++i) {
        dearer += costResolved[i] > costClusters[i] ? 1u : 0u;
        lost += costClusters[i] > 0 && costResolved[i] <= 0 ? 1u : 0u;
    }
    CHECK(dearer == 0);
    CHECK(lost == 0);
}

// ---- M129.4c2: clusters of a skinned mesh ----

namespace {

// A tube 2 m tall with ripples on the two bones of tests/data/skinned_two_bone.gltf (its clip "Bend" turns the upper
// half by 90 degrees), the weights blended around the joint, and its cluster file. 38,400 triangles.
std::string write_arm() {
    constexpr int kRings = 200, kSectors = 96;
    std::vector<float> pos, nrm, weights;
    std::vector<std::uint8_t> joints;
    std::vector<std::uint32_t> indices;
    for (int r = 0; r <= kRings; ++r) {
        const float y = 2.0f * float(r) / float(kRings);
        for (int s = 0; s <= kSectors; ++s) {
            const float theta = float(s % kSectors) / float(kSectors) * 2.0f * kHalfTurn;
            const float radius = 0.25f * (1.0f + 0.05f * std::sin(8.0f * theta) * std::sin(20.0f * y));
            pos.insert(pos.end(), {radius * std::cos(theta), y, -radius * std::sin(theta)});
            nrm.insert(nrm.end(), {std::cos(theta), 0.0f, -std::sin(theta)});
            const float t = std::clamp((y - 0.7f) / 0.6f, 0.0f, 1.0f), upper = t * t * (3.0f - 2.0f * t);
            joints.insert(joints.end(), {0, 1, 0, 0});
            weights.insert(weights.end(), {1.0f - upper, upper, 0.0f, 0.0f});
        }
    }
    const std::uint32_t row = kSectors + 1;
    for (std::uint32_t r = 0; r < kRings; ++r)
        for (std::uint32_t s = 0; s < kSectors; ++s) {
            const std::uint32_t a = r * row + s, b = a + row;
            indices.insert(indices.end(), {a, a + 1, b, a + 1, b + 1, b});
        }

    std::ifstream in(std::string(FA_REPO_ROOT) + "/engine/render/tests/data/skinned_two_bone.gltf", std::ios::binary);
    Json gltf = Json::parse(std::string((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>()));
    std::string bin;
    const std::size_t buffer = gltf["buffers"].size();
    const auto add = [&](const void* data, std::size_t bytes, int componentType, std::size_t count, const char* type) {
        gltf["bufferViews"].push_back(Json{{"buffer", buffer}, {"byteOffset", bin.size()}, {"byteLength", bytes}});
        gltf["accessors"].push_back(Json{{"bufferView", gltf["bufferViews"].size() - 1},
                                         {"componentType", componentType},
                                         {"count", count},
                                         {"type", type}});
        bin.append(static_cast<const char*>(data), bytes);
        return int(gltf["accessors"].size()) - 1;
    };
    const std::size_t vertices = pos.size() / 3;
    Json attributes{{"POSITION", add(pos.data(), pos.size() * 4, 5126, vertices, "VEC3")}};
    gltf["accessors"].back()["min"] = {-0.27, 0.0, -0.27};
    gltf["accessors"].back()["max"] = {0.27, 2.0, 0.27};
    attributes["NORMAL"] = add(nrm.data(), nrm.size() * 4, 5126, vertices, "VEC3");
    attributes["JOINTS_0"] = add(joints.data(), joints.size(), 5121, vertices, "VEC4");
    attributes["WEIGHTS_0"] = add(weights.data(), weights.size() * 4, 5126, vertices, "VEC4");
    const int triangles = add(indices.data(), indices.size() * 4, 5125, indices.size(), "SCALAR");
    gltf["meshes"][0]["primitives"][0] = Json{{"attributes", attributes}, {"indices", triangles}, {"material", 0}};
    gltf["materials"] = Json::array(
        {Json{{"pbrMetallicRoughness", Json{{"baseColorFactor", {0.3, 0.8, 0.4, 1}}}}, {"doubleSided", true}}});
    gltf["buffers"].push_back(Json{{"byteLength", bin.size()}, {"uri", "mc_arm.bin"}});
    REQUIRE(fs::write_text("assets/mc_arm.bin", bin).ok());
    REQUIRE(fs::write_text("assets/mc_arm.gltf", gltf.dump()).ok());
    make_clusters("assets/mc_arm.gltf");
    return "assets/mc_arm.gltf";
}

struct Arm {
    Entity camera, rig;
};

// The tube on a floor under a sun that casts its shadow, with motion blur and, with `mirror`, a mirror ball under a
// realtime probe.
Arm build_arm(World& w, bool virtualShadows, Vec3 eye, bool mirror) {
    Arm arm;
    arm.camera = add_camera(w, eye);
    add_sun(w, {-45, 35, 0});
    w.settings().shadowDistance = 40;
    if (virtualShadows) w.settings().shadowMethod = ShadowMethod::Virtual;
    w.settings().skyColor = w.settings().horizonColor = Color{1, 0, 1, 1};  // where nothing is, holes() sees magenta
    add_mesh(w, "plane", {0, 0, 0}, 20.0f);
    arm.rig = make(w, "rig", {0, 0.02f, 0});
    w.add<MeshRenderer>(arm.rig).mesh = "assets/mc_arm.gltf";
    w.add<Animator>(arm.rig).clip = "Bend";
    auto& post = w.add<PostProcess>(make(w, "post"));
    post.motionBlurEnabled = true;
    post.motionBlurIntensity = 1.0f;
    if (!mirror) return arm;
    auto& probe = w.add<ReflectionProbe>(make(w, "probe", {0, 1, 0}));
    probe.mode = ProbeMode::Realtime;
    probe.update = ProbeUpdate::EveryFrame;
    probe.boxSize = {8, 8, 8};
    const Entity ball = add_mesh(w, "sphere", {0.9f, 0.5f, 0}, 0.8f);
    w.get<MeshRenderer>(ball)->metallic = 1.0f;
    w.get<MeshRenderer>(ball)->roughness = 0.1f;
    return arm;
}

void check_alike(const Image& want, const Image& got) {
    CHECK(holes(want, got) == 0);
    CHECK(off_pixels(want, got, 12) < want.width * want.height / 200);
}

}  // namespace

TEST_CASE("mesh clusters: a skinned mesh bends in clusters as whole, still and moving, with its shadow") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const ClustersOff off;
    if (!able(g)) return;
    write_arm();
    for (const bool virtualShadows : {false, true}) {
        CAPTURE(virtualShadows);
        if (virtualShadows && !g.renderer.supports("virtualShadows")) continue;
        std::vector<Image> pictures[2];
        for (const bool inClusters : {false, true}) {
            CAPTURE(inClusters);
            World w;
            build_arm(w, virtualShadows, {0, 1.4f, 4.5f}, true);
            update_animators(w, 0.01f);
            if (inClusters) {
                clustered(g, w, 0.05f);
            } else {
                g.renderer.set_gpu_driven(false);
                g.renderer.set_mesh_clusters(false, 1.0f);
            }
            const auto step = [&](float dt) {
                update_animators(w, dt);
                if (virtualShadows) w.bump_scene_generation();
                return g.render(w, 1.0f / 60.0f);
            };
            const auto keep = [&](Image img) {
                pictures[inClusters].push_back(std::move(img));
                if (!inClusters) return;
                const RenderStats& s = g.renderer.stats();
                CHECK(s.clusterInstances == 1);
                CHECK(s.clustersDrawn > 100);  // a level near the finest, not the roots
            };
            for (int i = 0; i < 6; ++i) step(0.07f);
            served(g, w);
            step(0.0f);
            keep(step(0.0f));  // a pose held: no motion
            for (int i = 0; i < 3; ++i) keep(step(0.09f));
            keep(step(0.0f));
        }
        REQUIRE(pictures[0].size() == pictures[1].size());
        CHECK(diff_images(pictures[0][0], pictures[0][3], 0.0f).maxError > 0.0);  // it does move
        for (std::size_t k = 0; k < pictures[0].size(); ++k) {
            CAPTURE(k);
            check_alike(pictures[0][k], pictures[1][k]);
        }
    }
}

TEST_CASE("mesh clusters: a bone carries its clusters out of the rest box, and they are drawn there and from far") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const ClustersOff off;
    if (!able(g)) return;
    write_arm();
    World w;
    const Arm arm = build_arm(w, false, {-0.85f, 1.0f, 3.0f}, false);
    w.get<Camera>(arm.camera)->fov = 16;  // sees x from -1.3 to -0.4: the rest pose ends at -0.27
    update_animators(w, 0.999f);
    g.renderer.set_gpu_driven(false);
    g.renderer.set_mesh_clusters(false, 1.0f);
    w.get<Transform>(arm.rig)->position.x = 30.0f;  // out of the way: what is there without it
    const Image bare = frames(g, w, 4);
    w.get<Transform>(arm.rig)->position.x = 0.0f;
    const Image tip = frames(g, w, 4);
    CHECK(off_pixels(bare, tip, 12) > tip.width * tip.height / 20);  // the bent half is in front of the camera
    const Image inClusters = clustered(g, w, 0.05f);
    CHECK(g.renderer.stats().clustersDrawn > 0);
    check_alike(tip, inClusters);

    w.get<Camera>(arm.camera)->fov = 50;
    w.get<Transform>(arm.camera)->position = {0, 1.0f, 12.0f};
    g.renderer.set_mesh_clusters(false, 1.0f);
    const Image far3 = frames(g, w, 4);
    const Image coarse = clustered(g, w, 6.0f);
    CHECK(g.renderer.stats().clusterTriangles > 0);
    CHECK(g.renderer.stats().clusterTriangles < 38400 / 2);  // coarser levels, with the weights of their borders
    CHECK(holes(far3, coarse) == 0);
}

TEST_CASE("mesh clusters: a skinned mesh in clusters is in the thin G-buffer and the debug views of the clusters") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const ClustersOff off;
    if (!able(g)) return;
    write_arm();
    struct Restore {
        ~Restore() {
            gfx().renderer.set_debug_view(DebugView::None);
            RendererTestAccess::force_gbuffer(gfx().renderer, false);
        }
    } const restore;
    std::vector<float> images[2][2];  // [in clusters][albedo, material]
    int width = 0, height = 0;
    for (const bool inClusters : {false, true}) {
        CAPTURE(inClusters);
        World w;
        const Arm arm = build_arm(w, false, {0, 1.2f, 3.5f}, false);
        update_animators(w, 0.45f);
        RendererTestAccess::force_gbuffer(g.renderer, true);
        if (inClusters) {
            clustered(g, w, 0.05f);
        } else {
            g.renderer.set_gpu_driven(false);
            g.renderer.set_mesh_clusters(false, 1.0f);
            frames(g, w, 3);
        }
        for (const int which : {0, 1}) {
            std::string error;
            const bool read =
                RendererTestAccess::read_gbuffer(g.renderer, which, images[inClusters][which], width, height, &error);
            REQUIRE_MESSAGE(read, error);
        }
        if (!inClusters) continue;
        CHECK(g.renderer.stats().clusterInstances == 1);
        RendererTestAccess::force_gbuffer(g.renderer, false);
        // The views the GPU scene itself draws: each shows the tube, without it the picture is another one.
        for (const DebugView view : {DebugView::Clusters, DebugView::ClusterLevels, DebugView::Overdraw}) {
            CAPTURE(int(view));
            g.renderer.set_debug_view(view);
            const Image with = frames(g, w, 3);
            CHECK(g.renderer.stats().clusterInstances == 1);
            w.get<Transform>(arm.rig)->position.x = 30.0f;
            const Image bare = frames(g, w, 3);
            w.get<Transform>(arm.rig)->position.x = 0.0f;
            CHECK(off_pixels(bare, with, 12) > with.width * with.height / 50);
        }
    }
    for (const int which : {0, 1}) {
        CAPTURE(which);
        REQUIRE(images[0][which].size() == images[1][which].size());
        int differ = 0;
        for (std::size_t i = 0; i < images[0][which].size(); ++i)
            differ += std::abs(images[0][which][i] - images[1][which][i]) > 0.05f ? 1 : 0;
        CHECK(differ < width * height / 100);
    }
}

// The depth prepass draws cluster lists with compacted indices (cluster_cull.glsl), so a vertex that two triangles of a
// cluster share is shaded once. What it writes is what one draw of 384 indices a cluster writes, to the bit: each scene
// below is drawn both ways, and a counter says which way ran.
namespace {

struct CompactionBack {
    ~CompactionBack() {
        Renderer& r = gfx().renderer;
        RendererTestAccess::set_cluster_compaction(r, true);
        RendererTestAccess::gpu_scene(r)->set_cluster_list_cap(render::kClusterListCap);
        RendererTestAccess::gpu_scene(r)->set_cluster_index_cap(std::uint32_t(render::kClusterIndexTriangles));
    }
};

// The fixture "post_depth" (a custom pass that paints the depth and the normal of the prepass) in the project.
void install_depth_material() {
    namespace sfs = std::filesystem;
    const sfs::path src = fs::path_from_utf8(FA_RENDER_DATA_DIR) / "materials";
    for (const auto& e : sfs::recursive_directory_iterator(src)) {
        if (!e.is_regular_file() || e.path().filename().string().rfind("post_depth.", 0) != 0) continue;
        std::ifstream in(e.path(), std::ios::binary);
        std::string bytes((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
        if (e.path().extension() == ".shader") {
            Json twin = Json::parse(bytes);
            twin["engine"] = FA_ENGINE_VERSION;
            bytes = twin.dump();
        }
        REQUIRE(fs::write_bytes(sfs::relative(e.path(), src).generic_string(), bytes.data(), bytes.size()).ok());
    }
}

// A magenta sky, and the entity whose PostProcess shoot() sets.
Entity stage(World& w) {
    install_depth_material();
    w.settings().skyColor = w.settings().horizonColor = Color{1, 0, 1, 1};
    const Entity e = make(w, "post");
    w.add<PostProcess>(e);
    return e;
}

// The draws the GPU gave compacted indices, and those it gave the sequential ones for want of room, in the last frame of
// every picture of shoot().
struct GpuDraws {
    std::uint32_t compacted = 0, sequential = 0;
};
GpuDraws gDraws;

// The pictures that read the prepass: its depth and normals as they are, the ambient occlusion, and with `step` (which
// moves the world between frames) the motion blur of its velocities. A debug view would not do: it draws on the CPU path.
void shoot(Gfx& g, World& w, Entity post, std::vector<Image>& out, const std::function<void()>& step = {}) {
    for (int look = 0; look < (step ? 3 : 2); ++look) {
        PostProcess& p = *w.get<PostProcess>(post);
        p = PostProcess{};
        if (look == 0)
            p.customPasses = Json::array(
                {Json::object({{"material", "materials/post_depth.material.json"}, {"position", "after:filmGrain"}})});
        p.ssaoEnabled = look == 1;
        p.motionBlurEnabled = look == 2;
        p.motionBlurIntensity = 1.0f;
        Image img;
        for (int i = 0; i < 3; ++i) {
            if (step) step();
            img = g.render(w);
        }
        out.push_back(std::move(img));
        GpuDraws now;
        CHECK(RendererTestAccess::gpu_scene(g.renderer)
                  ->read_compacted_draws(*RendererTestAccess::gpu(g.renderer), now.compacted, now.sequential));
        gDraws.compacted += now.compacted;
        gDraws.sequential += now.sequential;
    }
}

enum class Room { Enough, None, Either };  // of the compacted indices

void both_ways(Gfx& g, const std::function<std::vector<Image>()>& scene, Room room = Room::Enough) {
    std::vector<Image> got[2];
    for (const bool compacted : {true, false}) {
        CAPTURE(compacted);
        RendererTestAccess::set_cluster_compaction(g.renderer, compacted);
        g.renderer.clear_asset_cache();
        const std::uint64_t before = RendererTestAccess::cluster_compacted_draws(g.renderer);
        gDraws = {};
        got[compacted] = scene();
        const std::uint64_t ran = RendererTestAccess::cluster_compacted_draws(g.renderer) - before;
        CAPTURE(gDraws.compacted);
        CAPTURE(gDraws.sequential);
        if (compacted) {
            CHECK(ran > 0);
            if (room == Room::Enough) CHECK(gDraws.compacted > 0);
            if (room == Room::None) {
                CHECK(gDraws.compacted == 0);
                CHECK(gDraws.sequential > 0);
            }
        } else {
            CHECK(ran == 0);
            CHECK(gDraws.compacted == 0);
        }
    }
    REQUIRE(got[0].size() == got[1].size());
    for (std::size_t k = 0; k < got[0].size(); ++k) {
        CAPTURE(k);
        CHECK(covered(got[1][k]) > 0);
        const ImageDiff d = diff_images(got[0][k], got[1][k], 0.0f);
        CAPTURE(d.differingPixels);
        CHECK(d.maxError == 0.0);
    }
}

}  // namespace

TEST_CASE("mesh clusters: the prepass of compacted indices writes what a draw of each cluster writes, to the bit") {
    Gfx& g = gfx();
    REQUIRE_MESSAGE(g.ok, g.error);
    if (!able(g)) return;
    const ClustersOff restore;
    const CompactionBack back;
    Shape mixed;
    mixed.twoParts = true;    // a clip part, which draws each cluster as before
    mixed.attributes = true;  // and a normal map: that part too (a texture read in the prepass)
    const std::string two = write_model("mc_pre_mixed", mixed);
    const std::string one = write_model("mc_pre_one", Shape{});

    SUBCASE("opaque, clip, both faces, mirrored and two materials") {
        both_ways(g, [&] {
            World w;
            add_camera(w, {0, 0.4f, 4.6f});
            add_sun(w, {-30, 40, 0});
            const Entity post = stage(w);
            add_mesh(w, two, {-1.3f, 0, 0});
            const Entity mirrored = add_mesh(w, two, {1.3f, 0, 0});
            w.get<Transform>(mirrored)->scale = {-1.0f, 1.0f, 1.0f};
            add_mesh(w, one, {0, 0, -1.5f}, 1.4f);
            std::vector<Image> out;
            clustered(g, w, 0.001f);
            shoot(g, w, post, out);
            clustered(g, w, 1.0f);
            shoot(g, w, post, out);
            CHECK(g.renderer.stats().clusterInstances == 3);
            return out;
        });
    }
    SUBCASE("a list, or the indices, past their room: that frame without them, and no hole") {
        for (const bool indices : {false, true}) {
            CAPTURE(indices);
            both_ways(
                g,
                [&] {
                    World w;
                    add_camera(w, {0, 0, 4});
                    add_sun(w);
                    const Entity post = stage(w);
                    add_mesh(w, one, {-1.1f, 0, 0});
                    add_mesh(w, two, {1.1f, 0, 0});
                    const Image coarsest = clustered(g, w, 100000.0f);
                    if (indices)
                        RendererTestAccess::gpu_scene(g.renderer)->set_cluster_index_cap(1024);
                    else
                        RendererTestAccess::gpu_scene(g.renderer)->set_cluster_list_cap(8);
                    const Image got = clustered(g, w, 0.001f);
                    // Reach 2: half of one of its spheres is a clip mask. Past the room of the indices only the prepass
                    // changes its draw.
                    if (!indices) CHECK(holes(coarsest, got, 2) == 0);
                    std::vector<Image> out;
                    shoot(g, w, post, out);
                    RendererTestAccess::gpu_scene(g.renderer)->set_cluster_list_cap(render::kClusterListCap);
                    RendererTestAccess::gpu_scene(g.renderer)
                        ->set_cluster_index_cap(std::uint32_t(render::kClusterIndexTriangles));
                    return out;
                },
                // The error the lists need grows until they fit; the indices ask for nothing.
                indices ? Room::None : Room::Either);
        }
    }
    SUBCASE("wind, moving: the motion vectors too") {
        Shape swaying;
        swaying.wind = true;
        both_ways(g, [&] {
            WindScene s("mc_pre_wind", swaying);
            const Entity post = stage(s.w);
            clustered(g, s.w);
            std::vector<Image> out;
            shoot(g, s.w, post, out, [&] { s.w.advance_clock(0.15); });
            CHECK(g.renderer.stats().clusterInstances == 4);
            return out;
        });
    }
    SUBCASE("skinned, moving") {
        write_arm();
        both_ways(g, [&] {
            World w;
            build_arm(w, false, {0, 1.4f, 4.5f}, false);
            const Entity post = stage(w);
            update_animators(w, 0.01f);
            clustered(g, w, 0.05f);
            std::vector<Image> out;
            shoot(g, w, post, out, [&] { update_animators(w, 0.09f); });
            CHECK(g.renderer.stats().clusterInstances == 1);
            return out;
        });
    }
    SUBCASE("occlusion's early and late lists, at a camera cut and after") {
        both_ways(g, [&] {
            World w;
            w.settings().occlusionMode = OcclusionMode::Gpu;
            const Entity cam = add_camera(w, {0, 0, 5});
            add_sun(w);
            const Entity post = stage(w);
            add_mesh(w, one, {0, 0, 0}, 1.6f);
            add_mesh(w, one, {0, 0, -4}, 1.0f);  // hidden by the first one
            for (int i = 0; i < 3; ++i) add_mesh(w, one, {float(i - 1) * 2.5f, 0, -30}, 1.0f);
            std::vector<Image> out;
            clustered(g, w);
            shoot(g, w, post, out);
            w.get<Transform>(cam)->position = {0, 0, -40};
            w.get<Transform>(cam)->rotation = {0, 180, 0};
            out.push_back(g.render(w));  // the frame of the cut: most of it is the late list
            shoot(g, w, post, out);
            return out;
        });
    }
    SUBCASE("pages arriving on a dolly") {
        both_ways(g, [&] {
            World w;
            const Entity cam = add_camera(w, {0, 0, 40});
            add_sun(w);
            const Entity post = stage(w);
            add_mesh(w, one, {-1.1f, 0, 0});
            add_mesh(w, two, {1.1f, 0, 0});
            std::vector<Image> out;
            clustered(g, w);
            for (const float z : {40.0f, 9.0f, 3.0f}) {
                w.get<Transform>(cam)->position = {0, 0, z};
                served(g, w);
                shoot(g, w, post, out);
            }
            return out;
        });
    }
    SUBCASE("a split screen: a prepass for each camera") {
        both_ways(g, [&] {
            World w;
            const Entity cam = add_camera(w, {0, 0, 4});
            add_sun(w);
            const Entity post = stage(w);
            add_mesh(w, one, {-1.1f, 0, 0});
            add_mesh(w, two, {1.1f, 0, 0});
            const Entity second = add_camera(w, {0.5f, 0.3f, 6});
            w.get<Camera>(cam)->viewport = Rect{0, 0, 0.5f, 1};
            w.get<Camera>(second)->viewport = Rect{0.5f, 0, 0.5f, 1};
            std::vector<Image> out;
            clustered(g, w);
            shoot(g, w, post, out);
            return out;
        });
    }
}
