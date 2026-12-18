// M75-P1c on a GPU: the impostor a MeshRenderer is drawn as beyond impostorDistance (docs/BIG_WORLDS_LOD.md, "Impostors"): the pick by
// distance and by screen size, the dithered cross-fade with the last level, the atlas files that are missing or wrong (one warning, the
// last level keeps drawing) and the pixels the card draws against the CPU side of the atlas (fa/scene/impostor.h). The atlas maths and the
// bake are tested in engine/scene/tests/impostor_tests.cpp and tools/common/tests/model_impostor_test.cpp.
#include "test_util.h"

#include <algorithm>
#include <cmath>
#include <mutex>
#include <string>
#include <vector>

#include "fa/core/log.h"
#include "fa/scene/foliage.h"
#include "fa/scene/impostor.h"
#include "renderer_impostor.h"
#include "renderer_test_access.h"

using namespace fa;
using namespace fa::test;

namespace {

// The warnings and errors logged while the object lives.
struct ProblemLog {
    struct Lines {
        std::mutex mu;
        std::vector<std::string> lines;
    };
    std::shared_ptr<Lines> shared = std::make_shared<Lines>();
    int id;
    ProblemLog()
        : id(add_log_sink([l = shared](const LogEntry& e) {
              if (e.level < LogLevel::Warn) return;
              std::lock_guard<std::mutex> lk(l->mu);
              l->lines.push_back(e.message);
          })) {}
    ~ProblemLog() { remove_log_sink(id); }
    ProblemLog(const ProblemLog&) = delete;
    ProblemLog& operator=(const ProblemLog&) = delete;
    int count(const std::string& needle) const {
        std::lock_guard<std::mutex> lk(shared->mu);
        return int(std::count_if(shared->lines.begin(), shared->lines.end(),
                                 [&](const std::string& x) { return x.find(needle) != std::string::npos; }));
    }
};

Entity add_camera(World& w, Vec3 pos, Vec3 rotation = {0, 0, 0}) {
    Entity cam = make(w, "cam", pos);
    w.get<Transform>(cam)->rotation = rotation;
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 60;
    c.clearColor = Color::hex(0x202830);
    return cam;
}

// The colour the test atlas gives the frame (i, j): all different, none dark, so the pixel says which frame the card drew.
Color frame_colour(int i, int j) {
    return Color{(30.0f + 90.0f * float(i)) / 255.0f, (30.0f + 90.0f * float(j)) / 255.0f, 200.0f / 255.0f, 1.0f};
}

// Writes assets/imp/<name>.impostor.json and its two pictures: 3 x 3 frames of 16 pixels, each one colour inside a disc of half the frame
// (transparent around it), radius 1 around the origin. Returns the project path of the json.
// `cutBudget` > 0 adds the polygons of the frames (impostor_frame_polygon) to the json, as model.bake_impostor does; the colours repeat every 3
// frames so a bigger atlas still has 8-bit colours.
std::string write_atlas(const std::string& name, ImpostorMode mode = ImpostorMode::Octahedral, int views = 3,
                        int frame = 16, int cutBudget = 0) {
    Gfx& g = gfx();
    std::filesystem::create_directories(g.projectDir / "assets" / "imp");
    ImpostorAtlas a;
    a.mode = mode;
    a.views = views;
    a.frameSize = frame;
    a.albedo = "assets/imp/" + name + ".impostor.png";
    a.normal = "assets/imp/" + name + ".impostor.normal.png";
    a.center = {0, 0, 0};
    a.radius = 1.0f;
    const int side = views * frame;
    Image albedo, normal;
    albedo.width = albedo.height = normal.width = normal.height = side;
    albedo.rgba.assign(std::size_t(side) * std::size_t(side) * 4, 0);
    normal.rgba.assign(std::size_t(side) * std::size_t(side) * 4, 0);
    for (int y = 0; y < side; ++y)
        for (int x = 0; x < side; ++x) {
            const std::size_t at = (std::size_t(y) * std::size_t(side) + std::size_t(x)) * 4;
            const float fx = float(x % frame) + 0.5f - float(frame) * 0.5f,
                        fy = float(y % frame) + 0.5f - float(frame) * 0.5f;
            const Color c = frame_colour((x / frame) % 3, (y / frame) % 3);
            const bool inside = std::sqrt(fx * fx + fy * fy) < float(frame) * 0.25f;
            albedo.rgba[at] = std::uint8_t(std::lround(c.r * 255.0f));
            albedo.rgba[at + 1] = std::uint8_t(std::lround(c.g * 255.0f));
            albedo.rgba[at + 2] = std::uint8_t(std::lround(c.b * 255.0f));
            albedo.rgba[at + 3] = inside ? 255 : 0;
            normal.rgba[at] = 128;
            normal.rgba[at + 1] = 255;
            normal.rgba[at + 2] = 128;
            normal.rgba[at + 3] = 255;
        }
    if (cutBudget > 0) {
        a.cutBudget = cutBudget;
        for (int j = 0; j < views; ++j)
            for (int i = 0; i < views; ++i)
                a.cut.push_back(impostor_frame_polygon(albedo.rgba.data(), side, frame, i, j, cutBudget));
    }
    for (auto [img, path] : {std::pair<const Image*, std::string>{&albedo, a.albedo}, {&normal, a.normal}}) {
        const auto png = encode_png(*img);
        REQUIRE(
            fs::write_bytes(fs::path_to_utf8(g.projectDir / fs::path_from_utf8(path)), png.data(), png.size()).ok());
    }
    const std::string file = "assets/imp/" + name + ".impostor.json";
    const std::string text = impostor_to_json(a).dump(2);
    REQUIRE(fs::write_bytes(fs::path_to_utf8(g.projectDir / fs::path_from_utf8(file)), text.data(), text.size()).ok());
    return file;
}

void write_text(const std::string& file, const std::string& text) {
    std::filesystem::create_directories((gfx().projectDir / fs::path_from_utf8(file)).parent_path());
    REQUIRE(
        fs::write_bytes(fs::path_to_utf8(gfx().projectDir / fs::path_from_utf8(file)), text.data(), text.size()).ok());
}

// A unit cube that becomes the atlas's card from `distance` metres on (the unit of lodMode).
Entity add_tree(World& w, Vec3 pos, const std::string& atlas, float distance = 40.0f) {
    Entity e = make(w, "tree", pos);
    auto& m = w.add<MeshRenderer>(e);
    m.mesh = "cube";
    m.unlit = true;
    m.impostor = atlas;
    m.impostorDistance = distance;
    return e;
}

}  // namespace

TEST_CASE("impostor render: the feature row says true where the card is drawn, and a scene with none counts 0") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    CHECK(g.renderer.supports("impostors"));
    World w;
    add_camera(w, {0, 0, 10});
    Entity e = make(w, "m", {0, 0, 0});
    w.add<MeshRenderer>(e).mesh = "cube";
    g.render(w);
    CHECK(g.renderer.stats().impostors == 0);
    CHECK(g.renderer.stats().meshes == 1);
    g.renderer.clear_asset_cache();
}

TEST_CASE("impostor render: a MeshRenderer draws its card from impostorDistance on, and the cards are not meshes") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string atlas = write_atlas("pick");
    World w;
    add_camera(w, {0, 0, 10});
    Entity e = add_tree(w, {0, 0, 0}, atlas);  // 10 m: the cube
    g.render(w);
    CHECK(g.renderer.stats().impostors == 0);
    CHECK(g.renderer.stats().meshes == 1);
    w.get<Transform>(e)->position = {0, 0, -29.9f};  // 39.9 m: still the cube
    g.render(w);
    CHECK(g.renderer.stats().impostors == 0);
    CHECK(g.renderer.stats().meshes == 1);
    w.get<Transform>(e)->position = {0, 0, -30};  // 40 m: the threshold itself belongs to the card
    g.render(w);
    CHECK(g.renderer.stats().impostors == 1);
    CHECK(g.renderer.stats().meshes == 0);
    CHECK(g.renderer.stats().lodCrossFades == 0);  // crossFade 0: a hard switch
    // Three trees, two atlases: three cards.
    const std::string other = write_atlas("pick2", ImpostorMode::HemiOctahedral);
    add_tree(w, {3, 0, -30}, atlas);
    add_tree(w, {-3, 0, -30}, other);
    g.render(w);
    CHECK(g.renderer.stats().impostors == 3);
    CHECK(g.renderer.stats().meshes == 0);
    g.renderer.clear_asset_cache();
}

