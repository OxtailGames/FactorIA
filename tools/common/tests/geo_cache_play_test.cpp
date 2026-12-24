// GeometryCache end to end: the picture is that of the same mesh as a .glb (between frames, with changing topology, under a
// mirrored or sheared transform, with shadows), its motion vectors, the memory the decoded frames take, a file that stops
// being readable or is replaced while it plays, what a window that does not wait shows, and the engine around it (clock,
// events, state hash, saves, screenshots, inspect, validate). The
// caches are written with GeoCacheWriter, which is why these live here and not in the render tests.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <filesystem>
#include <limits>
#include <memory>
#include <mutex>
#include <sstream>
#include <string>
#include <system_error>
#include <vector>

#include "asset_test_helpers.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/jobs.h"
#include "fa/core/log.h"
#include "fa/platform/app.h"
#include "fa/render/renderer.h"
#include "fa/runtime/engine.h"
#include "fa/scene/components.h"
#include "fa/scene/geo_cache.h"
#include "fa/scene/geo_cache_player.h"
#include "fa/scene/mesh_store.h"
#include "fa/scene/shells.h"
#include "fa/scene/world.h"
#include "fa/tooling/shaders.h"
#include "fa/tooling/validate.h"
#include "geo_cache_stream.h"
#include "fa/authoring/geo_cache_write.h"
#include "renderer_test_access.h"
#include "test_helpers.h"

using namespace fa;
using namespace fa::testing;

namespace {

constexpr float kOrtho = 1.05f;  // half the height, in metres, of what the camera sees
constexpr int kSide = 128;
// Every picture must be the same whether the frames are streamed or all on the GPU.
constexpr GeometryCachePlayback kPlaybacks[] = {GeometryCachePlayback::Stream, GeometryCachePlayback::Gpu};

// A wavy sheet in the XY plane that faces +Z: `n` cells a side over [-half, half], z = 0.25 sin(3x + phase).
GeoCacheMesh sheet(int n, float phase, Vec3 offset = {}, float half = 0.6f) {
    GeoCacheMesh m;
    for (int j = 0; j <= n; ++j)
        for (int i = 0; i <= n; ++i) {
            const float u = float(i) / float(n), v = float(j) / float(n);
            const float x = -half + 2 * half * u, y = -half + 2 * half * v;
            m.positions.insert(m.positions.end(),
                               {x + offset.x, y + offset.y, 0.25f * std::sin(3 * x + phase) + offset.z});
            const Vec3 normal = normalize(Vec3{-0.75f * std::cos(3 * x + phase), 0, 1});
            m.normals.insert(m.normals.end(), {normal.x, normal.y, normal.z});
            m.uvs.insert(m.uvs.end(), {u, v});
        }
    for (int j = 0; j < n; ++j)
        for (int i = 0; i < n; ++i) {
            const auto a = std::uint32_t(j * (n + 1) + i), b = a + 1, d = a + std::uint32_t(n + 1), c = d + 1;
            m.indices.insert(m.indices.end(), {a, b, c, a, c, d});
        }
    m.submeshes = {{0, 0, std::uint32_t(m.indices.size())}};
    return m;
}

// One track "sheet" with the slot "cloth": frame k of `frames` at k * `step` seconds.
void write_cache(const std::string& path, const std::vector<GeoCacheMesh>& frames, double step,
                 std::vector<Mat4> transforms = {Mat4::identity()}, std::vector<bool> visible = {true},
                 std::size_t copies = 1) {
    std::stringstream out(std::ios::in | std::ios::out | std::ios::binary);
    GeoCacheWriter writer(out);
    std::vector<double> times;
    for (std::size_t k = 0; k < frames.size(); ++k) times.push_back(step * double(k));
    GeoCacheTrackDesc track;
    track.name = "sheet";
    track.materials = {"cloth"};
    track.transforms = std::move(transforms);
    track.visible = std::move(visible);
    std::vector<GeoCacheTrackDesc> tracks(copies, track);  // "sheet", "sheet1", ... with the same frames
    for (std::size_t c = 1; c < copies; ++c) tracks[c].name += std::to_string(c);
    const auto begun = writer.begin(times, tracks, 1e-4f);
    REQUIRE_MESSAGE(begun.ok(), begun.error().message);
    for (std::size_t k = 0; k < frames.size(); ++k)
        for (std::size_t c = 0; c < copies; ++c) {
            const auto added = writer.add(c, k, frames[k]);
            REQUIRE_MESSAGE(added.ok(), added.error().message);
        }
    const auto done = writer.finish();
    REQUIRE_MESSAGE(done.ok(), done.error().message);
    const std::string bytes = out.str();
    REQUIRE(fs::write_bytes(path, bytes.data(), bytes.size()).ok());
}

void write_glb(const std::string& path, const GeoCacheMesh& frame) {
    MeshData mesh;
    mesh.positions = frame.positions;
    mesh.normals = frame.normals;
    mesh.uvs = frame.uvs;
    mesh.indices = frame.indices;
    MeshSubmesh all;
    all.count = std::uint32_t(frame.indices.size());
    all.material.metallic = 0.0f;  // a .glb's own factors replace the component's: the ones View sets
    all.material.roughness = 1.0f;
    mesh.submeshes = {all};
    auto bytes = mesh_to_glb(mesh, path);
    REQUIRE_MESSAGE(bytes.ok(), bytes.error().message);
    REQUIRE(fs::write_bytes(path, bytes->data(), bytes->size()).ok());
}

struct Errors {
    struct Lines {
        std::mutex mu;
        std::vector<std::string> lines;
    };
    std::shared_ptr<Lines> shared = std::make_shared<Lines>();
    int id;
    Errors()
        : id(add_log_sink([l = shared](const LogEntry& e) {
              if (e.level != LogLevel::Error) return;
              std::lock_guard<std::mutex> lk(l->mu);
              l->lines.push_back(e.message);
          })) {}
    ~Errors() { remove_log_sink(id); }
    Errors(const Errors&) = delete;
    Errors& operator=(const Errors&) = delete;
    std::vector<std::string> lines() const {
        std::lock_guard<std::mutex> lk(shared->mu);
        return shared->lines;
    }
};

// The warnings logged while it lives.
struct Warnings {
    struct Lines {
        std::mutex mu;
        std::vector<std::string> lines;
    };
    std::shared_ptr<Lines> shared = std::make_shared<Lines>();
    int id;
    Warnings()
        : id(add_log_sink([l = shared](const LogEntry& e) {
              if (e.level != LogLevel::Warn) return;
              std::lock_guard<std::mutex> lk(l->mu);
              l->lines.push_back(e.message);
          })) {}
    ~Warnings() { remove_log_sink(id); }
    Warnings(const Warnings&) = delete;
    Warnings& operator=(const Warnings&) = delete;
    int count(const std::string& text) const {
        std::lock_guard<std::mutex> lk(shared->mu);
        return int(std::count_if(shared->lines.begin(), shared->lines.end(),
                                 [&](const std::string& l) { return l.find(text) != std::string::npos; }));
    }
};

// A project of its own with a renderer that draws it headless.
struct Stage {
    std::filesystem::path dir = fs::make_temp_dir_until_exit("fa_geo_play").value();
    std::filesystem::path previousRoot = fs::project_root();
    HeadlessGpu gpu;
    Renderer renderer;

    Stage() {
        fs::set_project_root(dir);
        std::filesystem::create_directories(dir / "assets");
        std::string error;
        RendererDesc desc;
        desc.designWidth = desc.designHeight = kSide;
        desc.sampleCount = 1;
        desc.headless = true;
        const bool ready = gpu.init(&error) && renderer.init(desc, gpu.environment(), &error);
        REQUIRE_MESSAGE(ready, error);
    }
    ~Stage() {
        renderer.shutdown();
        gpu.shutdown();
        fs::set_project_root(previousRoot);
    }
    Stage(const Stage&) = delete;
    Stage& operator=(const Stage&) = delete;

