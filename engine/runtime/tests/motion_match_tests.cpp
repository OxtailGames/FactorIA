// The motion matcher through the running engine (docs/animation/ANIMATION_3D_MOTION.md, "Motion matching"): a database made from generated idle,
// walk, run and turn clips drives a humanoid; a wanted turn to the left turns the entity to the left, a jump between clips never throws
// the pose, and two runs give the same rows and the same pose.
#include <algorithm>
#include <array>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <filesystem>
#include <limits>
#include <memory>
#include <string>
#include <vector>

#include "doctest.h"
#include "fa/core/features.h"
#include "fa/core/fs.h"
#include "fa/core/json.h"
#include "fa/runtime/engine.h"
#include "fa/scene/anim3d.h"
#include "fa/scene/anim3d_gen.h"
#include "fa/scene/anim3d_motion_db.h"
#include "fa/scene/components.h"
#include "fa/scene/model_doc.h"
#include "fa/scene/motion_match.h"
#include "fa/scene/rig3d.h"
#include "fa/scene/rig_doc.h"
#include "fa/scene/rig_fit.h"
#include "fa/scene/rig_glb.h"
#include "fa/scene/serialize.h"

using namespace fa;
namespace stdfs = std::filesystem;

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
    static std::shared_ptr<Baked> out = [] {
        auto doc = parse_model_doc(J(kPerson), "t.model.json");
        REQUIRE(doc.ok());
        auto b = evaluate_model(*doc);
        REQUIRE(b.ok());
        auto rd = parse_rig_doc(J(R"({"format":"factoria.rig/1","model":"p.model.json","template":"humanoid"})"),
                                "t.rig.json");
        REQUIRE(rd.ok());
        auto fit = fit_rig(*rd, b->data);
        REQUIRE(fit.ok());
        auto bytes = rig_to_glb(b->data, *fit, "x.rig.glb");
        REQUIRE(bytes.ok());
        auto r = std::make_shared<Baked>();
        r->glb = *bytes;
        auto sk = parse_skeleton(r->glb, "x.rig.glb");
        REQUIRE(sk.ok());
        r->sk = std::make_unique<SkeletonAsset>(std::move(*sk));
        r->rig = make_rig3d(*r->sk);
        return r;
    }();
    return out;
}

struct GenClip {
    std::string name;
    std::shared_ptr<const Anim3DClip> clip;
};

GenClip generate(const std::string& name, const char* kind, const char* params = "{}") {
    auto r = generate_anim3d(person()->rig, kind, J(params));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    return {name, std::make_shared<const Anim3DClip>(std::move(*r))};
}

struct Project {
    stdfs::path dir;
    // `custom` replaces the generated idle, walk, run and turn clips (the database is made from them, in this order).
    explicit Project(const std::string& scene, std::vector<GenClip> custom = {}) {
        dir = fs::make_temp_dir("fa_motion_match").value();
        stdfs::create_directories(dir / "assets");
        REQUIRE(fs::write_text(
                    (dir / "factoria.json").generic_string(),
                    R"({"format":"factoria.project/1","name":"G","id":"com.example.g","mainScene":"main.scene.json",
                               "display":{"width":64,"height":64},"physics":{"fixedHz":60}})")
                    .ok());
        REQUIRE(fs::write_text((dir / "main.scene.json").generic_string(), scene).ok());
        REQUIRE(fs::write_bytes((dir / "assets/rig.glb").generic_string(), person()->glb.data(), person()->glb.size())
                    .ok());
        std::vector<GenClip> clips = std::move(custom);
        if (clips.empty())
            clips = {generate("idle", "idle"), generate("walk", "walk"), generate("run", "run"),
                     generate("turn", "turn", R"({"angle":90,"duration":1})")};
        std::vector<MotionDbSource> sources;
        for (const GenClip& c : clips) {
            const std::string path = "assets/" + c.name + ".anim.json";
            REQUIRE(fs::write_text((dir / path).generic_string(), anim3d_to_json(*c.clip).dump(1)).ok());
            sources.push_back({path, c.clip});
        }
        auto db = build_motion_db(*person()->sk, sources, {});
        REQUIRE_MESSAGE(db.ok(), (db.ok() ? std::string() : db.error().to_string()));
        REQUIRE(
            fs::write_text((dir / "assets/hero.motiondb.json").generic_string(), motion_db_to_json(*db).dump(1)).ok());
    }
    ~Project() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    EngineConfig config() const {
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        c.memoryStorage = true;
        return c;
    }
};

