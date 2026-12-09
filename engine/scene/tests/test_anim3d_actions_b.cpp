// The generated actions wave, climb, sit, turn and push (anim3d_gen_actions_b.cpp), and the continuity of rotation keys.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <format>
#include <memory>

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
// A person with short arms (0.5 long against a 0.9 leg): the widest rung is more than the arm can span from one place.
const char* kShortArms = R"({"format":"factoria.model/1","nodes":[
  {"op":"box","size":[0.36,0.2,0.2],"position":[0,0.95,0],"part":"pelvis"},
  {"op":"box","size":[0.4,0.5,0.22],"position":[0,1.3,0],"part":"torso"},
  {"op":"box","size":[0.1,0.1,0.1],"position":[0,1.6,0],"part":"neck"},
  {"op":"box","size":[0.22,0.25,0.22],"position":[0,1.77,0.02],"part":"head"},
  {"op":"box","size":[0.5,0.1,0.1],"position":[0.45,1.5,0],"part":"arm_l"},
  {"op":"box","size":[0.5,0.1,0.1],"position":[-0.45,1.5,0],"part":"arm_r"},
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
std::shared_ptr<Baked> short_arms() {
    static auto p = bake(kShortArms, "humanoid");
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

Anim3DClip generate(const Baked& b, const char* kind, const char* params = "{}") {
    auto r = generate_anim3d(b.rig, kind, J(params));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    return *r;
}

std::string failure(const Baked& b, const char* kind, const char* params = "{}") {
    auto r = generate_anim3d(b.rig, kind, J(params));
    REQUIRE_FALSE(r.ok());
    return r.error().to_string();
}

PoseFrame frame_at(const Baked& b, const Anim3DClip& clip, float t) {
    Pose pose = b.rig.rest;
    sample_anim3d(clip, bind_anim3d(clip, *b.sk), *b.sk, t, pose);
    return pose_frame(*b.sk, pose);
}
Vec3 head_at(const Baked& b, const Anim3DClip& clip, const char* bone, float t) {
    return frame_at(b, clip, t).pos[std::size_t(b.node(bone))];
}

float event_time(const Anim3DClip& clip, const char* name) {
    for (const ClipEvent& e : clip.events)
        if (e.name == name) return e.t;
    return -1.0f;
}

// Every foot of the contacts sits where it rests while the contact lasts (a margin inside it).
void check_planted(const Baked& b, const Anim3DClip& clip, float tol) {
    REQUIRE_FALSE(clip.contacts.empty());
    for (const Anim3DContact& c : clip.contacts) {
        const Vec3 rest = b.rig.rest_head(b.node(c.bone.c_str()));
        int samples = 0;
        for (float t = c.from + 0.02f; t <= c.to - 0.02f; t += 0.03f) {
            const Vec3 p = head_at(b, clip, c.bone.c_str(), t);
            INFO(c.bone << " at " << t);
            CHECK(length(p - rest) <= tol);
            ++samples;
        }
        CHECK(samples > 2);
    }
}

// Samples of a contact (a stretch that may wrap through the end of a looping clip) a margin inside it.
std::vector<float> contact_times(const Anim3DClip& clip, const Anim3DContact& c) {
    std::vector<float> out;
    const float len = c.to >= c.from ? c.to - c.from : c.to + clip.duration - c.from;
    for (float d = 0.03f; d <= len - 0.03f; d += 0.04f) out.push_back(std::fmod(c.from + d, clip.duration));
    return out;
}

// Every limb of the contacts keeps its place in the world while the contact lasts: it moves back at `vel` (model units
// per second, the speed the game moves the entity at), within `tol`.
void check_slide(const Baked& b, const Anim3DClip& clip, Vec3 vel, float tol) {
    REQUIRE_FALSE(clip.contacts.empty());
    for (const Anim3DContact& c : clip.contacts) {
        const std::vector<float> ts = contact_times(clip, c);
        if (ts.size() < 2) continue;  // a stand of a few frames
        const Vec3 p0 = head_at(b, clip, c.bone.c_str(), ts[0]);
        for (float t : ts) {
            const float dt = t >= ts[0] ? t - ts[0] : t + clip.duration - ts[0];
            INFO(c.bone << " at " << t);
            CHECK(length(head_at(b, clip, c.bone.c_str(), t) - (p0 + vel * dt)) <= tol);
        }
    }
}

// No rotation key turns more than `maxJump` degrees on any axis from the one before it.
void check_continuous(const Anim3DClip& clip, float maxJump) {
    for (const Anim3DTrack& tr : clip.tracks) {
        if (tr.channel != Anim3DChannel::Rotation) continue;
        for (std::size_t i = 1; i < tr.keys.size(); ++i)
            for (int k = 0; k < 3; ++k) {
                INFO(tr.bone << " key " << i << " axis " << k);
                CHECK(std::fabs(tr.keys[i].value[k] - tr.keys[i - 1].value[k]) <= maxJump);
            }
    }
}

// How many times `bone` swings out and back along an axis, ignoring wobbles smaller than 3 cm.
int count_peaks(const Baked& b, const Anim3DClip& clip, const char* bone, int axis) {
    int peaks = 0;
    bool rising = false;
    float extreme = 0.0f;
    bool first = true;
    for (float t = 0.0f; t <= clip.duration; t += 0.01f) {
        const Vec3 p = head_at(b, clip, bone, t);
        const float v = axis == 0 ? p.x : axis == 1 ? p.y : p.z;
        if (first) {
            extreme = v;
            first = false;
        } else if (rising) {
            extreme = std::max(extreme, v);
            if (v < extreme - 0.03f) {
                ++peaks;
                rising = false;
                extreme = v;
            }
        } else {
            extreme = std::min(extreme, v);
            if (v > extreme + 0.03f) {
                rising = true;
                extreme = v;
            }
        }
    }
    return peaks;
}

}  // namespace

