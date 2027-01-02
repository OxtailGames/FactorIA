// M126.3: the software rays (src/soft_rays.cpp, shaders/softrays.glsl, SceneSettings.softwareRays).
//
// The scene is a closed box 6 x 3 x 6 m (walls 30 cm thick, outside it) seen from inside, with a camera that looks down at the floor.
// Everything in gamma colour space, so a pixel is albedo * light + emissive as written.
#include "test_util.h"

#include <cmath>
#include <filesystem>
#include <string>
#include <vector>

#include "../../audio/tests/alloc_counter.h"
#include "fa/core/image_float.h"
#include "fa/render/lightmap_geometry.h"
#include "fa/scene/light_probes.h"
#include "fa/scene/lightmap_bake.h"
#include "fa/scene/lightmap_manifest.h"
#include "fa/scene/lightmap_uv.h"
#include "fa/scene/mesh_relief.h"
#include "fa/scene/mesh_store.h"
#include "frame_graph.h"
#include "renderer_ssgi.h"
#include "renderer_test_access.h"
#include "rt_scene.h"
#include "soft_rays.h"

using namespace fa;
using namespace fa::test;

namespace {

// A renderer of its own on the test GPU, at 160x90 design pixels: every case starts without any history.
struct Own {
    Gfx& g;
    Renderer r;
    bool ok = false;
    std::string error;
    explicit Own(Gfx& gx) : g(gx) {
        RendererDesc d;
        d.designWidth = 160;
        d.designHeight = 90;
        d.headless = true;
        d.adoptContext = true;
        ok = r.init(d, g.gpu.environment(), &error);
    }
    ~Own() { r.shutdown(); }
    Own(const Own&) = delete;
    Own& operator=(const Own&) = delete;
    void frame(World& w) {
        r.begin_frame();
        r.render_world(w, 1.0f / 60.0f);
        r.end_frame();
        g.gpu.end_frame();
    }
    Image draw(World& w, int frames = 1) {
        for (int i = 0; i < frames; ++i) frame(w);
        Image img;
        std::string err;
        const bool captured = r.capture(img, &err);
        INFO("capture error: " << err);
        REQUIRE(captured);
        return img;
    }
    // Draws until the world is composed and every page's lit points rest; the frames it took.
    int settle(World& w, int most = 600) {
        for (int i = 1; i <= most; ++i) {
            frame(w);
            const render::SoftwareRaysStats s = r.software_rays_stats();
            if (i >= 8 && s.pending == 0 && s.unsettled == 0 && s.lightPages == 0 && !r.software_rays_loading())
                return i;
        }
        return most + 1;
    }
    int passes(const std::string& part) {
        const render::FrameGraph* graph = render::renderer_frame_graph(r);
        REQUIRE(graph != nullptr);
        int n = 0;
        for (const std::string& s : graph->order_names())
            if (s.find(part) != std::string::npos) ++n;
        return n;
    }
};

bool supported(Gfx& g) {
    const bool yes = g.renderer.supports("softwareRays");
    if (!yes) MESSAGE("skipped: this backend does not run softwareRays (render.supports)");
    return yes;
}

// The mean brightness of a 20 x 10 window, in 8-bit levels.
double level(const Image& img, int cx, int cy) {
    double sum = 0.0;
    for (int y = cy - 5; y < cy + 5; ++y)
        for (int x = cx - 10; x < cx + 10; ++x) {
            const Color c = img.pixel(x, y);
            sum += (c.r + c.g + c.b) / 3.0 * 255.0;
        }
    return sum / 200.0;
}

// For a check that failed on a machine nobody can look at: what the traced world holds, and the brightness down three
// columns of the picture (near its left side, in the middle and near its right side).
std::string rays_report(Own& own, const Image& img) {
    const render::SoftwareRaysStats s = own.r.software_rays_stats();
    std::string out = "meshes " + std::to_string(s.instances) + ", pages " + std::to_string(s.pages) + " (to compose " +
                      std::to_string(s.pending) + ", unsettled " + std::to_string(s.unsettled) + ", dropped " +
                      std::to_string(s.dropped) + "), fields " + std::to_string(s.fields) + " (being built " +
                      std::to_string(s.fieldsBuilding) + ", left out " + std::to_string(s.fieldsLeft) + ")";
    for (int x : {30, 80, 128}) {
        out += "; x " + std::to_string(x) + ":";
        for (int y = 10; y <= 80; y += 10) out += " " + std::to_string(int(level(img, x, y) + 0.5));
    }
    return out;
}

Entity add_box(World& w, const char* name, Vec3 pos, Vec3 scale, float albedo, float emissive = 0.0f) {
    Entity e = make(w, name, pos);
    w.get<Transform>(e)->scale = scale;
    auto& m = w.add<MeshRenderer>(e);
    m.mesh = "cube";
    m.color = Color{albedo, albedo, albedo, 1};
    m.emissive = Color{emissive, emissive, emissive, 1};
    m.roughness = 1.0f;
    return e;
}

struct Room {
    World w;
    Entity cam = kNullEntity, lid = kNullEntity;
    explicit Room(float ambient = 0.4f, float albedo = 0.8f, float emissive = 0.0f, bool closed = true) {
        const Color c{ambient, ambient, ambient, 1.0f};
        w.settings().colorSpace = ColorSpace::Gamma;
        w.settings().ambientLight = w.settings().skyColor = w.settings().horizonColor = c;
        w.settings().softwareRays = SoftwareRays::On;
        cam = make(w, "cam", {1.5f, 2.0f, 2.8f});
        w.get<Transform>(cam)->rotation = {-40, 0, 0};
        auto& camera = w.add<Camera>(cam);
        camera.projection = Projection::Perspective;
        camera.fov = 60.0f;
        camera.clearColor = Color{0, 0, 0, 1};
        add_box(w, "floor", {0, -0.15f, 0}, {6.6f, 0.3f, 6.6f}, albedo, emissive);
        if (!closed) return;
        lid = add_box(w, "ceiling", {0, 3.15f, 0}, {6.6f, 0.3f, 6.6f}, albedo, emissive);
        add_box(w, "left", {-3.15f, 1.5f, 0}, {0.3f, 3, 6.6f}, albedo, emissive);
        add_box(w, "right", {3.15f, 1.5f, 0}, {0.3f, 3, 6.6f}, albedo, emissive);
        add_box(w, "back", {0, 1.5f, -3.15f}, {6.6f, 3, 0.3f}, albedo, emissive);
        add_box(w, "front", {0, 1.5f, 3.15f}, {6.6f, 3, 0.3f}, albedo, emissive);
    }
};

// Where the floor shows in the picture (the camera is in the half x > 0 and sees the floor of that half there).
constexpr int kFloorX = 95, kFloorY = 60;

}  // namespace

TEST_CASE("software rays: off costs nothing") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    Room room;
    room.w.settings().softwareRays = SoftwareRays::Off;
    const Image off = own.draw(room.w, 4);
    CHECK_FALSE(own.r.software_rays_stats().on);
    CHECK(own.r.software_rays_stats().gpuBytes == 0);
    CHECK(render::renderer_software_world(own.r) == nullptr);
    CHECK(own.passes("soft") == 0);
    CHECK(level(off, kFloorX, kFloorY) == doctest::Approx(0.8 * 0.4 * 255.0).epsilon(0.05));  // the ambient light
}

TEST_CASE("software rays: under an open uniform sky the traced light is the ambient light") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    Room room(0.4f, 0.8f, 0.0f, false);
    const Image on = own.draw(room.w, 30);
    const double measured = level(on, 80, 60);
    MESSAGE("open floor " << measured << ", ambient " << 0.8 * 0.4 * 255.0);
    CHECK(measured == doctest::Approx(0.8 * 0.4 * 255.0).epsilon(0.08));
    room.w.settings().softwareRays = SoftwareRays::High;  // a ray for each 2x2 pixels: more rays, the same light
    const double fine = level(own.draw(room.w, 30), 80, 60);
    CHECK(fine == doctest::Approx(0.8 * 0.4 * 255.0).epsilon(0.08));
}

