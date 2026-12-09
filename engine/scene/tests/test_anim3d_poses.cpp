// Named poses (anim3d_poses.cpp): each pose keys the bones it names, moves them the way its name says on every template it supports,
// refuses the rest with the poses a rig can do, and gives the same keys every time.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <memory>
#include <set>

#include "fa/scene/anim3d.h"
#include "fa/scene/anim3d_poses.h"
#include "fa/scene/model_doc.h"
#include "fa/scene/rig3d.h"
#include "fa/scene/rig_doc.h"
#include "fa/scene/rig_fit.h"
#include "fa/scene/rig_glb.h"
#include "fa/scene/serialize.h"

using namespace fa;

namespace {

Json J(const char* text) { return parse_json(text, "test").value(); }

const char* kPerson = R"({"format":"factoria.model/1","nodes":[
  {"op":"box","size":[0.36,0.2,0.2],"position":[0,0.95,0],"part":"pelvis"},
  {"op":"box","size":[0.4,0.5,0.22],"position":[0,1.3,0],"part":"torso"},
  {"op":"box","size":[0.1,0.1,0.1],"position":[0,1.6,0],"part":"neck"},
  {"op":"box","size":[0.22,0.25,0.22],"position":[0,1.77,0.02],"part":"head"},
  {"op":"box","size":[0.7,0.1,0.1],"position":[0.55,1.5,0],"part":"arm_l"},
  {"op":"box","size":[0.7,0.1,0.1],"position":[-0.55,1.5,0],"part":"arm_r"},
  {"op":"box","size":[0.14,0.9,0.14],"position":[0.11,0.45,0],"part":"leg_l"},
  {"op":"box","size":[0.14,0.9,0.14],"position":[-0.11,0.45,0],"part":"leg_r"}]})";
const char* kDog = R"({"format":"factoria.model/1","nodes":[
  {"op":"box","size":[0.4,0.4,1.0],"position":[0,0.8,0],"part":"body"},
  {"op":"box","size":[0.15,0.3,0.15],"position":[0,1.0,0.6],"part":"neck"},
  {"op":"box","size":[0.25,0.25,0.35],"position":[0,1.1,0.85],"part":"head"},
  {"op":"box","size":[0.08,0.08,0.5],"position":[0,0.85,-0.75],"part":"tail"},
  {"op":"box","size":[0.1,0.6,0.1],"position":[0.15,0.3,0.4],"part":"foreleg_l"},
  {"op":"box","size":[0.1,0.6,0.1],"position":[-0.15,0.3,0.4],"part":"foreleg_r"},
  {"op":"box","size":[0.1,0.6,0.1],"position":[0.15,0.3,-0.4],"part":"hindleg_l"},
  {"op":"box","size":[0.1,0.6,0.1],"position":[-0.15,0.3,-0.4],"part":"hindleg_r"}]})";
const char* kBird = R"({"format":"factoria.model/1","nodes":[
  {"op":"box","size":[0.3,0.3,0.5],"position":[0,0.6,0],"part":"body"},
  {"op":"box","size":[0.1,0.3,0.1],"position":[0,0.85,0.3],"part":"neck"},
  {"op":"box","size":[0.15,0.15,0.15],"position":[0,1.05,0.35],"part":"head"},
  {"op":"box","size":[0.05,0.05,0.12],"position":[0,1.03,0.5],"part":"beak"},
  {"op":"box","size":[0.9,0.04,0.3],"position":[0.6,0.7,0],"part":"wing_l"},
  {"op":"box","size":[0.9,0.04,0.3],"position":[-0.6,0.7,0],"part":"wing_r"},
  {"op":"box","size":[0.15,0.04,0.35],"position":[0,0.6,-0.4],"part":"tail"},
  {"op":"box","size":[0.03,0.4,0.03],"position":[0.07,0.2,0],"part":"leg_l"},
  {"op":"box","size":[0.03,0.4,0.03],"position":[-0.07,0.2,0],"part":"leg_r"}]})";
