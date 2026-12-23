// update_face (M108): moods and their blend, blinks (deterministic per seed), the look on morph targets and Puppet2D, the mouth that
// yields to LipSync, the base rule against an animator, ARKit names, the 3D eye bones and hostile input.
#include <doctest.h>

#include <cmath>
#include <limits>
#include <map>
#include <string>
#include <vector>

#include "fa/core/features.h"
#include "fa/scene/animation.h"
#include "fa/scene/components.h"
#include "fa/scene/face.h"
#include "fa/scene/moods.h"
#include "fa/scene/puppet2d.h"
#include "fa/scene/world.h"

using namespace fa;

namespace {

constexpr float kDt = 1.0f / 60.0f;

struct Rig {
    World world;
    Entity e;
    FaceHooks hooks;
    std::map<std::string, std::shared_ptr<const MoodsDoc>> docs;
    Rig() {
        ensure_builtin_components();
        hooks.moods = [this](const std::string& path, std::string* error) -> std::shared_ptr<const MoodsDoc> {
            auto it = docs.find(path);
            if (it == docs.end()) {
                if (error) *error = "no such file";
                return nullptr;
            }
            return it->second;
        };
        e = world.create("face", "face");
    }
    Face& face() { return *world.get<Face>(e); }
    Face& add_face() {
        Face& f = world.add<Face>(e);
        f.blink = false;
        f.moodBlend = 0.0f;
        return f;
    }
    MorphWeights& add_morph(std::initializer_list<const char*> names) {
        MorphWeights& m = world.add<MorphWeights>(e);
        for (const char* n : names) morph_set_weight(m, n, 0.0f);
        return m;
    }
    Entity add_target(Vec3 at) {
        Entity t = world.create("target", "target");
        world.set_world_position(t, at);
        return t;
    }
    void step(int n = 1) {
        for (int i = 0; i < n; ++i) {
            face_begin_step(world);
            update_face(world, kDt, hooks);
            update_face_eyes(world, kDt);
        }
    }
};

float w(const MorphWeights& m, const char* name) { return morph_weight(m, name); }
// Equal to `v` within `tol` (an absolute margin, which doctest::Approx has no member for).
doctest::Approx within(float v, double tol) { return doctest::Approx(v).scale(1.0).epsilon(tol / (1.0 + std::abs(v))); }

const std::initializer_list<const char*> kFaceNames = {"blinkLeft", "blinkRight", "browInnerUp", "smile",  "frown",
                                                       "jawOpen",   "lookLeft",   "lookRight",   "lookUp", "lookDown"};

}  // namespace

TEST_CASE("face: a mood blends to its channels over moodBlend, scaled by moodWeight") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    Rig r;
    Face& f = r.add_face();
    MorphWeights& m = r.add_morph(kFaceNames);
    f.mood = "happy";  // smile 0.8, browInnerUp 0.1
    f.moodBlend = 0.5f;
    f.moodWeight = 0.5f;
    r.step();  // the first step starts at the mood
    CHECK(w(m, "smile") == doctest::Approx(0.4f));
    f.moodWeight = 1.0f;
    r.step(15);  // a quarter of the 0.5 s blend asked for
    CHECK(w(m, "smile") > 0.4f);
    CHECK(w(m, "smile") < 0.8f);
    r.step(30);
    CHECK(w(m, "smile") == doctest::Approx(0.8f));
    CHECK(w(m, "browInnerUp") == doctest::Approx(0.1f));
    // another mood: the smile goes away, the frown comes in, and in the middle it is in between
    f.mood = "sad";  // frown 0.7, browInnerUp 0.8
    r.step(15);
    CHECK(w(m, "smile") < 0.8f);
    CHECK(w(m, "smile") > 0.0f);
    r.step(30);
    CHECK(w(m, "smile") == doctest::Approx(0.0f));
    CHECK(w(m, "frown") == doctest::Approx(0.7f));
    CHECK(w(m, "browInnerUp") == doctest::Approx(0.8f));
}

TEST_CASE("face: an unknown mood keeps the face as it was and a moods document redefines names") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    Rig r;
    Face& f = r.add_face();
    MorphWeights& m = r.add_morph(kFaceNames);
    f.mood = "happy";
    r.step();
    CHECK(w(m, "smile") == doctest::Approx(0.8f));
    f.mood = "gleeful";  // nothing of that name: said once, the mood stays
    r.step(5);
    CHECK(w(m, "smile") == doctest::Approx(0.8f));

    auto doc = std::make_shared<MoodsDoc>();
    Mood smug;
    smug.name = "smug";
    smug.channels[std::size_t(FaceChannel::smile)] = 0.4f;
    Mood happy;
    happy.name = "Happy";  // a name of the document wins over the built-in, ignoring case
    happy.channels[std::size_t(FaceChannel::smile)] = 0.5f;
    doc->moods = {smug, happy};
    r.docs["my.moods.json"] = doc;
    f.moods = "my.moods.json";
    f.mood = "smug";
    r.step();
    CHECK(w(m, "smile") == doctest::Approx(0.4f));
    f.mood = "happy";
    r.step();
    CHECK(w(m, "smile") == doctest::Approx(0.5f));
    // a document that is replaced (a hot reload gives a new pointer) is read again
    auto doc2 = std::make_shared<MoodsDoc>(*doc);
    doc2->moods[1].channels[std::size_t(FaceChannel::smile)] = 0.25f;
    r.docs["my.moods.json"] = doc2;
    r.step();
    CHECK(w(m, "smile") == doctest::Approx(0.25f));
    CHECK(f.rt.docSeen == doc2);  // the face holds the document it read: a new one can never take its address
    doc2.reset();
    // a document that cannot be read leaves the built-ins
    f.moods = "missing.moods.json";
    r.step();
    CHECK(w(m, "smile") == doctest::Approx(0.8f));
}

