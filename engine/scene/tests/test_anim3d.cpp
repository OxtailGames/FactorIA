// 3D bone clips, IK, generators and retargeting (docs/ANIMATION.md, "3D bone clips"; docs/RIGGING.md).
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <filesystem>
#include <format>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/features.h"
#include "fa/core/fs.h"
#include "fa/scene/anim3d.h"
#include "fa/scene/anim3d_additive.h"
#include "fa/scene/anim3d_gen.h"
#include "fa/scene/anim3d_retarget.h"
#include "fa/scene/animation.h"
#include "fa/scene/ik3d.h"
#include "fa/scene/model_doc.h"
#include "fa/scene/rig3d.h"
#include "fa/scene/rig_doc.h"
#include "fa/scene/rig_fit.h"
#include "fa/scene/rig_glb.h"
#include "fa/scene/serialize.h"
#include "fa/scene/spring_bones.h"
#include "fa_test_paths.h"

#include <fstream>
#include <set>
#include <sstream>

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
// A smaller person with other proportions: shorter legs, a longer torso.
const char* kKid = R"({"format":"factoria.model/1","nodes":[
  {"op":"box","size":[0.3,0.16,0.16],"position":[0,0.6,0],"part":"pelvis"},
  {"op":"box","size":[0.32,0.5,0.18],"position":[0,0.93,0],"part":"torso"},
  {"op":"box","size":[0.08,0.08,0.08],"position":[0,1.23,0],"part":"neck"},
  {"op":"box","size":[0.22,0.24,0.22],"position":[0,1.4,0.02],"part":"head"},
  {"op":"box","size":[0.5,0.08,0.08],"position":[0.4,1.15,0],"part":"arm_l"},
  {"op":"box","size":[0.5,0.08,0.08],"position":[-0.4,1.15,0],"part":"arm_r"},
  {"op":"box","size":[0.12,0.6,0.12],"position":[0.09,0.3,0],"part":"leg_l"},
  {"op":"box","size":[0.12,0.6,0.12],"position":[-0.09,0.3,0],"part":"leg_r"}]})";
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
const char* kTailModel = R"({"format":"factoria.model/1","nodes":[
  {"op":"box","size":[0.2,0.2,0.4],"position":[0,0.5,0.2],"part":"body"},
  {"op":"box","size":[0.1,0.1,2.0],"position":[0,0.5,-1.0],"part":"tail"}]})";

// A baked rig kept alive with the skeleton its Rig3D points at.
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
std::shared_ptr<Baked> kid() {
    static auto p = bake(kKid, "humanoid");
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
std::shared_ptr<Baked> tailrig() {
    static auto p = bake(kTailModel, "tail", R"({"segments":4})");
    return p;
}

Anim3DClip generate(const Baked& b, const char* kind, const char* params = "{}") {
    auto r = generate_anim3d(b.rig, kind, J(params));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    return *r;
}

// Global position of a bone's head when `clip` is at `t`.
Vec3 head_at(const Baked& b, const Anim3DClip& clip, const char* bone, float t, const Vec3& extra = {}) {
    (void)extra;
    const Anim3DBinding bind = bind_anim3d(clip, *b.sk);
    Pose pose = b.rig.rest;
    sample_anim3d(clip, bind, *b.sk, t, pose);
    return pose_frame(*b.sk, pose).pos[std::size_t(b.node(bone))];
}

float wrap_time(float t, float d) { return t - d * std::floor(t / d); }

bool in_contact(const Anim3DContact& c, float t, float duration) {
    t = wrap_time(t, duration);
    return c.from <= c.to ? (t >= c.from && t <= c.to) : (t >= c.from || t <= c.to);
}

// Every contact of the clip: while the foot is in stance (a little inside it) it stays on the ground and moves back at the ground speed.
void check_stance(const Baked& b, const Anim3DClip& clip, float speedScale, float tolY, float tolV) {
    REQUIRE_FALSE(clip.contacts.empty());
    const float dt = 1.0f / 240.0f;
    for (const Anim3DContact& c : clip.contacts) {
        const int node = b.node(c.bone.c_str());
        const float restY = b.rig.rest_head(node).y;
        int samples = 0;
        for (float t = 0.01f; t < clip.duration - 0.01f; t += 0.01f) {
            const float margin = 0.04f;
            if (!in_contact(c, t - margin, clip.duration) || !in_contact(c, t + margin, clip.duration)) continue;
            const Vec3 p0 = head_at(b, clip, c.bone.c_str(), t - dt), p1 = head_at(b, clip, c.bone.c_str(), t + dt);
            const Vec3 p = head_at(b, clip, c.bone.c_str(), t);
            INFO(c.bone << " at t=" << t << ": height " << p.y << " rest " << restY << ", z speed "
                        << (p1.z - p0.z) / (2 * dt) << " ground speed " << clip.groundSpeed * speedScale);
            CHECK(std::fabs(p.y - restY) <= tolY);
            CHECK(std::fabs((p1.z - p0.z) / (2 * dt) + clip.groundSpeed * speedScale) <=
                  tolV * clip.groundSpeed * speedScale + 1e-3f);
            CHECK(std::fabs((p1.x - p0.x) / (2 * dt)) <= 0.15f);
            ++samples;
        }
        CHECK(samples > 5);
    }
}

struct TempProject {
    std::filesystem::path dir, old;
    TempProject() {
        old = fs::project_root();
        dir = std::filesystem::temp_directory_path() /
              ("fa_anim3d_test_" + std::to_string(std::uintptr_t(this) % 100000));
        std::filesystem::remove_all(dir);
        std::filesystem::create_directories(dir);
        fs::set_project_root(dir);
        clear_anim3d_cache();
    }
    ~TempProject() {
        fs::set_project_root(old);
        std::error_code ec;
        std::filesystem::remove_all(dir, ec);
    }
};

}  // namespace

TEST_CASE("rig3d: roles, sides, chains and rest directions of a baked rig") {
    const Baked& b = *person();
    CHECK(b.rig.templateName == "humanoid");
    CHECK(b.rig.hasRoles);
    CHECK(b.rig.identityRest);
    CHECK(b.rig.find("thigh_l") >= 0);
    CHECK(b.rig.find("nope") == -1);
    CHECK(b.rig.find_role("thigh", 0, "l") == b.rig.find("thigh_l"));
    CHECK(b.rig.chain("spine").size() >= 2);
    // The extras written by rig.bake: unit axis and a length per bone.
    const int shin = b.node("shin_l");
    CHECK(length(b.rig.axis[std::size_t(shin)]) == doctest::Approx(1.0f).epsilon(1e-3));
    CHECK(b.rig.axis[std::size_t(shin)].y < -0.9f);
    CHECK(b.rig.length[std::size_t(shin)] > 0.2f);
    CHECK(rig_generator_problem(b.rig).empty());
    CHECK(b.rig.rest_head(b.node("foot_l")).y < b.rig.rest_head(b.node("shin_l")).y);
    const auto names = b.rig.bone_names();
    CHECK(std::find(names.begin(), names.end(), "head") != names.end());
}

TEST_CASE("anim3d: a clip round-trips through JSON and the loader names the first problem") {
    const char* text = R"({"format":"factoria.anim3d/1","doc":"nod","duration":1.0,"loop":true,"groundSpeed":0.5,
      "tracks":[{"bone":"head","channel":"rotation","keys":[{"t":0,"value":[0,0,0]},{"t":0.5,"value":[20,0,0],"interp":"quadInOut"},{"t":1,"value":[0,0,0]}]},
                {"bone":"root","channel":"translation","keys":[{"t":0,"value":[0,0,0]},{"t":1,"value":[0,0.1,0],"interp":"step"}]}],
      "events":[{"t":0.25,"name":"nod","data":{"k":1}}],
      "contacts":[{"bone":"foot_l","from":0.7,"to":0.2}]})";
    std::vector<ClipIssue> issues;
    auto c = parse_anim3d(J(text), "nod.anim.json", &issues);
    REQUIRE_MESSAGE(c.ok(), (c.ok() ? std::string() : c.error().to_string()));
    CHECK(issues.empty());
    CHECK((*c)->tracks.size() == 2);
    CHECK((*c)->groundSpeed == doctest::Approx(0.5f));
    CHECK((*c)->contacts.size() == 1);
    CHECK((*c)->events.size() == 1);
    const Json out = anim3d_to_json(**c);
    auto again = parse_anim3d(out, "again.anim.json");
    REQUIRE(again.ok());
    CHECK(anim3d_to_json(**again).dump() == out.dump());
    CHECK(is_anim3d_json(out));

    // Bad files teach: the pointer, what is wrong, the way out.
    auto bad = parse_anim3d(
        J(R"({"format":"factoria.anim3d/1","duration":1,"tracks":[{"bone":"head","channel":"spin","keys":[]}]})"),
        "bad.anim.json", &issues);
    CHECK_FALSE(bad.ok());
    REQUIRE_FALSE(issues.empty());
    CHECK(issues[0].pointer.find("/tracks/0") == 0);
    CHECK_FALSE(issues[0].hint.empty());
    auto notAClip = parse_anim3d(J(R"({"format":"factoria.anim/1","duration":1,"tracks":[]})"), "x.anim.json");
    CHECK_FALSE(notAClip.ok());
}

