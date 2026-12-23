// BoneConstraints: roll, aim and rotation against hand-computed rotations, the order they are solved in (among themselves,
// after IK3D, before SpringBones), hostile `constraints` and the cost of many of them.
#include <doctest.h>

#include <chrono>
#include <cmath>
#include <initializer_list>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/features.h"
#include "fa/core/log.h"
#include "fa/core/reflect.h"
#include "fa/scene/animation.h"
#include "fa/scene/bone_attachment.h"
#include "fa/scene/bone_constraints.h"
#include "fa/scene/components.h"
#include "fa/scene/face.h"
#include "fa/scene/ik3d.h"
#include "fa/scene/spring_bones.h"
#include "fa/scene/state_hash.h"
#include "fa/scene/world.h"

using namespace fa;

namespace {

constexpr float kStep = 1.0f / 60.0f;

struct Bone {
    const char* name;
    int parent;
    Vec3 at{};
    Quat rest{};
};

std::shared_ptr<SkeletonAsset> skeleton(std::initializer_list<Bone> bones) {
    auto sk = std::make_shared<SkeletonAsset>();
    for (const Bone& b : bones) {
        SkelNode n;
        n.name = b.name;
        n.parent = b.parent;
        n.translation = b.at;
        n.rotation = b.rest;
        sk->order.push_back(int(sk->nodes.size()));
        sk->nodes.push_back(n);
    }
    SkelSkin skin;
    for (std::size_t i = 0; i < sk->nodes.size(); ++i) {
        skin.joints.push_back(int(i));
        skin.inverseBind.push_back(Mat4{});
    }
    sk->skins.push_back(skin);
    return sk;
}

// root > arm > forearm > {twist, hand > finger}; head > {eye_l, eye_r}; a marker under the root.
std::shared_ptr<SkeletonAsset> body() {
    return skeleton({{"root", -1},
                     {"arm", 0, {0, 1, 0}},
                     {"forearm", 1, {1, 0, 0}},
                     {"twist", 2, {0.5f, 0, 0}},
                     {"hand", 2, {1, 0, 0}},
                     {"finger", 4, {0.2f, 0, 0}},
                     {"head", 0, {0, 2, 0}},
                     {"eye_l", 6, {0.1f, 0, 0}},
                     {"eye_r", 6, {-0.1f, 0, 0}},
                     {"marker", 0, {0, 2, 2}}});
}
enum { kRoot, kArm, kForearm, kTwist, kHand, kFinger, kHead, kEyeL, kEyeR, kMarker };

Quat about(Vec3 axis, float deg) { return Quat::axis_angle_deg(axis, deg); }

bool same(Quat a, Quat b, float tolerance = 1e-4f) {
    return std::fabs(dot(normalize(a), normalize(b))) > 1.0f - tolerance;
}

struct Model {
    World world;
    Entity e;
    std::shared_ptr<SkeletonAsset> sk;

    Model(std::shared_ptr<SkeletonAsset> model, const std::string& constraints) : sk(std::move(model)) {
        ensure_builtin_components();
        e = world.create("hero", "hero");
        Animator& a = world.add<Animator>(e);
        a.rt.skeleton = sk;
        a.rt.pose = rest_pose(*sk);
        animator_apply_pose(a, a.rt.pose);
        world.add<BoneConstraints>(e).constraints = parse_json(constraints, "test").value();
    }
    Animator& an() { return *world.get<Animator>(e); }
    BoneConstraints& bc() { return *world.get<BoneConstraints>(e); }
    // What a clip does: poses a bone and draws the model again.
    void pose(int node, Quat q) {
        an().rt.pose.rotation[std::size_t(node)] = q;
        an().rt.solvedPose = Pose{};
        animator_apply_pose(an(), an().rt.pose);
    }
    void step() { update_bone_constraints(world); }
    // The rotation of a bone as the model is drawn.
    Quat drawn(int node) {
        const Pose* p = animator_final_pose(world, e);
        REQUIRE(p != nullptr);
        return p->rotation[std::size_t(node)];
    }
};

#define NEEDS_3D()                                                                                                     \
    if (!player_features().has(Feature::Mesh3D)) return  // the playable player has no 3D skeleton

}  // namespace