std::string scene(const char* matcher = R"("followController":false)",
                  const char* database = "assets/hero.motiondb.json") {
    return std::string(R"({"format":"factoria.scene/1","settings":{"gravity3D":[0,0,0]},"entities":[
      {"id":"cam","components":{"Camera":{}}},
      {"id":"hero","components":{"Transform":{},"Animator":{"model":"assets/rig.glb","rootMotion":"planar"},
        "MotionMatcher":{"database":")") +
           database + "\"," + matcher + "}}}]}";
}

// Yaw of the entity in degrees, in (-180, 180].
float yaw_degrees(Engine& e, Entity h) {
    float y = e.world().get<Transform>(h)->rotation.y;
    while (y > 180.0f) y -= 360.0f;
    while (y <= -180.0f) y += 360.0f;
    return y;
}

struct Trace {
    std::vector<int> entries;
    std::uint64_t hash = 14695981039346656037ull;
    float maxStep = 0.0f;  // the largest rotation of any bone between two steps, radians
    float yaw = 0.0f, z = 0.0f, x = 0.0f;
    std::uint32_t jumps = 0;
    void mix(float v) {
        hash = (hash ^ std::uint64_t(std::int64_t(std::lround(double(v) * 1000.0)))) * 1099511628211ull;
    }
};

// Runs `steps` steps, calling `drive(step, matcher)` before each.
template <class Drive>
Trace run(const std::string& sceneJson, int steps, Drive drive) {
    Project p(sceneJson);
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    const Entity h = e.world().find("hero");
    REQUIRE(!h.is_null());
    Trace t;
    std::vector<Quat> before;
    for (int i = 0; i < steps; ++i) {
        drive(i, *e.world().get<MotionMatcher>(h));
        e.step(1);
        const Animator* a = e.world().get<Animator>(h);
        const MotionMatcher* m = e.world().get<MotionMatcher>(h);
        REQUIRE(a != nullptr);
        REQUIRE(m != nullptr);
        t.entries.push_back(m->rt.entry);
        const auto& rot = a->rt.pose.rotation;
        if (!before.empty() && before.size() == rot.size())
            for (std::size_t k = 0; k < rot.size(); ++k) {
                const float d = std::min(1.0f, std::abs(before[k].x * rot[k].x + before[k].y * rot[k].y +
                                                        before[k].z * rot[k].z + before[k].w * rot[k].w));
                t.maxStep = std::max(t.maxStep, 2.0f * std::acos(d));
            }
        before = rot;
        for (const Quat& q : rot) {
            t.mix(q.x);
            t.mix(q.y);
            t.mix(q.z);
            t.mix(q.w);
        }
        t.mix(float(m->rt.entry));
        t.jumps = m->rt.jumps;
    }
    const Animator* a = e.world().get<Animator>(h);
    REQUIRE_MESSAGE(!a->rt.pose.rotation.empty(), "the model did not load: " << a->rt.skeletonPath);
    t.yaw = yaw_degrees(e, h);
    const Vec3 pos = e.world().world_position(h);
    t.x = pos.x;
    t.z = pos.z;
    e.shutdown();
    return t;
}

}  // namespace

TEST_CASE("motion matcher: a wanted velocity walks the entity that way, and a stick held plays the same gait") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree loads no glTF skeleton
    const Trace t = run(scene(), 180, [](int, MotionMatcher& m) {
        m.desiredVelocity = {0.0f, 0.0f, 1.4f};
        m.desiredFacing = 0.0f;
    });
    MESSAGE("walk: z " << t.z << " x " << t.x << " yaw " << t.yaw << " jumps " << t.jumps);
    CHECK(t.z > 2.0f);  // 3 s, the first fraction of a second to start
    CHECK(t.z < 5.0f);
    CHECK(std::abs(t.x) < 0.5f);
    CHECK(std::abs(t.yaw) < 20.0f);
    CHECK(t.entries.back() >= 0);
}

TEST_CASE("motion matcher: a stick turned to the left turns the entity to the left, to the right to the right") {
    if (!player_features().has(Feature::Mesh3D)) return;
    const Trace left = run(scene(), 180, [](int, MotionMatcher& m) {
        m.desiredVelocity = {0.0f, 0.0f, 0.0f};
        m.desiredFacing = 1.5f;  // radians, towards +X: the character's left
    });
    MESSAGE("turn: left " << left.yaw << " jumps " << left.jumps);
    CHECK(left.yaw > 30.0f);
    CHECK(left.jumps >= 1);
    const Trace right = run(scene(), 180, [](int, MotionMatcher& m) {
        m.desiredVelocity = {0.0f, 0.0f, 0.0f};
        m.desiredFacing = -1.5f;
    });
    CHECK(right.yaw < -30.0f);
    const Trace noMirror = run(scene(R"("followController":false,"mirror":false)"), 180, [](int, MotionMatcher& m) {
        m.desiredVelocity = {0.0f, 0.0f, 0.0f};
        m.desiredFacing = -1.5f;
    });
    MESSAGE("turn: right " << right.yaw << ", no mirror " << noMirror.yaw);
    CHECK(noMirror.yaw > -30.0f);  // the database made of left turns only has no right turn to play
}

TEST_CASE("motion matcher: changing from idle to a run blends, so no bone jumps between two steps") {
    if (!player_features().has(Feature::Mesh3D)) return;
    auto drive = [](int step, MotionMatcher& m) {
        m.desiredVelocity = step < 60 ? Vec3{0.0f, 0.0f, 0.0f} : Vec3{0.0f, 0.0f, 4.0f};
        m.desiredFacing = 0.0f;
    };
    const Trace blended = run(scene(R"("followController":false,"blendTime":0.3)"), 240, drive);
    MESSAGE("blend: max step " << blended.maxStep << " rad, jumps " << blended.jumps);
    CHECK(blended.jumps >= 1);
    CHECK(blended.maxStep < 0.6f);
    // The blend is what keeps the step small: without it a jump is a visible one.
    const Trace hard = run(scene(R"("followController":false,"blendTime":0)"), 240, drive);
    MESSAGE("no blend: max step " << hard.maxStep << " rad");
    CHECK(hard.jumps >= 1);
    CHECK(hard.maxStep > 2.0f * blended.maxStep);
}

TEST_CASE("motion matcher: two runs give the same rows and the same pose") {
    if (!player_features().has(Feature::Mesh3D)) return;
    auto drive = [](int step, MotionMatcher& m) {
        m.desiredVelocity = step < 40 ? Vec3{0.0f, 0.0f, 1.4f} : Vec3{2.0f, 0.0f, 2.0f};
        m.desiredFacing = step < 40 ? 0.0f : 0.8f;
    };
    const Trace a = run(scene(), 200, drive);
    const Trace b = run(scene(), 200, drive);
    CHECK(a.entries == b.entries);
    CHECK(a.hash == b.hash);
    CHECK(a.z == b.z);
    CHECK(a.yaw == b.yaw);
}

TEST_CASE("motion matcher: a database that does not exist is said once and the scene runs on") {
    if (!player_features().has(Feature::Mesh3D)) return;
    const Trace t =
        run(scene(R"("followController":false)", "assets/missing.motiondb.json"), 30, [](int, MotionMatcher&) {});
    CHECK(t.entries.back() == -1);
    CHECK(t.jumps == 0);
}

namespace {

// The world position of a bone of the hero as the pose of its Animator has it this step.
Vec3 bone_world(Engine& e, Entity h, int node) {
    const Animator* a = e.world().get<Animator>(h);
    const PoseFrame frame = pose_frame(*person()->sk, a->rt.pose);
    return e.world().world_matrix(h).transform_point(frame.pos[std::size_t(node)]);
}

// The most a foot slides over a stretch of steps where it is on the ground (below `ground` metres): the distance from where the
// stretch began, over every stretch of at least `minSteps` steps, in metres along the ground.
struct Slide {
    float worst = 0.0f;
    int stretches = 0;
    float low = 0.0f, high = 0.0f;  // the lowest and highest a foot reached
    std::uint32_t jumps = 0;
};

Slide foot_slide(bool footLock, float drift) {
    const std::string matcher = std::string(R"("followController":false,"footLock":)") + (footLock ? "true" : "false");
    Project p(scene(matcher.c_str()));
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    const Entity h = e.world().find("hero");
    REQUIRE(!h.is_null());
    const int feet[2] = {person()->rig.find_role("foot", 0, "l"), person()->rig.find_role("foot", 0, "r")};
    REQUIRE(feet[0] >= 0);
    REQUIRE(feet[1] >= 0);
    std::vector<Vec3> at[2];
    for (int i = 0; i < 360; ++i) {
        MotionMatcher* m = e.world().get<MotionMatcher>(h);
        m->desiredVelocity = {0.0f, 0.0f, 1.4f};
        m->desiredFacing = 0.0f;
        if (drift !=
            0.0f) {  // a controller that does not keep up with the clip: it moves the entity back a little every step
            Transform* t = e.world().get<Transform>(h);
            t->position.z += drift;
        }
        e.step(1);
        if (i < 90) continue;  // the walk is settled
        for (int f = 0; f < 2; ++f) at[f].push_back(bone_world(e, h, feet[f]));
    }
    Slide out;
    out.jumps = e.world().get<MotionMatcher>(h)->rt.jumps;
    e.shutdown();
    for (int f = 0; f < 2; ++f) {
        float low = 1.0e9f, high = -1.0e9f;
        for (const Vec3& v : at[f]) {
            low = std::min(low, v.y);
            high = std::max(high, v.y);
        }
        out.low = low;
        out.high = high;
        const float ground = low + 0.2f * (high - low);  // the lowest fifth of the foot's travel is on the ground
        std::size_t start = 0;
        bool down = false;
        for (std::size_t i = 0; i <= at[f].size(); ++i) {
            const bool on = i < at[f].size() && at[f][i].y < ground;
            if (on && !down) {
                down = true;
                start = i;
            } else if (!on && down) {
                down = false;
                if (i - start >= 3) {
                    ++out.stretches;
                    for (std::size_t k = start; k < i; ++k) {
                        const float dx = at[f][k].x - at[f][start].x, dz = at[f][k].z - at[f][start].z;
                        out.worst = std::max(out.worst, std::sqrt(dx * dx + dz * dz));
                    }
                }
            }
        }
    }
    return out;
}

}  // namespace

TEST_CASE("motion matcher: footLock pins a planted foot, so it slides less than without the lock") {
    if (!player_features().has(Feature::Mesh3D)) return;
    const Slide off = foot_slide(false, -0.004f);
    const Slide on = foot_slide(true, -0.004f);
    MESSAGE("slide without the lock " << off.worst << " m (" << off.stretches << " stances), with " << on.worst
                                      << " m (" << on.stretches << " stances), foot height " << on.low << " to "
                                      << on.high);
    CHECK(off.stretches >= 2);
    CHECK(on.stretches >= 2);
    CHECK(off.worst > 0.10f);
    CHECK(on.worst < 0.06f);
    CHECK(on.worst < off.worst * 0.6f);
}

namespace {

// A copy of `base` that does not loop, whose root bone (the rig's `root` role) faces -Z (turned 180 degrees about +Y) and travels
// along -Z, the way it faces, at `speed` metres per second: a clip that starts facing away from the entity's +Z.
GenClip facing_away(const GenClip& base, const char* name, float speed, bool loop = false) {
    Anim3DClip clip = *base.clip;
    clip.loop = loop;
    clip.groundSpeed = 0.0f;
    clip.contacts.clear();
    const std::string root = person()->sk->nodes[std::size_t(person()->rig.find_role("root", 0, ""))].name;
    std::erase_if(clip.tracks, [&](const Anim3DTrack& t) {
        return t.bone == root && (t.channel == Anim3DChannel::Rotation || t.channel == Anim3DChannel::Translation);
    });
    clip.quat = false;
    Anim3DTrack turn;
    turn.bone = root;
    turn.channel = Anim3DChannel::Rotation;
    Anim3DTrack travel;
    travel.bone = root;
    travel.channel = Anim3DChannel::Translation;
    for (int i = 0; i < 2; ++i) {
        ClipKey key;
        key.t = i == 0 ? 0.0f : clip.duration;
        key.value = {0.0f, 180.0f, 0.0f, 0.0f};
        turn.keys.push_back(key);
        key.value = {0.0f, 0.0f, 0.0f - speed * key.t, 0.0f};
        travel.keys.push_back(key);
    }
    clip.tracks.push_back(turn);
    clip.tracks.push_back(travel);
    return {name, std::make_shared<const Anim3DClip>(std::move(clip))};
}

}  // namespace

TEST_CASE("motion matcher: a clip that does not loop and starts facing away still moves the entity the way it faces") {
    if (!player_features().has(Feature::Mesh3D)) return;
    GenClip walk = facing_away(generate("walk", "walk"), "away", 1.5f);
    Project p(scene(), {walk});
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    const Entity h = e.world().find("hero");
    REQUIRE(!h.is_null());
    for (int i = 0; i < 30; ++i) e.step(1);
    const Vec3 at = e.world().world_position(h);
    MESSAGE("moved to " << at.x << " " << at.z << ", yaw " << yaw_degrees(e, h));
    // The root faces -Z and travels -Z at 1.5 m/s: half a second later the entity is about 0.75 m on the -Z side, and has not turned.
    CHECK(at.z < -0.5f);
    CHECK(at.z > -1.0f);
    CHECK(std::abs(at.x) < 0.05f);
    CHECK(std::abs(yaw_degrees(e, h)) < 1.0f);
    e.shutdown();
}

namespace {

// The clip file name of the row the matcher of `h` plays now ("" when none).
std::string playing_clip(Engine& e, Entity h) {
    const MotionMatcher* m = e.world().get<MotionMatcher>(h);
    if (!m || m->rt.entry < 0) return {};
    auto db = load_motion_db((e.config().projectDir + "/" + m->database));
    if (!db.ok()) return {};
    return (*db)->clips[(*db)->entries[std::size_t(m->rt.entry)].clip].path;
}

}  // namespace

TEST_CASE("motion matcher: a character that stands and is then moved at walking speed leaves idle") {
    if (!player_features().has(Feature::Mesh3D)) return;
    Project p(scene(R"("followController":true)"));
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    const Entity h = e.world().find("hero");
    REQUIRE(!h.is_null());
    for (int i = 0; i < 30; ++i) e.step(1);  // standing: idle, and no position seen before the first step
    CHECK(playing_clip(e, h).find("idle") != std::string::npos);
    float z = 0.0f;
    int walkAt = -1;
    for (int i = 0; i < 90 && walkAt < 0; ++i) {  // moved by hand, as a script or a mover would: 1.4 m/s
        z += 1.4f / 60.0f;
        e.world().get<Transform>(h)->position.z = z;
        e.step(1);
        if (playing_clip(e, h).find("walk") != std::string::npos) walkAt = i;
    }
    MESSAGE("walk after " << walkAt + 1 << " steps");
    CHECK(walkAt >= 0);
    CHECK(walkAt < 40);
    e.shutdown();
}

TEST_CASE("motion matcher: a CharacterController3D that stands and then walks leaves idle") {
    if (!player_features().has(Feature::Mesh3D)) return;
    if (!player_features().has(Feature::Physics3D)) return;
    Project p(R"({"format":"factoria.scene/1","settings":{"gravity3D":[0,0,0]},"entities":[
      {"id":"cam","components":{"Camera":{}}},
      {"id":"hero","components":{"Transform":{},"CharacterController3D":{"applyWeight":false},
        "Animator":{"model":"assets/rig.glb","rootMotion":"planar"},
        "MotionMatcher":{"database":"assets/hero.motiondb.json","followController":true}}}]})");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    const Entity h = e.world().find("hero");
    REQUIRE(!h.is_null());
    for (int i = 0; i < 30; ++i) e.step(1);
    CHECK(playing_clip(e, h).find("idle") != std::string::npos);
    e.world().get<CharacterController3D>(h)->velocity = {0.0f, 0.0f, 1.4f};
    int walkAt = -1;
    for (int i = 0; i < 90 && walkAt < 0; ++i) {
        e.step(1);
        if (playing_clip(e, h).find("walk") != std::string::npos) walkAt = i;
    }
    MESSAGE("walk after " << walkAt + 1 << " steps");
    CHECK(walkAt >= 0);
    CHECK(walkAt < 40);
    e.shutdown();
}

