// Cleaning 3D bone clips: smoothing, foot contacts, the foot lock, the root over the feet and key reduction (anim3d_clean.h).
#include <doctest.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <memory>

#include "fa/core/json.h"
#include "fa/scene/anim3d.h"
#include "fa/scene/anim3d_clean.h"
#include "fa/scene/anim3d_retarget.h"
#include "fa/scene/anim3d_gen.h"
#include "fa/scene/ik3d.h"
#include "fa/scene/model_doc.h"
#include "fa/scene/rig3d.h"
#include "fa/scene/rig_doc.h"
#include "fa/scene/rig_fit.h"
#include "fa/scene/rig_glb.h"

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

struct Baked {
    std::vector<std::uint8_t> glb;
    std::unique_ptr<SkeletonAsset> sk;
    Rig3D rig;
};

std::shared_ptr<Baked> person() {
    static std::shared_ptr<Baked> p = [] {
        auto doc = parse_model_doc(J(kPerson), "t.model.json");
        REQUIRE(doc.ok());
        auto b = evaluate_model(*doc);
        REQUIRE(b.ok());
        std::vector<RigIssue> issues;
        auto rd =
            parse_rig_doc(J(R"({"format":"factoria.rig/1","model":"p.model.json","template":"humanoid","options":{}})"),
                          "t.rig.json", &issues);
        REQUIRE(rd.ok());
        auto fit = fit_rig(*rd, b->data);
        REQUIRE(fit.ok());
        auto bytes = rig_to_glb(b->data, *fit, "x.rig.glb");
        REQUIRE(bytes.ok());
        auto out = std::make_shared<Baked>();
        out->glb = *bytes;
        auto sk = parse_skeleton(out->glb, "x.rig.glb");
        REQUIRE(sk.ok());
        out->sk = std::make_unique<SkeletonAsset>(std::move(*sk));
        out->rig = make_rig3d(*out->sk);
        return out;
    }();
    return p;
}

Anim3DClip generate(const Baked& b, const char* kind) {
    auto r = generate_anim3d(b.rig, kind, Json::object());
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    return *r;
}

// The clip with one linear key per 1/fps seconds.
Anim3DClip dense_copy(const Anim3DClip& c, float fps) {
    Anim3DClip out = c;
    const int n = int(std::ceil(c.duration * fps - 1e-4f));
    for (Anim3DTrack& t : out.tracks) {
        std::vector<ClipKey> keys;
        for (int i = 0; i <= n; ++i) {
            ClipKey k;
            k.t = i == n ? c.duration : c.duration * float(i) / float(n);
            k.value = sample_anim3d_track(
                *std::find_if(c.tracks.begin(), c.tracks.end(),
                              [&](const Anim3DTrack& o) { return o.bone == t.bone && o.channel == t.channel; }),
                c.quat, k.t);
            keys.push_back(k);
        }
        t.keys = std::move(keys);
    }
    return out;
}

float noise(std::uint32_t& s) {
    s = s * 1664525u + 1013904223u;
    return float((s >> 8) & 0xffff) / 32768.0f - 1.0f;  // -1..1
}

// RMS distance, in degrees, between the rotation tracks of two clips at the frames of a 30 fps grid.
float rms_rotation(const Anim3DClip& a, const Anim3DClip& b) {
    double sum = 0;
    int count = 0;
    for (const Anim3DTrack& ta : a.tracks) {
        if (ta.channel != Anim3DChannel::Rotation) continue;
        const auto it = std::find_if(b.tracks.begin(), b.tracks.end(), [&](const Anim3DTrack& o) {
            return o.bone == ta.bone && o.channel == ta.channel;
        });
        if (it == b.tracks.end()) continue;
        for (int i = 0; i <= 30; ++i) {
            const float t = a.duration * float(i) / 30.0f;
            const auto va = sample_anim3d_track(ta, a.quat, t), vb = sample_anim3d_track(*it, b.quat, t);
            for (std::size_t c = 0; c < 3; ++c) sum += double(va[c] - vb[c]) * double(va[c] - vb[c]);
            ++count;
        }
    }
    return float(std::sqrt(sum / std::max(1, count * 3)));
}

float overlap(const Anim3DContact& a, const Anim3DContact& b, float duration) {
    // Fractions of the clip: sample every 1/200 s.
    int both = 0, either = 0;
    auto in = [&](const Anim3DContact& c, float t) {
        return c.from <= c.to ? (t >= c.from && t <= c.to) : (t >= c.from || t <= c.to);
    };
    for (int i = 0; i < 200; ++i) {
        const float t = duration * (float(i) + 0.5f) / 200.0f;
        const bool x = in(a, t), y = in(b, t);
        both += x && y;
        either += x || y;
    }
    return either > 0 ? float(both) / float(either) : 0.0f;
}

}  // namespace