TEST_CASE("anim3d: sampling poses the bones (euler, quaternion, easing) and matches the Animator clip") {
    const Baked& b = *person();
    Anim3DClip clip;
    clip.duration = 1.0f;
    Anim3DTrack head;
    head.bone = "head";
    ClipKey k0, k1;
    k0.t = 0;
    k0.value = {0, 0, 0, 0};
    k1.t = 1;
    k1.value = {30, 0, 0, 0};
    head.keys = {k0, k1};
    clip.tracks.push_back(head);
    Anim3DTrack root;
    root.bone = "root";
    root.channel = Anim3DChannel::Translation;
    k0.value = {0, 0, 0, 0};
    k1.value = {0, 0.2f, 0, 0};
    root.keys = {k0, k1};
    clip.tracks.push_back(root);
    clip.tracks.push_back(Anim3DTrack{"ghost", Anim3DChannel::Rotation, {k0, k1}});

    const Anim3DBinding bind = bind_anim3d(clip, *b.sk);
    CHECK(bind.node[0] == b.node("head"));
    CHECK(bind.node[2] == -1);
    REQUIRE(bind.missing.size() == 1);
    CHECK(bind.missing[0] == "ghost");
    CHECK_FALSE(check_anim3d_rig(clip, b.rig).empty());

    Pose pose = b.rig.rest;
    sample_anim3d(clip, bind, *b.sk, 0.5f, pose);
    const Quat want = Quat::from_euler_deg({15, 0, 0});
    const Quat got = pose.rotation[std::size_t(b.node("head"))];
    CHECK(rotation_angle_deg(got * want.conjugate()) < 0.05f);
    CHECK(pose.translation[std::size_t(b.node("root"))].y - b.rig.rest.translation[std::size_t(b.node("root"))].y ==
          doctest::Approx(0.1f).epsilon(1e-3));

    // The Animator plays a dense AnimClip: both agree.
    const AnimClip ac = anim3d_to_anim_clip(clip, bind, *b.sk, "nod");
    CHECK(ac.name == "nod");
    CHECK(ac.duration == doctest::Approx(1.0f));
    Pose viaClip = b.rig.rest;
    sample_clip(*b.sk, ac, 0.5f, viaClip);
    for (std::size_t i = 0; i < pose.rotation.size(); ++i) {
        CHECK(rotation_angle_deg(pose.rotation[i] * viaClip.rotation[i].conjugate()) < 0.05f);
        CHECK(length(pose.translation[i] - viaClip.translation[i]) < 1e-4f);
    }

    // Quaternion tracks.
    Anim3DClip q;
    q.quat = true;
    q.duration = 1;
    const Quat half = Quat::axis_angle_deg({1, 0, 0}, 45);
    Anim3DTrack qt;
    qt.bone = "head";
    ClipKey a, z;
    a.t = 0;
    a.value = {0, 0, 0, 1};
    z.t = 1;
    z.value = {half.x, half.y, half.z, half.w};
    qt.keys = {a, z};
    q.tracks.push_back(qt);
    Pose p2 = b.rig.rest;
    sample_anim3d(q, bind_anim3d(q, *b.sk), *b.sk, 1.0f, p2);
    CHECK(rotation_angle_deg(p2.rotation[std::size_t(b.node("head"))] * half.conjugate()) < 0.05f);
}

TEST_CASE("anim3d_gen: a biped walk and run keep the stance foot on the ground and moving back at the ground speed") {
    for (const char* kind : {"walk", "run"}) {
        for (auto bk : {person(), bird()}) {
            INFO(kind << " " << bk->rig.templateName);
            const Anim3DClip clip = generate(*bk, kind);
            CHECK(clip.loop);
            CHECK(clip.groundSpeed > 0.3f);
            CHECK(clip.contacts.size() == 2);
            CHECK(clip.duration > 0.2f);
            check_stance(*bk, clip, 1.0f, 0.01f, 0.06f);
        }
    }
}

TEST_CASE("anim3d_gen: stride parameters set the speed and the gait of a quadruped follows its pattern") {
    const Baked& d = *dog();
    const Anim3DClip walk = generate(d, "walk");
    CHECK(walk.contacts.size() == 4);
    check_stance(d, walk, 1.0f, 0.01f, 0.06f);
    const Anim3DClip trot = generate(d, "trot");
    CHECK(trot.contacts.size() == 4);
    check_stance(d, trot, 1.0f, 0.01f, 0.06f);
    const Anim3DClip gallop = generate(d, "gallop");
    CHECK(gallop.contacts.size() == 4);
    CHECK(gallop.groundSpeed > trot.groundSpeed);
    check_stance(d, gallop, 1.0f, 0.01f, 0.08f);
    // Walk is a lateral sequence: the left hind lands before the left fore, a quarter of a cycle apart.
    auto from = [&](const Anim3DClip& c, const char* bone) {
        for (const auto& k : c.contacts)
            if (k.bone == bone) return k.from / c.duration;
        return -1.0f;
    };
    const float lh = from(walk, "foot_hind_l") >= 0 ? from(walk, "foot_hind_l") : from(walk, "foot_l");
    CHECK(lh >= 0.0f);
    // `run` on a quadruped is a gallop.
    const Anim3DClip run = generate(d, "run");
    CHECK(run.generated["kind"].get<std::string>() == "gallop");

    const Anim3DClip fast = generate(*person(), "walk", R"({"strideLength":0.6,"cadence":2})");
    CHECK(fast.groundSpeed == doctest::Approx(1.2f).epsilon(1e-3));
    CHECK(fast.duration == doctest::Approx(0.5f).epsilon(1e-3));
}

TEST_CASE(
    "anim3d_gen: feet lift in the swing, the legs keep their length, the loop closes and the output is deterministic") {
    const Baked& p = *person();
    const Anim3DClip clip = generate(p, "walk", R"({"footLift":0.12,"bounce":0.03})");
    const int foot = p.node("foot_l");
    const float restY = p.rig.rest_head(foot).y;
    float maxY = 0;
    for (float t = 0; t <= clip.duration; t += 0.01f) maxY = std::max(maxY, head_at(p, clip, "foot_l", t).y);
    CHECK(maxY - restY > 0.08f);
    CHECK(maxY - restY < 0.2f);

    // Bones are rigid: the thigh to ankle distance never exceeds the rest length.
    const float reach = length(p.rig.rest_head(foot) - p.rig.rest_head(p.node("thigh_l")));
    for (float t = 0; t <= clip.duration; t += 0.05f) {
        const float d = length(head_at(p, clip, "foot_l", t) - head_at(p, clip, "thigh_l", t));
        CHECK(d <= reach + 1e-3f);
    }
    // Pelvis bounce: the root dips below its rest height and rises back.
    float minRoot = 10, maxRoot = -10;
    for (float t = 0; t <= clip.duration; t += 0.01f) {
        const float y = head_at(p, clip, "root", t).y;
        minRoot = std::min(minRoot, y);
        maxRoot = std::max(maxRoot, y);
    }
    CHECK(maxRoot - minRoot > 0.01f);
    CHECK(maxRoot - minRoot < 0.08f);

    // The loop closes: the first and the last pose agree.
    const Anim3DBinding bind = bind_anim3d(clip, *p.sk);
    Pose a = p.rig.rest, z = p.rig.rest;
    sample_anim3d(clip, bind, *p.sk, 0.0f, a);
    sample_anim3d(clip, bind, *p.sk, clip.duration, z);
    for (std::size_t i = 0; i < a.rotation.size(); ++i) {
        CHECK(rotation_angle_deg(a.rotation[i] * z.rotation[i].conjugate()) < 0.01f);
        CHECK(length(a.translation[i] - z.translation[i]) < 1e-4f);
    }

    // Same rig, same parameters, same file bytes.
    const Anim3DClip again = generate(p, "walk", R"({"footLift":0.12,"bounce":0.03})");
    CHECK(anim3d_to_json(clip).dump() == anim3d_to_json(again).dump());
    // The resolved parameters are recorded, and feeding them back makes the same clip.
    const Anim3DClip fromRecorded = generate(p, "walk", clip.generated["params"].dump().c_str());
    CHECK(fromRecorded.tracks.size() == clip.tracks.size());
    for (float tm = 0; tm <= clip.duration; tm += 0.1f)
        CHECK(length(head_at(p, fromRecorded, "foot_r", tm) - head_at(p, clip, "foot_r", tm)) < 1e-4f);
    // Footstep events at each landing.
    int steps = 0;
    for (const ClipEvent& e : clip.events) steps += e.name == "footstep" ? 1 : 0;
    CHECK(steps == 2);
}

TEST_CASE("anim3d_gen: the catalog lists every kind and parameter, and errors teach") {
    const Json cat = anim3d_generator_catalog();
    REQUIRE(cat.is_array());
    CHECK(cat.size() == anim3d_generator_kinds().size());
    const Baked& p = *person();
    for (const Json& k : cat) {
        CHECK_FALSE(k["doc"].get<std::string>().empty());
        for (const Json& prm : k["params"]) {
            CHECK_FALSE(prm["doc"].get<std::string>().empty());
            CHECK(prm.contains("default"));
        }
        // Every catalog parameter is accepted and every resolved key is in the catalog.
        const std::string kind = k["kind"].get<std::string>();
        auto tmpl = k["templates"];
        if (std::find(tmpl.begin(), tmpl.end(), "humanoid") == tmpl.end()) continue;
        const Anim3DClip c = generate(p, kind.c_str());
        for (auto it = c.generated["params"].begin(); it != c.generated["params"].end(); ++it) {
            bool found = false;
            for (const Json& prm : k["params"]) found = found || prm["name"].get<std::string>() == it.key();
            INFO(kind << " " << it.key());
            CHECK(found);
        }
    }
    auto bad = generate_anim3d(p.rig, "walk", J(R"({"stridelength":1})"));
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().to_string().find("strideLength") != std::string::npos);
    auto kind = generate_anim3d(p.rig, "wlak");
    REQUIRE_FALSE(kind.ok());
    CHECK(kind.error().to_string().find("walk") != std::string::npos);
    auto trot = generate_anim3d(p.rig, "trot");
    REQUIRE_FALSE(trot.ok());
    CHECK_FALSE(trot.error().hint.empty());
    auto far = generate_anim3d(p.rig, "walk", J(R"({"strideLength":5})"));
    REQUIRE_FALSE(far.ok());
    CHECK(far.error().to_string().find("strideLength") != std::string::npos);
    auto noLegs = generate_anim3d(tailrig()->rig, "walk");
    REQUIRE_FALSE(noLegs.ok());
}

