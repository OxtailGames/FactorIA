// Cleaning 3D bone clips: smoothing, foot contacts, the foot lock, the root over the feet and key reduction (anim3d_clean.h).
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <memory>

#include "fa/core/json.h"
#include "fa/scene/anim3d.h"
#include "fa/scene/anim3d_clean.h"
#include "fa/scene/anim3d_gen.h"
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
        auto rd = parse_rig_doc(J(R"({"format":"factoria.rig/1","model":"p.model.json","template":"humanoid","options":{}})"),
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
            k.value = sample_anim3d_track(*std::find_if(c.tracks.begin(), c.tracks.end(), [&](const Anim3DTrack& o) {
                                              return o.bone == t.bone && o.channel == t.channel;
                                          }),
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
    CHECK(r->report.maxRotationError < 25.0f);  // the knees: a 3 cm pelvis drift and noise on nearly straight legs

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