TEST_CASE("anim3d_clean: a noisy walk with a sliding foot comes out smooth, planted and with fewer keys") {
    const Baked& p = *person();
    const Anim3DClip truth = generate(p, "walk");
    REQUIRE(truth.contacts.size() == 2);
    REQUIRE(truth.groundSpeed > 0.5f);

    Anim3DClip noisy = dense_copy(truth, 30.0f);
    std::uint32_t seed = 12345;
    for (Anim3DTrack& t : noisy.tracks)
        if (t.channel == Anim3DChannel::Rotation)
            for (ClipKey& k : t.keys)
                for (std::size_t c = 0; c < 3; ++c) k.value[c] += 2.0f * noise(seed);
    // The pelvis drifts back and forth along the walk once per cycle: the planted feet slide on the ground.
    auto root = std::find_if(noisy.tracks.begin(), noisy.tracks.end(), [](const Anim3DTrack& t) {
        return t.bone == "root" && t.channel == Anim3DChannel::Translation;
    });
    if (root == noisy.tracks.end()) {
        noisy.tracks.push_back({"root", Anim3DChannel::Translation, {}});
        root = noisy.tracks.end() - 1;
        for (int i = 0; i <= 30; ++i) {
            ClipKey k;
            k.t = noisy.duration * float(i) / 30.0f;
            root->keys.push_back(k);
        }
    }
    for (ClipKey& k : root->keys) k.value[2] += 0.03f * std::sin(6.2831853f * k.t / noisy.duration);
    noisy.contacts.clear();

    CleanOptions opt;
    opt.jitter = 0.3f;
    opt.detectContacts = true;
    opt.mergeContacts = false;
    opt.lockFeet = true;
    opt.rootOverFeet = true;
    auto r = clean_anim3d(noisy, p.rig, opt);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    const CleanReport& rep = r->report;

    // Noise: with the smoothing alone the result is nearer the clean walk than the noisy one.
    CleanOptions smooth;
    smooth.jitter = 0.3f;
    smooth.errorBudget = 0.2f;
    auto sm = clean_anim3d(noisy, p.rig, smooth);
    REQUIRE(sm.ok());
    const float before = rms_rotation(truth, noisy), after = rms_rotation(truth, sm->clip);
    INFO("rms before " << before << " after " << after);
    CHECK(after < 0.8f * before);
    // The feet lock re-solves the legs but keeps them within a few tens of degrees of the noisy source.
    bool worstNote = false;  // the report names the track that changed most
    for (const std::string& n : rep.notes)
        worstNote = worstNote || n.find("changed most from the source") != std::string::npos;
    CHECK(worstNote);
    CHECK(r->report.maxRotationError < 10.0f);  // the knees: noise on nearly straight legs and a 3 cm pelvis drift

    // Contacts match the generator's.
    for (const Anim3DContact& t : truth.contacts) {
        float best = 0.0f;
        for (const Anim3DContact& c : r->clip.contacts)
            if (c.bone == t.bone) best = std::max(best, overlap(t, c, truth.duration));
        INFO(t.bone << " overlap " << best);
        CHECK(best > 0.7f);
    }
    CHECK(rep.feet.size() == 2);

    // The slide dropped under a centimeter or so.
    INFO("slide before " << rep.worstSlideBefore << " after " << rep.worstSlideAfter);
    CHECK(rep.worstSlideBefore > 0.02f);
    CHECK(rep.worstSlideAfter < 0.012f);
    CHECK(rep.footSkateAfter < rep.footSkateBefore);
    const FootSkateReport again = foot_skate(r->clip, p.rig);
    CHECK(again.worstSlide < 0.012f + 0.003f);
    CHECK_FALSE(again.worstBone.empty());
    CHECK(r->clip.groundSpeed == doctest::Approx(truth.groundSpeed));

    // Keys: fewer than the dense input.
    INFO("keys " << rep.keysBefore << " -> " << rep.keysAfter);
    CHECK(rep.keysAfter < rep.keysBefore * 85 / 100);
    CHECK(rep.tracks.size() >= noisy.tracks.size());

    // The same input gives the same bytes.
    auto r2 = clean_anim3d(noisy, p.rig, opt);
    REQUIRE(r2.ok());
    CHECK(dump_json(anim3d_to_json(r->clip)) == dump_json(anim3d_to_json(r2->clip)));
}