TEST_CASE("anim3d_gen actions B: every kind makes a clip on each template it supports, the same bytes every time") {
    struct Case {
        const char* kind;
        std::vector<std::shared_ptr<Baked>> rigs;
    };
    const std::vector<Case> cases = {{"wave", {person(), bird()}},
                                     {"climb", {person()}},
                                     {"sit", {person(), dog(), bird()}},
                                     {"turn", {person(), dog(), bird()}},
                                     {"push", {person(), dog()}}};
    for (const Case& c : cases)
        for (auto bk : c.rigs) {
            INFO(c.kind << " on " << bk->rig.templateName);
            const Anim3DClip a = generate(*bk, c.kind);
            const Anim3DClip b = generate(*bk, c.kind);
            CHECK_FALSE(a.tracks.empty());
            CHECK(a.duration > 0.2f);
            CHECK(a.generated["kind"].get<std::string>() == c.kind);
            CHECK(anim3d_to_json(a).dump() == anim3d_to_json(b).dump());
            const Anim3DClip again = generate(*bk, c.kind, a.generated["params"].dump().c_str());
            CHECK(again.tracks.size() == a.tracks.size());
            CHECK(again.duration == doctest::Approx(a.duration));
            CHECK(check_anim3d_rig(a, bk->rig).empty());
            check_continuous(a, 100.0f);
        }
    CHECK(anim3d_generator_kinds().size() == 17);
}

TEST_CASE("anim3d_gen actions B: a wave raises one hand above the head and sways it the number of times asked") {
    const Baked& p = *person();
    const float headY = p.rig.rest_head(p.node("head")).y;
    const Anim3DClip once = generate(p, "wave", R"({"waves":3,"duration":2.5})");
    CHECK_FALSE(once.loop);
    const float mid = once.duration * 0.5f;
    CHECK(head_at(p, once, "hand_r", mid).y > headY);
    CHECK(head_at(p, once, "hand_r", 0.0f).y < headY - 0.5f);
    CHECK(head_at(p, once, "hand_r", once.duration).y < headY - 0.5f);
    // The other arm stays down and the feet stay planted.
    for (float t : {0.0f, mid}) CHECK(head_at(p, once, "hand_l", t).y < headY - 0.5f);
    CHECK(count_peaks(p, once, "hand_r", 0) == 3);
    float lo = 1e9f, hi = -1e9f;
    for (float t = 0.5f; t <= 2.0f; t += 0.02f) {
        lo = std::min(lo, head_at(p, once, "hand_r", t).x);
        hi = std::max(hi, head_at(p, once, "hand_r", t).x);
    }
    CHECK(hi - lo > 0.15f);
    for (const Anim3DContact& c : once.contacts) {
        const Vec3 rest = p.rig.rest_head(p.node(c.bone.c_str()));
        CHECK(length(head_at(p, once, c.bone.c_str(), mid) - rest) < 0.03f);
    }
    const Anim3DClip loop = generate(p, "wave", R"({"side":"l","waves":4,"loop":true,"duration":1.6})");
    CHECK(loop.loop);
    CHECK(head_at(p, loop, "hand_l", 0.4f).y > headY);
    CHECK(count_peaks(p, loop, "hand_l", 0) >= 3);
    // A fractional number of waves is rounded in a loop so its ends meet.
    const Anim3DClip frac = generate(p, "wave", R"({"loop":true,"waves":2.3})");
    CHECK(frac.generated["params"]["waves"].get<double>() == doctest::Approx(2.0));
    for (const Anim3DTrack& tr : frac.tracks)
        for (int k = 0; k < 3; ++k)
            CHECK(tr.keys.front().value[k] == doctest::Approx(tr.keys.back().value[k]).epsilon(1e-3));
    CHECK(generate(p, "wave", R"({"loop":false,"waves":2.3})").generated["params"]["waves"].get<double>() ==
          doctest::Approx(2.3));
    CHECK(length(head_at(p, loop, "hand_l", 0.0f) - head_at(p, loop, "hand_l", loop.duration)) < 0.02f);
    // A bird flaps the wing it is asked to and leaves the other at rest.
    const Baked& b = *bird();
    const Anim3DClip flap = generate(b, "wave", R"({"side":"l","waves":2,"duration":2})");
    const Vec3 restTip = b.rig.rest_head(b.node("hand_l"));
    float up = -1e9f;
    for (float t = 0.0f; t <= flap.duration; t += 0.02f) up = std::max(up, head_at(b, flap, "hand_l", t).y);
    CHECK(up > restTip.y + 0.15f);
    for (float t : {0.5f, 1.0f})
        CHECK(length(head_at(b, flap, "hand_r", t) - b.rig.rest_head(b.node("hand_r"))) < 0.02f);
    CHECK(failure(p, "wave", R"({"loop":"yes"})").find("true or false") != std::string::npos);
    CHECK(failure(p, "wave", R"({"side":"x"})").find("side") != std::string::npos);
}

