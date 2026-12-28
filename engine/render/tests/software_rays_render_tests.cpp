// M126.3: the software rays (src/soft_rays.cpp, shaders/softrays.glsl, SceneSettings.softwareRays).
//
// The scene is a closed box 6 x 3 x 6 m (walls 30 cm thick, outside it) seen from inside, with a camera that looks down at the floor.
// Everything in gamma colour space, so a pixel is albedo * light + emissive as written.
#include "test_util.h"

#include <cmath>
#include <string>
#include <vector>

#include "frame_graph.h"
#include "renderer_test_access.h"

using namespace fa;
using namespace fa::test;

namespace {

// A renderer of its own on the test GPU, at 320x180 design pixels: every case starts without any history.
struct Own {
    Gfx& g;
    Renderer r;
    bool ok = false;
    std::string error;
    explicit Own(Gfx& gx) : g(gx) {
        RendererDesc d;
        d.designWidth = 320;
        d.designHeight = 180;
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

// The mean brightness of a 40 x 20 window, in 8-bit levels.
double level(const Image& img, int cx, int cy) {
    double sum = 0.0;
    for (int y = cy - 10; y < cy + 10; ++y)
        for (int x = cx - 20; x < cx + 20; ++x) {
            const Color c = img.pixel(x, y);
            sum += (c.r + c.g + c.b) / 3.0 * 255.0;
        }
    return sum / 800.0;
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
constexpr int kFloorX = 190, kFloorY = 120;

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
    const Image on = own.draw(room.w, 60);
    const double measured = level(on, 160, 120);
    MESSAGE("open floor " << measured << ", ambient " << 0.8 * 0.4 * 255.0);
    CHECK(measured == doctest::Approx(0.8 * 0.4 * 255.0).epsilon(0.08));
}

TEST_CASE("software rays: a closed room is dark, and a still one settles to nothing done") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    Room room;
    const Image on = own.draw(room.w, 200);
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
    const Image on = own.draw(room.w, 200);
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
    const double shut = level(own.draw(room.w, 90), kFloorX, kFloorY);
    CHECK(shut < 14.0);

    room.w.get<Transform>(lamp)->position.x = 1.5f;  // into the camera's half
    const double near_lamp = level(own.draw(room.w, 90), kFloorX, kFloorY);
    CHECK(near_lamp > shut + 40.0);
    room.w.get<Transform>(lamp)->position.x = -1.5f;
    const double gone = level(own.draw(room.w, 180), kFloorX, kFloorY);
    CHECK(gone < 14.0);  // and nothing of it stays behind

    room.w.destroy(wall);
    const double soon = level(own.draw(room.w, 30), kFloorX, kFloorY);
    const double open = level(own.draw(room.w, 60), kFloorX, kFloorY);
    MESSAGE("divider " << shut << ", lamp on this side " << near_lamp << ", and gone again " << gone
                       << ", wall removed: 30 frames " << soon << ", 90 frames " << open);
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
            const double on = level(own.draw(room.w, 150), kFloorX, kFloorY);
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
    const Image two = own.draw(room.w, 90);
    CHECK(level(two, 80, kFloorY) < 14.0);
    CHECK(level(two, 240, kFloorY) < 14.0);

    // The debug views build the world even with the setting off.
    room.w.settings().softwareRays = SoftwareRays::Off;
    std::vector<Image> views;
    for (DebugView view : {DebugView::SoftwareFields, DebugView::SoftwareClipmap, DebugView::SoftwareCache}) {
        own.r.set_debug_view(view);
        views.push_back(own.draw(room.w, view == DebugView::SoftwareCache ? 60 : 4));
    }
    CHECK(level(views[0], 80, kFloorY) > 40.0);  // normals as colours
    CHECK(level(views[1], 80, kFloorY) > 40.0);  // the level's tint
    CHECK(level(views[2], 80, kFloorY) < 14.0);  // no lamp: the lit points are dark
    const Color fields = views[0].pixel(80, kFloorY), clipmap = views[1].pixel(80, kFloorY);
    CHECK(std::abs(fields.r - clipmap.r) + std::abs(fields.g - clipmap.g) + std::abs(fields.b - clipmap.b) > 0.1f);
}

TEST_CASE("software rays: meshes that come and go leave the world as it was") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    Room room;
    own.draw(room.w, 40);
    const render::SoftwareRaysStats before = own.r.software_rays_stats();
    std::vector<Entity> extra;
    for (int i = 0; i < 24; ++i)
        extra.push_back(add_box(room.w, ("extra" + std::to_string(i)).c_str(),
                                {-2.0f + 0.5f * float(i % 8), 1.0f, -2.0f + float(i / 8)}, {0.6f, 0.6f, 0.6f}, 0.5f));
    own.draw(room.w, 40);
    CHECK(own.r.software_rays_stats().instances == before.instances + 24);
    CHECK(own.r.software_rays_stats().pages >= before.pages);
    for (Entity e : extra) room.w.destroy(e);
    own.draw(room.w, 40);
    const render::SoftwareRaysStats after = own.r.software_rays_stats();
    CHECK(after.instances == before.instances);
    CHECK(after.pages == before.pages);
    CHECK(after.pending == 0);
    // 40 frames after the setting goes off and no one asks, the buffers are kept; after 60 they are released.
    room.w.settings().softwareRays = SoftwareRays::Off;
    own.draw(room.w, 70);
    CHECK_FALSE(own.r.software_rays_stats().on);
}