TEST_CASE("impostor render: lodMode screenSize picks the card by the size on the screen") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string atlas = write_atlas("screen");
    World w;
    add_camera(w, {0, 0, 10});
    Entity e = add_tree(w, {0, 0, 0}, atlas, 0.1f);
    w.get<MeshRenderer>(e)->lodMode = LodMode::ScreenSize;
    g.render(w);  // the cube's box is 1.73 m across, in a view 11.5 m tall at 10 m: 0.15 of the screen
    CHECK(g.renderer.stats().impostors == 0);
    CHECK(g.renderer.stats().meshes == 1);
    w.get<Transform>(e)->position = {0, 0, -30};  // 40 m: 0.04
    g.render(w);
    CHECK(g.renderer.stats().impostors == 1);
    CHECK(g.renderer.stats().meshes == 0);
    w.get<Transform>(e)->scale = {4, 4, 4};  // as big as 4 times closer: 0.15 again, the cube
    g.render(w);
    CHECK(g.renderer.stats().impostors == 0);
    CHECK(g.renderer.stats().meshes == 1);
    g.renderer.clear_asset_cache();
}

TEST_CASE("impostor render: the cross-fade with the last level draws both for crossFade seconds, then only the card") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string atlas = write_atlas("fade");
    World w;
    add_camera(w, {0, 0, 10});
    Entity e = add_tree(w, {0, 0, 0}, atlas);
    w.get<MeshRenderer>(e)->lodCrossFade = 0.5f;
    const float dt = 0.125f;  // a power of two: the fade's steps add up exactly
    g.render(w, dt);
    g.render(w, dt);
    w.get<Transform>(e)->position = {0, 0, -30};
    int fading = 0;
    for (int i = 0; i < 10; ++i) {
        g.render(w, dt);
        const RenderStats& st = g.renderer.stats();
        if (st.lodCrossFades == 0) break;
        ++fading;
        CHECK(st.lodCrossFades == 2);  // each level of the entity counts
        CHECK(st.meshes == 1);         // the cube
        CHECK(st.impostors == 1);      // and the card
    }
    CHECK(fading == 3);  // t = 0.25, 0.5, 0.75; the fourth frame reaches 1
    CHECK(g.renderer.stats().meshes == 0);
    CHECK(g.renderer.stats().impostors == 1);
    g.render(w, dt);
    CHECK(g.renderer.stats().lodCrossFades == 0);
    // Back inside the distance the card fades out into the cube.
    w.get<Transform>(e)->position = {0, 0, 0};
    g.render(w, dt);
    CHECK(g.renderer.stats().lodCrossFades == 2);
    CHECK(g.renderer.stats().impostors == 1);
    CHECK(g.renderer.stats().meshes == 1);
    g.renderer.clear_asset_cache();
}

TEST_CASE("impostor render: the card replaces the last of several levels, the earlier ones draw as before") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string atlas = write_atlas("levels");
    World w;
    add_camera(w, {0, 0, 10});
    Entity e = add_tree(w, {0, 0, 0}, atlas, 60.0f);
    w.get<MeshRenderer>(e)->lods = Json::array({Json{{"mesh", "sphere"}, {"distance", 30}}});
    g.render(w);
    CHECK(g.renderer.stats().impostors == 0);
    w.get<Transform>(e)->position = {0, 0, -30};  // 40 m: the sphere, no card yet
    g.render(w);
    CHECK(g.renderer.stats().impostors == 0);
    CHECK(g.renderer.stats().meshes == 1);
    w.get<Transform>(e)->position = {0, 0, -60};  // 70 m
    g.render(w);
    CHECK(g.renderer.stats().impostors == 1);
    CHECK(g.renderer.stats().meshes == 0);
    g.renderer.clear_asset_cache();
}

TEST_CASE("impostor render: a missing or wrong atlas warns once and the last level keeps drawing") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    write_text("assets/imp/broken.impostor.json", "{ this is not json");
    const std::string good = write_atlas("small", ImpostorMode::Octahedral, 3, 16);
    // The picture of 'wrongsize' is not the size the json says (3 x 16 = 48): the json of 'small' with the pictures of another atlas.
    write_atlas("big", ImpostorMode::Octahedral, 4, 16);
    {
        ImpostorAtlas a;
        a.views = 3;
        a.frameSize = 16;
        a.albedo = "assets/imp/big.impostor.png";
        a.normal = "assets/imp/big.impostor.normal.png";
        a.radius = 1.0f;
        write_text("assets/imp/wrongsize.impostor.json", impostor_to_json(a).dump(2));
    }
    ProblemLog log;
    World w;
    add_camera(w, {0, 0, 10});
    int n = 0;
    for (const char* name : {"gone", "broken", "wrongsize"}) {
        Entity e = add_tree(w, {float(n) * 4.0f - 4.0f, 0, -30}, std::string("assets/imp/") + name + ".impostor.json");
        (void)e;
        ++n;
    }
    for (int i = 0; i < 4; ++i) {
        g.render(w);
        CHECK(g.renderer.stats().impostors == 0);
        CHECK(g.renderer.stats().meshes == 3);  // the cubes the three of them keep drawing
    }
    CHECK(log.count("assets/imp/gone.impostor.json") == 1);
    CHECK(log.count("assets/imp/broken.impostor.json") == 1);
    CHECK(log.count("assets/imp/wrongsize.impostor.json") == 1);
    CHECK(log.count("model.bake_impostor") == 3);  // every warning says how to fix it
    // A valid atlas next to them still draws.
    add_tree(w, {8, 0, -30}, good);
    g.render(w);
    CHECK(g.renderer.stats().impostors == 1);
    CHECK(g.renderer.stats().meshes == 3);
    g.renderer.clear_asset_cache();
}

TEST_CASE("impostor render: an atlas replaced file by file (json first, pictures after) warns about nothing while it "
          "settles") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string atlas = write_atlas("replace", ImpostorMode::Octahedral, 3, 16);
    ProblemLog log;
    World w;
    add_camera(w, {0, 0, 12});
    add_tree(w, {0, 0, 0}, atlas, 10.0f);
    g.render(w);
    REQUIRE(g.renderer.stats().impostors == 1);
    // The editor replaces the json first: it says 4 views of 16 (64 pixels) and the pictures still are 48.
    {
        ImpostorAtlas a;
        a.views = 4;
        a.frameSize = 16;
        a.albedo = "assets/imp/replace.impostor.png";
        a.normal = "assets/imp/replace.impostor.normal.png";
        a.radius = 1.0f;
        write_text(atlas, impostor_to_json(a).dump(2));
    }
    g.renderer.reload_asset(atlas);
    for (int i = 0; i < 3; ++i) {
        g.render(w);
        CHECK(g.renderer.stats().impostors == 0);  // the cube keeps drawing meanwhile
    }
    // Then the pictures arrive.
    write_atlas("replace", ImpostorMode::Octahedral, 4, 16);
    g.renderer.reload_asset("assets/imp/replace.impostor.png");
    g.renderer.reload_asset("assets/imp/replace.impostor.normal.png");
    g.render(w);
    CHECK(g.renderer.stats().impostors == 1);
    CHECK(log.count("replace.impostor") == 0);
    g.renderer.clear_asset_cache();
}

