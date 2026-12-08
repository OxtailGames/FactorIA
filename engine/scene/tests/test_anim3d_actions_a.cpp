// The generated whole-body actions: jump, attack, crouch, death and fall (anim3d_gen_actions_a.cpp).
#include <doctest.h>

#include <algorithm>
#include <cmath>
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

}  // namespace

TEST_CASE("anim3d_gen actions A: every kind makes a clip on each template it supports, the same bytes every time") {
    for (auto bk : {person(), dog(), bird()}) {
        for (const char* kind : {"jump", "attack", "crouch", "death", "fall"}) {
            INFO(kind << " on " << bk->rig.templateName);
            const Anim3DClip a = generate(*bk, kind);
            const Anim3DClip b = generate(*bk, kind);
            CHECK_FALSE(a.tracks.empty());
            CHECK(a.duration > 0.2f);
            CHECK(a.generated["kind"].get<std::string>() == kind);
            CHECK(anim3d_to_json(a).dump() == anim3d_to_json(b).dump());
            // The recorded parameters make the same clip again.
            const Anim3DClip again = generate(*bk, kind, a.generated["params"].dump().c_str());
            CHECK(again.tracks.size() == a.tracks.size());
            CHECK(again.duration == doctest::Approx(a.duration));
            CHECK(check_anim3d_rig(a, bk->rig).empty());
        }
    }
}

TEST_CASE("anim3d_gen actions A: a jump crouches, leaves the ground at takeoff, lands with the feet planted") {
    for (auto bk : {person(), dog(), bird()}) {
        const Baked& b = *bk;
        INFO(b.rig.templateName);
        const Anim3DClip clip = generate(b, "jump", R"({"height":0.4,"duration":1.2,"anticipation":0.3})");
        CHECK_FALSE(clip.loop);
        const float off = event_time(clip, "takeoff"), land = event_time(clip, "land");
        CHECK(off == doctest::Approx(0.4f).epsilon(1e-3));
        CHECK(land == doctest::Approx(0.4f + 0.5f).epsilon(1e-3));
        REQUIRE(clip.contacts.size() >= 4);
        check_planted(b, clip, 0.03f);
        // Before the take-off the pelvis sinks; at the top of the arc it is `height` above rest.
        const float rest = b.rig.rest_head(b.node("root")).y;
        CHECK(head_at(b, clip, "root", 0.3f).y < rest - 0.05f);
        const float top = head_at(b, clip, "root", (off + land) * 0.5f).y;
        CHECK(top - rest == doctest::Approx(0.4f).epsilon(0.05));
        // The feet are in the air at the top and back on the ground (height 0) once landed.
        const char* foot = "foot_l";
        const float footRest = b.rig.rest_head(b.node(foot)).y;
        CHECK(head_at(b, clip, foot, (off + land) * 0.5f).y - footRest > 0.3f);
        CHECK(std::fabs(head_at(b, clip, foot, land).y - footRest) < 0.02f);
        CHECK(std::fabs(head_at(b, clip, foot, clip.duration).y - footRest) < 0.02f);
        CHECK(std::fabs(head_at(b, clip, "root", clip.duration).y - rest) < 0.02f);
    }
    CHECK(failure(*person(), "jump", R"({"duration":0.7,"anticipation":0.5})").find("duration") != std::string::npos);
}

TEST_CASE("anim3d_gen actions A: attack variants strike at the event with the feet planted") {
    const Baked& p = *person();
    const Anim3DClip chop = generate(p, "attack");
    CHECK(chop.generated["params"]["variant"].get<std::string>() == "auto");
    CHECK_FALSE(chop.loop);
    CHECK(event_time(chop, "hit") == doctest::Approx(chop.duration * 0.5f).epsilon(1e-3));
    check_planted(p, chop, 0.03f);
    // The right hand is overhead before the strike and lower after it.
    CHECK(head_at(p, chop, "hand_r", chop.duration * 0.25f).y > p.rig.rest_head(p.node("head")).y);
    CHECK(head_at(p, chop, "hand_r", chop.duration * 0.5f).y <
          head_at(p, chop, "hand_r", chop.duration * 0.25f).y - 0.3f);
    CHECK(std::fabs(head_at(p, chop, "hand_r", chop.duration).y - head_at(p, chop, "hand_r", 0.0f).y) < 0.03f);

    const Anim3DClip thrust = generate(p, "attack", R"({"variant":"lunge","side":"l","event":"thrust","speed":2})");
    CHECK(thrust.duration == doctest::Approx(0.3f).epsilon(1e-3));
    CHECK(event_time(thrust, "thrust") == doctest::Approx(0.15f).epsilon(1e-3));
    CHECK(head_at(p, thrust, "hand_l", 0.15f).z > head_at(p, thrust, "hand_l", 0.0f).z + 0.3f);

    for (auto bk : {dog(), bird()}) {
        const Baked& q = *bk;
        const Anim3DClip bite = generate(q, "attack", R"({"reach":1.2})");
        INFO(q.rig.templateName);
        CHECK(event_time(bite, "hit") == doctest::Approx(bite.duration * 0.5f).epsilon(1e-3));
        check_planted(q, bite, 0.04f);
        // The head draws back, then snaps forward and down.
        const Vec3 h0 = head_at(q, bite, "head", 0.0f), hBack = head_at(q, bite, "head", bite.duration * 0.25f),
                   hHit = head_at(q, bite, "head", bite.duration * 0.5f);
        CHECK(hHit.z > hBack.z + 0.15f);
        CHECK(hHit.y < h0.y);
    }
    const std::string err = failure(*dog(), "attack", R"({"variant":"chop"})");
    CHECK(err.find("humanoid") != std::string::npos);
    CHECK(failure(p, "attack", R"({"variant":"chpo"})").find("chop") != std::string::npos);
}