TEST_CASE("software rays: a closed room is dark, and a still one settles to nothing done") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    Room room;
    const int frames = own.settle(room.w);
    const Image on = own.draw(room.w);
    MESSAGE("settled in " << frames << " frames");
    CHECK(frames <= 600);
    MESSAGE("closed floor " << level(on, kFloorX, kFloorY));
    CHECK(level(on, kFloorX, kFloorY) < 12.0);  // 82 with the ambient light alone
    const render::SoftwareRaysStats s = own.r.software_rays_stats();
    CHECK(s.on);
    CHECK(s.instances == 6);  // the six faces
    CHECK(s.pages > 0);
    CHECK(s.pending == 0);
    CHECK(s.updated == 0);
    CHECK(s.lightPages == 0);
    CHECK(s.unsettled == 0);
    CHECK(s.dropped == 0);
    CHECK(own.passes("soft-gather") == 1);
}

TEST_CASE("software rays: a furnace, every face giving 0.2 and reflecting half, ends at 0.4") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    Room room(0.1f, 0.5f, 0.2f);
    own.settle(room.w);
    const Image on = own.draw(room.w, 16);
    const double measured = level(on, kFloorX, kFloorY);
    MESSAGE("furnace floor " << measured << ", expected " << 0.4 * 255.0);
    // 64 without the effect (0.5 * 0.1 + 0.2); the emissive light and every bounce of it end at 0.2 / (1 - 0.5).
    CHECK(measured == doctest::Approx(0.4 * 255.0).epsilon(0.12));
}

TEST_CASE("software rays: a 5 cm wall holds the light back, without it the room lights, and the lamp can move") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    Room room;
    const Entity wall = add_box(room.w, "divider", {0, 1.5f, 0}, {0.05f, 3, 6}, 0.8f);
    const Entity lamp = add_box(room.w, "lamp", {-1.5f, 2.9f, 0}, {2, 0.1f, 4}, 0.0f, 1.0f);
    room.w.get<MeshRenderer>(lamp)->emissiveStrength = 4.0f;
    const double shut = level(own.draw(room.w, 60), kFloorX, kFloorY);
    CHECK(shut < 14.0);

    room.w.get<Transform>(lamp)->position.x = 1.5f;  // into the camera's half
    const double near_lamp = level(own.draw(room.w, 60), kFloorX, kFloorY);
    CHECK(near_lamp > shut + 40.0);
    room.w.get<Transform>(lamp)->position.x = -1.5f;
    const double gone = level(own.draw(room.w, 180), kFloorX, kFloorY);
    CHECK(gone < 14.0);  // and nothing of it stays behind

    room.w.destroy(wall);
    const double soon = level(own.draw(room.w, 30), kFloorX, kFloorY);
    const double open = level(own.draw(room.w, 60), kFloorX, kFloorY);
    MESSAGE("divider " << shut << ", lamp on this side " << near_lamp << ", and gone again " << gone
                       << ", wall removed: after 30 frames " << soon << ", after 90 " << open);
    CHECK(open > shut + 30.0);
    CHECK(soon > shut + 0.6 * (open - shut));
}

// The picture's own direct light has no shadows here, so what the effect adds on the floor is the bounce alone: it shows which
// surfaces the lit points found lit, with a shadow that the fields cast.
TEST_CASE("software rays: a lamp and the sun light the bounce only where nothing is in the way") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    for (const LightType type : {LightType::Point, LightType::Directional}) {
        INFO("light type " << int(type));
        Own own(g);
        REQUIRE_MESSAGE(own.ok, own.error);
        Room room(0.0f);
        const Entity lamp = make(room.w, "lamp", {0.5f, 2.0f, -1.0f});
        room.w.get<Transform>(lamp)->rotation = {-90, 0, 0};  // the sun from straight above
        Light& light = room.w.add<Light>(lamp);
        light.type = type;
        light.range = 12.0f;
        light.intensity = 0.8f;
        const auto added = [&] {
            room.w.settings().softwareRays = SoftwareRays::Off;
            const double off = level(own.draw(room.w, 4), kFloorX, kFloorY);
            room.w.settings().softwareRays = SoftwareRays::On;
            const double on = level(own.draw(room.w, 80), kFloorX, kFloorY);
            MESSAGE("off " << off << ", on " << on);
            return on - off;
        };
        // Outside the closed room: over the ceiling.
        room.w.get<Transform>(lamp)->position = {0.5f, 5.0f, -1.0f};
        const double outside = added();
        // Inside it (the sun: with the ceiling gone).
        if (type == LightType::Directional)
            room.w.destroy(room.lid);
        else
            room.w.get<Transform>(lamp)->position = {0.5f, 2.0f, -1.0f};
        const double inside = added();
        MESSAGE("bounce with the light outside " << outside << ", with it inside " << inside);
        CHECK(std::abs(outside) < 4.0);
        CHECK(inside > 12.0);
    }
}

TEST_CASE("software rays: two views, and the three debug views") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    Room room;
    room.w.get<Camera>(room.cam)->viewport = Rect{0, 0, 0.5f, 1};
    const Entity second = make(room.w, "second", {-1.5f, 2.0f, 2.8f});
    room.w.get<Transform>(second)->rotation = {-40, 0, 0};
    auto& camera = room.w.add<Camera>(second);
    camera = *room.w.get<Camera>(room.cam);
    camera.viewport = Rect{0.5f, 0, 0.5f, 1};
    camera.depth = 1;
    own.settle(room.w);
    const Image two = own.draw(room.w);
    CHECK(level(two, 40, kFloorY) < 14.0);
    CHECK(level(two, 120, kFloorY) < 14.0);
    // One world for the views of the main picture, composed round the first camera: the other view and a capture of a
    // camera in another place neither empty it nor compose it again.
    room.w.get<Transform>(second)->position = {60.0f, 2.0f, 2.8f};
    own.settle(room.w);
    const render::SoftwareRaysStats still = own.r.software_rays_stats();
    Renderer::CameraCapture spec;
    spec.camera = second;
    spec.width = 64;
    spec.height = 36;
    Image other;
    std::string error;
    REQUIRE_MESSAGE(own.r.capture_camera(room.w, spec, other, &error), error);
    own.frame(room.w);
    CHECK(own.r.software_rays_stats().updated == 0);
    CHECK(own.r.software_rays_stats().pending == 0);
    CHECK(own.r.software_rays_stats().lightPages == 0);
    CHECK(own.r.software_rays_stats().pages == still.pages);
    room.w.get<Transform>(second)->position = {-1.5f, 2.0f, 2.8f};

    // The debug views build the world even with the setting off.
    room.w.settings().softwareRays = SoftwareRays::Off;
    std::vector<Image> views;
    for (DebugView view : {DebugView::SoftwareFields, DebugView::SoftwareClipmap, DebugView::SoftwareCache}) {
        own.r.set_debug_view(view);
        views.push_back(own.draw(room.w, view == DebugView::SoftwareCache ? 30 : 4));
    }
    CHECK(level(views[0], 40, kFloorY) > 40.0);  // normals as colours
    CHECK(level(views[1], 40, kFloorY) > 40.0);  // the level's tint
    CHECK(level(views[2], 40, kFloorY) < 14.0);  // no lamp: the lit points are dark
    const Color fields = views[0].pixel(40, kFloorY), clipmap = views[1].pixel(40, kFloorY);
    CHECK(std::abs(fields.r - clipmap.r) + std::abs(fields.g - clipmap.g) + std::abs(fields.b - clipmap.b) > 0.1f);
}