TEST_CASE("impostor render: the card shows the frame the CPU pick says, in front of a transparent surround") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string atlas = write_atlas("pixels");
    // Four cameras on the axes: each looks at the tree from a direction that is exactly one frame of the 3 x 3 grid. At 12 m the card
    // (radius 1 m) is about 26 pixels across in the 320 x 180 picture, so the pixels read below are inside it; impostorDistance is 10.
    struct View {
        Vec3 from, rotation;
    };
    const View views[] = {
        {{0, 0, 12}, {0, 0, 0}}, {{12, 0, 0}, {0, 90, 0}}, {{-12, 0, 0}, {0, -90, 0}}, {{0, 12, 0}, {-90, 0, 0}}};
    for (const View& v : views) {
        World w;
        add_camera(w, v.from, v.rotation);
        World empty;
        add_camera(empty, v.from, v.rotation);
        const Image background = g.render(empty);
        Entity e = add_tree(w, {0, 0, 0}, atlas, 10.0f);
        const Image img = g.render(w);
        REQUIRE(g.renderer.stats().impostors == 1);
        const ImpostorPick pick = impostor_pick(ImpostorMode::Octahedral, 3, normalize(v.from));
        int best = 0;
        for (int k = 1; k < 3; ++k)
            if (pick.weight[k] > pick.weight[best]) best = k;
        CHECK(pick.weight[best] == doctest::Approx(1.0f).epsilon(1e-3));
        const Color want = frame_colour(pick.frame[best] % 3, pick.frame[best] / 3);
        const Color got = img.pixel(160, 90);
        INFO("camera at (" << v.from.x << ", " << v.from.y << ", " << v.from.z << "), frame " << pick.frame[best]);
        CHECK(std::fabs(got.r - want.r) < 0.06f);
        CHECK(std::fabs(got.g - want.g) < 0.06f);
        CHECK(std::fabs(got.b - want.b) < 0.06f);
        // The corner of the frame is transparent: the pixel is the background's. The disc is half the frame: 0.5 of the card's radius
        // (6.5 pixels at 12 m), and (+9, +9) pixels is 0.7 m on each axis, inside the card and outside the disc. The card does cover it:
        // the same pixel a little nearer the disc (+4, +4) is the frame's colour.
        const Color corner = img.pixel(160 + 9, 90 + 9), clear = background.pixel(160 + 9, 90 + 9);
        CHECK(std::fabs(corner.r - clear.r) < 0.02f);
        CHECK(std::fabs(corner.g - clear.g) < 0.02f);
        CHECK(std::fabs(corner.b - clear.b) < 0.02f);
        const Color edge = img.pixel(160 + 4, 90 + 4);
        CHECK(std::fabs(edge.r - want.r) < 0.06f);
        CHECK(std::fabs(edge.g - want.g) < 0.06f);
        (void)e;
        g.renderer.clear_asset_cache();
    }
}

TEST_CASE("impostor render: the card turns with the entity, so a turned tree shows the frame of its own side") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string atlas = write_atlas("turned");
    World w;
    add_camera(w, {0, 0, 12});
    Entity e = add_tree(w, {0, 0, 0}, atlas, 10.0f);
    g.render(w);
    const Color front = g.render(w).pixel(160, 90);
    // Turned 90 degrees about y, the camera on +z sees what a camera on +x or -x saw of the unturned tree.
    w.get<Transform>(e)->rotation = {0, 90, 0};
    const Color side = g.render(w).pixel(160, 90);
    CHECK((std::fabs(front.r - side.r) > 0.2f || std::fabs(front.g - side.g) > 0.2f));
    // The frame the CPU pick names for the model-space direction that rotation gives.
    const Vec3 local = normalize(Quat::from_euler_deg({0, 90, 0}).conjugate().rotate(Vec3{0, 0, 1}));
    const ImpostorPick pick = impostor_pick(ImpostorMode::Octahedral, 3, local);
    int best = 0;
    for (int k = 1; k < 3; ++k)
        if (pick.weight[k] > pick.weight[best]) best = k;
    const Color want = frame_colour(pick.frame[best] % 3, pick.frame[best] / 3);
    CHECK(std::fabs(side.r - want.r) < 0.06f);
    CHECK(std::fabs(side.g - want.g) < 0.06f);
    CHECK(std::fabs(side.b - want.b) < 0.06f);
    g.renderer.clear_asset_cache();
}

TEST_CASE("impostor render: a mirrored entity (negative scale) shows the frame of the mirrored side") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string atlas = write_atlas("mirror");
    // The camera on +x sees the model's +x side of a tree and its -x side of the same tree mirrored in x.
    for (const bool mirrored : {false, true}) {
        World w;
        add_camera(w, {12, 0, 0}, {0, 90, 0});
        Entity e = add_tree(w, {0, 0, 0}, atlas, 10.0f);
        if (mirrored) w.get<Transform>(e)->scale = {-1, 1, 1};
        const Image img = g.render(w);
        REQUIRE(g.renderer.stats().impostors == 1);
        const ImpostorPick pick = impostor_pick(ImpostorMode::Octahedral, 3, Vec3{mirrored ? -1.0f : 1.0f, 0, 0});
        int best = 0;
        for (int k = 1; k < 3; ++k)
            if (pick.weight[k] > pick.weight[best]) best = k;
        const Color want = frame_colour(pick.frame[best] % 3, pick.frame[best] / 3);
        const Color got = img.pixel(160, 90);
        INFO("mirrored " << mirrored << ", frame " << pick.frame[best]);
        CHECK(std::fabs(got.r - want.r) < 0.06f);
        CHECK(std::fabs(got.g - want.g) < 0.06f);
        CHECK(std::fabs(got.b - want.b) < 0.06f);
        g.renderer.clear_asset_cache();
    }
}

TEST_CASE(
    "impostor render: a lit card takes the atlas's normal, so a sun from above lights it and one from below does not") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string atlas = write_atlas("lit");  // every texel's model-space normal is +y
    float luma_of[2] = {0, 0};
    for (int below = 0; below < 2; ++below) {
        World w;
        w.settings().ambientLight = Color{0.05f, 0.05f, 0.05f, 1};
        add_camera(w, {0, 0, 12});
        Entity sun = make(w, "sun", {0, 5, 0});
        w.get<Transform>(sun)->rotation = {below ? 90.0f : -90.0f, 0,
                                           0};  // -90: the light travels down, onto a +y normal
        auto& l = w.add<Light>(sun);
        l.type = LightType::Directional;
        l.intensity = 2.0f;
        Entity e = add_tree(w, {0, 0, 0}, atlas, 10.0f);
        w.get<MeshRenderer>(e)->unlit = false;
        const Image img = g.render(w);
        REQUIRE(g.renderer.stats().impostors == 1);
        const Color c = img.pixel(160, 90);
        luma_of[below] = 0.2126f * c.r + 0.7152f * c.g + 0.0722f * c.b;
        g.renderer.clear_asset_cache();
    }
    INFO("lit from above " << luma_of[0] << ", from below " << luma_of[1]);
    CHECK(luma_of[0] > 0.15f);
    CHECK(luma_of[0] > luma_of[1] * 2.0f);
}