namespace {
// The steps at which the left lid starts to close, over `seconds`.
std::vector<int> blink_starts(std::uint64_t seed, Vec2 interval, float duration, float seconds, float* peak = nullptr) {
    Rig r;
    r.world.rng().reseed(seed);
    Face& f = r.add_face();
    f.blink = true;
    f.blinkInterval = interval;
    f.blinkDuration = duration;
    MorphWeights& m = r.add_morph(kFaceNames);
    std::vector<int> starts;
    float prev = 0.0f, top = 0.0f;
    const int steps = int(seconds / kDt);
    for (int i = 0; i < steps; ++i) {
        r.step();
        const float v = w(m, "blinkLeft");
        if (v > 0.0f && prev == 0.0f) starts.push_back(i);
        CHECK(w(m, "blinkRight") == doctest::Approx(v));
        top = std::max(top, v);
        prev = v;
    }
    if (peak) *peak = top;
    return starts;
}
}  // namespace

TEST_CASE("face: blinks are spaced inside blinkInterval, close the lids fully, and replay the same per seed") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    float peak = 0.0f;
    const std::vector<int> a = blink_starts(7, {1.0f, 2.0f}, 0.2f, 40.0f, &peak);
    CHECK(a.size() >= 20);
    CHECK(a.size() <= 41);
    CHECK(peak > 0.98f);
    CHECK(peak <= 1.0f);
    for (std::size_t i = 1; i < a.size(); ++i) {
        const float gap = float(a[i] - a[i - 1]) * kDt;
        CHECK(gap >= 1.0f - 2 * kDt);
        CHECK(gap <= 2.0f + 3 * kDt);  // the lids leave 0 one step after the draw time
    }
    CHECK(blink_starts(7, {1.0f, 2.0f}, 0.2f, 40.0f) == a);
    CHECK(blink_starts(8, {1.0f, 2.0f}, 0.2f, 40.0f) != a);
    // a swapped pair is put right
    const std::vector<int> swapped = blink_starts(7, {2.0f, 1.0f}, 0.2f, 40.0f);
    CHECK(swapped == a);
}

TEST_CASE("face: blink off draws nothing, and the blink shuts the lids on top of the mood") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    Rig r;
    Face& f = r.add_face();
    MorphWeights& m = r.add_morph(kFaceNames);
    const std::uint64_t before = r.world.rng().state();
    r.step(120);
    CHECK(r.world.rng().state() == before);
    CHECK(w(m, "blinkLeft") == 0.0f);

    f.blink = true;
    f.blinkInterval = {0.0f, 0.0f};
    f.blinkDuration = 0.3f;
    auto doc = std::make_shared<MoodsDoc>();
    Mood sleepy;
    sleepy.name = "sleepy";
    sleepy.channels[std::size_t(FaceChannel::blinkL)] = 0.5f;
    sleepy.channels[std::size_t(FaceChannel::blinkR)] = 0.5f;
    doc->moods = {sleepy};
    r.docs["m.moods.json"] = doc;
    f.moods = "m.moods.json";
    f.mood = "sleepy";
    float lo = 1.0f, hi = 0.0f;
    for (int i = 0; i < 120; ++i) {
        r.step();
        lo = std::min(lo, w(m, "blinkLeft"));
        hi = std::max(hi, w(m, "blinkLeft"));
    }
    CHECK(lo == doctest::Approx(0.5f));  // never opens past the mood
    CHECK(hi > 0.98f);
}

TEST_CASE("face: the mouth channels give way to the activity of a LipSync, the brows and lids do not") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    Rig r;
    Face& f = r.add_face();
    MorphWeights& m = r.add_morph(kFaceNames);
    LipSync& lip = r.world.add<LipSync>(r.e);
    f.mood = "surprised";  // jawOpen 0.5, browInnerUp 0.7
    lip.activity = 0.0f;
    r.step();
    CHECK(w(m, "jawOpen") == doctest::Approx(0.5f));
    lip.activity = 0.5f;
    r.step();
    CHECK(w(m, "jawOpen") == doctest::Approx(0.25f));
    lip.activity = 1.0f;
    r.step();
    CHECK(w(m, "jawOpen") == doctest::Approx(0.0f));
    CHECK(w(m, "browInnerUp") == doctest::Approx(0.7f));
    lip.activity = 0.0f;  // the voice ended: the mouth is the mood's again
    r.step();
    CHECK(w(m, "jawOpen") == doctest::Approx(0.5f));
}