const char* kTail = R"({"format":"factoria.model/1","nodes":[
  {"op":"box","size":[0.2,0.2,0.4],"position":[0,0.5,0.2],"part":"body"},
  {"op":"box","size":[0.1,0.1,2.0],"position":[0,0.5,-1.0],"part":"tail"}]})";

// The same tail pointing forward (+z) and sideways (+x): the poses turn it about its own axis, not about a fixed one.
const char* kTailForward = R"({"format":"factoria.model/1","nodes":[
  {"op":"box","size":[0.2,0.2,0.4],"position":[0,0.5,-0.2],"part":"body"},
  {"op":"box","size":[0.1,0.1,2.0],"position":[0,0.5,1.0],"part":"tail"}]})";
const char* kTailSide = R"({"format":"factoria.model/1","nodes":[
  {"op":"box","size":[0.4,0.2,0.2],"position":[-0.2,0.5,0],"part":"body"},
  {"op":"box","size":[2.0,0.1,0.1],"position":[1.0,0.5,0],"part":"tail"}]})";

struct Baked {
    std::vector<std::uint8_t> glb;
    std::unique_ptr<SkeletonAsset> sk;
    Rig3D rig;
    int node(const char* name) const {
        const int n = rig.find(name);
        REQUIRE_MESSAGE(n >= 0, name);
        return n;
    }
};

std::shared_ptr<Baked> bake(const char* model, const char* tmpl, const char* options = "{}") {
    auto doc = parse_model_doc(J(model), "t.model.json");
    REQUIRE(doc.ok());
    auto b = evaluate_model(*doc);
    REQUIRE(b.ok());
    std::string text = std::string(R"({"format":"factoria.rig/1","model":"p.model.json","template":")") + tmpl +
                       R"(","options":)" + options + "}";
    std::vector<RigIssue> issues;
    auto rd = parse_rig_doc(J(text.c_str()), "t.rig.json", &issues);
    REQUIRE_MESSAGE(rd.ok(), (rd.ok() ? std::string() : rd.error().to_string()));
    auto fit = fit_rig(*rd, b->data);
    REQUIRE_MESSAGE(fit.ok(), (fit.ok() ? std::string() : fit.error().to_string()));
    auto bytes = rig_to_glb(b->data, *fit, "x.rig.glb");
    REQUIRE(bytes.ok());
    auto out = std::make_shared<Baked>();
    out->glb = *bytes;
    auto sk = parse_skeleton(out->glb, "x.rig.glb");
    REQUIRE_MESSAGE(sk.ok(), (sk.ok() ? std::string() : sk.error().to_string()));
    out->sk = std::make_unique<SkeletonAsset>(std::move(*sk));
    out->rig = make_rig3d(*out->sk);
    return out;
}

std::shared_ptr<Baked> person() {
    static auto p = bake(kPerson, "humanoid");
    return p;
}
std::shared_ptr<Baked> dog() {
    static auto p = bake(kDog, "quadruped");
    return p;
}
std::shared_ptr<Baked> bird() {
    static auto p = bake(kBird, "bird");
    return p;
}
std::shared_ptr<Baked> tail() {
    static auto p = bake(kTail, "tail", R"({"segments":4})");
    return p;
}

Result<std::vector<NamedPoseKey>> keys_of(const Baked& b, const char* pose, float strength = 1.0f,
                                          bool mirror = false) {
    PoseOptions o;
    o.strength = strength;
    o.mirror = mirror;
    return named_pose_keys(b.rig, pose, o);
}

std::set<std::string> bones_of(const std::vector<NamedPoseKey>& keys) {
    std::set<std::string> out;
    for (const NamedPoseKey& k : keys) out.insert(k.bone);
    return out;
}