TEST_CASE("anim3d_gen: idle, swing and hit") {
    const Baked& p = *person();
    const Anim3DClip idle = generate(p, "idle", R"({"duration":3,"breaths":2,"breathAmount":8})");
    CHECK(idle.loop);
    CHECK(idle.duration == doctest::Approx(3.0f));
    CHECK(idle.groundSpeed == 0.0f);
    // The chest moves, and it moves twice over the clip.
    float lo = 1e9f, hi = -1e9f;
    int crossings = 0;
    std::vector<float> ys;
    const float rest = p.rig.rest_head(p.node("head")).y;
    for (float t = 0; t <= 3.0f; t += 0.02f) {
        const float y = head_at(p, idle, "head", t).y - rest;
        lo = std::min(lo, y);
        hi = std::max(hi, y);
        ys.push_back(y);
    }
    const float mid = (hi + lo) * 0.5f;
    for (std::size_t i = 1; i < ys.size(); ++i) crossings += (ys[i - 1] < mid && ys[i] >= mid) ? 1 : 0;
    CHECK(hi - lo > 0.002f);
    CHECK(crossings == 2);

    // Swing a tail: yaw waves about the rest line and grows towards the tip.
    const Baked& t = *tailrig();
    const Anim3DClip sw = generate(t, "swing", R"({"period":2,"amplitude":20,"growth":1.5})");
    CHECK(sw.loop);
    CHECK(sw.duration == doctest::Approx(2.0f));
    const Anim3DBinding bind = bind_anim3d(sw, *t.sk);
    float first = 0, last = 0;
    const auto chain = t.rig.chain("tail");
    REQUIRE(chain.size() >= 3);
    for (float tm = 0; tm <= 2.0f; tm += 0.02f) {
        Pose pose = t.rig.rest;
        sample_anim3d(sw, bind, *t.sk, tm, pose);
        first = std::max(first, rotation_angle_deg(pose.rotation[std::size_t(chain.front())]));
        last = std::max(last, rotation_angle_deg(pose.rotation[std::size_t(chain.back())]));
    }
    CHECK(first > 1.0f);
    CHECK(last > first);
    auto unknown = generate_anim3d(p.rig, "swing", J(R"({"bones":["nonsense"]})"));
    REQUIRE_FALSE(unknown.ok());

    // A hit reaction plays once, flinches away and returns to rest, and fires its event.
    const Anim3DClip hit = generate(p, "hit", R"({"strength":30,"fromAngle":0,"event":"hurt"})");
    CHECK_FALSE(hit.loop);
    const float restHead = p.rig.rest_head(p.node("head")).z;
    float maxShift = 0;
    for (float tm = 0; tm <= hit.duration; tm += 0.01f)
        maxShift = std::max(maxShift, std::fabs(head_at(p, hit, "head", tm).z - restHead));
    INFO("max shift " << maxShift);
    CHECK(maxShift > 0.03f);
    CHECK(std::fabs(head_at(p, hit, "head", hit.duration).z - restHead) < 0.01f);
    CHECK_FALSE(hit.events.empty());
    // From the left the flinch goes to the right (-x).
    const Anim3DClip left = generate(p, "hit", R"({"fromAngle":90})");
    const Anim3DClip right = generate(p, "hit", R"({"fromAngle":-90})");
    float sl = 0, sr = 0;
    for (float tm = 0; tm <= left.duration; tm += 0.01f) {
        sl += head_at(p, left, "head", tm).x - p.rig.rest_head(p.node("head")).x;
        sr += head_at(p, right, "head", tm).x - p.rig.rest_head(p.node("head")).x;
    }
    CHECK(sl * sr < 0.0f);
}

TEST_CASE("anim3d_retarget: a walk keeps its feet planted on a rig with other proportions") {
    const Baked& p = *person();
    const Baked& k = *kid();
    const Anim3DClip walk = generate(p, "walk");
    auto r = retarget_anim3d(walk, p.rig, k.rig);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    const float legP = length(p.rig.rest_head(p.node("thigh_l")) - p.rig.rest_head(p.node("foot_l")));
    const float legK = length(k.rig.rest_head(k.node("thigh_l")) - k.rig.rest_head(k.node("foot_l")));
    CHECK(r->scale == doctest::Approx(legK / legP).epsilon(0.02));
    CHECK(r->clip.groundSpeed == doctest::Approx(walk.groundSpeed * r->scale).epsilon(0.02));
    CHECK(r->clip.duration == doctest::Approx(walk.duration));
    CHECK(r->mapped > 10);
    CHECK(r->dropped.empty());
    CHECK(r->planted.size() == 2);
    CHECK(r->clip.contacts.size() == 2);
    check_stance(k, r->clip, 1.0f, 0.015f, 0.12f);

    // Without planting the tracks are only scaled copies, and the feet slide on the shorter legs less accurately.
    RetargetOptions loose;
    loose.plantFeet = false;
    auto l = retarget_anim3d(walk, p.rig, k.rig, loose);
    REQUIRE(l.ok());
    CHECK(l->planted.empty());

    // The explicit scale wins.
    RetargetOptions two;
    two.scale = 2.0f;
    auto t = retarget_anim3d(walk, p.rig, k.rig, two);
    REQUIRE(t.ok());
    CHECK(t->scale == doctest::Approx(2.0f));
    CHECK(t->clip.groundSpeed == doctest::Approx(walk.groundSpeed * 2.0f));
}

TEST_CASE("anim3d_retarget: bones with no counterpart are dropped and chains of other lengths are resampled") {
    const Baked& p = *person();
    // A person with a longer spine.
    static auto tall = bake(kPerson, "humanoid", R"({"spine":5})");
    const Anim3DClip walk = generate(p, "walk");
    auto r = retarget_anim3d(walk, p.rig, tall->rig);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    REQUIRE_FALSE(r->resampled.empty());
    CHECK(r->resampled[0].find("spine") == 0);
    check_stance(*tall, r->clip, 1.0f, 0.015f, 0.12f);

    // A person to a tail: nothing in common but the root.
    auto none = retarget_anim3d(walk, p.rig, tailrig()->rig);
    if (none.ok()) {
        CHECK_FALSE(none->dropped.empty());
        CHECK_FALSE(none->notes.empty());
    } else {
        CHECK_FALSE(none.error().hint.empty());
    }

    // A person to a dog: the legs map by role (thigh/shin/foot are the hind legs, arm_upper/arm_lower/hand the fore legs).
    auto dogged = retarget_anim3d(walk, p.rig, dog()->rig);
    REQUIRE_MESSAGE(dogged.ok(), (dogged.ok() ? std::string() : dogged.error().to_string()));
    CHECK(dogged->mapped > 5);
}

// ------------------------------------------------------------------------------------------------------------------- IK --
TEST_CASE("ik3d: two-bone IK reaches a target inside the reach and bends towards the pole") {
    const Baked& p = *person();
    const int up = p.node("arm_upper_l"), lo = p.node("arm_lower_l"), hand = p.node("hand_l");
    const Vec3 shoulder = p.rig.rest_head(up);
    const float l1 = length(p.rig.rest_head(lo) - shoulder), l2 = length(p.rig.rest_head(hand) - p.rig.rest_head(lo));

    // A target in front of the shoulder, inside the reach; the elbow bends down (pole below) or up (pole above).
    const Vec3 target = shoulder + Vec3{0.1f, 0.0f, 0.45f};
    for (float side : {-1.0f, 1.0f}) {
        Pose pose = p.rig.rest;
        auto r = solve_two_bone(*p.sk, pose, up, lo, hand, target, shoulder + Vec3{0.1f, side, 0.2f});
        REQUIRE(r.ok());
        CHECK(r->reached);
        CHECK(r->error < 1e-3f);
        const PoseFrame f = pose_frame(*p.sk, pose);
        CHECK(length(f.pos[std::size_t(hand)] - target) < 2e-3f);
        // Bone lengths are kept.
        CHECK(length(f.pos[std::size_t(lo)] - f.pos[std::size_t(up)]) == doctest::Approx(l1).epsilon(1e-3));
        CHECK(length(f.pos[std::size_t(hand)] - f.pos[std::size_t(lo)]) == doctest::Approx(l2).epsilon(1e-3));
        // The elbow is on the pole's side of the shoulder-target line.
        const Vec3 line = normalize(target - shoulder);
        const Vec3 elbow = f.pos[std::size_t(lo)] - shoulder;
        const Vec3 off = elbow - line * dot(elbow, line);
        CHECK(off.y * side > 0.0f);
    }

    // Out of reach: the limb is straight towards the target, `reached` is false and the error is the shortfall.
    Pose far = p.rig.rest;
    const Vec3 away = shoulder + Vec3{0, 0, 3.0f};
    auto r = solve_two_bone(*p.sk, far, up, lo, hand, away);
    REQUIRE(r.ok());
    CHECK_FALSE(r->reached);
    CHECK(r->error == doctest::Approx(3.0f - (l1 + l2)).epsilon(1e-2));
    const PoseFrame ff = pose_frame(*p.sk, far);
    CHECK(length(ff.pos[std::size_t(hand)] - shoulder) == doctest::Approx(l1 + l2).epsilon(1e-3));

    // Weight blends from the animated pose to the solved one.
    Pose half = p.rig.rest;
    auto h = solve_two_bone(*p.sk, half, up, lo, hand, target, std::nullopt, 0.5f);
    REQUIRE(h.ok());
    const Vec3 restHand = p.rig.rest_head(hand);
    const Vec3 got = pose_frame(*p.sk, half).pos[std::size_t(hand)];
    CHECK(length(got - target) < length(restHand - target));
    CHECK(length(got - restHand) < length(target - restHand));
    Pose none = p.rig.rest;
    REQUIRE(solve_two_bone(*p.sk, none, up, lo, hand, target, std::nullopt, 0.0f).ok());
    CHECK(length(pose_frame(*p.sk, none).pos[std::size_t(hand)] - restHand) < 1e-4f);

    // Nodes that are not a chain are refused with a teaching error.
    Pose bad = p.rig.rest;
    auto e = solve_two_bone(*p.sk, bad, up, hand, lo, target);
    CHECK_FALSE(e.ok());
}

TEST_CASE("ik3d: look-at aims the bone within its limits") {
    const Baked& p = *person();
    const int head = p.node("head");
    const Vec3 eye = p.rig.rest_head(head);
    auto aim = [&](Vec3 target, LookAtParams params, Quat& state, LookAtResult& res) {
        Pose pose = p.rig.rest;
        res = solve_look_at(*p.sk, pose, head, target, params, state);
        const PoseFrame f = pose_frame(*p.sk, pose);
        return f.rot[std::size_t(head)].rotate(params.forward);
    };
    Quat state;
    LookAtResult res;
    // Inside the limits the head looks straight at the target.
    Vec3 want = normalize(Vec3{0.4f, 0.1f, 1.0f});
    Vec3 got = aim(eye + want * 3.0f, {}, state, res);
    CHECK_FALSE(res.clamped);
    CHECK(length(got - want) < 1e-3f);
    CHECK(res.yaw > 0.0f);  // +Z towards +X is positive
    CHECK(res.pitch > 0.0f);

    // Behind the character: clamped to the yaw limit.
    state = Quat{};
    LookAtParams lim;
    lim.yawLimit = 50.0f;
    got = aim(eye + Vec3{0, 0, -3.0f} + Vec3{1.0f, 0, 0}, lim, state, res);
    CHECK(res.clamped);
    CHECK(std::fabs(res.yaw) <= 50.0f + 0.01f);
    CHECK(std::fabs(res.yaw) > 45.0f);

    // Looking far up: the pitch limit.
    state = Quat{};
    LookAtParams pl;
    pl.pitchLimit = 20.0f;
    got = aim(eye + Vec3{0, 5.0f, 0.5f}, pl, state, res);
    CHECK(res.clamped);
    CHECK(res.pitch == doctest::Approx(20.0f).epsilon(0.02));

    // Weight 0 leaves the animated pose; a turn-speed cap moves it a bit at a time.
    state = Quat{};
    LookAtParams zero;
    zero.weight = 0.0f;
    got = aim(eye + Vec3{3.0f, 0, 1.0f}, zero, state, res);
    CHECK(length(got - Vec3{0, 0, 1}) < 1e-4f);
    state = Quat{};
    LookAtParams slow;
    slow.maxTurn = radians(5.0f);
    got = aim(eye + Vec3{3.0f, 0, 1.0f}, slow, state, res);
    CHECK(std::fabs(res.yaw) <= 5.01f);
    got = aim(eye + Vec3{3.0f, 0, 1.0f}, slow, state, res);
    CHECK(std::fabs(res.yaw) <= 10.01f);
    CHECK(std::fabs(res.yaw) > 5.0f);
}