TEST_CASE("software rays: meshes that come and go leave the world as it was") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    Room room;
    own.draw(room.w, 30);
    const render::SoftwareRaysStats before = own.r.software_rays_stats();
    std::vector<Entity> extra;
    for (int i = 0; i < 24; ++i)
        extra.push_back(add_box(room.w, ("extra" + std::to_string(i)).c_str(),
                                {-2.0f + 0.5f * float(i % 8), 1.0f, -2.0f + float(i / 8)}, {0.6f, 0.6f, 0.6f}, 0.5f));
    own.draw(room.w, 30);
    CHECK(own.r.software_rays_stats().instances == before.instances + 24);
    CHECK(own.r.software_rays_stats().pages >= before.pages);
    for (Entity e : extra) room.w.destroy(e);
    own.draw(room.w, 30);
    const render::SoftwareRaysStats after = own.r.software_rays_stats();
    CHECK(after.instances == before.instances);
    CHECK(after.pages == before.pages);
    CHECK(after.pending == 0);
    // 60 frames after the setting goes off and no one asks, the buffers and the world are released.
    room.w.settings().softwareRays = SoftwareRays::Off;
    own.draw(room.w, 70);
    CHECK_FALSE(own.r.software_rays_stats().on);
    CHECK(render::renderer_software_world(own.r) == nullptr);
}

TEST_CASE("software rays: meshes removed while pages still name them leave nothing behind") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    Room room(0.4f, 0.8f, 0.0f, false);
    own.settle(room.w);
    const double bare = level(own.draw(room.w), kFloorX, kFloorY);
    std::vector<Entity> balls;
    for (int i = 0; i < 40; ++i) {
        const Entity e = make(room.w, ("ball" + std::to_string(i)).c_str(),
                              {-2.4f + 0.7f * float(i % 8), 0.45f, -2.4f + 1.1f * float(i / 8)});
        room.w.get<Transform>(e)->scale = {0.6f, 0.6f, 0.6f};
        room.w.add<MeshRenderer>(e).mesh = "sphere";
        balls.push_back(e);
    }
    own.settle(room.w);
    CHECK(own.r.software_rays_stats().fields == 1);
    for (const Entity e : balls) room.w.destroy(e);
    // The frames right after: more pages name the rows that are gone than one frame composes again.
    for (int i = 0; i < 3; ++i) {
        const double now = level(own.draw(room.w), kFloorX, kFloorY);
        MESSAGE("frame " << i << " after: " << now << ", bare " << bare);
        CHECK(now > 0.4 * bare);
        CHECK(now < 1.2 * bare);
    }
    own.settle(room.w);
    CHECK(level(own.draw(room.w, 16), kFloorX, kFloorY) == doctest::Approx(bare).epsilon(0.04));
}

TEST_CASE("software rays: a mesh a script keeps changing gets no field until it rests") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    Room room(0.4f, 0.8f, 0.0f, false);
    MeshInput in;
    in.positions = {-1, 0, 0, 1, 0, 0, 1, 2, 0, -1, 2, 0};
    in.indices = {0, 1, 2, 0, 2, 3};
    in.hasIndices = true;
    auto id = room.w.meshes().create(in);
    REQUIRE(id.ok());
    const Entity e = make(room.w, "sheet", {0, 0.5f, 0});
    room.w.add<MeshRenderer>(e).mesh = *id;
    own.draw(room.w, 4);
    CHECK(own.r.software_rays_stats().fields == 1);
    for (int i = 0; i < 20; ++i) {
        in.positions[7] = 2.0f + 0.01f * float(i);
        REQUIRE(room.w.meshes().update(*id, in));
        own.draw(room.w);
        if (i == 0) continue;  // the first change may arrive with the frame after
        CHECK(own.r.software_rays_stats().fields == 0);
        CHECK(own.r.software_rays_stats().fieldsBuilding == 0);
    }
    own.draw(room.w, 12);
    CHECK(own.r.software_rays_stats().fields == 1);
    CHECK_FALSE(own.r.software_rays_loading());
}

TEST_CASE("software rays: an interactive frame leaves the fields to jobs, a capture and a release wait for them") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Room room(0.4f, 0.8f, 0.0f, false);
    const auto ball = [&](const char* name, const char* mesh, float x) {
        const Entity e = make(room.w, name, {x, 0.6f, 0});
        room.w.add<MeshRenderer>(e).mesh = mesh;
    };
    ball("a", "sphere", -1.5f);
    ball("b", "cylinder", 0.0f);
    ball("c", "capsule", 1.5f);
    {
        Own own(g);
        REQUIRE_MESSAGE(own.ok, own.error);
        own.r.set_software_rays_exact(false);
        own.draw(room.w);
        CHECK(own.r.software_rays_loading());  // one mesh's geometry a frame
        CHECK(own.r.software_rays_stats().fields < 3);
        int rounds = 0;
        for (; rounds < 16 && own.r.software_rays_loading(); ++rounds) {
            own.r.finish_software_rays();
            own.draw(room.w);
        }
        CHECK(rounds <= 2);
        CHECK(own.r.software_rays_stats().fields == 3);
        CHECK(own.r.software_rays_stats().instances == 4);
    }
    // A renderer that goes with builds in flight waits for them.
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    own.r.set_software_rays_exact(false);
    own.draw(room.w);
    CHECK(own.r.software_rays_loading());
}

TEST_CASE("software rays: a realtime probe volume of a game being played asks for a relief instead of making it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    for (const bool exact : {false, true}) {
        CAPTURE(exact);
        Room room(0.4f, 0.8f, 0.0f, false);
        const Entity volume = room.w.create("probes");
        auto& v = room.w.add<ProbeVolumeComponent>(volume);
        v.mode = ProbeVolumeMode::Realtime;
        v.fitScene = false;
        v.size = {6, 3, 6};
        v.minSpacing = v.maxSpacing = 1.5f;
        const Entity wall = make(room.w, "relief", {0, 1, 0});
        auto& m = room.w.add<MeshRenderer>(wall);
        m.displacementMap = "no/such/height.png";  // asked for like any other; it ends flat
        m.displacementScale = exact ? 0.31f : 0.32f;
        Own own(g);
        REQUIRE_MESSAGE(own.ok, own.error);
        own.r.set_software_rays_exact(exact);
        own.draw(room.w, 4);
        CHECK((displacement::reliefs_missed(room.w) > 0) == !exact);
        CHECK_FALSE(displacement::reliefs_pending(room.w));  // no job pool here: taken by the frames
    }
}

TEST_CASE("software rays: a still frame allocates no more for hundreds of meshes than for a few") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    // What a still frame with the setting on allocates over one with it off.
    const auto extra = [&](int balls) {
        Own own(g);
        REQUIRE_MESSAGE(own.ok, own.error);
        Room room;
        for (int i = 0; i < balls; ++i) {
            const Entity e =
                make(room.w, ("ball" + std::to_string(i)).c_str(),
                     {-2.5f + 0.25f * float(i % 20), 0.4f + 0.3f * float(i / 400), -2.5f + 0.25f * float(i / 20 % 20)});
            room.w.get<Transform>(e)->scale = {0.5f, 0.5f, 0.5f};
            room.w.add<MeshRenderer>(e).mesh = "sphere";
        }
        const auto still = [&] {
            own.draw(room.w, 12);
            std::size_t least = std::size_t(-1);
            for (int i = 0; i < 8; ++i) {
                const audio_test::AllocCounter::Scope scope;
                own.r.begin_frame();
                own.r.render_world(room.w, 0.0f);
                own.r.end_frame();
                least = std::min(least, std::size_t(scope.count()));
                g.gpu.end_frame();
            }
            return least;
        };
        own.settle(room.w, 2000);
        const std::size_t on = still();
        CHECK(own.r.software_rays_stats().instances == 6 + balls);
        room.w.settings().softwareRays = SoftwareRays::Off;
        const std::size_t off = still();
        MESSAGE(balls << " meshes: " << on << " allocations a still frame with the rays, " << off << " without");
        return std::ptrdiff_t(on) - std::ptrdiff_t(off);
    };
    const std::ptrdiff_t few = extra(20), many = extra(300);
    // The frame graph's own passes allocate, at any number of meshes. 280 meshes more must not add one each.
    if constexpr (audio_test::AllocCounter::available) CHECK(many <= few + 8);
}

