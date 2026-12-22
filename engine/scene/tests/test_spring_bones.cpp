// SpringBones and SpringBones2D: the components register with their fields, defaults and doc strings, and the scene format keeps
// the runtime state out of the file. The step and the systems come with the packages that implement them.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <cstring>
#include <filesystem>
#include <memory>
#include <string>

#include "fa/core/fs.h"
#include "fa/core/reflect.h"
#include "fa/scene/animation.h"
#include "fa/scene/components.h"
#include "fa/scene/model_doc.h"
#include "fa/scene/rig_doc.h"
#include "fa/scene/rig_fit.h"
#include "fa/scene/rig_glb.h"
#include "fa/scene/serialize.h"
#include "fa/scene/spring_bones.h"
#include "fa/scene/world.h"

using namespace fa;

namespace {
const FieldInfo* field_of(const TypeInfo& t, const std::string& name) {
    for (const FieldInfo& f : t.fields)
        if (f.name == name) return &f;
    return nullptr;
}
}  // namespace

TEST_CASE("spring bones: both components are registered, every field has a doc string") {
    ensure_builtin_components();
    const std::vector<std::pair<const char*, std::vector<std::string>>> expected = {
        {"SpringBones", {"enabled", "stiffness", "damping", "gravity", "sceneWind", "chains", "colliders", "status"}},
        {"SpringBones2D", {"enabled", "root", "stiffness", "damping", "gravity", "sceneWind", "colliders", "status"}},
    };
    for (const auto& [type, fields] : expected) {
        const TypeInfo* t = TypeRegistry::global().find(type);
        REQUIRE_MESSAGE(t != nullptr, type);
        CHECK_FALSE(t->doc.empty());
        CHECK(t->fields.size() == fields.size());  // nothing reflected that is not listed (the runtime state is not)
        for (const std::string& name : fields) {
            const FieldInfo* f = field_of(*t, name);
            const std::string label = std::string(type) + "." + name;
            REQUIRE_MESSAGE(f != nullptr, label);
            CHECK_MESSAGE(!f->doc.empty(), label);
        }
        const FieldInfo* status = field_of(*t, "status");
        REQUIRE(status != nullptr);
        CHECK_FALSE(status->serialized);
        CHECK(status->readOnly);
    }
}

TEST_CASE("spring bones: defaults, ranges and adding one to an entity") {
    ensure_builtin_components();
    const SpringBones d;
    CHECK(d.enabled);
    CHECK(d.stiffness == doctest::Approx(0.5f));
    CHECK(d.damping == doctest::Approx(0.2f));
    CHECK(d.gravity.y == doctest::Approx(-9.8f));
    CHECK(d.chains.is_array());
    CHECK(d.chains.empty());
    CHECK(d.colliders.empty());
    const SpringBones2D d2;
    CHECK(d2.gravity.y == doctest::Approx(-980.0f));
    CHECK(d2.root.empty());

    const TypeInfo* t = TypeRegistry::global().find("SpringBones");
    REQUIRE(t != nullptr);
    const FieldInfo* stiffness = field_of(*t, "stiffness");
    REQUIRE(stiffness != nullptr);
    CHECK(stiffness->minValue == doctest::Approx(0.0f));
    CHECK(stiffness->maxValue == doctest::Approx(1.0f));

    World w;
    Entity e = w.create("hero");
    w.add<SpringBones>(e);
    REQUIRE(w.has<SpringBones>(e));
    w.get<SpringBones>(e)->stiffness = 0.8f;
    CHECK(w.get<SpringBones>(e)->damping == doctest::Approx(0.2f));
}

TEST_CASE("spring bones: the step puts a fresh chain on the animated pose, the systems are callable") {
    SpringChainState state;
    SpringChainInput in;
    in.root = {0, 1, 0};
    in.rest = {{0, 0.9f, 0}, {0, 0.8f, 0}};
    in.length = {0.1f, 0.1f};
    step_spring_chain(state, in, 1.0f / 60.0f);
    CHECK(state.started);
    REQUIRE(state.position.size() == 2);
    CHECK(state.position[1].y == doctest::Approx(0.8f));

    World w;
    update_spring_bones(w, 1.0f / 60.0f);
    update_spring_bones2d(w, 1.0f / 60.0f);
}