TEST_CASE("anim3d_clean: key reduction stays within the budget and the clip's own contacts are kept") {
    const Baked& p = *person();
    const Anim3DClip walk = generate(p, "walk");
    const Anim3DClip dense = dense_copy(walk, 60.0f);
    CleanOptions opt;  // budget 0.5 degrees, no smoothing, no lock
    auto r = clean_anim3d(dense, p.rig, opt);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    CHECK(r->report.keysAfter < r->report.keysBefore / 2);
    CHECK(r->clip.contacts.size() == 2);
    // Sampled between the frames the result stays near the source.
    float worst = 0.0f;
    for (const Anim3DTrack& t : dense.tracks) {
        if (t.channel != Anim3DChannel::Rotation) continue;
        const auto it = std::find_if(r->clip.tracks.begin(), r->clip.tracks.end(),
                                     [&](const Anim3DTrack& o) { return o.bone == t.bone && o.channel == t.channel; });
        REQUIRE(it != r->clip.tracks.end());
        for (int i = 0; i < 240; ++i) {
            const float tm = dense.duration * float(i) / 240.0f;
            const auto a = sample_anim3d_track(t, false, tm), b = sample_anim3d_track(*it, false, tm);
            for (std::size_t c = 0; c < 3; ++c) worst = std::max(worst, std::fabs(a[c] - b[c]));
        }
    }
    INFO("worst " << worst);
    CHECK(worst < 1.5f);
    CHECK(r->report.maxRotationError <= 0.5f + 1e-3f);
    // Budget 0 keeps what the curve needs exactly: more keys than with 0.5.
    CleanOptions exact;
    exact.errorBudget = 0.0f;
    exact.translationBudget = 0.0f;
    auto e = clean_anim3d(dense, p.rig, exact);
    REQUIRE(e.ok());
    CHECK(e->report.keysAfter > r->report.keysAfter);
}

TEST_CASE("anim3d_clean: a clip with no contacts keeps its motion; locking its feet is a teaching error") {
    const Baked& p = *person();
    const Anim3DClip idle = generate(p, "idle");
    REQUIRE(idle.contacts.empty());
    auto r = clean_anim3d(idle, p.rig, CleanOptions{});
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    CHECK(r->report.maxRotationError <= 0.5f + 1e-3f);
    CHECK(r->clip.contacts.empty());
    CHECK(foot_skate(r->clip, p.rig).feet.empty());

    CleanOptions lock;
    lock.lockFeet = true;
    auto bad = clean_anim3d(idle, p.rig, lock);
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("no contacts") != std::string::npos);
    CHECK(bad.error().hint.find("detectContacts") != std::string::npos);

    CleanOptions wild;
    wild.jitter = 2.0f;
    auto w = clean_anim3d(idle, p.rig, wild);
    REQUIRE_FALSE(w.ok());
    CHECK(w.error().message.find("/options/jitter") != std::string::npos);

    Anim3DClip other = idle;
    other.tracks.push_back({"thigh_lx", Anim3DChannel::Rotation, {}});
    auto o = clean_anim3d(other, p.rig, CleanOptions{});
    REQUIRE_FALSE(o.ok());
    CHECK(o.error().message.find("thigh_lx") != std::string::npos);
}

TEST_CASE("anim3d_clean: a generated walk already stands still on the ground") {
    const Baked& p = *person();
    const Anim3DClip walk = generate(p, "walk");
    const FootSkateReport s = foot_skate(walk, p.rig);
    REQUIRE(s.feet.size() == 2);
    CHECK(s.worstSlide < 0.02f);
    CHECK(s.feet[0].slidePerSecond < 0.05f);
}

TEST_CASE("anim3d_clean: a clean walk is kept: locking its feet and the root changes it by a few degrees") {
    const Baked& p = *person();
    const Anim3DClip walk = generate(p, "walk");
    CleanOptions opt;
    opt.detectContacts = true;
    opt.lockFeet = true;
    opt.rootOverFeet = true;
    auto r = clean_anim3d(walk, p.rig, opt);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    CHECK(r->report.maxRotationError < 6.0f);
    CHECK(r->report.worstSlideAfter < 0.012f);
    CHECK(r->clip.groundSpeed == doctest::Approx(walk.groundSpeed));
    // Contacts that were already there are merged with the found ones, not doubled.
    CHECK(r->clip.contacts.size() <= 3);
}