// M126.4: SceneSettings.globalIllumination "gather", the probes on the screen (shaders/softrays.glsl, soft_probe).
namespace {

bool gathers(Gfx& g) {
    const bool yes = g.renderer.supports("giGather");
    if (!yes) MESSAGE("skipped: this backend does not run globalIllumination gather (render.supports)");
    return yes;
}

struct GatherRoom : Room {
    explicit GatherRoom(float ambient = 0.4f, float albedo = 0.8f, float emissive = 0.0f, bool closed = true)
        : Room(ambient, albedo, emissive, closed) {
        w.settings().softwareRays = SoftwareRays::Off;
        w.settings().globalIllumination = GlobalIllumination::Gather;
    }
};

// Bakes by hand: `box` reads a red lightmap page. The manifest's probes (black, far from the room) reach nothing.
void light_map(World& w, Entity box) {
    std::filesystem::create_directories(fs::project_root() / "scenes");
    auto page = ImageF::create(4, 4, 3);
    REQUIRE(page.ok());
    for (int y = 0; y < 4; ++y)
        for (int x = 0; x < 4; ++x) page->at(x, y)[0] = 0.6f;
    REQUIRE(save_hdr(*page, "scenes/gather.lightmap.0.hdr").ok());
    ProbeSet set;
    LightProbeGroup group;
    group.size = {1, 1, 1};
    group.spacing = 1.0f;
    REQUIRE(add_probe_group(set, "group", group, {200, 0, 0}).ok());
    set.sh.assign(set.size(), ShL2{});
    set.valid.assign(set.size(), 1);
    const std::vector<std::uint8_t> bytes = encode_probe_set(set);
    REQUIRE(fs::write_bytes("scenes/gather.lightmap.probes", bytes.data(), bytes.size()).ok());
    LightmapManifest m;
    m.uvVersion = kLightmapUvVersion;
    m.settingsHash = "0123456789abcdef";
    m.pages.push_back({"scenes/gather.lightmap.0.hdr", 4, 4});
    LightmapEntry entry;
    entry.id = w.id_of(box);
    entry.mesh = "cube";
    entry.page = 0;
    const auto geometry = render::lightmap_mesh_geometry("cube");
    REQUIRE(geometry.ok());
    entry.uv = geometry->uvKind;
    entry.meshHash = lightmap_hash_hex(geometry->hash);
    m.entities.push_back(entry);
    m.probes.file = "scenes/gather.lightmap.probes";
    m.probes.count = int(set.size());
    REQUIRE(fs::write_text("scenes/gather.lightmap.json", lightmap_manifest_to_json(m).dump(2)).ok());
    w.settings().lightmaps = "scenes/gather.lightmap.json";
}

double brightness(const Image& img) {
    double sum = 0.0;
    for (int y = 0; y < img.height; ++y)
        for (int x = 0; x < img.width; ++x) {
            const Color c = img.pixel(x, y);
            sum += (c.r + c.g + c.b) / 3.0 * 255.0;
        }
    return sum / double(img.width * img.height);
}

double mean_error(const Image& a, const Image& b) {
    double sum = 0.0;
    for (int y = 0; y < a.height; ++y)
        for (int x = 0; x < a.width; ++x) {
            const Color p = a.pixel(x, y), q = b.pixel(x, y);
            sum += (std::fabs(p.r - q.r) + std::fabs(p.g - q.g) + std::fabs(p.b - q.b)) / 3.0 * 255.0;
        }
    return sum / double(a.width * a.height);
}

}  // namespace

TEST_CASE("global illumination gather: baked light stays as it is, and a RealtimeGI is not counted a second time") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!gathers(g)) return;
    // A box under an open sky's worth of ambient light in a closed room: the gather darkens what it lights.
    const auto box_level = [&](bool gather, bool baked) {
        Own own(g);
        REQUIRE_MESSAGE(own.ok, own.error);
        GatherRoom room;
        if (!gather) room.w.settings().globalIllumination = GlobalIllumination::Probes;
        const Entity box = add_box(room.w, "box", {0.4f, 0.5f, -0.2f}, {1.0f, 1.0f, 1.0f}, 0.8f);
        if (baked) light_map(room.w, box);
        const Image img = own.draw(room.w, 60);
        return level(img, 54, 26);  // the box
    };
    const double ambient = box_level(false, false);
    const double gathered = box_level(true, false);
    CHECK(gathered < ambient - 30.0);  // the box is one the gather lights
    const double bakedAlone = box_level(false, true);
    const double bakedGather = box_level(true, true);
    MESSAGE("box: ambient " << ambient << ", gathered " << gathered << ", baked " << bakedAlone
                            << ", baked with the gather " << bakedGather);
    CHECK(std::fabs(bakedGather - bakedAlone) < 2.0);
    // A lamp in a room with no ambient light: a grid's light would come on top of what the gather finds.
    const auto lamp_lit = [&](bool grid) {
        Own own(g);
        REQUIRE_MESSAGE(own.ok, own.error);
        GatherRoom room(0.0f);
        add_box(room.w, "lamp", {0.0f, 2.4f, 0.0f}, {1.5f, 0.2f, 1.5f}, 0.0f, 4.0f);
        if (grid) {
            const Entity e = make(room.w, "gi", {0, 1.1f, 0});  // probes from just above the floor to below the lamp
            auto& gi = room.w.add<RealtimeGI>(e);
            gi.size = {4, 2, 4};
            gi.spacing = 1.0f;
            gi.probesPerFrame = 32;
            gi.resolution = 16;
            gi.hysteresis = 0.0f;  // a capture replaces the probe
            gi.maxDistance = 30.0f;
        }
        const Image img = own.draw(room.w, 90);
        if (grid) CHECK(own.r.gi_report().dump().find("\"ready\"") != std::string::npos);
        return level(img, kFloorX, kFloorY);
    };
    const double plain = lamp_lit(false), with = lamp_lit(true);
    MESSAGE("floor: gather " << plain << ", with a RealtimeGI " << with);
    CHECK(plain > 20.0);
    CHECK(std::fabs(with - plain) < 3.0);
}