TEST_CASE("face: the look turns into lookLeft/lookRight/lookUp/lookDown, clamped by the limits") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    Rig r;
    Face& f = r.add_face();
    MorphWeights& m = r.add_morph(kFaceNames);
    // no target: straight ahead
    r.step(30);
    CHECK(w(m, "lookLeft") == 0.0f);
    CHECK(w(m, "lookRight") == 0.0f);

    Entity t = r.add_target({10.0f, 0.0f, 1.0f});  // +X is the character's left
    f.lookAt = t;
    r.step(120);
    CHECK(w(m, "lookLeft") == doctest::Approx(1.0f).epsilon(0.001));
    CHECK(w(m, "lookRight") == 0.0f);
    r.world.set_world_position(t, {-10.0f, 0.0f, 1.0f});
    r.step(120);
    CHECK(w(m, "lookRight") == doctest::Approx(1.0f).epsilon(0.001));
    CHECK(w(m, "lookLeft") == 0.0f);
    // inside the limits: 20 degrees of a 40 degree limit is half
    r.world.set_world_position(t, {std::tan(radians(20.0f)), 0.0f, 1.0f});
    r.step(120);
    CHECK(w(m, "lookLeft") == doctest::Approx(0.5f).epsilon(0.01));
    // lookWeight scales it
    f.lookWeight = 0.5f;
    r.step(120);
    CHECK(w(m, "lookLeft") == doctest::Approx(0.25f).epsilon(0.01));
    f.lookWeight = 1.0f;
    // up and down use the pitch limit (25 degrees)
    r.world.set_world_position(t, {0.0f, 5.0f, 5.0f});
    r.step(120);
    CHECK(w(m, "lookUp") == doctest::Approx(1.0f).epsilon(0.001));
    r.world.set_world_position(t, {0.0f, -std::tan(radians(12.5f)), 1.0f});
    r.step(120);
    CHECK(w(m, "lookDown") == doctest::Approx(0.5f).epsilon(0.01));
    CHECK(w(m, "lookUp") == 0.0f);
    // a limit of 0 means the eyes do not turn on that axis
    f.lookYawLimit = 0.0f;
    r.world.set_world_position(t, {10.0f, 0.0f, 1.0f});
    r.step(120);
    CHECK(w(m, "lookLeft") == within(0.0f, 1e-4));
    CHECK(w(m, "lookRight") == within(0.0f, 1e-4));
}

TEST_CASE("face: a target behind the head does not flip sides, a destroyed target lets the eyes return") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    Rig r;
    Face& f = r.add_face();
    MorphWeights& m = r.add_morph(kFaceNames);
    Entity t = r.add_target({-0.5f, 0.0f, -5.0f});
    f.lookAt = t;
    r.step(120);
    CHECK(w(m, "lookRight") == doctest::Approx(1.0f).epsilon(0.001));
    r.world.set_world_position(t, {0.0f, 0.0f, -5.0f});  // exactly behind: the side it was on
    r.step(120);
    CHECK(w(m, "lookRight") == doctest::Approx(1.0f).epsilon(0.001));
    CHECK(w(m, "lookLeft") == 0.0f);
    r.world.destroy(t);
    r.world.flush();
    r.step(120);
    CHECK(w(m, "lookRight") == within(0.0f, 0.001));
    // the target on the face itself is no direction
    f.lookAt = r.e;
    r.step(60);
    CHECK(w(m, "lookRight") == within(0.0f, 0.001));
}

TEST_CASE("face: lookPoint is used when lookAtPoint is on, hostile numbers are no target") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    Rig r;
    Face& f = r.add_face();
    MorphWeights& m = r.add_morph(kFaceNames);
    f.lookPoint = {3.0f, 0.0f, 3.0f};
    r.step(60);
    CHECK(w(m, "lookLeft") == 0.0f);  // lookAtPoint is off
    f.lookAtPoint = true;
    r.step(120);
    CHECK(w(m, "lookLeft") == doctest::Approx(1.0f).epsilon(0.001));
    const float nan = std::numeric_limits<float>::quiet_NaN();
    f.lookPoint = {nan, 0.0f, 1.0f};
    f.lookWeight = nan;
    f.lookYawLimit = nan;
    f.moodWeight = nan;
    f.blinkDuration = nan;
    f.blinkInterval = {nan, nan};
    f.blink = true;
    r.step(300);
    for (const char* name : {"lookLeft", "lookRight", "lookUp", "lookDown", "blinkLeft", "smile"}) {
        INFO(name);
        CHECK(std::isfinite(w(m, name)));
        CHECK(w(m, name) >= 0.0f);
        CHECK(w(m, name) <= 1.0f);
    }
}