// ---------------------------------------------------------------------------------------------------- the 3D runtime --
namespace {

const char* kTailModel = R"({"format":"factoria.model/1","nodes":[
  {"op":"box","size":[0.2,0.2,0.4],"position":[0,0.5,0.2],"part":"body"},
  {"op":"box","size":[0.1,0.1,2.0],"position":[0,0.5,-1.0],"part":"tail"}]})";

Json J(const char* text) { return parse_json(text, "test").value(); }

// A baked whole-model tail (a root bone and four chain bones along -Z) kept with the skeleton it was read back into.
struct Tail {
    std::vector<std::uint8_t> glb;
    std::unique_ptr<SkeletonAsset> sk;
    std::vector<int> chain;  // the nodes of the chain bones, first bone first
};

Tail bake_tail() {
    auto doc = parse_model_doc(J(kTailModel), "t.model.json");
    REQUIRE(doc.ok());
    auto built = evaluate_model(*doc);
    REQUIRE(built.ok());
    std::vector<RigIssue> issues;
    auto rd = parse_rig_doc(
        J(R"({"format":"factoria.rig/1","model":"p.model.json","template":"tail","options":{"segments":4}})"),
        "t.rig.json", &issues);
    REQUIRE_MESSAGE(rd.ok(), (rd.ok() ? std::string() : rd.error().to_string()));
    auto fit = fit_rig(*rd, built->data);
    REQUIRE_MESSAGE(fit.ok(), (fit.ok() ? std::string() : fit.error().to_string()));
    auto bytes = rig_to_glb(built->data, *fit, "x.rig.glb");
    REQUIRE(bytes.ok());
    Tail t;
    t.glb = *bytes;
    auto sk = parse_skeleton(t.glb, "x.rig.glb");
    REQUIRE_MESSAGE(sk.ok(), (sk.ok() ? std::string() : sk.error().to_string()));
    t.sk = std::make_unique<SkeletonAsset>(std::move(*sk));
    for (int i : t.sk->order)
        if (t.sk->nodes[std::size_t(i)].chain == "tail") t.chain.push_back(i);
    REQUIRE(t.chain.size() == 4);
    return t;
}

struct TempProject {
    std::filesystem::path dir, old;
    TempProject() {
        old = fs::project_root();
        dir = std::filesystem::temp_directory_path() /
              ("fa_spring_test_" + std::to_string(std::uintptr_t(this) % 100000));
        std::filesystem::remove_all(dir);
        std::filesystem::create_directories(dir);
        fs::set_project_root(dir);
    }
    ~TempProject() {
        fs::set_project_root(old);
        std::error_code ec;
        std::filesystem::remove_all(dir, ec);
    }
};

// A tail model standing in a scene with an Animator (bind pose) and a SpringBones.
struct SpringScene {
    TempProject project;
    Tail tail;
    World world;
    Entity e;
    Animator* a = nullptr;
    SpringBones* sb = nullptr;
    explicit SpringScene(bool withSprings = true) : tail(bake_tail()) {
        ensure_builtin_components();
        REQUIRE(fs::write_bytes("tail.rig.glb", tail.glb.data(), tail.glb.size()));
        e = world.create("hero", "hero");
        world.add<MeshRenderer>(e).mesh = "tail.rig.glb";
        a = &world.add<Animator>(e);
        if (withSprings) sb = &world.add<SpringBones>(e);
    }
    void step(float dt = 1.0f / 60.0f) {
        update_animators(world, dt);
        update_spring_bones(world, dt);
    }
    void run(int steps) {
        for (int i = 0; i < steps; ++i) step();
    }
    // Where the palette puts the head of the nth chain bone.
    Vec3 head(std::size_t nth) const {
        const int node = tail.chain.at(nth);
        const SkelSkin& skin = tail.sk->skins.at(0);
        for (std::size_t j = 0; j < skin.joints.size(); ++j)
            if (skin.joints[j] == node) {
                const Mat4 inv = skin.inverseBind[j].inverse();  // the joint's rest global matrix
                return a->palette.at(j).transform_point(inv.translation());
            }
        FAIL("not a joint");
        return {};
    }
    Vec3 rest_head(std::size_t nth) const {
        const int node = tail.chain.at(nth);
        const SkelSkin& skin = tail.sk->skins.at(0);
        for (std::size_t j = 0; j < skin.joints.size(); ++j)
            if (skin.joints[j] == node) return skin.inverseBind[j].inverse().translation();
        return {};
    }
};