TEST_CASE("global illumination gather: a rough metal reflects the room, a smooth one keeps the sky's reflection") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!gathers(g)) return;
    const auto metal = [&](bool gather, float roughness) {
        Own own(g);
        REQUIRE_MESSAGE(own.ok, own.error);
        GatherRoom room;
        if (!gather) room.w.settings().globalIllumination = GlobalIllumination::Probes;
        const Entity box = add_box(room.w, "box", {0.4f, 0.5f, -0.2f}, {1.0f, 1.0f, 1.0f}, 0.8f);
        room.w.get<MeshRenderer>(box)->metallic = 1.0f;
        room.w.get<MeshRenderer>(box)->roughness = roughness;
        return level(own.draw(room.w, 40), 54, 26);
    };
    const double rough = metal(true, 0.9f), roughSky = metal(false, 0.9f);
    const double smooth = metal(true, 0.15f), smoothSky = metal(false, 0.15f);
    MESSAGE("rough " << rough << " (sky " << roughSky << "), smooth " << smooth << " (sky " << smoothSky << ")");
    CHECK(rough < 0.5 * roughSky);  // a closed room has no sky in it
    CHECK(std::fabs(smooth - smoothSky) < 2.0);
    // What is taken away is what the lit shader added: the sky in the scene's colour space, and the image of an environment
    // map. A closed room's metal then looks the same under a bright sky and under a black one.
    const auto under = [&](float sky, bool map) {
        Own own(g);
        REQUIRE_MESSAGE(own.ok, own.error);
        GatherRoom room;
        room.w.settings().colorSpace = ColorSpace::Linear;
        const Entity bulb = make(room.w, "bulb", {0.0f, 2.4f, 0.0f});
        auto& light = room.w.add<Light>(bulb);
        light.type = LightType::Point;
        light.range = 12.0f;
        light.intensity = 0.6f;
        light.castShadows = true;
        room.w.settings().skyColor = room.w.settings().horizonColor = Color{sky, sky, sky, 1};
        if (map) {
            std::filesystem::create_directories(fs::project_root() / "scenes");
            auto image = ImageF::create(32, 16, 3);
            REQUIRE(image.ok());
            for (int y = 0; y < 16; ++y)
                for (int x = 0; x < 32; ++x)
                    for (int c = 0; c < 3; ++c) image->at(x, y)[c] = sky;
            const std::string file = "scenes/gather.env" + std::to_string(int(sky * 10)) + ".hdr";
            REQUIRE(save_hdr(*image, file).ok());
            room.w.settings().environmentMap = file;
        }
        const Entity box = add_box(room.w, "box", {0.4f, 0.5f, -0.2f}, {1.0f, 1.0f, 1.0f}, 0.8f);
        room.w.get<MeshRenderer>(box)->metallic = 1.0f;
        room.w.get<MeshRenderer>(box)->roughness = 0.9f;
        return level(own.draw(room.w, 40), 54, 26);
    };
    for (const bool map : {false, true}) {
        const double bright = under(0.8f, map), black = under(0.0f, map);
        MESSAGE((map ? "environment map" : "linear gradient")
                << ": " << bright << " under a bright sky, " << black << " under a black one");
        CHECK(black > 20.0);  // there is light to lose
        CHECK(std::fabs(bright - black) < 4.0);
    }
}

TEST_CASE("global illumination gather: a lamp that flickers does not leave the picture boiling") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!gathers(g)) return;
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    GatherRoom room;
    const Entity lamp = add_box(room.w, "lamp", {1.0f, 2.9f, -0.5f}, {0.6f, 0.1f, 0.6f}, 0.0f, 1.0f);
    float& strength = room.w.get<MeshRenderer>(lamp)->emissiveStrength;
    strength = 16.0f;
    own.settle(room.w);
    // Every other frame a fifth dimmer: two pictures two frames apart see the same lamp.
    Image before[2];
    double sum = 0.0;
    for (int i = 0; i < 70; ++i) {
        room.w.get<MeshRenderer>(lamp)->emissiveStrength = i % 2 ? 13.0f : 16.0f;
        const Image now = own.draw(room.w);
        if (i >= 62)
            for (const int band : {0, 75})
                for (int y = band; y < band + 15; ++y)
                    for (int x = 0; x < 160; ++x)
                        sum += std::fabs(now.pixel(x, y).g - before[i % 2].pixel(x, y).g) * 255.0;
        before[i % 2] = now;
    }
    const double moving = sum / (8.0 * 160.0 * 30.0);
    MESSAGE("mean change between frames of the same phase " << moving << " of 255");
    CHECK(moving < 0.8);  // 3.3 when every change cut the memory to a few frames
}

TEST_CASE("global illumination gather: a glowing mesh that no page has room for still lights by its bounce") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!gathers(g)) return;
    // Eight strong lamps outside a closed room, within reach of every page: they take the eight places of each page's list
    // and light nothing inside. The bulb in the room is then in no list, and what it sends comes by the bounce alone.
    const auto lit = [&](bool lamps) {
        Own own(g);
        REQUIRE_MESSAGE(own.ok, own.error);
        GatherRoom room(0.0f);
        const Entity bulb = add_box(room.w, "bulb", {1.0f, 2.8f, -0.5f}, {0.6f, 0.2f, 0.6f}, 0.0f, 1.0f);
        room.w.get<MeshRenderer>(bulb)->emissiveStrength = 8.0f;
        for (int i = 0; lamps && i < 8; ++i) {
            const Entity e = make(room.w, ("out" + std::to_string(i)).c_str(), {-3.0f + 0.8f * float(i), 4.5f, 0.0f});
            auto& l = room.w.add<Light>(e);
            l.type = LightType::Point;
            l.range = 20.0f;
            l.intensity = 30.0f;
            l.castShadows = true;
        }
        own.settle(room.w);
        return brightness(own.draw(room.w, 32));
    };
    const double alone = lit(false), crowded = lit(true);
    MESSAGE("mean brightness " << alone << " with the bulb alone, " << crowded << " with eight lamps outside");
    CHECK(alone > 8.0);
    CHECK(crowded > 0.6 * alone);
}

TEST_CASE("global illumination gather: more small glowing panels than a page lists are not lost") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!gathers(g)) return;
    if (!g.renderer.supports("raytracing")) {
        MESSAGE("SKIPPED: no ray tracing here, there is no reference to compare with");
        return;
    }
    // Sixteen panels under the ceiling of a closed room, where a page lists eight lights.
    const auto panels = [](GatherRoom& room) {
        room.w.settings().skyColor = room.w.settings().horizonColor = Color{0, 0, 0, 1};  // for the path tracer
        for (int i = 0; i < 16; ++i) {
            const Entity panel = add_box(room.w, ("panel" + std::to_string(i)).c_str(),
                                         {-2.4f + 1.6f * float(i % 4), 2.9f, -2.4f + 1.6f * float(i / 4)},
                                         {0.6f, 0.1f, 0.6f}, 0.0f, 1.0f);
            room.w.get<MeshRenderer>(panel)->emissiveStrength = 3.0f;
        }
    };
    double reference = 0.0;
    {
        Own own(g);
        REQUIRE_MESSAGE(own.ok, own.error);
        GatherRoom room(0.0f);
        room.w.settings().globalIllumination = GlobalIllumination::None;
        panels(room);
        render::PathTracerSettings s;
        s.enabled = true;
        s.maxBounces = 8;
        s.samplesPerFrame = 32;
        s.maxSamples = 256;
        own.r.set_path_tracer(s);
        for (int i = 0; i < 8; ++i) own.frame(room.w);
        if (!own.r.path_tracer_status().failure.empty()) {
            MESSAGE("SKIPPED: the path tracer cannot run here: " << own.r.path_tracer_status().failure);
            return;
        }
        reference = brightness(own.draw(room.w));
    }
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    GatherRoom room(0.0f);
    panels(room);
    own.settle(room.w);
    const double got = brightness(own.draw(room.w, 32));
    MESSAGE("mean brightness " << got << ", path traced " << reference);
    CHECK(reference > 20.0);
    CHECK(got == doctest::Approx(reference).epsilon(0.15));
}