TEST_CASE("face: ARKit names are driven like the engine's own") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    Rig r;
    Face& f = r.add_face();
    MorphWeights& m = r.add_morph({"eyeBlinkLeft", "eyeBlinkRight", "browInnerUp", "mouthSmileLeft", "mouthSmileRight",
                                   "browDownLeft", "browDownRight", "jawOpen", "eyeSquintLeft", "unrelated"});
    f.mood = "angry";  // browDown 0.9, frown 0.4, squintL 0.4, squintR 0.4, sneer 0.3
    r.step();
    CHECK(w(m, "browDownLeft") == doctest::Approx(0.9f));
    CHECK(w(m, "browDownRight") == doctest::Approx(0.9f));
    CHECK(w(m, "eyeSquintLeft") == doctest::Approx(0.4f));
    CHECK(w(m, "unrelated") == 0.0f);
    f.mood = "happy";
    r.step();
    CHECK(w(m, "mouthSmileLeft") == doctest::Approx(0.8f));
    CHECK(w(m, "mouthSmileRight") == doctest::Approx(0.8f));
    f.blink = true;
    f.blinkInterval = {0.0f, 0.0f};
    f.blinkDuration = 0.2f;
    float top = 0.0f;
    for (int i = 0; i < 60; ++i) {
        r.step();
        top = std::max(top, w(m, "eyeBlinkLeft"));
        CHECK(w(m, "eyeBlinkRight") == doctest::Approx(w(m, "eyeBlinkLeft")));
    }
    CHECK(top > 0.98f);
}

TEST_CASE("face: it writes on top of an animator and gives the base back, never piling up") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    Rig r;
    Face& f = r.add_face();
    MorphWeights& m = r.add_morph(kFaceNames);
    f.mood = "happy";  // smile 0.8
    // an animator rewrites the target every step
    for (int i = 0; i < 5; ++i) {
        morph_set_weight(m, "smile", 0.3f);
        r.step();
        CHECK(w(m, "smile") == doctest::Approx(0.3f + 0.8f * 0.7f));
    }
    // nobody rewrites it: Face's own value is not taken for a new base
    for (int i = 0; i < 10; ++i) {
        r.step();
        CHECK(w(m, "smile") == doctest::Approx(0.3f + 0.8f * 0.7f));
    }
    // what the systems before Face see is their own value
    face_begin_step(r.world);
    CHECK(w(m, "smile") == doctest::Approx(0.3f));
    // a script wrote another value: it is the new base
    morph_set_weight(m, "smile", 0.6f);
    face_begin_step(r.world);
    CHECK(w(m, "smile") == doctest::Approx(0.6f));
    update_face(r.world, kDt, r.hooks);
    CHECK(w(m, "smile") == doctest::Approx(0.6f + 0.8f * 0.4f));
    face_begin_step(r.world);
    CHECK(w(m, "smile") == doctest::Approx(0.6f));
}

TEST_CASE("face: the names of the targets can change between steps") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    Rig r;
    Face& f = r.add_face();
    MorphWeights& m = r.add_morph({"smile", "other"});
    f.mood = "happy";
    r.step();
    CHECK(w(m, "smile") == doctest::Approx(0.8f));
    morph_set_weight(m, "jawOpen", 0.0f);  // another target appears
    f.mood = "surprised";
    r.step();
    CHECK(w(m, "jawOpen") == doctest::Approx(0.5f));
    CHECK(w(m, "other") == 0.0f);
}

namespace {
struct PuppetRig : Rig {
    Puppet2D& puppet() { return *world.get<Puppet2D>(e); }
    PuppetRig() {
        add_face();
        world.add<Puppet2D>(e);
    }
};
}  // namespace

TEST_CASE("face: a Puppet2D blinks, holds the mood and looks") {
    PuppetRig r;
    Face& f = r.face();
    Puppet2D& p = r.puppet();
    f.mood = "happy";
    r.step();
    CHECK(p.mouthSmile == doctest::Approx(0.8f));
    CHECK(p.browRaise == doctest::Approx(0.1f * 1.0f + 0.5f * 0.1f));
    CHECK(p.eyeOpen == doctest::Approx(1.0f));
    f.blink = true;
    f.blinkInterval = {0.0f, 0.0f};
    f.blinkDuration = 0.3f;
    float lowest = 1.0f;
    for (int i = 0; i < 60; ++i) {
        r.step();
        lowest = std::min(lowest, p.eyeOpen);
        CHECK(p.eyeOpen >= 0.0f);
        CHECK(p.eyeOpen <= 1.0f);
    }
    CHECK(lowest < 0.02f);
    f.blink = false;
    r.step(30);
    CHECK(p.eyeOpen == doctest::Approx(1.0f));

    // the look: lookX is on the character's side like headTurn, so +X of the entity (the viewer's right, the character's left in
    // a front view) is a negative lookX, and the head follows the eyes
    Entity t = r.add_target({5.0f, 0.0f, 0.0f});
    f.lookAt = t;
    r.step(120);
    CHECK(p.lookX == doctest::Approx(-1.0f).epsilon(0.001));
    CHECK(p.lookY == within(0.0f, 0.001));
    CHECK(p.headTurn == doctest::Approx(-0.25f).epsilon(0.001));
    r.world.set_world_position(t, {-5.0f, 0.0f, 0.0f});
    r.step(120);
    CHECK(p.lookX == doctest::Approx(1.0f).epsilon(0.001));
    CHECK(p.headTurn == doctest::Approx(0.25f).epsilon(0.001));
    r.world.set_world_position(t, {0.0f, 5.0f, 0.0f});
    r.step(120);
    CHECK(p.lookY == doctest::Approx(1.0f).epsilon(0.001));
    CHECK(p.lookX == within(0.0f, 0.001));
}