TEST_CASE(
    "anim3d_gen actions B: a climb alternates hands and feet on rungs, each holding one slides down at the speed") {
    const Baked& p = *person();
    const Anim3DClip clip = generate(p, "climb", R"({"rung":0.3,"period":1.5})");
    CHECK(clip.loop);
    CHECK(clip.contacts.size() == 4);
    CHECK(clip.generated["climbSpeed"].get<double>() == doctest::Approx(0.4));
    CHECK(clip.groundSpeed == 0.0f);
    check_slide(p, clip, {0.0f, -0.4f, 0.0f}, 0.05f);
    // The hands and feet alternate: the left hand and the right foot hold together, the other two half a cycle later.
    auto from = [&](const char* bone) {
        for (const auto& c : clip.contacts)
            if (c.bone == bone) return c.from / clip.duration;
        return -1.0f;
    };
    CHECK(from("hand_l") == doctest::Approx(from("foot_r")).epsilon(1e-3));
    CHECK(from("hand_r") == doctest::Approx(from("foot_l")).epsilon(1e-3));
    CHECK(std::fabs(from("hand_l") - from("hand_r")) == doctest::Approx(0.5f).epsilon(1e-3));
    // The loop closes, and the hands stay in front of the body, above the shoulders.
    for (const char* bone : {"hand_l", "foot_r"})
        CHECK(length(head_at(p, clip, bone, 0.0f) - head_at(p, clip, bone, clip.duration)) < 0.02f);
    for (float t = 0.0f; t < clip.duration; t += 0.1f)
        CHECK(head_at(p, clip, "hand_l", t).z > p.rig.rest_head(p.node("arm_upper_l")).z + 0.05f);
    // A wider rung climbs faster.
    CHECK(generate(p, "climb", R"({"rung":0.4,"period":1.5})").generated["climbSpeed"].get<double>() >
          clip.generated["climbSpeed"].get<double>());
    const std::string err = failure(*dog(), "climb");
    CHECK(err.find("humanoid") != std::string::npos);
    CHECK(err.find("quadruped") != std::string::npos);
}

TEST_CASE("anim3d_gen actions B: a climb with the widest rung keeps every hand and foot planted on it") {
    const Baked& p = *short_arms();
    // The widest rung (half the leg) is where the arm reaches furthest: the hand must still hold its rung, not slide on it.
    const float widest = 0.5f * (p.rig.rest_head(p.node("thigh_l")).y - p.rig.rest_head(p.node("foot_l")).y);
    for (float rung : {0.9f * widest, widest}) {
        INFO("rung " << rung);
        const Anim3DClip clip = generate(p, "climb", std::format(R"({{"rung":{},"period":1.5}})", rung).c_str());
        const float speed = float(clip.generated["climbSpeed"].get<double>());
        CHECK(speed == doctest::Approx(2.0f * rung / 1.5f).epsilon(1e-3));
        check_slide(p, clip, {0.0f, -speed, 0.0f}, 0.04f);
    }
}