TEST_CASE("anim3d_clean: the ground speed is measured from the planted feet when the clip does not say") {
    const Baked& p = *person();
    Anim3DClip walk = generate(p, "walk");
    const float truthSpeed = walk.groundSpeed;
    walk.groundSpeed = 0.0f;
    walk.contacts.clear();
    CleanOptions opt;
    opt.detectContacts = true;
    auto r = clean_anim3d(walk, p.rig, opt);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    CHECK(r->clip.groundSpeed == doctest::Approx(truthSpeed).epsilon(0.05));
    CHECK(r->report.feet.size() == 2);
}

namespace {

float wrap_near(float v, float ref) {
    while (v - ref > 180.0f) v -= 360.0f;
    while (v - ref < -180.0f) v += 360.0f;
    return v;
}

Anim3DTrack& track_of(Anim3DClip& c, const char* bone, Anim3DChannel ch) {
    for (Anim3DTrack& t : c.tracks)
        if (t.bone == bone && t.channel == ch) return t;
    c.tracks.push_back({bone, ch, {}});
    Anim3DTrack& t = c.tracks.back();
    if (!c.tracks.empty() && c.tracks.size() > 1)
        for (const ClipKey& k : c.tracks.front().keys) {
            ClipKey z;
            z.t = k.t;
            t.keys.push_back(z);
        }
    return t;
}

Vec3 foot_at(const Anim3DClip& c, const Baked& b, const char* bone, float t) {
    const Anim3DBinding bind = bind_anim3d(c, *b.sk);
    Pose pose = b.rig.rest;
    sample_anim3d(c, bind, *b.sk, t, pose);
    return pose_frame(*b.sk, pose).pos[std::size_t(b.sk->find_node(bone))];
}

// A dense walk whose root drifts `dx` along x while the feet stay where they were in the world (the legs are re-solved).
Anim3DClip drifted(const Baked& b, const Anim3DClip& dense, float dx) {
    Anim3DClip out = dense;
    const SkeletonAsset& sk = *b.sk;
    const Anim3DBinding bind = bind_anim3d(dense, sk);
    const int root = sk.find_node("root");
    REQUIRE(root >= 0);
    Anim3DTrack& rt = track_of(out, "root", Anim3DChannel::Translation);
    const std::size_t n = dense.tracks.front().keys.size();
    for (std::size_t i = 0; i < n; ++i) {
        const float t = dense.tracks.front().keys[i].t;
        Pose pose = b.rig.rest;
        sample_anim3d(dense, bind, sk, t, pose);
        const PoseFrame f0 = pose_frame(sk, pose);
        pose.translation[std::size_t(root)] = pose.translation[std::size_t(root)] + Vec3{dx, 0.0f, 0.0f};
        for (const char* side : {"_l", "_r"}) {
            const int th = sk.find_node(std::string("thigh") + side), sh = sk.find_node(std::string("shin") + side),
                      ft = sk.find_node(std::string("foot") + side);
            const PoseFrame f = pose_frame(sk, pose);
            auto sol = solve_two_bone(sk, pose, th, sh, ft, f0.pos[std::size_t(ft)], f.pos[std::size_t(sh)], 1.0f,
                                      f0.rot[std::size_t(ft)]);
            REQUIRE(sol.ok());
            for (int nd : {th, sh, ft}) {
                Anim3DTrack& tr = track_of(out, sk.nodes[std::size_t(nd)].name.c_str(), Anim3DChannel::Rotation);
                const Vec3 e =
                    normalize(sk.nodes[std::size_t(nd)].rotation.conjugate() * pose.rotation[std::size_t(nd)])
                        .to_euler_deg();
                ClipKey& k = tr.keys[i];
                k.value = {wrap_near(e.x, k.value[0]), wrap_near(e.y, k.value[1]), wrap_near(e.z, k.value[2]), 0.0f};
            }
        }
        const Vec3 tv = pose.translation[std::size_t(root)] - sk.nodes[std::size_t(root)].translation;
        rt.keys[i].value = {tv.x, tv.y, tv.z, 0.0f};
    }
    return out;
}

}  // namespace