TEST_CASE("face: a Puppet2D with an Animator of 2D clips looks in 2D, not with the 3D yaw") {
    PuppetRig r;
    Face& f = r.face();
    Puppet2D& p = r.puppet();
    Animator& a = r.world.add<Animator>(r.e);  // the 2D animator on the puppet's root: clips, no model, no skeleton
    a.clips = Json::object({{"walk", "anim/walk.anim.json"}});
    REQUIRE(!a.rt.skeleton);
    // straight to the side of the entity (z = 0): a 3D yaw of atan2(x, z) would saturate and flip the sign for x < 0
    Entity t = r.add_target({0.5f, 0.0f, 0.0f});
    f.lookAt = t;
    r.step(120);
    CHECK(p.lookX == doctest::Approx(-1.0f).epsilon(0.001));
    r.world.set_world_position(t, {-0.5f, 0.0f, 0.0f});
    r.step(120);
    CHECK(p.lookX == doctest::Approx(1.0f).epsilon(0.001));
    // 20 degrees of a 40 degree limit is half, as in the 3D case
    r.world.set_world_position(t, {-std::tan(radians(20.0f)), 1.0f, 0.0f});
    r.step(120);
    CHECK(p.lookX == doctest::Approx(0.5f).epsilon(0.02));
}

TEST_CASE("face: an Animator with a model and no skeleton yet counts as 3D, so the look does not jump when it loads") {
    PuppetRig r;
    Face& f = r.face();
    Puppet2D& p = r.puppet();
    Animator& a = r.world.add<Animator>(r.e);
    a.model = "assets/models/hero.glb";  // the skeleton arrives a few frames later
    REQUIRE(!a.rt.skeleton);
    // 20 degrees to the character's left, straight ahead in z: 3D reads a yaw of 20 degrees (half of the 40 degree limit), 2D would
    // read x against y (a yaw of 90 degrees) and saturate
    Entity t = r.add_target({std::tan(radians(20.0f)), 0.0f, 1.0f});
    f.lookAt = t;
    r.step(120);
    CHECK(p.lookX == doctest::Approx(-0.5f).epsilon(0.02));
}

TEST_CASE("face: lookOrigin measures the look from the head, not from the feet") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    Rig r;
    Face& f = r.add_face();
    MorphWeights& m = r.add_morph(kFaceNames);
    Entity head = r.world.create("head", "head");
    r.world.set_parent(head, r.e);
    r.world.set_world_position(head, {0.0f, 1.7f, 0.0f});
    Entity t = r.add_target({0.0f, 1.7f, 3.0f});  // straight ahead of the eyes
    f.lookAt = t;
    r.step(120);
    CHECK(w(m, "lookUp") > 0.9f);  // from the root (the feet) the target is high above it
    f.lookOrigin = head;
    r.step(120);
    CHECK(w(m, "lookUp") == within(0.0f, 1e-3));
    CHECK(w(m, "lookLeft") == within(0.0f, 1e-3));
    r.world.set_world_position(t, {std::tan(radians(20.0f)), 1.7f, 1.0f});
    r.step(120);
    CHECK(w(m, "lookLeft") == doctest::Approx(0.5f).epsilon(0.02));
    // an origin that is gone: back to the entity of the Face
    r.world.destroy_immediate(head);
    r.step(120);
    CHECK(w(m, "lookUp") > 0.9f);
}

TEST_CASE("face: a copied Face starts with a fresh runtime, so duplicates do not blink in step") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    Rig r;
    Face& f = r.add_face();
    f.blink = true;
    r.add_morph(kFaceNames);
    r.step(10);
    REQUIRE(f.rt.started);
    REQUIRE(f.rt.nextBlink >= 0.0);
    const Face copy = f;
    CHECK_FALSE(copy.rt.started);
    CHECK(copy.rt.nextBlink == -1.0);
    CHECK(copy.rt.time == 0.0);
    CHECK(copy.blink == f.blink);  // the fields are copied
    Face assigned;
    assigned = f;
    CHECK_FALSE(assigned.rt.started);
    CHECK(assigned.rt.nextBlink == -1.0);
}

TEST_CASE("face: release_face gives back a blink and a mood in the middle of the step, and not twice") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    Rig r;
    Face& f = r.add_face();
    MorphWeights& m = r.add_morph(kFaceNames);
    f.mood = "happy";
    r.step(3);
    REQUIRE(w(m, "smile") > 0.5f);
    release_face(r.world, r.e);
    CHECK(w(m, "smile") == 0.0f);
    CHECK(w(m, "browInnerUp") == 0.0f);
    release_face(r.world, r.e);  // nothing to give back the second time
    CHECK(w(m, "smile") == 0.0f);
    // a weight the game changed after the face wrote it stays the game's
    r.step(3);
    morph_set_weight(m, "smile", 0.33f);
    release_face(r.world, r.e);
    CHECK(w(m, "smile") == doctest::Approx(0.33f));
}