TEST_CASE("anim3d_gen actions B: a sit lowers the hips onto the seat with the feet planted, and holds") {
    const Baked& p = *person();
    const Anim3DClip clip = generate(p, "sit", R"({"height":0.45,"lowering":1,"hold":1})");
    CHECK_FALSE(clip.loop);
    CHECK(clip.duration == doctest::Approx(2.0f));
    CHECK(event_time(clip, "seated") == doctest::Approx(1.0f).epsilon(1e-3));
    check_planted(p, clip, 0.04f);
    const float hip0 = head_at(p, clip, "thigh_l", 0.0f).y;
    CHECK(hip0 > 0.8f);
    for (float t : {1.0f, 1.5f, 2.0f}) {
        const Vec3 hip = head_at(p, clip, "thigh_l", t);
        INFO(t);
        CHECK(hip.y == doctest::Approx(0.45f + 0.1f * 0.9f).epsilon(0.12));
        // The knees are in front of the hips, the hands on them.
        const Vec3 knee = head_at(p, clip, "shin_l", t);
        CHECK(knee.z > hip.z + 0.2f);
        CHECK(length(head_at(p, clip, "hand_l", t) - knee) < 0.25f);
    }
    CHECK(head_at(p, clip, "hand_l", 0.0f).y > head_at(p, clip, "hand_l", 2.0f).y + 0.2f);
    // A seat as high as the leg leaves the legs almost straight; a low one bends them more.
    CHECK(head_at(p, generate(p, "sit", R"({"height":0.25})"), "thigh_l", 2.7f).y <
          head_at(p, generate(p, "sit", R"({"height":0.6})"), "thigh_l", 2.7f).y - 0.2f);
    // A quadruped sits on its haunches with the front legs planted, a bird settles.
    const Baked& d = *dog();
    const Anim3DClip dsit = generate(d, "sit");
    CHECK(head_at(d, dsit, "thigh_l", dsit.duration).y < head_at(d, dsit, "thigh_l", 0.0f).y - 0.2f);
    CHECK(head_at(d, dsit, "head", dsit.duration).y > head_at(d, dsit, "thigh_l", dsit.duration).y);
    for (const Anim3DContact& c : dsit.contacts) {
        if (c.bone.find("hand") == std::string::npos) continue;
        CHECK(length(head_at(d, dsit, c.bone.c_str(), dsit.duration) - d.rig.rest_head(d.node(c.bone.c_str()))) <
              0.04f);
    }
    const Baked& b = *bird();
    const Anim3DClip bsit = generate(b, "sit");
    CHECK(head_at(b, bsit, "root", bsit.duration).y < head_at(b, bsit, "root", 0.0f).y - 0.05f);
    CHECK(failure(p, "sit", R"({"height":1.5})").find("height") != std::string::npos);
    CHECK(failure(*tail(), "sit").find("humanoid, quadruped, bird") != std::string::npos);
}