TEST_CASE("bone constraints: roll takes the twist of the source about the axis, not its swing") {
    NEEDS_3D();
    Model m(body(), R"([{"type":"roll","bone":"twist","source":"hand","axis":"x"}])");
    // the hand: 90 degrees about its own X, then bent 30 degrees about Y. Only the 90 is twist.
    m.pose(kHand, about({0, 1, 0}, 30) * about({1, 0, 0}, 90));
    m.step();
    CHECK(same(m.drawn(kTwist), about({1, 0, 0}, 90)));
    CHECK(same(m.drawn(kHand), about({0, 1, 0}, 30) * about({1, 0, 0}, 90)));  // the source is not touched
    // half the weight: half the angle
    m.bc().constraints[0]["weight"] = 0.5;
    m.step();
    CHECK(same(m.drawn(kTwist), about({1, 0, 0}, 45)));
    // the sense of the axis does not matter for a twist
    m.bc().constraints[0]["axis"] = "-x";
    m.step();
    CHECK(same(m.drawn(kTwist), about({1, 0, 0}, 45)));
    // weight 0 keeps the bone's own rotation
    m.bc().constraints[0]["weight"] = 0.0;
    m.pose(kTwist, about({0, 0, 1}, 12));
    m.step();
    CHECK(same(m.drawn(kTwist), about({0, 0, 1}, 12)));
}

TEST_CASE("bone constraints: rotation copies the source's turn since rest, the weight blending from the bone's own") {
    NEEDS_3D();
    Model m(body(), R"([{"type":"rotation","bone":"eye_r","source":"eye_l"}])");
    const Quat q = Quat::from_euler_deg({10, 20, 0});
    m.pose(kEyeL, q);
    m.step();
    CHECK(same(m.drawn(kEyeR), q));
    m.pose(kEyeR, about({0, 1, 0}, -40));  // a clip that poses the constrained bone
    m.bc().constraints[0]["weight"] = 0.25;
    m.step();
    CHECK(same(m.drawn(kEyeR), slerp(about({0, 1, 0}, -40), q, 0.25f)));
}

TEST_CASE("bone constraints: aim turns the axis to the source by the shortest arc, under a turned parent too") {
    NEEDS_3D();
    // the head at (0, 2, 0), the marker 2 ahead of it, then 2 to the side: 45 degrees about Y
    Model m(body(), R"([{"type":"aim","bone":"head","source":"marker","axis":"+z"}])");
    m.step();
    CHECK(same(m.drawn(kHead), Quat{}));
    m.an().rt.pose.translation[kMarker] = {2, 2, 2};
    m.pose(kHead, Quat{});
    m.step();
    CHECK(same(m.drawn(kHead), about({0, 1, 0}, 45)));
    // the parent turned 90 degrees about Y takes the marker (its child) with it: seen from the head nothing changed
    m.pose(kRoot, about({0, 1, 0}, 90));
    m.step();
    CHECK(same(m.drawn(kHead), about({0, 1, 0}, 45)));
    // -z points the other way: from (0,0,-1) to (1,0,1)/sqrt2 is 135 degrees about Y, the short way round
    m.pose(kRoot, Quat{});
    m.bc().constraints[0]["axis"] = "-z";
    m.step();
    CHECK(same(m.drawn(kHead), about({0, 1, 0}, -135)));
    // a direction works like a name
    m.bc().constraints[0]["axis"] = Json::array({0, 0, 2});
    m.bc().constraints[0]["weight"] = 0.5;
    m.step();
    CHECK(same(m.drawn(kHead), about({0, 1, 0}, 22.5f)));
}

TEST_CASE("bone constraints: aim takes the scale of every bone above, not only the parent's") {
    NEEDS_3D();
    // armature (scaled 0.1) > hips > eye; the target hangs from the armature itself.
    Model m(skeleton({{"armature", -1}, {"hips", 0, {0, 10, 0}}, {"eye", 1, {0, 10, 0}}, {"target", 0, {20, 20, 0}}}),
            R"([{"type":"aim","bone":"eye","source":"target","axis":"z"}])");
    m.an().rt.pose.scale[0] = {0.1f, 0.1f, 0.1f};
    m.pose(1, Quat{});
    m.step();
    CHECK(same(m.drawn(2), about({0, 1, 0}, 90)));  // the target stands level with the eye, to its +X
}