TEST_CASE("anim3d_gen actions A: a crouch holds low with the feet planted, as a loop or a descent that plays once") {
    for (auto bk : {person(), dog(), bird()}) {
        const Baked& b = *bk;
        INFO(b.rig.templateName);
        const Anim3DClip clip = generate(b, "crouch", R"({"depth":0.2})");
        CHECK(clip.loop);
        const float rest = b.rig.rest_head(b.node("root")).y;
        for (float t : {0.0f, 0.5f, 1.0f})
            CHECK(rest - head_at(b, clip, "root", t).y == doctest::Approx(0.2f).epsilon(0.08));
        check_planted(b, clip, 0.03f);
    }
    const Baked& p = *person();
    const Anim3DClip down = generate(p, "crouch", R"({"lowering":0.5,"depth":0.3})");
    CHECK_FALSE(down.loop);
    CHECK(down.duration == doctest::Approx(2.0f));
    const float rest = p.rig.rest_head(p.node("root")).y;
    CHECK(std::fabs(head_at(p, down, "root", 0.0f).y - rest) < 0.03f);
    CHECK(rest - head_at(p, down, "root", 2.0f).y == doctest::Approx(0.3f).epsilon(0.05));
}

TEST_CASE("anim3d_gen actions A: a death ends lying on the ground, a quadruped on its side") {
    auto lowest = [](const Baked& b, const Anim3DClip& clip) {
        const PoseFrame fr = frame_at(b, clip, clip.duration);
        float low = 1e9f, high = -1e9f;
        for (int n : b.rig.bones) {
            low = std::min(low, fr.pos[std::size_t(n)].y);
            high = std::max(high, fr.pos[std::size_t(n)].y);
        }
        return std::pair<float, float>{low, high};
    };
    const Baked& p = *person();
    for (const char* dir : {"forward", "backward", "left", "right"}) {
        INFO(dir);
        const std::string params = std::string(R"({"direction":")") + dir + R"(","lieHeight":0.08})";
        const Anim3DClip clip = generate(p, "death", params.c_str());
        CHECK_FALSE(clip.loop);
        const auto [low, high] = lowest(p, clip);
        CHECK(low == doctest::Approx(0.08f).epsilon(0.05));
        CHECK(high < 0.7f);  // the standing rig is 1.8 m tall
        CHECK(event_time(clip, "impact") == doctest::Approx(clip.duration * 0.8f).epsilon(1e-3));
    }
    // Forward goes towards +Z, backward towards -Z.
    const float headRest = p.rig.rest_head(p.node("head")).z;
    CHECK(head_at(p, generate(p, "death", R"({"direction":"forward"})"), "head", 1.4f).z > headRest + 0.8f);
    CHECK(head_at(p, generate(p, "death", R"({"direction":"backward"})"), "head", 1.4f).z < headRest - 0.8f);
    CHECK(head_at(p, generate(p, "death", R"({"direction":"left"})"), "head", 1.4f).x > 0.8f);
    for (auto bk : {dog(), bird()}) {
        const Anim3DClip clip = generate(*bk, "death");
        INFO(bk->rig.templateName);
        const auto [low, high] = lowest(*bk, clip);
        CHECK(low < 0.1f);
        CHECK(high < 0.8f);
        CHECK(head_at(*bk, clip, "head", clip.duration).x > 0.3f);  // auto = on its left side
        CHECK(failure(*bk, "death", R"({"direction":"forward"})").find("left") != std::string::npos);
    }
    // The wings of a bird end folded: closer to the body than the open rest pose.
    const Baked& b = *bird();
    const Anim3DClip d = generate(b, "death");
    CHECK(length(head_at(b, d, "hand_l", d.duration) - head_at(b, d, "arm_upper_l", d.duration)) > 0.05f);
}

TEST_CASE("anim3d_gen actions A: a fall is a loop that closes, the arms go up") {
    const Baked& p = *person();
    const Anim3DClip clip = generate(p, "fall", R"({"period":0.8,"armRaise":160})");
    CHECK(clip.loop);
    CHECK(clip.duration == doctest::Approx(0.8f));
    CHECK(head_at(p, clip, "hand_l", 0.0f).y > p.rig.rest_head(p.node("head")).y);
    const Anim3DBinding bind = bind_anim3d(clip, *p.sk);
    Pose a = p.rig.rest, z = p.rig.rest;
    sample_anim3d(clip, bind, *p.sk, 0.0f, a);
    sample_anim3d(clip, bind, *p.sk, clip.duration, z);
    for (std::size_t i = 0; i < a.rotation.size(); ++i)
        CHECK(rotation_angle_deg(a.rotation[i] * z.rotation[i].conjugate()) < 0.01f);
    // The limbs move over the loop.
    CHECK(length(head_at(p, clip, "foot_l", 0.0f) - head_at(p, clip, "foot_l", 0.2f)) > 0.03f);
}

TEST_CASE("anim3d_gen actions A: a rig of another template gets an error that names the templates that can") {
    const Baked& t = *tail();
    for (const char* kind : {"jump", "attack", "crouch", "death", "fall"}) {
        INFO(kind);
        const std::string err = failure(t, kind);
        CHECK(err.find("humanoid, quadruped, bird") != std::string::npos);
        CHECK(err.find("swing") != std::string::npos);  // what a tail rig can make
    }
    for (const char* kind : {"jump", "attack", "crouch", "death", "fall"}) {
        const std::string err = failure(*person(), kind, R"({"nonsense":1})");
        CHECK(err.find("nonsense") != std::string::npos);
    }
}