TEST_CASE("anim3d_gen actions B: a turn yaws the body by the angle while the feet stand between their steps") {
    const Baked& p = *person();
    const Anim3DClip left = generate(p, "turn", R"({"angle":90})");
    CHECK_FALSE(left.loop);
    CHECK(left.generated["yaw"].get<double>() == doctest::Approx(90.0));
    CHECK(left.contacts.size() == 6);
    check_slide(p, left, {}, 0.03f);
    // The character's left hand (+X) ends up behind it (-Z) after a turn to the left, and the right one in front.
    const Vec3 root = head_at(p, left, "root", left.duration);
    CHECK(head_at(p, left, "hand_l", left.duration).z - root.z < -0.2f);
    CHECK(head_at(p, left, "hand_r", left.duration).z - root.z > 0.2f);
    // The feet end where the rotated rest feet are: the left foot behind, the right in front.
    const Vec3 pivot = p.rig.rest_head(p.node("root"));
    CHECK(head_at(p, left, "foot_l", left.duration).z - pivot.z == doctest::Approx(-0.11f).epsilon(0.3));
    CHECK(head_at(p, left, "foot_r", left.duration).z - pivot.z == doctest::Approx(0.11f).epsilon(0.3));
    const Anim3DClip right = generate(p, "turn", R"({"angle":-90})");
    CHECK(right.generated["yaw"].get<double>() == doctest::Approx(-90.0));
    CHECK(head_at(p, right, "hand_l", right.duration).z - head_at(p, right, "root", right.duration).z > 0.2f);
    // The body turns smoothly over the clip and starts and ends at rest.
    float last = 0.0f;
    for (float t = 0.0f; t <= left.duration; t += 0.1f) {
        const float z = head_at(p, left, "hand_l", t).z;
        if (t > 0.0f) CHECK(std::fabs(z - last) < 0.35f);
        last = z;
    }
    CHECK(length(head_at(p, left, "foot_l", 0.0f) - p.rig.rest_head(p.node("foot_l"))) < 0.03f);
    for (auto bk : {dog(), bird()}) {
        const Anim3DClip c = generate(*bk, "turn", R"({"angle":-135,"duration":1.5})");
        INFO(bk->rig.templateName);
        CHECK(c.contacts.size() == (bk->rig.templateName == "bird" ? 6u : 12u));
        check_slide(*bk, c, {}, 0.06f);
    }
    // The rotation keys stay continuous when the root yaw crosses 180 degrees, and the feet end facing the turn.
    check_continuous(generate(p, "turn", R"({"angle":180})"), 80.0f);
    check_continuous(generate(p, "turn", R"({"angle":-135})"), 80.0f);
    {
        const Anim3DClip c = generate(p, "turn", R"({"angle":90})");
        const PoseFrame fr = frame_at(p, c, c.duration);
        const Quat foot = fr.rot[std::size_t(p.node("foot_l"))], root = fr.rot[std::size_t(p.node("root"))];
        CHECK(rotation_angle_deg(foot * root.conjugate()) < 15.0f);  // the foot faces where the body faces
        CHECK(rotation_angle_deg(foot) == doctest::Approx(90.0f).epsilon(0.1));
    }
    CHECK(failure(p, "turn", R"({"angle":2})").find("5") != std::string::npos);
    CHECK(failure(p, "turn", R"({"angle":200})").find("-180") != std::string::npos);
}

TEST_CASE(
    "anim3d_gen actions B: a push leans in with the hands forward and the stance foot goes back at the ground speed") {
    const Baked& p = *person();
    const Anim3DClip clip = generate(p, "push", R"({"stride":0.3,"period":1.5})");
    CHECK(clip.loop);
    CHECK(clip.groundSpeed == doctest::Approx(0.3f / (0.65f * 1.5f)).epsilon(1e-3));
    CHECK(clip.contacts.size() == 2);
    check_slide(p, clip, {0.0f, 0.0f, -clip.groundSpeed}, 0.05f);
    for (float t : {0.0f, 0.4f, 0.9f}) {
        const Vec3 hand = head_at(p, clip, "hand_l", t), shoulder = head_at(p, clip, "arm_upper_l", t);
        INFO(t);
        CHECK(hand.z > shoulder.z + 0.3f);
        CHECK(hand.y < head_at(p, clip, "head", t).y);
        CHECK(hand.y > head_at(p, clip, "root", t).y);
    }
    // The head and shoulders are ahead of the hips.
    CHECK(head_at(p, clip, "head", 0.0f).z > p.rig.rest_head(p.node("head")).z + 0.15f);
    const Baked& d = *dog();
    const Anim3DClip dp = generate(d, "push");
    CHECK(dp.contacts.size() == 4);
    check_slide(d, dp, {0.0f, 0.0f, -dp.groundSpeed}, 0.06f);
    CHECK(head_at(d, dp, "head", 0.0f).y < d.rig.rest_head(d.node("head")).y - 0.1f);
    const std::string err = failure(*bird(), "push");
    CHECK(err.find("humanoid, quadruped") != std::string::npos);
}

TEST_CASE("anim3d_gen: rotation keys of generated clips never flip (Euler angles stay continuous near a pitch of 90: a "
          "flip is a jump of about 180)") {
    {
        INFO("chop");
        check_continuous(generate(*person(), "attack", R"({"variant":"chop"})"), 80.0f);
    }
    {
        INFO("gallop");
        check_continuous(generate(*dog(), "gallop"), 80.0f);
    }
    {
        INFO("trot");
        check_continuous(generate(*dog(), "trot"), 80.0f);
    }
}

TEST_CASE("anim3d_gen actions B: a rig of another template gets an error that names the templates that can") {
    const Baked& t = *tail();
    for (const char* kind : {"wave", "climb", "sit", "turn", "push"}) {
        INFO(kind);
        const std::string err = failure(t, kind);
        CHECK(err.find("swing") != std::string::npos);  // what a tail rig can make
        CHECK(failure(*person(), kind, R"({"nonsense":1})").find("nonsense") != std::string::npos);
    }
    CHECK(failure(t, "climb").find("made for humanoid rigs") != std::string::npos);
    CHECK(failure(*dog(), "wave").find("humanoid, bird") != std::string::npos);
}