TEST_CASE("anim3d_clean: a root that drifted out of the support comes back over the feet and the feet stay put") {
    const Baked& p = *person();
    const Anim3DClip walk = dense_copy(generate(p, "walk"), 30.0f);
    const Anim3DClip far = drifted(p, walk, 0.4f);
    // The drifted clip has the feet where they were, the root 0.4 away.
    const float tc =
        walk.contacts[0].from + 0.5f * (walk.contacts[0].to - walk.contacts[0].from +
                                        (walk.contacts[0].to < walk.contacts[0].from ? walk.duration : 0.0f));
    const float t0 = std::fmod(tc, walk.duration);
    const char* footBone = walk.contacts[0].bone.c_str();
    const Vec3 before = foot_at(walk, p, footBone, t0), driftedFoot = foot_at(far, p, footBone, t0);
    REQUIRE(std::fabs(before.x - driftedFoot.x) < 0.08f);

    CleanOptions opt;
    opt.lockFeet = true;
    opt.rootOverFeet = true;
    opt.supportMargin = 0.05f;
    opt.errorBudget = 0.0f;
    opt.translationBudget = 0.0f;
    auto r = clean_anim3d(far, p.rig, opt);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    bool pulled = false;
    for (const std::string& n : r->report.notes) pulled = pulled || n.find("pulled the root back") != std::string::npos;
    CHECK(pulled);

    // Mid-contact the root is back within the margin of the planted feet, and the foot has not moved with it.
    const Vec3 after = foot_at(r->clip, p, footBone, t0);
    const Vec3 rootAfter = foot_at(r->clip, p, "root", t0), rootFar = foot_at(far, p, "root", t0);
    INFO("root " << rootFar.x << " -> " << rootAfter.x << ", foot " << before.x << " -> " << after.x);
    CHECK(std::fabs(after.x - driftedFoot.x) < 0.03f);
    CHECK(std::fabs(rootFar.x - rootAfter.x) > 0.1f);
    CHECK(std::fabs(rootAfter.x - after.x) < 0.3f);
    CHECK(r->report.worstSlideAfter < 0.05f);
}

TEST_CASE(
    "anim3d_clean: rootOverFeet at the default supportMargin leaves a small drift alone and pulls back a large one") {
    const Baked& p = *person();
    const Anim3DClip walk = dense_copy(generate(p, "walk"), 30.0f);
    auto pulled_back = [&](float dx) {
        CleanOptions opt;  // supportMargin stays 0.4
        opt.lockFeet = true;
        opt.rootOverFeet = true;
        auto r = clean_anim3d(drifted(p, walk, dx), p.rig, opt);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
        for (const std::string& n : r->report.notes)
            if (n.find("pulled the root back") != std::string::npos) return true;
        return false;
    };
    CHECK(CleanOptions{}.supportMargin == doctest::Approx(0.4f));
    CHECK_FALSE(pulled_back(0.2f));  // inside the margin of the feet: left where it is
    CHECK(pulled_back(0.8f));        // far outside it: brought back
}

TEST_CASE("anim3d_clean: a walk raised half a metre (a platform, a stair, an offset root) still finds its contacts") {
    const Baked& p = *person();
    Anim3DClip low = dense_copy(generate(p, "walk"), 30.0f);
    low.contacts.clear();
    Anim3DClip high = low;
    Anim3DTrack& rt = track_of(high, "root", Anim3DChannel::Translation);
    for (ClipKey& k : rt.keys) k.value[1] += 0.5f;
    CleanOptions opt;
    opt.detectContacts = true;
    opt.lockFeet = true;
    auto a = clean_anim3d(low, p.rig, opt);
    auto b = clean_anim3d(high, p.rig, opt);
    REQUIRE_MESSAGE(a.ok(), (a.ok() ? std::string() : a.error().to_string()));
    REQUIRE_MESSAGE(b.ok(), (b.ok() ? std::string() : b.error().to_string()));
    REQUIRE_FALSE(a->clip.contacts.empty());
    REQUIRE(b->clip.contacts.size() == a->clip.contacts.size());
    for (std::size_t i = 0; i < a->clip.contacts.size(); ++i) {
        CHECK(b->clip.contacts[i].bone == a->clip.contacts[i].bone);
        CHECK(b->clip.contacts[i].from == doctest::Approx(a->clip.contacts[i].from).epsilon(0.05));
        CHECK(b->clip.contacts[i].to == doctest::Approx(a->clip.contacts[i].to).epsilon(0.05));
    }
    for (const std::string& n : b->report.notes) CHECK(n.find("no contact for") == std::string::npos);

    // One foot held up the whole clip while the other walks: only the walking foot has contacts.
    Anim3DClip held = low;
    for (const char* bone : {"thigh_r"}) {
        Anim3DTrack& t = track_of(held, bone, Anim3DChannel::Rotation);
        for (ClipKey& k : t.keys) k.value[0] = 70.0f;  // the right leg swung up and forward, whatever the frame
    }
    auto h = clean_anim3d(held, p.rig, opt);
    REQUIRE_MESSAGE(h.ok(), (h.ok() ? std::string() : h.error().to_string()));
    for (const Anim3DContact& c : h->clip.contacts) CHECK(c.bone != "foot_r");
}

