// ragdoll.create (docs/animation/ANIMATION_RAGDOLL.md): the bodies and joints it makes on rig.create characters and on a
// skeleton with the bone names of another program, how they fit, how they fall, and taking them back.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <functional>
#include <map>
#include <set>
#include <string>
#include <vector>

#include "asset_test_helpers.h"
#include "fa/authoring/authoring.h"
#include "fa/runtime/engine.h"
#include "fa/scene/bone_limits.h"
#include "fa/scene/components.h"
#include "fa/scene/skeleton.h"
#include "fa/scene/world.h"

using namespace fa;
using namespace fa::testing;

namespace {

const char* kPersonModel = R"({"format":"factoria.model/1","nodes":[
  {"op":"box","size":[0.36,0.2,0.2],"position":[0,0.95,0],"part":"pelvis"},
  {"op":"box","size":[0.4,0.5,0.22],"position":[0,1.3,0],"part":"torso"},
  {"op":"box","size":[0.1,0.1,0.1],"position":[0,1.6,0],"part":"neck"},
  {"op":"box","size":[0.22,0.25,0.22],"position":[0,1.77,0.02],"part":"head"},
  {"op":"box","size":[0.7,0.1,0.1],"position":[0.55,1.5,0],"part":"arm_l"},
  {"op":"box","size":[0.7,0.1,0.1],"position":[-0.55,1.5,0],"part":"arm_r"},
  {"op":"box","size":[0.14,0.9,0.14],"position":[0.11,0.45,0],"part":"leg_l"},
  {"op":"box","size":[0.14,0.9,0.14],"position":[-0.11,0.45,0],"part":"leg_r"}]})";

const char* kDogModel = R"({"format":"factoria.model/1","nodes":[
  {"op":"box","size":[0.3,0.3,0.8],"position":[0,0.6,0],"part":"body"},
  {"op":"box","size":[0.14,0.3,0.14],"position":[0,0.8,0.45],"part":"neck"},
  {"op":"box","size":[0.22,0.2,0.3],"position":[0,0.98,0.6],"part":"head"},
  {"op":"box","size":[0.1,0.46,0.1],"position":[0.12,0.23,0.3],"part":"leg_front_l"},
  {"op":"box","size":[0.1,0.46,0.1],"position":[-0.12,0.23,0.3],"part":"leg_front_r"},
  {"op":"box","size":[0.1,0.46,0.1],"position":[0.12,0.23,-0.3],"part":"leg_back_l"},
  {"op":"box","size":[0.1,0.46,0.1],"position":[-0.12,0.23,-0.3],"part":"leg_back_r"},
  {"op":"box","size":[0.06,0.06,0.45],"position":[0,0.65,-0.62],"part":"tail"}]})";

// A project with one rig.create character in an engine.
struct Rag : AssetsProject {
    Engine engine;
    std::string glb;

    Rag(const char* model, const char* templateName) {
        write_all(file("assets/models/c.model.json"), model);
        ok("rig.create",
           {{"path", "assets/models/c.rig.json"}, {"model", "assets/models/c.model.json"}, {"template", templateName}});
        glb = "assets/models/c.rig.glb";
        authoring::install();
        write_all(
            file("factoria.json"),
            R"({"format":"factoria.project/1","name":"Rag","id":"com.example.rag","mainScene":"scenes/main.scene.json"})");
        write_all(file("scenes/main.scene.json"), R"({"format":"factoria.scene/1","entities":[]})");
        EngineConfig cfg;
        cfg.projectDir = dir;
        cfg.headless = true;
        cfg.hotReload = false;
        std::string error;
        REQUIRE_MESSAGE(engine.init(cfg, nullptr, &error), error);
    }