    Image render(World& world) {
        renderer.begin_frame();
        renderer.render_world(world, 0);
        renderer.end_frame();
        gpu.end_frame();
        Image img;
        std::string error;
        REQUIRE_MESSAGE(renderer.capture(img, &error), error);
        return img;
    }
};

// A camera that looks along -Z and a sun from above and to one side.
struct View {
    World world;
    Entity sun;
    GeometryCachePlayback playback = GeometryCachePlayback::Auto;  // of what cache() makes

    explicit View(bool shadows = false) {
        const Entity cam = world.create("cam");
        world.get<Transform>(cam)->position = {0, 0, 4};
        world.add<Camera>(cam).orthoSize = kOrtho;
        sun = world.create("sun");
        world.get<Transform>(sun)->rotation = {-40, 35, 0};
        auto& light = world.add<Light>(sun);
        light.type = LightType::Directional;
        light.castShadows = shadows;
    }
    Entity mesh(const std::string& path, Vec3 position = {}, float scale = 1) {
        const Entity e = world.create("mesh");
        world.get<Transform>(e)->position = position;
        world.get<Transform>(e)->scale = {scale, scale, scale};
        auto& m = world.add<MeshRenderer>(e);
        m.mesh = path;
        m.roughness = 1;
        return e;
    }
    Entity cache(const std::string& path, float time = 0, Vec3 position = {}, float scale = 1) {
        const Entity e = world.create("cache");
        world.get<Transform>(e)->position = position;
        world.get<Transform>(e)->scale = {scale, scale, scale};
        auto& c = world.add<GeometryCache>(e);
        c.cache = path;
        c.time = time;
        c.playback = playback;
        c.roughness = 1;
        return e;
    }
};

// Mean difference of the two pictures, in 8-bit levels.
double difference(const Image& a, const Image& b) {
    REQUIRE(a.rgba.size() == b.rgba.size());
    double sum = 0;
    for (std::size_t i = 0; i < a.rgba.size(); i += 4)
        for (std::size_t k = 0; k < 3; ++k) sum += std::abs(int(a.rgba[i + k]) - int(b.rgba[i + k]));
    return sum / (double(a.rgba.size() / 4) * 3);
}

// The pixels that differ by more than 16 levels in a channel.
int pixels_apart(const Image& a, const Image& b) {
    REQUIRE(a.rgba.size() == b.rgba.size());
    int n = 0;
    for (std::size_t i = 0; i < a.rgba.size(); i += 4) {
        int most = 0;
        for (std::size_t k = 0; k < 3; ++k) most = std::max(most, std::abs(int(a.rgba[i + k]) - int(b.rgba[i + k])));
        n += most > 16 ? 1 : 0;
    }
    return n;
}

// The same picture: what the quantised positions of a cache may change is a few pixels on the edges.
void check_same(const Image& cache, const Image& mesh) {
    const double mean = difference(cache, mesh);
    const int apart = pixels_apart(cache, mesh);
    INFO("mean difference " << mean << ", pixels apart " << apart);
    CHECK(mean < 0.5);
    CHECK(apart < 40);
}

// Halfway between two frames of one topology.
GeoCacheMesh halfway(const GeoCacheMesh& a, const GeoCacheMesh& b) {
    GeoCacheMesh m = a;
    for (std::size_t i = 0; i < m.positions.size(); ++i) m.positions[i] = 0.5f * (a.positions[i] + b.positions[i]);
    for (std::size_t i = 0; i + 2 < m.normals.size(); i += 3) {
        const Vec3 n = normalize(Vec3{a.normals[i] + b.normals[i], a.normals[i + 1] + b.normals[i + 1],
                                      a.normals[i + 2] + b.normals[i + 2]});
        m.normals[i] = n.x, m.normals[i + 1] = n.y, m.normals[i + 2] = n.z;
    }
    return m;
}

// The velocity image at a pixel: uvPrev - uvCurr.
Vec2 velocity_at(Renderer& r, int x, int y) {
    std::vector<float> px;
    int w = 0, h = 0;
    std::string error;
    const bool read = RendererTestAccess::read_velocity(r, px, w, h, &error);
    REQUIRE_MESSAGE(read, error);
    REQUIRE(w == kSide);
    REQUIRE(h == kSide);
    const std::size_t at = (std::size_t(y) * std::size_t(w) + std::size_t(x)) * 4;
    return {px[at], px[at + 1]};
}

std::vector<GeoCacheMesh> waves(int count) {
    std::vector<GeoCacheMesh> frames;
    for (int k = 0; k < count; ++k) frames.push_back(sheet(12, 0.8f * float(k)));
    return frames;
}

// Frame k of `count` is a small sheet moved 0.01 * (first + k) m to the right: its box tells which one is on screen.
std::vector<GeoCacheMesh> march(int count, int first = 0, int cells = 4) {
    std::vector<GeoCacheMesh> frames;
    for (int k = 0; k < count; ++k) frames.push_back(sheet(cells, 0, {0.01f * float(first + k), 0, 0}));
    return frames;
}

// The number of the march() frame on screen for `e`, -1 when nothing is.
int on_screen(Stage& stage, const World& world, Entity e) {
    Vec3 lo, hi;
    if (!RendererTestAccess::geo_cache_bounds(stage.renderer, world, e, lo, hi)) return -1;
    return static_cast<int>(std::lround((lo.x + 0.6f) / 0.01f));
}

// The `time` of frame `frame` of a cache with a frame every 0.1 s: its middle, so that no rounding names another.
float at_frame(int frame) { return 0.1f * float(frame) + 0.05f; }

// The job pool with no worker thread: a read runs at jobs::end_frame(), which stands for a worker that ends it between
// two frames of a window. Nothing waits on the clock. Made before what it must outlive.
struct ReadsBetweenFrames {
    ReadsBetweenFrames() {
        REQUIRE(jobs::start(jobs::Settings::threads(0)).ok());
        REQUIRE(jobs::worker_count() == 0);
    }
    ~ReadsBetweenFrames() { jobs::stop(); }
    ReadsBetweenFrames(const ReadsBetweenFrames&) = delete;
    ReadsBetweenFrames& operator=(const ReadsBetweenFrames&) = delete;
};

// A project on disk with a scene that plays the cache "assets/wave.fageo" once.
struct PlayProject : AssetsProject {
    std::filesystem::path previousRoot = fs::project_root();

    explicit PlayProject(const std::string& loop = "once", const std::string& platforms = "") {
        std::filesystem::create_directories(file("assets"));
        std::filesystem::create_directories(file("scenes"));
        write_all(file("factoria.json"), R"({"format":"factoria.project/1","name":"Geo","id":"com.example.geo",)" +
                                             platforms + R"("mainScene":"scenes/main.scene.json"})");
        write_all(file("scenes/main.scene.json"),
                  R"({"format":"factoria.scene/1","entities":[
                      {"id":"cam","components":{"Transform":{"position":[0,0,4]},"Camera":{"orthoSize":1.05}}},
                      {"id":"flag","components":{"Transform":{},"GeometryCache":
                          {"cache":"assets/wave.fageo","playing":true,"loop":")" +
                      loop + R"("}}}]})");
        fs::set_project_root(dir);
        write_cache("assets/wave.fageo", waves(4), 0.5);
    }
    ~PlayProject() { fs::set_project_root(previousRoot); }

    // One engine of a process may hold the graphics: a second one alive at the same time passes `graphics` false.
    void start(Engine& engine, bool graphics = true) const {
        EngineConfig cfg;
        cfg.graphics = graphics;
        cfg.projectDir = dir;
        cfg.headless = true;
        cfg.hotReload = false;
        std::string error;
        REQUIRE_MESSAGE(engine.init(cfg, nullptr, &error), error);
    }
};

Json run(Engine& engine, const std::string& command, const Json& args) {
    CommandResult r = engine.commands().call(command, args);
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    return r.result;
}