// The model-space heads of every bone with the keys applied to the rest pose.
PoseFrame posed(const Baked& b, const std::vector<NamedPoseKey>& keys) {
    Pose pose = b.rig.rest;
    for (const NamedPoseKey& k : keys) {
        const std::size_t n = std::size_t(b.node(k.bone.c_str()));
        if (k.channel == Anim3DChannel::Rotation)
            pose.rotation[n] = b.rig.rest.rotation[n] * Quat::from_euler_deg({k.value[0], k.value[1], k.value[2]});
        else
            pose.translation[n] = b.rig.rest.translation[n] + Vec3{k.value[0], k.value[1], k.value[2]};
    }
    return pose_frame(*b.sk, pose);
}

Vec3 head_of(const Baked& b, const PoseFrame& f, const char* bone) { return f.pos[std::size_t(b.node(bone))]; }

}  // namespace

TEST_CASE("the catalog lists every pose with a doc and its templates") {
    const Json cat = named_pose_catalog();
    std::set<std::string> names;
    for (const Json& p : cat) {
        names.insert(p["name"].get<std::string>());
        CHECK_FALSE(p["doc"].get<std::string>().empty());
        CHECK(p.contains("templates"));
    }
    for (const char* n : {"head_down", "head_up", "look_left", "look_right", "arm_up", "arms_up", "arm_forward",
                          "reach_forward", "crouch", "lean_forward", "lean_back", "jaw_open", "tail_up", "tail_down",
                          "wings_open", "wings_folded", "bite_ready", "rest"})
        CHECK(names.count(n) == 1);
}

TEST_CASE("every pose moves the bones it names, the way its name says, and nothing else") {
    const Baked& hu = *person();
    const PoseFrame rest = pose_frame(*hu.sk, hu.rig.rest);

    auto head_down = keys_of(hu, "head_down");
    REQUIRE(head_down.ok());
    CHECK(bones_of(*head_down) == std::set<std::string>{"neck", "head"});
    CHECK(head_of(hu, posed(hu, *head_down), "head").z > head_of(hu, rest, "head").z + 0.01f);
    auto head_up = keys_of(hu, "head_up");
    REQUIRE(head_up.ok());
    CHECK(head_of(hu, posed(hu, *head_up), "head").z < head_of(hu, rest, "head").z);

    auto left = keys_of(hu, "look_left");
    auto right = keys_of(hu, "look_right");
    REQUIRE(left.ok());
    REQUIRE(right.ok());
    // the head turns about its own joint; its yaw has opposite signs
    float yawL = 0, yawR = 0;
    for (const auto& k : *left) yawL += k.value[1];
    for (const auto& k : *right) yawR += k.value[1];
    CHECK(yawL > 10.0f);
    CHECK(yawR < -10.0f);

    auto up = keys_of(hu, "arms_up");
    REQUIRE(up.ok());
    const PoseFrame upFrame = posed(hu, *up);
    for (const char* hand : {"hand_l", "hand_r"}) CHECK(head_of(hu, upFrame, hand).y > head_of(hu, rest, "head").y);
    for (const auto& k : *up)
        CHECK((k.bone.find("arm") != std::string::npos || k.bone.find("hand") != std::string::npos));

    auto one = keys_of(hu, "arm_up");
    auto oneR = keys_of(hu, "arm_up", 1.0f, true);
    REQUIRE(one.ok());
    REQUIRE(oneR.ok());
    for (const auto& k : *one) CHECK(k.bone.back() == 'l');
    for (const auto& k : *oneR) CHECK(k.bone.back() == 'r');
    CHECK(head_of(hu, posed(hu, *one), "hand_l").y > head_of(hu, rest, "hand_l").y + 0.3f);

    auto fwd = keys_of(hu, "arm_forward");
    REQUIRE(fwd.ok());
    CHECK(head_of(hu, posed(hu, *fwd), "hand_l").z > head_of(hu, rest, "hand_l").z + 0.3f);

    auto lean = keys_of(hu, "lean_forward");
    auto back = keys_of(hu, "lean_back");
    REQUIRE(lean.ok());
    REQUIRE(back.ok());
    CHECK(head_of(hu, posed(hu, *lean), "head").z > head_of(hu, rest, "head").z);
    CHECK(head_of(hu, posed(hu, *back), "head").z < head_of(hu, rest, "head").z);

    auto reach = keys_of(hu, "reach_forward");
    REQUIRE(reach.ok());
    CHECK(head_of(hu, posed(hu, *reach), "hand_r").z > head_of(hu, rest, "hand_r").z + 0.3f);
}

