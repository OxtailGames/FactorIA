// M115.2 on a GPU: the agents of a Crowd drawn in the three tiers (docs/animation/ANIMATION_3D.md, "Many characters of one model"). The tests fill
// Crowd.rt by hand (the simulation is NavCrowd's, another module) and look at what the renderer makes of it: which agents are drawn, in which
// tier, with which pose, and what it counts in RenderStats.
#include "test_util.h"

#include <algorithm>
#include <cmath>
#include <fstream>
#include <iterator>
#include <mutex>
#include <string>
#include <vector>

#include "fa/core/log.h"
#include "fa/scene/anim_bake.h"
#include "fa/scene/crowd_render.h"
#include "fa/scene/impostor.h"
#include "fa/scene/skeleton.h"
#include "renderer_crowd.h"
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

// A playable tree leaves the Crowd component out.
bool crowd_available() {
    ensure_builtin_components();
    return TypeRegistry::global().find("Crowd") != nullptr;
}

void install_rig(const char* source, const char* project) {
    std::ifstream in(std::string(FA_REPO_ROOT) + "/engine/render/tests/data/" + source, std::ios::binary);
    std::string text((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    REQUIRE(!text.empty());
    REQUIRE(fs::write_text(project, text).ok());
}

void add_camera(World& w, Vec3 pos, float pitch = 0.0f) {
    Entity cam = make(w, "cam", pos);
    w.get<Transform>(cam)->rotation = {pitch, 0, 0};
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 60;
    c.clearColor = Color::hex(0x202830);
}

// The set: a camera, a sun and a floor. The agents stand about x in -1.5..1.5.
void add_set(World& w) {
    add_camera(w, {0, 1.0f, 7});
    Entity sun = make(w, "sun", {0, 5, 0});
    w.get<Transform>(sun)->rotation = {-40, 25, 0};
    auto& l = w.add<Light>(sun);
    l.type = LightType::Directional;
    Entity floor = make(w, "floor", {0, -0.01f, 0});
    w.get<Transform>(floor)->scale = {12, 1, 12};
    auto& m = w.add<MeshRenderer>(floor);
    m.mesh = "plane";
    m.color = Color::hex(0x909090);
}

// A Crowd entity: its MeshRenderer is the model of the agents. `clips` names the clips of the model.
Crowd& add_crowd(World& w, const char* name, const std::string& model, bool unlit = false) {
    Entity e = make(w, name, {0, 0, 0});
    auto& m = w.add<MeshRenderer>(e);
    m.mesh = model;
    m.unlit = unlit;
    auto& c = w.add<Crowd>(e);
    c.model = model;
    c.clips = Json::object({{"idle", "Bend"}, {"walk", "Bend"}, {"run", "Bend"}});
    return c;
}

void add_agent(Crowd& c, Vec3 pos, CrowdTier tier, float phase = 0.0f, std::uint32_t clip = 1, float yaw = 0.0f,
               std::uint32_t tint = 0xFFFFFFu) {
    CrowdRuntime& rt = c.rt;
    rt.position.push_back(pos);
    rt.velocity.push_back({0, 0, 0});
    rt.facing.push_back(yaw);
    rt.phase.push_back(phase);
    rt.clipIndex.push_back(clip);
    rt.tint.push_back(tint);
    rt.tier.push_back(tier);
    rt.alive.push_back(1);
}

// The colour of sheet `sheet` of the test atlas: one colour for the whole sheet, so the pixel says which sheet the card drew.
Color sheet_colour(int sheet) {
    return Color{(40.0f + 60.0f * float(sheet)) / 255.0f, (220.0f - 50.0f * float(sheet)) / 255.0f, 90.0f / 255.0f,
                 1.0f};
}

// assets/imp/<name>.impostor.json: `frames` sheets of 3 x 3 frames of 16 pixels (the layout of impostor_layout), a disc of the sheet's colour.
std::string write_atlas(const std::string& name, int frames) {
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
    a.fps = 4.0f;
    a.clip = "walk";
    a.loop = true;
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
            const Color c = sheet_colour(sheet);
            albedo.rgba[at] = std::uint8_t(std::lround(c.r * 255.0f));
            albedo.rgba[at + 1] = std::uint8_t(std::lround(c.g * 255.0f));
            albedo.rgba[at + 2] = std::uint8_t(std::lround(c.b * 255.0f));
            albedo.rgba[at + 3] = std::sqrt(fx * fx + fy * fy) < float(frame) * 0.25f ? 255 : 0;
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

bool near_colour(const Color& a, const Color& b, float tol = 0.07f) {
    return std::fabs(a.r - b.r) < tol && std::fabs(a.g - b.g) < tol && std::fabs(a.b - b.b) < tol;
}

// What a test restores: the renderer is shared by the whole binary.
struct Scope {
    Renderer& r;
    explicit Scope(Renderer& renderer) : r(renderer) {}
    ~Scope() {
        r.set_quality(render::QualityLimits{});
        RendererTestAccess::submit_baked(r, {}, {});
        r.clear_asset_cache();
    }
};

}  // namespace

TEST_CASE("crowd render: two crowds of two models draw both, and a Crowd entity draws no mesh of its own") {
    if (!crowd_available()) return;
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Scope scope(g.renderer);
    install_rig("skinned_two_bone.gltf", "assets/rig.gltf");
    install_rig("skinned_two_bone_uv.gltf", "assets/rig2.gltf");
    auto build = [&](bool a, bool b) {
        auto w = std::make_unique<World>();
        add_set(*w);
        Crowd& ca = add_crowd(*w, "crowdA", "assets/rig.gltf");
        Crowd& cb = add_crowd(*w, "crowdB", "assets/rig2.gltf");
        if (a) {
            add_agent(ca, {-1.2f, 0, 0}, CrowdTier::Baked, 0.2f);
            add_agent(ca, {-0.4f, 0, 0}, CrowdTier::Baked, 0.6f);
        }
        if (b) {
            add_agent(cb, {0.4f, 0, 0}, CrowdTier::Baked, 0.3f);
            add_agent(cb, {1.2f, 0, 0}, CrowdTier::Baked, 0.8f);
        }
        return w;
    };
    ProblemLog log;
    const Image none = g.render(*build(false, false));
    CHECK(g.renderer.stats().meshes == 1);  // the floor: the two Crowd entities drew nothing
    CHECK(g.renderer.stats().crowdBaked == 0);
    const Image onlyA = g.render(*build(true, false));
    CHECK(g.renderer.stats().crowdBaked == 2);
    CHECK(g.renderer.stats().meshes == 3);
    const Image onlyB = g.render(*build(false, true));
    CHECK(g.renderer.stats().crowdBaked == 2);
    const Image both = g.render(*build(true, true));
    const RenderStats& s = g.renderer.stats();
    CHECK(s.crowdBaked == 4);
    CHECK(s.crowdFull == 0);
    CHECK(s.crowdImpostors == 0);
    CHECK(s.crowdDropped == 0);
    CHECK(s.meshes == 5);
    CHECK(s.crowdDrawCalls > 0);
    CHECK(s.crowdDrawCalls <= s.drawCalls);
    CHECK(diff_images(none, onlyA, 2.0f / 255.0f).meanError > 1e-4);
    CHECK(diff_images(none, onlyB, 2.0f / 255.0f).meanError > 1e-4);
    // Each crowd adds its own pixels to the other's.
    CHECK(diff_images(onlyA, both, 2.0f / 255.0f).meanError > 1e-4);
    CHECK(diff_images(onlyB, both, 2.0f / 255.0f).meanError > 1e-4);
    CHECK(log.count("Crowd") == 0);
    // The world is drawn the same twice (the agents are the same items every frame).
    CHECK(diff_images(both, g.render(*build(true, true)), 1.0f / 255.0f).meanError < 1e-5);
}

TEST_CASE("crowd render: the tiers count in RenderStats, a Full agent has the pose of a baked frame, and a card is not "
          "a mesh") {
    if (!crowd_available()) return;
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Scope scope(g.renderer);
    install_rig("skinned_two_bone.gltf", "assets/rig.gltf");
    const std::string atlas = write_atlas("walk4", 4);
    auto sk = load_skeleton("assets/rig.gltf");
    REQUIRE(sk.ok());
    auto baked = bake_named_clip(**sk, "Bend", kBakeDefaultFps, true);
    REQUIRE(baked.ok());
    const int frames = (*baked)->frames;
    REQUIRE(frames > 8);
    // one agent in each tier
    auto world_with = [&](CrowdTier tier, float phase) {
        auto w = std::make_unique<World>();
        add_set(*w);
        Crowd& c = add_crowd(*w, "crowd", "assets/rig.gltf");
        c.impostor = atlas;
        add_agent(c, {0, 0, 0}, tier, phase);
        return w;
    };
    ProblemLog log;
    const float phase = (5.0f + 0.05f) / float(frames);  // inside frame 5 and a twentieth of a frame past its start
    const Image full = g.render(*world_with(CrowdTier::Full, phase));
    CHECK(g.renderer.stats().crowdFull == 1);
    CHECK(g.renderer.stats().crowdBaked == 0);
    const Image bakedImg = g.render(*world_with(CrowdTier::Baked, phase));
    CHECK(g.renderer.stats().crowdBaked == 1);
    CHECK(g.renderer.stats().crowdFull == 0);
    // The same pose to within the twentieth of a frame the baked agent rounds down.
    CHECK(diff_images(full, bakedImg, 3.0f / 255.0f).meanError < 5e-4);
    // ... and a pose that is not the baked frame 0 (the clip moves the bones).
    const Image other = g.render(*world_with(CrowdTier::Baked, 0.5f));
    CHECK(diff_images(full, other, 3.0f / 255.0f).meanError > 5e-4);
    const Image card = g.render(*world_with(CrowdTier::Impostor, phase));
    CHECK(g.renderer.stats().crowdImpostors == 1);
    CHECK(g.renderer.stats().impostors == 1);  // the card is counted as a card, not as a mesh
    CHECK(g.renderer.stats().meshes == 1);     // the floor
    CHECK(diff_images(card, bakedImg, 3.0f / 255.0f).meanError > 1e-5);
    // all three at once
    World w;
    add_set(w);
    Crowd& c = add_crowd(w, "crowd", "assets/rig.gltf");
    c.impostor = atlas;
    add_agent(c, {-1, 0, 0}, CrowdTier::Full, 0.1f);
    add_agent(c, {0, 0, 0}, CrowdTier::Baked, 0.1f);
    add_agent(c, {1, 0, 0}, CrowdTier::Impostor, 0.1f);
    add_agent(c, {2, 0, 0}, CrowdTier::Culled, 0.1f);  // never drawn
    g.render(w);
    const RenderStats& s = g.renderer.stats();
    CHECK(s.crowdFull == 1);
    CHECK(s.crowdBaked == 1);
    CHECK(s.crowdImpostors == 1);
    CHECK(s.crowdDropped == 0);
    CHECK(s.impostors == 1);
    CHECK(s.meshes == 3);  // the floor, the Full agent and the Baked one
    CHECK(log.count("Crowd") == 0);
}

TEST_CASE("crowd render: crowds of skins of 257 and 512 joints draw the picture of the two-joint rig, baked and full "
          "(M119)") {
    if (!crowd_available()) return;
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Scope scope(g.renderer);
    install_rig("skinned_two_bone.gltf", "assets/rig.gltf");
    install_rig("skinned_257_joints.gltf", "assets/rig257.gltf");
    install_rig("skinned_512_joints.gltf", "assets/rig512.gltf");
    // one baked agent and one posed by its own animator, side by side
    auto picture = [&](const char* model, float phase) {
        World w;
        add_set(w);
        Crowd& c = add_crowd(w, "crowd", model);
        add_agent(c, {-1, 0, 0}, CrowdTier::Baked, phase);
        add_agent(c, {1, 0, 0}, CrowdTier::Full, phase);
        Image img = g.render(w);
        CHECK(g.renderer.stats().crowdBaked == 1);
        CHECK(g.renderer.stats().crowdFull == 1);
        return img;
    };
    ProblemLog log;
    const Image two = picture("assets/rig.gltf", 0.2f);
    CHECK(diff_images(two, picture("assets/rig.gltf", 0.5f), 3.0f / 255.0f).meanError >
          5e-4);  // the clip moves the bones
    CHECK(diff_images(two, picture("assets/rig257.gltf", 0.2f), 3.0f / 255.0f).meanError < 2e-4);
    CHECK(diff_images(two, picture("assets/rig512.gltf", 0.2f), 3.0f / 255.0f).meanError < 2e-4);
    CHECK(log.count("Crowd") == 0);
}

TEST_CASE("crowd render: a card shows the frame floor(phase * frames) of an animated atlas, never a blend") {
    if (!crowd_available()) return;
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Scope scope(g.renderer);
    install_rig("skinned_two_bone.gltf", "assets/rig.gltf");
    const std::string atlas = write_atlas("walk4b", 4);
    ProblemLog log;
    struct Moment {
        float phase;
        int sheet;
    };
    // 4 sheets: phase 0.24 is sheet 0 (not a blend with sheet 1), 0.26 sheet 1, 0.999 sheet 3 and 1.25 (a phase wraps) sheet 1.
    for (const Moment m : {Moment{0.0f, 0}, Moment{0.24f, 0}, Moment{0.26f, 1}, Moment{0.74f, 2}, Moment{0.999f, 3},
                           Moment{1.25f, 1}, Moment{-0.1f, 3}}) {
        CAPTURE(m.phase);
        World w;
        add_camera(w, {0, 0, 8});
        Crowd& c = add_crowd(w, "crowd", "assets/rig.gltf", true);
        c.impostor = atlas;
        add_agent(c, {0, 0, 0}, CrowdTier::Impostor, m.phase);
        const Image img = g.render(w);
        REQUIRE(g.renderer.stats().crowdImpostors == 1);
        CHECK(near_colour(img.pixel(160, 90), sheet_colour(m.sheet)));
    }
    CHECK(log.count("Crowd") == 0);
}

TEST_CASE("crowd render: more Full agents than kCrowdMaxFull in view keep the nearest, the rest are drawn baked") {
    if (!crowd_available()) return;
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Scope scope(g.renderer);
    install_rig("skinned_two_bone.gltf", "assets/rig.gltf");
    World w;
    add_set(w);
    Crowd& c = add_crowd(w, "crowd", "assets/rig.gltf");
    const int n = render::kCrowdMaxFull + 40;
    for (int i = 0; i < n; ++i)
        add_agent(c, {float(i % 20) * 0.1f - 1.0f, 0, -float(i / 20) * 0.1f}, CrowdTier::Full, float(i % 7) / 7.0f);
    g.render(w);
    CHECK(g.renderer.stats().crowdFull == render::kCrowdMaxFull);
    CHECK(g.renderer.stats().crowdBaked == 40);
    CHECK(g.renderer.stats().crowdDropped == 0);
    CHECK(g.renderer.stats().meshes == n + 1);
    // an agent outside the view is not posed: it is drawn baked
    World far;
    add_set(far);
    Crowd& fc = add_crowd(far, "crowd", "assets/rig.gltf");
    add_agent(fc, {0, 0, 0}, CrowdTier::Full);
    add_agent(fc, {500, 0, 0}, CrowdTier::Full);
    g.render(far);
    CHECK(g.renderer.stats().crowdFull == 1);
    CHECK(g.renderer.stats().crowdBaked == 1);
}

TEST_CASE("crowd render: QualityLimits.maxCrowdAgents keeps the nearest agents") {
    if (!crowd_available()) return;
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Scope scope(g.renderer);
    install_rig("skinned_two_bone.gltf", "assets/rig.gltf");
    // agents at distances 1..6 from a camera at z = 7 (x spread so they do not hide each other), the order of the list unrelated to the distance
    const float xs[6] = {-1.5f, 1.5f, -0.5f, 0.5f, -1.0f, 1.0f};
    const float zs[6] = {0.0f, -5.0f, -2.0f, -3.0f, -1.0f, -4.0f};
    auto world_with = [&](const std::vector<int>& which) {
        auto w = std::make_unique<World>();
        add_set(*w);
        Crowd& c = add_crowd(*w, "crowd", "assets/rig.gltf");
        for (int i : which) add_agent(c, {xs[i], 0, -zs[i] * 0.0f + zs[i]}, CrowdTier::Baked, 0.3f);
        return w;
    };
    const Image all3 = g.render(*world_with({0, 2, 4}));  // the nearest three: z 0, -2, -1
    render::QualityLimits q;
    q.maxCrowdAgents = 3;
    g.renderer.set_quality(q);
    const Image capped = g.render(*world_with({0, 1, 2, 3, 4, 5}));
    CHECK(g.renderer.stats().crowdBaked == 3);
    CHECK(g.renderer.stats().crowdDropped == 3);
    CHECK(diff_images(all3, capped, 1.0f / 255.0f).meanError < 1e-5);
    // The cap is a count: the same cut again, and no cut when it is not reached.
    q.maxCrowdAgents = 6;
    g.renderer.set_quality(q);
    g.render(*world_with({0, 1, 2, 3, 4, 5}));
    CHECK(g.renderer.stats().crowdBaked == 6);
    CHECK(g.renderer.stats().crowdDropped == 0);
}

TEST_CASE("crowd render: a Crowd that cannot be drawn says why once and draws none of its agents") {
    if (!crowd_available()) return;
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Scope scope(g.renderer);
    install_rig("skinned_two_bone.gltf", "assets/rig.gltf");
    ProblemLog log;
    {  // no MeshRenderer on the Crowd entity
        World w;
        add_set(w);
        Entity e = make(w, "bare", {0, 0, 0});
        Crowd& c = w.add<Crowd>(e);
        c.model = "assets/rig.gltf";
        c.clips = Json::object({{"walk", "Bend"}});
        add_agent(c, {0, 0, 0}, CrowdTier::Baked);
        add_agent(c, {1, 0, 0}, CrowdTier::Baked);
        g.render(w);
        g.render(w);
        CHECK(g.renderer.stats().crowdDropped == 2);
        CHECK(g.renderer.stats().crowdBaked == 0);
        CHECK(log.count("has no MeshRenderer") == 1);
    }
    {  // a clip the model does not have: the message lists the model's clips and suggests the near name
        World w;
        add_set(w);
        Crowd& c = add_crowd(w, "crowd", "assets/rig.gltf");
        c.clips = Json::object({{"walk", "Bnd"}});
        add_agent(c, {0, 0, 0}, CrowdTier::Baked);
        g.render(w);
        g.render(w);
        CHECK(g.renderer.stats().crowdDropped == 1);
        CHECK(log.count("'Bnd'") == 1);
        CHECK(log.count("Bend") >= 1);
        // The message names the key the user wrote (walk), not the slot that was filled from it first (idle)
        CHECK(log.count("Crowd.clips.walk 'Bnd'") == 1);
        CHECK(log.count("Crowd.clips.idle") == 0);
    }
    {  // no model
        World w;
        add_set(w);
        Crowd& c = add_crowd(w, "crowd", "assets/rig.gltf");
        c.model.clear();
        add_agent(c, {0, 0, 0}, CrowdTier::Baked);
        g.render(w);
        CHECK(g.renderer.stats().crowdDropped == 1);
        CHECK(log.count("Crowd.model is empty") == 1);
    }
    {  // the baked clip over QualityLimits.bakedAnimationTexels
        render::QualityLimits q;
        q.bakedAnimationTexels = 30;  // the clip was baked above under no budget: the cached bake is checked too
        g.renderer.set_quality(q);
        World w;
        add_set(w);
        Crowd& c = add_crowd(w, "crowd", "assets/rig.gltf");
        add_agent(c, {0, 0, 0}, CrowdTier::Baked);
        g.render(w);
        g.render(w);
        CHECK(g.renderer.stats().crowdDropped == 1);
        CHECK(log.count("bakedAnimationTexels") == 1);
    }
}

TEST_CASE("crowd render: a far agent of a Crowd with no atlas is drawn baked, and a bad atlas says so once") {
    if (!crowd_available()) return;
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Scope scope(g.renderer);
    install_rig("skinned_two_bone.gltf", "assets/rig.gltf");
    ProblemLog log;
    World w;
    add_set(w);
    Crowd& c = add_crowd(w, "crowd", "assets/rig.gltf");
    add_agent(c, {0, 0, 0}, CrowdTier::Impostor);
    g.render(w);
    CHECK(g.renderer.stats().crowdBaked == 1);
    CHECK(g.renderer.stats().crowdImpostors == 0);
    CHECK(g.renderer.stats().impostors == 0);
    c.impostor = "assets/imp/missing.impostor.json";
    g.render(w);
    g.render(w);
    CHECK(g.renderer.stats().crowdBaked == 1);
    CHECK(g.renderer.stats().crowdImpostors == 0);
    CHECK(log.count("Crowd.impostor") == 1);
}

TEST_CASE("crowd render: the tint of an agent is multiplied into its colour") {
    if (!crowd_available()) return;
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Scope scope(g.renderer);
    install_rig("skinned_two_bone.gltf", "assets/rig.gltf");
    auto world_with = [&](std::uint32_t tint) {
        auto w = std::make_unique<World>();
        add_set(*w);
        Crowd& c = add_crowd(*w, "crowd", "assets/rig.gltf");
        add_agent(c, {0, 0, 0}, CrowdTier::Baked, 0.2f, 1, 0.0f, tint);
        return w;
    };
    const Image white = g.render(*world_with(0xFFFFFFu));
    const Image red = g.render(*world_with(0xFF2020u));
    CHECK(diff_images(white, red, 2.0f / 255.0f).meanError > 1e-4);
    // a Full agent is tinted the same way
    auto full_with = [&](std::uint32_t tint) {
        auto w = std::make_unique<World>();
        add_set(*w);
        Crowd& c = add_crowd(*w, "crowd", "assets/rig.gltf");
        add_agent(c, {0, 0, 0}, CrowdTier::Full, 0.2f, 1, 0.0f, tint);
        return w;
    };
    const Image fullWhite = g.render(*full_with(0xFFFFFFu));
    const Image fullRed = g.render(*full_with(0xFF2020u));
    CHECK(diff_images(fullWhite, fullRed, 2.0f / 255.0f).meanError > 1e-4);
}

TEST_CASE("crowd render: the MeshRenderer.tint of the Crowd entity is multiplied by the tint of each agent, in the "
          "baked and the live tier") {
    if (!crowd_available()) return;
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Scope scope(g.renderer);
    install_rig("skinned_two_bone.gltf", "assets/rig.gltf");
    auto world_with = [&](CrowdTier tier, Color meshTint, std::uint32_t agentTint) {
        auto w = std::make_unique<World>();
        add_set(*w);
        Crowd& c = add_crowd(*w, "crowd", "assets/rig.gltf");
        w->get<MeshRenderer>(w->find("crowd"))->tint = meshTint;
        add_agent(c, {0, 0, 0}, tier, 0.2f, 1, 0.0f, agentTint);
        return w;
    };
    const Color red{1, 0, 0, 1};
    for (const CrowdTier tier : {CrowdTier::Baked, CrowdTier::Full}) {
        CAPTURE(int(tier));
        const Image plain = g.render(*world_with(tier, Color{1, 1, 1, 1}, 0xFFFFFFu));
        const Image tinted = g.render(*world_with(tier, red, 0xFFFFFFu));
        CHECK(diff_images(plain, tinted, 2.0f / 255.0f).meanError > 1e-4);
        // red times an agent tint with no red leaves nothing of the agent's colour: it is not the same picture as the agent's tint alone
        const Image agentOnly = g.render(*world_with(tier, Color{1, 1, 1, 1}, 0x00FF00u));
        const Image both = g.render(*world_with(tier, red, 0x00FF00u));
        CHECK(diff_images(agentOnly, both, 2.0f / 255.0f).meanError > 1e-4);
        CHECK(diff_images(tinted, both, 2.0f / 255.0f).meanError > 1e-4);
    }
}

TEST_CASE("crowd render: a camera that does not draw the Crowd entity says nothing and drops nothing, and a Crowd with "
          "no MeshRenderer still warns") {
    if (!crowd_available()) return;
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Scope scope(g.renderer);
    install_rig("skinned_two_bone.gltf", "assets/rig.gltf");
    ProblemLog log;
    World w;
    add_set(w);
    Crowd& c = add_crowd(w, "crowd", "assets/rig.gltf");
    w.info(w.find("crowd")).tags = {"npc"};
    add_agent(c, {0, 0, 0}, CrowdTier::Baked);
    add_agent(c, {1, 0, 0}, CrowdTier::Baked);
    Camera* cam = w.get<Camera>(w.find("cam"));
    REQUIRE(cam);
    cam->hideTags = Json::array({"npc"});
    g.render(w);
    g.render(w);
    CHECK(g.renderer.stats().crowdBaked == 0);
    CHECK(g.renderer.stats().crowdDropped == 0);
    CHECK(log.count("has no MeshRenderer") == 0);
    // the camera that draws it again sees the agents
    cam->hideTags = Json::array();
    g.render(w);
    CHECK(g.renderer.stats().crowdBaked == 2);
    CHECK(g.renderer.stats().crowdDropped == 0);
    CHECK(log.count("Crowd") == 0);
    // an entity that has no MeshRenderer at all is still reported (once), and its agents are dropped
    World bare;
    add_set(bare);
    for (int i = 0; i < 4; ++i)
        make(bare, "pad",
             {0, 0, 0});  // the renderer says each warning once per entity: not the place of the test above
    Entity e = make(bare, "bare", {0, 0, 0});
    Crowd& bc = bare.add<Crowd>(e);
    bc.model = "assets/rig.gltf";
    bc.clips = Json::object({{"walk", "Bend"}});
    add_agent(bc, {0, 0, 0}, CrowdTier::Baked);
    g.render(bare);
    CHECK(g.renderer.stats().crowdDropped == 1);
    CHECK(log.count("has no MeshRenderer") == 1);
}

TEST_CASE("crowd render: a Crowd that is gone frees its model and its baked clips, the others keep theirs") {
    if (!crowd_available()) return;
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Scope scope(g.renderer);
    install_rig("skinned_two_bone.gltf", "assets/rig.gltf");
    install_rig("skinned_two_bone_uv.gltf", "assets/rig2.gltf");
    World w;
    add_set(w);
    Crowd& a = add_crowd(w, "crowdA", "assets/rig.gltf");
    Crowd& b = add_crowd(w, "crowdB", "assets/rig2.gltf");
    add_agent(a, {-1, 0, 0}, CrowdTier::Baked, 0.2f);
    add_agent(b, {1, 0, 0}, CrowdTier::Baked, 0.4f);
    g.render(w);
    CHECK(g.renderer.stats().crowdBaked == 2);
    CHECK(RendererTestAccess::baked_probe(g.renderer).models == 2);
    CHECK(RendererTestAccess::baked_probe(g.renderer).bakedClips == 2);
    // crowdA goes: its model at once, its clip once the frames that showed it have expired (kBakedKeepFrames)
    w.destroy(w.find("crowdA"));
    w.flush();
    for (int i = 0; i < 12; ++i) g.render(w);
    CHECK(g.renderer.stats().crowdBaked == 1);
    CHECK(RendererTestAccess::baked_probe(g.renderer).models == 1);
    CHECK(RendererTestAccess::baked_probe(g.renderer).bakedClips == 1);
    // the last one goes: a world with no Crowd keeps nothing
    w.destroy(w.find("crowdB"));
    w.flush();
    for (int i = 0; i < 12; ++i) g.render(w);
    CHECK(g.renderer.stats().crowdBaked == 0);
    CHECK(RendererTestAccess::baked_probe(g.renderer).models == 0);
    CHECK(RendererTestAccess::baked_probe(g.renderer).bakedClips == 0);
}

TEST_CASE("crowd render: maxCrowdAgents keeps the agent that comes first in the list when distances are equal") {
    if (!crowd_available()) return;
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Scope scope(g.renderer);
    install_rig("skinned_two_bone.gltf", "assets/rig.gltf");
    // two agents at exactly the same distance from the camera (x = -1 and x = +1, the camera on x = 0)
    auto world_with = [&](const std::vector<float>& xs) {
        auto w = std::make_unique<World>();
        add_set(*w);
        Crowd& c = add_crowd(*w, "crowd", "assets/rig.gltf");
        for (float x : xs) add_agent(c, {x, 0, 0}, CrowdTier::Baked, 0.3f);
        return w;
    };
    const Image onlyLeft = g.render(*world_with({-1.0f}));
    const Image onlyRight = g.render(*world_with({1.0f}));
    CHECK(diff_images(onlyLeft, onlyRight, 1.0f / 255.0f).meanError > 1e-4);
    render::QualityLimits q;
    q.maxCrowdAgents = 1;
    g.renderer.set_quality(q);
    const Image leftFirst = g.render(*world_with({-1.0f, 1.0f}));
    CHECK(g.renderer.stats().crowdBaked == 1);
    CHECK(g.renderer.stats().crowdDropped == 1);
    CHECK(diff_images(onlyLeft, leftFirst, 1.0f / 255.0f).meanError < 1e-5);
    const Image rightFirst = g.render(*world_with({1.0f, -1.0f}));
    CHECK(diff_images(onlyRight, rightFirst, 1.0f / 255.0f).meanError < 1e-5);
}

TEST_CASE("crowd render: the tint of an agent reaches its impostor card") {
    if (!crowd_available()) return;
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Scope scope(g.renderer);
    install_rig("skinned_two_bone.gltf", "assets/rig.gltf");
    const std::string atlas = write_atlas("walk4tint", 4);
    ProblemLog log;
    auto card_with = [&](std::uint32_t tint) {
        World w;
        add_camera(w, {0, 0, 8});
        Crowd& c = add_crowd(w, "crowd", "assets/rig.gltf", true);
        c.impostor = atlas;
        add_agent(c, {0, 0, 0}, CrowdTier::Impostor, 0.0f, 1, 0.0f, tint);
        const Image img = g.render(w);
        REQUIRE(g.renderer.stats().crowdImpostors == 1);
        return img.pixel(160, 90);
    };
    const Color plain = card_with(0xFFFFFFu);
    CHECK(near_colour(plain, sheet_colour(0)));  // white = the atlas's own colour
    const Color red = card_with(0xFF2020u);
    // the green and blue channels are cut to an eighth, the red one stays
    CHECK(red.g < plain.g * 0.6f);
    CHECK(red.r > plain.r * 0.8f);
    const Color green = card_with(0x00FF00u);
    CHECK(green.r < plain.r * 0.3f);
    CHECK(green.g > plain.g * 0.8f);
    CHECK(log.count("Crowd") == 0);
}