const GeometryCache& flag(Engine& engine) {
    const Entity e = engine.world().find("flag");
    const GeometryCache* c = engine.world().get<GeometryCache>(e);
    REQUIRE(c != nullptr);
    return *c;
}

}  // namespace

TEST_CASE(
    "geometry cache: a frame is drawn like the same mesh as a .glb, and halfway between two like the mesh halfway") {
    Stage stage;
    const std::vector<GeoCacheMesh> frames = waves(4);
    write_cache("assets/wave.fageo", frames, 0.5);
    write_glb("assets/frame0.glb", frames[0]);
    write_glb("assets/frame2.glb", frames[2]);
    write_glb("assets/half.glb", halfway(frames[0], frames[1]));
    const auto mesh = [&](const std::string& path) {
        View v;
        v.mesh(path);
        return stage.render(v.world);
    };
    for (const GeometryCachePlayback playback : kPlaybacks) {
        INFO("playback " << int(playback));
        View v;
        v.playback = playback;
        const Entity e = v.cache("assets/wave.fageo", 1.0f);
        GeometryCache& c = *v.world.get<GeometryCache>(e);

        const Image third = stage.render(v.world);
        check_same(third, mesh("assets/frame2.glb"));
        CHECK(difference(third, mesh("assets/frame0.glb")) > 2.0);  // the frames do look different

        c.time = 0.25f;
        check_same(stage.render(v.world), mesh("assets/half.glb"));
        c.interpolate = false;  // the frame before, held
        check_same(stage.render(v.world), mesh("assets/frame0.glb"));

        stage.render(v.world);
        const RenderStats stats = stage.renderer.stats(false);
        CHECK(stats.geometryCaches == 1);
        CHECK(stats.geometryCacheVertices == 13 * 13);
        CHECK(stats.geometryCacheBytes > 0);
        CHECK(RendererTestAccess::geo_cache_animations(stage.renderer) ==
              (playback == GeometryCachePlayback::Gpu ? 1u : 0u));
        v.world.remove<GeometryCache>(e);
        stage.render(v.world);
        CHECK(stage.renderer.stats(false).geometryCaches == 0);
    }
}

TEST_CASE("geometry cache: changing topology shows the nearest frame, moved on by its velocities") {
    Stage stage;
    const GeoCacheMesh left = sheet(6, 0, {-0.3f, 0, 0}, 0.4f), right = sheet(10, 1.5f, {0.3f, 0, 0}, 0.4f);
    write_cache("assets/change.fageo", {left, right}, 1.0);
    GeoCacheMesh fast = left, fastRight = right;
    for (std::size_t i = 0; i < left.positions.size(); i += 3)
        fast.velocities.insert(fast.velocities.end(), {0.5f, 0, 0});
    for (std::size_t i = 0; i < right.positions.size(); i += 3)
        fastRight.velocities.insert(fastRight.velocities.end(), {0.5f, 0, 0});
    write_cache("assets/fast.fageo", {fast, fastRight}, 1.0);
    write_glb("assets/left.glb", left);
    write_glb("assets/right.glb", right);
    GeoCacheMesh moved = left;
    for (std::size_t i = 0; i < moved.positions.size(); i += 3) moved.positions[i] += 0.2f;
    write_glb("assets/moved.glb", moved);
    const auto mesh = [&](const std::string& path) {
        View v;
        v.mesh(path);
        return stage.render(v.world);
    };
    View v;
    const Entity e = v.cache("assets/change.fageo", 0.4f);
    GeometryCache& c = *v.world.get<GeometryCache>(e);
    check_same(stage.render(v.world), mesh("assets/left.glb"));
    c.time = 0.6f;
    check_same(stage.render(v.world), mesh("assets/right.glb"));
    c.interpolate = false;
    check_same(stage.render(v.world), mesh("assets/left.glb"));

    c.interpolate = true;
    c.cache = "assets/fast.fageo";
    c.time = 0.4f;  // 0.4 s at 0.5 m/s from the first frame
    check_same(stage.render(v.world), mesh("assets/moved.glb"));
    c.time = 10.0f;  // past the end: the last frame, not moved on along its velocities
    check_same(stage.render(v.world), mesh("assets/right.glb"));
    c.time = std::numeric_limits<float>::quiet_NaN();  // the start
    check_same(stage.render(v.world), mesh("assets/left.glb"));
    const std::uint64_t uploads = RendererTestAccess::geo_cache_uploads(stage.renderer);
    check_same(stage.render(v.world), mesh("assets/left.glb"));
    CHECK(RendererTestAccess::geo_cache_uploads(stage.renderer) == uploads);  // the same picture is not built again
}

TEST_CASE("geometry cache: a mirrored transform keeps the front faces and a sheared one its normals") {
    Stage stage;
    const GeoCacheMesh frame = sheet(12, 0.8f);
    write_cache("assets/mirrored.fageo", {frame}, 1.0, {Mat4::scale({-1, 1, 1})});
    Mat4 shear;
    shear.at(1, 0) = 0.4f;  // x += 0.4 y
    write_cache("assets/sheared.fageo", {frame}, 1.0, {shear});

    GeoCacheMesh mirrored = frame;
    for (std::size_t i = 0; i < mirrored.positions.size(); i += 3) {
        mirrored.positions[i] = -mirrored.positions[i];
        mirrored.normals[i] = -mirrored.normals[i];
    }
    for (std::size_t i = 0; i + 2 < mirrored.indices.size(); i += 3)
        std::swap(mirrored.indices[i + 1], mirrored.indices[i + 2]);
    GeoCacheMesh sheared = frame;
    for (std::size_t i = 0; i < sheared.positions.size(); i += 3) {
        sheared.positions[i] += 0.4f * sheared.positions[i + 1];
        const float nx = sheared.normals[i];  // by the inverse transpose
        const Vec3 n = normalize(Vec3{nx, sheared.normals[i + 1] - 0.4f * nx, sheared.normals[i + 2]});
        sheared.normals[i] = n.x, sheared.normals[i + 1] = n.y, sheared.normals[i + 2] = n.z;
    }
    write_glb("assets/mirrored.glb", mirrored);
    write_glb("assets/sheared.glb", sheared);

    const auto drawn = [&](bool cache, const std::string& path, GeometryCachePlayback playback = {}) {
        View v;
        v.playback = playback;
        if (cache)
            v.cache(path);
        else
            v.mesh(path);
        return stage.render(v.world);
    };
    const Image empty = [&] {
        View v;
        return stage.render(v.world);
    }();
    for (const GeometryCachePlayback playback : kPlaybacks) {
        INFO("playback " << int(playback));
        const Image a = drawn(true, "assets/mirrored.fageo", playback);
        CHECK(pixels_apart(a, empty) > 3000);  // not culled away as back faces
        check_same(a, drawn(false, "assets/mirrored.glb"));
        check_same(drawn(true, "assets/sheared.fageo", playback), drawn(false, "assets/sheared.glb"));
    }
}

TEST_CASE("geometry cache: it casts and receives shadows like a mesh, and two entities play it at their own times") {
    Stage stage;
    const std::vector<GeoCacheMesh> frames = waves(4);
    write_cache("assets/wave.fageo", frames, 0.5);
    write_glb("assets/frame1.glb", frames[1]);
    write_glb("assets/frame3.glb", frames[3]);
    const auto floor = [](View& v) {
        const Entity e = v.world.create("floor");
        v.world.get<Transform>(e)->position = {0, 0, -0.8f};
        v.world.get<Transform>(e)->scale = {4, 4, 0.1f};
        auto& m = v.world.add<MeshRenderer>(e);
        m.mesh = "cube";
        m.castShadows = false;
        m.roughness = 1;
    };

    for (const GeometryCachePlayback playback : kPlaybacks) {
        INFO("playback " << int(playback));
        View cache(true), mesh(true);
        cache.playback = playback;
        floor(cache);
        floor(mesh);
        const Entity e = cache.cache("assets/wave.fageo", 0.5f);
        mesh.mesh("assets/frame1.glb");
        const Image shadowed = stage.render(cache.world);
        check_same(shadowed, stage.render(mesh.world));
        cache.world.get<GeometryCache>(e)->castShadows = false;
        CHECK(pixels_apart(shadowed, stage.render(cache.world)) > 200);

        View two, pair;
        two.playback = playback;
        two.cache("assets/wave.fageo", 0.5f, {-0.55f, 0, 0}, 0.7f);
        two.cache("assets/wave.fageo", 1.5f, {0.55f, 0, 0}, 0.7f);
        pair.mesh("assets/frame1.glb", {-0.55f, 0, 0}, 0.7f);
        pair.mesh("assets/frame3.glb", {0.55f, 0, 0}, 0.7f);
        const Image both = stage.render(two.world);
        CHECK(stage.renderer.stats(false).geometryCacheVertices >= 2 * 13 * 13);
        check_same(both, stage.render(pair.world));
    }
}