TEST_CASE("anim3d_clean: rootOverFeet without lockFeet is refused with a pointer") {
    const Baked& p = *person();
    CleanOptions opt;
    opt.rootOverFeet = true;
    auto r = clean_anim3d(generate(p, "walk"), p.rig, opt);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/options/rootOverFeet") != std::string::npos);
    CHECK(r.error().hint.find("lockFeet") != std::string::npos);
}

TEST_CASE("anim3d_clean: a clip that floats or holds its feet up gets no contact") {
    const Baked& p = *person();
    Anim3DClip fly = dense_copy(generate(p, "walk"), 30.0f);
    fly.contacts.clear();
    Anim3DTrack& rt = track_of(fly, "root", Anim3DChannel::Translation);
    for (ClipKey& k : rt.keys) k.value[1] += 1.0f;  // the whole body a unit up: nothing stands on the ground
    CleanOptions opt;
    opt.detectContacts = true;
    opt.lockFeet = true;
    auto r = clean_anim3d(fly, p.rig, opt);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    CHECK(r->clip.contacts.empty());
    bool said = false;
    for (const std::string& n : r->report.notes) said = said || n.find("no contact for") != std::string::npos;
    CHECK(said);
}

TEST_CASE("anim3d_clean: quaternion clips with opposite signs are smoothed along the short way") {
    const Baked& p = *person();
    Anim3DClip q = dense_copy(generate(p, "walk"), 30.0f);
    q.quat = true;
    std::uint32_t seed = 7;
    for (Anim3DTrack& t : q.tracks) {
        if (t.channel != Anim3DChannel::Rotation) continue;
        int i = 0;
        for (ClipKey& k : t.keys) {
            const Quat r = Quat::from_euler_deg({k.value[0] + noise(seed), k.value[1], k.value[2]});
            const float sign = (i++ % 3 == 1) ? -1.0f : 1.0f;  // q and -q are the same rotation
            k.value = {sign * r.x, sign * r.y, sign * r.z, sign * r.w};
        }
    }
    // The same rotations with every sign as the first key has it.
    Anim3DClip same = q;
    for (Anim3DTrack& t : same.tracks)
        for (ClipKey& k : t.keys)
            if (t.channel == Anim3DChannel::Rotation && k.value[3] < 0.0f)
                k.value = {-k.value[0], -k.value[1], -k.value[2], -k.value[3]};
    CleanOptions opt;
    opt.jitter = 0.3f;
    auto r = clean_anim3d(q, p.rig, opt);
    auto rs = clean_anim3d(same, p.rig, opt);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    REQUIRE(rs.ok());
    CHECK(r->clip.quat);
    CHECK(r->report.maxRotationError == doctest::Approx(rs->report.maxRotationError).epsilon(0.02));
    for (const Anim3DTrack& t : r->clip.tracks) {
        if (t.channel != Anim3DChannel::Rotation) continue;
        for (std::size_t i = 0; i < t.keys.size(); ++i) {
            const auto& v = t.keys[i].value;
            CHECK(std::sqrt(v[0] * v[0] + v[1] * v[1] + v[2] * v[2] + v[3] * v[3]) ==
                  doctest::Approx(1.0f).epsilon(1e-3));
            if (i > 0) {
                const auto& u = t.keys[i - 1].value;
                CHECK(u[0] * v[0] + u[1] * v[1] + u[2] * v[2] + u[3] * v[3] > 0.0f);
            }
        }
    }
}

TEST_CASE("anim3d_clean: a looping clip is smoothed across its seam") {
    const Baked& p = *person();
    Anim3DClip loop = dense_copy(generate(p, "walk"), 30.0f);
    REQUIRE(loop.loop);
    std::uint32_t seed = 99;
    for (Anim3DTrack& t : loop.tracks)
        if (t.channel == Anim3DChannel::Rotation) {
            for (ClipKey& k : t.keys)
                for (std::size_t c = 0; c < 3; ++c) k.value[c] += 3.0f * noise(seed);
            t.keys.back().value = t.keys.front().value;  // a closed loop
        }
    CleanOptions opt;
    opt.jitter = 0.5f;
    opt.errorBudget = 0.0f;
    auto r = clean_anim3d(loop, p.rig, opt);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    bool seam = false;
    for (const std::string& n : r->report.notes) seam = seam || n.find("across the loop seam") != std::string::npos;
    CHECK(seam);
    // The step over the seam is no larger than the steps beside it (the noise there was smoothed with its other side).
    for (const Anim3DTrack& t : r->clip.tracks) {
        if (t.channel != Anim3DChannel::Rotation || t.keys.size() < 8) continue;
        CHECK(t.keys.front().value == t.keys.back().value);
        const auto step = [&](std::size_t a, std::size_t b) {
            float s = 0;
            for (std::size_t c = 0; c < 3; ++c) s += std::fabs(t.keys[a].value[c] - t.keys[b].value[c]);
            return s;
        };
        const std::size_t m = t.keys.size();
        CHECK(step(m - 2, m - 1) < 12.0f);
        CHECK(step(0, 1) < 12.0f);
    }
}