TEST_CASE("motion matcher: a database written again is read again and the matcher keeps going at the speed it had") {
    if (!player_features().has(Feature::Mesh3D)) return;
    Project p(scene(R"("followController":true)"));
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    const Entity h = e.world().find("hero");
    REQUIRE(!h.is_null());
    const std::string dbPath = (p.dir / "assets/hero.motiondb.json").generic_string();
    // The entity is moved by hand (a controller would); the matcher follows what it sees.
    float z = 0.0f;
    auto step = [&] {
        z += 1.4f / 60.0f;
        e.world().get<Transform>(h)->position.z = z;
        e.step(1);
    };
    for (int i = 0; i < 90; ++i) step();
    MotionMatcher* m = e.world().get<MotionMatcher>(h);
    const std::uint64_t before = m->rt.databaseGen;
    REQUIRE(before != 0);
    auto clip_of = [&](const MotionMatcher& mm) {
        auto db = load_motion_db(dbPath);
        REQUIRE(db.ok());
        REQUIRE(mm.rt.entry >= 0);
        return (*db)->clips[(*db)->entries[std::size_t(mm.rt.entry)].clip].path;
    };
    CHECK(clip_of(*m).find("walk") != std::string::npos);
    // Written again with other white space (so another size): a new generation.
    auto db = load_motion_db(dbPath);
    REQUIRE(db.ok());
    REQUIRE(fs::write_text(dbPath, motion_db_to_json(**db).dump(3)).ok());
    std::uint64_t after = before;
    for (int i = 0; i < 150 && after == before; ++i) {  // the file is looked at once a second
        step();
        m = e.world().get<MotionMatcher>(h);
        after = m->rt.databaseGen;
    }
    REQUIRE(after != before);
    // The step that read it again used the real step length: the speed seen is the one the entity has, so a walk plays on.
    CHECK(clip_of(*m).find("walk") != std::string::npos);
    CHECK(m->rt.entry >= 0);
    for (int i = 0; i < 30; ++i) step();
    CHECK(clip_of(*e.world().get<MotionMatcher>(h)).find("walk") != std::string::npos);
    e.shutdown();
}

