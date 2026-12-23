#include <doctest.h>

#include <cmath>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/scene/animation.h"
#include "fa/scene/bone_attachment.h"
#include "fa/scene/components.h"
#include "fa/scene/interpolation.h"
#include "fa/scene/serialize.h"
#include "fa/scene/world.h"
#include "fa_test_paths.h"

using namespace fa;

namespace {

// engine/render/tests/data/skinned_two_bone.gltf: bones Root and Tip (at y = 1). Clip Bend turns Tip 0 -> 90 degrees about Z
// over 1 s, so a point 1 above the Tip is at (-sin a, 1 + cos a, 0).
const char* kModel = "engine/render/tests/data/skinned_two_bone.gltf";

struct Fixture {
    Fixture() {
        old = fs::project_root();
        fs::set_project_root(FA_REPO_ROOT);
        ensure_builtin_components();
    }
    ~Fixture() { fs::set_project_root(old); }
    std::filesystem::path old;
};

bool near(Vec3 a, Vec3 b, float eps = 1e-4f) { return length(a - b) < eps; }

Vec3 bent_tip(float degrees) {  // the point 1 above the Tip once Bend turned it
    const float a = radians(degrees);
    return {-std::sin(a), 1.0f + std::cos(a), 0.0f};
}

struct Scene {
    World world;
    Entity hero, sword;
    Scene() {
        hero = world.create("hero", "hero");
        world.add<MeshRenderer>(hero).mesh = kModel;
        world.add<Animator>(hero);
        sword = world.create("sword", "sword");
        world.set_parent(sword, hero, false);
        BoneAttachment& a = world.add<BoneAttachment>(sword);
        a.bone = "Tip";
        a.offset = {0.0f, 1.0f, 0.0f};
    }
    BoneAttachment& attachment(Entity e) { return *world.get<BoneAttachment>(e); }
    void step(float dt = 0.25f) {
        prepare_bone_attachments(world);
        update_animators(world, dt);
        update_bone_attachments(world);
    }
    Vec3 at(Entity e) { return world.world_position(e); }
};

}  // namespace

TEST_CASE("bone attachment: a thing on a bone follows the clip and the model, and its Transform is never written") {
    Fixture fx;
    Scene s;
    s.world.get<Animator>(s.hero)->clip = "Bend";
    s.step(0.5f);
    CHECK(near(s.at(s.sword), bent_tip(45.0f)));
    CHECK(near(s.world.get<Transform>(s.sword)->position, {0, 0, 0}));
    CHECK(s.world.transform_parent(s.sword) == s.hero);

    // The target moves, turns and grows: the matrix read next has it, with no further step.
    Transform& t = *s.world.get<Transform>(s.hero);
    t.position = {3, 0, 0};
    t.scale = {2, 2, 2};
    CHECK(near(s.at(s.sword), Vec3{3, 0, 0} + bent_tip(45.0f) * 2.0f));
    CHECK(near(s.world.drawn_matrix(s.sword).translation(), s.at(s.sword)));

    // A child of the sword goes with it.
    const Entity gem = s.world.create("gem", "gem");
    s.world.set_parent(gem, s.sword, false);
    s.world.get<Transform>(gem)->position = {0, 0, 1};
    CHECK(near(s.at(gem), s.at(s.sword) + Vec3{0, 0, 2}));
    s.step(0.25f);
    CHECK(near(s.at(s.sword), Vec3{3, 0, 0} + bent_tip(67.5f) * 2.0f));
    CHECK(near(s.at(gem), s.at(s.sword) + Vec3{0, 0, 2}));
}

TEST_CASE("bone attachment: a cross-fade moves what hangs from the bone with the blended pose") {
    Fixture fx;
    Scene s;
    s.world.get<Animator>(s.hero)->clip = "Bend";
    s.world.get<Animator>(s.hero)->loop = false;
    s.step(1.0f);
    CHECK(near(s.at(s.sword), bent_tip(90.0f)));
    REQUIRE(animator_play(s.world, s.hero, "Spline", 1.0f).ok());
    s.step(0.5f);
    const Animator& an = *s.world.get<Animator>(s.hero);
    const Vec3 expected = skin_palette(*an.rt.skeleton, an.rt.pose, 0)[1].transform_point({0, 2, 0});
    CHECK_FALSE(near(expected, bent_tip(90.0f), 0.01f));
    CHECK(near(s.at(s.sword), expected));
}