TEST_CASE("face: lookX of a mood looks at the same side of the character in 3D and in 2D") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    auto doc = std::make_shared<MoodsDoc>();
    Mood glance;
    glance.name = "glance";
    glance.channels[std::size_t(FaceChannel::lookX)] = 1.0f;  // +1 is the character's right
    doc->moods = {glance};
    {
        Rig r;
        r.docs["m.moods.json"] = doc;
        Face& f = r.add_face();
        f.moods = "m.moods.json";
        f.mood = "glance";
        MorphWeights& m = r.add_morph(kFaceNames);
        r.step(5);
        CHECK(w(m, "lookRight") == doctest::Approx(1.0f));
        CHECK(w(m, "lookLeft") == 0.0f);
    }
    {
        PuppetRig r;
        r.docs["m.moods.json"] = doc;
        Face& f = r.face();
        f.moods = "m.moods.json";
        f.mood = "glance";
        r.step(5);
        CHECK(r.puppet().lookX == doctest::Approx(1.0f));
        CHECK(r.puppet().headTurn == doctest::Approx(0.25f));  // the head turns to the side the eyes look at
    }
}

TEST_CASE("face: a Puppet2D keeps what a clip wrote and the face removes its own writes") {
    PuppetRig r;
    Face& f = r.face();
    Puppet2D& p = r.puppet();
    f.mood = "sad";  // frown 0.7, browInnerUp 0.8, browDown 0.15
    p.mouthSmile = 0.2f;
    r.step();
    CHECK(p.mouthSmile == doctest::Approx(0.2f - 0.7f));
    for (int i = 0; i < 5; ++i) r.step();  // no pile-up
    CHECK(p.mouthSmile == doctest::Approx(0.2f - 0.7f));
    face_begin_step(r.world);
    CHECK(p.mouthSmile == doctest::Approx(0.2f));
    CHECK(p.eyeOpen == 1.0f);
}

TEST_CASE("face: LipSync scales the Puppet2D mouth the same way") {
    PuppetRig r;
    Face& f = r.face();
    f.mood = "surprised";  // jawOpen 0.5, mouthRound 0.3
    LipSync& lip = r.world.add<LipSync>(r.e);
    lip.activity = 1.0f;
    r.step();
    CHECK(r.puppet().mouthOpen == doctest::Approx(0.0f));
    CHECK(r.puppet().mouthRound == doctest::Approx(0.0f));
    lip.activity = 0.0f;
    r.step();
    CHECK(r.puppet().mouthOpen == doctest::Approx(0.5f));
    CHECK(r.puppet().mouthRound == doctest::Approx(0.3f));
}

TEST_CASE("face: an entity with nothing to drive is left alone and the system carries on") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    Rig r;
    Face& f = r.add_face();
    f.blink = true;
    r.step(120);  // a warning once, no crash, nothing written
    CHECK(!r.world.has<MorphWeights>(r.e));
    MorphWeights& m = r.add_morph({"unrelated"});
    r.step(10);
    CHECK(w(m, "unrelated") == 0.0f);
}

TEST_CASE("face: many faces step without a per-step growth of their scratch memory") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    Rig r;
    std::vector<Entity> faces;
    for (int i = 0; i < 40; ++i) {
        Entity e = r.world.create("f", "f" + std::to_string(i));
        Face& f = r.world.add<Face>(e);
        f.blinkInterval = {0.5f, 1.0f};
        MorphWeights& m = r.world.add<MorphWeights>(e);
        for (const char* n : kFaceNames) morph_set_weight(m, n, 0.0f);
        faces.push_back(e);
    }
    r.step(2);
    std::vector<std::size_t> caps;
    for (Entity e : faces) caps.push_back(r.world.get<Face>(e)->rt.morphValue.capacity());
    r.step(300);
    for (std::size_t i = 0; i < faces.size(); ++i)
        CHECK(r.world.get<Face>(faces[i])->rt.morphValue.capacity() == caps[i]);
}

// ----------------------------------------------------------------------------------------------------- 3D eye bones --