TEST_CASE("global illumination gather: an open sky is the ambient light and a closed room is dark, at every quality") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!gathers(g)) return;
    for (const render::GatherQuality quality :
         {render::GatherQuality::Low, render::GatherQuality::Medium, render::GatherQuality::High}) {
        INFO("quality " << int(quality));
        render::QualityLimits limits;
        limits.gather = quality;
        {
            Own own(g);
            REQUIRE_MESSAGE(own.ok, own.error);
            own.r.set_quality(limits);
            GatherRoom open(0.4f, 0.8f, 0.0f, false);
            const double sky = level(own.draw(open.w, 40), 80, 60);
            MESSAGE("open floor " << sky << ", ambient " << 0.8 * 0.4 * 255.0);
            CHECK(sky == doctest::Approx(0.8 * 0.4 * 255.0).epsilon(0.08));
            CHECK(own.passes("soft-probes") == 1);
            CHECK(own.passes("soft-gather") == 0);
        }
        Own own(g);  // a renderer of its own: the lit points of the open room would fade out only slowly
        REQUIRE_MESSAGE(own.ok, own.error);
        own.r.set_quality(limits);
        GatherRoom closed;
        const int frames = own.settle(closed.w);
        const Image shut = own.draw(closed.w);
        const double dark = level(shut, kFloorX, kFloorY);
        MESSAGE("closed floor " << dark << ", settled in " << frames << " frames");
        CHECK(frames <= 600);
        CHECK_MESSAGE(dark < 8.0, rays_report(own, shut));  // 82 with the ambient light alone
        if (dark >= 8.0) MESSAGE("200 frames later: " << rays_report(own, own.draw(closed.w, 200)));
        CHECK(own.r.software_rays_stats().unsettled == 0);
    }
}

TEST_CASE("global illumination gather: a furnace, a lamp behind a thin wall, and two views") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!gathers(g)) return;
    {
        Own own(g);
        REQUIRE_MESSAGE(own.ok, own.error);
        GatherRoom furnace(0.1f, 0.5f, 0.2f);
        own.settle(furnace.w);
        const double measured = level(own.draw(furnace.w, 16), kFloorX, kFloorY);
        MESSAGE("furnace floor " << measured << ", expected " << 0.4 * 255.0);
        CHECK(measured == doctest::Approx(0.4 * 255.0).epsilon(0.14));
    }
    Own own(g);  // another world with the same scene key: a renderer of its own, so nothing of the furnace stays
    REQUIRE_MESSAGE(own.ok, own.error);
    GatherRoom room;
    const Entity wall = add_box(room.w, "divider", {0, 1.5f, 0}, {0.05f, 3, 6}, 0.8f);
    const Entity lamp = add_box(room.w, "lamp", {-1.5f, 2.9f, 0}, {2, 0.1f, 4}, 0.0f, 1.0f);
    room.w.get<MeshRenderer>(lamp)->emissiveStrength = 4.0f;
    const double shut = level(own.draw(room.w, 60), kFloorX, kFloorY);
    room.w.get<Transform>(lamp)->position.x = 1.5f;  // into the camera's half
    const double near_lamp = level(own.draw(room.w, 60), kFloorX, kFloorY);
    room.w.get<Transform>(lamp)->position.x = -1.5f;
    const double gone = level(own.draw(room.w, 180), kFloorX, kFloorY);
    room.w.destroy(wall);
    const double open = level(own.draw(room.w, 90), kFloorX, kFloorY);
    MESSAGE("divider " << shut << ", lamp on this side " << near_lamp << ", gone again " << gone << ", wall removed "
                       << open);
    CHECK(shut < 14.0);
    CHECK(near_lamp > shut + 40.0);
    CHECK(gone < 14.0);
    CHECK(open > shut + 30.0);

    // Two views side by side, each with its own probes.
    room.w.get<Camera>(room.cam)->viewport = Rect{0, 0, 0.5f, 1};
    const Entity second = make(room.w, "second", {-1.5f, 2.0f, 2.8f});
    room.w.get<Transform>(second)->rotation = {-40, 0, 0};
    auto& camera = room.w.add<Camera>(second);
    camera = *room.w.get<Camera>(room.cam);
    camera.viewport = Rect{0.5f, 0, 0.5f, 1};
    camera.depth = 1;
    const Image two = own.draw(room.w, 30);
    CHECK(own.passes("soft-probes") == 2);
    CHECK(level(two, 40, kFloorY) > 20.0);
    CHECK(level(two, 120, kFloorY) > 20.0);

    // The setting gone: after the frames that release the rays nothing is held.
    room.w.settings().globalIllumination = GlobalIllumination::None;
    own.draw(room.w, 70);
    CHECK_FALSE(own.r.software_rays_stats().on);
    CHECK(own.r.software_rays_stats().gpuBytes == 0);
}

TEST_CASE("global illumination: none keeps the other fields, probes and screen switch the per-pixel technique") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    Room room;  // softwareRays On
    PostProcess& post = room.w.add<PostProcess>(room.cam);
    post.ssgiEnabled = true;
    own.draw(room.w, 4);
    CHECK(own.passes("soft-gather") == 1);
    CHECK(own.passes("soft-probes") == 0);

    room.w.settings().globalIllumination = GlobalIllumination::Probes;
    own.draw(room.w, 4);
    CHECK(own.passes("soft-") == 0);
    CHECK(own.passes("ssgi") == 0);

    room.w.settings().globalIllumination = GlobalIllumination::Screen;
    own.draw(room.w, 4);
    CHECK(own.passes("soft-") == 0);
    if (g.renderer.supports("ssgi")) CHECK(own.passes("ssgi-trace") == 1);
    {  // the setting alone is enough: a camera needs no PostProcess
        room.w.remove<PostProcess>(room.cam);
        own.draw(room.w, 4);
        if (g.renderer.supports("ssgi")) CHECK(own.passes("ssgi-trace") == 1);
        room.w.add<PostProcess>(room.cam);  // with its switch off: the setting still says "screen"
        own.draw(room.w, 4);
        if (g.renderer.supports("ssgi")) CHECK(own.passes("ssgi-trace") == 1);
    }

    room.w.settings().globalIllumination = GlobalIllumination::Gather;
    render::QualityLimits limits;
    limits.gather = render::GatherQuality::Off;  // what the preset "low" says
    own.r.set_quality(limits);
    own.draw(room.w, 4);
    CHECK(own.passes("soft-") == 0);
    if (g.renderer.supports("ssgi")) CHECK(own.passes("ssgi-trace") == 1);  // gather falls back to the screen
    limits.ssgi = false;
    own.r.set_quality(limits);
    own.draw(room.w, 4);
    CHECK(own.passes("ssgi") == 0);  // and then to the probes
}

TEST_CASE("global illumination gather: the probes of a still view carry their light from frame to frame") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!gathers(g)) return;
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    GatherRoom room;
    const Entity lamp = add_box(room.w, "lamp", {1.0f, 2.9f, -0.5f}, {0.6f, 0.1f, 0.6f}, 0.0f, 1.0f);
    room.w.get<MeshRenderer>(lamp)->emissiveStrength = 16.0f;
    own.settle(room.w);
    // A few rays a frame and a small lamp: without the light of the frames before, the picture boils. The top and bottom
    // rows are measured: a probe looked for in the wrong tile there (the image upside down, as GL stores it) finds none.
    Image before = own.draw(room.w, 60);
    double sum = 0.0;
    for (int i = 0; i < 8; ++i) {
        const Image now = own.draw(room.w);
        for (const int band : {0, 75})
            for (int y = band; y < band + 15; ++y)
                for (int x = 0; x < 160; ++x) sum += std::fabs(now.pixel(x, y).g - before.pixel(x, y).g) * 255.0;
        before = now;
    }
    const double moving = sum / (8.0 * 160.0 * 30.0);
    MESSAGE("mean change from frame to frame " << moving << " of 255");
    CHECK(moving < 0.2);
}