TEST_CASE("a crouch lowers the body with the feet staying where they were, on every legged template") {
    for (const auto& b : {person(), dog(), bird()}) {
        auto crouch = keys_of(*b, "crouch");
        REQUIRE(crouch.ok());
        const PoseFrame rest = pose_frame(*b->sk, b->rig.rest);
        const PoseFrame down = posed(*b, *crouch);
        const int root = b->node("root");
        CHECK(down.pos[std::size_t(root)].y < rest.pos[std::size_t(root)].y - 0.03f);
        for (const char* foot : {"foot_l", "foot_r"})
            if (b->rig.find(foot) >= 0) CHECK(length(head_of(*b, down, foot) - head_of(*b, rest, foot)) < 0.03f);
        bool translated = false;
        for (const auto& k : *crouch)
            translated = translated || (k.channel == Anim3DChannel::Translation && k.bone == "root");
        CHECK(translated);
    }
}

TEST_CASE("the quadruped, bird and tail poses") {
    const Baked& d = *dog();
    const PoseFrame rest = pose_frame(*d.sk, d.rig.rest);
    auto bite = keys_of(d, "bite_ready");
    REQUIRE(bite.ok());
    const PoseFrame biteFrame = posed(d, *bite);
    CHECK(head_of(d, biteFrame, "head").y < head_of(d, rest, "head").y - 0.02f);
    CHECK(head_of(d, biteFrame, "head").z > head_of(d, rest, "head").z);

    const Baked& t = *tail();
    auto tailUp = keys_of(t, "tail_up");
    auto tailDown = keys_of(t, "tail_down");
    REQUIRE(tailUp.ok());
    REQUIRE(tailDown.ok());
    const PoseFrame tr = pose_frame(*t.sk, t.rig.rest);
    const int last = t.rig.chain("tail").back();
    CHECK(posed(t, *tailUp).pos[std::size_t(last)].y > tr.pos[std::size_t(last)].y + 0.05f);
    CHECK(posed(t, *tailDown).pos[std::size_t(last)].y < tr.pos[std::size_t(last)].y - 0.05f);

    const Baked& bd = *bird();
    const PoseFrame br = pose_frame(*bd.sk, bd.rig.rest);
    auto open = keys_of(bd, "wings_open");
    auto folded = keys_of(bd, "wings_folded");
    REQUIRE(open.ok());
    REQUIRE(folded.ok());
    const int wingTip =
        bd.rig.chain("hand", "l").empty() ? bd.rig.chain("arm_lower", "l").back() : bd.rig.chain("hand", "l").back();
    CHECK(std::fabs(posed(bd, *open).pos[std::size_t(wingTip)].x) >=
          std::fabs(posed(bd, *folded).pos[std::size_t(wingTip)].x));
    CHECK(std::fabs(posed(bd, *folded).pos[std::size_t(wingTip)].x) <=
          std::fabs(br.pos[std::size_t(wingTip)].x) + 1e-3f);

    auto rest_keys = keys_of(d, "rest");
    REQUIRE(rest_keys.ok());
    CHECK(rest_keys->size() == d.rig.bones.size());
    for (const auto& k : *rest_keys)
        CHECK(std::fabs(k.value[0]) + std::fabs(k.value[1]) + std::fabs(k.value[2]) < 1e-3f);
}

