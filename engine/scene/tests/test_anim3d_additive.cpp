// Additive clips and aim offsets (M120): the mark in a clip file, the additive generator kinds, the refusals, and aim
// offsets played on a baked person: the head and the hands turn to the yaw and pitch of the parameters.
#include <doctest.h>

#include <cmath>
#include <cstdint>
#include <cstring>
#include <filesystem>
#include <format>
#include <limits>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/scene/anim3d.h"
#include "fa/scene/anim3d_additive.h"
#include "fa/scene/anim3d_clean.h"
#include "fa/scene/anim3d_gen.h"
#include "fa/scene/anim_graph.h"
#include "fa/scene/animation.h"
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

// A project folder with the baked person as rig.glb.
struct AimProject {
    std::filesystem::path dir, old;
    std::shared_ptr<Baked> person;
    AimProject() {
        ensure_builtin_components();
        static const std::shared_ptr<Baked> baked = bake(kPerson, "humanoid");
        person = baked;
        old = fs::project_root();
        dir = std::filesystem::temp_directory_path() /
              ("fa_aim_offset_" + std::to_string(std::uintptr_t(this) % 1000000));
        std::filesystem::remove_all(dir);
        std::filesystem::create_directories(dir);
        fs::set_project_root(dir);
        clear_anim3d_cache();
        clear_anim_graph_cache();
        const std::string bytes(person->glb.begin(), person->glb.end());
        REQUIRE(fs::write_text("rig.glb", bytes).ok());
    }
    ~AimProject() {
        fs::set_project_root(old);
        std::error_code ec;
        std::filesystem::remove_all(dir, ec);
    }
};

void write(const std::string& path, const std::string& text) { REQUIRE(fs::write_text(path, text).ok()); }

// The yaw and pitch that `bone` has turned the model's forward direction to.
Vec2 turned(const Animator& a, const Rig3D& rig, const char* role, const char* side) {
    const int n = rig.find_role(role, 0, side);
    REQUIRE_MESSAGE(n >= 0, role);
    const PoseFrame now = pose_frame(*rig.skeleton, a.rt.pose), rest = pose_frame(*rig.skeleton, rig.rest);
    const Quat turn = normalize(now.rot[std::size_t(n)] * rest.rot[std::size_t(n)].conjugate());
    Vec2 out;
    aim_angles(turn.rotate(Vec3{0, 0, 1}), out.x, out.y);
    return out;
}

}  // namespace

TEST_CASE("anim additive: an aim offset turns the head and the hands to the parameters") {
    AimProject project;
    const Rig3D& rig = project.person->rig;
    const auto made = make_aim_offset(rig, {});
    REQUIRE_MESSAGE(made.ok(), (made.ok() ? std::string() : made.error().to_string()));
    REQUIRE(made->poses.size() == 15);
    Json clips = Json::object(), points = Json::array();
    for (std::size_t i = 0; i < made->poses.size(); ++i) {
        const AimPose& p = made->poses[i];
        const std::string name = "p" + std::to_string(i);
        write(name + ".anim.json", anim3d_to_json(p.clip).dump());
        clips[name] = name + ".anim.json";
        points.push_back(Json::object({{"clip", name}, {"at", Json::array({p.yaw, p.pitch})}}));
    }
    write("still.anim.json", R"({"format":"factoria.anim3d/1","duration":1,"loop":true,"tracks":[]})");
    clips["still"] = "still.anim.json";
    const Json blend = Json::object(
        {{"type", "2d"}, {"space", "grid"}, {"x", "aimYaw"}, {"y", "aimPitch"}, {"points", points}});
    const Json layer =
        Json::object({{"name", "aim"}, {"mode", "additive"}, {"space", "model"}, {"blend", blend}, {"loop", true}});
    write("aim.animgraph.json", Json::object({{"format", kAnimGraphFormat},
                                              {"params", Json::object({{"aimYaw", 0}, {"aimPitch", 0}})},
                                              {"layers", Json::array({layer})}})
                                    .dump());

    World world;
    Entity e = world.create("hero", "hero");
    world.add<MeshRenderer>(e).mesh = "rig.glb";
    Animator& animator = world.add<Animator>(e);
    const Json fields = Json::object({{"graph", "aim.animgraph.json"}, {"clips", clips}, {"clip", "still"}});
    REQUIRE(object_patch_from_json(*TypeRegistry::global().find("Animator"), &animator, fields).ok());

    auto aim = [&](float yaw, float pitch) {
        REQUIRE(animator_set(world, e, "aimYaw", yaw).ok());
        REQUIRE(animator_set(world, e, "aimPitch", pitch).ok());
        world.events().clear();
        update_animators(world, 1.0f / 60.0f);
        world.advance_clock(1.0f / 60.0f);
        world.flush();
    };
    aim(0.0f, 0.0f);
    REQUIRE(world.get<Animator>(e)->rt.skeleton);
    for (const AimPose& p : made->poses) {
        CAPTURE(p.yaw);
        CAPTURE(p.pitch);
        aim(p.yaw, p.pitch);
        for (const auto& [role, side] : {std::pair{"head", ""}, {"arm_upper", "l"}, {"arm_upper", "r"}}) {
            CAPTURE(role);
            CAPTURE(side);
            const Vec2 got = turned(*world.get<Animator>(e), rig, role, side);
            CHECK(std::fabs(got.x - p.yaw) < 2.0f);
            CHECK(std::fabs(got.y - p.pitch) < 2.0f);
        }
    }
    // Between the grid points.
    float worst = 0.0f;
    for (float yaw = -90.0f; yaw <= 90.0f; yaw += 7.5f)
        for (float pitch = -60.0f; pitch <= 60.0f; pitch += 10.0f) {
            aim(yaw, pitch);
            for (const auto& [role, side] : {std::pair{"head", ""}, {"arm_upper", "l"}, {"arm_upper", "r"}}) {
                const Vec2 got = turned(*world.get<Animator>(e), rig, role, side);
                worst = std::max({worst, std::fabs(got.x - yaw), std::fabs(got.y - pitch)});
            }
        }
    CHECK(worst < 5.0f);
}