bool same_bits(const std::vector<Mat4>& x, const std::vector<Mat4>& y) {
    return x.size() == y.size() && (x.empty() || std::memcmp(x.data(), y.data(), x.size() * sizeof(Mat4)) == 0);
}

}  // namespace

TEST_CASE("spring bones: a chain with no stiffness sags to hang under gravity and then sleeps") {
    SpringScene s;
    s.sb->stiffness = 0.0f;
    s.sb->damping = 0.3f;
    s.step();
    REQUIRE(s.sb->status.is_array());
    REQUIRE(s.sb->status.size() == 1);
    CHECK(s.sb->status[0]["name"] == "tail");
    CHECK(s.sb->status[0]["bones"] == 4);
    s.run(900);
    // Hanging from the first chain bone: every other head is straight below it, bones keep their length.
    const Vec3 top = s.head(0);
    for (std::size_t k = 1; k < 4; ++k) {
        CHECK(s.head(k).x == doctest::Approx(top.x).epsilon(0.02));
        CHECK(s.head(k).z == doctest::Approx(top.z).epsilon(0.02));
        CHECK(s.head(k).y < s.head(k - 1).y - 0.2f);
        CHECK(length(s.head(k) - s.head(k - 1)) ==
              doctest::Approx(length(s.rest_head(k) - s.rest_head(k - 1))).epsilon(0.01));
    }
    CHECK(s.sb->rt.asleep);
    CHECK(s.sb->status[0]["active"] == false);
    // Asleep: the palette is not rewritten and stays as it was.
    const std::vector<Mat4> before = s.a->palette;
    const std::uint64_t serial = s.a->rt.poseSerial;
    s.run(30);
    CHECK(s.a->rt.poseSerial == serial);
    CHECK(same_bits(before, s.a->palette));
}

TEST_CASE("spring bones: the scene wind bends the chain downwind, a calm scene or sceneWind 0 leaves it as it was") {
    SpringScene calm;
    calm.sb->stiffness = 0.1f;
    calm.run(300);
    SpringScene off;
    off.world.settings().wind = {10.0f, 0.0f, 0.0f};
    off.sb->stiffness = 0.1f;
    off.sb->sceneWind = 0.0f;
    off.run(300);
    CHECK(same_bits(calm.a->palette, off.a->palette));  // the wind is not read: the same bits

    SpringScene windy;
    windy.sb->stiffness = 0.1f;
    windy.world.settings().wind = {10.0f, 0.0f, 0.0f};
    windy.run(300);
    CHECK(windy.head(3).x > calm.head(3).x + 0.02f);  // pushed along +X
    CHECK_FALSE(windy.sb->rt.asleep);                 // a chain in wind never goes to sleep

    // sceneWind scales the push
    SpringScene half;
    half.sb->stiffness = 0.1f;
    half.world.settings().wind = {10.0f, 0.0f, 0.0f};
    half.sb->sceneWind = 0.5f;
    half.run(300);
    const float full = windy.head(3).x - calm.head(3).x;
    const float part = half.head(3).x - calm.head(3).x;
    CHECK(part > 0.0f);
    CHECK(part < full);

    // the same wind twice gives the same chain, gusts included (they come from the engine clock)
    SpringScene g1, g2;
    for (SpringScene* sc : {&g1, &g2}) {
        sc->world.settings().wind = {6.0f, 0.0f, 2.0f};
        sc->world.settings().windGust = 0.6f;
        for (int i = 0; i < 120; ++i) {
            sc->step();
            sc->world.advance_clock(1.0 / 60.0);
        }
    }
    CHECK(same_bits(g1.a->palette, g2.a->palette));
}