TEST_CASE(
    "impostor render: a LodGroup with an hlodProxy and an impostor in the same entity draw each their own level") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string atlas = write_atlas("hlod_group");
    World w;
    add_camera(w, {0, 0, 10});
    // The group has an impostor of its own (a MeshRenderer on the group entity, which a group does not hide) and ONE child
    // (LOD 0) that is an impostor too. The proxy replaces the children from 60 m, the cards start at 40 m.
    Entity group = add_tree(w, {0, 0, 0}, atlas);
    auto& lg = w.add<LodGroup>(group);
    lg.hlodProxy = "sphere";
    lg.hlodThreshold = 60.0f;
    Entity kid = add_tree(w, {0, 0, 0}, atlas);
    w.set_parent(kid, group);
    g.render(w);  // 10 m: both cubes, no card, no proxy
    CHECK(g.renderer.stats().impostors == 0);
    CHECK(g.renderer.stats().hlodProxies == 0);
    CHECK(g.renderer.stats().meshes == 2);
    w.get<Transform>(group)->position = {0, 0, -30};  // 40 m: the two cards (the child is at the group's place)
    g.render(w);
    CHECK(g.renderer.stats().impostors == 2);
    CHECK(g.renderer.stats().hlodProxies == 0);
    CHECK(g.renderer.stats().meshes == 0);
    w.get<Transform>(group)->position = {0, 0, -60};  // 70 m: the proxy replaces the child, the group's own card stays
    g.render(w);
    CHECK(g.renderer.stats().hlodProxies == 1);
    CHECK(g.renderer.stats().impostors == 1);
    CHECK(g.renderer.stats().meshes == 1);            // the proxy; the cards are not meshes
    w.get<Transform>(group)->position = {0, 0, -30};  // back at 40 m: the child's card comes back and the proxy goes
    g.render(w);
    CHECK(g.renderer.stats().hlodProxies == 0);
    CHECK(g.renderer.stats().impostors == 2);
    CHECK(g.renderer.stats().meshes == 0);
    g.renderer.clear_asset_cache();
}

TEST_CASE("impostor render: the proxy fades in over the child's card with one cross-fade, both drawn for its seconds") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string atlas = write_atlas("hlod_fade");
    World w;
    add_camera(w, {0, 0, 10});
    Entity group = make(w, "group", {0, 0, -30});  // 40 m: the child is a card
    auto& lg = w.add<LodGroup>(group);
    lg.hlodProxy = "sphere";
    lg.hlodThreshold = 60.0f;
    lg.crossFade = 1.0f;
    Entity kid = add_tree(w, {0, 0, -30}, atlas);
    w.set_parent(kid, group);
    const float dt = 0.25f;
    g.render(w, dt);
    g.render(w, dt);  // settled
    CHECK(g.renderer.stats().impostors == 1);
    CHECK(g.renderer.stats().hlodProxies == 0);
    w.get<Transform>(group)->position = {0, 0, -60};  // 70 m: the group's level changes to the proxy and fades
    w.get<Transform>(kid)->position = {0, 0, -60};
    g.render(w, dt);
    CHECK(g.renderer.stats().hlodProxies == 1);   // the proxy is fading in
    CHECK(g.renderer.stats().impostors == 1);     // the child's card is still fading out
    for (int i = 0; i < 6; ++i) g.render(w, dt);  // past the second
    CHECK(g.renderer.stats().hlodProxies == 1);
    CHECK(g.renderer.stats().impostors == 0);
    CHECK(g.renderer.stats().meshes == 1);
    g.renderer.clear_asset_cache();
}

// ---- the cards cut to the silhouette (M111.4b) ----

namespace {

// A hemi atlas of 9 x 9 frames of 128 pixels: the grid is fine enough for a cut card and the frame big enough for its filtering margin.
constexpr int kCutViews = 9, kCutFrame = 128;

// The camera at `from` looking at the origin (no roll) and the tree at the origin; returns the image and the triangles drawn.
struct CutShot {
    Image image;
    int triangles = 0, impostors = 0;
};
// `yaw` turns the camera about the vertical away from the tree (degrees): the tree then stands that far off the view axis (a little less with a
// pitch), which a wide field of view shows.
CutShot cut_shot(const std::string& atlas, Vec3 from, float roll = 0.0f, Vec3 scale = {1, 1, 1}, float yaw = 0.0f) {
    Gfx& g = gfx();
    World w;
    // looking down is a negative rotation about x (a camera above the tree has -90)
    const float pitch = -std::atan2(from.y, std::sqrt(from.x * from.x + from.z * from.z)) * 57.29578f;
    add_camera(w, from, {pitch, yaw, roll});
    Entity e = add_tree(w, {0, 0, 0}, atlas, 10.0f);
    w.get<Transform>(e)->scale = scale;
    CutShot out;
    out.image = g.render(w);
    out.triangles = g.renderer.stats().triangles;
    out.impostors = g.renderer.stats().impostors;
    return out;
}

// Pixels whose colour differs between two pictures by more than `tol` (of 1) in any channel.
int differing(const Image& a, const Image& b, float tol) {
    int n = 0;
    for (int y = 0; y < a.height; ++y)
        for (int x = 0; x < a.width; ++x) {
            const Color p = a.pixel(x, y), q = b.pixel(x, y);
            if (std::fabs(p.r - q.r) > tol || std::fabs(p.g - q.g) > tol || std::fabs(p.b - q.b) > tol) ++n;
        }
    return n;
}

}  // namespace

TEST_CASE("impostor render: a card cut to the silhouette draws the same picture with a polygon instead of the quad") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string cut = write_atlas("cutcard", ImpostorMode::HemiOctahedral, kCutViews, kCutFrame, 8);
    const std::string plain = write_atlas("plaincard", ImpostorMode::HemiOctahedral, kCutViews, kCutFrame, 0);
    // The polygon the renderer reads from the json: the same function the test calls.
    auto text = fs::read_text(fs::path_to_utf8(g.projectDir / "assets" / "imp" / "cutcard.impostor.json"));
    REQUIRE(text.ok());
    auto parsed = impostor_from_json(parse_json(*text, "cutcard.impostor.json").value(), "cutcard.impostor.json");
    REQUIRE(parsed.ok());
    const ImpostorCardCut card = impostor_card_cut(*parsed);
    REQUIRE(card.polygon.size() >= 8);
    const int verts = int(card.polygon.size() / 2);
    CHECK(card.areaFraction < 0.97f);
    // 12.4 m away and 14 degrees above the horizon: inside the elevations the polygon is made for (maxUp), no roll
    const Vec3 from{0, 3, 12};
    CHECK(normalize(from).y < card.maxUp);
    const CutShot a = cut_shot(cut, from);
    const CutShot b = cut_shot(plain, from);
    REQUIRE(a.impostors == 1);
    REQUIRE(b.impostors == 1);
    // the quad is 2 triangles and the polygon `verts - 2`: the renderer drew the cut card, and only that one differs
    CHECK(a.triangles - b.triangles == verts - 4);
    // the pixels are the same: the polygon holds everything the frames draw (a few edge pixels of a different driver's filtering are allowed: 0.1%
    // of the pixels of the tree, which llvmpipe and WARP round differently)
    const Color background = b.image.pixel(0, 0);
    int treePixels = 0;
    for (int y = 0; y < b.image.height; ++y)
        for (int x = 0; x < b.image.width; ++x) {
            const Color p = b.image.pixel(x, y);
            if (std::fabs(p.r - background.r) > 0.02f || std::fabs(p.g - background.g) > 0.02f ||
                std::fabs(p.b - background.b) > 0.02f)
                ++treePixels;
        }
    REQUIRE(treePixels > 200);
    CHECK(differing(a.image, b.image, 3.0f / 255.0f) <= std::max(2, treePixels / 1000));
    // the picture is not empty: the disc is there
    const Color mid = a.image.pixel(160, 90);
    CHECK(std::fabs(mid.b - 200.0f / 255.0f) < 0.1f);
    g.renderer.clear_asset_cache();
}