TEST_CASE("bone constraints: a rest that is not identity, and a source frame") {
    NEEDS_3D();
    const Quat restBone = about({0, 0, 1}, 90), restSource = about({0, 1, 0}, 30);
    auto sk = skeleton({{"root", -1}, {"a", 0, {1, 0, 0}, restSource}, {"b", 0, {-1, 0, 0}, restBone}});
    Model m(sk, R"([{"type":"rotation","bone":"b","source":"a"}])");
    const Quat turn = about({1, 0, 0}, 50);
    m.pose(1, restSource * turn);
    m.step();
    CHECK(same(m.drawn(2), restBone * turn));
    // the source's turn seen through a frame: 50 degrees about X becomes 50 degrees about Z
    const Quat f = about({0, 1, 0}, -90);
    m.bc().constraints[0]["sourceFrame"] = Json::array({f.x, f.y, f.z, f.w});
    m.step();
    CHECK(same(m.drawn(2), restBone * about({0, 0, 1}, 50)));
    // roll: the turn in the parent's space, expressed in the bone's rest frame. About the root's X axis is about the bone's
    // -Y axis after its 90 degrees about Z.
    Model r(sk, R"([{"type":"roll","bone":"b","source":"a","axis":"y"}])");
    r.pose(1, about({1, 0, 0}, 40) * restSource);
    r.step();
    CHECK(same(r.drawn(2), restBone * about({0, 1, 0}, -40)));
}

TEST_CASE("bone constraints: a chain is solved in dependency order whatever the order of the array") {
    NEEDS_3D();
    Model m(body(), R"([{"type":"rotation","bone":"twist","source":"eye_r"},
                        {"type":"rotation","bone":"eye_r","source":"eye_l"}])");
    const Quat q = about({0, 0, 1}, 33);
    m.pose(kEyeL, q);
    m.step();
    CHECK(same(m.drawn(kEyeR), q));
    CHECK(same(m.drawn(kTwist), q));
    // aim reads positions, so it comes after whatever moves a bone above its source: the finger is under the hand
    Model a(body(), R"([{"type":"aim","bone":"head","source":"finger","axis":"+z"},
                        {"type":"rotation","bone":"hand","source":"eye_l"}])");
    a.pose(kEyeL, about({0, 0, 1}, 90));
    a.step();
    // hand at (2, 1, 0) turned 90 about Z: the finger at (2, 1.2, 0); seen from the head at (0, 2, 0) that is (2, -0.8, 0)
    const Vec3 ahead = a.drawn(kHead).rotate({0, 0, 1});
    const Vec3 want = normalize(Vec3{2, -0.8f, 0});
    CHECK(ahead.x == doctest::Approx(want.x).epsilon(1e-4));
    CHECK(ahead.y == doctest::Approx(want.y).epsilon(1e-4));
    CHECK(std::fabs(ahead.z) < 1e-4f);
}

TEST_CASE("bone constraints: a circle skips the constraint that closes it, and says so") {
    NEEDS_3D();
    Model m(body(), R"([{"type":"rotation","bone":"eye_r","source":"eye_l"},
                        {"type":"rotation","bone":"eye_l","source":"eye_r"},
                        {"type":"rotation","bone":"twist","source":"hand"}])");
    const Quat q = about({0, 1, 0}, 20);
    m.pose(kEyeL, q);
    m.pose(kHand, q);
    m.step();
    CHECK(same(m.drawn(kEyeR), q));
    CHECK(same(m.drawn(kEyeL), q));  // its own: the constraint that would read eye_r is skipped
    CHECK(same(m.drawn(kTwist), q));
    REQUIRE(m.bc().status.size() == 3);
    CHECK(m.bc().status[0]["used"] == true);
    CHECK(m.bc().status[1]["used"] == false);
    CHECK(m.bc().status[1]["problem"].get<std::string>().find("circle") != std::string::npos);
    CHECK(m.bc().status[2]["used"] == true);

    const auto issues = bone_constraints_check(m.bc().constraints, m.sk.get());
    REQUIRE(issues.size() == 1);
    CHECK(issues[0].pointer == "/1");
    // a longer circle through positions: the head aims at the finger, the hand copies the eye, the eye copies the head
    const Json longer = parse_json(R"([{"type":"aim","bone":"arm","source":"eye_l","axis":"x"},
                                       {"type":"rotation","bone":"head","source":"hand"},
                                       {"type":"rotation","bone":"hand","source":"arm"}])",
                                   "test")
                            .value();
    std::vector<BoneConstraint> layout;
    const auto loop = bone_constraints_check(longer, m.sk.get(), &layout);
    REQUIRE(loop.size() == 1);
    CHECK(loop[0].pointer == "/2");
    CHECK(layout.size() == 2);
}