TEST_CASE("spring bones: a sleeping chain wakes when the scene wind starts, and sleeps again when it stops") {
    SpringScene s;
    s.sb->stiffness = 0.0f;
    s.sb->damping = 0.3f;
    s.run(900);
    REQUIRE(s.sb->rt.asleep);
    const Vec3 hung = s.head(3);
    s.world.settings().wind = {10.0f, 0.0f, 0.0f};
    s.run(5);
    CHECK_FALSE(s.sb->rt.asleep);
    CHECK(s.sb->status[0]["active"] == true);
    s.run(300);
    CHECK(s.head(3).x > hung.x + 0.05f);  // it was blown aside
    s.world.settings().wind = {0.0f, 0.0f, 0.0f};
    s.run(1500);
    CHECK(s.sb->rt.asleep);  // the wind is gone: it hangs again and goes to sleep
    CHECK(std::fabs(s.head(3).x - hung.x) < 0.02f);
}

TEST_CASE("spring bones: an Animator copies its solved pose only for an entity with SpringBones") {
    SpringScene without(false);
    without.run(3);
    CHECK(without.a->rt.solvedPose.rotation.empty());  // nobody reads it: no copy
    CHECK_FALSE(without.a->rt.needsSolvedPose);
    SpringScene with;
    with.run(3);
    CHECK(with.a->rt.solvedPose.rotation.size() == with.a->rt.skeleton->nodes.size());
    CHECK(with.a->rt.needsSolvedPose);
    // springs added later (a still clip is not rebuilt, so the copy stays empty) start from the animated pose all the same
    without.sb = &without.world.add<SpringBones>(without.e);
    without.run(3);
    CHECK(without.sb->rt.started);
}

TEST_CASE("spring bones: a reset Animator runtime never repeats an old pose serial, so asleep springs wake") {
    SpringScene s;
    s.run(1500);
    REQUIRE(s.sb->rt.asleep);
    const std::uint64_t old = s.a->rt.poseSerial;
    REQUIRE(s.sb->rt.serial == old);
    const std::vector<Mat4> before = s.a->palette;
    // the runtime starts again (a reload, the component added again): the counter does not restart from zero
    s.a->rt = AnimatorRuntime{};
    s.a->palette.clear();
    s.step();
    CHECK(s.a->rt.poseSerial != old);
    CHECK(s.a->rt.poseSerial > old);
    CHECK(s.sb->rt.serial == s.a->rt.poseSerial);  // the springs saw the new write and wrote on top of it
    CHECK(s.a->palette.size() == before.size());
}

TEST_CASE("spring bones: a still clip keeps the palette moving until the chain has settled") {
    SpringScene s;
    s.sb->stiffness = 0.2f;
    s.step();
    const std::vector<Mat4> first = s.a->palette;
    s.step();
    CHECK_FALSE(same_bits(first, s.a->palette));  // the Animator has nothing to redraw, the springs do
    CHECK_FALSE(s.sb->rt.asleep);
    s.run(1200);
    CHECK(s.sb->rt.asleep);
    // The tail sagged below its animated place.
    CHECK(s.head(3).y < s.rest_head(3).y - 0.05f);
}

TEST_CASE("spring bones: moving the entity swings the chain and it settles back") {
    SpringScene s;
    s.sb->stiffness = 0.5f;
    s.sb->gravity = {0, 0, 0};
    s.step();
    s.step();
    float worstLag = 0.0f;
    for (int i = 0; i < 20; ++i) {
        s.world.get<Transform>(s.e)->position.x += 0.08f;
        s.step();
        worstLag =
            std::max(worstLag, std::fabs(s.head(3).x - s.rest_head(3).x));  // the palette is in the model's own space
    }
    CHECK(worstLag > 0.01f);  // the tip trails behind the entity
    s.run(600);
    CHECK(std::fabs(s.head(3).x - s.rest_head(3).x) < 0.005f);
    CHECK(std::fabs(s.head(3).y - s.rest_head(3).y) < 0.005f);
    CHECK(s.sb->rt.asleep);
    // Moving it again wakes the chain.
    s.world.get<Transform>(s.e)->position.x += 0.1f;
    s.step();
    CHECK_FALSE(s.sb->rt.asleep);
}

TEST_CASE("spring bones: a teleport puts the chain on the animated pose instead of whipping it") {
    SpringScene s;
    s.sb->stiffness = 0.3f;
    s.run(5);
    s.world.get<Transform>(s.e)->position = {500.0f, 0.0f, 0.0f};
    s.step();
    for (std::size_t k = 0; k < 4; ++k) CHECK(length(s.head(k) - s.rest_head(k)) < 0.05f);
}