namespace {

// root > head > eye_l, eye_r; the head at 1.6 m, the eyes 3 cm to each side (+X is the character's left).
std::shared_ptr<SkeletonAsset> eye_skeleton(bool eyes = true) {
    auto sk = std::make_shared<SkeletonAsset>();
    auto node = [&](const char* name, int parent, Vec3 at) {
        SkelNode n;
        n.name = name;
        n.parent = parent;
        n.translation = at;
        sk->nodes.push_back(n);
    };
    node("root", -1, {0, 0, 0});
    node("head", 0, {0, 1.6f, 0});
    if (eyes) {
        node("eye_l", 1, {0.03f, 0.05f, 0.08f});
        node("eye_r", 1, {-0.03f, 0.05f, 0.08f});
    }
    for (std::size_t i = 0; i < sk->nodes.size(); ++i) sk->order.push_back(int(i));
    SkelSkin skin;
    for (std::size_t i = 0; i < sk->nodes.size(); ++i) {
        skin.joints.push_back(int(i));
        skin.inverseBind.push_back(Mat4{});
    }
    sk->skins.push_back(skin);
    return sk;
}

struct EyeRig : Rig {
    std::shared_ptr<SkeletonAsset> sk;
    EyeRig(bool eyes = true) {
        sk = eye_skeleton(eyes);
        add_face();
        Animator& a = world.add<Animator>(e);
        a.rt.skeleton = sk;
        a.rt.pose = rest_pose(*sk);
        a.rt.solvedPose = a.rt.pose;
        a.rt.needsSolvedPose = true;
        animator_apply_pose(a, a.rt.pose);
    }
    Animator& an() { return *world.get<Animator>(e); }
    // The direction an eye looks along in model space, as (yaw, pitch) in degrees; yaw is positive towards +X.
    std::pair<float, float> aim(int node) {
        const std::vector<Mat4> g = pose_globals(*sk, an().rt.solvedPose);
        const Vec3 d = normalize(g[std::size_t(node)].transform_dir({0, 0, 1}));
        return {degrees(std::atan2(d.x, d.z)), degrees(std::asin(std::clamp(d.y, -1.0f, 1.0f)))};
    }
};

}  // namespace

TEST_CASE("face eyes: the eye bones follow a target within the limits and come back") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    EyeRig r;
    Face& f = r.face();
    MorphWeights& m = r.add_morph(kFaceNames);
    Entity t = r.add_target({0.0f, 1.65f, 5.0f});  // straight ahead of the eyes
    f.lookAt = t;
    r.step(60);
    CHECK(r.aim(2).first == within(0.0f, 0.5));
    CHECK(r.aim(3).first == within(0.0f, 0.5));

    r.world.set_world_position(t, {5.0f, 1.65f, 5.0f});  // 45 degrees to the character's left: past the 40 degree limit
    r.step(60);
    CHECK(r.aim(2).first == within(40.0f, 1.0));
    CHECK(r.aim(3).first == within(40.0f, 1.0));
    CHECK(r.aim(2).second == within(0.0f, 1.0));

    r.world.set_world_position(t, {-5.0f, 1.65f, 5.0f});
    r.step(60);
    CHECK(r.aim(2).first == within(-40.0f, 1.0));

    // 20 degrees up from the eyes: inside the 25 degree limit
    r.world.set_world_position(t, {0.0f, 1.65f + 5.0f * std::tan(radians(20.0f)), 5.0f});
    r.step(60);
    CHECK(r.aim(2).second == within(20.0f, 1.0));
    r.world.set_world_position(t, {0.0f, 1.65f + 50.0f, 5.0f});
    r.step(60);
    CHECK(r.aim(2).second == within(25.0f, 1.0));

    // lookWeight halves the turn
    f.lookWeight = 0.5f;
    r.world.set_world_position(t, {5.0f, 1.65f, 5.0f});
    r.step(60);
    CHECK(r.aim(2).first == within(20.0f, 1.5));
    f.lookWeight = 1.0f;

    // with eye bones the lookLeft/lookRight/lookUp/lookDown targets are not driven
    r.step(10);
    for (const char* n : {"lookLeft", "lookRight", "lookUp", "lookDown"}) CHECK(w(m, n) == 0.0f);

    // no target: the eyes go back to straight ahead
    f.lookAt = kNullEntity;
    r.step(60);
    CHECK(r.aim(2).first == within(0.0f, 0.5));
    CHECK(r.aim(2).second == within(0.0f, 0.5));
}

TEST_CASE("face eyes: the eyes turn at a speed, not at once, and the palettes carry the turn") {
    EyeRig r;
    Face& f = r.face();
    Entity t = r.add_target({5.0f, 1.65f, 5.0f});
    r.step(2);
    f.lookAt = t;
    r.step(1);
    const float first = r.aim(2).first;
    CHECK(first > 1.0f);
    CHECK(first < 20.0f);  // 720 degrees per second is 12 degrees a step
    r.step(30);
    // the palette of the eye joint holds the same turn
    const Vec3 d = normalize(r.an().skinPalettes[0][2].transform_dir({0, 0, 1}));
    CHECK(degrees(std::atan2(d.x, d.z)) == within(40.0f, 1.0));
}

TEST_CASE("face eyes: a skeleton without eye bones is driven through its morph targets or nothing") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    EyeRig r(false);
    Face& f = r.face();
    MorphWeights& m = r.add_morph(kFaceNames);
    f.lookAt = r.add_target({10.0f, 1.0f, 1.0f});
    r.step(120);
    CHECK(w(m, "lookLeft") == doctest::Approx(1.0f).epsilon(0.001));
    // the pose is untouched: the animated pose is all there is
    CHECK(r.an().rt.solvedPose.rotation[1].w == 1.0f);
}