    Json run(const std::string& name, const Json& args) {
        const CommandResult r = engine.commands().call(name, args);
        REQUIRE_MESSAGE(r.ok, name << ": " << r.error.dump());
        return r.result;
    }
    std::string refusal(const Json& args) {
        const CommandResult r = engine.commands().call("ragdoll.create", args);
        REQUIRE_FALSE(r.ok);
        return r.error.dump();
    }
    void spawn(const std::string& model, double scale = 1.0) {
        run("scene.spawn",
            {{"name", "hero"},
             {"components", {{"Transform", {{"scale", {scale, scale, scale}}}}, {"Animator", {{"model", model}}}}}});
    }
    World& world() { return engine.world(); }
    std::string saved() {
        run("scene.save", {{"path", "scenes/state.scene.json"}});
        return parse_json(read_all(file("scenes/state.scene.json")), "scene").value()["entities"].dump();
    }
};

const Json* body_of(const Json& result, const std::string& bone) {
    for (const Json& b : result["bodies"])
        if (b["bone"] == bone) return &b;
    return nullptr;
}
const Json* joint_of(const Json& result, const std::string& bone) {
    for (const Json& j : result["joints"])
        if (j["name"] == "ragdoll_" + bone) return &j;
    return nullptr;
}

// The shape of one body in the character's space, read from the entity the command wrote (the bind pose).
struct Solid {
    std::string name;
    Mat4 frame;
    bool box = false;
    Vec3 offset{}, half{};
    float radius = 0, height = 0;

    float distance(Vec3 p) const {
        const Vec3 q = frame.inverse().transform_point(p) - offset;
        if (box) {
            const Vec3 out{std::max(std::fabs(q.x) - half.x, 0.0f), std::max(std::fabs(q.y) - half.y, 0.0f),
                           std::max(std::fabs(q.z) - half.z, 0.0f)};
            return length(out);
        }
        const float h = std::max(height * 0.5f - radius, 0.0f);
        return std::max(length(q - Vec3{0, clamp(q.y, -h, h), 0}) - radius, 0.0f);
    }
    // A grid of points well inside the shape.
    std::vector<Vec3> inside() const {
        std::vector<Vec3> out;
        const Vec3 e = box ? half : Vec3{radius, height * 0.5f, radius};
        for (int i = -4; i <= 4; ++i)
            for (int j = -8; j <= 8; ++j)
                for (int k = -4; k <= 4; ++k) {
                    const Vec3 q = Vec3{e.x * float(i) / 4.2f, e.y * float(j) / 8.4f, e.z * float(k) / 4.2f} + offset;
                    const Vec3 p = frame.transform_point(q);
                    if (distance(p) <= 0.0f) out.push_back(p);
                }
        return out;
    }
};

std::vector<Solid> solids(World& w, const Json& result) {
    std::vector<Solid> out;
    for (const Json& b : result["bodies"]) {
        const Entity e = w.find_by_id(b["id"].get<std::string>());
        REQUIRE_FALSE(e.is_null());
        const Transform& t = *w.get<Transform>(e);
        const Collider3D& c = *w.get<Collider3D>(e);
        Solid s;
        s.name = b["name"].get<std::string>();
        s.frame = Mat4::trs(t.position, t.rotation, {1, 1, 1});
        s.box = c.shape == ColliderShape3D::Box;
        s.offset = c.offset * t.scale;
        s.half = c.size * t.scale * 0.5f;
        s.radius = c.radius * t.scale.x;
        s.height = c.height * t.scale.y;
        out.push_back(s);
    }
    return out;
}

bool joined(const Json& result, const std::string& a, const std::string& b) {
    for (const Json& j : result["joints"])
        if ((j["name"] == a && j["connected"] == b) || (j["name"] == b && j["connected"] == a)) return true;
    return false;
}

// No body reaches into one it has no joint to.
void check_apart(World& w, const Json& result) {
    const std::vector<Solid> all = solids(w, result);
    for (const Solid& a : all) {
        const std::vector<Vec3> points = a.inside();
        for (const Solid& b : all) {
            if (&a == &b || joined(result, a.name, b.name)) continue;
            std::size_t in = 0;
            for (const Vec3& p : points) in += b.distance(p) <= 0.0f ? 1 : 0;
            CHECK_MESSAGE(in * 50 <= points.size(),
                          a.name << " reaches into " << b.name << ": " << in << " of " << points.size());
        }
    }
}