TEST_CASE("spring bones: stiffness 1 follows the animated pose exactly, and so does a disabled component") {
    SpringScene s;
    s.sb->stiffness = 1.0f;
    s.run(10);
    s.world.get<Transform>(s.e)->position.x += 0.4f;
    s.run(3);
    const std::vector<Mat4> clip = skin_palette(*s.a->rt.skeleton, s.a->rt.solvedPose, 0);
    REQUIRE(clip.size() == s.a->palette.size());
    for (std::size_t j = 0; j < clip.size(); ++j)
        for (int i = 0; i < 16; ++i)
            CHECK(s.a->palette[j].m[i] == doctest::Approx(clip[j].m[i]).epsilon(1e-3).scale(1.0));

    s.sb->stiffness = 0.1f;
    s.run(60);
    CHECK_FALSE(same_bits(clip, s.a->palette));
    s.sb->enabled = false;
    s.step();
    CHECK(same_bits(clip, s.a->palette));  // the animated pose is drawn again at once
    CHECK(s.sb->status.empty());
}

TEST_CASE("spring bones: a collider sphere keeps the chain out") {
    // The tail runs along -Z at the height of the body; a ball under it at z = -1.2 whose top is 0.05 above the animated tail.
    const Vec3 ball{0.0f, 0.0f, -1.2f};  // its top (radius 0.55) is 0.05 above the tail at y 0.5
    const float radius = 0.55f;
    auto sink = [&](bool withCollider, float& nearest) {
        SpringScene s;
        s.sb->stiffness = 0.15f;
        if (withCollider) {
            // On the first bone of the tail's skin (the root); its frame is the model's own at rest.
            const SkelSkin& skin = s.tail.sk->skins.at(0);
            const int rootNode = skin.joints.at(0);
            const Vec3 rootHead = skin.inverseBind.at(0).inverse().translation();
            s.sb->colliders = Json::array(
                {Json::object({{"bone", s.tail.sk->nodes[std::size_t(rootNode)].name},
                               {"offset", Json::array({ball.x - rootHead.x, ball.y - rootHead.y, ball.z - rootHead.z})},
                               {"radius", radius}})});
        }
        s.run(600);
        nearest = 1e9f;
        for (std::size_t k = 1; k < 4; ++k) nearest = std::min(nearest, length(s.head(k) - ball));
    };
    float without = 0, with = 0;
    sink(false, without);
    sink(true, with);
    CHECK(without < radius - 0.05f);  // the tail sags into the ball
    CHECK(with > radius - 0.01f);     // and the collider holds it out
}

TEST_CASE("spring bones: the same inputs give the same bits") {
    auto run = [] {
        SpringScene s;
        s.sb->stiffness = 0.35f;
        s.sb->damping = 0.1f;
        for (int i = 0; i < 120; ++i) {
            s.world.get<Transform>(s.e)->position.x = 0.5f * float(i % 17) * 0.1f;
            s.world.get<Transform>(s.e)->rotation.y = float(i % 29);
            s.step();
        }
        return s.a->palette;
    };
    const std::vector<Mat4> x = run(), y = run();
    REQUIRE_FALSE(x.empty());
    CHECK(same_bits(x, y));
}