namespace {

// A person standing in a scene: an Animator on the bind pose and an IK3D with `solvers`. The model is the in-memory rig written to a
// temporary project, because the Animator loads its model by path.
struct IKScene {
    TempProject project;
    World world;
    Entity e;
    Animator* a;
    IK3D* ik;
    explicit IKScene(const Baked& baked, const char* solvers) {
        ensure_builtin_components();
        REQUIRE(fs::write_bytes("hero.rig.glb", baked.glb.data(), baked.glb.size()));
        e = world.create("hero", "hero");
        world.add<MeshRenderer>(e).mesh = "hero.rig.glb";
        a = &world.add<Animator>(e);
        ik = &world.add<IK3D>(e);
        ik->solvers = J(solvers);
        ik->pelvisSmooth = 0.0f;
    }
    void step(const GroundRaycast& ground, float dt = 1.0f / 60.0f) {
        update_animators(world, dt);
        update_ik3d(world, dt, ground);
    }
    // Where the palette puts a bone's head (rest position through the skinning matrix).
    Vec3 head(const Baked& b, const char* bone) const {
        const int node = b.node(bone);
        return a->palette.at(std::size_t(b.rig.boneOfNode[std::size_t(node)])).transform_point(b.rig.rest_head(node));
    }
};

}  // namespace

TEST_CASE("ik3d: foot placement lowers the pelvis for a lower foot and lifts a foot onto a step") {
    const Baked& p = *person();
    IKScene s(p, R"([{"type":"foot","side":"l"},{"type":"foot","side":"r"}])");
    const float restY = p.rig.rest_head(p.node("foot_l")).y;

    // Flat ground at 0: nothing moves.
    auto flat = [](Vec3 origin, Vec3, float, std::int32_t, Entity) -> std::optional<GroundHit> {
        return GroundHit{{origin.x, 0, origin.z}, {0, 1, 0}};
    };
    s.step(flat);
    CHECK(s.head(p, "foot_l").y == doctest::Approx(restY).epsilon(0.02));
    CHECK(s.head(p, "foot_r").y == doctest::Approx(restY).epsilon(0.02));
    CHECK(s.head(p, "root").y == doctest::Approx(p.rig.rest_head(p.node("root")).y).epsilon(0.01));
    REQUIRE(s.ik->status.is_array());
    CHECK(s.ik->status.size() == 2);

    // A step under the left foot only: that foot is lifted on it, the right one stays, the pelvis does not move.
    auto step = [](Vec3 origin, Vec3, float, std::int32_t, Entity) -> std::optional<GroundHit> {
        return GroundHit{{origin.x, origin.x > 0 ? 0.1f : 0.0f, origin.z}, {0, 1, 0}};
    };
    s.step(step);
    CHECK(s.head(p, "foot_l").y == doctest::Approx(restY + 0.1f).epsilon(0.02));
    CHECK(s.head(p, "foot_r").y == doctest::Approx(restY).epsilon(0.02));
    CHECK(s.ik->rt.pelvisShift == doctest::Approx(0.0f).epsilon(0.01));

    // A drop under the left foot: the pelvis goes down to the lowest ground and the right leg bends to keep its foot on its ground.
    auto drop = [](Vec3 origin, Vec3, float, std::int32_t, Entity) -> std::optional<GroundHit> {
        return GroundHit{{origin.x, origin.x > 0 ? -0.2f : 0.0f, origin.z}, {0, 1, 0}};
    };
    s.step(drop);
    CHECK(s.ik->rt.pelvisShift == doctest::Approx(-0.2f).epsilon(0.02));
    CHECK(s.head(p, "foot_l").y == doctest::Approx(restY - 0.2f).epsilon(0.03));
    CHECK(s.head(p, "foot_r").y == doctest::Approx(restY).epsilon(0.03));
    CHECK(s.head(p, "root").y < p.rig.rest_head(p.node("root")).y - 0.15f);

    // The pelvis drop is capped.
    auto pit = [](Vec3 origin, Vec3, float, std::int32_t, Entity) -> std::optional<GroundHit> {
        return GroundHit{{origin.x, -0.7f, origin.z}, {0, 1, 0}};
    };
    s.ik->rayDown = 2.0f;
    s.step(pit);
    CHECK(s.ik->rt.pelvisShift == doctest::Approx(-s.ik->maxPelvisDrop).epsilon(0.01));

    // No ground under the feet: the animated pose again.
    auto none = [](Vec3, Vec3, float, std::int32_t, Entity) -> std::optional<GroundHit> { return std::nullopt; };
    s.step(none);
    CHECK(s.head(p, "foot_l").y == doctest::Approx(restY).epsilon(0.02));
    CHECK(s.head(p, "root").y == doctest::Approx(p.rig.rest_head(p.node("root")).y).epsilon(0.01));

    // Disabled: the animated pose is drawn again at once.
    s.step(drop);
    s.ik->enabled = false;
    s.step(drop);
    CHECK(s.head(p, "root").y == doctest::Approx(p.rig.rest_head(p.node("root")).y).epsilon(0.01));
}

TEST_CASE("ik3d: the solved pose is kept for a Face or SpringBones added after the Animator drew") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has neither Face nor SpringBones
    const Baked& p = *person();
    IKScene s(p, R"([{"type":"lookAt","bone":"head","target":[0,1.8,3]}])");
    const GroundRaycast none = [](Vec3, Vec3, float, std::int32_t, Entity) -> std::optional<GroundHit> {
        return std::nullopt;
    };
    s.step(none);
    s.step(none);
    CHECK(s.a->rt.solvedPose.rotation.empty());  // nobody reads it yet
    CHECK_FALSE(s.a->rt.needsSolvedPose);
    // the still model is not drawn again, so the flag the Animator set stays false: IK3D looks at the components itself
    s.world.add<Face>(s.e);
    s.step(none);
    CHECK(s.a->rt.solvedPose.rotation.size() == s.a->rt.skeleton->nodes.size());
    s.world.remove<Face>(s.e);
    s.step(none);
    CHECK(s.a->rt.solvedPose.rotation.empty());
    s.world.add<SpringBones>(s.e);
    s.step(none);
    CHECK(s.a->rt.solvedPose.rotation.size() == s.a->rt.skeleton->nodes.size());
}

TEST_CASE("ik3d: foot placement tilts the foot to a slope and a two-bone solver follows a named entity") {
    const Baked& p = *person();
    IKScene s(
        p,
        R"([{"type":"foot","side":"l","alignToGround":true},{"type":"twoBone","limb":"arm","side":"l","target":[0.5,1.3,0.5]},
                     {"type":"lookAt","bone":"head","target":[0,1.8,3]}])");
    auto slope = [](Vec3 origin, Vec3, float, std::int32_t, Entity) -> std::optional<GroundHit> {
        const Vec3 n = normalize(Vec3{0, 1, 0.3f});
        return GroundHit{{origin.x, 0.0f, origin.z}, n};
    };
    s.step(slope);
    const Vec3 hand = s.head(p, "hand_l");
    CHECK(length(hand - Vec3{0.5f, 1.3f, 0.5f}) < 0.02f);
    REQUIRE(s.ik->status.size() == 3);
    CHECK(s.ik->status[1]["reached"].get<bool>());
    CHECK(s.ik->status[2]["type"].get<std::string>() == "lookAt");

    // The sole follows the slope: the toe end is no longer at the ankle's height.
    const int foot = p.node("foot_l");
    const Vec3 tip =
        s.a->palette.at(std::size_t(p.rig.boneOfNode[std::size_t(foot)]))
            .transform_point(p.rig.rest_head(foot) + p.rig.axis[std::size_t(foot)] * p.rig.length[std::size_t(foot)]);
    const Vec3 ank = s.head(p, "foot_l");
    CHECK(std::fabs(tip.y - ank.y) > 0.005f);

    // A mistake in a solver is reported once and skips only that solver; the others still run.
    IKScene bad(
        p,
        R"([{"type":"lookAt","bone":"hed","target":[0,1.8,3]},{"type":"twoBone","limb":"arm","side":"l","target":[0.5,1.3,0.5]}])");
    bad.step(slope);
    CHECK(length(bad.head(p, "hand_l") - Vec3{0.5f, 1.3f, 0.5f}) < 0.02f);
    CHECK(bad.ik->status[0].contains("problem"));

    const auto issues = ik3d_check_solvers(
        J(R"([{"type":"lookAt","bone":"hed","target":[0,1,3]},{"type":"fly"},{"type":"twoBone","limb":"arm"}])"),
        &p.rig);
    REQUIRE(issues.size() >= 3);
    CHECK(issues[0].pointer == "/0/bone");
    const bool suggests =
        issues[0].message.find("head") != std::string::npos || issues[0].hint.find("head") != std::string::npos;
    CHECK(suggests);
    CHECK(issues[1].pointer.find("/1") == 0);
}

// The skeleton cache is keyed on path, size and file time. A rig baked again within the clock step of the first bake (1/64 s under
// the Windows rules, which ctest turns on; 1 s or 2 s on some file systems) of the same size keeps both: the content decides.
TEST_CASE("load_skeleton: a file written again with the same size and the same file time is read again, not served "
          "from the cache") {
    const Baked& p = *person();
    TempProject project;
    REQUIRE(fs::write_bytes("same.rig.glb", p.glb.data(), p.glb.size()));
    auto first = load_skeleton("same.rig.glb");
    REQUIRE(first.ok());
    REQUIRE(*first);
    CHECK(load_skeleton("same.rig.glb").value() == *first);  // untouched: the same shared asset

    // Rename the bone "head" to "hxad" inside the file (same length), then give the file its old time back.
    const std::string needle = "head";
    std::vector<std::uint8_t> edited = p.glb;
    auto at = std::search(edited.begin(), edited.end(), needle.begin(), needle.end());
    REQUIRE(at != edited.end());
    *(at + 1) = 'x';
    const std::filesystem::path onDisk = project.dir / "same.rig.glb";
    std::error_code ec;
    const auto oldTime = std::filesystem::last_write_time(onDisk, ec);
    REQUIRE_FALSE(ec);
    REQUIRE(fs::write_bytes("same.rig.glb", edited.data(), edited.size()));
    std::filesystem::last_write_time(onDisk, oldTime, ec);
    REQUIRE_FALSE(ec);
    REQUIRE(fs::file_size("same.rig.glb") == std::int64_t(p.glb.size()));

    auto second = load_skeleton("same.rig.glb");
    REQUIRE(second.ok());
    CHECK((*second)->find_node("hxad") >= 0);
    CHECK((*second)->find_node("head") < 0);
}

