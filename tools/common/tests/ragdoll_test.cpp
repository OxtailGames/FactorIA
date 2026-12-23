// ragdoll.create (docs/animation/ANIMATION_RAGDOLL.md): the bodies and joints it makes on rig.create characters and on a
// skeleton with the bone names of another program, how they fit, how they fall, and taking them back.
#include <doctest.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <functional>
#include <map>
#include <memory>
#include <optional>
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

// The .glb with its JSON part edited.
void edit_glb(const std::filesystem::path& from, const std::filesystem::path& to,
              const std::function<void(Json&)>& edit) {
    std::string bytes = read_all(from);
    REQUIRE(bytes.size() > 20);
    std::uint32_t jsonLength = 0;
    std::memcpy(&jsonLength, bytes.data() + 12, 4);
    Json doc = parse_json(bytes.substr(20, jsonLength), "glb").value();
    edit(doc);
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

// The .glb with its nodes renamed and every extra of FactorIA's rig taken out: a skeleton of another program.
void rename_bones(const std::filesystem::path& from, const std::filesystem::path& to,
                  const std::function<std::string(const std::string&)>& name) {
    edit_glb(from, to, [&](Json& doc) {
        for (Json& n : doc["nodes"]) {
            if (n.contains("name")) n["name"] = name(n["name"].get<std::string>());
            n.erase("extras");
        }
        for (Json& s : doc["skins"]) s.erase("extras");
    });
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

// The rotation a body was written with: the rest pose, for a character that stands unturned at the origin.
Quat turn_of(World& w, const Json& result, const std::string& bone) {
    const Json* body = body_of(result, bone);
    REQUIRE(body);
    return Quat::from_euler_deg(w.get<Transform>(w.find_by_id((*body)["id"].get<std::string>()))->rotation);
}

// Joint3D.reference of every joint of the ragdoll, by entity name.
std::map<std::string, std::vector<float>> references(World& w, const Json& result) {
    std::map<std::string, std::vector<float>> out;
    for (const Json& j : result["joints"]) {
        const std::string name = j["name"].get<std::string>();
        const Entity e = w.find(name);
        REQUIRE_FALSE(e.is_null());
        const Joint3D& joint = *w.get<Joint3D>(e);
        CHECK_MESSAGE(joint.referenceBody == joint.connected, name);
        out[name] = {joint.reference.begin(), joint.reference.end()};
    }
    return out;
}

// The pose the joints measure from is still the one in `before` (all but the angle itself, the two last numbers).
void check_same_references(const std::map<std::string, std::vector<float>>& before,
                           const std::map<std::string, std::vector<float>>& after) {
    REQUIRE(before.size() == after.size());
    for (const auto& [name, was] : before) {
        const std::vector<float>& is = after.at(name);
        REQUIRE_MESSAGE(was.size() == 18, name);
        REQUIRE_MESSAGE(is.size() == 18, name);
        for (std::size_t i = 0; i < 16; ++i)
            CHECK_MESSAGE(std::fabs(was[i] - is[i]) < 1e-4f, name << " [" << i << "]: " << was[i] << " -> " << is[i]);
    }
}

// Lets the bodies go where they hang, as docs/animation/ANIMATION_RAGDOLL.md does it: switched off, then set_parent
// writes the Transform from the bone.
void release(Rag& r, const Json& result) {
    for (const Json& b : result["bodies"]) {
        r.run("scene.set_component",
              {{"id", b["id"]}, {"component", "BoneAttachment"}, {"fields", {{"enabled", false}}}});
        const Entity e = r.world().find(b["id"].get<std::string>());
        r.run("scene.set_parent", {{"id", b["id"]}, {"parent", r.world().id_of(r.world().parent(e))}});
    }
}

float degrees_between(Vec3 a, Vec3 b) {
    return degrees(std::acos(clamp(dot(normalize(a), normalize(b)), -1.0f, 1.0f)));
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
    for (const auto& [bone, z] :
         {std::pair{"shin_l", -1.0f}, {"shin_r", -1.0f}, {"arm_lower_l", 1.0f}, {"arm_lower_r", 1.0f}}) {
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

TEST_CASE("ragdoll.create gives a pelvis bone with a side no body") {
    for (const char* name : {"DEF-pelvis.L", "DEF-pelvis.R", "pelvis_l", "spinebase_l"}) {
        CAPTURE(std::string(name));
        const NamedBone b = bone_from_name(name);
        CHECK(b.role.empty());
        CHECK(b.helper);
    }
    Json model = parse_json(kPersonModel, "model").value();
    for (const double x : {-0.2, 0.2})
        model["nodes"].push_back({{"op", "box"},
                                  {"size", {0.1, 0.1, 0.1}},
                                  {"position", {x, 0.95, 0}},
                                  {"part", x < 0 ? "half_a" : "half_b"}});
    Rag r(model.dump().c_str(), "humanoid");
    for (const char* part : {"half_a", "half_b"})
        r.ok("rig.add_chain",
             {{"path", "assets/models/c.rig.json"}, {"part", part}, {"from", "root"}, {"segments", 1}});
    // Named as the rig of another program names them: the two halves of the pelvis beside the pelvis itself.
    int halves = 0;
    rename_bones(r.file(r.glb), r.file("assets/models/halves.glb"), [&](const std::string& bone) {
        if (bone.find("half") != std::string::npos) return std::string(halves++ == 0 ? "DEF-pelvis.L" : "DEF-pelvis.R");
        return mixamo(bone);
    });
    REQUIRE(halves == 2);
    r.spawn("assets/models/halves.glb");
    const Json got = r.run("ragdoll.create", {{"entity", "hero"}, {"mass", 75}});
    INFO(got.dump());
    CHECK(got["bodies"].size() == 18);
    CHECK(body_of(got, "DEF-pelvis.L") == nullptr);
    CHECK(body_of(got, "DEF-pelvis.R") == nullptr);
    int roots = 0;
    for (const Json& b : got["bodies"]) roots += b["role"] == "root" ? 1 : 0;
    CHECK(roots == 1);
    CHECK(got["totalMass"].get<double>() == doctest::Approx(75.0).epsilon(0.01));
}

TEST_CASE("ragdoll.create leaves hair without bodies unless asked, and gives it little mass") {
    CHECK(bone_limits(Creature::Chain, "chain").body);
    CHECK(bone_limits(Creature::Chain, "chain").massShare == 1.0f);
    CHECK_FALSE(bone_limits(Creature::Humanoid, "chain").body);
    CHECK(bone_limits(Creature::Humanoid, "chain").massShare < 0.05f);

    Json model = parse_json(kPersonModel, "model").value();
    model["nodes"].push_back(
        {{"op", "box"}, {"size", {0.2, 0.35, 0.05}}, {"position", {0, 1.68, -0.14}}, {"part", "hair"}});
    Rag r(model.dump().c_str(), "humanoid");
    r.ok("rig.add_chain", {{"path", "assets/models/c.rig.json"}, {"part", "hair"}, {"from", "head"}, {"segments", 3}});
    r.spawn(r.glb);

    const Json got = r.run("ragdoll.create", {{"entity", "hero"}, {"mass", 75}, {"dryRun", true}});
    INFO(got.dump());
    CHECK(got["bodies"].size() == 18);
    CHECK(got["skipped"].size() == 3);
    CHECK(got["warnings"].dump().find("chain") != std::string::npos);
    CHECK((*body_of(got, "head"))["mass"].get<double>() > 4.0);

    const Json asked = r.run("ragdoll.create", {{"entity", "hero"}, {"mass", 75}, {"bones", {{"chain", "capsule"}}}});
    INFO(asked.dump());
    CHECK(asked["bodies"].size() == 21);
    CHECK_FALSE(asked.contains("skipped"));
    double hair = 0.0;
    for (const Json& b : asked["bodies"])
        if (b["role"] == "chain") hair += b["mass"].get<double>();
    CHECK(hair > 0.0);
    CHECK(hair < 75.0 * 0.05);
    CHECK((*body_of(asked, "head"))["mass"].get<double>() > 4.0);
}

TEST_CASE("ragdoll.create tells the shoulders and hips of other skeletons apart") {
    auto role = [](const char* name) {
        const NamedBone b = bone_from_name(name);
        return b.role + "/" + b.side;
    };
    CHECK(role("mixamorig:LeftForeArm") == "arm_lower/l");
    CHECK(role("mixamorig:LeftShoulder") == "clavicle/l");
    CHECK(role("mixamorig:Hips") == "root/");
    CHECK(role("Bip01 R Calf") == "shin/r");
    CHECK(role("spine_02") == "spine/");
    CHECK(role("upperarm_r") == "arm_upper/r");
    CHECK(role("lowerleg.L") == "shin/l");
    CHECK(role("L_Hip") == "thigh/l");
    CHECK(role("Pelvis") == "root/");
    // Capitals in a row are one word.
    CHECK(role("DEF-thigh.L") == "thigh/l");
    CHECK(role("ORG-spine_02") == "spine/");
    CHECK(role("LArm") == "arm_upper/l");

    // The names of a body model, and of a depth camera (no collar bones there).
    const std::map<std::string, std::string> collared = {
        {"root", "Pelvis"},         {"spine_1", "Spine1"}, {"spine_2", "Spine2"},      {"spine_3", "Spine3"},
        {"neck", "Neck"},           {"head", "Head"},      {"clavicle_l", "L_Collar"}, {"arm_upper_l", "L_Shoulder"},
        {"arm_lower_l", "L_Elbow"}, {"hand_l", "L_Wrist"}, {"thigh_l", "L_Hip"},       {"shin_l", "L_Knee"},
        {"foot_l", "L_Ankle"},      {"toe_l", "L_Foot"},   {"clavicle_r", "R_Collar"}, {"arm_upper_r", "R_Shoulder"},
        {"arm_lower_r", "R_Elbow"}, {"hand_r", "R_Wrist"}, {"thigh_r", "R_Hip"},       {"shin_r", "R_Knee"},
        {"foot_r", "R_Ankle"},      {"toe_r", "R_Foot"}};
    const std::map<std::string, std::string> camera = {{"root", "SpineBase"},
                                                       {"spine_1", "SpineMid"},
                                                       {"spine_2", "Chest"},
                                                       {"spine_3", "SpineShoulder"},
                                                       {"neck", "Neck"},
                                                       {"head", "Head"},
                                                       {"clavicle_l", "Bone_l"},
                                                       {"arm_upper_l", "ShoulderLeft"},
                                                       {"arm_lower_l", "ElbowLeft"},
                                                       {"hand_l", "WristLeft"},
                                                       {"thigh_l", "HipLeft"},
                                                       {"shin_l", "KneeLeft"},
                                                       {"foot_l", "AnkleLeft"},
                                                       {"toe_l", "FootLeft"},
                                                       {"clavicle_r", "Bone_r"},
                                                       {"arm_upper_r", "ShoulderRight"},
                                                       {"arm_lower_r", "ElbowRight"},
                                                       {"hand_r", "WristRight"},
                                                       {"thigh_r", "HipRight"},
                                                       {"shin_r", "KneeRight"},
                                                       {"foot_r", "AnkleRight"},
                                                       {"toe_r", "FootRight"}};
    Rag r(kPersonModel, "humanoid");
    for (const auto& names : {collared, camera}) {
        const std::string other = "assets/models/" + names.at("root") + ".glb";
        rename_bones(r.file(r.glb), r.file(other), [&](const std::string& bone) {
            const auto it = names.find(bone);
            return it == names.end() ? bone : it->second;
        });
        r.spawn(other);
        const Json got = r.run("ragdoll.create", {{"entity", "hero"}});
        INFO(got.dump());
        CHECK(got["bodies"].size() == 18);
        for (const auto& [from, to] : {std::pair{"arm_upper_l", "arm_upper"},
                                       {"arm_upper_r", "arm_upper"},
                                       {"thigh_l", "thigh"},
                                       {"thigh_r", "thigh"},
                                       {"shin_l", "shin"},
                                       {"foot_r", "foot"}}) {
            const Json* body = body_of(got, names.at(from));
            REQUIRE_MESSAGE(body, names.at(from));
            CHECK((*body)["role"] == to);
        }
        CHECK(body_of(got, names.at("clavicle_l")) == nullptr);
        CHECK(body_of(got, names.at("toe_l")) == nullptr);
        CHECK((*joint_of(got, names.at("arm_upper_l")))["connected"] == "ragdoll_" + names.at("spine_3"));
        CHECK((*joint_of(got, names.at("thigh_l")))["connected"] == "ragdoll_" + names.at("root"));
        r.run("scene.destroy", {{"id", "hero"}});
    }
}

TEST_CASE("ragdoll.create measures the joints from the rest pose, whatever clip the character is in") {
    Rag r(kPersonModel, "humanoid");
    const char* clip = "assets/anims/bent.anim.json";
    r.ok("anim3d.create", {{"path", clip}, {"duration", 1.0}, {"rig", "assets/models/c.rig.json"}});
    const std::map<std::string, std::array<int, 3>> bent = {
        {"shin_l", {90, 0, 0}}, {"shin_r", {90, 0, 0}}, {"arm_lower_l", {0, -90, 0}}, {"arm_lower_r", {0, 90, 0}}};
    for (const auto& [bone, turn] : bent)
        r.ok("anim3d.set_keys",
             {{"path", clip},
              {"bone", bone},
              {"keys", Json::array({{{"t", 0.0}, {"value", turn}}, {{"t", 1.0}, {"value", turn}}})}});

    r.run("scene.spawn",
          {{"name", "hero"},
           {"components", {{"Animator", {{"model", r.glb}, {"clips", {{"bent", clip}}}, {"clip", "bent"}}}}}});
    const Json got = r.run("ragdoll.create", {{"entity", "hero"}});
    const auto written = references(r.world(), got);
    r.engine.step(2);
    release(r, got);
    r.engine.step(1);
    check_same_references(written, references(r.world(), got));
    for (const auto& [bone, turn] : bent) {  // still where the clip left them, and measured from straight
        const Joint3D& j = *r.world().get<Joint3D>(r.world().find("ragdoll_" + bone));
        CHECK_MESSAGE(j.angle > 75.0f, bone << ": " << j.angle);
        CHECK_MESSAGE(j.angle < 105.0f, bone << ": " << j.angle);
    }
}

TEST_CASE("ragdoll.create lets the arms hang, drawn out or down, and keeps what it measured from") {
    Json model = parse_json(kPersonModel, "model").value();
    for (Json& n : model["nodes"]) {
        const std::string part = n["part"].get<std::string>();
        if (part != "arm_l" && part != "arm_r") continue;
        const double side = part == "arm_l" ? 1.0 : -1.0;
        n["position"] = {0.447 * side, 1.253, 0.0};
        n["rotation"] = {0.0, 0.0, -45.0 * side};
    }
    const std::string drawn[2] = {kPersonModel, model.dump()};  // arms out, arms down
    std::map<std::string, std::array<Vec3, 2>> centres;
    for (int pose = 0; pose < 2; ++pose) {
        CAPTURE(pose);
        // One engine at a time: the last one made is the one that resolves asset paths.
        const auto r = std::make_unique<Rag>(drawn[pose].c_str(), "humanoid");
        r->spawn(r->glb);
        const Json got = r->run("ragdoll.create", {{"entity", "hero"}});
        INFO(got.dump());
        const auto written = references(r->world(), got);
        for (const auto& [bone, side] : {std::pair{"arm_upper_l", 1.0f}, {"arm_upper_r", -1.0f}}) {
            const std::vector<float>& ref = written.at(std::string("ragdoll_") + bone);
            const Quat q{ref[12], ref[13], ref[14], ref[15]};
            const Quat trunk = turn_of(r->world(), got, "spine_3"), arm = turn_of(r->world(), got, bone);
            const Vec3 rest = arm.rotate({0, 1, 0}), centre = trunk.rotate(q.rotate({0, 1, 0}));
            const Vec3 hanging = normalize(Vec3{0.05f * side, -1.0f, 0.0f});
            const float range = (*joint_of(got, bone))["swingLimit"].get<float>();
            if (pose == 1)
                CHECK_MESSAGE(rest.y < -0.4f, "the A pose was not read: " << rest.y);
            else
                CHECK(std::fabs(rest.y) < 0.2f);
            CHECK(degrees_between(centre, hanging) < range - 15.0f);
            CHECK(degrees_between(centre, rest) < range - 10.0f);
            // The twist of the arm once it has dropped along the shortest way.
            const Vec3 axis = cross(rest, hanging);
            const Quat dropped = Quat::axis_angle_deg(axis, degrees_between(rest, hanging)) * arm;
            const Quat from = q.conjugate() * (trunk.conjugate() * dropped);
            const float twist = degrees(2.0f * std::atan2(std::fabs(from.y), std::fabs(from.w)));
            CHECK_MESSAGE(twist < (*joint_of(got, bone))["twistUpperLimit"].get<float>() - 5.0f, bone << " " << twist);
            centres[bone][std::size_t(pose)] = centre;
        }
        // Simulated, saved, loaded and simulated again, the joints measure from the same pose.
        r->engine.step(2);
        check_same_references(written, references(r->world(), got));
        r->run("scene.save", {{"path", "scenes/rag.scene.json"}});
        r->run("scene.load", {{"path", "scenes/rag.scene.json"}});
        r->engine.step(2);
        check_same_references(written, references(r->world(), got));
    }
    for (const auto& [bone, c] : centres) CHECK_MESSAGE(degrees_between(c[0], c[1]) < 6.0f, bone);

    for (const double scale : {0.01, 100.0}) {
        CAPTURE(scale);
        Rag r(kPersonModel, "humanoid");
        r.spawn(r.glb, scale);
        const Json got = r.run("ragdoll.create", {{"entity", "hero"}});
        const auto written = references(r.world(), got);
        r.engine.step(2);
        check_same_references(written, references(r.world(), got));
    }
}

TEST_CASE("ragdoll.create replace keeps what hangs from a body") {
    Rag r(kPersonModel, "humanoid");
    r.spawn(r.glb);
    r.run("ragdoll.create", {{"entity", "hero"}});
    const Json torch =
        r.run("scene.spawn",
              {{"name", "torch"},
               {"parent", "ragdoll_hand_r"},
               {"components", {{"Transform", {{"position", {0.05, 0.1, 0.02}}, {"rotation", {10, 20, 30}}}}}}});
    r.engine.step(1);
    const std::string one = r.saved();
    auto pose = [&] { return r.world().world_matrix(r.world().find("torch")); };
    const Mat4 was = pose();
    auto check_still = [&] {
        for (const Vec3 p : {Vec3{0, 0, 0}, Vec3{1, 0, 0}, Vec3{0, 1, 0}})
            CHECK(length(pose().transform_point(p) - was.transform_point(p)) < 1e-3f);
    };

    for (const bool hands : {true, false}) {
        CAPTURE(hands);
        Json args = {{"entity", "hero"}, {"replace", true}};
        if (!hands) args["bones"] = {{"hand", "skip"}};
        const Json got = r.run("ragdoll.create", args);
        const Entity parent = r.world().find(hands ? "ragdoll_hand_r" : "hero");
        REQUIRE(got["kept"].size() == 1);
        CHECK(got["kept"][0]["id"] == torch["id"]);
        CHECK(got["kept"][0]["parent"] == r.world().id_of(parent));
        CHECK(r.world().parent(r.world().find("torch")) == parent);
        check_still();
        r.engine.step(1);
        check_still();
        for (const Json& line : got["undo"]) r.run(line["command"].get<std::string>(), line["args"]);
        CHECK(r.saved() == one);
    }
}

TEST_CASE("ragdoll.create replace names the new bodies wherever the old ones were named") {
    Rag r(kPersonModel, "humanoid");
    r.spawn(r.glb);
    r.run("ragdoll.create", {{"entity", "hero"}});
    // A lantern tied to a hand, a rope tied to a foot and a joint the user put on a body.
    auto id_of = [&](const char* name) { return r.world().id_of(r.world().find(name)); };
    auto tie = [&](const char* name, const char* body) {
        const std::string to = id_of(body);
        r.run("scene.spawn", {{"name", name},
                              {"components",
                               {{"Transform", {{"position", {1.0, 1.0, 0.0}}}},
                                {"RigidBody3D", {{"type", "dynamic"}}},
                                {"Collider3D", {{"shape", "sphere"}, {"radius", 0.1}}},
                                {"Joint3D", {{"type", "ball"}, {"connected", to}, {"referenceBody", to}}}}}});
    };
    tie("lantern", "ragdoll_hand_r");
    tie("rope", "ragdoll_foot_l");
    r.run("scene.spawn",
          {{"name", "post"},
           {"components",
            {{"RigidBody3D", {{"type", "static"}}}, {"Collider3D", {{"shape", "sphere"}, {"radius", 0.1}}}}}});
    r.run("scene.set_component",
          {{"id", "ragdoll_root"}, {"component", "Joint3D"}, {"fields", {{"connected", id_of("post")}}}});
    const std::string one = r.saved();
    auto joint = [&](const char* id) { return r.world().get<Joint3D>(r.world().find(id)); };
    for (const bool hands : {true, false}) {
        CAPTURE(hands);
        Json args = {{"entity", "hero"}, {"replace", true}};
        if (!hands) args["bones"] = {{"hand", "skip"}};
        const Json got = r.run("ragdoll.create", args);
        INFO(got.dump());
        const std::string warnings = got["warnings"].dump();
        CHECK(warnings.find("'post'") != std::string::npos);
        CHECK(joint("rope")->connected == r.world().find("ragdoll_foot_l"));
        CHECK(joint("rope")->referenceBody == r.world().find("ragdoll_foot_l"));
        CHECK(r.world().alive(joint("rope")->connected));
        if (hands)
            CHECK(joint("lantern")->connected == r.world().find("ragdoll_hand_r"));
        else
            CHECK(warnings.find("lantern") != std::string::npos);
        for (const Json& line : got["undo"]) r.run(line["command"].get<std::string>(), line["args"]);
        CHECK(r.saved() == one);
    }
}

TEST_CASE("ragdoll.create that fails half way leaves the scene as it was") {
    Rag r(kPersonModel, "humanoid");
    r.spawn(r.glb);
    int spawns = 0;
    auto refuse_the_fifth = std::make_shared<CommandInterceptor>();
    refuse_the_fifth->wants = [](std::string_view name) { return name == "scene.spawn"; };
    refuse_the_fifth->before = [&](std::string_view, Json&) -> std::optional<CommandResult> {
        if (++spawns != 5) return std::nullopt;
        CommandResult refused;
        refused.error = {{"code", "failed"}, {"message", "refused by the test"}};
        return refused;
    };
    auto fails = [&](const Json& args) {
        spawns = 0;
        r.engine.commands().set_interceptor(refuse_the_fifth);
        CHECK(r.refusal(args).find("refused by the test") != std::string::npos);
        r.engine.commands().set_interceptor(nullptr);
    };
    const std::string bare = r.saved();
    fails({{"entity", "hero"}});
    CHECK(r.saved() == bare);

    r.run("ragdoll.create", {{"entity", "hero"}});
    r.run("scene.spawn", {{"name", "torch"},
                          {"parent", "ragdoll_hand_r"},
                          {"components", {{"Transform", {{"position", {0.05, 0.1, 0.02}}}}}}});
    const std::string one = r.saved();
    fails({{"entity", "hero"}, {"replace", true}});
    CHECK(r.saved() == one);
}

TEST_CASE("ragdoll.create refuses bones no attachment can follow and mirrored characters") {
    Rag r(kPersonModel, "humanoid");
    rename_bones(r.file(r.glb), r.file("assets/models/twins.glb"), [](const std::string& bone) {
        return bone == "spine_1" || bone == "spine_2" ? std::string("spine") : bone;
    });
    r.spawn("assets/models/twins.glb");
    const std::string twins = r.refusal({{"entity", "hero"}});
    CHECK(twins.find("another node") != std::string::npos);
    CHECK(twins.find("spine") != std::string::npos);
    CHECK(r.world().children(r.world().find("hero")).empty());

    r.run("scene.spawn", {{"name", "back"},
                          {"components", {{"Transform", {{"scale", {-1, 1, 1}}}}, {"Animator", {{"model", r.glb}}}}}});
    CHECK(r.refusal({{"entity", "back"}}).find("mirrored") != std::string::npos);

    // A mirrored bone inside the model: its body is not mirrored, and stays put when the attachment places it.
    edit_glb(r.file(r.glb), r.file("assets/models/mirrored.glb"), [](Json& doc) {
        for (Json& n : doc["nodes"])
            if (n.value("name", std::string()) == "neck") n["scale"] = {-1, 1, 1};
    });
    r.run("scene.spawn", {{"name", "odd"}, {"components", {{"Animator", {{"model", "assets/models/mirrored.glb"}}}}}});
    const Json got = r.run("ragdoll.create", {{"entity", "odd"}});
    for (const char* bone : {"neck", "head"}) {
        CAPTURE(bone);
        const Entity e = r.world().find_by_id((*body_of(got, bone))["id"].get<std::string>());
        CHECK(r.world().get<BoneAttachment>(e)->scale.z == -1.0f);
        const Mat4 written = r.world().world_matrix(e);
        r.engine.step(1);
        const Mat4 placed = r.world().world_matrix(e);
        for (const Vec3 axis : {Vec3{1, 0, 0}, Vec3{0, 1, 0}, Vec3{0, 0, 1}})
            CHECK(dot(normalize(placed.transform_dir(axis)), normalize(written.transform_dir(axis))) > 0.999f);
        CHECK(length(placed.transform_point({}) - written.transform_point({})) < 1e-3f);
    }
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