TEST_CASE("geometry cache: motion vectors follow the vertices, or the velocities when the topology changes") {
    for (const GeometryCachePlayback playback : kPlaybacks) {
        INFO("playback " << int(playback));
        Stage stage;
        RendererTestAccess::force_velocity(stage.renderer, true);
        // 0.1 m to the right every half second.
        write_cache("assets/slide.fageo", {sheet(8, 0), sheet(8, 0, {0.1f, 0, 0}), sheet(8, 0, {0.2f, 0, 0})}, 0.5);
        View v;
        v.playback = playback;
        const Entity e = v.cache("assets/slide.fageo", 0.25f);
        GeometryCache& c = *v.world.get<GeometryCache>(e);
        stage.render(v.world);
        c.time = 0.5f;
        stage.render(v.world);
        const Vec2 slid = velocity_at(stage.renderer, 64, 64);
        CHECK(slid.x == doctest::Approx(-0.05f / (2 * kOrtho)).epsilon(0.03));
        CHECK(std::abs(slid.y) < 1e-3f);
        stage.render(v.world);  // held still
        CHECK(std::abs(velocity_at(stage.renderer, 64, 64).x) < 1e-4f);

        // Another number of vertices in the second frame: only velocities can tell where a point was.
        GeoCacheMesh still = sheet(6, 0), moving = sheet(6, 0), other = sheet(7, 0);
        for (std::size_t i = 0; i < moving.positions.size(); i += 3)
            moving.velocities.insert(moving.velocities.end(), {0.6f, 0, 0});
        GeoCacheMesh otherMoving = other;
        for (std::size_t i = 0; i < other.positions.size(); i += 3)
            otherMoving.velocities.insert(otherMoving.velocities.end(), {0.6f, 0, 0});
        write_cache("assets/blind.fageo", {still, other}, 1.0);
        write_cache("assets/told.fageo", {moving, otherMoving}, 1.0);
        for (const bool told : {false, true}) {
            c.cache = told ? "assets/told.fageo" : "assets/blind.fageo";
            c.time = 0.1f;
            stage.render(v.world);
            c.time = 0.2f;
            stage.render(v.world);
            const Vec2 motion = velocity_at(stage.renderer, 64, 64);
            INFO("velocities: " << told);
            if (told)
                CHECK(motion.x == doctest::Approx(-0.06f / (2 * kOrtho)).epsilon(0.03));
            else
                CHECK(std::abs(motion.x) < 1e-4f);
        }
    }
}

TEST_CASE("geometry cache: a file removed or cut while it plays is one error and keeps what was drawn") {
    for (const bool removed : {true, false}) {
        INFO("removed: " << removed);
        Stage stage;
        write_cache("assets/long.fageo", waves(40), 0.1);
        View v;
        v.playback = GeometryCachePlayback::Stream;  // it reads the file while it plays
        const Entity e = v.cache("assets/long.fageo", 0.0f);
        GeometryCache& c = *v.world.get<GeometryCache>(e);
        const Image first = stage.render(v.world);
        if (removed) {
            std::error_code
                ec;  // waits for a worker that is reading a frame ahead (Windows refuses to delete an open file)
            REQUIRE(fs::remove_file(stage.dir / "assets" / "long.fageo", ec));
        } else {
            const std::string_view cut = "FAGEO";
            REQUIRE(fs::write_bytes("assets/long.fageo", cut.data(), cut.size()).ok());
        }
        Errors errors;
        for (const float time : {2.0f, 2.55f, 3.0f, 3.5f}) {
            c.time = time;
            check_same(stage.render(v.world), first);
        }
        const std::vector<std::string> lines = errors.lines();
        REQUIRE(lines.size() == 1);
        CHECK(lines[0].find("long.fageo") != std::string::npos);
    }
}

TEST_CASE("geometry cache: a window that never waits shows the last ready frame, and keeps advancing") {
    ReadsBetweenFrames reads;
    Stage stage;
    constexpr int kFrames = 40;
    write_cache("assets/march.fageo", march(kFrames), 0.1);
    View v;
    v.playback = GeometryCachePlayback::Stream;  // what reading frames as they play does
    const Entity e = v.cache("assets/march.fageo", at_frame(0));
    GeometryCache& c = *v.world.get<GeometryCache>(e);
    c.interpolate = false;
    c.playing = false;  // `time` is moved from outside, as a timeline or a script does
    stage.renderer.set_geometry_cache_wait(false);
    // A budget that holds nothing: a frame is kept only as long as something asks for it.
    RendererTestAccess::geo_cache_limits(stage.renderer, 1, 1);
    const auto draw = [&] {
        stage.render(v.world);
        jobs::end_frame();
    };
    draw();
    REQUIRE(on_screen(stage, v.world, e) == 0);  // the first picture of an entity is read at once
    CHECK_FALSE(stage.renderer.geometry_caches_behind());

    // Another frame at every render: what was asked for by the render before is on screen.
    for (int i = 1; i < kFrames; ++i) {
        INFO("frame " << i);
        c.time = at_frame(i);
        draw();
        CHECK(on_screen(stage, v.world, e) == i - 1);
    }
    CHECK(stage.renderer.geometry_caches_behind());
    // Jumps of several frames, as a high speed or a slow frame make.
    int asked = kFrames - 1;
    for (int k = 0; k < 20; ++k) {
        const int next = (asked + 7) % kFrames;
        c.time = at_frame(next);
        draw();
        CHECK(on_screen(stage, v.world, e) == asked);
        asked = next;
    }
    // Waiting again, the frame of `time` is there at once.
    stage.renderer.set_geometry_cache_wait(true);
    draw();
    CHECK(on_screen(stage, v.world, e) == asked);
    CHECK_FALSE(stage.renderer.geometry_caches_behind());
    stage.renderer.set_geometry_cache_wait(false);

    // Three entities of one cache at times of their own, over the same budget: each advances.
    const Entity second = v.cache("assets/march.fageo", at_frame(13));
    const Entity third = v.cache("assets/march.fageo", at_frame(26));
    for (const Entity other : {second, third}) {
        v.world.get<GeometryCache>(other)->interpolate = false;
        v.world.get<GeometryCache>(other)->playing = false;
    }
    const Entity all[] = {e, second, third};
    c.time = at_frame(0);
    stage.renderer.set_geometry_cache_wait(true);
    draw();
    stage.renderer.set_geometry_cache_wait(false);
    for (int k = 1; k <= 10; ++k) {
        for (int n = 0; n < 3; ++n) v.world.get<GeometryCache>(all[n])->time = at_frame(13 * n + k);
        draw();
        for (int n = 0; n < 3; ++n) {
            INFO("render " << k << ", entity " << n);
            CHECK(on_screen(stage, v.world, all[n]) == 13 * n + k - 1);
        }
    }
}