TEST_CASE("strength scales a pose, and the same call gives the same keys") {
    const Baked& hu = *person();
    auto zero = keys_of(hu, "arms_up", 0.0f);
    REQUIRE(zero.ok());
    CHECK_FALSE(zero->empty());
    for (const auto& k : *zero) CHECK(std::fabs(k.value[0]) + std::fabs(k.value[1]) + std::fabs(k.value[2]) < 1e-2f);
    auto a = keys_of(hu, "crouch");
    auto b = keys_of(hu, "crouch");
    REQUIRE(a.ok());
    REQUIRE(b.ok());
    REQUIRE(a->size() == b->size());
    for (std::size_t i = 0; i < a->size(); ++i) {
        CHECK((*a)[i].bone == (*b)[i].bone);
        for (int c = 0; c < 3; ++c) CHECK((*a)[i].value[c] == (*b)[i].value[c]);
    }
    auto tooMuch = keys_of(hu, "crouch", 2.0f);
    REQUIRE_FALSE(tooMuch.ok());
    CHECK(tooMuch.error().message.find("strength") != std::string::npos);
}

TEST_CASE("an unknown pose gets a did-you-mean, a pose the template cannot do names the poses it can") {
    const Baked& hu = *person();
    auto typo = keys_of(hu, "arms_upp");
    REQUIRE_FALSE(typo.ok());
    CHECK(typo.error().hint.find("arms_up") != std::string::npos);

    auto wings = keys_of(hu, "wings_open");
    REQUIRE_FALSE(wings.ok());
    CHECK(wings.error().message.find("bird") != std::string::npos);
    CHECK(wings.error().hint.find("arms_up") != std::string::npos);
    CHECK(wings.error().hint.find("wings_open") == std::string::npos);

    auto armsOnDog = keys_of(*dog(), "arms_up");
    REQUIRE_FALSE(armsOnDog.ok());
    CHECK(armsOnDog.error().hint.find("bite_ready") != std::string::npos);

    auto jaw = keys_of(hu, "jaw_open");
    REQUIRE_FALSE(jaw.ok());
    CHECK(jaw.error().message.find("jaw") != std::string::npos);

    auto noTail = keys_of(hu, "tail_up");
    REQUIRE_FALSE(noTail.ok());
    CHECK(noTail.error().message.find("tail") != std::string::npos);
}

TEST_CASE("tail poses turn the tail about its own axis: a tail that points forward or sideways rises and falls too") {
    for (int which = 0; which < 2; ++which) {
        const auto b = bake(which == 0 ? kTailForward : kTailSide, "tail",
                            which == 0 ? R"({"segments":4,"axis":"+z"})" : R"({"segments":4,"axis":"+x"})");
        const PoseFrame rest = pose_frame(*b->sk, b->rig.rest);
        const std::vector<int> chain = b->rig.chain("tail");
        REQUIRE(chain.size() >= 2);
        const int tip = chain.back();
        auto up = keys_of(*b, "tail_up");
        auto down = keys_of(*b, "tail_down");
        REQUIRE(up.ok());
        REQUIRE(down.ok());
        INFO("tail " << (which == 0 ? "forward" : "sideways"));
        CHECK(b->rig.axis[std::size_t(tip)].z + b->rig.axis[std::size_t(tip)].x > 0.9f);  // not along -z
        CHECK(posed(*b, *up).pos[std::size_t(tip)].y > rest.pos[std::size_t(tip)].y + 0.05f);
        CHECK(posed(*b, *down).pos[std::size_t(tip)].y < rest.pos[std::size_t(tip)].y - 0.05f);
        // the bones keep their lengths: it is a turn, not a stretch
        const PoseFrame turned = posed(*b, *up);
        for (std::size_t i = 1; i < chain.size(); ++i)
            CHECK(length(turned.pos[std::size_t(chain[i])] - turned.pos[std::size_t(chain[i - 1])]) ==
                  doctest::Approx(length(rest.pos[std::size_t(chain[i])] - rest.pos[std::size_t(chain[i - 1])]))
                      .epsilon(1e-3));
    }
}