TEST_CASE("impostor render: a tree off the view axis keeps every pixel (the card is in the camera's plane, the frames "
          "across the line to it)") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string cut = write_atlas("tiltcard", ImpostorMode::HemiOctahedral, kCutViews, kCutFrame, 8);
    const std::string plain = write_atlas("tiltplain", ImpostorMode::HemiOctahedral, kCutViews, kCutFrame, 0);
    const Vec3 from{0, 3, 12};
    const int quadTriangles = cut_shot(plain, from).triangles;
    // 9 degrees off the axis (a little less with the pitch): inside what the polygon is grown for, drawn as the polygon, and the same pixels
    // as the quad with the whole of the tree on the screen.
    const CutShot inAxis = cut_shot(cut, from, 0.0f, {1, 1, 1}, 9.0f);
    const CutShot inAxisQuad = cut_shot(plain, from, 0.0f, {1, 1, 1}, 9.0f);
    REQUIRE(inAxis.impostors == 1);
    CHECK(inAxis.triangles > quadTriangles);
    int lost = 0, shown = 0;
    const Color background = inAxisQuad.image.pixel(0, 0);
    for (int y = 0; y < inAxisQuad.image.height; ++y)
        for (int x = 0; x < inAxisQuad.image.width; ++x) {
            const Color q = inAxisQuad.image.pixel(x, y);
            if (std::fabs(q.r - background.r) + std::fabs(q.g - background.g) + std::fabs(q.b - background.b) < 0.06f)
                continue;
            ++shown;
            const Color p = inAxis.image.pixel(x, y);
            if (std::fabs(p.r - q.r) > 3.0f / 255.0f || std::fabs(p.g - q.g) > 3.0f / 255.0f ||
                std::fabs(p.b - q.b) > 3.0f / 255.0f)
                ++lost;
        }
    REQUIRE(shown > 200);
    CHECK(lost <= std::max(2, shown / 1000));
    // 28 degrees off the axis (a wide view near its edge): the polygon is not grown for that, the card keeps the whole quad, and the picture is
    // the quad's.
    const CutShot wide = cut_shot(cut, from, 0.0f, {1, 1, 1}, 28.0f);
    const CutShot wideQuad = cut_shot(plain, from, 0.0f, {1, 1, 1}, 28.0f);
    REQUIRE(wide.impostors == 1);
    CHECK(wide.triangles == quadTriangles);
    CHECK(differing(wide.image, wideQuad.image, 3.0f / 255.0f) == 0);
    g.renderer.clear_asset_cache();
}

TEST_CASE("impostor render: an atlas with no polygons (an older bake) keeps drawing the quad, and every case that does "
          "not hold keeps it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string cut = write_atlas("keepquad", ImpostorMode::HemiOctahedral, kCutViews, kCutFrame, 8);
    const std::string old = write_atlas("oldquad", ImpostorMode::HemiOctahedral, kCutViews, kCutFrame, 0);
    const Vec3 from{0, 3, 12};
    const int quadTriangles = cut_shot(old, from).triangles;
    const int cutTriangles = cut_shot(cut, from).triangles;
    REQUIRE(cutTriangles > quadTriangles);  // the polygon is in use
    // a camera rolled by 20 degrees: the frames' axes and the card's differ, the polygon would cut the picture: the quad
    CHECK(cut_shot(cut, from, 20.0f).triangles == quadTriangles);
    // a mirrored entity
    CHECK(cut_shot(cut, from, 0.0f, {-1, 1, 1}).triangles == quadTriangles);
    // a camera high above (the frames' axes turn from one to the next near the vertical)
    CHECK(cut_shot(cut, {0, 12, 3}).triangles == quadTriangles);
    // below the horizon of a hemi atlas
    CHECK(cut_shot(cut, {0, -3, 12}).triangles == quadTriangles);
    // the atlas replaced by one with no polygons and back: the card follows, and nothing dangles after the meshes are freed
    World w;
    add_camera(w, from, {-14.0f, 0, 0});
    add_tree(w, {0, 0, 0}, cut, 10.0f);
    g.render(w);
    CHECK(g.renderer.stats().triangles == cutTriangles);
    for (int round = 0; round < 3; ++round) {
        write_atlas("keepquad", ImpostorMode::HemiOctahedral, kCutViews, kCutFrame, round % 2 == 0 ? 0 : 8);
        g.renderer.reload_asset(cut);
        g.renderer.reload_asset("assets/imp/keepquad.impostor.png");
        g.renderer.reload_asset("assets/imp/keepquad.impostor.normal.png");
        for (int i = 0; i < 4; ++i) g.render(w);
        CHECK(g.renderer.stats().impostors == 1);
        CHECK(g.renderer.stats().triangles == (round % 2 == 0 ? quadTriangles : cutTriangles));
    }
    g.renderer.clear_asset_cache();
}

// ---- Foliage.impostorDistance (M111): the instances of a Foliage far away are the card of their mesh ----

namespace {

// A plant model (a 4 m quad, .gltf) and, when `atlas`, its impostor next to it (assets/imp/<name>.impostor.json); returns the model's path.
std::string write_plant(const std::string& name, bool atlas) {
    Gfx& g = gfx();
    std::filesystem::create_directories(g.projectDir / "assets" / "imp");
    const std::string model = "assets/imp/" + name + ".gltf";
    write_wind_bar_gltf(fs::path_to_utf8(g.projectDir / fs::path_from_utf8(model)).c_str(), false);
    if (atlas) write_atlas(name);
    return model;
}

// A Foliage of `model` with one instance at each of `zs` (x = 0, scale `scale`), read and ready; the camera is at (0, 2, 0) looking down -z.
struct FarForest {
    World w;
    Entity foliage;
    FarForest(const std::string& model, const std::string& fileName, const std::vector<float>& zs,
              float impostorDistance, float scale = 1.0f, const std::vector<float>& xs = {}) {
        const std::string file = fs::path_to_utf8(gfx().projectDir / fs::path_from_utf8(fileName));
        std::vector<FoliageInstance> in;
        for (std::size_t i = 0; i < zs.size(); ++i) {
            FoliageInstance f;
            f.position = {i < xs.size() ? xs[i] : float(i % 3) * 0.01f, 0.0f, zs[i]};  // not exactly one over another
            f.scale = scale;
            in.push_back(f);
        }
        REQUIRE(write_foliage(file, in, 1).ok());
        add_camera(w, {0, 2, 0});
        w.settings().ambientLight = Color{0.35f, 0.35f, 0.35f, 1};
        foliage = make(w, "forest", {0, 0, 0});
        auto& f = w.add<Foliage>(foliage);
        f.meshes = Json::array({model});
        f.instances = file;
        f.lodDistance = 150.0f;
        f.fadeStart = 150.0f;
        f.fadeEnd = 200.0f;
        f.impostorDistance = impostorDistance;
    }
    RenderStats render() {
        Gfx& g = gfx();
        g.render(w);
        g.renderer.wait_foliage_loaded();
        g.render(w);
        return g.renderer.stats();
    }
};

}  // namespace

TEST_CASE("impostor render: a Foliage draws the card of its mesh past impostorDistance and the mesh before it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string model = write_plant("fol_pick", true);
    // 3 instances at 10 m, one at 43 m (inside the cross-fade band of 4 m past 40 m: both are drawn), 4 at 80 m (the card alone)
    const std::vector<float> zs = {-10, -10, -10, -43, -80, -80, -80, -80};
    {
        FarForest f(model, "fol_pick_a.foliage", zs, 0.0f);  // off (the default): everything is a mesh, as before
        const RenderStats st = f.render();
        CHECK(st.impostors == 0);
        CHECK(st.foliageInstances == 8);
    }
    FarForest f(model, "fol_pick_b.foliage", zs, 40.0f);
    RenderStats st = f.render();
    CHECK(st.impostors == 5);         // the band's card and the four far ones
    CHECK(st.foliageInstances == 4);  // the three near ones and the band's mesh
    CHECK(st.meshes == 0);            // neither is a mesh of the scene
    // the same distance as the camera moves: the instances at 80 m come within the distance, the cards go
    f.w.get<Transform>(f.w.find("cam"))->position = {0, 2, -50};
    st = f.render();
    CHECK(st.impostors == 0);
    CHECK(st.foliageInstances >= 4);
    // the distance is Foliage's own: changing it while it runs takes effect
    f.w.get<Transform>(f.w.find("cam"))->position = {0, 2, 0};
    f.w.get<Foliage>(f.foliage)->impostorDistance = 0.0f;
    st = f.render();
    CHECK(st.impostors == 0);
    CHECK(st.foliageInstances == 8);
    g.renderer.clear_asset_cache();
}