TEST_CASE("geometry cache: a mesh that was hidden comes back while the window does not wait") {
    ReadsBetweenFrames reads;
    Stage stage;
    std::vector<bool> visible(30, true);
    for (std::size_t k = 10; k < 20; ++k) visible[k] = false;
    write_cache("assets/blink.fageo", march(30), 0.1, {Mat4::identity()}, visible);
    View v;
    v.playback = GeometryCachePlayback::Stream;
    const Entity e = v.cache("assets/blink.fageo", at_frame(0));
    GeometryCache& c = *v.world.get<GeometryCache>(e);
    c.interpolate = false;
    c.playing = false;
    stage.renderer.set_geometry_cache_wait(false);
    RendererTestAccess::geo_cache_limits(stage.renderer, 1, 1);
    const auto draw = [&](int frame) {
        c.time = at_frame(frame);
        stage.render(v.world);
        jobs::end_frame();
        return on_screen(stage, v.world, e);
    };
    REQUIRE(draw(0) == 0);
    for (int i = 1; i < 10; ++i) CHECK(draw(i) == i - 1);
    for (int i = 10; i < 20; ++i) CHECK(draw(i) == -1);
    CHECK(draw(20) == -1);  // not read yet: it does not come back with a pose from before it was hidden
    for (int i = 21; i < 30; ++i) CHECK(draw(i) == i - 1);
    // Hidden at every other render: the visible frames still arrive.
    int last = 29;
    for (const int frame : {2, 4, 6, 8}) {
        CHECK(draw(12) == -1);
        CHECK(draw(frame) == last);
        last = frame;
    }
}

TEST_CASE("geometry cache: a file replaced by another while it plays is taken up") {
    for (const bool wait : {true, false}) {
        INFO("wait: " << wait);
        ReadsBetweenFrames reads;
        Stage stage;
        write_cache("assets/swap.fageo", march(6), 0.1);
        View v;
        v.playback = GeometryCachePlayback::Stream;
        const Entity e = v.cache("assets/swap.fageo", at_frame(2));
        GeometryCache& c = *v.world.get<GeometryCache>(e);
        c.interpolate = false;
        stage.renderer.set_geometry_cache_wait(wait);
        Errors errors;
        const auto draw = [&] {
            stage.render(v.world);
            jobs::end_frame();
            return on_screen(stage, v.world, e);
        };
        REQUIRE(draw() == 2);
        c.time = at_frame(4);
        CHECK(draw() == (wait ? 4 : 2));  // without wait a frame of the first file is asked for now
        // Another cache under the same name: longer, with more vertices, and 0.3 m to the right.
        write_cache("assets/swap.fageo", march(8, 30, 12), 0.1);
        stage.renderer.reload_asset("assets/swap.fageo");
        if (!wait) CHECK(draw() == 2);  // what is on screen stays until the new file is read
        CHECK(draw() == 34);
        c.time = at_frame(7);  // past the end of the first file
        if (!wait) CHECK(draw() == 34);
        CHECK(draw() == 37);
        CHECK(errors.lines().empty());
    }
}

TEST_CASE("geometry cache: a `time` moved from outside is read ahead the way it moves") {
    REQUIRE(jobs::start(jobs::Settings::threads(2)).ok());
    {
        Stage stage;
        write_cache("assets/march.fageo", march(40), 0.1);
        View v;
        v.playback = GeometryCachePlayback::Stream;
        const Entity e = v.cache("assets/march.fageo", at_frame(10));
        GeometryCache& c = *v.world.get<GeometryCache>(e);
        c.interpolate = false;
        c.playing = false;
        const auto reads_at = [&](int frame) {
            c.time = at_frame(frame);
            stage.render(v.world);
            CHECK(on_screen(stage, v.world, e) == frame);
            return RendererTestAccess::geo_cache_reads(stage.renderer);
        };
        CHECK(reads_at(10) == 1);
        CHECK(reads_at(11) == 6);   // 11, and 12 to 15 ahead of it
        CHECK(reads_at(10) == 10);  // backwards now: 10 is kept, 9 to 6 are new
    }
    jobs::stop();
}

TEST_CASE("geometry cache: the decoded frames stay inside their limits over a long play, and reads can be dropped") {
    Stage stage;  // for the project folder
    write_cache("assets/a.fageo", waves(40), 0.1);
    write_cache("assets/b.fageo", waves(30), 0.1);
    auto openedA = GeoCache::open("assets/a.fageo"), openedB = GeoCache::open("assets/b.fageo");
    REQUIRE(openedA.ok());
    REQUIRE(openedB.ok());
    const std::shared_ptr<const GeoCache> a = *openedA, b = *openedB;
    const std::uint64_t frame = geo_cache_frame_bytes(a->info().tracks[0]);
    REQUIRE(jobs::start(jobs::Settings::threads(2)).ok());
    {
        render::GeoFrameStream stream;
        stream.set_limits(4 * frame, 6 * frame);
        for (std::size_t k = 0; k < 200; ++k) {
            stream.begin_frame();
            REQUIRE(stream.frame(*a, stream.request(a, 0, k % 40, true)) != nullptr);
            REQUIRE(stream.frame(*b, stream.request(b, 0, k % 30, true)) != nullptr);
            for (std::size_t ahead = 1; ahead <= 8; ++ahead) {
                stream.prefetch(a, 0, (k + ahead) % 40);
                stream.prefetch(b, 0, (k + ahead) % 30);
            }
            REQUIRE(stream.bytes() <= 6 * frame);
        }
        CHECK(stream.peak_bytes() <= 6 * frame);
        CHECK(stream.peak_bytes() >= 4 * frame);  // it did read ahead
        CHECK(stream.reads() > 200);
        stream.forget(*a);  // with reads of it still in flight
        CHECK(stream.bytes() <= 4 * frame);
    }  // destroyed with reads pending
    {
        render::GeoFrameStream stream;
        for (std::size_t k = 0; k < 30; ++k) stream.prefetch(b, 0, k);
        stream.clear();
        CHECK(stream.bytes() == 0);
    }
    jobs::stop();
}

TEST_CASE("geometry cache in the engine: the clock, its event, the state hash and a saved scene") {
    PlayProject p;
    Engine one, two;
    p.start(one);
    p.start(two, false);
    run(one, "script.eval", {{"code", "globalThis.done = []; world.on('geocache.finished', (d) => done.push(d.id))"}});
    one.step(45);
    two.step(45);
    CHECK(flag(one).time == doctest::Approx(0.75f).epsilon(0.001));
    CHECK(run(one, "game.state_hash", Json::object()) == run(two, "game.state_hash", Json::object()));
    const Json only = {{"components", Json::array({"GeometryCache"})}};
    const Json halfway = run(one, "game.state_hash", only).at("hash");
    two.step(1);
    CHECK(run(two, "game.state_hash", only).at("hash") != halfway);  // the clock of the cache is part of it

    // Saved and loaded back, it is where it was.
    run(one, "scene.save", {{"path", "scenes/saved.scene.json"}});
    one.step(100);
    CHECK(flag(one).time == doctest::Approx(1.5f));
    CHECK_FALSE(flag(one).playing);
    CHECK(run(one, "script.eval", {{"code", "done.join(',')"}}).at("value") == "flag");
    CHECK(run(one, "script.eval", {{"code", "done.length"}}).at("value") == 1);
    run(one, "scene.load", {{"path", "scenes/saved.scene.json"}});
    one.step(0);
    CHECK(flag(one).time == doctest::Approx(0.75f).epsilon(0.001));
    CHECK(flag(one).playing);
}