TEST_CASE(
    "motion matcher: anim3d.motion_debug tells the wanted and the matched path, the clip, the cost and the jumps") {
    if (!player_features().has(Feature::Mesh3D)) return;
    Project p(scene());
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    const Entity h = e.world().find("hero");
    REQUIRE(!h.is_null());
    // Before the first step nothing plays yet.
    auto early = e.commands().call("anim3d.motion_debug", Json{{"entity", "hero"}});
    REQUIRE(early.ok);
    CHECK(early.result["ready"] == false);
    CHECK(early.result.contains("hint"));
    for (int i = 0; i < 90; ++i) {
        MotionMatcher* m = e.world().get<MotionMatcher>(h);
        m->desiredVelocity = {0.0f, 0.0f, 1.4f};
        m->desiredFacing = 0.0f;
        e.step(1);
    }
    auto r = e.commands().call("anim3d.motion_debug", Json{{"entity", "hero"}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    const Json& d = r.result;
    CHECK(d["entity"] == "hero");
    CHECK(d["ready"] == true);
    CHECK(d["footLock"] == true);
    CHECK(d["steps"].get<int>() == 90);
    CHECK(d["playing"]["clip"].get<std::string>().find("walk") != std::string::npos);
    CHECK(d["playing"]["time"].get<float>() >= 0.0f);
    CHECK(d["desired"]["velocity"][2].get<float>() == doctest::Approx(1.4f));
    REQUIRE(d["desired"]["trajectory"].size() == 3);
    // 0.6 s at 1.4 m/s straight ahead of an entity that started at the origin and looks along +Z.
    CHECK(d["desired"]["trajectory"][2]["local"][1].get<float>() == doctest::Approx(0.84f));
    REQUIRE(d["matched"]["trajectory"].size() == 3);
    CHECK(d["matched"]["trajectory"][2]["local"][1].get<float>() > 0.5f);
    CHECK(d["cost"]["total"].get<float>() >= 0.0f);
    CHECK(d["searches"].get<int>() > 5);
    CHECK(d["recentJumps"].size() >= 1);
    CHECK(d["recentJumps"].size() <= 8);
    CHECK(d["recentJumps"][0]["toClip"].is_string());
    REQUIRE(d["feet"].size() == 2);
    CHECK(d["feet"][0]["foot"] == "l");
    CHECK(d["feet"][1]["foot"] == "r");
    // Two calls with nothing between them say the same.
    auto again = e.commands().call("anim3d.motion_debug", Json{{"entity", "hero"}});
    REQUIRE(again.ok);
    CHECK(again.result == r.result);
    // A wrong name teaches; an entity with no matcher says so.
    auto typo = e.commands().call("anim3d.motion_debug", Json{{"entity", "heroo"}});
    CHECK_FALSE(typo.ok);
    const std::string typoMessage = typo.error["message"].get<std::string>();
    CHECK(typoMessage.find("'heroo'") != std::string::npos);
    CHECK(typoMessage.find("Did you mean 'hero'") != std::string::npos);
    auto none = e.commands().call("anim3d.motion_debug", Json{{"entity", "cam"}});
    CHECK_FALSE(none.ok);
    CHECK(none.error["message"].get<std::string>().find("MotionMatcher") != std::string::npos);
    e.shutdown();
}

namespace {

// A copy of `base` whose root faces -Z (180 degrees about +Y) and turns `turn` degrees about +Y over the clip's length, in place, and
// loops.
GenClip facing_away_turning(const GenClip& base, const char* name, float turn, float startYaw = 180.0f,
                            float travel = 0.0f) {
    Anim3DClip clip = *base.clip;
    clip.loop = true;
    clip.groundSpeed = 0.0f;
    clip.contacts.clear();
    const std::string root = person()->sk->nodes[std::size_t(person()->rig.find_role("root", 0, ""))].name;
    std::erase_if(clip.tracks, [&](const Anim3DTrack& t) {
        return t.bone == root && (t.channel == Anim3DChannel::Rotation || t.channel == Anim3DChannel::Translation);
    });
    clip.quat = false;
    if (travel != 0.0f) {  // the root also walks `travel` metres along the clip's own +Z over the cycle
        Anim3DTrack walk;
        walk.bone = root;
        walk.channel = Anim3DChannel::Translation;
        for (int i = 0; i < 2; ++i) {
            ClipKey key;
            key.t = i == 0 ? 0.0f : clip.duration;
            key.value = {0.0f, 0.0f, i == 0 ? 0.0f : travel, 0.0f};
            walk.keys.push_back(key);
        }
        clip.tracks.push_back(walk);
    }
    Anim3DTrack spin;
    spin.bone = root;
    spin.channel = Anim3DChannel::Rotation;
    for (int i = 0; i < 2; ++i) {
        ClipKey key;
        key.t = i == 0 ? 0.0f : clip.duration;
        key.value = {0.0f, startYaw + (i == 0 ? 0.0f : turn), 0.0f, 0.0f};
        spin.keys.push_back(key);
    }
    clip.tracks.push_back(spin);
    return {name, std::make_shared<const Anim3DClip>(std::move(clip))};
}

}  // namespace

TEST_CASE("motion matcher: a looping clip that starts facing away moves the entity the way it faces, across the wrap") {
    if (!player_features().has(Feature::Mesh3D)) return;
    GenClip walk = facing_away(generate("walk", "walk"), "away", 1.5f, true);
    Project p(scene(R"("followController":false,"mirror":false)"), {walk});
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    const Entity h = e.world().find("hero");
    REQUIRE(!h.is_null());
    const float duration = walk.clip->duration;
    for (int i = 0; i < 30; ++i) e.step(1);
    const Vec3 half = e.world().world_position(h);
    MESSAGE("duration " << duration << ", after half a second " << half.x << " " << half.z);
    // The root faces -Z and travels -Z at 1.5 m/s: the entity goes along -Z, as the pose faces (it used to go backwards).
    CHECK(half.z < -0.5f);
    CHECK(half.z > -1.0f);
    CHECK(std::abs(half.x) < 0.05f);
    const int more = int(std::ceil(duration * 60.0f)) + 30;  // past the wrap
    for (int i = 0; i < more; ++i) e.step(1);
    const Vec3 later = e.world().world_position(h);
    CHECK(later.z < half.z - 1.0f);  // still going the same way after the clip's time wrapped
    CHECK(std::abs(later.x) < 0.1f);
    CHECK(std::abs(yaw_degrees(e, h)) < 1.0f);
    e.shutdown();
}

TEST_CASE(
    "motion matcher: a looping clip that turns while it faces away turns the entity the right way across a wrap") {
    if (!player_features().has(Feature::Mesh3D)) return;
    GenClip spin = facing_away_turning(generate("walk", "walk"), "spin", 90.0f);
    Project p(scene(R"("followController":false,"mirror":false)"), {spin});
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    const Entity h = e.world().find("hero");
    REQUIRE(!h.is_null());
    const float duration = spin.clip->duration;
    const int steps = int(std::ceil(duration * 60.0f * 1.5f));  // a cycle and a half
    float last = 0.0f, biggest = 0.0f;
    for (int i = 0; i < steps; ++i) {
        e.step(1);
        const float yaw = yaw_degrees(e, h);
        biggest = std::max(biggest, std::abs(yaw - last));
        last = yaw;
    }
    MESSAGE("duration " << duration << ", yaw " << last << ", biggest step " << biggest);
    CHECK(last == doctest::Approx(135.0f).epsilon(0.1));  // 90 degrees a cycle, +Y is the character's left
    CHECK(biggest < 3.0f);                                // no jump at the wrap
    const Vec3 at = e.world().world_position(h);
    CHECK(std::abs(at.x) < 0.05f);
    CHECK(std::abs(at.z) < 0.05f);
    e.shutdown();
}

TEST_CASE("motion matcher: rootMotion off leaves the entity to the controller while the matcher follows it") {
    if (!player_features().has(Feature::Mesh3D)) return;
    Project p(R"({"format":"factoria.scene/1","settings":{"gravity3D":[0,0,0]},"entities":[
      {"id":"cam","components":{"Camera":{}}},
      {"id":"hero","components":{"Transform":{},"Animator":{"model":"assets/rig.glb","rootMotion":"off"},
        "MotionMatcher":{"database":"assets/hero.motiondb.json","followController":true}}}]})");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    const Entity h = e.world().find("hero");
    REQUIRE(!h.is_null());
    float z = 0.0f;
    for (int i = 0; i < 90; ++i) {  // moved by hand at 1.4 m/s, as a mover would
        z += 1.4f / 60.0f;
        e.world().get<Transform>(h)->position.z = z;
        e.step(1);
    }
    const Animator* a = e.world().get<Animator>(h);
    const MotionMatcher* m = e.world().get<MotionMatcher>(h);
    CHECK(m->rt.steps > 60);
    CHECK(playing_clip(e, h).find("walk") != std::string::npos);  // it followed the movement it saw
    // Nothing of the clip's own travel or turn reached the entity: it is where the hand put it.
    CHECK(e.world().get<Transform>(h)->position.z == doctest::Approx(z));
    CHECK(e.world().get<Transform>(h)->position.x == 0.0f);
    CHECK(std::abs(yaw_degrees(e, h)) < 0.01f);
    CHECK(a->rootDelta.z == 0.0f);
    CHECK_FALSE(a->rt.rootPending);
    e.shutdown();
}