// The pixels of `img` that are not the picture of an empty scene (`sky`).
static int unlike_count(const Image& img, const Image& sky) {
    int n = 0;
    for (int y = 0; y < img.height; ++y)
        for (int x = 0; x < img.width; ++x) {
            const Color p = img.pixel(x, y), q = sky.pixel(x, y);
            if (std::fabs(p.r - q.r) + std::fabs(p.g - q.g) + std::fabs(p.b - q.b) > 0.1f) ++n;
        }
    return n;
}

TEST_CASE("impostor render: the card of a Foliage instance is drawn, and fades out with fadeStart and fadeEnd like the "
          "mesh") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string model = write_plant("fol_pixels", true);
    World empty;
    add_camera(empty, {0, 2, 0});
    empty.settings().ambientLight = Color{0.35f, 0.35f, 0.35f, 1};
    const Image sky = g.render(empty);
    // a 4 x 4 m instance at 45 m, 30 m past impostorDistance 15: the card alone (its atlas is a coloured disc)
    FarForest f(model, "fol_pixels.foliage", {-45.0f}, 15.0f, 4.0f);
    RenderStats st = f.render();
    REQUIRE(st.impostors == 1);
    CHECK(st.foliageInstances == 0);
    const Image solid = g.render(f.w);
    const int unlike = unlike_count(solid, sky);
    CHECK(unlike > 30);  // the card is in the picture
    // fadeStart 30, fadeEnd 40: a card at 45 m is past the end, nothing is drawn
    auto* fo = f.w.get<Foliage>(f.foliage);
    fo->fadeStart = 30.0f;
    fo->fadeEnd = 40.0f;
    st = f.render();
    CHECK(st.impostors == 0);
    CHECK(st.foliageInstances == 0);
    // fadeEnd 50: the card is in the fade-out (a share of its pixels), still one card
    fo->fadeEnd = 50.0f;
    st = f.render();
    CHECK(st.impostors == 1);
    // ... and it keeps fewer of the solid card's pixels (the fade is a dither of the card's own pixels: the others show what is behind, which
    // is not the sky's colour either, so the count is of the pixels that are as the solid card drew them), but some
    const Image fading = g.render(f.w);
    int kept = 0;
    for (int y = 0; y < solid.height; ++y)
        for (int x = 0; x < solid.width; ++x) {
            const Color p = solid.pixel(x, y), q = fading.pixel(x, y), b = sky.pixel(x, y);
            const auto far = [](Color a, Color c) {
                return std::fabs(a.r - c.r) + std::fabs(a.g - c.g) + std::fabs(a.b - c.b) > 0.1f;
            };
            if (far(p, b) && !far(p, q)) ++kept;
        }
    INFO("solid " << unlike << " kept " << kept);
    CHECK(kept > 0);
    CHECK(kept < unlike);
    g.renderer.clear_asset_cache();
}

TEST_CASE("impostor render: in the band the mesh and its card are dithered complements, so together they cover about "
          "what one of them covers alone") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string model = write_plant("fol_band", true);
    World empty;
    add_camera(empty, {0, 2, 0});
    empty.settings().ambientLight = Color{0.35f, 0.35f, 0.35f, 1};
    const Image sky = g.render(empty);
    // One 4 m instance at 16 m. impostorDistance 0 = the mesh alone; 14 = past the band (1.4 m): the card alone; 15 = 1 m into the band
    // of 1.5 m (the card takes 6 of 9 of the pixels, the mesh the other 3).
    FarForest f(model, "fol_band.foliage", {-16.0f}, 0.0f, 4.0f);
    auto cover = [&](float impostorDistance, int impostors, int meshes) {
        f.w.get<Foliage>(f.foliage)->impostorDistance = impostorDistance;
        const RenderStats st = f.render();
        CHECK(st.impostors == impostors);
        CHECK(st.foliageInstances == meshes);
        return unlike_count(g.render(f.w), sky);
    };
    const int mesh = cover(0.0f, 0, 1);
    const int card = cover(14.0f, 1, 0);
    const int band = cover(15.0f, 1, 1);  // both are drawn
    INFO("mesh " << mesh << " card " << card << " band " << band);
    REQUIRE(mesh > 30);
    REQUIRE(card > 30);
    const int lo = std::min(mesh, card), hi = std::max(mesh, card);
    // Not both in full (that would be as much as their union, up to mesh + card) and not one of them dropped: between the two, give or take
    // the dither's rounding.
    CHECK(band >= int(0.6 * double(lo)));
    CHECK(band <= int(1.3 * double(hi)));
    g.renderer.clear_asset_cache();
}

TEST_CASE("impostor render: an instance in the cross-fade band that is out of the picture counts as culled once") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string model = write_plant("fol_culled", true);
    // A at 16 m ahead (a mesh, in view); B 26 m to the right at the same depth, 30.6 m away: in the band of impostorDistance 30 (3 m), where it
    // makes a mesh item and a card item, both outside the 60 degree view. The two share a chunk of 32 m, which is in view.
    FarForest f(model, "fol_culled.foliage", {-16.0f, -16.0f}, 30.0f, 1.0f, {0.0f, 26.0f});
    const RenderStats st = f.render();
    CHECK(st.foliageInstances == 1);
    CHECK(st.impostors == 0);
    CHECK(st.foliageInstancesCulled == 1);  // one instance, not one per item
    g.renderer.clear_asset_cache();
}

TEST_CASE("impostor render: a card baked while the scene is open appears without a reload") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string model = write_plant("fol_baked_late", false);
    FarForest f(model, "fol_baked_late.foliage", {-60.0f, -60.0f}, 40.0f);
    RenderStats st = f.render();
    CHECK(st.impostors == 0);
    CHECK(st.foliageInstances == 2);  // no atlas yet: the meshes
    write_atlas(
        "fol_baked_late");  // model.bake_impostor writes the files next to the model, and nobody reloads an asset
    for (int i = 0; i < 40; ++i) g.render(f.w);  // the missing atlas is looked for again every 30 frames
    st = g.renderer.stats();
    CHECK(st.impostors == 2);
    CHECK(st.foliageInstances == 0);
    g.renderer.clear_asset_cache();
}

TEST_CASE("impostor render: a Foliage mesh without an atlas keeps drawing, a broken atlas warns once, and neither "
          "draws a card") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    ProblemLog log;
    const std::string none = write_plant("fol_noatlas", false);
    FarForest a(none, "fol_noatlas.foliage", {-60, -60, -60}, 40.0f);
    RenderStats st = a.render();
    CHECK(st.impostors == 0);
    CHECK(st.foliageInstances == 3);
    CHECK(log.count("impostor") == 0);  // no file: nothing to say, as for the next LOD of a mesh
    const std::string broken = write_plant("fol_broken", false);
    write_text("assets/imp/fol_broken.impostor.json", "{ not an atlas");
    FarForest b(broken, "fol_broken.foliage", {-60, -60, -60}, 40.0f);
    st = b.render();
    for (int i = 0; i < 5; ++i) g.render(b.w);
    st = g.renderer.stats();
    CHECK(st.impostors == 0);
    CHECK(st.foliageInstances == 3);  // the mesh keeps being drawn
    CHECK(log.count("fol_broken.impostor.json") == 1);
    CHECK(log.count("Foliage.impostorDistance") == 1);  // the warning says whose field to change
    CHECK(log.count("model.bake_impostor") == 1);
    g.renderer.clear_asset_cache();
}

TEST_CASE(
    "impostor render: the cards of a Foliage cast shadows when castShadows is on, as a MeshRenderer impostor does") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string model = write_plant("fol_shadow", true);
    FarForest f(model, "fol_shadow.foliage", {-12.0f}, 5.0f,
                2.0f);  // 12 m: past 5 m + its 1 m band, in the first cascade
    Entity sun = make(f.w, "sun", {0, 50, 0});
    f.w.get<Transform>(sun)->rotation = {-55, 30, 0};
    auto& l = f.w.add<Light>(sun);
    l.type = LightType::Directional;
    l.castShadows = true;
    RenderStats st = f.render();
    REQUIRE(st.impostors == 1);
    CHECK(st.shadowCasters == 0);  // castShadows is off by default
    f.w.get<Foliage>(f.foliage)->castShadows = true;
    st = f.render();
    CHECK(st.impostors == 1);
    CHECK(st.shadowCasters >= 1);
    g.renderer.clear_asset_cache();
}