TEST_CASE("anim3d_clean: short clips, a contact that starts the clip and a one-frame contact") {
    const Baked& p = *person();
    Anim3DClip walk = generate(p, "walk");
    CleanOptions opt;
    opt.lockFeet = true;
    opt.rootOverFeet = true;

    Anim3DClip start = walk;  // foot_l stands from the first frame
    start.contacts = {{"foot_l", 0.0f, 0.3f}, {"foot_r", 0.5f, 0.8f}};
    auto a = clean_anim3d(start, p.rig, opt);
    REQUIRE_MESSAGE(a.ok(), (a.ok() ? std::string() : a.error().to_string()));
    CHECK(a->report.worstSlideAfter <= a->report.worstSlideBefore + 0.003f);

    Anim3DClip one = walk;  // a contact one frame long
    one.contacts = {{"foot_l", 0.5f, 0.5f}};
    auto b = clean_anim3d(one, p.rig, opt);
    REQUIRE_MESSAGE(b.ok(), (b.ok() ? std::string() : b.error().to_string()));
    CHECK(b->clip.contacts.size() == 1);

    Anim3DClip shortClip;  // one tenth of a second: three frames
    shortClip.duration = 0.1f;
    shortClip.tracks.push_back({"thigh_l", Anim3DChannel::Rotation, {}});
    for (float t : {0.0f, 0.1f}) {
        ClipKey k;
        k.t = t;
        k.value = {t * 100.0f, 0.0f, 0.0f, 0.0f};
        shortClip.tracks[0].keys.push_back(k);
    }
    CleanOptions plain;
    plain.jitter = 0.5f;
    auto c = clean_anim3d(shortClip, p.rig, plain);
    REQUIRE_MESSAGE(c.ok(), (c.ok() ? std::string() : c.error().to_string()));
    CHECK(c->clip.tracks.size() == 1);
    CHECK(c->clip.tracks[0].keys.size() >= 2);
}

TEST_CASE("anim3d_clean: a clip whose work memory is over the budget is refused before anything is allocated") {
    const Baked& p = *person();
    // A rig of 500 more bones than the person: its 9000 frames of world poses alone are over 192 MB.
    SkeletonAsset big = *p.sk;
    const int root = big.find_node("root");
    REQUIRE(root >= 0);
    for (int i = 0; i < 500; ++i) {
        SkelNode n;
        n.name = "extra_" + std::to_string(i);
        n.parent = root;
        big.nodes.push_back(n);
        big.order.push_back(int(big.nodes.size()) - 1);
    }
    const Rig3D rig = make_rig3d(big);
    Anim3DClip clip = generate(p, "idle");
    clip.duration =
        300.0f;  // 9000 frames at 30 fps: inside the frame limit, so the memory limit is the one that speaks
    auto r = clean_anim3d(clip, rig, CleanOptions{});
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/options/fps") != std::string::npos);
    CHECK(r.error().message.find("MB (the limit is 192 MB)") != std::string::npos);
    CHECK(r.error().hint.find("Lower fps") != std::string::npos);
    CleanOptions fewer;
    fewer.fps = 5.0f;  // the same clip at 5 fps fits
    auto ok = clean_anim3d(clip, rig, fewer);
    CHECK_MESSAGE(ok.ok(), (ok.ok() ? std::string() : ok.error().to_string()));
}

TEST_CASE("anim3d_clean: limits and bad options are teaching errors with a pointer") {
    const Baked& p = *person();
    Anim3DClip big = generate(p, "idle");
    big.duration = 400.0f;  // 12000 frames at 30 fps
    auto r = clean_anim3d(big, p.rig, CleanOptions{});
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/options/fps") != std::string::npos);
    CHECK(r.error().hint.find("Lower fps") != std::string::npos);

    const float nan = std::nanf("");
    CleanOptions e;
    e.errorBudget = nan;
    auto a = clean_anim3d(generate(p, "idle"), p.rig, e);
    REQUIRE_FALSE(a.ok());
    CHECK(a.error().message.find("/options/errorBudget") != std::string::npos);
    CleanOptions t;
    t.translationBudget = -1.0f;
    auto b = clean_anim3d(generate(p, "idle"), p.rig, t);
    REQUIRE_FALSE(b.ok());
    CHECK(b.error().message.find("/options/translationBudget") != std::string::npos);
    CleanOptions h;
    h.contactHeight = nan;
    auto c = clean_anim3d(generate(p, "idle"), p.rig, h);
    REQUIRE_FALSE(c.ok());
}