TEST_CASE("spring bones: the mirrored strands of one chain are two strands that sag on their own") {
    TempProject project;
    ensure_builtin_components();
    auto doc = parse_model_doc(J(R"({"format":"factoria.model/1","nodes":[
      {"op":"box","size":[0.2,0.2,0.4],"position":[0,0.5,0.2],"part":"body"},
      {"op":"box","size":[0.1,0.1,2.0],"position":[0,0.5,-1.0],"part":"tail"},
      {"op":"box","size":[0.6,0.05,0.1],"position":[0.4,0.5,0.2],"part":"fin"}]})"),
                               "t.model.json");
    REQUIRE(doc.ok());
    auto built = evaluate_model(*doc);
    REQUIRE(built.ok());
    std::vector<RigIssue> issues;
    auto rd = parse_rig_doc(J(R"({"format":"factoria.rig/1","model":"p.model.json","template":"tail",
        "options":{"segments":4},"chains":[{"part":"fin","from":"root","segments":1,"mirror":true}]})"),
                            "t.rig.json", &issues);
    REQUIRE_MESSAGE(rd.ok(), (rd.ok() ? std::string() : rd.error().to_string()));
    auto fit = fit_rig(*rd, built->data);
    REQUIRE_MESSAGE(fit.ok(), (fit.ok() ? std::string() : fit.error().to_string()));
    auto bytes = rig_to_glb(built->data, *fit, "x.rig.glb");
    REQUIRE(bytes.ok());
    REQUIRE(fs::write_bytes("fin.rig.glb", bytes->data(), bytes->size()));
    auto sk = parse_skeleton(*bytes, "x.rig.glb");
    REQUIRE(sk.ok());
    int fins = 0, strands = 0;
    for (const SkelNode& n : sk->nodes)
        if (n.chain == "fin") {
            ++fins;
            strands = std::max(strands, n.chainIndex + 1);
        }
    REQUIRE(fins == 2);
    REQUIRE(strands == 2);

    World w;
    Entity e = w.create("fish", "fish");
    w.add<MeshRenderer>(e).mesh = "fin.rig.glb";
    w.add<Animator>(e);
    SpringBones& sb = w.add<SpringBones>(e);
    sb.chains = Json::array({Json::object({{"root", "fin"}, {"stiffness", 0.0}})});
    for (int i = 0; i < 240; ++i) {
        update_animators(w, 1.0f / 60.0f);
        update_spring_bones(w, 1.0f / 60.0f);
    }
    REQUIRE(sb.status.size() == 1);
    CHECK(sb.status[0]["bones"] == 2);
    CHECK(sb.status[0]["active"] == false);  // both fins hung and settled
    CHECK(spring_bones_check(sb.chains, Json::array(), &*sk).empty());
}

namespace {
float distance_to_segment(Vec3 p, Vec3 a, Vec3 b) {
    const Vec3 axis = b - a;
    const float t = clamp(dot(p - a, axis) / length_sq(axis), 0.0f, 1.0f);
    return length(p - (a + axis * t));
}
}  // namespace

TEST_CASE("spring bones: a capsule keeps a chain out along its whole segment") {
    SpringChainInput in;
    in.root = {0.5f, 1, 0};  // well away from the middle of the capsule
    in.rest = {{0.6f, 1, 0}, {0.7f, 1, 0}, {0.8f, 1, 0}};
    in.length = {0.1f, 0.1f, 0.1f};
    in.stiffness = 0.0f;
    in.damping = 0.5f;
    const Vec3 a{-1.0f, 0.72f, 0.01f}, b{1.0f, 0.72f, 0.01f};
    auto closest = [&](const std::vector<SpringColliderShape>& colliders) {
        in.colliders = colliders;
        SpringChainState state;
        for (int i = 0; i < 600; ++i) step_spring_chain(state, in, 1.0f / 60.0f);
        float nearest = 1e9f;
        for (const Vec3& p : state.position) nearest = std::min(nearest, distance_to_segment(p, a, b));
        return nearest;
    };
    CHECK(closest({}) < 0.05f);
    CHECK(closest({{Vec3{0, 0.72f, 0.01f}, 0.1f, {}}}) < 0.05f);  // a sphere at the middle does not reach the chain
    CHECK(closest({{a, 0.1f, b}}) > 0.099f);
}