TEST_CASE("face eyes: a pose another system rewrote loses the eyes and gets them back") {
    EyeRig r;
    Face& f = r.face();
    f.lookAt = r.add_target({5.0f, 1.65f, 5.0f});
    r.step(60);
    CHECK(r.aim(2).first == within(40.0f, 1.0));
    // the animator (or IK3D) rewrote the palettes from its own pose
    r.an().rt.solvedPose = r.an().rt.pose;
    animator_apply_pose(r.an(), r.an().rt.solvedPose);
    CHECK(r.aim(2).first == within(0.0f, 0.1));
    r.step(1);
    CHECK(r.aim(2).first == within(40.0f, 1.0));
}

TEST_CASE("face eyes: the eyes are found by role and side, the names are the fallback") {
    EyeRig r;
    // a rig.bake skeleton: bones named as the rig wants them, with role and side from the node extras
    auto sk = std::make_shared<SkeletonAsset>(*eye_skeleton(true));
    sk->nodes[2].name = "Eyeball.A";
    sk->nodes[2].role = "eye";
    sk->nodes[2].side = "l";
    sk->nodes[3].name = "Eyeball.B";
    sk->nodes[3].role = "eye";
    sk->nodes[3].side = "r";
    r.sk = sk;
    r.an().rt.skeleton = sk;
    r.an().rt.pose = rest_pose(*sk);
    r.an().rt.solvedPose = r.an().rt.pose;
    animator_apply_pose(r.an(), r.an().rt.pose);
    r.face().lookAt = r.add_target({5.0f, 1.65f, 5.0f});
    r.step(60);
    CHECK(r.face().rt.eyeNode[0] == 2);
    CHECK(r.face().rt.eyeNode[1] == 3);
    CHECK(r.aim(2).first == within(40.0f, 1.0));
    CHECK(r.aim(3).first == within(40.0f, 1.0));
}

TEST_CASE("face eyes: a skeleton that is replaced, or has fewer nodes than the cached eye bones, is never indexed past "
          "its end") {
    EyeRig r;
    r.face().lookAt = r.add_target({5.0f, 1.65f, 5.0f});
    r.step(10);
    REQUIRE(r.face().rt.eyeNode[0] == 2);
    // another skeleton, smaller, with the same animator: the eye bones are looked for again
    auto small = eye_skeleton(false);
    r.an().rt.skeleton = small;
    r.an().rt.pose = rest_pose(*small);
    r.an().rt.solvedPose = r.an().rt.pose;
    animator_apply_pose(r.an(), r.an().rt.pose);
    r.step(3);
    CHECK(r.face().rt.eyeNode[0] == -1);
    CHECK(r.face().rt.eyeNode[1] == -1);
    // and a stale cache that names nodes the skeleton does not have is skipped
    r.face().rt.eyeNode = {7, 9};
    r.step(3);
    CHECK(r.an().rt.solvedPose.rotation.size() == small->nodes.size());
}

TEST_CASE("face: a morph target named like a mood is that mood's face") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    Rig r;
    Face& f = r.add_face();
    MorphWeights& m = r.add_morph({"smile", "happy", "wink"});
    f.moodBlend = 0.5f;
    f.mood = "happy";
    r.step();
    CHECK(w(m, "happy") == doctest::Approx(1.0f));
    CHECK(w(m, "smile") == 0.0f);  // the target stands for the whole mood: no channels on top
    CHECK(w(m, "wink") == 0.0f);
    f.moodWeight = 0.5f;
    r.step(45);  // a new weight blends like a new mood
    CHECK(w(m, "happy") == doctest::Approx(0.5f));
    // a mood of the engine with no target of its own takes the channels again, and the target leaves over moodBlend
    f.moodWeight = 1.0f;
    f.mood = "neutral";
    r.step(15);
    CHECK(w(m, "happy") > 0.0f);
    CHECK(w(m, "happy") < 1.0f);
    r.step(30);
    CHECK(w(m, "happy") == 0.0f);
    // a target that is no mood of the engine can still be asked for by name
    f.mood = "wink";
    r.step(45);
    CHECK(w(m, "wink") == doctest::Approx(1.0f));
    release_face(r.world, r.e);
    CHECK(w(m, "wink") == 0.0f);
}

TEST_CASE("face: a mood the moods document defines wins over a morph target of that name") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    auto doc = std::make_shared<MoodsDoc>();
    Mood own;
    own.name = "Happy";  // the lookup is not case-sensitive
    own.channels[std::size_t(FaceChannel::lookX)] = 1.0f;
    doc->moods = {own};
    Rig r;
    r.docs["m.moods.json"] = doc;
    Face& f = r.add_face();
    MorphWeights& m = r.add_morph({"lookRight", "happy", "relaxed"});
    f.moods = "m.moods.json";
    f.moodBlend = 0.0f;
    f.mood = "happy";
    r.step();
    CHECK(w(m, "lookRight") == doctest::Approx(1.0f));
    CHECK(w(m, "happy") == 0.0f);
    f.mood = "relaxed";  // not in the document: the target shows it
    r.step();
    CHECK(w(m, "relaxed") == doctest::Approx(1.0f));
    CHECK(w(m, "lookRight") == 0.0f);
}