TEST_CASE("a crouch of the quadruped keeps the four feet where they were") {
    const Baked& d = *dog();
    auto crouch = keys_of(d, "crouch");
    REQUIRE(crouch.ok());
    const PoseFrame rest = pose_frame(*d.sk, d.rig.rest);
    const PoseFrame down = posed(d, *crouch);
    int feet = 0;
    for (const char* role : {"foot", "hand"})
        for (const char* side : {"l", "r"}) {
            const std::vector<int> chain = d.rig.chain(role, side);
            if (chain.empty()) continue;
            ++feet;
            const std::size_t n = std::size_t(chain.back());
            INFO(role << " " << side);
            CHECK(length(down.pos[n] - rest.pos[n]) < 0.03f);
        }
    CHECK(feet == 4);
    const int root = d.node("root");
    CHECK(down.pos[std::size_t(root)].y < rest.pos[std::size_t(root)].y - 0.03f);
}

TEST_CASE("wings of a bird whose wings are open at rest: folded folds them, open keeps them out") {
    const Baked& bd = *bird();
    const PoseFrame rest = pose_frame(*bd.sk, bd.rig.rest);
    const std::vector<int> wing =
        bd.rig.chain("hand", "l").empty() ? bd.rig.chain("arm_lower", "l") : bd.rig.chain("hand", "l");
    REQUIRE_FALSE(wing.empty());
    const std::size_t tip = std::size_t(wing.back());
    auto open = keys_of(bd, "wings_open");
    auto folded = keys_of(bd, "wings_folded");
    REQUIRE(open.ok());
    REQUIRE(folded.ok());
    CHECK(std::fabs(posed(bd, *folded).pos[tip].x) < std::fabs(rest.pos[tip].x) - 0.15f);  // folded in clearly
    CHECK(std::fabs(posed(bd, *open).pos[tip].x) > std::fabs(rest.pos[tip].x) - 0.1f);     // open stays out
    CHECK(std::fabs(posed(bd, *open).pos[tip].x) > std::fabs(posed(bd, *folded).pos[tip].x) + 0.15f);
}

TEST_CASE("strength above 1 goes on for the angle poses and stops at 1 for the arm and wing poses") {
    const Baked& hu = *person();
    const PoseFrame rest = pose_frame(*hu.sk, hu.rig.rest);
    // head_down is an angle: 1.5 tips the head further than 1
    const float z1 = head_of(hu, posed(hu, *keys_of(hu, "head_down", 1.0f)), "head").z;
    const float z15 = head_of(hu, posed(hu, *keys_of(hu, "head_down", 1.5f)), "head").z;
    CHECK(z15 > z1 + 0.005f);
    CHECK(z1 > head_of(hu, rest, "head").z);
    // arms_up points the arms at a direction: they are there at 1, and at 1.5 too
    const PoseFrame a1 = posed(hu, *keys_of(hu, "arms_up", 1.0f)), a15 = posed(hu, *keys_of(hu, "arms_up", 1.5f));
    for (const char* hand : {"hand_l", "hand_r"}) CHECK(length(head_of(hu, a15, hand) - head_of(hu, a1, hand)) < 1e-3f);
    const Baked& bd = *bird();
    const PoseFrame w1 = posed(bd, *keys_of(bd, "wings_folded", 1.0f)),
                    w15 = posed(bd, *keys_of(bd, "wings_folded", 1.5f));
    for (const char* wing : {"hand_l", "arm_lower_l"})
        if (bd.rig.find(wing) >= 0) CHECK(length(head_of(bd, w15, wing) - head_of(bd, w1, wing)) < 1e-3f);
}
