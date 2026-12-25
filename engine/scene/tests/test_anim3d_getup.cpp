// The generated get-up clips: get_up_front and get_up_back (anim3d_gen_getup.cpp).
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <format>
#include <memory>
#include <string>
#include <vector>

#include "fa/scene/anim3d.h"
#include "fa/scene/anim3d_gen.h"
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
// Long arms on short legs: arms 1.0 long on legs 0.55.
const char* kOdd = R"({"format":"factoria.model/1","nodes":[
  {"op":"box","size":[0.36,0.2,0.2],"position":[0,0.6,0],"part":"pelvis"},
  {"op":"box","size":[0.4,0.6,0.22],"position":[0,1.0,0],"part":"torso"},
  {"op":"box","size":[0.1,0.1,0.1],"position":[0,1.35,0],"part":"neck"},
  {"op":"box","size":[0.22,0.25,0.22],"position":[0,1.52,0.02],"part":"head"},
  {"op":"box","size":[1.0,0.1,0.1],"position":[0.7,1.25,0],"part":"arm_l"},
  {"op":"box","size":[1.0,0.1,0.1],"position":[-0.7,1.25,0],"part":"arm_r"},
  {"op":"box","size":[0.14,0.55,0.14],"position":[0.11,0.275,0],"part":"leg_l"},
  {"op":"box","size":[0.14,0.55,0.14],"position":[-0.11,0.275,0],"part":"leg_r"}]})";
// Short arms on a long torso.
const char* kShort = R"({"format":"factoria.model/1","nodes":[
  {"op":"box","size":[0.36,0.2,0.2],"position":[0,0.95,0],"part":"pelvis"},
  {"op":"box","size":[0.4,0.7,0.22],"position":[0,1.4,0],"part":"torso"},
  {"op":"box","size":[0.1,0.1,0.1],"position":[0,1.8,0],"part":"neck"},
  {"op":"box","size":[0.22,0.25,0.22],"position":[0,1.97,0.02],"part":"head"},
  {"op":"box","size":[0.45,0.1,0.1],"position":[0.42,1.7,0],"part":"arm_l"},
  {"op":"box","size":[0.45,0.1,0.1],"position":[-0.42,1.7,0],"part":"arm_r"},
  {"op":"box","size":[0.14,0.9,0.14],"position":[0.11,0.45,0],"part":"leg_l"},
  {"op":"box","size":[0.14,0.9,0.14],"position":[-0.11,0.45,0],"part":"leg_r"}]})";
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
std::shared_ptr<Baked> odd() {
    static auto p = bake(kOdd, "humanoid");
    return p;
}
std::shared_ptr<Baked> shortarms() {
    static auto p = bake(kShort, "humanoid");
    return p;
}

Anim3DClip generate(const Baked& b, const char* kind, const std::string& params = "{}") {
    auto r = generate_anim3d(b.rig, kind, J(params.c_str()));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    return *r;
}

Pose pose_at(const Baked& b, const Anim3DClip& clip, float t) {
    Pose pose = b.rig.rest;
    sample_anim3d(clip, bind_anim3d(clip, *b.sk), *b.sk, t, pose);
    return pose;
}
PoseFrame frame_at(const Baked& b, const Anim3DClip& clip, float t) { return pose_frame(*b.sk, pose_at(b, clip, t)); }

const char* kKinds[] = {"get_up_front", "get_up_back"};

std::vector<std::shared_ptr<Baked>> rigs() { return {person(), odd(), shortarms(), dog(), bird()}; }

}  // namespace

TEST_CASE("anim3d_gen get up: the resting pose is low, on the right side up, and holds still") {
    for (auto bk : rigs())
        for (const char* kind : kKinds) {
            const Baked& b = *bk;
            INFO(kind << " on " << b.rig.templateName << " of height " << b.rig.rest_head(b.node("root")).y);
            const bool front = std::string(kind) == "get_up_front";
            const Anim3DClip clip = generate(b, kind);
            CHECK_FALSE(clip.loop);
            const PoseFrame fr = frame_at(b, clip, 0.0f);
            const std::size_t root = std::size_t(b.node("root"));
            // A bird is as wide as half its height: on its side the hips are half that up.
            CHECK(fr.pos[root].y < (b.rig.templateName == "bird" ? 0.65f : 0.5f) * b.rig.rest_head(b.node("root")).y);
            const Vec3 face = fr.rot[root].rotate(Vec3{0, 0, 1}), side = fr.rot[root].rotate(Vec3{1, 0, 0});
            if (b.rig.templateName == "humanoid")
                CHECK((front ? -face.y : face.y) > 0.9f);
            else
                CHECK((front ? -side.y : side.y) > 0.9f);  // the left side (+X) is down for get_up_front
            const Pose a = pose_at(b, clip, 0.0f), c = pose_at(b, clip, 0.07f);
            for (std::size_t i = 0; i < a.rotation.size(); ++i) {
                CHECK(rotation_angle_deg(a.rotation[i] * c.rotation[i].conjugate()) < 0.05f);
                CHECK(length(a.translation[i] - c.translation[i]) < 1e-4f);
            }
            const Json& at = clip.generated["lyingHips"];
            REQUIRE(at.size() == 3);
            for (int i = 0; i < 3; ++i)
                CHECK(at[std::size_t(i)].get<float>() == doctest::Approx(fr.pos[root][i]).epsilon(1e-3));
        }
}

TEST_CASE("anim3d_gen get up: the rest lasts its 0.12 s at any number of samples a second") {
    for (const char* params : {R"({"fps":8})", R"({"fps":30,"duration":1})", R"({"fps":24,"duration":3.3})"}) {
        INFO(params);
        const Baked& b = *person();
        const Anim3DClip clip = generate(b, "get_up_back", params);
        const Pose a = pose_at(b, clip, 0.0f), c = pose_at(b, clip, 0.119f);
        for (std::size_t i = 0; i < a.rotation.size(); ++i)
            CHECK(rotation_angle_deg(a.rotation[i] * c.rotation[i].conjugate()) < 0.05f);
    }
}