TEST_CASE("global illumination gather: a lamp put out leaves no old light once nothing is left to draw") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!gathers(g)) return;
    const auto lamp_room = [](GatherRoom& room) {
        const Entity lamp = add_box(room.w, "lamp", {1.0f, 2.9f, -0.5f}, {0.6f, 0.1f, 0.6f}, 0.0f, 1.0f);
        room.w.get<MeshRenderer>(lamp)->emissiveStrength = 16.0f;
        return lamp;
    };
    // The editor's case: it draws while `unsettled` says so and then keeps that picture, whatever is in it.
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    GatherRoom room;
    const Entity lamp = lamp_room(room);
    own.settle(room.w);
    const double on = level(own.draw(room.w), kFloorX, kFloorY);
    room.w.get<MeshRenderer>(lamp)->emissiveStrength = 0.0f;
    const int frames = own.settle(room.w);
    const Image after = own.draw(room.w);
    Own other(g);
    REQUIRE_MESSAGE(other.ok, other.error);
    GatherRoom dark;
    dark.w.get<MeshRenderer>(lamp_room(dark))->emissiveStrength = 0.0f;
    other.settle(dark.w);
    const Image fresh = other.draw(dark.w);
    MESSAGE("floor with the lamp " << on << ", after " << frames << " frames " << level(after, kFloorX, kFloorY)
                                   << ", a fresh picture " << level(fresh, kFloorX, kFloorY));
    CHECK(frames <= 600);
    CHECK(on > level(fresh, kFloorX, kFloorY) + 25.0);  // the lamp lit the floor
    for (const auto& [x, y] : {std::pair{kFloorX, kFloorY}, {20, 45}, {140, 45}, {80, 20}}) {
        MESSAGE("at " << x << "," << y << ": " << level(after, x, y) << " after, " << level(fresh, x, y) << " fresh");
        CHECK_MESSAGE(std::fabs(level(after, x, y) - level(fresh, x, y)) < 2.0, "after: ", rays_report(own, after),
                      "\nfresh: ", rays_report(other, fresh));
    }
}

namespace {

// The four rooms the gather is measured in against the path tracer.
void reference_room(World& w, GatherRoom& r, int which) {
    const auto lamp_at = [&w](Vec3 at, float intensity) {
        const Entity e = make(w, "bulb", at);
        auto& l = w.add<Light>(e);
        l.type = LightType::Point;
        l.range = 12.0f;
        l.intensity = intensity;
        l.castShadows = true;
    };
    switch (which) {
        case 0:  // a Cornell room: a lamp under the ceiling, a red wall, a box
            lamp_at({0.0f, 2.4f, 0.0f}, 0.25f);
            w.get<MeshRenderer>(w.find("left"))->color = Color{0.8f, 0.15f, 0.1f, 1.0f};
            add_box(w, "box", {0.6f, 0.45f, -1.0f}, {0.9f, 0.9f, 0.9f}, 0.8f);
            break;
        case 1: {  // a corridor lit through one small door (the sky outside)
            auto* left = w.get<Transform>(w.find("left"));
            left->position.z = -2.0f;
            left->scale.z = 2.6f;  // a door of 1.4 m from here
            add_box(w, "left2", {-3.15f, 1.5f, 2.0f}, {0.3f, 3, 2.6f}, 0.8f);
            break;
        }
        case 2: {  // outdoors, a sun and two boxes
            const Entity sun = make(w, "sun", {0, 5, 0});
            w.get<Transform>(sun)->rotation = {-50, 35, 0};
            auto& l = w.add<Light>(sun);
            l.type = LightType::Directional;
            l.intensity = 0.8f;
            l.castShadows = true;
            add_box(w, "box", {0.6f, 0.45f, -1.0f}, {0.9f, 0.9f, 0.9f}, 0.8f);
            add_box(w, "wall", {-1.2f, 0.9f, -0.6f}, {0.3f, 1.8f, 2.4f}, 0.8f);
            break;
        }
        default: {  // lit by a small glowing mesh alone
            const Entity lamp = add_box(w, "lamp", {1.0f, 2.9f, -0.5f}, {0.6f, 0.1f, 0.6f}, 0.0f, 1.0f);
            w.get<MeshRenderer>(lamp)->emissiveStrength = 16.0f;
            add_box(w, "box", {0.6f, 0.45f, -1.0f}, {0.9f, 0.9f, 0.9f}, 0.8f);
            break;
        }
    }
    (void)r;
}

}  // namespace

TEST_CASE("global illumination gather: four rooms against the path tracer") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!gathers(g)) return;
    if (!g.renderer.supports("raytracing")) {
        MESSAGE("SKIPPED: no ray tracing here, there is no reference to compare with");
        return;
    }
    const char* names[] = {"Cornell", "corridor", "outdoor", "emissive only"};
    // The mean difference from the reference, out of 255, that each room may have: about half as much again as measured on
    // the machine that set it (13.2, 3.6, 2.8, 10.8). Without the glowing mesh as a light of the grid the last is 36.
    const double bounds[] = {17.0, 5.0, 6.0, 15.0};
    for (int which = 0; which < 4; ++which) {
        const bool closed = which != 2;
        const float ambient = which == 1 ? 0.8f : which == 2 ? 0.3f : 0.0f;
        const auto build = [&](GatherRoom& room, GlobalIllumination gi) {
            reference_room(room.w, room, which);
            // The path tracer adds the sky's gradient to the ambient light: a black one leaves the ambient light alone.
            room.w.settings().skyColor = room.w.settings().horizonColor = Color{0, 0, 0, 1};
            room.w.settings().globalIllumination = gi;
        };
        Image reference;
        {
            Own own(g);
            REQUIRE_MESSAGE(own.ok, own.error);
            GatherRoom room(ambient, 0.8f, 0.0f, closed);
            build(room, GlobalIllumination::None);
            render::PathTracerSettings s;
            s.enabled = true;
            s.maxBounces = 8;
            s.samplesPerFrame = 32;
            s.maxSamples = 256;  // the mean over the picture is what counts: more samples move it in the second decimal
            own.r.set_path_tracer(s);
            for (int i = 0; i < 8; ++i) own.frame(room.w);
            if (!own.r.path_tracer_status().failure.empty()) {
                MESSAGE("SKIPPED: the path tracer cannot run here: " << own.r.path_tracer_status().failure);
                return;
            }
            reference = own.draw(room.w);
        }
        Image flat;
        {
            Own own(g);
            REQUIRE_MESSAGE(own.ok, own.error);
            GatherRoom room(ambient, 0.8f, 0.0f, closed);
            build(room, GlobalIllumination::None);
            flat = own.draw(room.w, 4);
        }
        MESSAGE(std::string(names[which]) << ": reference brightness " << brightness(reference) << ", without GI error "
                                          << mean_error(flat, reference));
        for (const render::GatherQuality quality :
             {render::GatherQuality::Low, render::GatherQuality::Medium, render::GatherQuality::High}) {
            // Every quality in the hardest room (the last), "medium" in the rest: a software device draws each slowly.
            if (which != 3 && quality != render::GatherQuality::Medium) continue;
            Own own(g);
            REQUIRE_MESSAGE(own.ok, own.error);
            render::QualityLimits limits;
            limits.gather = quality;
            own.r.set_quality(limits);
            GatherRoom room(ambient, 0.8f, 0.0f, closed);
            build(room, GlobalIllumination::Gather);
            own.settle(room.w);
            const Image got = own.draw(room.w, 32);
            MESSAGE(std::string(names[which]) << " quality " << int(quality) << ": brightness " << brightness(got)
                                              << ", error " << mean_error(got, reference));
            CHECK(mean_error(got, reference) < bounds[which]);
        }
    }
}