TEST_CASE("geometry cache in the engine: a screenshot of a game that does not wait shows the frame of time") {
    ReadsBetweenFrames reads;
    PlayProject p;
    Engine engine;
    p.start(engine);
    REQUIRE(engine.renderer() != nullptr);
    engine.renderer()->set_geometry_cache_wait(false);  // what a game in a window does
    const Entity e = engine.world().find("flag");
    // A light from the side: the frames of the wave differ by their shading alone.
    const Entity sun = engine.world().create("sun");
    engine.world().get<Transform>(sun)->rotation = {-40, 35, 0};
    engine.world().add<Light>(sun).type = LightType::Directional;
    GeometryCache& c = *engine.world().get<GeometryCache>(e);
    c.playing = false;
    c.playback = GeometryCachePlayback::Stream;  // from the GPU there is no frame to wait for
    const auto shot = [&](float time) {
        c.time = time;
        Image img;
        std::string error;
        REQUIRE_MESSAGE(engine.capture_frame(img, &error), error);
        CHECK_FALSE(engine.renderer()->geometry_cache_wait());  // the setting of the game is put back
        return img;
    };
    const Image start = shot(0.0f);
    const Image end = shot(1.5f);  // no worker has read this frame when the picture is asked for
    CHECK(pixels_apart(start, end) > 0);
    engine.renderer()->set_geometry_cache_wait(true);
    Image exact;
    std::string error;
    REQUIRE_MESSAGE(engine.capture_frame(exact, &error), error);
    check_same(end, exact);
}

TEST_CASE("geometry cache: inspect tells its memory and validate what is wrong with a component") {
    PlayProject p("loop", R"("platforms":["android"],)");
    const Json info = p.ok("assets.inspect", {{"path", "assets/wave.fageo"}});
    const Json& memory = info.at("geometryCache").at("memory");
    CHECK(memory.at("gpuBytesPerEntity").get<std::uint64_t>() > 0);
    CHECK(memory.at("decodedBytesPerFrame").get<std::uint64_t>() > 0);

    const ValidationReport clean = validate_project(p.dir);
    INFO(clean.to_text());  // this bare project misses other files: nothing may be about the cache or its component
    CHECK(clean.to_text().find("fageo") == std::string::npos);
    CHECK(clean.to_text().find("GeometryCache") == std::string::npos);

    const auto scene = [&](const std::string& component) {
        write_all(
            p.file("scenes/main.scene.json"),
            R"({"format":"factoria.scene/1","entities":[{"id":"flag","components":{"Transform":{},"GeometryCache":)" +
                component + "}}]}");
        return validate_project(p.dir).to_text();
    };
    CHECK(scene(R"({"cache":"assets/wvae.fageo"})").find("wvae.fageo") != std::string::npos);
    const std::string range = scene(R"({"cache":"assets/wave.fageo","startTime":1,"endTime":0.5})");
    CHECK(range.find("endTime") != std::string::npos);
    const std::string slot = scene(R"({"cache":"assets/wave.fageo","materials":{"clot":"materials/a.material.json"}})");
    CHECK(slot.find("cloth") != std::string::npos);
    const std::string missing =
        scene(R"({"cache":"assets/wave.fageo","materials":{"cloth":"materials/nope.material.json"}})");
    CHECK(missing.find("nope.material.json") != std::string::npos);
    const std::string track = scene(R"({"cache":"assets/wave.fageo","track":"shet"})");
    CHECK(track.find("sheet") != std::string::npos);

    // 420 x 420 vertices: a frame over a fifth of what a phone keeps of one cache.
    write_cache("assets/huge.fageo", {sheet(419, 0)}, 1.0);
    CHECK(validate_project(p.dir).to_text().find("huge.fageo") != std::string::npos);
    // A scene load does not know the project's platforms: the component alone has nothing to say about it.
    GeometryCache big;
    big.cache = "assets/huge.fageo";
    CHECK(geometry_cache_problems(big).empty());
}

TEST_CASE("geometry cache on the GPU: the frames are in memory, so losing the file changes nothing") {
    Stage stage;
    write_cache("assets/long.fageo", march(8), 0.1);
    View v;
    v.playback = GeometryCachePlayback::Gpu;
    const Entity e = v.cache("assets/long.fageo", at_frame(0));
    v.world.get<GeometryCache>(e)->interpolate = false;
    stage.render(v.world);
    REQUIRE(on_screen(stage, v.world, e) == 0);
    std::error_code ec;
    REQUIRE(fs::remove_file(stage.dir / "assets" / "long.fageo", ec));
    const std::uint64_t reads = RendererTestAccess::geo_cache_reads(stage.renderer);
    Errors errors;
    for (const int frame : {3, 7, 1}) {
        v.world.get<GeometryCache>(e)->time = at_frame(frame);
        stage.render(v.world);
        CHECK(on_screen(stage, v.world, e) == frame);
    }
    CHECK(RendererTestAccess::geo_cache_reads(stage.renderer) == reads);
    CHECK(errors.lines().empty());
    stage.renderer.reload_asset("assets/long.fageo");  // what a watcher does when it sees the file go
    for (const int frame : {5, 2}) {
        v.world.get<GeometryCache>(e)->time = at_frame(frame);
        stage.render(v.world);
        CHECK(on_screen(stage, v.world, e) == frame);
    }
    CHECK(RendererTestAccess::geo_cache_animations(stage.renderer) == 1);
}

TEST_CASE("geometry cache on the GPU: a file replaced while it plays is taken up") {
    Stage stage;
    write_cache("assets/swap.fageo", march(6), 0.1);
    View v;
    v.playback = GeometryCachePlayback::Gpu;
    const Entity e = v.cache("assets/swap.fageo", at_frame(2));
    v.world.get<GeometryCache>(e)->interpolate = false;
    stage.render(v.world);
    REQUIRE(on_screen(stage, v.world, e) == 2);
    write_cache("assets/swap.fageo", march(8, 30, 12), 0.1);
    stage.renderer.reload_asset("assets/swap.fageo");
    Errors errors;
    stage.render(v.world);
    CHECK(on_screen(stage, v.world, e) == 32);
    CHECK(RendererTestAccess::geo_cache_animations(stage.renderer) == 1);  // the one of the file before is gone
    CHECK(errors.lines().empty());
    // An effect that goes and comes back reads nothing again.
    const std::uint64_t reads = RendererTestAccess::geo_cache_reads(stage.renderer);
    const GeometryCache was = *v.world.get<GeometryCache>(e);
    v.world.remove<GeometryCache>(e);
    for (int i = 0; i < 20; ++i) stage.render(v.world);
    CHECK(RendererTestAccess::geo_cache_animations(stage.renderer) == 1);
    v.world.add<GeometryCache>(e) = was;
    stage.render(v.world);
    CHECK(on_screen(stage, v.world, e) == 32);
    CHECK(RendererTestAccess::geo_cache_reads(stage.renderer) == reads);
    // ... and after the builds it is kept for, it goes.
    RendererTestAccess::geo_cache_anim_limits(stage.renderer, kGeoCacheTotalAnimBytes, 3);
    v.world.remove<GeometryCache>(e);
    for (int i = 0; i < 2; ++i) stage.render(v.world);
    CHECK(RendererTestAccess::geo_cache_animations(stage.renderer) == 1);
    for (int i = 0; i < 4; ++i) stage.render(v.world);
    CHECK(RendererTestAccess::geo_cache_animations(stage.renderer) == 0);
}

TEST_CASE("geometry cache on the GPU: all the tracks share one budget, and what does not fit streams") {
    for (const GeometryCachePlayback how : {GeometryCachePlayback::Gpu, GeometryCachePlayback::Auto}) {
        INFO("gpu: " << (how == GeometryCachePlayback::Gpu));
        Stage stage;
        write_cache("assets/one.fageo", march(8), 0.1);
        write_cache("assets/two.fageo", march(8, 20), 0.1);
        View v;
        v.playback = how;
        const Entity one = v.cache("assets/one.fageo", at_frame(1));
        const Entity two = v.cache("assets/two.fageo", at_frame(1));
        for (const Entity e : {one, two}) v.world.get<GeometryCache>(e)->interpolate = false;
        stage.render(v.world);  // makes the renderer's caches, which take the limits
        RendererTestAccess::geo_cache_anim_limits(stage.renderer, 0, 0);
        stage.renderer.reload_asset("assets/one.fageo");
        stage.renderer.reload_asset("assets/two.fageo");
        RendererTestAccess::geo_cache_anim_limits(stage.renderer, 10000, 0);  // one of them is 8 KB and a bit
        Warnings warnings;
        for (int i = 0; i < 4; ++i) {
            stage.render(v.world);
            CHECK(RendererTestAccess::geo_cache_animations(stage.renderer) == 1);
            CHECK(on_screen(stage, v.world, one) == 1);
            CHECK(on_screen(stage, v.world, two) == 21);
        }
        CHECK(warnings.count("leave no room") == (how == GeometryCachePlayback::Gpu ? 1 : 0));
        // The first goes and makes room for the second.
        v.world.remove<GeometryCache>(one);
        stage.render(v.world);
        stage.render(v.world);
        CHECK(RendererTestAccess::geo_cache_animations(stage.renderer) == 1);
        const std::uint64_t reads = RendererTestAccess::geo_cache_reads(stage.renderer);
        v.world.get<GeometryCache>(two)->time = at_frame(5);
        stage.render(v.world);
        CHECK(on_screen(stage, v.world, two) == 25);
        CHECK(RendererTestAccess::geo_cache_reads(stage.renderer) == reads);  // from the GPU: nothing is read
    }
}