// Most of the model's vertices are in (or a few centimetres from) some body.
void check_covered(World& w, const Json& result, const std::string& glb, float near) {
    const std::vector<Solid> all = solids(w, result);
    // The same vertices the command reads (a rig.create mesh rests where it was modelled), by the project's own path.
    auto positions = load_skin_positions(glb);
    REQUIRE(positions.ok());
    std::size_t total = 0, held = 0;
    for (const auto& part : *positions)
        for (const Vec3& p : part) {
            ++total;
            held += std::ranges::any_of(all, [&](const Solid& s) { return s.distance(p) <= near; }) ? 1 : 0;
        }
    REQUIRE(total > 0);
    CHECK_MESSAGE(held * 10 >= total * 8, held << " of " << total << " vertices are in a body");
}

// Turns every body dynamic over a floor, pushes it over and lets it fall for 5 s: nothing breaks and, with `limits`, no
// hinge leaves its range.
void drop(Rag& r, const Json& result, float scale, bool limits = true) {
    r.run("scene.spawn", {{"name", "floor"},
                          {"components",
                           {{"Transform", {{"position", {0, -5.0f * scale, 0}}}},
                            {"Collider3D", {{"size", {60.0f * scale, 10.0f * scale, 60.0f * scale}}}}}}});
    std::vector<Entity> bodies;
    for (const Json& b : result["bodies"]) {
        const std::string id = b["id"].get<std::string>();
        r.run("scene.set_component", {{"id", id}, {"component", "BoneAttachment"}, {"fields", {{"enabled", false}}}});
        bodies.push_back(r.world().find_by_id(id));
    }
    r.world().get<RigidBody3D>(bodies.front())->velocity = Vec3{0.6f, 0.0f, 0.4f} * scale;
    float worst = 0.0f, farthest = 0.0f;
    for (int i = 0; i < 30; ++i) {
        r.engine.step(10);
        for (Entity e : bodies) {
            const Vec3 at = r.world().world_matrix(e).transform_point({0, 0, 0});
            REQUIRE(std::isfinite(at.x + at.y + at.z));
            farthest = std::max(farthest, length(at));
            const Joint3D* j = r.world().get<Joint3D>(e);
            if (j && j->type == JointType3D::Hinge)
                worst = std::max({worst, j->lowerLimit - j->angle, j->angle - j->upperLimit});
        }
    }
    if (limits) CHECK_MESSAGE(worst < 8.0f, "a hinge went " << worst << " degrees past its limit");
    CHECK_MESSAGE(farthest < 5.0f * scale, "a body flew " << farthest << " m away");
    float lowest = 1e9f, highest = -1e9f;
    for (Entity e : bodies) {
        const float y = r.world().world_matrix(e).transform_point({0, 0, 0}).y;
        lowest = std::min(lowest, y);
        highest = std::max(highest, y);
    }
    CHECK(lowest > -0.3f * scale);
    CHECK_MESSAGE(highest < 1.0f * scale, "it did not fall: the highest body is at " << highest);
}

// The .glb with its nodes renamed and every extra of FactorIA's rig taken out: a skeleton of another program.
void rename_bones(const std::filesystem::path& from, const std::filesystem::path& to,
                  const std::function<std::string(const std::string&)>& name) {
    std::string bytes = read_all(from);
    REQUIRE(bytes.size() > 20);
    std::uint32_t jsonLength = 0;
    std::memcpy(&jsonLength, bytes.data() + 12, 4);
    Json doc = parse_json(bytes.substr(20, jsonLength), "glb").value();
    for (Json& n : doc["nodes"]) {
        if (n.contains("name")) n["name"] = name(n["name"].get<std::string>());
        n.erase("extras");
    }
    for (Json& s : doc["skins"]) s.erase("extras");
    std::string text = doc.dump();
    while (text.size() % 4) text += ' ';
    const std::string rest = bytes.substr(20 + jsonLength);
    std::string out = bytes.substr(0, 12);
    auto put = [&](std::size_t at, std::uint32_t v) { std::memcpy(out.data() + at, &v, 4); };
    out += std::string(4, '\0') + "JSON" + text + rest;
    put(8, std::uint32_t(out.size()));
    put(12, std::uint32_t(text.size()));
    write_all(to, out);
}