TEST_CASE("bone attachment: rotation, scale and inheritScale") {
    Fixture fx;
    Scene s;
    BoneAttachment& a = s.attachment(s.sword);
    a.rotation = {0, 0, 90};
    a.scale = {3, 1, 1};
    s.world.get<Transform>(s.hero)->scale = {2, 2, 2};
    s.step();
    Mat4 m = s.world.world_matrix(s.sword);
    CHECK(near(m.translation(), {0, 4, 0}));
    CHECK(near(m.transform_point({1, 0, 0}), {0, 10, 0}));  // x turned up, scaled 3 by the attachment and 2 by the hero
    a.inheritScale = false;
    s.step();
    m = s.world.world_matrix(s.sword);
    CHECK(near(m.translation(), {0, 4, 0}));  // the place keeps the scale of the model
    CHECK(near(m.transform_point({1, 0, 0}), {0, 7, 0}));
    CHECK(near(m.transform_point({0, 1, 0}), {-1, 4, 0}));
}

TEST_CASE("bone attachment: an explicit target, a chain in one step, and a destroyed target") {
    Fixture fx;
    Scene s;
    s.world.get<Animator>(s.hero)->clip = "Bend";
    // Out of the hierarchy, by entity: a shield on the sword's place, and a pet that hangs from a second model.
    const Entity other = s.world.create("other", "other");
    s.world.add<MeshRenderer>(other).mesh = kModel;
    s.world.get<Transform>(other)->position = {10, 0, 0};
    BoneAttachment& onOther = s.world.add<BoneAttachment>(other);  // the model itself hangs from the hero
    onOther.target = s.hero;
    onOther.bone = "Tip";
    const Entity pet = s.world.create("pet", "pet");
    BoneAttachment& onPet = s.world.add<BoneAttachment>(pet);  // made after what it hangs from
    onPet.target = other;
    onPet.bone = "Tip";
    s.step(0.5f);
    const Mat4 tip = s.world.world_matrix(other);
    CHECK(near(tip.translation(), {0, 1, 0}));
    CHECK(near(s.at(pet), tip.transform_point({0, 1, 0})));

    s.world.destroy(s.hero);  // takes the sword (a child) with it
    s.world.flush();
    s.step();
    CHECK(near(s.at(other), {10, 0, 0}));  // back at its own Transform
    CHECK(near(s.at(pet), {10, 1, 0}));
    CHECK(s.world.bone_frame(other) == nullptr);
    CHECK(s.attachment(other).rt.warned.find("gone") != std::string::npos);
}

TEST_CASE("bone attachment: a missing bone teaches, once, and the entity stays at its parent") {
    Fixture fx;
    Scene s;
    s.world.get<Transform>(s.sword)->position = {0, 0, 2};
    s.attachment(s.sword).bone = "Tipp";
    s.step();
    CHECK(near(s.at(s.sword), {0, 0, 2}));
    CHECK(s.world.bone_frame(s.sword) == nullptr);
    CHECK(s.attachment(s.sword).rt.warned.find("Tip") != std::string::npos);
    s.attachment(s.sword).bone = "Tip";
    s.step();
    CHECK(near(s.at(s.sword), {0, 2, 0}));
    CHECK(s.attachment(s.sword).rt.warned.empty());
    s.attachment(s.sword).enabled = false;
    s.step();
    CHECK(near(s.at(s.sword), {0, 0, 2}));
    s.attachment(s.sword).enabled = true;
    s.step();
    s.world.remove<BoneAttachment>(s.sword);
    s.step();
    CHECK(near(s.at(s.sword), {0, 0, 2}));
    CHECK(s.world.bone_frame_entities().empty());
}