TEST_CASE("spring bones: a capsule of no length is the sphere, and a particle on the axis leaves across it") {
    SpringChainInput in;
    in.root = {0, 1, 0};
    in.rest = {{0.1f, 1, 0}, {0.2f, 1, 0}};
    in.length = {0.1f, 0.1f};
    in.stiffness = 0.2f;
    const Vec3 c{0.05f, 0.9f, 0};
    SpringChainState sphere, capsule;
    for (int i = 0; i < 100; ++i) {
        in.colliders = {{c, 0.12f, {}}};
        step_spring_chain(sphere, in, 1.0f / 60.0f);
        in.colliders = {{c, 0.12f, c}};
        step_spring_chain(capsule, in, 1.0f / 60.0f);
    }
    REQUIRE(sphere.position.size() == capsule.position.size());
    CHECK(std::memcmp(sphere.position.data(), capsule.position.data(), sphere.position.size() * sizeof(Vec3)) == 0);

    // The chain rests along the capsule's own axis: it is pushed to the side, to the radius.
    in.stiffness = 1.0f;
    in.colliders = {{Vec3{-1, 1, 0}, 0.04f, Vec3{1, 1, 0}}};
    SpringChainState onAxis;
    for (int i = 0; i < 3; ++i) step_spring_chain(onAxis, in, 1.0f / 60.0f);
    for (const Vec3& p : onAxis.position) CHECK(std::hypot(p.y - 1.0f, p.z) == doctest::Approx(0.04f).epsilon(0.01));
}

TEST_CASE("spring bones: capsule colliders follow their bone, checked and drawn from the same fields") {
    SpringScene s;
    const SkelSkin& skin = s.tail.sk->skins.at(0);
    const int rootNode = skin.joints.at(0);
    const std::string rootName = s.tail.sk->nodes[std::size_t(rootNode)].name;
    const Vec3 rootHead = skin.inverseBind.at(0).inverse().translation();
    s.sb->colliders = Json::array({Json::object({{"bone", rootName},
                                                 {"offset", Json::array({0.0, 0.0, 0.0})},
                                                 {"tail", Json::array({0.0, 1.0, 0.0})},
                                                 {"radius", 0.25}}),
                                   Json::object({{"bone", rootName}, {"radius", 0.5}})});
    CHECK(spring_bones_check(Json::array(), s.sb->colliders, s.tail.sk.get()).empty());

    // Not posed yet (the editor): the rest pose.
    s.world.get<Transform>(s.e)->position = {2, 0, 0};
    s.world.get<Transform>(s.e)->scale = {2, 2, 2};
    const std::vector<SpringColliderShape> shapes = spring_bones_world_colliders(s.world, s.e);
    REQUIRE(shapes.size() == 2);
    REQUIRE(shapes[0].tail.has_value());
    CHECK_FALSE(shapes[1].tail.has_value());
    CHECK(shapes[0].radius == doctest::Approx(0.5f));
    CHECK(shapes[0].centre.x == doctest::Approx(2.0f + 2.0f * rootHead.x));
    CHECK(shapes[0].centre.y == doctest::Approx(2.0f * rootHead.y));
    CHECK(shapes[0].tail->y == doctest::Approx(2.0f * rootHead.y + 2.0f));

    // Posed and simulated: the same places.
    s.step();
    REQUIRE(s.sb->rt.worldColliders.size() == 2);
    CHECK(s.sb->rt.worldColliders[0].tail->y == doctest::Approx(shapes[0].tail->y));
    CHECK(spring_bones_world_colliders(s.world, s.e).size() == 2);

    s.sb->colliders = Json::array(
        {Json::object({{"bone", rootName}, {"radius", 0.1}, {"tail", Json::array({0.0, 1.0})}})});
    const auto issues = spring_bones_check(Json::array(), s.sb->colliders, s.tail.sk.get());
    REQUIRE(issues.size() == 1);
    CHECK(issues[0].pointer == "/colliders/0/tail");
    CHECK_FALSE(issues[0].hint.empty());
    CHECK(spring_bones_world_colliders(s.world, s.e).empty());
    CHECK(spring_bones_world_colliders(s.world, s.world.create("bare", "bare")).empty());
}