TEST_CASE("bone constraints: they follow what IK3D solved") {
    NEEDS_3D();
    Model m(body(), R"([{"type":"rotation","bone":"eye_r","source":"head"}])");
    IK3D& ik = m.world.add<IK3D>(m.e);
    ik.solvers = parse_json(R"([{"type":"lookAt","bone":"head","target":[2,2,2]}])", "test").value();
    const GroundRaycast none = [](Vec3, Vec3, float, std::int32_t, Entity) -> std::optional<GroundHit> {
        return std::nullopt;
    };
    for (int i = 0; i < 3; ++i) {
        update_ik3d(m.world, kStep, none);
        m.step();
    }
    const Quat head = m.drawn(kHead);
    CHECK_FALSE(same(head, Quat{}, 1e-3f));  // the IK turned it
    CHECK(same(m.drawn(kEyeR), head));
    CHECK(same(m.an().rt.solvedPose.rotation[kEyeR], Quat{}));  // the solved pose itself keeps no constraint
}

namespace {
// root > driver, helper > hair1 > hair2: the hair is a spring chain under the constrained helper.
std::shared_ptr<SkeletonAsset> hair_model() {
    auto sk = skeleton({{"root", -1},
                        {"driver", 0, {1, 0, 0}},
                        {"helper", 0, {0, 2, 0}},
                        {"hair1", 2, {0, -0.3f, 0}},
                        {"hair2", 3, {0, -0.3f, 0}}});
    for (std::size_t n : {std::size_t(3), std::size_t(4)}) {
        sk->nodes[n].chain = "hair";
        sk->nodes[n].axis = {0, -1, 0};
        sk->nodes[n].length = 0.3f;
    }
    return sk;
}
}  // namespace

TEST_CASE("bone constraints: SpringBones start from the constrained pose and still fall asleep") {
    NEEDS_3D();
    Model m(hair_model(), R"([{"type":"rotation","bone":"helper","source":"driver"}])");
    SpringBones& sb = m.world.add<SpringBones>(m.e);
    sb.stiffness = 1.0f;  // rigid: the chain stands where the pose puts it
    sb.gravity = {0, 0, 0};
    const Quat q = about({0, 0, 1}, 90);
    m.pose(1, q);
    for (int i = 0; i < 120; ++i) {
        m.step();
        update_spring_bones(m.world, kStep);
    }
    const Pose* drawn = animator_final_pose(m.world, m.e);
    REQUIRE(drawn != nullptr);
    CHECK(same(drawn->rotation[2], q));  // the springs kept the helper as constrained
    const std::vector<Mat4> want = skin_palette(*m.sk, *drawn, 0);
    CHECK(m.an().palette.at(3).translation().x == doctest::Approx(want[3].translation().x));
    CHECK(m.an().palette.at(3).translation().x == doctest::Approx(0.3f).epsilon(0.01));  // below the helper turned 90

    // Settled: neither writes again.
    REQUIRE(sb.rt.asleep);
    const std::uint64_t serial = m.an().rt.poseSerial;
    for (int i = 0; i < 10; ++i) {
        m.step();
        update_spring_bones(m.world, kStep);
    }
    CHECK(m.an().rt.poseSerial == serial);

    // Disabled: the helper is as the clip left it again, and the chain wakes under it.
    m.bc().enabled = false;
    for (int i = 0; i < 120; ++i) {
        m.step();
        update_spring_bones(m.world, kStep);
    }
    CHECK(same(m.drawn(2), Quat{}));
    CHECK(std::fabs(m.an().palette.at(3).translation().x) < 0.01f);
}