TEST_CASE(
    "motion matcher: a clip that does not loop reaches its end, and the entity goes on without a jump or a step back") {
    if (!player_features().has(Feature::Mesh3D)) return;
    GenClip walk = facing_away(generate("walk", "walk"), "away", 1.5f);
    Project p(scene(), {walk});
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    const Entity h = e.world().find("hero");
    REQUIRE(!h.is_null());
    const float duration = walk.clip->duration;
    const int steps = int(std::ceil(duration * 60.0f)) * 3;  // the clip's end is passed twice
    float last = 0.0f, biggest = 0.0f;
    for (int i = 0; i < steps; ++i) {
        e.step(1);
        const Vec3 at = e.world().world_position(h);
        biggest = std::max(biggest, last - at.z);
        CHECK(at.z <= last + 1e-4f);  // the clip walks along -Z only
        last = at.z;
        const MotionMatcher* m = e.world().get<MotionMatcher>(h);
        CHECK(m->rt.clipTime <= duration + 1e-3f);  // the time of a clip that does not loop stops at its end
        for (const Quat& q : e.world().get<Animator>(h)->rt.pose.rotation)
            REQUIRE(std::isfinite(q.x + q.y + q.z + q.w));
    }
    MESSAGE("duration " << duration << ", z " << last << ", biggest step " << biggest);
    CHECK(biggest < 1.5f / 60.0f * 1.5f);  // never faster than the clip walks
    CHECK(last < -1.5f * duration);        // it walked the clip at least once
    CHECK(std::abs(e.world().world_position(h).x) < 0.05f);
    CHECK(std::abs(yaw_degrees(e, h)) < 1.0f);
    e.shutdown();
}

TEST_CASE("motion matcher: a wanted path nothing in the database reaches, and a clip that ended, do not search at "
          "every step") {
    if (!player_features().has(Feature::Mesh3D)) return;
    {  // a database of an idle only, asked to run at 12 m/s: the row in play is far from it for good
        Project p(scene(), {generate("idle", "idle")});
        Engine e;
        std::string err;
        REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
        const Entity h = e.world().find("hero");
        REQUIRE(!h.is_null());
        for (int i = 0; i < 120; ++i) {  // two seconds
            MotionMatcher* m = e.world().get<MotionMatcher>(h);
            m->desiredVelocity = {0.0f, 0.0f, 12.0f};
            m->desiredFacing = 0.0f;
            e.step(1);
        }
        const MotionMatcher* m = e.world().get<MotionMatcher>(h);
        MESSAGE("far trajectory: " << m->rt.searches << " searches in 120 steps");
        CHECK(m->rt.searches >= 15);  // the regular ones, every 0.1 s, go on
        CHECK(m->rt.searches < 35);   // without the backoff the early one added about 60 more
        e.shutdown();
    }
    {  // a clip that does not loop, ended, with no row to go on to
        GenClip walk = facing_away(generate("walk", "walk"), "away", 1.5f);
        Project p(scene(), {walk});
        Engine e;
        std::string err;
        REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
        const Entity h = e.world().find("hero");
        REQUIRE(!h.is_null());
        const int toEnd = int(std::ceil(walk.clip->duration * 60.0f)) + 30;
        for (int i = 0; i < toEnd; ++i) e.step(1);
        const std::uint32_t before = e.world().get<MotionMatcher>(h)->rt.searches;
        for (int i = 0; i < 60; ++i) e.step(1);  // one second after the end
        const std::uint32_t during = e.world().get<MotionMatcher>(h)->rt.searches - before;
        MESSAGE("ended clip: " << during << " searches in 60 steps");
        CHECK(during >= 5);
        CHECK(during <= 16);  // it used to search at every step
        e.shutdown();
    }
}