std::string mixamo(const std::string& bone) {
    static const std::map<std::string, std::string> kNames = {{"root", "Hips"},
                                                              {"spine_1", "Spine"},
                                                              {"spine_2", "Spine1"},
                                                              {"spine_3", "Spine2"},
                                                              {"neck", "Neck"},
                                                              {"head", "Head"},
                                                              {"clavicle_l", "LeftShoulder"},
                                                              {"arm_upper_l", "LeftArm"},
                                                              {"arm_lower_l", "LeftForeArm"},
                                                              {"hand_l", "LeftHand"},
                                                              {"clavicle_r", "RightShoulder"},
                                                              {"arm_upper_r", "RightArm"},
                                                              {"arm_lower_r", "RightForeArm"},
                                                              {"hand_r", "RightHand"},
                                                              {"thigh_l", "LeftUpLeg"},
                                                              {"shin_l", "LeftLeg"},
                                                              {"foot_l", "LeftFoot"},
                                                              {"toe_l", "LeftToeBase"},
                                                              {"thigh_r", "RightUpLeg"},
                                                              {"shin_r", "RightLeg"},
                                                              {"foot_r", "RightFoot"},
                                                              {"toe_r", "RightToeBase"}};
    const auto it = kNames.find(bone);
    return it == kNames.end() ? bone : "mixamorig:" + it->second;
}

}  // namespace

TEST_CASE("ragdoll.create gives a humanoid its bodies, joints and masses") {
    Rag r(kPersonModel, "humanoid");
    r.spawn(r.glb);
    const std::string before = r.saved();

    const Json dry = r.run("ragdoll.create", {{"entity", "hero"}, {"dryRun", true}});
    CHECK(r.saved() == before);
    CHECK_FALSE(dry.contains("undo"));

    const Json got = r.run("ragdoll.create", {{"entity", "hero"}, {"mass", 75}});
    INFO(got.dump());
    // Pelvis, 3 spine, neck, head and three per limb; collar bones and toes go with what holds them.
    CHECK(got["bodies"].size() == 18);
    CHECK(got["joints"].size() == 17);
    CHECK(body_of(got, "clavicle_l") == nullptr);
    CHECK(body_of(got, "toe_r") == nullptr);
    CHECK(got["merged"]["spine_3"].dump().find("clavicle_l") != std::string::npos);
    CHECK(got["merged"]["foot_l"].dump().find("toe_l") != std::string::npos);
    CHECK(got["totalMass"].get<double>() == doctest::Approx(75.0).epsilon(0.001));
    CHECK(got["warnings"].empty());

    for (const char* bone : {"shin_l", "shin_r", "arm_lower_l", "arm_lower_r"}) {
        const Json& j = *joint_of(got, bone);
        CHECK(j["type"] == "hinge");
        CHECK(j["lowerLimit"].get<double>() <= 0.0);
        CHECK(j["lowerLimit"].get<double>() > -30.0);
        CHECK(j["upperLimit"].get<double>() > 100.0);
    }
    CHECK((*joint_of(got, "thigh_l"))["type"] == "ball");
    CHECK((*joint_of(got, "thigh_l"))["swingLimit"] == 70.0);
    CHECK((*joint_of(got, "arm_upper_r"))["connected"] == "ragdoll_spine_3");
    CHECK((*joint_of(got, "thigh_r"))["connected"] == "ragdoll_root");
    CHECK((*body_of(got, "foot_l"))["shape"] == "box");
    CHECK((*body_of(got, "root"))["shape"] == "box");
    CHECK((*body_of(got, "thigh_l"))["shape"] == "capsule");
    CHECK((*body_of(got, "root"))["mass"].get<double>() > (*body_of(got, "hand_l"))["mass"].get<double>() * 5);

    const Entity hero = r.world().find("hero");
    CHECK(r.world().children(hero).size() == 18);
    for (Entity c : r.world().children(hero)) {
        CHECK(r.world().get<Collider3D>(c)->noCollideGroup == "ragdoll:" + r.world().id_of(hero));
        CHECK(r.world().get<RigidBody3D>(c)->chainDrag == 0.0f);
    }
    check_apart(r.world(), got);
    check_covered(r.world(), got, r.glb, 0.05f);

    // The knees bend the foot back and the elbows the hand forward.
    for (const auto& [bone, z] : {std::pair{"shin_l", -1.0f}, {"arm_lower_r", 1.0f}}) {
        const Entity e = r.world().find(std::string("ragdoll_") + bone);
        const Transform& t = *r.world().get<Transform>(e);
        const Mat4 frame = Mat4::trs({}, t.rotation, {1, 1, 1});
        const Vec3 axis = frame.transform_dir({1, 0, 0}), along = frame.transform_dir({0, 1, 0});
        CHECK_MESSAGE(cross(axis, along).z * z > 0.5f, bone);
    }

    drop(r, got, 1.0f);
}