TEST_CASE("anim3d_gen get up: nothing sinks into the ground and no bone snaps") {
    for (auto bk : rigs())
        for (const char* kind : kKinds) {
            const Baked& b = *bk;
            const Anim3DClip clip = generate(b, kind);
            INFO(kind << " on " << b.rig.templateName << " of height " << b.rig.rest_head(b.node("root")).y);
            float lowest = 1e9f, fastest = 0.0f;
            std::string lowBone, fastBone;
            Pose prev = pose_at(b, clip, 0.0f);
            constexpr float kStep = 1.0f / 60.0f;
            for (float t = kStep; t <= clip.duration; t += kStep) {
                const Pose now = pose_at(b, clip, t);
                const PoseFrame fr = pose_frame(*b.sk, now);
                for (int n : b.rig.bones) {
                    if (fr.pos[std::size_t(n)].y < lowest) {
                        lowest = fr.pos[std::size_t(n)].y;
                        lowBone = std::format("{} at {:.2f}", b.sk->nodes[std::size_t(n)].name, t);
                    }
                    const float speed =
                        rotation_angle_deg(now.rotation[std::size_t(n)] * prev.rotation[std::size_t(n)].conjugate()) /
                        kStep;
                    if (speed > fastest) {
                        fastest = speed;
                        fastBone = std::format("{} at {:.2f}", b.sk->nodes[std::size_t(n)].name, t);
                    }
                }
                prev = now;
            }
            INFO("lowest " << lowBone << ", fastest " << fastBone);
            CHECK(lowest > -0.02f);
            // Four turns a second: a paw swung under a dog scrambling up is quick, a joint that flips side between two
            // keys is several times this.
            CHECK(fastest < 1500.0f);
        }
}

TEST_CASE("anim3d_gen get up: planted hands and feet stay where they are") {
    for (auto bk : rigs())
        for (const char* kind : kKinds) {
            const Baked& b = *bk;
            const Anim3DClip clip = generate(b, kind);
            REQUIRE_FALSE(clip.contacts.empty());
            const float height = b.rig.rest_head(b.node("root")).y;
            for (const Anim3DContact& c : clip.contacts) {
                INFO(kind << " on " << b.rig.templateName << " of height " << height << ": " << c.bone << " from "
                          << c.from);
                const std::size_t n = std::size_t(b.node(c.bone.c_str()));
                const float from = c.from + 0.04f, to = c.to - 0.04f;
                const Vec3 first = frame_at(b, clip, from).pos[n];
                float worst = 0.0f;
                for (float t = from; t <= to; t += 0.02f)
                    worst = std::max(worst, length(frame_at(b, clip, t).pos[n] - first));
                CHECK(worst < 0.04f);
            }
        }
}

TEST_CASE("anim3d_gen get up: the last frame is the first of idle, with the hips over the feet") {
    for (auto bk : rigs())
        for (const char* kind : kKinds) {
            const Baked& b = *bk;
            INFO(kind << " on " << b.rig.templateName);
            const Anim3DClip clip = generate(b, kind), idle = generate(b, "idle");
            const Pose a = pose_at(b, clip, clip.duration), c = pose_at(b, idle, 0.0f);
            for (int n : b.rig.bones) {
                const std::size_t i = std::size_t(n);
                INFO(b.sk->nodes[i].name);
                CHECK(rotation_angle_deg(a.rotation[i] * c.rotation[i].conjugate()) < 0.5f);
                CHECK(length(a.translation[i] - c.translation[i]) < 0.005f);
            }
        }
}

TEST_CASE("anim3d_gen get up: the same bytes every time, and the parameters change what they say") {
    for (auto bk : rigs())
        for (const char* kind : kKinds) {
            const Baked& b = *bk;
            INFO(kind << " on " << b.rig.templateName);
            const Anim3DClip a = generate(b, kind);
            CHECK(anim3d_to_json(a).dump() == anim3d_to_json(generate(b, kind)).dump());
            CHECK(anim3d_to_json(a).dump() == anim3d_to_json(generate(b, kind, a.generated["params"].dump())).dump());
            CHECK(check_anim3d_rig(a, b.rig).empty());
        }
    const Baked& p = *person();
    auto touches = [](const Anim3DClip& clip) {
        return std::count_if(clip.contacts.begin(), clip.contacts.end(),
                             [](const Anim3DContact& c) { return c.bone.starts_with("hand"); });
    };
    CHECK(touches(generate(p, "get_up_front")) == 2);
    CHECK(touches(generate(p, "get_up_back")) == 1);
    for (const char* kind : kKinds) CHECK(touches(generate(p, kind, R"({"arms":0})")) == 0);
    auto first_foot = [](const Anim3DClip& clip) {
        std::string bone;
        float from = 1e9f;
        for (const Anim3DContact& c : clip.contacts)
            if (c.bone.starts_with("foot") && c.from < from) {
                from = c.from;
                bone = c.bone;
            }
        return bone;
    };
    CHECK(first_foot(generate(p, "get_up_front", R"({"side":"l"})")) == "foot_l");
    CHECK(first_foot(generate(p, "get_up_back", R"({"side":"r"})")) == "foot_r");
    CHECK(generate(p, "get_up_back", R"({"duration":4})").duration == doctest::Approx(4.0f));
    auto bad = generate_anim3d(p.rig, "get_up_front", J(R"({"arm":1})"));
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().to_string().find("arms") != std::string::npos);
}