TEST_CASE("bone constraints: a still model whose Face turns its eyes is not written again, nor under SpringBones") {
    NEEDS_3D();
    const char* const constraints = R"([{"type":"roll","bone":"twist","source":"hand","axis":"x"}])";
    for (const bool springs : {false, true}) {
        CAPTURE(springs);
        const std::shared_ptr<SkeletonAsset> sk = body();
        sk->nodes[kMarker].chain = "tail";
        sk->nodes[kMarker].axis = {0, 0, 1};
        sk->nodes[kMarker].length = 0.3f;
        Model m(sk, constraints);
        const Entity target = m.world.create("target", "target");
        m.world.add<Transform>(target).position = {3, 2, 5};
        m.world.add<Face>(m.e).lookAt = target;
        if (springs) {
            SpringBones& sb = m.world.add<SpringBones>(m.e);
            sb.stiffness = 1.0f;
            sb.gravity = {0, 0, 0};
        }
        const auto step = [&] {
            update_face(m.world, kStep, {});
            update_face_eyes(m.world, kStep);
            m.step();
            update_spring_bones(m.world, kStep);
        };
        for (int i = 0; i < 180; ++i) step();
        REQUIRE(m.world.get<Face>(m.e)->rt.eyesDriven);
        if (springs) REQUIRE(m.world.get<SpringBones>(m.e)->rt.asleep);
        const std::uint64_t serial = m.an().rt.poseSerial;
        for (int i = 0; i < 20; ++i) step();
        CHECK(m.an().rt.poseSerial == serial);
        // The eyes are still drawn, and a new pose of the clip gets them and the constraint again.
        CHECK_FALSE(same(m.drawn(kEyeR), Quat{}));
        m.pose(kHand, about({1, 0, 0}, 40));
        step();
        CHECK(same(m.drawn(kTwist), about({1, 0, 0}, 40)));
        CHECK_FALSE(same(m.drawn(kEyeR), Quat{}));
    }
}

TEST_CASE("bone constraints: nothing is carried from step to step, and the pose is given back") {
    NEEDS_3D();
    Model m(body(), R"([{"type":"roll","bone":"twist","source":"hand","axis":"x","weight":0.5}])");
    m.pose(kHand, about({1, 0, 0}, 80));
    m.pose(kTwist, about({1, 0, 0}, 10));
    m.step();
    const Quat first = m.drawn(kTwist);
    CHECK(same(first, about({1, 0, 0}, 45)));
    const std::uint64_t serial = m.an().rt.poseSerial;
    for (int i = 0; i < 20; ++i) m.step();
    CHECK(m.an().rt.poseSerial == serial);  // nothing rewrote the pose, so nothing is solved again
    CHECK(same(m.drawn(kTwist), first));
    const std::string hash = state_hash_hex(world_state_hash(m.world).hash);
    const std::vector<Mat4> palette = m.an().palette;
    m.bc().rt = {};  // what a loaded snapshot has: nothing
    m.bc().status = Json::array();
    m.step();
    CHECK(same(m.drawn(kTwist), first));
    CHECK(state_hash_hex(world_state_hash(m.world).hash) == hash);
    REQUIRE(m.an().palette.size() == palette.size());
    for (std::size_t i = 0; i < palette.size(); ++i)
        for (int k = 0; k < 16; ++k) CHECK(m.an().palette[i].m[k] == palette[i].m[k]);

    const auto plain = [&] { return same(m.drawn(kTwist), about({1, 0, 0}, 10)); };
    m.bc().enabled = false;
    m.step();
    CHECK(plain());
    m.bc().enabled = true;
    m.step();
    CHECK_FALSE(plain());
    m.world.set_active(m.e, false);
    m.step();
    CHECK(plain());
    m.world.set_active(m.e, true);
    m.step();
    m.bc().constraints = Json::array();
    m.step();
    CHECK(plain());
    CHECK(m.bc().status.empty());
}