TEST_CASE("spring bones: chains name chains or bones, with teaching issues for the rest") {
    SpringScene s;
    const SkeletonAsset& sk = *s.tail.sk;
    const std::string firstBone = sk.nodes[std::size_t(s.tail.chain[1])].name;
    // A bone's name starts the chain there: only the bones from it down spring (status counts them).
    s.sb->chains = Json::array({Json::object({{"root", firstBone}, {"stiffness", 0.9}})});
    s.step();
    REQUIRE(s.sb->status.size() == 1);
    CHECK(s.sb->status[0]["bones"] == 3);

    CHECK(spring_bones_check(Json::array(), Json::array(), &sk).empty());
    CHECK(spring_bones_check(s.sb->chains, Json::array(), &sk).empty());
    auto unknown = spring_bones_check(Json::array({Json::object({{"root", "tial"}})}), Json::array(), &sk);
    REQUIRE(unknown.size() == 1);
    CHECK(unknown[0].pointer == "/chains/0/root");
    CHECK(unknown[0].message.find("tial") != std::string::npos);
    CHECK(unknown[0].hint.find("tail") != std::string::npos);
    auto badRange =
        spring_bones_check(Json::array({Json::object({{"root", "tail"}, {"stiffness", 3}})}), Json::array(), nullptr);
    REQUIRE(badRange.size() == 1);
    CHECK(badRange[0].pointer == "/chains/0/stiffness");
    auto noBone =
        spring_bones_check(Json::array(), Json::array({Json::object({{"bone", "hed"}, {"radius", 0.1}})}), &sk);
    REQUIRE(noBone.size() == 1);
    CHECK(noBone[0].pointer == "/colliders/0/bone");
    CHECK_FALSE(noBone[0].hint.empty());
}

TEST_CASE("spring bones: step_spring_chain keeps lengths, sags under gravity and follows at stiffness 1") {
    SpringChainInput in;
    in.root = {0, 1, 0};
    in.rest = {{0.1f, 1, 0}, {0.2f, 1, 0}, {0.3f, 1, 0}};
    in.length = {0.1f, 0.1f, 0.1f};
    in.stiffness = 0.0f;
    in.damping = 0.5f;
    SpringChainState state;
    for (int i = 0; i < 600; ++i) step_spring_chain(state, in, 1.0f / 60.0f);
    CHECK(spring_chain_settled(state));
    CHECK(state.position[2].y == doctest::Approx(0.7f).epsilon(0.01));
    CHECK(length(state.position[1] - state.position[0]) == doctest::Approx(0.1f).epsilon(0.001));

    in.stiffness = 1.0f;
    for (int i = 0; i < 3; ++i) step_spring_chain(state, in, 1.0f / 60.0f);
    CHECK(length(state.position[2] - in.rest[2]) < 1e-4f);

    // A different step length gives the same hang (the pull and the damping are per second, not per step).
    SpringChainState coarse;
    in.stiffness = 0.0f;
    for (int i = 0; i < 300; ++i) step_spring_chain(coarse, in, 1.0f / 30.0f);
    CHECK(coarse.position[2].y == doctest::Approx(0.7f).epsilon(0.02));
}

TEST_CASE("spring_chain_settled: a chain far from the origin that still moves millimetres a step is not settled") {
    SpringChainState st;
    st.started = true;
    st.position = {{1000.0f, 0, 0}, {1000.0f, 1.0f, 0}};
    st.previous = {{1000.0f, 0, 0}, {1000.0f, 1.0f - 0.005f, 0}};  // 5 mm
    CHECK_FALSE(spring_chain_settled(st));
    st.previous = {{1000.0f, 0, 0}, {1000.0f, 1.0f - 6.0e-5f, 0}};  // one ULP at 1000: still
    CHECK(spring_chain_settled(st));
}

TEST_CASE("spring bones: changing a parameter keeps the swinging chain (a slider dragged in the editor)") {
    SpringScene s;
    s.sb->stiffness = 0.0f;
    s.sb->damping = 0.3f;
    s.run(60);
    const Vec3 before = s.head(3);
    CHECK(before.y < s.rest_head(3).y - 0.02f);  // sagging, not yet hanging
    s.sb->damping = 0.25f;
    s.step();
    CHECK(length(s.head(3) - before) < 0.05f);  // not reset to the animated pose
    s.sb->stiffness = 0.05f;
    s.step();
    CHECK(s.head(3).y < s.rest_head(3).y - 0.02f);
}

TEST_CASE("spring bones: deactivating the entity gives the animated pose back") {
    SpringScene s;
    s.sb->stiffness = 0.0f;
    s.run(300);
    CHECK(length(s.head(3) - s.rest_head(3)) > 0.1f);
    s.world.set_active(s.e, false);
    update_spring_bones(s.world, 1.0f / 60.0f);
    for (std::size_t k = 0; k < 4; ++k) CHECK(length(s.head(k) - s.rest_head(k)) < 1e-4f);
}