TEST_CASE("anim3d_clean: foot_skate keeps one entry per contact, flagged when the rig has no such bone; repeated "
          "tracks count once") {
    const Baked& p = *person();
    Anim3DClip walk = generate(p, "walk");
    walk.contacts.insert(walk.contacts.begin(), {"tail_9", 0.0f, 0.2f});
    const FootSkateReport s = foot_skate(walk, p.rig);
    REQUIRE(s.feet.size() == 3);
    CHECK_FALSE(s.feet[0].known);
    CHECK(s.feet[0].bone == "tail_9");
    CHECK(s.feet[1].known);
    CHECK(s.worstBone != "tail_9");

    Anim3DClip idle = generate(p, "idle");
    Anim3DTrack again = idle.tracks.front();  // the same bone and channel twice: the last one plays
    again.keys.resize(2);
    idle.tracks.push_back(again);
    auto r = clean_anim3d(idle, p.rig, CleanOptions{});
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    int expect = 0;
    for (std::size_t i = 1; i < idle.tracks.size(); ++i) expect += int(idle.tracks[i].keys.size());
    CHECK(r->report.keysBefore == expect);
}

TEST_CASE("anim3d_clean: foot_skate measures at the clip's own key times, so a slide between two samples is found") {
    const Baked& p = *person();
    Anim3DClip clip = generate(p, "idle");
    clip.groundSpeed = 0.0f;
    clip.contacts = {{"foot_l", 0.0f, 0.3f}};
    clip.duration = std::max(clip.duration, 0.5f);
    Anim3DTrack& rt = track_of(clip, "root", Anim3DChannel::Translation);
    rt.keys.clear();
    // The root leaps one unit sideways for a thousandth of a second between the samples of 60 per second (0.1 and 0.1167).
    const std::array<std::pair<float, float>, 5> spike{
        {{0.0f, 0.0f}, {0.1f, 0.0f}, {0.1005f, 1.0f}, {0.101f, 0.0f}, {clip.duration, 0.0f}}};
    for (const auto& [t, x] : spike) {
        ClipKey k;
        k.t = t;
        k.value = {x, 0.0f, 0.0f, 0.0f};
        rt.keys.push_back(k);
    }
    for (Anim3DTrack& t : clip.tracks)
        if (&t != &rt && t.channel == Anim3DChannel::Translation) t.keys.clear();
    const FootSkateReport s = foot_skate(clip, p.rig);
    REQUIRE(s.feet.size() == 1);
    CHECK(s.feet[0].known);
    CHECK(s.feet[0].worstSlide > 0.9f);
}

TEST_CASE("clean and retarget keep a weights track on a node that is not a bone, and the rig check accepts it") {
    const Baked& p = *person();
    int node = -1;
    for (int n = 0; n < int(p.sk->nodes.size()); ++n)
        if (!p.rig.is_bone(n)) node = n;
    REQUIRE(node >= 0);
    Anim3DClip clip = generate(p, "idle");
    Anim3DTrack t;
    t.bone = p.sk->nodes[std::size_t(node)].name;
    t.channel = Anim3DChannel::Weights;
    t.target = "smile";
    ClipKey k0, k1;
    k1.t = clip.duration;
    k1.value = {1, 0, 0, 0};
    t.keys = {k0, k1};
    clip.tracks.push_back(t);
    for (const ClipIssue& i : check_anim3d_rig(clip, p.rig)) CHECK_MESSAGE(false, i.pointer, ": ", i.message);
    auto cleaned = clean_anim3d(clip, p.rig, CleanOptions{});
    INFO((cleaned.ok() ? std::string() : cleaned.error().to_string()));
    REQUIRE(cleaned.ok());
    int kept = 0;
    for (const Anim3DTrack& o : cleaned->clip.tracks)
        if (o.channel == Anim3DChannel::Weights && o.target == "smile" && o.keys.size() == 2) ++kept;
    CHECK(kept == 1);
    auto moved = retarget_anim3d(clip, p.rig, p.rig);
    INFO((moved.ok() ? std::string() : moved.error().to_string()));
    REQUIRE(moved.ok());
    kept = 0;
    for (const Anim3DTrack& o : moved->clip.tracks)
        if (o.channel == Anim3DChannel::Weights && o.target == "smile") ++kept;
    CHECK(kept == 1);
}