TEST_CASE("bone constraints: hostile constraints teach and never break") {
    const auto sk = body();
    const auto check = [&](const std::string& text) {
        return bone_constraints_check(parse_json(text, "test").value(), sk.get());
    };
    const auto one = [&](const std::string& entry, const std::string& pointer, const std::string& part) {
        const auto issues = check("[" + entry + "]");
        REQUIRE_MESSAGE(!issues.empty(), entry);
        CHECK_MESSAGE(issues[0].pointer == pointer, entry);
        CHECK_MESSAGE((issues[0].message + " " + issues[0].hint).find(part) != std::string::npos,
                      entry << " -> " << issues[0].message << " " << issues[0].hint);
    };
    CHECK(check("{}").at(0).message.find("array") != std::string::npos);
    CHECK(check("7").size() == 1);
    CHECK(check("[]").empty());
    CHECK(check("null").empty());
    one("3", "/0", "object");
    one("{}", "/0/type", "missing");
    one(R"({"type":"rol"})", "/0/type", "roll");
    one(R"({"type":5})", "/0/type", "unknown");
    one(R"({"type":"rotation","bone":"eye_r","source":"eye_l","axis":"x"})", "/0/axis", "unknown key");
    one(R"({"type":"rotation","bone":"eye_r","source":"eye_l","wieght":1})", "/0/wieght", "weight");
    one(R"({"type":"rotation","source":"eye_l"})", "/0/bone", "missing");
    one(R"({"type":"rotation","bone":[],"source":"eye_l"})", "/0/bone", "name");
    one(R"({"type":"rotation","bone":"eye_rr","source":"eye_l"})", "/0/bone", "eye_r");
    one(R"({"type":"rotation","bone":"eye_r","source":"eye_r"})", "/0/source", "itself");
    one(R"({"type":"roll","bone":"twist","source":"hand"})", "/0/axis", "needs");
    one(R"({"type":"roll","bone":"twist","source":"hand","axis":"w"})", "/0/axis", "direction");
    one(R"({"type":"aim","bone":"twist","source":"hand","axis":[0,0,0]})", "/0/axis", "direction");
    one(R"({"type":"aim","bone":"twist","source":"hand","axis":[1,"a",0]})", "/0/axis", "direction");
    one(R"({"type":"aim","bone":"forearm","source":"finger","axis":"x"})", "/0/source", "hangs from");
    one(R"({"type":"rotation","bone":"eye_r","source":"eye_l","weight":2})", "/0/weight", "0 to 1");
    one(R"({"type":"rotation","bone":"eye_r","source":"eye_l","weight":"1"})", "/0/weight", "0 to 1");
    one(R"({"type":"rotation","bone":"eye_r","source":"eye_l","weight":1e300})", "/0/weight", "0 to 1");
    one(R"({"type":"rotation","bone":"eye_r","source":"eye_l","sourceFrame":[0,0,0,0]})", "/0/sourceFrame", "rotation");
    one(R"({"type":"rotation","bone":"eye_r","source":"eye_l","sourceFrame":[0,0,1]})", "/0/sourceFrame", "rotation");
    const auto twice = check(R"([{"type":"rotation","bone":"eye_r","source":"eye_l"},
                                 {"type":"rotation","bone":"eye_r","source":"hand"}])");
    REQUIRE(twice.size() == 1);
    CHECK(twice[0].pointer == "/1/bone");
    CHECK(twice[0].message.find("constraints/0") != std::string::npos);
    Json many = Json::array();
    for (std::size_t i = 0; i < kMaxBoneConstraints + 50; ++i)
        many.push_back({{"type", "rotation"}, {"bone", "eye_r"}, {"source", "eye_l"}});
    std::vector<BoneConstraint> layout;
    const auto issues = bone_constraints_check(many, sk.get(), &layout);
    CHECK(layout.size() == 1);
    CHECK(issues.size() == kMaxBoneConstraints);  // "too many" and one per repeat that is read
    // without a model only the shape is read, names still tell a repeat
    CHECK(bone_constraints_check(many, nullptr).size() == kMaxBoneConstraints);
    CHECK(bone_constraints_check(parse_json(R"([{"type":"aim","bone":"a","source":"b","axis":"x"}])", "test").value(),
                                 nullptr)
              .empty());

    NEEDS_3D();
    Model m(sk, R"([3, {"type":"rotation","bone":"nobody","source":"eye_l"}])");
    m.step();
    m.bc().constraints = "no";
    m.step();
    CHECK(m.bc().status.empty());
}