TEST_CASE("ragdoll.create refuses a second ragdoll, replaces only its own and can be taken back") {
    Rag r(kPersonModel, "humanoid");
    r.spawn(r.glb);
    r.run("scene.spawn",
          {{"name", "sword"}, {"parent", "hero"}, {"components", {{"BoneAttachment", {{"bone", "hand_r"}}}}}});
    const std::string bare = r.saved();

    const Json first = r.run("ragdoll.create", {{"entity", "hero"}, {"bones", {{"hand", "skip"}, {"head", "box"}}}});
    CHECK(first["bodies"].size() == 16);
    CHECK(body_of(first, "hand_l") == nullptr);
    CHECK((*body_of(first, "head"))["shape"] == "box");
    const std::string one = r.saved();

    CHECK(r.refusal({{"entity", "hero"}}).find("replace") != std::string::npos);
    CHECK(r.saved() == one);

    const Json second = r.run("ragdoll.create", {{"entity", "hero"}, {"replace", true}});
    CHECK(second["bodies"].size() == 18);
    CHECK(second["replaced"].size() == 16);
    CHECK_FALSE(r.world().find("sword").is_null());
    CHECK(r.world().children(r.world().find("hero")).size() == 19);

    for (const Json& line : second["undo"]) r.run(line["command"].get<std::string>(), line["args"]);
    CHECK(r.world().children(r.world().find("hero")).size() == 17);
    CHECK_FALSE(r.world().find("ragdoll_head").is_null());
    CHECK(r.world().find("ragdoll_hand_l").is_null());
    for (const Json& line : first["undo"]) r.run(line["command"].get<std::string>(), line["args"]);
    CHECK(r.saved() == bare);

    CHECK(r.refusal({{"entity", "hero"}, {"bones", {{"hnad", "skip"}}}}).find("hand") != std::string::npos);
    CHECK(r.refusal({{"entity", "hero"}, {"bones", {{"hand", "sphere"}}}}).find("/bones/hand") != std::string::npos);
    CHECK(r.refusal({{"entity", "hero"}, {"mass", -2}}).find("/mass") != std::string::npos);
    CHECK(r.refusal({{"entity", "sword"}}).find("skeleton") != std::string::npos);
    CHECK(r.saved() == bare);
}

TEST_CASE("ragdoll.create gives a quadruped hinged legs and a tail") {
    Rag r(kDogModel, "quadruped");
    r.spawn(r.glb);
    const Json got = r.run("ragdoll.create", {{"entity", "hero"}});
    INFO(got.dump());
    // Pelvis, 3 spine, 2 neck, head, 4 tail, and three per leg.
    CHECK(got["bodies"].size() == 23);
    CHECK(got["joints"].size() == 22);
    for (const char* bone : {"hand_l", "hand_r", "foot_l", "foot_r", "shin_l", "arm_lower_l"})
        CHECK_MESSAGE((*joint_of(got, bone))["type"] == "hinge", bone);
    CHECK((*joint_of(got, "tail_1"))["type"] == "ball");
    CHECK(got["totalMass"].get<double>() > 5.0);
    CHECK(got["totalMass"].get<double>() < 400.0);
    check_apart(r.world(), got);
    check_covered(r.world(), got, r.glb, 0.06f);
    drop(r, got, 1.0f);
}