TEST_CASE("bone attachment: a loop of targets and parents is refused") {
    Fixture fx;
    Scene s;
    const Entity a = s.world.create("a", "a"), b = s.world.create("b", "b");
    for (Entity e : {a, b}) s.world.add<MeshRenderer>(e).mesh = kModel;
    BoneAttachment& onA = s.world.add<BoneAttachment>(a);
    onA.target = b;
    onA.bone = "Tip";
    BoneAttachment& onB = s.world.add<BoneAttachment>(b);
    onB.target = a;
    onB.bone = "Tip";
    s.step();
    s.step();
    // One of the two is attached, the other is refused and says why.
    CHECK((s.world.bone_frame(a) != nullptr) != (s.world.bone_frame(b) != nullptr));
    const BoneAttachment& refused = s.world.bone_frame(a) ? s.attachment(b) : s.attachment(a);
    CHECK(refused.rt.warned.find("itself") != std::string::npos);
    // A target that moves under what hangs from it breaks the loop instead of hanging the hierarchy.
    CHECK_FALSE(s.world.check_set_parent(s.hero, s.sword).ok());  // the hierarchy refuses its own loops
    const Entity hand = s.world.create("hand", "hand");
    s.world.add<MeshRenderer>(hand).mesh = kModel;
    s.attachment(s.sword).target = hand;
    s.step();
    REQUIRE(s.world.bone_frame(s.sword));
    s.world.set_parent(hand, s.sword, false);
    CHECK(s.world.bone_frame(s.sword) == nullptr);
    CHECK(near(s.at(hand), {0, 0, 0}));
}

TEST_CASE("bone attachment: saving keeps the component and the authored Transform, not the composed place") {
    Fixture fx;
    Scene s;
    s.world.get<Transform>(s.sword)->position = {0, 0, 2};
    s.step();
    CHECK(near(s.at(s.sword), {0, 2, 0}));
    const Json saved = save_scene(s.world);
    World other;
    REQUIRE(load_scene(other, saved, "saved").ok());
    const Entity sword = other.find("sword");
    REQUIRE_FALSE(sword.is_null());
    CHECK(near(other.get<Transform>(sword)->position, {0, 0, 2}));
    CHECK(other.get<BoneAttachment>(sword)->bone == "Tip");
    update_animators(other, 0.0f);
    update_bone_attachments(other);
    CHECK(near(other.world_position(sword), {0, 2, 0}));
}

TEST_CASE("bone attachment: a far character builds its pose every step for what hangs from it") {
    Fixture fx;
    Scene s;
    Animator& a = *s.world.get<Animator>(s.hero);
    a.clip = "Bend";
    a.rateByDistance = true;
    s.step(0.25f);       // the first pose is always built
    a.rt.rateEvery = 0;  // as update_animation_rates sets it for a character off screen
    s.step(0.25f);
    CHECK(near(s.at(s.sword), bent_tip(45.0f)));
    CHECK_FALSE(a.rt.palettePending);

    // A script asking where a bone is does the same for a character nothing hangs from.
    s.world.remove<BoneAttachment>(s.sword);
    s.step(0.25f);
    CHECK(a.rt.palettePending);
    const auto m = bone_world_matrix(s.world, s.hero, "Tip");
    REQUIRE(m.ok());
    CHECK(near(m.value().transform_point({0, 1, 0}), bent_tip(67.5f)));
    CHECK_FALSE(a.rt.palettePending);
    const auto bad = bone_world_matrix(s.world, s.hero, "Tap");
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().to_string().find("Tip") != std::string::npos);
}

TEST_CASE("bone attachment: a disabled target takes what hangs from it, parent or not") {
    Fixture fx;
    Scene s;
    const Entity room = s.world.create("room", "room");
    s.world.set_parent(s.hero, room, false);
    s.world.set_parent(s.sword, kNullEntity, false);
    s.attachment(s.sword).target = s.hero;
    const Entity gem = s.world.create("gem", "gem");
    s.world.set_parent(gem, s.sword, false);
    s.step();
    REQUIRE(s.world.bone_frame(s.sword) != nullptr);
    CHECK(s.world.active_in_hierarchy(gem));

    // Read at once, with no step in between: the target, then an ancestor of it.
    for (const Entity off : {s.hero, room}) {
        s.world.set_active(off, false);
        CHECK_FALSE(s.world.active_in_hierarchy(s.sword));
        CHECK_FALSE(s.world.active_in_hierarchy(gem));
        CHECK(s.world.info(s.sword).active);  // its own flag is not written
        s.step();
        CHECK_FALSE(s.world.active_in_hierarchy(s.sword));
        s.world.set_active(off, true);
        CHECK(s.world.active_in_hierarchy(gem));
    }

    // Let go, it is its own again.
    s.attachment(s.sword).enabled = false;
    s.step();
    s.world.set_active(s.hero, false);
    CHECK(s.world.active_in_hierarchy(s.sword));
}

