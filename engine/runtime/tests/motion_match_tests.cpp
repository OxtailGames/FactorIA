// The motion matcher through the running engine (docs/animation/ANIMATION_3D_MOTION.md, "Motion matching"): a database made from generated idle,
// walk, run and turn clips drives a humanoid; a wanted turn to the left turns the entity to the left, a jump between clips never throws
// the pose, and two runs give the same rows and the same pose.
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <filesystem>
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
    explicit Project(const std::string& scene) {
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
        std::vector<GenClip> clips{generate("idle", "idle"), generate("walk", "walk"), generate("run", "run"),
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