TEST_CASE("anim additive: the mark is read, written back and refused when it says nothing") {
    const char* base = R"({"format":"factoria.anim3d/1","duration":1,"tracks":[],"additive":)";
    for (const char* good : {R"({"reference":"first"})", R"({"reference":"rest","source":"a.anim.json"})",
                             R"({"reference":{"clip":"anim/idle.anim.json","time":0.5}})"}) {
        CAPTURE(good);
        const auto clip = parse_anim3d(J((std::string(base) + good + "}").c_str()), "t");
        REQUIRE(clip.ok());
        CHECK((*clip)->is_additive());
        const auto again = parse_anim3d(anim3d_to_json(**clip), "t");
        REQUIRE(again.ok());
        CHECK((*again)->additive == (*clip)->additive);
    }
    for (const char* bad : {"true", "{}", R"({"reference":"frist"})", R"({"reference":3})",
                            R"({"reference":{"time":1}})", R"({"reference":{"clip":""}})",
                            R"({"reference":{"clip":"a","time":-1}})", R"({"reference":"rest","sources":"a"})",
                            R"({"reference":"rest","source":""})"}) {
        CAPTURE(bad);
        CHECK_FALSE(parse_anim3d(J((std::string(base) + bad + "}").c_str()), "t").ok());
    }
}

TEST_CASE("anim additive: the generator has four additive kinds, marked, the same bytes every time") {
    AimProject project;
    const Rig3D& rig = project.person->rig;
    for (const char* kind : {"breathe", "flinch", "recoil", "lean"}) {
        CAPTURE(kind);
        const auto a = generate_anim3d(rig, kind, Json::object());
        const auto b = generate_anim3d(rig, kind, Json::object());
        REQUIRE_MESSAGE(a.ok(), (a.ok() ? std::string() : a.error().to_string()));
        CHECK(a->is_additive());
        CHECK_FALSE(a->tracks.empty());
        CHECK(anim3d_to_json(*a).dump() == anim3d_to_json(*b).dump());
        CHECK(check_anim3d_rig(*a, rig).empty());
        // It starts and, but for the held lean, ends without a difference, so it can be layered at any time.
        if (std::string(kind) != "lean")
            for (const Anim3DTrack& t : a->tracks)
                for (const float v : {t.keys.front().value[0], t.keys.front().value[1], t.keys.front().value[2],
                                      t.keys.back().value[0], t.keys.back().value[1], t.keys.back().value[2]})
                    CHECK(std::fabs(v) < 0.01f);
        CHECK_FALSE(generate_anim3d(rig, kind, J(R"({"strenght":1})")).ok());
        // The feet of a difference cannot be found or planted.
        CleanOptions clean;
        clean.lockFeet = true;
        clean.detectContacts = true;
        CHECK_FALSE(clean_anim3d(*a, rig, clean).ok());
    }
}

TEST_CASE("anim additive: hostile aim and make_additive options are refused before any work") {
    AimProject project;
    const Rig3D& rig = project.person->rig;
    const float nan = std::numeric_limits<float>::quiet_NaN(), inf = std::numeric_limits<float>::infinity();
    auto refused = [&](auto set) {
        AimOffsetOptions o;
        set(o);
        const auto r = make_aim_offset(rig, o);
        CHECK_FALSE(r.ok());
    };
    refused([&](AimOffsetOptions& o) { o.yawMin = nan; });
    refused([&](AimOffsetOptions& o) { o.pitchMax = inf; });
    refused([](AimOffsetOptions& o) { o.yawMin = 10.0f; });
    refused([](AimOffsetOptions& o) { o.yawMax = 500.0f; });
    refused([](AimOffsetOptions& o) { o.columns = 1; });
    refused([](AimOffsetOptions& o) { o.rows = 1000; });
    refused([](AimOffsetOptions& o) { o.columns = o.rows = 9; });  // 81 poses: more than a blend takes
    refused([](AimOffsetOptions& o) { o.yawMin = o.yawMax = 0.0f; });
    refused([](AimOffsetOptions& o) { o.bones.clear(); });
    refused([](AimOffsetOptions& o) { o.bones = {"spnie"}; });
    Anim3DClip clip;
    clip.duration = 1.0f;
    for (const float fps : {0.0f, -1.0f, nan, inf, 1e9f}) {
        AdditiveOptions o;
        o.fps = fps;
        CHECK_FALSE(make_additive_anim3d(clip, rig, rig.rest, o).ok());
    }
    AdditiveOptions o;
    CHECK_FALSE(make_additive_anim3d(clip, rig, Pose{}, o).ok());
    clip.duration = 3600.0f;
    CHECK_FALSE(make_additive_anim3d(clip, rig, rig.rest, o).ok());
    float yaw = 1.0f, pitch = 1.0f;
    aim_angles(Vec3{0, 0, 0}, yaw, pitch);
    CHECK(yaw == 0.0f);
    CHECK(pitch == 0.0f);
}