// ------------------------------------------------------------------------------------------------------- runtime playback --
TEST_CASE("anim3d: the Animator plays a 3D clip file on a skinned rig, with events, looping and a changed file") {
    const Baked& p = *person();
    TempProject project;
    ensure_builtin_components();
    REQUIRE(fs::write_bytes("hero.rig.glb", p.glb.data(), p.glb.size()));
    const std::string nod = R"({"format":"factoria.anim3d/1","duration":1.0,"loop":true,
      "tracks":[{"bone":"head","channel":"rotation","keys":[{"t":0,"value":[0,0,0]},{"t":1,"value":[40,0,0]}]},
                {"bone":"root","channel":"translation","keys":[{"t":0,"value":[0,0,0]},{"t":1,"value":[0,0.5,0]}]}],
      "events":[{"t":0.5,"name":"mid"}]})";
    REQUIRE(fs::write_text("nod.anim.json", nod));

    World world;
    Entity e = world.create("hero", "hero");
    world.add<MeshRenderer>(e).mesh = "hero.rig.glb";
    Animator& a = world.add<Animator>(e);
    a.clips = J(R"({"nod":"nod.anim.json"})");
    a.clip = "nod";
    a.fade = 0.0f;
    const int headNode = p.node("head");
    const int headJoint = p.rig.boneOfNode[std::size_t(headNode)];
    const int rootJoint = p.rig.boneOfNode[std::size_t(p.node("root"))];
    auto step = [&](float dt) {
        update_animators(world, dt);
        std::vector<std::string> names;
        for (const GameEvent& g : world.events().game) names.push_back(g.name);
        world.events().game.clear();
        return names;
    };
    auto headTop = [&] {  // where the top of the head ends up
        return a.palette.at(std::size_t(headJoint)).transform_point(p.rig.rest_head(headNode) + Vec3{0, 0.2f, 0});
    };
    auto rootY = [&] {
        return a.palette.at(std::size_t(rootJoint)).transform_point(p.rig.rest_head(p.node("root"))).y;
    };

    CHECK(step(0.25f).empty());
    CHECK(a.palette.size() == p.sk->skins[0].joints.size());
    CHECK(rootY() - p.rig.rest_head(p.node("root")).y == doctest::Approx(0.125f).epsilon(0.02));
    const Vec3 restTop = p.rig.rest_head(headNode) + Vec3{0, 0.2f, 0};
    CHECK(headTop().z > restTop.z + 0.01f);  // +pitch tips the head forward
    const auto ev = step(0.3f);
    REQUIRE(ev.size() == 1);
    CHECK(ev[0] == "mid");
    // The clip loops: after a second the head is back near the start.
    step(0.2f);
    step(0.5f);
    CHECK(a.time < 0.5f);
    CHECK(rootY() - p.rig.rest_head(p.node("root")).y < 0.3f);

    // loop=false holds the last pose.
    a.loop = false;
    a.time = 0.0f;
    for (int i = 0; i < 8; ++i) step(0.25f);
    CHECK(rootY() - p.rig.rest_head(p.node("root")).y == doctest::Approx(0.5f).epsilon(0.02));

    // A file that names a bone the model lacks still plays, skipping that track (one warning, in clipWarnings).
    REQUIRE(fs::write_text(
        "ghost.anim.json",
        R"({"format":"factoria.anim3d/1","duration":1,"tracks":[{"bone":"ghost","channel":"rotation","keys":[{"t":0,"value":[0,0,0]},{"t":1,"value":[10,0,0]}]}]})"));
    a.clips = J(R"({"nod":"nod.anim.json","ghost":"ghost.anim.json"})");
    a.clip = "ghost";
    step(0.1f);
    CHECK_FALSE(a.rt.clipWarnings.empty());
    CHECK(a.rt.clipWarnings[0].find("ghost") != std::string::npos);
}

TEST_CASE("schemas/anim3d.schema.json lists what the loader accepts") {
    std::ifstream f(std::string(FA_REPO_ROOT) + "/schemas/anim3d.schema.json", std::ios::binary);
    std::stringstream ss;
    ss << f.rdbuf();
    const Json schema = Json::parse(ss.str());
    CHECK(schema["properties"]["format"]["const"] == kAnim3DFormat);
    auto keysOf = [](const Json& o) {
        std::set<std::string> out;
        for (auto& [k, v] : o.items()) out.insert(k);
        return out;
    };
    CHECK(keysOf(schema["properties"]) == std::set<std::string>{"$schema", "format", "doc", "rig", "template",
                                                                "duration", "loop", "rotation", "groundSpeed",
                                                                "groundHeading", "tracks", "events", "markers",
                                                                "contacts", "generated", "additive"});
    CHECK(keysOf(schema["$defs"]["track"]["properties"]) == std::set<std::string>{"bone", "channel", "target", "keys"});
    CHECK(keysOf(schema["$defs"]["key"]["properties"]) == std::set<std::string>{"t", "value", "interp", "in", "out"});
    CHECK(keysOf(schema["$defs"]["event"]["properties"]) ==
          std::set<std::string>{"t", "name", "data", "feel", "blend"});
    CHECK(keysOf(schema["$defs"]["marker"]["properties"]) == std::set<std::string>{"name", "time"});
    CHECK(keysOf(schema["$defs"]["contact"]["properties"]) == std::set<std::string>{"bone", "from", "to"});
    std::set<std::string> eases;
    for (const Json& n : schema["$defs"]["key"]["properties"]["interp"]["anyOf"][1]["enum"])
        eases.insert(n.get<std::string>());
    CHECK(eases == std::set<std::string>(clip_ease_names().begin() + 1, clip_ease_names().end()));
    // A 2D loader pointed at a 3D file says what it is.
    auto two = parse_anim_clip(J(R"({"format":"factoria.anim3d/1","duration":1,"tracks":[]})"), "x.anim.json");
    REQUIRE_FALSE(two.ok());
    CHECK(two.error().hint.find("3D bone clip") != std::string::npos);
}

// ==================================================================================================== root motion ====

namespace {

// A rig with one entity whose Animator plays clip files from a temporary project: "run" moves the root 2 m forward (and 0.3 m up) in a
// second, "side" 2 m to the left, "turn" yaws it 90 degrees, "still" does nothing.
struct RootRun {
    TempProject project;
    World world;
    Entity e;
    Animator* a = nullptr;
    const Baked& p = *person();
    RootRun(RootMotionMode mode, const char* clip, float fade = 0.0f) {
        ensure_builtin_components();
        REQUIRE(fs::write_bytes("hero.rig.glb", p.glb.data(), p.glb.size()));
        auto write = [](const char* file, const char* keys) {
            const std::string text =
                std::string(R"({"format":"factoria.anim3d/1","duration":1.0,"loop":true,"tracks":[)") + keys + "]}";
            REQUIRE(fs::write_text(file, text));
        };
        write("run.anim.json",
              R"({"bone":"root","channel":"translation","keys":[{"t":0,"value":[0,0,0]},{"t":1,"value":[0,0.3,2]}]})");
        write("side.anim.json",
              R"({"bone":"root","channel":"translation","keys":[{"t":0,"value":[0,0,0]},{"t":1,"value":[2,0,0]}]})");
        write("turn.anim.json",
              R"({"bone":"root","channel":"rotation","keys":[{"t":0,"value":[0,0,0]},{"t":1,"value":[0,90,0]}]})");
        write("still.anim.json",
              R"({"bone":"head","channel":"rotation","keys":[{"t":0,"value":[0,0,0]},{"t":1,"value":[10,0,0]}]})");
        e = world.create("hero", "hero");
        world.add<MeshRenderer>(e).mesh = "hero.rig.glb";
        a = &world.add<Animator>(e);
        a->clips =
            J(R"({"run":"run.anim.json","side":"side.anim.json","turn":"turn.anim.json","still":"still.anim.json"})");
        a->clip = clip;
        a->fade = fade;
        a->rootMotion = mode;
    }
    void step(float dt) { update_animators(world, dt); }
    // Where a bone's rest head ends up in the pose (model space).
    Vec3 head(const char* bone) const {
        const int node = p.node(bone);
        return a->palette.at(std::size_t(p.rig.boneOfNode[std::size_t(node)])).transform_point(p.rig.rest_head(node));
    }
};

}  // namespace

TEST_CASE("root motion: a planar clip hands over its x, z movement step by step and the pose stays in place") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree loads no glTF skeleton
    RootRun r(RootMotionMode::Planar, "run");
    const Vec3 rest = r.p.rig.rest_head(r.p.node("root"));
    Vec3 sum{0, 0, 0};
    for (int i = 0; i < 4; ++i) {
        r.step(0.25f);
        CHECK(r.a->rootDelta.x == doctest::Approx(0.0f).epsilon(1e-3));
        CHECK(r.a->rootDelta.y == 0.0f);  // planar: no vertical part
        CHECK(r.a->rootDelta.z == doctest::Approx(0.5f).epsilon(1e-3));
        CHECK(r.a->rootYawDelta == doctest::Approx(0.0f).epsilon(1e-3));
        CHECK(r.a->rt.rootPending);
        sum = sum + r.a->rootDelta;
        // The visible pose has the extracted part removed: the root does not walk away from the entity's origin.
        CHECK(r.head("root").z == doctest::Approx(rest.z).epsilon(1e-3));
        CHECK(r.head("root").x == doctest::Approx(rest.x).epsilon(1e-3));
        // ...and keeps the clip's height: the 0.3 m rise stays in the pose (the fourth step ends at the loop's start again).
        if (i < 3) CHECK(r.head("root").y == doctest::Approx(rest.y + 0.075f * float(i + 1)).epsilon(0.01));
    }
    CHECK(sum.z == doctest::Approx(2.0f).epsilon(1e-3));
}