TEST_CASE("bone attachment: a bone scaled to nothing leaves a thing that keeps its own size at that size") {
    Fixture fx;
    Scene s;
    World::BoneFrame f;
    f.target = s.hero;
    f.bone = Mat4::trs({0, 1, 0}, {0, 0, 0}, {0, 0, 0});  // a hand a clip hides
    f.scale = {2, 2, 2};
    f.inheritScale = false;
    REQUIRE(s.world.set_bone_frame(s.sword, f));
    const Mat4 m = s.world.world_matrix(s.sword);
    CHECK(near(m.translation(), {0, 1, 0}));
    CHECK(near(m.transform_point({1, 0, 0}), {2, 1, 0}));
    CHECK(near(m.transform_point({0, 0, 1}), {0, 1, 2}));
}

TEST_CASE("bone attachment: keeping the world while letting go leaves the thing where it was") {
    Fixture fx;
    Scene s;
    s.world.get<Transform>(s.hero)->position = {3, 0, 0};
    s.world.get<Transform>(s.hero)->scale = {2, 2, 2};
    s.attachment(s.sword).rotation = {0, 0, 90};
    s.step();
    const Mat4 held = s.world.world_matrix(s.sword);
    s.attachment(s.sword).enabled = false;
    s.world.set_parent(s.sword, kNullEntity, true);  // no step in between
    CHECK(s.world.bone_frame(s.sword) == nullptr);
    s.step();
    const Mat4 loose = s.world.world_matrix(s.sword);
    CHECK(near(loose.translation(), held.translation()));
    CHECK(near(loose.transform_point({1, 0, 0}), held.transform_point({1, 0, 0})));
    CHECK(near(loose.transform_point({0, 1, 0}), held.transform_point({0, 1, 0})));
}

TEST_CASE("bone attachment: a thing let go inside a step is drawn where it is, not on its way from its old Transform") {
    Fixture fx;
    Scene s;
    s.world.interp().enabled = true;
    s.world.interp().snapDistance = 1000.0f;
    s.world.add<Sprite>(s.sword);
    s.world.get<Transform>(s.hero)->position = {3, 0, 0};
    s.step();
    interp_update(s.world, 1.0, true);
    interp_begin_step(s.world);
    s.attachment(s.sword).enabled = false;
    s.world.set_parent(s.sword, kNullEntity, true);
    interp_update(s.world, 0.5, true);
    const Vec3 real = s.at(s.sword);
    CHECK(real.x > 2.0f);
    CHECK(near(s.world.drawn_matrix(s.sword).translation(), real));
}

TEST_CASE("sockets: parsing, names and places") {
    Fixture fx;
    std::vector<std::string> problems;
    const auto sockets = parse_model_sockets(
        Json::parse(R"([{"name": "grip", "bone": "Tip", "offset": [0, 1, 0], "rotation": [0, 0, 90]},
                        {"name": "grip", "bone": "Root"}, {"name": "x"}, {"name": "y", "bone": "Root", "offset": [1]}])"),
        &problems);
    REQUIRE(sockets.size() == 1);
    CHECK(problems.size() == 3);
    auto sk = load_skeleton(kModel);
    REQUIRE(sk.ok());
    const auto point = find_attach_point(**sk, sockets, "grip");
    REQUIRE(point);
    CHECK(point->node == (*sk)->find_node("Tip"));
    CHECK(near(point->local.transform_point({1, 0, 0}), {0, 2, 0}));
    CHECK_FALSE(find_attach_point(**sk, sockets, "nope"));
    const AttachNames names = attach_names(**sk, sockets);
    CHECK(names.sockets == std::vector<std::string>{"grip"});
    CHECK(names.bones == std::vector<std::string>{"Root", "Tip"});
    CHECK(names.roles.empty());
}