// ---- Animated atlases (M115.2) ----

namespace {

// The colour of frame (i, j) in sheet `sheet` of the test animation: the static atlas's colours with the channels turned, so the pixel says
// which sheet the card drew as well as which frame.
Color sheet_colour(int sheet, int i, int j) {
    const Color c = frame_colour(i, j);
    switch (sheet % 3) {
        case 1: return Color{c.b, c.r, c.g, 1.0f};
        case 2: return Color{c.g, c.b, c.r, 1.0f};
        default: return c;
    }
}

// Writes assets/imp/<name>.impostor.json: `frames` sheets of 3 x 3 frames of 16 pixels (the layout of impostor_layout), one clip of
// `fps` frames a second; every frame is a disc of its sheet_colour. Returns the project path of the json.
std::string write_animated_atlas(const std::string& name, int frames, float fps, bool loop) {
    Gfx& g = gfx();
    std::filesystem::create_directories(g.projectDir / "assets" / "imp");
    const int views = 3, frame = 16;
    ImpostorAtlas a;
    a.views = views;
    a.frameSize = frame;
    a.albedo = "assets/imp/" + name + ".impostor.png";
    a.normal = "assets/imp/" + name + ".impostor.normal.png";
    a.radius = 1.0f;
    a.frames = frames;
    a.fps = fps;
    a.clip = "walk";
    a.loop = loop;
    const ImpostorLayout layout = impostor_layout(views, frame, frames);
    Image albedo, normal;
    albedo.width = normal.width = layout.width;
    albedo.height = normal.height = layout.height;
    albedo.rgba.assign(std::size_t(layout.width) * std::size_t(layout.height) * 4, 0);
    normal.rgba.assign(albedo.rgba.size(), 0);
    for (int y = 0; y < layout.height; ++y)
        for (int x = 0; x < layout.width; ++x) {
            const std::size_t at = (std::size_t(y) * std::size_t(layout.width) + std::size_t(x)) * 4;
            const int sheet = (y / (views * frame)) * layout.cols + x / (views * frame);
            const int px = x % (views * frame), py = y % (views * frame);
            const float fx = float(px % frame) + 0.5f - float(frame) * 0.5f,
                        fy = float(py % frame) + 0.5f - float(frame) * 0.5f;
            const Color c = sheet_colour(sheet, (px / frame) % 3, (py / frame) % 3);
            const bool inside = std::sqrt(fx * fx + fy * fy) < float(frame) * 0.25f;
            albedo.rgba[at] = std::uint8_t(std::lround(c.r * 255.0f));
            albedo.rgba[at + 1] = std::uint8_t(std::lround(c.g * 255.0f));
            albedo.rgba[at + 2] = std::uint8_t(std::lround(c.b * 255.0f));
            albedo.rgba[at + 3] = inside ? 255 : 0;
            normal.rgba[at] = 128;
            normal.rgba[at + 1] = 255;
            normal.rgba[at + 2] = 128;
            normal.rgba[at + 3] = 255;
        }
    for (auto [img, path] : {std::pair<const Image*, std::string>{&albedo, a.albedo}, {&normal, a.normal}}) {
        const auto png = encode_png(*img);
        REQUIRE(
            fs::write_bytes(fs::path_to_utf8(g.projectDir / fs::path_from_utf8(path)), png.data(), png.size()).ok());
    }
    const std::string file = "assets/imp/" + name + ".impostor.json";
    const std::string text = impostor_to_json(a).dump(2);
    REQUIRE(fs::write_bytes(fs::path_to_utf8(g.projectDir / fs::path_from_utf8(file)), text.data(), text.size()).ok());
    return file;
}

// The colour the card of the front camera (0, 0, 12) should show of `sheet`: the frame the CPU pick says.
Color pick_colour(int sheet) {
    const ImpostorPick pick = impostor_pick(ImpostorMode::Octahedral, 3, Vec3{0, 0, 1});
    int best = 0;
    for (int k = 1; k < 3; ++k)
        if (pick.weight[k] > pick.weight[best]) best = k;
    return sheet_colour(sheet, pick.frame[best] % 3, pick.frame[best] / 3);
}

bool near_colour(const Color& a, const Color& b, float tol = 0.06f) {
    return std::fabs(a.r - b.r) < tol && std::fabs(a.g - b.g) < tol && std::fabs(a.b - b.b) < tol;
}

}  // namespace

TEST_CASE(
    "impostor render: an animated card shows the sheet of its Animator's clip time, and a blend between two sheets") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string atlas =
        write_animated_atlas("walk2", 2, 2.0f, true);  // 2 frames, 2 a second: a loop of one second
    const Color c0 = pick_colour(0), c1 = pick_colour(1);
    REQUIRE_FALSE(near_colour(c0, c1, 0.1f));  // the two sheets are told apart by the pixel
    World w;
    add_camera(w, {0, 0, 12});
    Entity e = add_tree(w, {0, 0, 0}, atlas, 10.0f);
    auto& an = w.add<Animator>(e);
    an.clip = "walk";
    an.playing = false;  // the test sets the time; nothing moves it
    struct Moment {
        float time;
        int sheet;  // -1: a blend of the two
    };
    for (const Moment m : {Moment{0.0f, 0}, Moment{0.5f, 1}, Moment{1.0f, 0}, Moment{1.5f, 1}, Moment{-0.5f, 1},
                           Moment{0.25f, -1}, Moment{0.75f, -1}}) {
        w.get<Animator>(e)->time = m.time;
        const Image img = g.render(w);
        REQUIRE(g.renderer.stats().impostors == 1);
        const Color got = img.pixel(160, 90);
        INFO("time " << m.time);
        if (m.sheet >= 0) {
            CHECK(near_colour(got, m.sheet == 0 ? c0 : c1));
        } else {
            // between the sheets, in the channel where they differ most: not either of them
            float far = 0.0f, a0 = 0.0f, a1 = 0.0f, gv = 0.0f;
            for (int ch = 0; ch < 3; ++ch) {
                const float x0 = ch == 0   ? c0.r
                                 : ch == 1 ? c0.g
                                           : c0.b,
                            x1 = ch == 0   ? c1.r
                                 : ch == 1 ? c1.g
                                           : c1.b,
                            v = ch == 0   ? got.r
                                : ch == 1 ? got.g
                                          : got.b;
                if (std::fabs(x0 - x1) > far) {
                    far = std::fabs(x0 - x1);
                    a0 = x0;
                    a1 = x1;
                    gv = v;
                }
            }
            CHECK(gv > std::min(a0, a1) + 0.04f);
            CHECK(gv < std::max(a0, a1) - 0.04f);
        }
    }
    g.renderer.clear_asset_cache();
}

TEST_CASE("impostor render: a static atlas draws the same picture whatever its entity's Animator time is") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string atlas = write_atlas("still_anim");
    World w;
    add_camera(w, {0, 0, 12});
    Entity e = add_tree(w, {0, 0, 0}, atlas, 10.0f);
    const Image plain = g.render(w);
    REQUIRE(g.renderer.stats().impostors == 1);
    auto& an = w.add<Animator>(e);
    an.clip = "walk";
    an.playing = false;
    for (float t : {0.0f, 0.3f, 7.0f}) {
        w.get<Animator>(e)->time = t;
        CHECK(differing(g.render(w), plain, 0.0f) == 0);
    }
    g.renderer.clear_asset_cache();
}