TEST_CASE("root motion: full also takes the vertical part, off takes nothing") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree loads no glTF skeleton
    {
        RootRun r(RootMotionMode::Full, "run");
        const Vec3 rest = r.p.rig.rest_head(r.p.node("root"));
        r.step(0.5f);
        CHECK(r.a->rootDelta.y == doctest::Approx(0.15f).epsilon(1e-3));
        CHECK(r.a->rootDelta.z == doctest::Approx(1.0f).epsilon(1e-3));
        CHECK(r.head("root").y == doctest::Approx(rest.y).epsilon(1e-3));
    }
    {
        RootRun r(RootMotionMode::Off, "run");
        const Vec3 rest = r.p.rig.rest_head(r.p.node("root"));
        r.step(0.5f);
        CHECK(r.a->rootDelta.z == 0.0f);
        CHECK_FALSE(r.a->rt.rootPending);
        CHECK(r.head("root").z ==
              doctest::Approx(rest.z + 1.0f).epsilon(1e-3));  // the clip plays in place of nothing: the pose moves
    }
}

TEST_CASE("root motion: a turn of the root is the yaw delta, in degrees") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree loads no glTF skeleton
    RootRun r(RootMotionMode::Planar, "turn");
    float total = 0.0f;
    for (int i = 0; i < 4; ++i) {
        r.step(0.25f);
        CHECK(r.a->rootYawDelta == doctest::Approx(22.5f).epsilon(0.01));
        total += r.a->rootYawDelta;
    }
    CHECK(total == doctest::Approx(90.0f).epsilon(0.01));
}

TEST_CASE("root motion: a loop wrap adds the end of the clip and its start, and the sum over a long run is exact") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree loads no glTF skeleton
    RootRun r(RootMotionMode::Planar, "run");
    r.step(0.75f);
    CHECK(r.a->rootDelta.z == doctest::Approx(1.5f).epsilon(1e-3));
    r.step(0.75f);  // 0.75 -> 1.5: 0.25 s to the end of the clip and 0.5 s from its start
    CHECK(r.a->rootDelta.z == doctest::Approx(1.5f).epsilon(1e-3));
    float total = 3.0f;
    for (int i = 0; i < 40; ++i) {
        r.step(0.1f);
        total += r.a->rootDelta.z;
    }
    CHECK(total == doctest::Approx(3.0f + 8.0f).epsilon(1e-3));  // 4 s more at 2 m/s
}

TEST_CASE("root motion: a cross-fade blends the two clips' movement with the fade weight") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree loads no glTF skeleton
    RootRun r(RootMotionMode::Planar, "run", 0.5f);
    r.step(0.25f);
    r.a->clip = "side";
    r.step(0.125f);  // the fade starts: weights add up to 1
    const Vec3 d1 = r.a->rootDelta;
    CHECK(d1.x > 0.01f);
    CHECK(d1.z > 0.01f);
    CHECK(d1.x / 0.25f + d1.z / 0.25f == doctest::Approx(1.0f).epsilon(1e-3));  // each clip moves 0.25 m this step
    r.step(0.125f);
    const Vec3 d2 = r.a->rootDelta;
    CHECK(d2.x > d1.x);  // the new clip weighs more as the fade goes on
    CHECK(d2.z < d1.z);
    for (int i = 0; i < 4; ++i) r.step(0.125f);  // the fade (0.5 s) is over
    CHECK(r.a->rootDelta.x == doctest::Approx(0.25f).epsilon(1e-3));
    CHECK(r.a->rootDelta.z == doctest::Approx(0.0f).epsilon(1e-3));

    // A switch with no fade has no jump: the first step moves the new clip by one step only.
    RootRun q(RootMotionMode::Planar, "run");
    q.step(0.5f);
    q.a->clip = "side";
    q.step(0.25f);
    CHECK(q.a->rootDelta.x == doctest::Approx(0.5f).epsilon(1e-3));
    CHECK(q.a->rootDelta.z == doctest::Approx(0.0f).epsilon(1e-3));
}

TEST_CASE("root motion: a seek gives no jump, the step after it moves on from the new time") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree loads no glTF skeleton
    RootRun r(RootMotionMode::Planar, "run");
    r.step(0.25f);
    r.a->time = 0.8f;
    r.step(0.1f);
    CHECK(r.a->rootDelta.z == 0.0f);
    CHECK_FALSE(r.a->rt.rootPending);
    r.step(0.1f);
    CHECK(r.a->rootDelta.z == doctest::Approx(0.2f).epsilon(1e-3));
    // The pose still has no extracted part after the seek.
    CHECK(r.head("root").z == doctest::Approx(r.p.rig.rest_head(r.p.node("root")).z).epsilon(1e-3));
    // A stopped Animator moves nothing.
    r.a->playing = false;
    r.step(0.1f);
    CHECK(r.a->rootDelta.z == 0.0f);
}

TEST_CASE("root motion: a clip with no root track moves nothing, the root bone can be named, two runs agree") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree loads no glTF skeleton
    {
        RootRun r(RootMotionMode::Full, "still");
        r.step(0.25f);
        CHECK(r.a->rootDelta.x == 0.0f);
        CHECK(r.a->rootDelta.y == 0.0f);
        CHECK(r.a->rootDelta.z == 0.0f);
    }
    {
        RootRun r(RootMotionMode::Planar, "run");
        r.a->rootBone = "nonesuch";  // an unknown name warns (log) and takes no root motion
        r.step(0.25f);
        CHECK(r.a->rootDelta.z == 0.0f);
        CHECK_FALSE(r.a->rt.rootPending);
        r.a->rootBone = "root";  // naming the bone resolves it again
        r.step(0.25f);
        CHECK(r.a->rootDelta.z == doctest::Approx(0.5f).epsilon(1e-3));
    }
    auto run = [] {
        RootRun r(RootMotionMode::Planar, "run", 0.3f);
        std::vector<float> out;
        for (int i = 0; i < 30; ++i) {
            if (i == 7) r.a->clip = "turn";
            if (i == 15) r.a->time = 0.2f;
            r.step(0.07f);
            out.push_back(r.a->rootDelta.x);
            out.push_back(r.a->rootDelta.z);
            out.push_back(r.a->rootYawDelta);
        }
        return out;
    };
    const std::vector<float> one = run(), two = run();
    CHECK(one == two);
}

TEST_CASE("root motion: rootMotion and rootBone are saved, the last step's movement is not") {
    ensure_builtin_components();
    const TypeInfo& t = *TypeRegistry::global().find("Animator");
    Animator a;
    a.rootMotion = RootMotionMode::Planar;
    a.rootBone = "hips";
    a.rootDelta = {1, 2, 3};
    a.rootYawDelta = 5.0f;
    Json j = object_to_json(t, &a, false, false);
    CHECK(j["rootMotion"] == "planar");
    CHECK(j["rootBone"] == "hips");
    CHECK_FALSE(j.contains("rootDelta"));
    CHECK_FALSE(j.contains("rootYawDelta"));
    Animator b;
    REQUIRE(object_patch_from_json(t, &b, j).ok());
    CHECK(b.rootMotion == RootMotionMode::Planar);
    CHECK(b.rootBone == "hips");
    // The runtime fields can be read in the inspector's JSON.
    const Json live = object_to_json(t, &a, true, true);
    CHECK(live["rootDelta"][2] == 3);
    CHECK(live["rootYawDelta"] == 5);
    Animator off;
    CHECK(object_to_json(t, &off, false, false).contains("rootMotion") == false);
}

TEST_CASE("anim3d_root_motion: the clip's root travel and mean ground speed") {
    Anim3DClip clip;
    clip.duration = 2.0f;
    CHECK_FALSE(anim3d_root_motion(clip).found);
    Anim3DTrack tr;
    tr.bone = "root";
    tr.channel = Anim3DChannel::Translation;
    ClipKey k0, k1;
    k0.t = 0.0f;
    k0.value = {0, 1, 0, 0};
    k1.t = 2.0f;
    k1.value = {3, 1.5f, 4, 0};
    tr.keys = {k0, k1};
    clip.tracks.push_back(tr);
    const Anim3DRootMotion m = anim3d_root_motion(clip);
    REQUIRE(m.found);
    CHECK(m.bone == "root");
    CHECK(m.displacement.x == doctest::Approx(3.0f));
    CHECK(m.displacement.y == doctest::Approx(0.5f));
    CHECK(m.displacement.z == doctest::Approx(4.0f));
    CHECK(m.groundSpeed == doctest::Approx(2.5f));
}

TEST_CASE("anim3d_retarget: the root's travel scales with the leg-length ratio and with an explicit scale") {
    const Baked& p = *person();
    const Baked& k = *kid();
    Anim3DClip walk = generate(p, "walk");
    // The generated walk stays in place (its feet slide at groundSpeed): give its root a 2 m/s travel to retarget.
    bool found = false;
    for (Anim3DTrack& tr : walk.tracks)
        if (tr.bone == "root" && tr.channel == Anim3DChannel::Translation) {
            found = true;
            for (ClipKey& key : tr.keys) key.value[2] += 2.0f * key.t;
        }
    REQUIRE(found);
    const Anim3DRootMotion from = anim3d_root_motion(walk);
    REQUIRE(from.found);
    CHECK(from.groundSpeed == doctest::Approx(2.0f).epsilon(0.05));
    auto r = retarget_anim3d(walk, p.rig, k.rig);
    REQUIRE(r.ok());
    const Anim3DRootMotion to = anim3d_root_motion(r->clip);
    REQUIRE(to.found);
    CHECK(to.groundSpeed == doctest::Approx(from.groundSpeed * r->scale).epsilon(0.03));
    CHECK(to.displacement.z == doctest::Approx(from.displacement.z * r->scale).epsilon(0.03));
    RetargetOptions two;
    two.scale = 2.0f;
    auto t = retarget_anim3d(walk, p.rig, k.rig, two);
    REQUIRE(t.ok());
    CHECK(anim3d_root_motion(t->clip).groundSpeed == doctest::Approx(from.groundSpeed * 2.0f).epsilon(0.03));
}