TEST_CASE("geometry cache on the GPU: auto counts together the tracks an entity plays") {
    Stage stage;
    // Two tracks of 17 MB of frames each.
    write_cache("assets/two.fageo", {sheet(419, 0), sheet(419, 1), sheet(419, 2)}, 0.1, {Mat4::identity()}, {true}, 2);
    View v;
    const Entity e = v.cache("assets/two.fageo");
    stage.render(v.world);
    CHECK(RendererTestAccess::geo_cache_animations(stage.renderer) == 0);
    v.world.get<GeometryCache>(e)->track = "sheet1";
    stage.render(v.world);
    CHECK(RendererTestAccess::geo_cache_animations(stage.renderer) == 1);
    // The track it no longer plays gives its place up.
    RendererTestAccess::geo_cache_anim_limits(stage.renderer, kGeoCacheTotalAnimBytes, 0);
    v.world.get<GeometryCache>(e)->track = "sheet";
    stage.render(v.world);
    stage.render(v.world);
    CHECK(RendererTestAccess::geo_cache_animations(stage.renderer) == 1);
}

TEST_CASE("geometry cache on the GPU: the box an entity is picked by is the box of what is drawn") {
    Stage stage;
    write_cache("assets/march.fageo", march(8), 0.1);
    View v;
    v.playback = GeometryCachePlayback::Gpu;
    const Entity e = v.cache("assets/march.fageo");
    auto opened = GeoCache::open("assets/march.fageo");
    REQUIRE(opened.ok());
    for (const bool interpolate : {true, false})
        for (const float time : {0.0f, 0.13f, 0.4f, 0.69f}) {
            INFO("time " << time << ", interpolate " << interpolate);
            GeometryCache& c = *v.world.get<GeometryCache>(e);
            c.interpolate = interpolate;
            c.time = time;
            stage.render(v.world);
            REQUIRE(RendererTestAccess::geo_cache_animations(stage.renderer) == 1);
            Vec3 lo, hi, pickLo, pickHi;
            REQUIRE(RendererTestAccess::geo_cache_bounds(stage.renderer, v.world, e, lo, hi));
            REQUIRE(geometry_cache_bounds(c, **opened, pickLo, pickHi));
            CHECK(pickLo.x == doctest::Approx(lo.x));
            CHECK(pickLo.y == doctest::Approx(lo.y));
            CHECK(pickHi.x == doctest::Approx(hi.x));
            CHECK(pickHi.y == doctest::Approx(hi.y));
        }
}

TEST_CASE("geometry cache on the GPU: a read in flight outlives what asked for it") {
    ReadsBetweenFrames reads;  // a read runs at jobs::end_frame(), so each step below happens while one is waiting
    auto stage = std::make_unique<Stage>();
    write_cache("assets/march.fageo", march(8), 0.1);
    Errors errors;
    auto v = std::make_unique<View>();
    v->playback = GeometryCachePlayback::Gpu;
    const Entity e = v->cache("assets/march.fageo", at_frame(2));
    v->world.get<GeometryCache>(e)->interpolate = false;
    stage->renderer.set_geometry_cache_wait(false);
    const auto start = [&] {
        stage->render(v->world);
        REQUIRE(on_screen(*stage, v->world, e) >= 0);  // it streams meanwhile
        REQUIRE(RendererTestAccess::geo_cache_loading(stage->renderer) == 1);
        REQUIRE(RendererTestAccess::geo_cache_animations(stage->renderer) == 0);
    };
    const auto finish = [&](int frame) {
        for (int i = 0; i < 4; ++i) {
            jobs::end_frame();
            stage->render(v->world);
        }
        CHECK(on_screen(*stage, v->world, e) == frame);
        CHECK(RendererTestAccess::geo_cache_animations(stage->renderer) == 1);
        CHECK(RendererTestAccess::geo_cache_loading(stage->renderer) == 0);
    };

    start();  // the file is read again under the read of what it was
    write_cache("assets/march.fageo", march(8, 30), 0.1);
    stage->renderer.reload_asset("assets/march.fageo");
    finish(32);

    stage->renderer.clear_asset_cache();  // everything unloaded
    start();
    stage->renderer.clear_asset_cache();
    jobs::end_frame();
    start();
    finish(32);

    stage->renderer.clear_asset_cache();  // the entity goes, and nothing is kept for later
    start();
    RendererTestAccess::geo_cache_anim_limits(stage->renderer, kGeoCacheTotalAnimBytes, 0);
    v->world.remove<GeometryCache>(e);
    stage->render(v->world);
    CHECK(RendererTestAccess::geo_cache_loading(stage->renderer) == 0);
    jobs::end_frame();
    auto& again = v->world.add<GeometryCache>(e);
    again.cache = "assets/march.fageo";
    again.time = at_frame(2);
    again.interpolate = false;
    again.playback = GeometryCachePlayback::Gpu;
    start();

    v = std::make_unique<View>();  // the world goes; the renderer drops what was of it after some hundreds of pictures
    for (int i = 0; i < 605; ++i) {
        stage->renderer.begin_frame();
        stage->renderer.render_world(v->world, 0);
        stage->renderer.end_frame();
        stage->gpu.end_frame();
        jobs::end_frame();
    }
    CHECK(RendererTestAccess::geo_cache_loading(stage->renderer) == 0);
    CHECK(RendererTestAccess::geo_cache_animations(stage->renderer) == 0);

    const Entity last = v->cache("assets/march.fageo");
    v->world.get<GeometryCache>(last)->playback = GeometryCachePlayback::Gpu;
    stage->render(v->world);
    REQUIRE(RendererTestAccess::geo_cache_loading(stage->renderer) == 1);
    stage.reset();  // the renderer closes with the read still to run
    jobs::end_frame();
    CHECK(errors.lines().empty());
}

TEST_CASE("geometry cache on the GPU: a large one is uploaded over several frames, one track at a time") {
    ReadsBetweenFrames reads;
    auto stage = std::make_unique<Stage>();
    // 17 MB of frames: three parts of 8 MB at most.
    const std::vector<GeoCacheMesh> frames = {sheet(419, 0), sheet(419, 1), sheet(419, 2)};
    write_cache("assets/large.fageo", frames, 0.1);
    write_cache("assets/other.fageo", frames, 0.1);
    View v;
    v.playback = GeometryCachePlayback::Stream;
    const Entity e = v.cache("assets/large.fageo", 0.2f);  // the last frame: the end of the image
    const Image streamed = stage->render(v.world);
    v.world.get<GeometryCache>(e)->playback = GeometryCachePlayback::Gpu;
    const auto animations = [&] { return RendererTestAccess::geo_cache_animations(stage->renderer); };
    const auto step = [&] {
        jobs::end_frame();
        return stage->render(v.world);
    };

    stage->renderer.set_geometry_cache_wait(false);
    int steps = 0;
    Image drawn;
    while (animations() == 0 && steps < 30) {
        drawn = step();
        ++steps;
    }
    REQUIRE(animations() == 1);
    REQUIRE(steps > 3);
    check_same(drawn, streamed);

    for (const int left : {1, 2}) {  // a capture that finds the upload with `left` parts to go ends it at once
        INFO("parts left " << left);
        stage->renderer.clear_asset_cache();
        for (int i = 0; i < steps - left; ++i) step();
        REQUIRE(animations() == 0);
        stage->renderer.set_geometry_cache_wait(true);
        check_same(stage->render(v.world), streamed);
        CHECK(animations() == 1);
        stage->renderer.set_geometry_cache_wait(false);
    }

    stage->renderer.clear_asset_cache();  // two asked for in one frame take turns
    const Entity second = v.cache("assets/other.fageo", 0.2f);
    v.world.get<GeometryCache>(second)->playback = GeometryCachePlayback::Gpu;
    int first = 0, both = 0;
    for (int i = 1; i <= 60 && both == 0; ++i) {
        step();
        if (animations() >= 1 && first == 0) first = i;
        if (animations() == 2) both = i;
    }
    CHECK(first > 0);
    CHECK(both > first);
    v.world.remove<GeometryCache>(second);

    stage->renderer.clear_asset_cache();
    for (int i = 0; i < steps - 1; ++i) step();
    REQUIRE(animations() == 0);
    stage.reset();  // the renderer closes in the middle of an upload
}