TEST_CASE("impostor render: without an Animator the card plays from the engine clock, from a start of its own") {
    ImpostorAtlas a;
    a.views = 3;
    a.frameSize = 16;
    a.frames = 8;
    a.fps = 4.0f;
    a.loop = true;
    World w;
    const Entity first = make(w, "a"), second = make(w, "b");
    // the same clock: the frame follows the clock for each entity, and the two do not start at the same moment
    int moved = 0;
    float firstStart = -1.0f, secondStart = -1.0f;
    for (float clock : {0.0f, 0.25f, 0.5f, 1.0f}) {
        const render::ImpostorPlayback p1 = render::impostor_playback(w, first, a, clock);
        const render::ImpostorPlayback p2 = render::impostor_playback(w, second, a, clock);
        CHECK((p1.frame0 >= 0.0f && p1.frame0 < 8.0f));
        CHECK((p2.frame0 >= 0.0f && p2.frame0 < 8.0f));
        if (clock == 0.0f) {
            firstStart = p1.frame0 + p1.blend;
            secondStart = p2.frame0 + p2.blend;
        } else {
            const float now = p1.frame0 + p1.blend;
            // a quarter of a second is one frame at 4 a second, and it wraps at 8
            const float want = std::fmod(firstStart + clock * 4.0f, 8.0f);
            if (std::fabs(now - want) < 0.05f || std::fabs(std::fabs(now - want) - 8.0f) < 0.05f) ++moved;
        }
    }
    CHECK(moved == 3);
    CHECK(firstStart != secondStart);
    // an Animator without a clip does not drive it, one with a clip does
    w.add<Animator>(first);
    CHECK(render::impostor_playback(w, first, a, 0.0f).frame0 + render::impostor_playback(w, first, a, 0.0f).blend ==
          doctest::Approx(firstStart));
    w.get<Animator>(first)->clip = "walk";
    w.get<Animator>(first)->time = 0.5f;
    CHECK(render::impostor_playback(w, first, a, 123.0f).frame0 == 2.0f);
    // a static atlas is frame 0 whatever happens
    ImpostorAtlas still;
    CHECK(render::impostor_playback(w, second, still, 9.0f).frame0 == 0.0f);
    CHECK(render::impostor_playback(w, second, still, 9.0f).blend == 0.0f);
}

TEST_CASE("impostor render: the cards of a Foliage with an animated atlas play from the world clock, each from its own "
          "start") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    // the playback itself: the same place always starts at the same moment, two places at different ones, and the clock moves it
    ImpostorAtlas a;
    a.views = 3;
    a.frameSize = 16;
    a.frames = 8;
    a.fps = 4.0f;
    a.loop = true;
    const std::uint64_t k1 = render::impostor_position_key({1.0f, 0.0f, -12.0f}),
                        k2 = render::impostor_position_key({2.0f, 0.0f, -12.0f});
    CHECK(k1 == render::impostor_position_key({1.0f, 0.0f, -12.0f}));
    CHECK(k1 != k2);
    auto at = [&](std::uint64_t key, float clock) {
        const render::ImpostorPlayback p = render::impostor_playback_at(a, clock, key);
        return p.frame0 + p.blend;
    };
    CHECK(at(k1, 0.0f) != at(k2, 0.0f));
    CHECK(at(k1, 0.0f) != at(k1, 0.5f));
    {  // the same key and clock are the same playback
        const render::ImpostorPlayback p1 = render::impostor_playback_at(a, 3.0f, k1);
        const render::ImpostorPlayback p2 = render::impostor_playback_at(a, 3.0f, k1);
        CHECK(p1.frame0 == p2.frame0);
        CHECK(p1.blend == doctest::Approx(p2.blend));
    }
    ImpostorAtlas still;
    CHECK(render::impostor_playback_at(still, 5.0f, k1).frame0 == 0.0f);
    // drawn: two world times show two pictures with the animated atlas, one with a static one
    auto shot = [&](const std::string& name, bool animated) {
        const std::string model = write_plant(name, !animated);
        if (animated)
            write_animated_atlas(name, 2, 2.0f, true);  // a loop of one second: half a second apart is the other sheet
        FarForest f(model, name + ".foliage", {-12.0f}, 5.0f, 2.0f);
        f.render();
        const Image first = g.render(f.w);
        REQUIRE(g.renderer.stats().impostors == 1);
        f.w.advance_clock(0.5);
        const Image second = g.render(f.w);
        return differing(first, second, 0.0f);
    };
    CHECK(shot("fol_anim", true) > 0);
    CHECK(shot("fol_still", false) == 0);
    g.renderer.clear_asset_cache();
}

TEST_CASE("impostor render: append_cards makes one card item per record, with its frames, and skips a record that is "
          "not finite") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string atlas = write_animated_atlas("crowd", 4, 4.0f, true);
    World w;
    const Entity owner = make(w, "owner");
    render::ImpostorRenderer renderer;
    render::Assets assets(*render::renderer_gpu(g.renderer));
    gpu::Device& device = render::renderer_gpu(g.renderer)->device();
    render::ImpostorUse use;
    REQUIRE(renderer.resolve(device, assets, 1, atlas, owner, "test", "The test goes on.", "clear it.", use));
    REQUIRE(use.atlas);
    CHECK(use.atlas->frames == 4);
    render::ImpostorDraws draws;
    render::ImpostorCamera cam;
    cam.position = {0, 0, 20};
    cam.right = {1, 0, 0};
    cam.up = {0, 1, 0};
    render::MeshItem proto;
    proto.entity = owner;
    std::vector<render::MeshItem> items;
    const float nan = std::nanf("");
    const render::ImpostorInstance records[] = {
        {{1, 0, 0}, 0.0f, 1.0f, {0, 0, 0}},          {{-2, 0, 3}, 90.0f, 2.0f, {2, 3, 0.5f}},
        {{nan, 0, 0}, 0.0f, 1.0f, {1, 1, 0}},         // skipped
        {{4, 1, 0}, 0.0f, 1.0f, {99, -5, 3}},         // frames and blend clamped to the atlas
        {{5, 0, 0}, 0.0f, 1.0f, {1.9f, 2.9f, 0.5f}},  // a fractional frame is floored: a card shows one sheet
    };
    renderer.append_cards(items, proto, draws, use, cam, records, 5);
    REQUIRE(items.size() == 4);
    CHECK(draws.size() == 1);  // one atlas, one camera: the cards share a draw
    for (const render::MeshItem& it : items) {
        CHECK(it.impostor == items[0].impostor);
        CHECK(it.sortKey == items[0].sortKey);
        CHECK(it.entity == owner);
    }
    // the centre and the radius of the card (the atlas's radius is 1)
    CHECK(items[0].terrainNode[0] == doctest::Approx(1.0f));
    CHECK(items[0].terrainNode[3] == doctest::Approx(1.0f));
    CHECK(items[1].terrainNode[0] == doctest::Approx(-2.0f));
    CHECK(items[1].terrainNode[2] == doctest::Approx(3.0f));
    CHECK(items[1].terrainNode[3] == doctest::Approx(2.0f));  // scaled
    // what each shows
    CHECK(items[0].terrainNode[8] == 0.0f);
    CHECK(items[1].terrainNode[8] == 2.0f);
    CHECK(items[1].terrainNode[9] == 3.0f);
    CHECK(items[1].terrainNode[10] == doctest::Approx(0.5f));
    CHECK(items[2].terrainNode[8] == 3.0f);
    CHECK(items[2].terrainNode[9] == 0.0f);
    CHECK(items[2].terrainNode[10] == 1.0f);
    CHECK(items[3].terrainNode[8] == 1.0f);
    CHECK(items[3].terrainNode[9] == 2.0f);
    CHECK(items[3].terrainNode[10] == doctest::Approx(0.5f));
    // the one the turn of 90 degrees about y is the model's frame: the rotation world -> model is not the identity
    CHECK(std::fabs(items[1].terrainNode[5]) > 0.5f);
    CHECK(std::fabs(items[0].terrainNode[5]) < 1e-4f);
    // no records, nothing appended
    renderer.append_cards(items, proto, draws, use, cam, nullptr, 0);
    CHECK(items.size() == 4);
    renderer.destroy();
    g.renderer.clear_asset_cache();
}