TEST_CASE("motion matcher: matchers of the same database and model share one cache") {
    if (!player_features().has(Feature::Mesh3D)) return;
    const std::size_t alive = motion_matcher_shared_caches();
    Project p(R"({"format":"factoria.scene/1","settings":{"gravity3D":[0,0,0]},"entities":[
      {"id":"cam","components":{"Camera":{}}},
      {"id":"hero","components":{"Transform":{},"Animator":{"model":"assets/rig.glb","rootMotion":"planar"},
        "MotionMatcher":{"database":"assets/hero.motiondb.json","followController":false}}},
      {"id":"twin","components":{"Transform":{"position":[3,0,0]},"Animator":{"model":"assets/rig.glb","rootMotion":"planar"},
        "MotionMatcher":{"database":"assets/hero.motiondb.json","followController":false}}}]})");
    {
        Engine e;
        std::string err;
        REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
        const Entity h = e.world().find("hero"), t = e.world().find("twin");
        REQUIRE(!h.is_null());
        REQUIRE(!t.is_null());
        e.step(5);
        const MotionMatcher* a = e.world().get<MotionMatcher>(h);
        const MotionMatcher* b = e.world().get<MotionMatcher>(t);
        REQUIRE(a->rt.cache);
        CHECK(a->rt.cache == b->rt.cache);  // the same object, not two copies
        CHECK(motion_matcher_shared_caches() == alive + 1);
        // What is theirs alone stays theirs: one is asked to walk, the other not.
        e.world().get<MotionMatcher>(h)->desiredVelocity = {0.0f, 0.0f, 1.4f};
        for (int i = 0; i < 90; ++i) e.step(1);
        CHECK(e.world().world_position(h).z > 1.0f);
        CHECK(std::abs(e.world().world_position(t).z) < 0.5f);
        e.shutdown();
    }
    CHECK(motion_matcher_shared_caches() == alive);  // nothing holds it any more
}

TEST_CASE(
    "motion matcher: load_motion_db reads a file once, reads it again when it changes, and sees a same-sized rewrite") {
    if (!player_features().has(Feature::Mesh3D)) return;
    Project p(scene());
    const std::string path = (p.dir / "assets/hero.motiondb.json").generic_string();
    const std::string text = fs::read_text(path).value();
    clear_motion_db_cache();
    std::error_code ec;
    stdfs::last_write_time(path, stdfs::file_time_type::clock::now() - std::chrono::hours(2), ec);
    REQUIRE_FALSE(ec);
    const MotionDbCacheStats start = motion_db_cache_stats();
    std::uint64_t g1 = 0, g2 = 0;
    auto a = load_motion_db(path, &g1);
    auto b = load_motion_db(path, &g2);
    REQUIRE(a.ok());
    REQUIRE(b.ok());
    CHECK(a.value() == b.value());  // the same object
    CHECK(g1 == g2);
    MotionDbCacheStats now = motion_db_cache_stats();
    CHECK(now.reads - start.reads == 1);
    CHECK(now.checks - start.checks == 2);
    // With the engine's time the file is looked at once a second at most (a time that went back looks again).
    (void)load_motion_db(path, &g2, 10.0);
    (void)load_motion_db(path, &g2, 10.4);
    (void)load_motion_db(path, &g2, 10.9);
    CHECK(motion_db_cache_stats().checks - now.checks == 1);
    (void)load_motion_db(path, &g2, 11.1);
    CHECK(motion_db_cache_stats().checks - now.checks == 2);
    (void)load_motion_db(path, &g2, 2.0);
    CHECK(motion_db_cache_stats().checks - now.checks == 3);
    CHECK(g2 == g1);
    // Changed: read again, a new generation.
    REQUIRE(fs::write_text(path, motion_db_to_json(*a.value()).dump(3)).ok());
    auto c = load_motion_db(path, &g2);
    REQUIRE(c.ok());
    CHECK(g2 != g1);
    CHECK(c.value() != a.value());
    // Written again with the same content: the same object and generation.
    const std::uint64_t g3 = g2;
    auto same = fs::read_text(path).value();
    REQUIRE(fs::write_text(path, same).ok());
    auto d = load_motion_db(path, &g2);
    CHECK(g2 == g3);
    CHECK(d.value() == c.value());
    // A rewrite of the same size inside the file system's time step: the time is put back to the one of the first write, so size and
    // time cannot tell, and only the content can.
    REQUIRE(fs::write_text(path, same + " ").ok());
    std::uint64_t first = 0, second = 0;
    REQUIRE(load_motion_db(path, &first).ok());
    const auto time = stdfs::last_write_time(path);
    REQUIRE(fs::write_text(path, same + "\n").ok());
    stdfs::last_write_time(path, time, ec);
    REQUIRE_FALSE(ec);
    REQUIRE(load_motion_db(path, &second).ok());
    CHECK(second != first);
}

namespace {

float foot_error(Engine& e, Entity h, int node, const Vec3& target) {
    const Vec3 at = bone_world(e, h, node);
    return length(at - target);
}

}  // namespace

TEST_CASE("motion matcher: footLock lets go at once of a foot the leg cannot reach any longer, and pins it again where "
          "it is") {
    if (!player_features().has(Feature::Mesh3D)) return;
    Project p(scene(R"("followController":false)"));
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    const Entity h = e.world().find("hero");
    REQUIRE(!h.is_null());
    const int feet[2] = {person()->rig.find_role("foot", 0, "l"), person()->rig.find_role("foot", 0, "r")};
    auto walk = [&] {
        MotionMatcher* m = e.world().get<MotionMatcher>(h);
        m->desiredVelocity = {0.0f, 0.0f, 1.4f};
        m->desiredFacing = 0.0f;
        e.step(1);
    };
    for (int i = 0; i < 120; ++i) walk();
    bool pinned = false;
    for (int i = 0; i < 120 && !pinned; ++i) {
        walk();
        for (int f = 0; f < 2; ++f)
            if (e.world().get<MotionMatcher>(h)->rt.foot[std::size_t(f)].locked) pinned = true;
    }
    REQUIRE(pinned);
    const std::array<MotionMatcherRuntime::FootLock, 2> before = e.world().get<MotionMatcher>(h)->rt.foot;
    // The body is moved 2 m away in one step (a teleport, a hard push): the pin is too far for the leg.
    e.world().get<Transform>(h)->position.z += 2.0f;
    walk();
    for (int f = 0; f < 2; ++f) {
        const MotionMatcherRuntime::FootLock& lock = e.world().get<MotionMatcher>(h)->rt.foot[std::size_t(f)];
        if (lock.locked) {
            // Pinned again where the foot is: the leg is on its target, not left reaching for the place of before.
            CHECK(foot_error(e, h, feet[f], lock.target) < 0.045f);
            if (before[std::size_t(f)].locked) CHECK(length(lock.target - before[std::size_t(f)].target) > 1.0f);
        }
    }
    e.shutdown();
}