// ---------------------------------------------------------------------------------------- retargeting between rest poses --
namespace {

// A copy of `base` whose subtrees below the named bones rest turned about their heads: rest rotations stay identity, the
// rest pose differs (a T-pose against an A-pose).
std::shared_ptr<Baked> turned_rest(const Baked& base, const std::vector<std::pair<std::string, Quat>>& limbs) {
    auto out = std::make_shared<Baked>();
    out->sk = std::make_unique<SkeletonAsset>(*base.sk);
    SkeletonAsset& sk = *out->sk;
    for (const auto& [name, q] : limbs) {
        const int top = sk.find_node(name);
        REQUIRE_MESSAGE(top >= 0, name);
        for (std::size_t i = 0; i < sk.nodes.size(); ++i) {
            bool below = false;
            for (int p = sk.nodes[i].parent; p >= 0 && !below; p = sk.nodes[std::size_t(p)].parent) below = p == top;
            if (below) sk.nodes[i].translation = q.rotate(sk.nodes[i].translation);
            if (below || int(i) == top) sk.nodes[i].axis = q.rotate(sk.nodes[i].axis);
        }
    }
    out->rig = make_rig3d(sk);
    return out;
}

std::shared_ptr<Baked> a_pose() {
    static auto p = turned_rest(*person(), {{"arm_upper_l", Quat::axis_angle_deg({0, 0, 1}, -45)},
                                            {"arm_upper_r", Quat::axis_angle_deg({0, 0, 1}, 45)},
                                            {"arm_lower_l", Quat::axis_angle_deg({0, 1, 0}, -20)}});
    return p;
}

ClipKey rkey(float t, Vec3 euler, bool quat, ClipInterp interp = ClipInterp::Linear) {
    ClipKey k;
    k.t = t;
    k.interp = interp;
    if (quat) {
        const Quat q = Quat::from_euler_deg(euler);
        k.value = {q.x, q.y, q.z, q.w};
    } else {
        k.value = {euler.x, euler.y, euler.z, 0.0f};
    }
    return k;
}

// The left arm is raised over the head and swung, the elbow and the wrist bend; the right arm steps between two poses.
Anim3DClip arm_clip(bool quat) {
    Anim3DClip c;
    c.duration = 1.0f;
    c.quat = quat;
    c.templateName = "humanoid";
    auto track = [&](const char* bone, std::vector<ClipKey> keys) {
        c.tracks.push_back(Anim3DTrack{bone, Anim3DChannel::Rotation, std::move(keys), {}});
    };
    track("arm_upper_l", {rkey(0, {0, 0, 0}, quat), rkey(0.3f, {0, 30, 80}, quat), rkey(0.7f, {-50, -40, 130}, quat),
                          rkey(1, {20, 0, -30}, quat)});
    track("arm_lower_l", {rkey(0, {0, 0, 0}, quat), rkey(0.5f, {0, -70, 15}, quat), rkey(1, {0, -10, 0}, quat)});
    track("hand_l", {rkey(0, {0, 0, 0}, quat), rkey(1, {30, -20, 25}, quat)});
    track("arm_upper_r",
          {rkey(0, {0, 0, -10}, quat, ClipInterp::Step), rkey(0.5f, {20, 10, -60}, quat), rkey(1, {0, 0, -10}, quat)});
    return c;
}

PoseFrame frame_at(const Baked& b, const Anim3DClip& clip, float t) {
    Pose pose = b.rig.rest;
    sample_anim3d(clip, bind_anim3d(clip, *b.sk), *b.sk, t, pose);
    return pose_frame(*b.sk, pose);
}

float degrees_between(Vec3 a, Vec3 b) { return rotation_angle_deg(rotation_between(a, b)); }

// Model-space direction of the segment from `bone` to `next` ("" = the bone's own stored axis, turned by its pose).
Vec3 segment(const Baked& b, const PoseFrame& f, const char* bone, const char* next) {
    const std::size_t n = std::size_t(b.node(bone));
    if (!*next) return f.rot[n].rotate(b.rig.axis[n]);
    return f.pos[std::size_t(b.node(next))] - f.pos[n];
}

// The largest difference in degrees of the arms' directions between the two over the whole clip.
float worst_arm(const Baked& from, const Anim3DClip& source, const Baked& to, const Anim3DClip& made) {
    static const char* kParts[][2] = {{"arm_upper_l", "arm_lower_l"}, {"arm_lower_l", "hand_l"}, {"hand_l", ""},
                                      {"arm_upper_r", "arm_lower_r"}, {"arm_lower_r", "hand_r"}, {"hand_r", ""}};
    float worst = 0.0f;
    for (int i = 0; i <= 194; ++i) {
        const float t = source.duration * float(i) / 194.0f;
        const PoseFrame a = frame_at(from, source, t), b = frame_at(to, made, t);
        for (const auto& part : kParts)
            worst =
                std::max(worst, degrees_between(segment(from, a, part[0], part[1]), segment(to, b, part[0], part[1])));
    }
    return worst;
}

Anim3DClip retargeted(const Anim3DClip& clip, const Baked& from, const Baked& to, bool matchRest = true,
                      bool plant = true) {
    RetargetOptions opt;
    opt.matchRest = matchRest;
    opt.plantFeet = plant;
    auto r = retarget_anim3d(clip, from.rig, to.rig, opt);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    return r->clip;
}

const Anim3DTrack* rotation_of(const Anim3DClip& c, const char* bone) {
    for (const Anim3DTrack& t : c.tracks)
        if (t.bone == bone && t.channel == Anim3DChannel::Rotation) return &t;
    return nullptr;
}

}  // namespace

TEST_CASE("anim3d_retarget: bones without a role and strands of a chain keep to their own counterpart") {
    // Two models of one program: fingers without a role, and two strands of hair that share role, index and side.
    const auto skeleton = [](std::vector<std::string> fingers, int segments) {
        SkeletonAsset sk = *person()->sk;
        const int hand = person()->node("hand_l"), head = person()->node("head");
        const auto add = [&](SkelNode n) {
            sk.nodes.push_back(std::move(n));
            sk.skins[0].joints.push_back(int(sk.nodes.size()) - 1);
            sk.skins[0].inverseBind.push_back(sk.skins[0].inverseBind.front());
        };
        for (const std::string& name : fingers) {
            SkelNode n;
            n.name = name;
            n.parent = hand;
            add(n);
        }
        for (int strand = 0; strand < 2; ++strand)
            for (int k = 1; k <= segments; ++k) {
                SkelNode n;
                n.name = std::format("hair{}_{}", strand + 1, k);
                n.parent = k == 1 ? head : int(sk.nodes.size()) - 1;
                n.role = "chain";
                n.roleIndex = k;
                n.chain = "hair";
                n.chainIndex = strand;
                add(n);
            }
        return sk;
    };
    Anim3DClip clip;
    clip.duration = 1.0f;
    clip.quat = true;
    float angle = 10.0f;
    for (const char* bone : {"index_l", "thumb_l", "hair1_1", "hair1_2", "hair2_1", "hair2_2"}) {
        Anim3DTrack t;
        t.bone = bone;
        t.channel = Anim3DChannel::Rotation;
        t.keys = {rkey(0, {angle, 0, 0}, true)};
        clip.tracks.push_back(t);
        angle += 10.0f;
    }
    const auto turn = [](const Anim3DClip& c, const char* bone) {
        const Anim3DTrack* t = rotation_of(c, bone);
        if (!t) return -1.0f;
        const auto& v = t->keys.front().value;
        return rotation_angle_deg(Quat{v[0], v[1], v[2], v[3]});
    };
    const SkeletonAsset source = skeleton({"index_l", "thumb_l"}, 2);
    const Rig3D from = make_rig3d(source);
    CHECK(from.find_role("", 0, "") == -1);
    CHECK(from.chain("").empty());

    // The same bones in another order, plus one the clip does not know.
    const SkeletonAsset same = skeleton({"ring_l", "thumb_l", "index_l"}, 2);
    auto r = retarget_anim3d(clip, from, make_rig3d(same));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    CHECK(r->clip.tracks.size() == 6);
    CHECK(r->dropped.empty());
    CHECK(turn(r->clip, "index_l") == doctest::Approx(10.0f).epsilon(0.01));
    CHECK(turn(r->clip, "thumb_l") == doctest::Approx(20.0f).epsilon(0.01));
    CHECK(turn(r->clip, "hair1_2") == doctest::Approx(40.0f).epsilon(0.01));
    CHECK(turn(r->clip, "hair2_1") == doctest::Approx(50.0f).epsilon(0.01));

    // Other finger names are dropped, and each strand shares out its own bend.
    const SkeletonAsset other = skeleton({"f_1", "f_2"}, 1);
    auto o = retarget_anim3d(clip, from, make_rig3d(other));
    REQUIRE_MESSAGE(o.ok(), (o.ok() ? std::string() : o.error().to_string()));
    CHECK(o->clip.tracks.size() == 2);
    CHECK(o->dropped == std::vector<std::string>{"index_l", "thumb_l"});
    CHECK(turn(o->clip, "hair1_1") == doctest::Approx(70.0f).epsilon(0.01));
    CHECK(turn(o->clip, "hair2_1") == doctest::Approx(110.0f).epsilon(0.01));
}

TEST_CASE("anim3d_retarget: a T-pose clip and an A-pose clip keep the arms' directions on the other rig") {
    const Baked& t = *person();
    const Baked& a = *a_pose();
    for (bool quat : {true, false}) {
        CAPTURE(quat);
        const Anim3DClip clip = arm_clip(quat);
        const Anim3DClip toA = retargeted(clip, t, a);
        CHECK(worst_arm(t, clip, a, toA) < 0.5f);
        const Anim3DClip toT = retargeted(clip, a, t);
        CHECK(worst_arm(a, clip, t, toT) < 0.5f);
        // Copying the rotations keeps the difference of the rest poses.
        const Anim3DClip copied = retargeted(clip, t, a, false);
        CHECK(worst_arm(t, clip, a, copied) > 40.0f);
        // The step track is still a step.
        const Anim3DTrack* right = rotation_of(toA, "arm_upper_r");
        REQUIRE(right);
        CHECK(right->keys.front().interp == ClipInterp::Step);
        CHECK(right->keys[1].t == doctest::Approx(0.5f));
    }
    // A quaternion key's tangents take the same constant factors as its value.
    Anim3DClip curve = arm_clip(true);
    curve.tracks[0].keys[0].interp = ClipInterp::Bezier;
    curve.tracks[0].keys[0].outTan = curve.tracks[0].keys[1].value;
    const Anim3DClip bent = retargeted(curve, t, a);
    const Anim3DTrack* left = rotation_of(bent, "arm_upper_l");
    REQUIRE(left);
    for (std::size_t c = 0; c < 4; ++c)
        CHECK(left->keys[0].outTan[c] == doctest::Approx(left->keys[1].value[c]).epsilon(1e-5));
    auto r = retarget_anim3d(arm_clip(true), t.rig, a.rig);
    REQUIRE(r.ok());
    REQUIRE(r->compensated.size() == 4);
    CHECK(r->compensated[0].bone == "arm_upper_l");
    CHECK(r->compensated[0].degrees == doctest::Approx(45.0f).epsilon(0.02));
    CHECK_FALSE(r->notes.empty());
}