TEST_CASE("geometry cache on the GPU: entities at their own times draw together, as they do streamed") {
    Stage stage;
    write_cache("assets/wave.fageo", waves(8), 0.1);
    std::vector<std::uint8_t> bumps;
    for (int y = 0; y < 16; ++y)
        for (int x = 0; x < 16; ++x)
            bumps.insert(bumps.end(),
                         {std::uint8_t(x % 8 < 4 ? 70 : 186), std::uint8_t(y % 8 < 4 ? 70 : 186), 220, 255});
    Image normals;
    normals.width = normals.height = 16;
    normals.rgba = bumps;
    REQUIRE(save_png(normals, "assets/bumps.png").ok());
    for (const char* normalMap : {"", "assets/bumps.png"}) {  // without tangents in the image, and with them
        INFO("normalMap '" << normalMap << "'");
        Image drawn[2];
        int calls[2]{};
        for (std::size_t k = 0; k < 2; ++k) {
            View v(true);
            v.playback = kPlaybacks[k];
            for (int i = 0; i < 9; ++i) {
                const Entity e = v.cache("assets/wave.fageo", 0.013f + 0.07f * float(i),
                                         {0.65f * float(i % 3 - 1), 0.65f * float(i / 3 - 1), 0}, 0.45f);
                v.world.get<GeometryCache>(e)->normalMap = normalMap;
            }
            drawn[k] = stage.render(v.world);
            calls[k] = stage.renderer.stats(false).drawCalls;
        }
        check_same(drawn[1], drawn[0]);
        CHECK(calls[1] <= calls[0] - 8);  // one instanced draw where there were nine
        // One with tangents and one without; the one of the loop before is kept a while.
        CHECK(RendererTestAccess::geo_cache_animations(stage.renderer) == (*normalMap ? 2 : 1));
    }
}

TEST_CASE("geometry cache on the GPU: what cannot play from it streams, and inspect and validate say why") {
    PlayProject p;
    write_cache("assets/changes.fageo", {sheet(6, 0), sheet(10, 1.5f)}, 1.0);
    write_cache("assets/big.fageo",
                {sheet(419, 0), sheet(419, 1), sheet(419, 2), sheet(419, 3), sheet(419, 4), sheet(419, 5)}, 0.1);
    const auto playback = [&](const std::string& path) {
        return p.ok("assets.inspect", {{"path", path}}).at("geometryCache").at("tracks").at(0).at("playback");
    };
    const Json small = playback("assets/wave.fageo");
    CHECK(small.at("auto") == "gpu");
    CHECK(small.at("gpuAllowed") == true);
    CHECK(small.at("gpuFrameBytes") == 4 * 169 * 2 * 16);  // four frames, 13 x 13 vertices, position and normal
    CHECK_FALSE(small.contains("reason"));
    const Json changes = playback("assets/changes.fageo");
    CHECK(changes.at("auto") == "stream");
    CHECK(changes.at("gpuAllowed") == false);
    CHECK(changes.at("reason").get<std::string>().find("topology") != std::string::npos);
    const Json big = playback("assets/big.fageo");  // 34 MB of frames: over what auto takes, under the most
    CHECK(big.at("auto") == "stream");
    CHECK(big.at("gpuAllowed") == true);
    CHECK(big.at("reason").get<std::string>().find("32 MB") != std::string::npos);

    const auto animations = [&](const std::string& path, GeometryCachePlayback how, bool shells) {
        Stage stage;
        fs::set_project_root(p.dir);
        View v;
        v.playback = how;
        const Entity e = v.cache(path);
        if (shells) v.world.add<Shells>(e);
        stage.render(v.world);
        return RendererTestAccess::geo_cache_animations(stage.renderer);
    };
    CHECK(animations("assets/wave.fageo", GeometryCachePlayback::Auto, false) == 1);
    CHECK(animations("assets/wave.fageo", GeometryCachePlayback::Stream, false) == 0);
    CHECK(animations("assets/wave.fageo", GeometryCachePlayback::Gpu, true) == 0);  // Shells draws the vertex buffer
    CHECK(animations("assets/changes.fageo", GeometryCachePlayback::Gpu, false) == 0);
    CHECK(animations("assets/big.fageo", GeometryCachePlayback::Auto, false) == 0);
    CHECK(animations("assets/big.fageo", GeometryCachePlayback::Gpu, false) == 1);

    GeometryCache c;
    c.cache = "assets/changes.fageo";
    CHECK(geometry_cache_problems(c).empty());
    c.playback = GeometryCachePlayback::Gpu;
    const auto problems = geometry_cache_problems(c);
    REQUIRE(problems.size() == 1);
    CHECK(problems[0].pointer == "/playback");
    CHECK_FALSE(problems[0].error);
}

TEST_CASE("geometry cache on the GPU: a material with a shader of its own draws what it draws streamed") {
    SetupContext context;
    FA_SKIP_WITHOUT_SHDC(context, "sokol-shdc is not installed (SOKOL_SHDC, or `factoria setup shaders`): custom "
                                  "materials over geometry caches are not drawn here; CI draws them");
    Stage stage;
    stage.renderer.set_shader_compiler(make_engine_shader_compiler(fs::path_to_utf8(stage.dir), context));
    write_cache("assets/wave.fageo", waves(4), 0.5);
    std::filesystem::create_directories(stage.dir / "shaders");
    std::filesystem::create_directories(stage.dir / "materials");
    REQUIRE(fs::write_text("shaders/slope.surface.glsl",
                           "void surface(in SurfaceInput i, inout Surface s) { s.albedo = vec3(0.2); "
                           "s.emission = 0.6 * abs(s.normal) * s.albedo.x * 3.0; }\n")
                .ok());
    REQUIRE(fs::write_text("materials/slope.material.json",
                           R"({"format": "factoria.material/1", "shader": "shaders/slope.surface.glsl"})")
                .ok());
    Image drawn[2];
    for (std::size_t k = 0; k < 2; ++k) {
        View v(true);
        v.playback = kPlaybacks[k];
        const Entity e = v.cache("assets/wave.fageo", 0.75f);
        v.world.get<GeometryCache>(e)->material = "materials/slope.material.json";
        Errors errors;
        drawn[k] = stage.render(v.world);
        CHECK(errors.lines().empty());
        CHECK(stage.renderer.stats().materialFallbacks.empty());
        CHECK(RendererTestAccess::geo_cache_animations(stage.renderer) == k);
    }
    View plain(true);
    const Entity e = plain.cache("assets/wave.fageo", 0.75f);
    REQUIRE(plain.world.alive(e));
    CHECK(pixels_apart(drawn[0], stage.render(plain.world)) > 500);  // the material's own shader drew it
    check_same(drawn[1], drawn[0]);
}