TEST_CASE(
    "motion matcher: the pose never gets a NaN from a pin that is not a number or a matrix that cannot be inverted") {
    if (!player_features().has(Feature::Mesh3D)) return;
    Project p(scene(R"("followController":false)"));
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    const Entity h = e.world().find("hero");
    REQUIRE(!h.is_null());
    auto walk = [&] {
        MotionMatcher* m = e.world().get<MotionMatcher>(h);
        m->desiredVelocity = {0.0f, 0.0f, 1.4f};
        m->desiredFacing = 0.0f;
        e.step(1);
    };
    auto check_finite = [&] {
        const Animator* a = e.world().get<Animator>(h);
        for (const Quat& q : a->rt.pose.rotation) CHECK(std::isfinite(q.x + q.y + q.z + q.w));
        for (const Vec3& v : a->rt.pose.translation) CHECK(std::isfinite(v.x + v.y + v.z));
        for (const auto& lock : e.world().get<MotionMatcher>(h)->rt.foot)
            CHECK(std::isfinite(lock.target.x + lock.target.y + lock.target.z + lock.weight));
    };
    for (int i = 0; i < 150; ++i) walk();
    // A pin whose place is not a number (a corrupt value written by a script): let go, the leg keeps the clip's pose.
    for (int round = 0; round < 3; ++round) {
        for (auto& lock : e.world().get<MotionMatcher>(h)->rt.foot) {
            lock.locked = true;
            lock.weight = 1.0f;
            lock.target = {std::nanf(""), 0.0f, std::numeric_limits<float>::infinity()};
        }
        walk();
        check_finite();
    }
    for (const Vec3 scale : {Vec3{0.0f, 0.0f, 0.0f}, Vec3{1.0f, 0.0f, 1.0f}}) {
        e.world().get<Transform>(h)->scale = scale;
        for (int i = 0; i < 20; ++i) {
            walk();
            check_finite();
        }
        e.world().get<Transform>(h)->scale = {1.0f, 1.0f, 1.0f};
        for (int i = 0; i < 20; ++i) {
            walk();
            check_finite();
        }
    }
    e.shutdown();
}

TEST_CASE("motion matcher: a pinned foot's miss is measured in world units, in a scaled entity too") {
    // 3 cm in the model: 3 cm at scale 1 (holds), 6 cm at scale 2 (does not), 1.5 cm at scale 0.5 (holds, though 5 cm would not).
    CHECK(motion_foot_lock_holds(0.03f, Mat4{}));
    CHECK_FALSE(motion_foot_lock_holds(0.05f, Mat4{}));
    CHECK_FALSE(motion_foot_lock_holds(0.03f, Mat4::scale({2.0f, 2.0f, 2.0f})));
    CHECK(motion_foot_lock_holds(0.015f, Mat4::scale({2.0f, 2.0f, 2.0f})));
    CHECK(motion_foot_lock_holds(0.07f, Mat4::scale({0.5f, 0.5f, 0.5f})));
    CHECK_FALSE(
        motion_foot_lock_holds(0.03f, Mat4::scale({0.5f, 2.0f, 0.5f})));  // a stretched entity counts its largest axis
    CHECK(motion_foot_lock_holds(0.015f, Mat4::scale({0.5f, 2.0f, 0.5f})));
    // A rotation does not change the scale.
    CHECK(motion_foot_lock_holds(0.03f, Mat4::from_quat(Quat{0.0f, 0.7071068f, 0.0f, 0.7071068f})));
    // An error or a matrix that is not a number never holds.
    CHECK_FALSE(motion_foot_lock_holds(std::nanf(""), Mat4{}));
    CHECK_FALSE(motion_foot_lock_holds(0.01f, Mat4::scale({std::nanf(""), 1.0f, 1.0f})));
    CHECK_FALSE(motion_foot_lock_holds(std::numeric_limits<float>::infinity(), Mat4{}));
}

TEST_CASE("motion matcher: a database that changes clears the foot pins, they are not carried to the other rows") {
    if (!player_features().has(Feature::Mesh3D)) return;
    Project p(scene(R"("followController":false,"footLock":true)"));
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    const Entity h = e.world().find("hero");
    REQUIRE(!h.is_null());
    const int feet[2] = {person()->rig.find_role("foot", 0, "l"), person()->rig.find_role("foot", 0, "r")};
    const std::string dbPath = (p.dir / "assets/hero.motiondb.json").generic_string();
    auto walk = [&] {
        MotionMatcher* m = e.world().get<MotionMatcher>(h);
        m->desiredVelocity = {0.0f, 0.0f, 1.4f};
        m->desiredFacing = 0.0f;
        e.step(1);
    };
    for (int i = 0; i < 120; ++i) walk();
    const std::uint64_t gen = e.world().get<MotionMatcher>(h)->rt.databaseGen;
    REQUIRE(gen != 0);
    auto db = load_motion_db(dbPath);
    REQUIRE(db.ok());
    REQUIRE(fs::write_text(dbPath, motion_db_to_json(**db).dump(3)).ok());
    int changed = -1;
    for (int i = 0; i < 150 && changed < 0; ++i) {
        for (auto& lock : e.world().get<MotionMatcher>(h)->rt.foot) {  // stale pins, far from where either foot is
            lock.locked = false;
            lock.weight = 0.9f;
            lock.target = {100.0f, 0.0f, 100.0f};
        }
        walk();
        if (e.world().get<MotionMatcher>(h)->rt.databaseGen != gen) changed = i;
    }
    REQUIRE(changed >= 0);
    for (int f = 0; f < 2; ++f) {
        const MotionMatcherRuntime::FootLock& lock = e.world().get<MotionMatcher>(h)->rt.foot[std::size_t(f)];
        if (lock.locked)
            CHECK(foot_error(e, h, feet[f], lock.target) < 0.045f);  // pinned again where the foot is now
        else
            CHECK(lock.weight == 0.0f);
    }
    e.shutdown();
}

TEST_CASE("motion matcher: a looping clip that turns and walks covers its own chord, facing any way at its start") {
    if (!player_features().has(Feature::Mesh3D)) return;
    // 90 degrees and 2 m a cycle. The chord of the root's path is 2 m along the clip's +Z (-Z when it faces away): what the clip says,
    // not turned by the heading it starts with. Before the wrap the entity walks it as a straight line, the chord turned back by what the
    // clip had turned when the row was entered (the entity's heading is its own from there).
    for (const float startYaw : {0.0f, 180.0f}) {
        const float sign = startYaw == 0.0f ? 1.0f : -1.0f;
        GenClip arc = facing_away_turning(generate("walk", "walk"), "arc", 90.0f, startYaw, 2.0f * sign);
        Project p(scene(R"("followController":false,"mirror":false,"searchInterval":1)"), {arc});
        Engine e;
        std::string err;
        REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
        const Entity h = e.world().find("hero");
        REQUIRE(!h.is_null());
        e.step(1);
        const Vec3 from = e.world().world_position(h);
        const float t1 = e.world().get<MotionMatcher>(h)->rt.clipTime, duration = arc.clip->duration;
        // Over the part of the cycle that is left (before the wrap) the entity walks the chord of the cycle, turned back by what the
        // clip had turned when the row was entered, at the steady speed of the cycle. (Across the wrap the clip starts over while the
        // entity keeps its heading, so the path bends by the cycle's turn: an arc of a circle. The clip's own cycle, from its start, is
        // checked in root_motion_tests.cpp.)
        const float chord = 2.0f / duration;  // metres a second along the clip's +Z (sign applied below)
        const float turn1 = 0.0f - radians(90.0f) * (t1 / duration);
        const int n = int(std::floor((duration - t1) * 60.0f)) - 2;
        REQUIRE(n >= 4);
        e.step(n);
        const Vec3 d = e.world().world_position(h) - from;
        const float length = chord * sign * (float(n) / 60.0f);
        MESSAGE("start yaw " << startYaw << ", row at " << t1 << " s: moved " << d.x << " " << d.z << ", wanted "
                             << std::sin(turn1) * length << " " << std::cos(turn1) * length);
        CHECK(d.x == doctest::Approx(std::sin(turn1) * length).epsilon(0.05).scale(1.0));
        CHECK(d.z == doctest::Approx(std::cos(turn1) * length).epsilon(0.05).scale(1.0));
        e.shutdown();
    }
}