TEST_CASE("anim3d_retarget: matchRest false copies the rotations, and equal rests give the same clip either way") {
    const Baked& t = *person();
    for (bool quat : {true, false}) {
        CAPTURE(quat);
        const Anim3DClip clip = arm_clip(quat);
        const Anim3DClip copied = retargeted(clip, t, *a_pose(), false);
        REQUIRE(copied.tracks.size() == clip.tracks.size());
        for (const Anim3DTrack& tr : clip.tracks) {
            const Anim3DTrack* got = rotation_of(copied, tr.bone.c_str());
            REQUIRE(got);
            REQUIRE(got->keys.size() == tr.keys.size());
            for (std::size_t i = 0; i < tr.keys.size(); ++i) CHECK(got->keys[i].value == tr.keys[i].value);
        }
    }
    const Anim3DClip walk = generate(t, "walk");
    const Baked& k = *kid();
    auto same = turned_rest(t, {{"arm_upper_l", Quat::axis_angle_deg({0, 0, 1}, -0.6f)}});  // under 1 degree: none
    for (const Baked* to : {&t, static_cast<const Baked*>(same.get())}) {
        auto on = retarget_anim3d(walk, t.rig, to->rig);
        REQUIRE(on.ok());
        CHECK(on->compensated.empty());
        CHECK(anim3d_to_json(on->clip).dump() == anim3d_to_json(retargeted(walk, t, *to, false)).dump());
    }
    // Other proportions rest in the same directions within the tolerance or are turned: never a dropped plant.
    CHECK(retargeted(walk, t, k).contacts.size() == 2);
}

TEST_CASE("anim3d_retarget: a bone the clip does not move is turned to the source's rest") {
    const Baked& t = *person();
    const Baked& a = *a_pose();
    for (bool quat : {true, false}) {
        CAPTURE(quat);
        Anim3DClip clip;
        clip.duration = 1.0f;
        clip.quat = quat;
        clip.tracks.push_back(
            Anim3DTrack{"head", Anim3DChannel::Rotation, {rkey(0, {0, 0, 0}, quat), rkey(1, {20, 0, 0}, quat)}, {}});
        const Anim3DClip made = retargeted(clip, t, a);
        CHECK(rotation_of(made, "arm_upper_l"));
        CHECK(rotation_of(made, "arm_lower_l"));
        CHECK_FALSE(rotation_of(made, "hand_l"));  // inherits the forearm's turn
        CHECK(worst_arm(t, clip, a, made) < 0.5f);
    }
}

TEST_CASE("anim3d_retarget: additive differences and translations turn with the rest pose") {
    const Baked& t = *person();
    const Baked& a = *a_pose();
    for (bool quat : {true, false}) {
        CAPTURE(quat);
        const Anim3DClip base = arm_clip(quat);
        Anim3DClip add;
        add.duration = 1.0f;
        add.quat = quat;
        add.additive = J(R"({"reference":"rest"})");
        add.tracks.push_back(Anim3DTrack{
            "arm_upper_l", Anim3DChannel::Rotation, {rkey(0, {0, 0, 0}, quat), rkey(1, {25, 35, 20}, quat)}, {}});
        add.tracks.push_back(Anim3DTrack{"hand_l", Anim3DChannel::Rotation, {rkey(0, {10, 0, 30}, quat)}, {}});
        ClipKey shift;
        shift.value = {0.0f, 0.08f, 0.02f, 0.0f};
        add.tracks.push_back(Anim3DTrack{"arm_lower_l", Anim3DChannel::Translation, {shift}, {}});
        const Anim3DClip baseMade = retargeted(base, t, a), addMade = retargeted(add, t, a);
        CHECK(addMade.tracks.size() == add.tracks.size());  // a missing difference is no difference: no constant tracks
        for (float at : {0.0f, 0.35f, 0.8f, 1.0f}) {
            auto shown = [&](const Baked& b, const Anim3DClip& under, const Anim3DClip& over) {
                Pose pose = b.rig.rest, sampled = b.rig.rest;
                sample_anim3d(under, bind_anim3d(under, *b.sk), *b.sk, at, pose);
                sample_anim3d(over, bind_anim3d(over, *b.sk), *b.sk, at, sampled);
                add_pose_difference(b.rig.rest, sampled, pose);
                return pose_frame(*b.sk, pose);
            };
            const PoseFrame s = shown(t, base, add), m = shown(a, baseMade, addMade);
            CAPTURE(at);
            CHECK(degrees_between(segment(t, s, "hand_l", ""), segment(a, m, "hand_l", "")) < 0.5f);
            CHECK(degrees_between(segment(t, s, "arm_upper_r", "arm_lower_r"),
                                  segment(a, m, "arm_upper_r", "arm_lower_r")) < 0.5f);
        }
        // The elbow's shift is the same in model space: it is stored in the upper arm's turned frame.
        Anim3DClip still = add;
        still.tracks.erase(still.tracks.begin(), still.tracks.begin() + 2);
        still.additive = Json();
        const Anim3DClip stillMade = retargeted(still, t, a);
        const Vec3 moved = segment(a, frame_at(a, stillMade, 0), "arm_upper_l", "arm_lower_l");
        const Vec3 wanted = segment(t, frame_at(t, still, 0), "arm_upper_l", "arm_lower_l");
        CHECK(length(moved - wanted) < 1e-3f);
    }
}

TEST_CASE("anim3d_retarget: a planted sole stays flat under legs that rest spread apart") {
    const Baked& t = *person();
    auto spread = turned_rest(
        t, {{"thigh_l", Quat::axis_angle_deg({0, 0, 1}, 12)}, {"thigh_r", Quat::axis_angle_deg({0, 0, 1}, -12)}});
    const Anim3DClip walk = generate(t, "walk");
    for (bool plant : {true, false}) {
        CAPTURE(plant);
        const Anim3DClip made = retargeted(walk, t, *spread, true, plant);
        float worst = 0.0f, shin = 0.0f;
        for (int i = 0; i <= 60; ++i) {
            const float at = walk.duration * float(i) / 60.0f;
            const PoseFrame s = frame_at(t, walk, at), m = frame_at(*spread, made, at);
            for (const char* foot : {"foot_l", "foot_r"}) {
                const Vec3 up = s.rot[std::size_t(t.node(foot))].rotate({0, 1, 0});
                worst = std::max(worst, degrees_between(up, m.rot[std::size_t(spread->node(foot))].rotate({0, 1, 0})));
            }
            shin = std::max(
                shin, degrees_between(segment(t, s, "shin_l", "foot_l"), segment(*spread, m, "shin_l", "foot_l")));
        }
        CHECK(worst < 0.5f);
        if (!plant) CHECK(shin < 0.5f);
    }
}

TEST_CASE("anim3d_retarget: a split upper arm takes the whole turn and keeps the total bend") {
    const Baked& t = *person();
    // The A-pose rig with its left upper arm in two bones.
    auto split = turned_rest(t, {{"arm_upper_l", Quat::axis_angle_deg({0, 0, 1}, -45)}});
    SkeletonAsset& sk = *split->sk;
    const int upper = sk.find_node("arm_upper_l"), lower = sk.find_node("arm_lower_l");
    REQUIRE(upper >= 0);
    REQUIRE(lower >= 0);
    SkelNode half = sk.nodes[std::size_t(upper)];
    half.name = "arm_upper_2_l";
    half.roleIndex = 2;
    half.parent = upper;
    half.translation = sk.nodes[std::size_t(lower)].translation * 0.5f;
    half.length *= 0.5f;
    sk.nodes[std::size_t(upper)].name = "arm_upper_1_l";
    sk.nodes[std::size_t(upper)].roleIndex = 1;
    sk.nodes[std::size_t(upper)].length *= 0.5f;
    sk.nodes[std::size_t(lower)].translation = half.translation;
    const int added = int(sk.nodes.size());
    sk.nodes.push_back(half);
    sk.nodes[std::size_t(lower)].parent = added;
    sk.order.insert(std::find(sk.order.begin(), sk.order.end(), upper) + 1, added);
    auto& joints = sk.skins[0].joints;
    joints.insert(std::find(joints.begin(), joints.end(), upper) + 1, added);
    sk.skins[0].inverseBind.resize(joints.size());
    split->rig = make_rig3d(sk);

    for (bool quat : {true, false}) {
        CAPTURE(quat);
        const Anim3DClip clip = arm_clip(quat);
        const Anim3DClip made = retargeted(clip, t, *split);
        REQUIRE(rotation_of(made, "arm_upper_1_l"));
        REQUIRE(rotation_of(made, "arm_upper_2_l"));
        float worst = 0.0f;
        // At the source's key times (the chain's keys are those) the forearm and the hand point as the source's.
        for (float at : {0.0f, 0.3f, 0.7f, 1.0f}) {
            const PoseFrame s = frame_at(t, clip, at), m = frame_at(*split, made, at);
            worst = std::max(worst, degrees_between(segment(t, s, "arm_lower_l", "hand_l"),
                                                    segment(*split, m, "arm_lower_l", "hand_l")));
            worst = std::max(worst, degrees_between(segment(t, s, "hand_l", ""), segment(*split, m, "hand_l", "")));
        }
        CHECK(worst < 0.5f);
        // At rest the two bones make one straight arm along the source's.
        const PoseFrame m = frame_at(*split, made, 0);
        CHECK(degrees_between(segment(*split, m, "arm_upper_1_l", "arm_upper_2_l"), {1, 0, 0}) < 1.0f);
        CHECK(degrees_between(segment(*split, m, "arm_upper_2_l", "arm_lower_l"), {1, 0, 0}) < 1.0f);
        // And back to one bone.
        const Anim3DClip back = retargeted(made, *split, t);
        const PoseFrame s = frame_at(t, clip, 0.3f), b = frame_at(t, back, 0.3f);
        CHECK(degrees_between(segment(t, s, "hand_l", ""), segment(t, b, "hand_l", "")) < 0.5f);
    }
}

TEST_CASE("anim3d_retarget: a limb that rests the opposite way gets a fixed half turn") {
    const Baked& t = *person();
    auto back = turned_rest(t, {{"arm_upper_l", Quat::axis_angle_deg({0, 0, 1}, 180)}});
    const Anim3DClip clip = arm_clip(true);
    const Anim3DClip one = retargeted(clip, t, *back), two = retargeted(clip, t, *back);
    CHECK(anim3d_to_json(one).dump() == anim3d_to_json(two).dump());
    CHECK(worst_arm(t, clip, *back, one) < 0.5f);
}