TEST_CASE("global illumination gather: a moving lamp leaves no trail, and a camera cut shows no old picture") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!gathers(g)) return;
    // A small glowing box crosses a closed room; the camera then jumps. Each picture is held against a renderer that
    // only ever saw the final state.
    const auto compare = [](const Image& a, const Image& b) {
        double worst = 0.0;
        for (int y = 8; y < 90; y += 12)
            for (int x = 8; x < 160; x += 12) worst = std::max(worst, std::fabs(level(a, x, y) - level(b, x, y)));
        return worst;
    };
    const Vec3 to{1.6f, 0.4f, 0.0f};
    const auto lamp_room = [](GatherRoom& room, Vec3 at) {
        return add_box(room.w, "lamp", at, {0.5f, 0.5f, 0.5f}, 0.0f, 6.0f);
    };
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    GatherRoom room(0.0f);
    const Entity lamp = lamp_room(room, {-1.6f, 0.4f, 0.0f});
    own.settle(room.w);
    own.draw(room.w, 32);
    for (int i = 1; i <= 16; ++i) {
        room.w.get<Transform>(lamp)->position = lerp(Vec3{-1.6f, 0.4f, 0.0f}, to, float(i) / 16.0f);
        own.frame(room.w);
    }
    // The lit points of the traced world settle again in their own time (48 a frame), then the picture does.
    const int frames = own.settle(room.w);
    const Image later = own.draw(room.w, 32);
    const auto fresh = [&](bool cut) {
        Own other(g);
        REQUIRE_MESSAGE(other.ok, other.error);
        GatherRoom still(0.0f);
        lamp_room(still, to);
        if (cut) {
            still.w.get<Transform>(still.cam)->position = {-1.5f, 2.0f, 2.8f};
        }
        other.settle(still.w);
        return other.draw(still.w, 32);
    };
    const double trail = compare(later, fresh(false));
    room.w.get<Transform>(room.cam)->position = {-1.5f, 2.0f, 2.8f};
    const Image jumped = own.draw(room.w, 8), reference = fresh(true);
    const double cut = compare(jumped, reference);
    own.settle(room.w);
    const Image rested = own.draw(room.w, 32);
    const double later_cut = compare(rested, reference);
    MESSAGE("worst difference " << trail << " once settled after the lamp moved (" << frames << " frames), " << cut
                                << " 8 frames after a cut, " << later_cut << " once settled, mean "
                                << mean_error(jumped, reference));
    CHECK(frames <= 600);
    CHECK_MESSAGE(trail < 12.0, rays_report(own, later));
    CHECK(mean_error(jumped, reference) <
          8.0);  // the light the new view brings into the clipmap is still being worked out
    CHECK_MESSAGE(later_cut < 16.0, rays_report(own, rested), "\n", picture_difference(rested, reference, 12));
}

TEST_CASE("global illumination: probes and screen are obeyed where no ray is traced for every pixel") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g) || !g.renderer.supports("ssgi")) return;
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    render::RayTracingSettings rays;
    rays.enabled = true;
    rays.gi = render::RtGi::PerPixel;
    own.r.set_ray_tracing(rays);
    Room room;
    PostProcess& post = room.w.add<PostProcess>(room.cam);
    post.ssgiEnabled = true;
    const auto draw = [&] {
        for (int i = 0; i < 4; ++i) {
            own.r.begin_frame();
            // As on a machine with no ray tracing: the frame has no traced scene, whatever the settings ask.
            if (render::RtScene* traced = RendererTestAccess::rt_scene(own.r)) traced->release();
            own.r.render_world(room.w, 1.0f / 60.0f);
            own.r.end_frame();
            g.gpu.end_frame();
        }
    };
    room.w.settings().globalIllumination = GlobalIllumination::Probes;
    draw();
    CHECK(own.passes("ssgi") == 0);
    room.w.remove<PostProcess>(room.cam);
    room.w.settings().globalIllumination = GlobalIllumination::Screen;
    draw();
    CHECK(own.passes("ssgi-trace") == 1);
}

TEST_CASE("global illumination gather: a headset's two eyes take the screen technique") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!gathers(g) || !g.renderer.supports("ssgi")) return;
    GatherRoom room;
    render::StereoView v;
    v.head = room.cam;
    v.width = 160;
    v.height = 90;
    v.passes = render::StereoPasses::Two;
    for (int i = 0; i < 2; ++i) {
        render::StereoEye& e = v.eyes[std::size_t(i)];
        e.left = radians(-45.0f);
        e.right = radians(45.0f);
        e.up = radians(30.0f);
        e.down = radians(-30.0f);
        e.offset = {i == 0 ? -0.03f : 0.03f, 0, 0};
    }
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    own.r.set_stereo(&v);
    for (int i = 0; i < 4; ++i) own.frame(room.w);
    CHECK(RendererTestAccess::ssgi(own.r)->histories() == 2);
    CHECK(own.passes("soft-") == 0);
    own.r.set_stereo(nullptr);
    own.draw(room.w, 4);
    CHECK(own.passes("soft-probes") == 1);
    CHECK(own.passes("ssgi") == 0);
}

TEST_CASE("global illumination gather: a change of the ambient light restarts a still view's settling") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!gathers(g)) return;
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    // A floor too small for a distance field: no lit page of the world would ask for another frame.
    World w;
    w.settings().ambientLight = Color{0.4f, 0.4f, 0.4f, 1};
    w.settings().globalIllumination = GlobalIllumination::Gather;
    const Entity cam = make(w, "cam", {0, 0.4f, 0.3f});
    w.get<Transform>(cam)->rotation = {-55, 0, 0};
    auto& camera = w.add<Camera>(cam);
    camera.projection = Projection::Perspective;
    add_box(w, "floor", {0, -0.05f, 0}, {0.45f, 0.1f, 0.45f}, 0.8f);
    CHECK(own.settle(w) <= 600);
    CHECK(own.r.software_rays_stats().pages == 0);
    CHECK(own.r.software_rays_stats().unsettled == 0);
    w.settings().ambientLight = Color{0.1f, 0.1f, 0.1f, 1};
    own.draw(w, 3);
    CHECK(own.r.software_rays_stats().unsettled > 0);
    CHECK(own.settle(w) <= 600);
}

TEST_CASE("global illumination gather: probes the GPU refuses leave the screen technique until the image is remade") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!gathers(g) || !g.renderer.supports("ssgi")) return;
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    GatherRoom room;
    RendererTestAccess::soft_rays(own.r)->set_refuse_probes(true);
    own.draw(room.w, 80);  // past the frames after which unused software rays are released
    CHECK(own.passes("soft-probes") == 0);
    CHECK(own.passes("ssgi-trace") == 1);
    RendererTestAccess::soft_rays(own.r)->set_refuse_probes(false);
    own.r.set_render_scale(0.5f, 0.5f);  // the image is made anew: the refusal is forgotten
    own.r.set_render_scale(1.0f, 1.0f);
    own.draw(room.w, 4);
    CHECK(own.passes("soft-probes") == 1);
}

TEST_CASE("global illumination gather: each pixel takes the light of where it is on the screen") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!gathers(g)) return;
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    // A glowing strip on the floor at the near side of an open, dim scene: the floor is lit low in the picture, not high in it.
    GatherRoom room(0.1f, 0.8f, 0.0f, false);
    const Entity strip = add_box(room.w, "strip", {1.5f, 0.1f, 1.6f}, {2.0f, 0.2f, 0.2f}, 0.0f, 1.0f);
    room.w.get<MeshRenderer>(strip)->emissiveStrength = 16.0f;
    const int took = own.settle(room.w);
    const Image lit = own.draw(room.w);
    const double low = level(lit, 128, 70),
                 high = level(lit, 128, 20);  // beside the strip, and as far above the middle
    MESSAGE("floor low in the picture " << low << ", high " << high);
    CHECK_MESSAGE(low > high + 15.0, "settled in ", took, " frames: ", rays_report(own, lit));
    if (!(low > high + 15.0)) {  // later, or never? and is it the strip's own light that is missing?
        MESSAGE("200 frames later: " << rays_report(own, own.draw(room.w, 200)));
        room.w.get<MeshRenderer>(strip)->emissiveStrength = 0.0f;
        own.settle(room.w);
        MESSAGE("the strip put out: " << rays_report(own, own.draw(room.w)));
    }
}