TEST_CASE("ragdoll.create reads the bone names of another program, or says which it cannot place") {
    Rag r(kPersonModel, "humanoid");
    rename_bones(r.file(r.glb), r.file("assets/models/mixamo.glb"), mixamo);
    int n = 0;
    rename_bones(r.file(r.glb), r.file("assets/models/anon.glb"),
                 [&](const std::string&) { return "Node_" + std::to_string(n++); });

    r.spawn("assets/models/mixamo.glb");
    const Json got = r.run("ragdoll.create", {{"entity", "hero"}});
    INFO(got.dump());
    CHECK(got["bodies"].size() == 18);
    CHECK((*body_of(got, "mixamorig:LeftForeArm"))["role"] == "arm_lower");
    CHECK((*joint_of(got, "mixamorig:LeftLeg"))["type"] == "hinge");
    CHECK((*joint_of(got, "mixamorig:LeftLeg"))["upperLimit"].get<double>() > 100.0);
    CHECK((*joint_of(got, "mixamorig:LeftArm"))["connected"] == "ragdoll_mixamorig:Spine2");
    check_apart(r.world(), got);

    r.run("scene.destroy", {{"id", "hero"}});
    r.spawn("assets/models/anon.glb");
    const std::string error = r.refusal({{"entity", "hero"}});
    CHECK(error.find("Node_") != std::string::npos);
    CHECK(error.find("bones") != std::string::npos);
    CHECK(r.world().children(r.world().find("hero")).empty());
    const auto sk = load_skeleton("assets/models/anon.glb");
    REQUIRE(sk.ok());
    Json bones = Json::object();
    const std::vector<int>& joints = (*sk)->skins.front().joints;
    for (std::size_t i = 0; i < 3; ++i) bones[(*sk)->nodes[std::size_t(joints[i])].name] = "capsule";
    const Json forced = r.run("ragdoll.create", {{"entity", "hero"}, {"bones", bones}});
    CHECK(forced["bodies"].size() == 3);
    CHECK(forced["joints"].size() == 2);
}

// kPersonModel in other units: every size and position `by` times as big.
std::string person_in_units(double by) {
    Json model = parse_json(kPersonModel, "model").value();
    for (Json& n : model["nodes"])
        for (const char* key : {"size", "position"})
            for (Json& v : n[key]) v = v.get<double>() * by;
    return model.dump();
}

TEST_CASE("ragdoll.create fits characters of any size") {
    // A character modelled in centimetres and scaled down to metres is the same character as the one in metres.
    {
        Rag r(person_in_units(100.0).c_str(), "humanoid");
        r.spawn(r.glb, 0.01);
        const Json got = r.run("ragdoll.create", {{"entity", "hero"}});
        CHECK(got["bodies"].size() == 18);
        CHECK(got["warnings"].empty());
        CHECK(got["totalMass"].get<double>() > 30.0);
        CHECK(got["totalMass"].get<double>() < 200.0);
        drop(r, got, 1.0f);
    }
    // A toy of 2 cm and a giant of 180 m. The toy is under what the solver holds limits at, and the result says so.
    for (const double scale : {0.01, 100.0}) {
        CAPTURE(scale);
        Rag r(kPersonModel, "humanoid");
        r.spawn(r.glb, scale);
        const Json got = r.run("ragdoll.create", {{"entity", "hero"}});
        CHECK(got["bodies"].size() == 18);
        CHECK_FALSE(got["warnings"].empty());
        const double mass = got["totalMass"].get<double>();
        if (scale < 1.0)
            CHECK(mass == doctest::Approx(0.1).epsilon(0.01));
        else
            CHECK(mass > 1e6);
        drop(r, got, float(scale), scale > 1.0);
    }
}