TEST_CASE("bone constraints: a wrong entry is said once while another entry is animated") {
    NEEDS_3D();
    Model m(body(), R"([{"type":"roll","bone":"twist","source":"hand","axis":"x"},
                        {"type":"roll","bone":"no such bone","source":"hand","axis":"x"}])");
    const std::uint64_t before = log_last_seq();
    for (int i = 0; i < 10; ++i) {
        m.bc().constraints[0]["weight"] = 0.1 * i;
        m.step();
    }
    int said = 0;
    for (const LogEntry& entry : recent_logs(4096, LogLevel::Warn, before))
        said += entry.message.find("/1/bone") != std::string::npos;
    CHECK(said == 1);
}

TEST_CASE("bone constraints: the component is registered with documented fields") {
    NEEDS_3D();
    ensure_builtin_components();
    const TypeInfo* t = TypeRegistry::global().find("BoneConstraints");
    REQUIRE(t != nullptr);
    CHECK(t->fields.size() == 3);
    for (const FieldInfo& f : t->fields) CHECK_MESSAGE(!f.doc.empty(), f.name);
}

TEST_CASE("bone constraints: 100 models with 10 constraints each") {
    NEEDS_3D();
    ensure_builtin_components();
    // 60 bones: ten arms of six, each with a twist bone that rolls with its hand (ten of the constraints read positions).
    auto sk = std::make_shared<SkeletonAsset>();
    Json constraints = Json::array();
    for (int arm = 0; arm < 10; ++arm) {
        for (int k = 0; k < 6; ++k) {
            SkelNode n;
            n.name = "b" + std::to_string(arm) + "_" + std::to_string(k);
            n.parent = k == 0 ? -1 : int(sk->nodes.size()) - 1;
            n.translation = {0.2f, float(arm), 0};
            sk->order.push_back(int(sk->nodes.size()));
            sk->nodes.push_back(n);
        }
        const std::string a = "b" + std::to_string(arm) + "_";
        constraints.push_back({{"type", arm % 2 ? "aim" : "roll"},
                               {"bone", a + "2"},
                               {"source", a + (arm % 2 ? "0" : "4")},
                               {"axis", "x"}});
    }
    SkelSkin skin;
    for (std::size_t i = 0; i < sk->nodes.size(); ++i) {
        skin.joints.push_back(int(i));
        skin.inverseBind.push_back(Mat4{});
    }
    sk->skins.push_back(skin);
    World world;
    std::vector<Entity> models;
    for (int i = 0; i < 100; ++i) {
        const Entity e = world.create("m", "m" + std::to_string(i));
        Animator& a = world.add<Animator>(e);
        a.rt.skeleton = sk;
        a.rt.pose = rest_pose(*sk);
        world.add<BoneConstraints>(e).constraints = constraints;
        models.push_back(e);
    }
    const auto draw = [&] {  // what the animators do every step
        for (const Entity e : models) {
            Animator& a = *world.get<Animator>(e);
            animator_apply_pose(a, a.rt.pose);
        }
    };
    draw();
    update_bone_constraints(world);  // the layouts
    REQUIRE(world.get<BoneConstraints>(models[0])->rt.layout.size() == 10);
    constexpr int kSteps = 100;
    double solving = 0.0, resting = 0.0;
    for (int i = 0; i < kSteps; ++i) {
        draw();
        const auto t0 = std::chrono::steady_clock::now();
        update_bone_constraints(world);
        const auto t1 = std::chrono::steady_clock::now();
        update_bone_constraints(world);
        const auto t2 = std::chrono::steady_clock::now();
        solving += std::chrono::duration<double, std::milli>(t1 - t0).count();
        resting += std::chrono::duration<double, std::milli>(t2 - t1).count();
    }
    MESSAGE("100 models x 10 constraints (60 bones): " << solving / kSteps
                                                       << " ms a step when the poses changed (palettes "
                                                       << "included), " << resting / kSteps << " ms when they did not");
    CHECK(solving / kSteps < 250.0);  // a safety net, far above the cost
}