TEST_CASE("motion matcher: load_motion_db does not read again, on every check, a file stamped in the future") {
    if (!player_features().has(Feature::Mesh3D)) return;
    Project p(scene());
    const std::string path = (p.dir / "assets/hero.motiondb.json").generic_string();
    clear_motion_db_cache();
    std::error_code ec;
    stdfs::last_write_time(path, stdfs::file_time_type::clock::now() + std::chrono::hours(48), ec);
    REQUIRE_FALSE(ec);
    const MotionDbCacheStats start = motion_db_cache_stats();
    for (int i = 0; i < 4; ++i) REQUIRE(load_motion_db(path).ok());
    const MotionDbCacheStats now = motion_db_cache_stats();
    CHECK(now.checks - start.checks == 4);
    CHECK(now.reads - start.reads == 1);
}

TEST_CASE("motion matcher: an Animator layer goes over the matched pose and leaves the rest of it alone") {
    if (!player_features().has(Feature::Mesh3D)) return;
    std::size_t arm = person()->sk->nodes.size();
    for (std::size_t i = 0; i < person()->sk->nodes.size(); ++i)
        if (person()->sk->nodes[i].role == "arm_upper" && person()->sk->nodes[i].side == "l") arm = i;
    REQUIRE(arm < person()->sk->nodes.size());
    const std::string hold = R"({"format":"factoria.anim3d/1","duration":1,"loop":true,"tracks":[{"bone":")" +
                             person()->sk->nodes[arm].name +
                             R"(","channel":"rotation","keys":[{"t":0,"value":[0,0,70]}]}]})";
    auto play = [&](bool layered) {
        std::string text = scene();
        if (layered) {
            const std::string at = R"("rootMotion":"planar")";
            text.replace(text.find(at), at.size(),
                         at + R"(,"clips":{"hold":"assets/hold.anim.json"},"layers":[{"name":"arm","clip":"hold",)" +
                             R"("mask":{"bones":["role:arm_upper.L"],"children":false}}])");
        }
        Project p(text);
        REQUIRE(fs::write_text((p.dir / "assets/hold.anim.json").generic_string(), hold).ok());
        Engine e;
        std::string err;
        REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
        const Entity h = e.world().find("hero");
        for (int i = 0; i < 90; ++i) {
            e.world().get<MotionMatcher>(h)->desiredVelocity = {0.0f, 0.0f, 1.4f};
            e.step(1);
        }
        const std::vector<Quat> pose = e.world().get<Animator>(h)->rt.pose.rotation;
        const float z = e.world().world_position(h).z;
        e.shutdown();
        return std::pair(pose, z);
    };
    const auto [plain, plainZ] = play(false);
    const auto [layered, layeredZ] = play(true);
    REQUIRE(plain.size() == layered.size());
    REQUIRE(arm < layered.size());
    auto apart = [](Quat a, Quat b) {
        const Quat d = a.conjugate() * b;
        return 2.0f * std::atan2(std::sqrt(d.x * d.x + d.y * d.y + d.z * d.z), std::abs(d.w));
    };
    // a clip file's keys are relative to the rest pose
    CHECK(apart(layered[arm], person()->sk->nodes[arm].rotation * Quat::from_euler_deg({0.0f, 0.0f, 70.0f})) < 0.001f);
    CHECK(apart(plain[arm], layered[arm]) > 0.1f);
    for (std::size_t i = 0; i < plain.size(); ++i) {
        if (i == arm) continue;
        CHECK(apart(plain[i], layered[i]) < 0.001f);
    }
    CHECK(layeredZ == plainZ);  // the layer has no `root`: the matcher moves the entity as before
}

TEST_CASE("motion matcher: a layer with `sync` follows the matched clip, and the pose is built once a step") {
    if (!player_features().has(Feature::Mesh3D)) return;
    std::size_t arm = person()->sk->nodes.size();
    for (std::size_t i = 0; i < person()->sk->nodes.size(); ++i)
        if (person()->sk->nodes[i].role == "arm_upper" && person()->sk->nodes[i].side == "l") arm = i;
    REQUIRE(arm < person()->sk->nodes.size());
    // The arm turns from 0 to 90 degrees over the clip's one second: its angle says where the layer is in its cycle.
    const std::string sweep = R"({"format":"factoria.anim3d/1","duration":1,"loop":true,"tracks":[{"bone":")" +
                              person()->sk->nodes[arm].name +
                              R"(","channel":"rotation","keys":[{"t":0,"value":[0,0,0]},{"t":1,"value":[0,0,90]}]}]})";
    const GenClip walk = generate("walk", "walk");
    const float length = walk.clip->duration;
    REQUIRE(std::abs(length - 1.0f) > 0.05f);  // else a layer on its own time would pass too
    std::string text = scene();
    const std::string at = R"("rootMotion":"planar")";
    text.replace(text.find(at), at.size(),
                 at + R"(,"clips":{"sweep":"assets/sweep.anim.json"},"layers":[{"name":"arm","clip":"sweep",)" +
                     R"("sync":"base","mask":{"bones":["role:arm_upper.L"],"children":false}}])");
    Project p(text, {walk});
    REQUIRE(fs::write_text((p.dir / "assets/sweep.anim.json").generic_string(), sweep).ok());
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    const Entity h = e.world().find("hero");
    const Quat rest = person()->sk->nodes[arm].rotation;
    int followed = 0;
    for (int i = 0; i < 150; ++i) {
        CAPTURE(i);
        e.world().get<MotionMatcher>(h)->desiredVelocity = {0.0f, 0.0f, 1.4f};
        const std::uint32_t jumps = e.world().get<MotionMatcher>(h)->rt.jumps;
        const std::uint64_t serial = e.world().get<Animator>(h)->rt.poseSerial;
        e.step(1);
        const Animator& a = *e.world().get<Animator>(h);
        const MotionMatcher& m = *e.world().get<MotionMatcher>(h);
        if (i < 5) continue;
        CHECK(a.rt.poseSerial == serial + 1);  // the matcher's write alone
        if (m.rt.jumps != jumps) continue;     // the layer learns of a jump one step later
        const Quat want = rest * Quat::from_euler_deg({0.0f, 0.0f, 90.0f * m.rt.clipTime / length});
        const Quat d = a.rt.pose.rotation[arm].conjugate() * want;
        CHECK(2.0f * std::atan2(std::sqrt(d.x * d.x + d.y * d.y + d.z * d.z), std::abs(d.w)) < 0.03f);
        ++followed;
    }
    CHECK(followed > 100);
    e.shutdown();
}
