// vehicle.create and vehicle.apply_preset (tools/authoring/src/vehicle_commands.cpp) on models built here: wheels found
// by name and by shape, the split files, the entity tree and its undo, and the numbers of every preset and feel.
#include <doctest.h>

#include <algorithm>
#include <array>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <iterator>
#include <map>
#include <optional>
#include <set>
#include <string>
#include <vector>

#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/json.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/vehicle_presets.h"
#include "fa/scene/hover.h"
#include "fa/scene/tracks.h"
#include "fa/scene/aircraft.h"
#include "fa/scene/vehicle.h"
#include "fa/scene/world.h"
#include "vehicle_fit.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

constexpr float kTurn = 6.28318530718f;

struct TempProject {
    stdfs::path dir;
    TempProject() {
        dir = fs::make_temp_dir("fa_vehicle_test").value();
        std::ofstream(dir / "factoria.json", std::ios::binary) << R"({
  "format": "factoria.project/1", "name": "Vehicle Test", "id": "com.example.vehicle",
  "display": { "width": 320, "height": 180 }, "physics": { "fixedHz": 60 }
})";
    }
    ~TempProject() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    bool has(const std::string& rel) const { return stdfs::exists(dir / rel); }
    void write(const std::string& rel, const std::string& bytes) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << bytes;
    }
};

struct Fixture {
    TempProject p;
    Engine e;
    Fixture() {
        EngineConfig c;
        c.projectDir = p.dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        std::string err;
        REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    }
    CommandResult call(const std::string& name, const Json& args) { return e.commands().call(name, args); }
    Json ok(const std::string& name, const Json& args) {
        auto r = call(name, args);
        REQUIRE_MESSAGE(r.ok, name << ": " << r.error.dump());
        return r.result;
    }
    std::string err(const std::string& name, const Json& args) {
        auto r = call(name, args);
        REQUIRE_FALSE_MESSAGE(r.ok, name);
        return r.error.dump();
    }
    void undo(const Json& result) {
        REQUIRE(result.contains("undo"));
        for (const Json& c : result["undo"]) ok(c["command"].get<std::string>(), c["args"]);
    }
    World& world() { return e.world(); }
    Entity find(const std::string& id) {
        const Entity found = world().find_by_id(id);
        REQUIRE_MESSAGE(!found.is_null(), id);
        return found;
    }
    Entity child(Entity of, const std::string& name) {
        for (Entity c : world().children(of))
            if (world().info(c).name == name) return c;
        FAIL("no child " << name);
        return kNullEntity;
    }
    Vec3 at(Entity en) { return world().world_position(en); }
    std::size_t entities() { return world().entities().size(); }
};

std::string base64(const std::vector<std::uint8_t>& d) {
    static const char* t = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
    std::string out;
    for (std::size_t i = 0; i < d.size(); i += 3) {
        const std::uint32_t v = (std::uint32_t(d[i]) << 16) | (i + 1 < d.size() ? std::uint32_t(d[i + 1]) << 8 : 0) |
                                (i + 2 < d.size() ? d[i + 2] : 0);
        out += t[(v >> 18) & 63];
        out += t[(v >> 12) & 63];
        out += i + 1 < d.size() ? t[(v >> 6) & 63] : '=';
        out += i + 2 < d.size() ? t[v & 63] : '=';
    }
    return out;
}

// One node of a test model: a box of `size` or a wheel (a 16-sided cylinder along x) of the same, at `at`.
struct Node {
    std::string name;
    bool round = false;
    Vec3 at{}, size{1, 1, 1};
    int parent = -1;
};

std::string gltf(const std::vector<Node>& nodes, Vec3 unit = {1, 1, 1}) {
    std::vector<std::uint8_t> buf;
    auto put = [&](const void* data, std::size_t n) {
        const auto* b = static_cast<const std::uint8_t*>(data);
        buf.insert(buf.end(), b, b + n);
    };
    std::vector<float> pos;
    std::vector<std::uint16_t> idx;
    // the box: 8 corners
    for (int i = 0; i < 8; ++i)
        pos.insert(pos.end(), {(i & 1) ? 0.5f : -0.5f, (i & 2) ? 0.5f : -0.5f, (i & 4) ? 0.5f : -0.5f});
    idx = {0, 2, 3, 0, 3, 1, 4, 5, 7, 4, 7, 6, 0, 1, 5, 0, 5, 4, 2, 6, 7, 2, 7, 3, 0, 4, 6, 0, 6, 2, 1, 3, 7, 1, 7, 5};
    const std::size_t boxVerts = 8, boxIdx = idx.size();
    for (int side = 0; side < 2; ++side)
        for (int k = 0; k < 16; ++k)
            pos.insert(pos.end(), {side ? 0.5f : -0.5f, 0.5f * std::cos(kTurn * float(k) / 16.0f),
                                   0.5f * std::sin(kTurn * float(k) / 16.0f)});
    for (std::uint16_t k = 0; k < 16; ++k) {
        const std::uint16_t n = std::uint16_t((k + 1) % 16), a = k, b = n, c = std::uint16_t(16 + n),
                            d = std::uint16_t(16 + k);
        idx.insert(idx.end(), {a, b, c, a, c, d});
    }
    for (std::uint16_t k = 1; k < 15; ++k) {
        idx.insert(idx.end(), {0, std::uint16_t(k + 1), k});
        idx.insert(idx.end(), {16, std::uint16_t(16 + k), std::uint16_t(17 + k)});
    }
    const std::size_t wheelVerts = 32, wheelIdx = idx.size() - boxIdx;
    put(pos.data(), pos.size() * sizeof(float));
    const std::size_t indexStart = buf.size();
    put(idx.data(), idx.size() * sizeof(std::uint16_t));

    Json list = Json::array(), roots = Json::array();
    for (std::size_t i = 0; i < nodes.size(); ++i) {
        const Node& n = nodes[i];
        Json j = {{"name", n.name}, {"translation", {n.at.x * unit.x, n.at.y * unit.y, n.at.z * unit.z}}};
        if (n.size.x > 0.0f) {
            j["mesh"] = n.round ? 1 : 0;
            j["scale"] = {n.size.x * unit.x, n.size.y * unit.y, n.size.z * unit.z};
        }
        list.push_back(j);
        if (n.parent < 0) roots.push_back(i);
    }
    for (std::size_t i = 0; i < nodes.size(); ++i)
        if (nodes[i].parent >= 0) list[std::size_t(nodes[i].parent)]["children"].push_back(i);
    auto mesh = [](int position, int indices, int material) {
        const Json primitive = {{"attributes", {{"POSITION", position}}}, {"indices", indices}, {"material", material}};
        return Json::object({{"primitives", Json::array({primitive})}});
    };
    const Json doc = {
        {"asset", {{"version", "2.0"}}},
        {"scene", 0},
        {"scenes", {{{"nodes", roots}}}},
        {"nodes", list},
        {"meshes", Json::array({mesh(0, 1, 0), mesh(2, 3, 1)})},
        {"materials",
         {{{"name", "paint"}, {"pbrMetallicRoughness", {{"baseColorFactor", {1, 0, 0, 1}}}}},
          {{"name", "rubber"}, {"pbrMetallicRoughness", {{"baseColorFactor", {0, 0, 0, 1}}}}}}},
        {"accessors",
         {{{"bufferView", 0},
           {"componentType", 5126},
           {"count", boxVerts},
           {"type", "VEC3"},
           {"min", {-0.5, -0.5, -0.5}},
           {"max", {0.5, 0.5, 0.5}}},
          {{"bufferView", 1}, {"componentType", 5123}, {"count", boxIdx}, {"type", "SCALAR"}},
          {{"bufferView", 0},
           {"byteOffset", boxVerts * 12},
           {"componentType", 5126},
           {"count", wheelVerts},
           {"type", "VEC3"},
           {"min", {-0.5, -0.5, -0.5}},
           {"max", {0.5, 0.5, 0.5}}},
          {{"bufferView", 1},
           {"byteOffset", boxIdx * 2},
           {"componentType", 5123},
           {"count", wheelIdx},
           {"type", "SCALAR"}}}},
        {"bufferViews",
         {{{"buffer", 0}, {"byteOffset", 0}, {"byteLength", indexStart}, {"byteStride", 12}},
          {{"buffer", 0}, {"byteOffset", indexStart}, {"byteLength", buf.size() - indexStart}}}},
        {"buffers", {{{"byteLength", buf.size()}, {"uri", "data:application/octet-stream;base64," + base64(buf)}}}}};
    return doc.dump();
}

// A car in the glTF convention (front +z, so its left is +x): a body and four wheels of radius 0.3.
std::vector<Node> car(const std::array<const char*, 4>& names = {"wheel_FL", "wheel_FR", "wheel_RL", "wheel_RR"}) {
    return {{"body", false, {0, 0.75f, 0}, {1.7f, 0.9f, 4.0f}},
            {names[0], true, {0.75f, 0.3f, 1.3f}, {0.2f, 0.6f, 0.6f}},
            {names[1], true, {-0.75f, 0.3f, 1.3f}, {0.2f, 0.6f, 0.6f}},
            {names[2], true, {0.75f, 0.3f, -1.3f}, {0.2f, 0.6f, 0.6f}},
            {names[3], true, {-0.75f, 0.3f, -1.3f}, {0.2f, 0.6f, 0.6f}}};
}

std::vector<std::string> names_of(const Json& wheels) {
    std::vector<std::string> out;
    for (const Json& w : wheels) out.push_back(w["name"].get<std::string>());
    return out;
}

Vec3 vec(const Json& j) { return {j[0].get<float>(), j[1].get<float>(), j[2].get<float>()}; }

}  // namespace

TEST_CASE("vehicle.create: words of part names in several languages") {
    using namespace vehicle_fit;
    for (const char* n : {"wheel_FL", "Wheel.001", "tyre-front-left", "TireRR", "FrontLeftWheel", "Rueda_Delantera_Izq",
                          "llanta trasera", "roue avant gauche", "Pneu_AR", "ruota_posteriore", "roda dianteira",
                          "Rad_VL", "Vorderrad", "whl_01", "\xE5\xB7\xA6\xE5\x89\x8D\xE8\xBD\xAE"}) {
        CHECK_MESSAGE(says_wheel(n), n);
        CHECK_MESSAGE(!says_not_a_wheel(n), n);
    }
    for (const char* n : {"body", "radiator", "hood", "Cylinder.003", "gradient"}) CHECK_MESSAGE(!says_wheel(n), n);
    for (const char* n : {"SteeringWheel", "steering_wheel", "volante", "Lenkrad", "spare_wheel", "SpareTire",
                          "rueda de repuesto", "roue de secours", "wheel_arch_FL", "flywheel", "Ersatzrad"})
        CHECK_MESSAGE(says_not_a_wheel(n), n);
    CHECK(says_caliper("BrakeCaliper_FL"));
    for (const char* n : {"wheel_FL", "wheel_fr", "FrontLeftWheel", "rueda_delantera", "roue avant", "Vorderrad",
                          "ruota anteriore", "roda dianteira", "Rad_VL"})
        CHECK_MESSAGE(says_front_or_rear(n) == 1, n);
    for (const char* n : {"wheel_RL", "wheel_rr", "RearRightWheel", "rueda_trasera", "roue arriere", "Hinterrad",
                          "ruota posteriore", "roda traseira", "Rad_HL"})
        CHECK_MESSAGE(says_front_or_rear(n) == -1, n);
    for (const char* n : {"wheel", "wheel.001", "body"}) CHECK_MESSAGE(says_front_or_rear(n) == 0, n);
}

TEST_CASE("vehicle.create splits a model into a body and four wheels, and undo takes it back") {
    Fixture f;
    f.p.write("assets/car.gltf", gltf(car()));
    const std::size_t before = f.entities();

    const Json dry = f.ok("vehicle.create", {{"model", "assets/car.gltf"}, {"dryRun", true}});
    CHECK(dry["mode"] == "model");
    CHECK(dry["forward"] == "+z");
    CHECK(dry["wheels"].size() == 4);
    CHECK(dry["files"].size() == 5);
    CHECK_FALSE(dry.contains("undo"));
    CHECK(f.entities() == before);
    CHECK_FALSE(f.p.has("assets/vehicles/car/body.glb"));
    CHECK_FALSE(f.p.has("assets.json"));

    const Json r = f.ok("vehicle.create", {{"model", "assets/car.gltf"}, {"position", {0, 0, 10}}});
    CHECK(names_of(r["wheels"]) == std::vector<std::string>{"wheel_fl", "wheel_fr", "wheel_rl", "wheel_rr"});
    CHECK(r["warnings"].empty());
    CHECK(r["wheelbase"].get<double>() == doctest::Approx(2.6));
    CHECK(r["track"].get<double>() == doctest::Approx(1.5));
    for (const char* n : {"body", "wheel_fl", "wheel_fr", "wheel_rl", "wheel_rr"})
        CHECK(f.p.has("assets/vehicles/car/" + std::string(n) + ".glb"));
    CHECK(f.p.has("assets.json"));

    const std::string id = r["entity"];
    const Entity root = f.find(id);
    const Vehicle* v = f.world().get<Vehicle>(root);
    REQUIRE(v);
    CHECK(v->drive == DriveLayout::Front);
    CHECK(v->setup["preset"] == "cityCar");
    CHECK(v->setup["feel"] == "balanced");
    CHECK(v->setup["source"] == "assets/car.gltf");
    const RigidBody3D* rb = f.world().get<RigidBody3D>(root);
    REQUIRE(rb);
    CHECK(rb->type == BodyType::Dynamic);
    CHECK(rb->mass > 500.0f);

    // It faces -z: the front left wheel is at -x, -z, on the ground at the position asked for.
    const Entity fl = f.child(root, "wheel_fl");
    CHECK(f.at(fl).x == doctest::Approx(-0.75));
    CHECK(f.at(fl).y == doctest::Approx(0.3));
    CHECK(f.at(fl).z == doctest::Approx(10 - 1.3));
    const Wheel* w = f.world().get<Wheel>(fl);
    REQUIRE(w);
    CHECK(w->radius == doctest::Approx(0.3));
    CHECK(w->width == doctest::Approx(0.2));
    const Entity visual = f.child(root, "wheel_fl_visual");
    CHECK(w->visual == visual);
    CHECK(f.at(visual).x == doctest::Approx(f.at(fl).x));
    REQUIRE(f.world().get<MeshRenderer>(visual));
    CHECK(f.world().get<MeshRenderer>(visual)->mesh == "assets/vehicles/car/wheel_fl.glb");
    CHECK(f.world().get<MeshRenderer>(f.child(root, "body"))->mesh == "assets/vehicles/car/body.glb");
    CHECK_FALSE(f.world().get<MeshRenderer>(root));

    // The collider is above the hubs and no wider than the outer faces of the wheels.
    const Collider3D* c = f.world().get<Collider3D>(root);
    REQUIRE(c);
    CHECK(c->offset.y - c->size.y * 0.5f > 0.2f);
    CHECK(c->size.x <= 1.7001f);
    // The box is as long as the body, and the centre of mass is lower than its middle and towards the engine.
    CHECK(c->size.z == doctest::Approx(4.0));
    CHECK(c->offset.z == doctest::Approx(0.0));
    CHECK(rb->centerOfMass.x == doctest::Approx(0.0));
    CHECK(rb->centerOfMass.y < -0.05f);
    CHECK(rb->centerOfMass.z == doctest::Approx(-0.26));

    f.undo(r);
    CHECK(f.entities() == before);
}

TEST_CASE("vehicle.create on an entity that shows the model keeps how it looks, and replace makes the same again") {
    Fixture f;
    f.p.write("assets/car.gltf", gltf(car()));
    f.ok("scene.spawn",
         {{"id", "car"},
          {"name", "car"},
          {"components", {{"Transform", {{"position", {3, 0, 0}}}}, {"MeshRenderer", {{"mesh", "assets/car.gltf"}}}}}});
    f.ok("scene.spawn", {{"id", "lamp"},
                         {"name", "lamp"},
                         {"parent", "car"},
                         {"components", {{"Transform", {{"position", {0, 1, 2}}}}}}});
    const Json before = f.ok("scene.get_entity", {{"id", "car"}})["components"];
    const Vec3 lamp = f.at(f.find("lamp"));

    const Json first = f.ok("vehicle.create", {{"entity", "car"}, {"preset", "sportsCar"}});
    const Entity root = f.find("car");
    CHECK(f.world().get<Transform>(root)->rotation.y == doctest::Approx(180));
    CHECK(f.at(f.find("lamp")).z == doctest::Approx(lamp.z));
    // The front of the model was at +z of the world and still is.
    CHECK(f.at(f.child(root, "wheel_fl")).z == doctest::Approx(1.3));
    CHECK(f.at(f.child(root, "wheel_fl")).x == doctest::Approx(3.75));
    const std::size_t made = f.entities();

    CHECK(f.err("vehicle.create", {{"entity", "car"}}).find("replace") != std::string::npos);
    const Json again = f.ok("vehicle.create", {{"entity", "car"}, {"preset", "sportsCar"}, {"replace", true}});
    CHECK(f.entities() == made);
    CHECK(f.world().get<Transform>(root)->rotation.y == doctest::Approx(180));
    CHECK(f.at(f.find("lamp")).z == doctest::Approx(lamp.z));
    CHECK(f.at(f.child(root, "wheel_fl")).z == doctest::Approx(1.3));
    CHECK(again["mass"] == first["mass"]);

    f.undo(again);
    CHECK(f.entities() == made);
    CHECK(f.at(f.child(root, "wheel_fl")).z == doctest::Approx(1.3));
    f.undo(first);
    CHECK(f.entities() == made - 9);  // a body, four wheels and four visuals
    const Json after = f.ok("scene.get_entity", {{"id", "car"}})["components"];
    CHECK(after == before);
    CHECK(f.at(f.find("lamp")).z == doctest::Approx(lamp.z));
}

TEST_CASE("vehicle.create leaves a spare and a steering wheel alone, and finds unnamed wheels by their shape") {
    Fixture f;
    auto named = car();
    named.push_back({"spare_wheel", true, {0, 0.9f, -2.1f}, {0.2f, 0.6f, 0.6f}});
    named.push_back({"SteeringWheel", true, {0.35f, 1.0f, 0.5f}, {0.05f, 0.36f, 0.36f}});
    f.p.write("assets/jeep.gltf", gltf(named));
    const Json r = f.ok("vehicle.create", {{"model", "assets/jeep.gltf"}, {"dryRun", true}});
    CHECK(r["wheels"].size() == 4);
    std::set<std::string> ignored;
    for (const Json& i : r["ignored"]) ignored.insert(i["name"].get<std::string>());
    CHECK(ignored.count("spare_wheel") == 1);
    CHECK(ignored.count("SteeringWheel") == 1);

    auto plain = car({"Cylinder", "Cylinder.001", "Cylinder.002", "Cylinder.003"});
    plain.push_back({"Cylinder.004", true, {0, 1.3f, -1.9f}, {0.2f, 0.6f, 0.6f}});  // a spare on the roof
    plain.push_back({"headlight_l", false, {0.6f, 0.7f, 2.0f}, {0.3f, 0.2f, 0.05f}});
    f.p.write("assets/plain.gltf", gltf(plain));
    const Json s = f.ok("vehicle.create", {{"model", "assets/plain.gltf"}, {"dryRun", true}});
    CHECK(s["wheels"].size() == 4);
    CHECK(s["forward"] == "+z");  // told by the headlight
    CHECK(s["wheels"][0]["radius"].get<double>() == doctest::Approx(0.3));
    CHECK(s["ignored"].size() == 1);
}

TEST_CASE("vehicle.create reads a model in centimetres that faces +x, under a parent node") {
    Fixture f;
    // Front +x, so its left is -z. Everything in centimetres under one node.
    std::vector<Node> nodes = {{"Rig", false, {0, 0, 0}, {0, 0, 0}}};
    nodes.push_back({"chassis", false, {0, 75, 0}, {400, 90, 170}, 0});
    const std::array<std::pair<const char*, Vec3>, 4> wheels = {{{"rueda_delantera_izq", {130, 30, -75}},
                                                                 {"rueda_delantera_der", {130, 30, 75}},
                                                                 {"rueda_trasera_izq", {-130, 30, -75}},
                                                                 {"rueda_trasera_der", {-130, 30, 75}}}};
    for (const auto& [name, at] : wheels) {
        nodes.push_back({name, false, at, {0, 0, 0}, 0});  // a group with the cylinder turned to lie along z
        nodes.push_back({"mesh", false, {0, 0, 0}, {60, 60, 20}, int(nodes.size()) - 1});
    }
    // A 16-sided cylinder lies along x: turn it by swapping the scale of the mesh node with a rotation.
    std::string model = gltf(nodes);
    Json doc = parse_json(model).value();
    for (Json& n : doc["nodes"])
        if (n["name"] == "mesh") {
            n["mesh"] = 1;
            n["scale"] = {20, 60, 60};
            n["rotation"] = {0, std::sqrt(0.5), 0, std::sqrt(0.5)};
        }
    f.p.write("assets/cm.gltf", doc.dump());
    const std::string e = f.err("vehicle.create", {{"model", "assets/cm.gltf"}});
    CHECK(e.find("\\\"scale\\\": 0.01") != std::string::npos);

    const Json r = f.ok("vehicle.create", {{"model", "assets/cm.gltf"}, {"scale", 0.01}});
    CHECK(r["forward"] == "+x");
    CHECK(r["warnings"].empty());
    REQUIRE(r["wheels"].size() == 4);
    CHECK(names_of(r["wheels"]) == std::vector<std::string>{"wheel_fl", "wheel_fr", "wheel_rl", "wheel_rr"});
    CHECK(r["wheels"][0]["from"][0] == "rueda_delantera_izq");
    CHECK(vec(r["wheels"][0]["position"]).x == doctest::Approx(-0.75));
    CHECK(vec(r["wheels"][0]["position"]).z == doctest::Approx(-1.3));
    CHECK(r["wheels"][0]["radius"].get<double>() == doctest::Approx(0.3));
}

TEST_CASE("vehicle.create with three axles and with two wheels") {
    Fixture f;
    std::vector<Node> lorry = {{"cab", false, {0, 2.0f, 0}, {2.4f, 2.4f, 7.5f}}};
    int i = 0;
    for (float z : {2.7f, -1.35f, -2.65f})
        for (float x : {1.0f, -1.0f})
            lorry.push_back({"wheel" + std::to_string(++i), true, {x, 0.5f, z}, {0.4f, 1.0f, 1.0f}});
    f.p.write("assets/lorry.gltf", gltf(lorry));
    const Json r = f.ok("vehicle.create", {{"model", "assets/lorry.gltf"}, {"preset", "lorry"}, {"forward", "+z"}});
    CHECK(names_of(r["wheels"]) ==
          std::vector<std::string>{"wheel_a1l", "wheel_a1r", "wheel_a2l", "wheel_a2r", "wheel_a3l", "wheel_a3r"});
    CHECK(r["wheels"][0]["steered"] == true);
    CHECK(r["wheels"][0]["driven"] == false);
    CHECK(r["wheels"][2]["driven"] == true);
    CHECK(r["wheels"][4]["driven"] == true);
    CHECK(r["warnings"].empty());
    f.child(f.find(r["entity"]), "hitch");

    std::vector<Node> bike = {{"frame", false, {0, 0.7f, 0}, {0.3f, 0.6f, 1.5f}},
                              {"wheel_front", true, {0, 0.31f, 0.72f}, {0.12f, 0.62f, 0.62f}},
                              {"wheel_rear", true, {0, 0.31f, -0.72f}, {0.18f, 0.62f, 0.62f}}};
    f.p.write("assets/bike.gltf", gltf(bike));
    const Json b = f.ok("vehicle.create", {{"model", "assets/bike.gltf"}, {"preset", "motorbike"}});
    CHECK(names_of(b["wheels"]) == std::vector<std::string>{"wheel_f", "wheel_r"});
    CHECK(b["wheels"][0]["side"] == 0);
    CHECK(b["wheels"][1]["driven"] == true);
    CHECK(b["track"] == 0.0);
    CHECK(b["warnings"].empty());
}

TEST_CASE("vehicle.create from the child entities of a car: pivots, undo and replace") {
    Fixture f;
    f.ok("scene.spawn", {{"id", "car"}, {"name", "car"}, {"components", {{"Transform", Json::object()}}}});
    f.ok("scene.spawn", {{"id", "hull"},
                         {"name", "hull"},
                         {"parent", "car"},
                         {"components",
                          {{"Transform", {{"position", {0, 0.75, 0}}, {"scale", {1.7, 0.9, 4}}}},
                           {"MeshRenderer", {{"mesh", "cube"}}}}}});
    int i = 0;
    for (const Vec3 at :
         {Vec3{-0.75f, 0.3f, -1.3f}, Vec3{0.75f, 0.3f, -1.3f}, Vec3{-0.75f, 0.3f, 1.3f}, Vec3{0.75f, 0.3f, 1.3f}}) {
        const std::string id = "w" + std::to_string(++i);
        f.ok("scene.spawn",
             {{"id", id},
              {"name", id},
              {"parent", "car"},
              {"components",
               {{"Transform", {{"position", {at.x, at.y, at.z}}, {"rotation", {0, 0, 90}}, {"scale", {0.6, 0.2, 0.6}}}},
                {"MeshRenderer", {{"mesh", "cylinder"}}}}}});
    }
    const std::size_t before = f.entities();
    const Json transform = f.ok("scene.get_entity", {{"id", "w1"}})["components"]["Transform"];

    const Json r = f.ok("vehicle.create", {{"entity", "car"}, {"preset", "offRoad"}});
    CHECK(r["mode"] == "entity");
    CHECK(r["files"].empty());
    CHECK(r["wheels"].size() == 4);
    const Entity car = f.find("car");
    const Entity pivot = f.child(car, "wheel_fl_visual");
    CHECK(f.world().parent(f.find("w1")) == pivot);
    CHECK(f.at(f.find("w1")).x == doctest::Approx(-0.75));
    CHECK(f.at(f.find("w1")).z == doctest::Approx(-1.3));
    CHECK(f.world().get<MeshRenderer>(f.find("hull")));
    CHECK(f.entities() == before + 8);

    const Json again = f.ok("vehicle.create", {{"entity", "car"}, {"replace", true}});
    CHECK(f.entities() == before + 8);
    CHECK(f.world().parent(f.find("w1")) == f.child(car, "wheel_fl_visual"));
    CHECK(f.at(f.find("w1")).z == doctest::Approx(-1.3));

    f.undo(again);
    CHECK(f.world().get<Vehicle>(car)->setup["preset"] == "offRoad");
    CHECK(f.world().parent(f.find("w1")) == f.child(car, "wheel_fl_visual"));
    f.undo(r);
    CHECK(f.entities() == before);
    CHECK(f.world().parent(f.find("w1")) == car);
    CHECK_FALSE(f.world().get<Vehicle>(car));
    CHECK_FALSE(f.world().get<RigidBody3D>(car));
    CHECK(f.ok("scene.get_entity", {{"id", "w1"}})["components"]["Transform"] == transform);
}

TEST_CASE("vehicle.create builds every preset in every feel out of shapes, with no warning") {
    Fixture f;
    REQUIRE(vehicle_presets().size() == 7);
    REQUIRE(vehicle_feels().size() == 3);
    for (const VehiclePreset& preset : vehicle_presets())
        for (const VehicleFeel& feel : vehicle_feels()) {
            CAPTURE(preset.name);
            CAPTURE(feel.name);
            const Json r = f.ok("vehicle.create", {{"preset", preset.name}, {"feel", feel.name}});
            CHECK(r["mode"] == "placeholder");
            CHECK(r["warnings"].empty());
            CHECK(r["mass"].get<double>() == doctest::Approx(preset.mass));
            const Entity root = f.find(r["entity"]);
            const Vehicle& v = *f.world().get<Vehicle>(root);
            CHECK(vehicle_problems(v).empty());
            double corner = preset.mass / double(r["wheels"].size());
            for (const Json& row : r["wheels"]) {
                const Wheel& w = *f.world().get<Wheel>(f.find(row["id"]));
                CHECK(wheel_problems(w).empty());
                // Stable at 60 Hz with a margin: spring and anti-roll bar of one corner, k dt^2 / m.
                const double omega = 6.283185307 * w.suspensionFrequency;
                const double step = (omega * omega + 2.0 * w.antiRoll / corner) / 3600.0;
                CHECK(step < 0.5);
                // The spring holds the car inside its travel at rest.
                CHECK(9.81 / (omega * omega) < w.suspensionTravel - w.bumpStop);
            }
            f.undo(r);
        }
    CHECK(f.entities() == 0);
}

TEST_CASE(
    "vehicle.create builds the tracked presets, from shapes and from a model, and apply_preset moves the tracks") {
    REQUIRE(tracked_presets().size() == 2);
    for (const VehiclePreset& preset : tracked_presets())
        for (const VehicleFeel& feel : vehicle_feels()) {
            CAPTURE(preset.name);
            CAPTURE(feel.name);
            Fixture f;
            const Json r = f.ok("vehicle.create", {{"preset", preset.name}, {"feel", feel.name}});
            CHECK(r["warnings"].empty());
            CHECK(r["wheels"].size() == 2 * preset.axles.size());
            const Entity root = f.find(r["entity"]);
            REQUIRE(f.world().get<Tracks>(root) != nullptr);
            CHECK(vehicle_problems(*f.world().get<Vehicle>(root)).empty());
            const double corner = preset.mass / double(r["wheels"].size());
            for (const Json& row : r["wheels"]) {
                const Wheel& w = *f.world().get<Wheel>(f.find(row["id"]));
                CHECK(wheel_problems(w).empty());
                const double omega = 6.283185307 * w.suspensionFrequency;
                CHECK((omega * omega + 2.0 * w.antiRoll / corner) / 3600.0 < 0.5);
                CHECK(9.81 / (omega * omega) < w.suspensionTravel - w.bumpStop);
            }
            f.undo(r);
            CHECK(f.entities() == 0);
        }

    Fixture f;
    std::vector<Node> hull = {{"hull", false, {0, 1.1f, 0}, {2.2f, 1.0f, 5.6f}}};
    int i = 0;
    for (float z : {2.2f, 0.75f, -0.75f, -2.2f})
        for (float x : {1.4f, -1.4f})
            hull.push_back({"wheel" + std::to_string(++i), true, {x, 0.35f, z}, {0.45f, 0.7f, 0.7f}});
    f.p.write("assets/tank.gltf", gltf(hull));
    const Json r = f.ok("vehicle.create", {{"model", "assets/tank.gltf"}, {"preset", "tank"}, {"forward", "+z"}});
    CHECK(r["wheels"].size() == 8);
    CHECK(r["warnings"].empty());
    const Entity root = f.find(r["entity"]);
    REQUIRE(f.world().get<Tracks>(root) != nullptr);

    // Taking the tracks off and putting them on is reported, in the dry run too.
    auto tracksRows = [](const Json& rows) {
        return std::count_if(rows.begin(), rows.end(), [](const Json& row) { return row["component"] == "Tracks"; });
    };
    f.world().get<Tracks>(root)->turnRate = 30.0f;  // yours, so taking it off overwrites it
    const Json dry = f.ok("vehicle.apply_preset", {{"entity", r["entity"]}, {"preset", "offRoad"}, {"dryRun", true}});
    CHECK(tracksRows(dry["changed"]) > 0);
    CHECK(tracksRows(dry["overwritten"]) == 1);
    CHECK(f.world().get<Tracks>(root) != nullptr);

    f.ok("vehicle.apply_preset", {{"entity", r["entity"]}, {"preset", "offRoad"}});
    CHECK(f.world().get<Tracks>(root) == nullptr);
    const Json added =
        f.ok("vehicle.apply_preset", {{"entity", r["entity"]}, {"preset", "excavator"}, {"dryRun", true}});
    CHECK(tracksRows(added["changed"]) > 0);
    CHECK(tracksRows(added["overwritten"]) == 0);
    f.ok("vehicle.apply_preset", {{"entity", r["entity"]}, {"preset", "excavator"}});
    REQUIRE(f.world().get<Tracks>(root) != nullptr);
    // The same preset again leaves a track field you set as it is.
    f.world().get<Tracks>(root)->turnRate = 12.0f;
    f.ok("vehicle.apply_preset", {{"entity", r["entity"]}, {"preset", "excavator"}});
    CHECK(f.world().get<Tracks>(root)->turnRate == 12.0f);
}

TEST_CASE("vehicle.create builds a hovercraft: it rides its cushion over land and gets under way") {
    REQUIRE(hover_presets().size() == 1);
    Fixture f;
    f.ok("scene.spawn", {{"id", "ground"},
                         {"components",
                          {{"Transform", {{"position", {0, -0.5, 0}}}},
                           {"Collider3D", {{"shape", "box"}, {"size", {4000, 1, 4000}}}}}}});
    const BoatPreset& preset = hover_presets().front();
    const Json r = f.ok("vehicle.create", {{"preset", preset.name}});
    CHECK(r["warnings"].empty());  // no Water is needed
    const Entity root = f.find(r["entity"]);
    CHECK(f.world().get<Vehicle>(root)->kind == VehicleKind::Hovercraft);
    REQUIRE(f.world().get<HoverCushion>(root) != nullptr);
    f.e.step(60 * 5);
    CHECK(f.at(root).y > 0.3f * f.world().get<HoverCushion>(root)->height);
    f.world().get<Vehicle>(root)->throttle = 1.0f;
    f.e.step(60 * 5);
    CHECK(f.world().get<Vehicle>(root)->speed > 1.0f);
    CHECK(f.world().world_matrix(root).transform_point({0, 1, 0}).y - f.at(root).y > 0.98f);

    for (const char* refused : {"vehicle.apply_preset", "vehicle.create"}) {
        CAPTURE(refused);
        const std::string error = f.err(refused, {{"entity", r["entity"]}, {"preset", "cityCar"}});
        CHECK(error.find("is a hovercraft") != std::string::npos);
    }
}

TEST_CASE("vehicle.create scales the skirt of a hovercraft with its length") {
    Fixture f;
    const BoatPreset& preset = hover_presets().front();
    const Json small = f.ok("vehicle.create", {{"preset", preset.name}, {"scale", 0.2}});
    const HoverCushion* cushion = f.world().get<HoverCushion>(f.find(small["entity"]));
    REQUIRE(cushion != nullptr);
    CHECK(cushion->height == doctest::Approx(0.2 * preset.cushion.value("height", 0.0)).epsilon(0.01));
}

TEST_CASE("vehicle.apply_preset tunes, keeps what it is told to and reports hand edits") {
    Fixture f;
    const Json made = f.ok("vehicle.create", {{"preset", "cityCar"}});
    const std::string id = made["entity"], wheel = made["wheels"][0]["id"];
    f.ok("scene.set_component", {{"id", id}, {"component", "Vehicle"}, {"fields", {{"finalDrive", 3.0}}}});
    f.ok("scene.set_component", {{"id", wheel}, {"component", "Wheel"}, {"fields", {{"tyreGrip", 1.4}}}});
    const float mass = f.world().get<RigidBody3D>(f.find(id))->mass;
    const float radius = f.world().get<Wheel>(f.find(wheel))->radius;

    const Json dry = f.ok("vehicle.apply_preset", {{"entity", id}, {"preset", "sportsCar"}, {"dryRun", true}});
    CHECK(dry["changed"].size() > 8);
    CHECK(f.world().get<Vehicle>(f.find(id))->finalDrive == doctest::Approx(3.0));

    const Json r = f.ok("vehicle.apply_preset",
                        {{"entity", id}, {"preset", "sportsCar"}, {"keep", {"finalDrive", "Wheel.tyreGrip"}}});
    const Vehicle& v = *f.world().get<Vehicle>(f.find(id));
    CHECK(v.finalDrive == doctest::Approx(3.0));
    CHECK(v.drive == DriveLayout::Rear);
    CHECK(v.setup["preset"] == "sportsCar");
    CHECK(v.setup["mode"] == "shapes");
    CHECK(f.world().get<Wheel>(f.find(wheel))->tyreGrip == doctest::Approx(1.4));
    CHECK(f.world().get<Wheel>(f.find(wheel))->tyre == "sport");
    CHECK(f.world().get<Wheel>(f.find(wheel))->radius == radius);
    CHECK(f.world().get<RigidBody3D>(f.find(id))->mass == mass);
    CHECK(r["overwritten"].empty());
    f.undo(r);
    CHECK(f.world().get<Vehicle>(f.find(id))->drive == DriveLayout::Front);
    CHECK(f.world().get<Wheel>(f.find(wheel))->tyre == "road");

    // Without `keep` the hand edits are overwritten, and said.
    const Json o = f.ok("vehicle.apply_preset", {{"entity", id}, {"feel", "arcade"}});
    std::set<std::string> fields;
    for (const Json& row : o["overwritten"]) fields.insert(row["field"].get<std::string>());
    CHECK(fields == std::set<std::string>{"finalDrive", "tyreGrip"});

    const std::string unknown = f.err("vehicle.apply_preset", {{"entity", id}, {"feel", "arcad"}});
    CHECK(unknown.find("arcade") != std::string::npos);
    CHECK(
        f.err("vehicle.apply_preset", {{"entity", id}, {"feel", "arcade"}, {"keep", {"tireGrip"}}}).find("tyreGrip") !=
        std::string::npos);
    CHECK(f.err("vehicle.apply_preset", {{"entity", id}}).find("nothing to apply") != std::string::npos);
}

TEST_CASE("vehicle.create refuses what it cannot do, and says what is there") {
    Fixture f;
    f.p.write("assets/one.gltf", gltf({{"wholeCar", false, {0, 0.7f, 0}, {1.7f, 1.4f, 4}}}));
    f.p.write("assets/car.gltf", gltf(car()));
    const std::string single = f.err("vehicle.create", {{"model", "assets/one.gltf"}});
    CHECK(single.find("single mesh") != std::string::npos);
    CHECK(single.find("wholeCar") != std::string::npos);
    CHECK(f.err("vehicle.create", {{"preset", "citycar2"}}).find("cityCar") != std::string::npos);
    const std::string wheel = f.err("vehicle.create", {{"model", "assets/car.gltf"}, {"wheels", {"wheel_F", "body"}}});
    CHECK(wheel.find("wheel_FL") != std::string::npos);
    CHECK(f.err("vehicle.create", {{"model", "assets/none.gltf"}}).find("no file") != std::string::npos);
    CHECK_FALSE(f.call("vehicle.create", {{"model", "../outside.gltf"}}).ok);
    CHECK_FALSE(f.call("vehicle.create", {{"model", "assets/car.gltf"}, {"dir", "../outside"}}).ok);
    f.ok("scene.spawn", {{"id", "flat"}, {"components", {{"RigidBody2D", Json::object()}}}});
    CHECK(f.err("vehicle.create", {{"entity", "flat"}}).find("RigidBody2D") != std::string::npos);
    CHECK(f.entities() == 1);
    CHECK_FALSE(f.p.has("assets/vehicles"));

    // A file it did not make is not written over.
    f.p.write("assets/vehicles/car/body.glb", "mine");
    CHECK(f.err("vehicle.create", {{"model", "assets/car.gltf"}, {"replace", true}}).find("already exists") !=
          std::string::npos);
    CHECK(f.entities() == 1);
}

TEST_CASE("vehicle.create keeps the model's textures beside the split files") {
    Fixture f;
    Json doc = parse_json(gltf(car())).value();
    // A 1x1 PNG, inside the file.
    doc["images"] = {
        {{"uri", "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGA"
                 "hWpRAQAAAABJRU5ErkJggg=="}}};
    doc["textures"] = {{{"source", 0}}};
    doc["materials"][0]["pbrMetallicRoughness"]["baseColorTexture"] = {{"index", 0}};
    f.p.write("assets/car.gltf", doc.dump());
    f.ok("vehicle.create", {{"model", "assets/car.gltf"}, {"dir", "assets/split"}});
    CHECK(f.p.has("assets/split/tex1.png"));
    CHECK_FALSE(f.p.has("assets/split/tex2.png"));
    std::ifstream in(f.p.dir / "assets/split/body.glb", std::ios::binary);
    const std::string glb((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    CHECK(glb.find("tex1.png") != std::string::npos);
}

TEST_CASE("vehicle.create names the parts it is told are wheels") {
    Fixture f;
    f.p.write("assets/car.gltf", gltf(car({"a", "b", "c", "d"})));
    const Json r =
        f.ok("vehicle.create", {{"model", "assets/car.gltf"}, {"wheels", {"a", "b", "c", "d"}}, {"dryRun", true}});
    CHECK(r["wheels"].size() == 4);
    CHECK(r["wheels"][0]["from"].size() == 1);
}

namespace {

// The car under a root node of its own, which is what an exporter makes of a file or a collection.
std::vector<Node> under(const std::string& root, std::vector<Node> nodes) {
    for (Node& n : nodes) n.parent = n.parent < 0 ? 0 : n.parent + 1;
    nodes.insert(nodes.begin(), {root, false, {0, 0, 0}, {0, 0, 0}});
    return nodes;
}

std::string slurp(const stdfs::path& file) {
    std::ifstream in(file, std::ios::binary);
    return std::string(std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>());
}

}  // namespace

TEST_CASE("vehicle.create: a car whose own name holds a word that is not a wheel keeps its wheels") {
    using namespace vehicle_fit;
    for (const char* n : {"Defender", "Hitchcock", "Land_Rover_Defender", "wheel_FL_offender"})
        CHECK_MESSAGE(!says_not_a_wheel(n), n);
    for (const char* n : {"fender_FL", "FenderL", "frontfender", "tow_hitch", "Volante", "estepe", "SteeringColumn"})
        CHECK_MESSAGE(says_not_a_wheel(n), n);

    Fixture f;
    int k = 0;
    for (const char* root : {"Defender", "Volante", "DB11_Volante", "Vehicule_de_secours", "Spare_Parts_Truck"}) {
        CAPTURE(root);
        const std::string file = "assets/named" + std::to_string(++k) + ".gltf";
        f.p.write(file, gltf(under(root, car())));
        const Json r = f.ok("vehicle.create", {{"model", file}, {"dryRun", true}});
        CHECK(r["wheels"].size() == 4);
        CHECK(r["forward"] == "+z");
    }

    // A part that says so is still left out, with what hangs below it: a spare on the back, at the ground.
    auto nodes = car();
    nodes.push_back({"spare_carrier", false, {0, 0, 0}, {0, 0, 0}});
    nodes.push_back({"Cylinder.009", true, {0, 0.3f, -2.1f}, {0.2f, 0.6f, 0.6f}, int(nodes.size()) - 1});
    f.p.write("assets/spare.gltf", gltf(under("Volante", nodes)));
    const Json r = f.ok("vehicle.create", {{"model", "assets/spare.gltf"}, {"dryRun", true}});
    CHECK(r["wheels"].size() == 4);
    bool said = false;
    for (const Json& i : r["ignored"])
        said = said || (i["name"] == "Cylinder.009" &&
                        i["reason"].get<std::string>().find("not a road wheel") != std::string::npos);
    CHECK(said);
}

TEST_CASE("vehicle.create pairs the wheels among themselves, not about the middle of the model") {
    Fixture f;
    auto nodes = car();
    nodes.push_back({"ladder", false, {1.6f, 1.2f, 0}, {0.3f, 2.0f, 0.3f}});  // on one side only
    f.p.write("assets/ladder.gltf", gltf(nodes));
    const Json r = f.ok("vehicle.create", {{"model", "assets/ladder.gltf"}, {"dryRun", true}});
    CHECK(r["wheels"].size() == 4);
    CHECK(r["track"].get<double>() == doctest::Approx(1.5));
}

TEST_CASE("vehicle.create walks a hierarchy 200000 parts deep without stalling") {
    constexpr int kParts = 200'000;
    std::vector<vehicle_fit::Part> parts(kParts);
    for (int i = 0; i < kParts; ++i) {
        parts[std::size_t(i)].name = "node";
        parts[std::size_t(i)].parent = i - 1;
        for (int c = 0; c < 8; ++c)
            parts[std::size_t(i)].points.push_back(
                {(c & 1) ? 0.5f : -0.5f, (c & 2) ? 0.5f : -0.5f, (c & 4) ? 0.5f : -0.5f});
    }
    const auto start = std::chrono::steady_clock::now();
    const vehicle_fit::Detection found = vehicle_fit::detect_wheels(parts);
    CHECK(found.wheels.empty());
    // Well under a second when it grows with the parts; hours when it grows with their square.
    CHECK(std::chrono::duration<double>(std::chrono::steady_clock::now() - start).count() < 30.0);
}

TEST_CASE("vehicle.create refuses a front along the axles and a list that is one wheel") {
    Fixture f;
    f.p.write("assets/car.gltf", gltf(car()));
    const std::string along = f.err("vehicle.create", {{"model", "assets/car.gltf"}, {"forward", "+x"}});
    CHECK(along.find("+z") != std::string::npos);
    CHECK(along.find("-z") != std::string::npos);
    CHECK(f.entities() == 0);
    CHECK_FALSE(f.p.has("assets/vehicles"));

    const std::string one =
        f.err("vehicle.create", {{"model", "assets/car.gltf"}, {"wheels", {"wheel_FL", "wheel_FL"}}});
    CHECK(one.find("at least two") != std::string::npos);
    CHECK(f.entities() == 0);
}

TEST_CASE("vehicle.create says that only a glTF model is split when the entity shows something else") {
    Fixture f;
    f.ok("scene.spawn", {{"id", "box"}, {"components", {{"MeshRenderer", {{"mesh", "cube"}}}}}});
    const Json r = f.ok("vehicle.create", {{"entity", "box"}, {"dryRun", true}});
    CHECK(r["mode"] == "placeholder");
    CHECK(r["warnings"].dump().find("only a glTF") != std::string::npos);
}

TEST_CASE("vehicle.create scales the mass and the centre of mass of the simple shapes with them") {
    Fixture f;
    const Json one = f.ok("vehicle.create", {{"preset", "cityCar"}, {"dryRun", true}});
    const Json two = f.ok("vehicle.create", {{"preset", "cityCar"}, {"scale", 2}, {"dryRun", true}});
    CHECK(two["mass"].get<double>() == doctest::Approx(8.0 * one["mass"].get<double>()));
    CHECK(vec(two["centerOfMass"]).y == doctest::Approx(2.0f * vec(one["centerOfMass"]).y).epsilon(0.001));
}

TEST_CASE("vehicle.apply_preset does not call a field yours because the mass or a wheel changed") {
    Fixture f;
    const Json made = f.ok("vehicle.create", {{"preset", "cityCar"}});
    const std::string id = made["entity"];
    f.ok("scene.set_component", {{"id", id}, {"component", "RigidBody3D"}, {"fields", {{"mass", 2500.0}}}});
    for (const Json& row : made["wheels"])
        f.ok("scene.set_component", {{"id", row["id"]}, {"component", "Wheel"}, {"fields", {{"radius", 0.4}}}});
    const Json r = f.ok("vehicle.apply_preset", {{"entity", id}, {"feel", "arcade"}});
    CHECK(r["changed"].size() > 0);
    CHECK(r["overwritten"].empty());
    const Json again = f.ok("vehicle.apply_preset", {{"entity", id}, {"feel", "simulation"}});
    CHECK(again["overwritten"].empty());
}

TEST_CASE("vehicle.create passes on what the glTF reader warns about, once, also with dryRun") {
    Fixture f;
    Json doc = parse_json(gltf(car())).value();
    doc["images"] = {{{"uri", "../../outside.png"}}};
    doc["textures"] = {{{"source", 0}}};
    doc["materials"][0]["pbrMetallicRoughness"]["baseColorTexture"] = {{"index", 0}};
    doc["materials"][1]["pbrMetallicRoughness"]["baseColorTexture"] = {{"index", 0}};
    f.p.write("assets/car.gltf", doc.dump());
    for (const bool dryRun : {true, false}) {
        const Json r = f.ok("vehicle.create", {{"model", "assets/car.gltf"}, {"dryRun", dryRun}});
        std::map<std::string, int> said;
        int outside = 0;
        for (const Json& w : r["warnings"]) {
            CHECK(++said[w.get<std::string>()] == 1);
            outside += w.get<std::string>().find("outside the project") != std::string::npos;
        }
        CHECK(outside >= 1);
    }
}

TEST_CASE("vehicle.create leaves another vehicle's files alone and takes a numbered folder") {
    Fixture f;
    auto taller = car();
    taller[0].size.y = 1.1f;
    f.p.write("assets/a/car.gltf", gltf(car()));
    f.p.write("assets/b/car.gltf", gltf(taller));
    const Json a = f.ok("vehicle.create", {{"model", "assets/a/car.gltf"}});
    CHECK(a.value("dir", std::string()) == "assets/vehicles/car");
    const std::string body = slurp(f.p.dir / "assets/vehicles/car/body.glb");

    // Another model of the same name, and the same model in another size, also with `replace`.
    const Json b = f.ok("vehicle.create", {{"model", "assets/b/car.gltf"}, {"replace", true}});
    CHECK(b.value("dir", std::string()) == "assets/vehicles/car_2");
    CHECK(b["warnings"].dump().find("assets/vehicles/car_2") != std::string::npos);
    const Json c = f.ok("vehicle.create", {{"model", "assets/a/car.gltf"}, {"scale", 1.5}, {"replace", true}});
    CHECK(c.value("dir", std::string()) == "assets/vehicles/car_3");
    CHECK(slurp(f.p.dir / "assets/vehicles/car/body.glb") == body);

    // The same again writes nothing and shares.
    const Json same = f.ok("vehicle.create", {{"model", "assets/a/car.gltf"}});
    CHECK(same.value("dir", std::string()) == "assets/vehicles/car");

    const std::string refused =
        f.err("vehicle.create", {{"model", "assets/b/car.gltf"}, {"dir", "assets/vehicles/car"}, {"replace", true}});
    CHECK(refused.find("another vehicle") != std::string::npos);
    CHECK(refused.find("replace") == std::string::npos);
    CHECK(slurp(f.p.dir / "assets/vehicles/car/body.glb") == body);

    // The one that borrowed the folder does not write over the files of the one that made them.
    f.p.write("assets/a/car.gltf", gltf(taller));
    const Json borrowed = f.ok("vehicle.create", {{"entity", same["entity"]}, {"replace", true}});
    CHECK(borrowed.value("dir", std::string()) != "assets/vehicles/car");
    CHECK(slurp(f.p.dir / "assets/vehicles/car/body.glb") == body);
    // Its owner does, after the model changed.
    const Json own = f.ok("vehicle.create", {{"entity", a["entity"]}, {"replace", true}});
    CHECK(own.value("dir", std::string()) == "assets/vehicles/car");
    CHECK(slurp(f.p.dir / "assets/vehicles/car/body.glb") != body);
    // And the one with a numbered folder keeps it.
    const Json second = f.ok("vehicle.create", {{"entity", b["entity"]}, {"replace", true}});
    CHECK(second.value("dir", std::string()) == "assets/vehicles/car_2");
}

TEST_CASE("vehicle.create reuses a folder nobody shows any more, and not one a saved scene shows") {
    Fixture f;
    auto taller = car();
    taller[0].size.y = 1.1f;
    f.p.write("assets/car.gltf", gltf(car()));
    const Json first = f.ok("vehicle.create", {{"model", "assets/car.gltf"}});
    f.ok("scene.destroy", {{"id", first["entity"]}});
    f.p.write("assets/car.gltf", gltf(taller));
    const Json again = f.ok("vehicle.create", {{"model", "assets/car.gltf"}, {"replace", true}});
    CHECK(again.value("dir", std::string()) == "assets/vehicles/car");

    f.ok("scene.destroy", {{"id", again["entity"]}});
    f.p.write("scenes/other.scene.json", R"({"format":"factoria.scene/1","entities":[{"id":"x","components":)"
                                         R"({"MeshRenderer":{"mesh":"assets/vehicles/car/body.glb"}}}]})");
    f.p.write("assets/car.gltf", gltf(car()));
    const Json other = f.ok("vehicle.create", {{"model", "assets/car.gltf"}, {"replace", true}});
    CHECK(other.value("dir", std::string()) == "assets/vehicles/car_2");
}

TEST_CASE("vehicle.create leaves alone the files a copy of the vehicle or another scene shows") {
    Fixture f;
    f.p.write("assets/car.gltf", gltf(car()));
    const auto body = [&] { return slurp(f.p.dir / "assets/vehicles/car/body.glb"); };
    const Json made = f.ok("vehicle.create", {{"model", "assets/car.gltf"}});
    const std::string id = made["entity"].get<std::string>();
    f.ok("scene.save", {{"path", "scenes/a.scene.json"}});
    f.ok("scene.load", {{"path", "scenes/a.scene.json"}});
    const std::string first = body();

    SUBCASE("a copy") {
        const Json text = f.ok("scene.copy_entities", {{"ids", {id}}})["text"];
        const Json copy = f.ok("scene.paste_entities", {{"text", text}})["ids"][0];
        const Json bigger = f.ok("vehicle.create", {{"entity", copy}, {"replace", true}, {"scale", 1.5}});
        CHECK(bigger.value("dir", std::string()) == "assets/vehicles/car_2");
        CHECK(bigger["warnings"].dump().find("assets/vehicles/car_2") != std::string::npos);
        CHECK(body() == first);
    }
    SUBCASE("another scene, whose entities have the same ids") {
        f.p.write("scenes/b.scene.json", slurp(f.p.dir / "scenes/a.scene.json"));
        f.ok("scene.load", {{"path", "scenes/b.scene.json"}});
        REQUIRE_FALSE(f.world().find_by_id(id).is_null());
        const Json bigger = f.ok("vehicle.create", {{"entity", id}, {"replace", true}, {"scale", 1.5}});
        CHECK(bigger.value("dir", std::string()) == "assets/vehicles/car_2");
        CHECK(body() == first);
    }
    SUBCASE("alone in the open scene and its file, it writes its own again") {
        const Json bigger = f.ok("vehicle.create", {{"entity", id}, {"replace", true}, {"scale", 1.5}});
        CHECK(bigger.value("dir", std::string()) == "assets/vehicles/car");
        CHECK(body() != first);
    }
}

TEST_CASE("vehicle.create with replace writes over the textures it wrote") {
    Fixture f;
    auto png = [](std::uint8_t mark) {
        return "data:image/png;base64," + base64({0x89, 'P', 'N', 'G', 13, 10, 26, 10, mark, mark});
    };
    Json doc = parse_json(gltf(car())).value();
    doc["images"] = {{{"uri", png(1)}}, {{"uri", png(2)}}};
    doc["textures"] = {{{"source", 0}}, {{"source", 1}}};
    doc["materials"][0]["pbrMetallicRoughness"]["baseColorTexture"] = {{"index", 0}};
    doc["materials"][1]["pbrMetallicRoughness"]["baseColorTexture"] = {{"index", 1}};
    f.p.write("assets/car.gltf", doc.dump());
    const Json made = f.ok("vehicle.create", {{"model", "assets/car.gltf"}});
    const stdfs::path dir = f.p.dir / "assets/vehicles/car";
    const std::string one = slurp(dir / "tex1.png"), two = slurp(dir / "tex2.png");
    REQUIRE(one != two);

    // The two pictures change places.
    doc["images"] = {{{"uri", png(2)}}, {{"uri", png(1)}}};
    f.p.write("assets/car.gltf", doc.dump());
    f.ok("vehicle.create", {{"entity", made["entity"]}, {"replace", true}});
    CHECK(slurp(dir / "tex1.png") == two);
    CHECK(slurp(dir / "tex2.png") == one);

    // One changes.
    doc["images"] = {{{"uri", png(3)}}, {{"uri", png(1)}}};
    f.p.write("assets/car.gltf", doc.dump());
    f.ok("vehicle.create", {{"entity", made["entity"]}, {"replace", true}});
    CHECK(f.p.has("assets/vehicles/car/tex1.png"));
    CHECK(slurp(dir / "tex2.png") != two);
}

TEST_CASE("vehicle.create with replace keeps the scale and the front it was given") {
    Fixture f;
    f.p.write("assets/car.gltf", gltf(car()));
    const Json first = f.ok("vehicle.create", {{"model", "assets/car.gltf"}, {"scale", 2}, {"forward", "-z"}});
    const Json again = f.ok("vehicle.create", {{"entity", first["entity"]}, {"replace", true}});
    CHECK(again["forward"] == "-z");
    CHECK(again["wheels"][0]["radius"].get<double>() == doctest::Approx(0.6));
    const Json other = f.ok("vehicle.create", {{"entity", first["entity"]}, {"replace", true}, {"scale", 1}});
    CHECK(other["wheels"][0]["radius"].get<double>() == doctest::Approx(0.3));
}

TEST_CASE("vehicle.create with replace puts the pieces back in their groups before fitting again") {
    Fixture f;
    auto spawn = [&](const std::string& id, const std::string& name, const std::string& parent, Vec3 at,
                     const char* mesh) {
        Json components = {{"Transform", {{"position", {at.x, at.y, at.z}}}}};
        if (mesh) {
            const bool wheel = std::string(mesh) == "cylinder";
            if (wheel) components["Transform"]["rotation"] = {0, 0, 90};
            components["Transform"]["scale"] = wheel ? Json{0.6, 0.2, 0.6} : Json{0.1, 0.2, 0.2};
            components["MeshRenderer"] = {{"mesh", mesh}};
        }
        Json args = {{"id", id}, {"name", name}, {"components", components}};
        if (!parent.empty()) args["parent"] = parent;
        f.ok("scene.spawn", args);
    };
    spawn("car", "car", "", {0, 0, 0}, nullptr);
    spawn("front", "FrontAxle", "car", {0, 0.3f, 1.3f}, nullptr);  // the front is at +z, said by the group alone
    spawn("rear", "RearAxle", "car", {0, 0.3f, -1.3f}, nullptr);
    spawn("a", "a", "front", {0.75f, 0, 0}, "cylinder");
    spawn("b", "b", "front", {-0.75f, 0, 0}, "cylinder");
    spawn("c", "c", "rear", {0.75f, 0, 0}, "cylinder");
    spawn("d", "d", "rear", {-0.75f, 0, 0}, "cylinder");
    spawn("cal", "caliper", "a", {0, 0, 0}, "cube");

    const Json first = f.ok("vehicle.create", {{"entity", "car"}});
    CHECK(first["forward"] == "+z");
    const Entity car = f.find("car");
    const float yaw = f.world().get<Transform>(car)->rotation.y;
    Json setup = f.world().get<Vehicle>(car)->setup;
    CHECK(setup["parents"]["a"] == "front");
    CHECK(setup["parents"]["cal"] == "a");
    // Without the noted front, the groups have to say it again.
    setup.erase("forward");
    f.ok("scene.set_component", {{"id", "car"}, {"component", "Vehicle"}, {"fields", {{"setup", setup}}}});

    const Json again = f.ok("vehicle.create", {{"entity", "car"}, {"replace", true}});
    CHECK(again["forward"] == "+z");
    CHECK(f.world().get<Transform>(car)->rotation.y == doctest::Approx(yaw));
    const Json noted = f.world().get<Vehicle>(car)->setup["parents"];
    CHECK(noted["a"] == "front");
    CHECK(noted["cal"] == "a");
    f.undo(again);
    CHECK(f.world().parent(f.find("a")) == f.child(car, "wheel_fl_visual"));
    CHECK(f.world().parent(f.find("cal")) == car);
}

TEST_CASE("vehicle.create keeps the heading of an entity when `model` is not what it showed") {
    Fixture f;
    f.p.write("assets/car.gltf", gltf(car()));  // its front is +z, as glTF has it
    const std::string cubes = f.ok("vehicle.create", {{"name", "car"}})["entity"];
    f.ok("scene.spawn", {{"id", "empty"}, {"components", {{"Transform", Json::object()}}}});
    for (const std::string& id : {cubes, std::string("empty")}) {
        CAPTURE(id);
        f.ok("scene.set_component",
             {{"id", id}, {"component", "Transform"}, {"fields", {{"rotation", {0, 30, 0}}}}, {"merge", true}});
        f.ok("vehicle.create", {{"entity", id}, {"model", "assets/car.gltf"}, {"replace", true}});
        const Entity root = f.find(id);
        CHECK(f.world().get<Transform>(root)->rotation.y == doctest::Approx(30));
        CHECK(f.world().get<Transform>(f.child(root, "wheel_fl"))->position.z < 0.0f);  // ahead is -z
        CHECK(f.world().get<Transform>(f.child(root, "wheel_rl"))->position.z > 0.0f);
    }
}

TEST_CASE("vehicle.create names the child that shows a model instead of leaving it in view") {
    Fixture f;
    f.p.write("assets/car.gltf", gltf(car()));
    f.ok("scene.spawn", {{"id", "holder"}, {"components", {{"Transform", Json::object()}}}});
    f.ok("scene.spawn",
         {{"id", "art"}, {"parent", "holder"}, {"components", {{"MeshRenderer", {{"mesh", "assets/car.gltf"}}}}}});
    for (const Json& args : {Json{{"entity", "holder"}}, Json{{"entity", "holder"}, {"model", "assets/car.gltf"}}}) {
        const std::string error = f.err("vehicle.create", args);
        CHECK(error.find("\\\"entity\\\": \\\"art\\\"") != std::string::npos);
    }
    CHECK(f.entities() == 2);
    CHECK_FALSE(f.p.has("assets/vehicles"));
    CHECK(f.ok("vehicle.create", {{"entity", "art"}})["wheels"].size() == 4);
}

TEST_CASE("vehicle.create gives a new vehicle sounds whose loops have no click at the seam") {
    Fixture f;
    const Json dry = f.ok("vehicle.create", {{"preset", "sportsCar"}, {"dryRun", true}});
    CHECK(dry["sounds"]["engineLoops"].size() == 2);
    CHECK_FALSE(f.p.has("assets/audio/vehicles/wind.wav"));

    const Json r = f.ok("vehicle.create", {{"preset", "sportsCar"}, {"name", "car"}});
    const std::string id = r["entity"].get<std::string>();
    const Json effects = f.ok("scene.get_entity", {{"id", id}})["components"]["VehicleEffects"];
    REQUIRE(effects["engineLoops"].size() == 2);
    CHECK(effects["engineLoops"][0]["clip"].get<std::string>().find(
              "_" + std::to_string(effects["engineLoops"][0]["rpm"].get<int>()) + ".wav") != std::string::npos);
    CHECK(effects["engineLoops"][0]["rpm"].get<float>() < effects["engineLoops"][1]["rpm"].get<float>());
    std::vector<std::string> loops = {effects["engineLoops"][0]["clip"], effects["engineLoops"][1]["clip"],
                                      effects["squealSound"], effects["gravelSound"], effects["windSound"]};
    CHECK(f.p.has(effects["gearSound"].get<std::string>()));
    CHECK(f.p.has(effects["impactSound"].get<std::string>()));
    // The engine made them itself: assets.json says so, not that a provider or an AI did.
    const auto manifest = load_json_file((f.p.dir / "assets.json").generic_string());
    REQUIRE(manifest.ok());
    const Json& made = (*manifest)["assets"][loops.front()]["provenance"];
    CHECK(made["origin"] == "original");
    CHECK(made["ai"] == false);
    CHECK(made["tool"] == "vehicle.create");
    for (const std::string& path : loops) {
        INFO(path);
        std::ifstream in(f.p.dir / path, std::ios::binary);
        const std::vector<char> bytes((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
        REQUIRE(bytes.size() > 8000);
        std::vector<std::int16_t> samples((bytes.size() - 44) / 2);  // mono 16-bit PCM after a plain header
        std::memcpy(samples.data(), bytes.data() + 44, samples.size() * 2);
        // The step from the last sample to the first is no larger than the steps inside the loop.
        std::vector<int> steps;
        for (std::size_t i = 1; i < samples.size(); ++i)
            steps.push_back(std::abs(int(samples[i]) - int(samples[i - 1])));
        std::sort(steps.begin(), steps.end());
        CHECK(std::abs(int(samples.front()) - int(samples.back())) <= steps[steps.size() * 999 / 1000]);
    }

    // A file that is there stays, whoever wrote it; a vehicle that has VehicleEffects keeps them.
    f.p.write("assets/audio/vehicles/wind.wav", "mine");
    f.ok("scene.set_component", {{"id", id}, {"component", "VehicleEffects"}, {"fields", {{"volume", 0.5}}}});
    const Json again = f.ok("vehicle.create", {{"entity", id}, {"replace", true}});
    CHECK_FALSE(again.contains("sounds"));
    f.ok("vehicle.create", {{"preset", "sportsCar"}, {"name", "other"}});
    CHECK(stdfs::file_size(f.p.dir / "assets/audio/vehicles/wind.wav") == 4);
    CHECK_FALSE(f.ok("vehicle.create", {{"preset", "van"}, {"sounds", false}}).contains("sounds"));
    if (stdfs::exists(f.p.dir / "assets/audio/vehicles"))
        for (const auto& file : stdfs::directory_iterator(f.p.dir / "assets/audio/vehicles"))
            CHECK(file.path().filename().generic_string().rfind("van_", 0) != 0);
}

namespace {

// A still lake for a boat preset to float on.
void add_lake(Fixture& f) {
    const Json water = {{"shape", "plane"}, {"size", {20000, 20000}}, {"waveHeight", 0}};
    f.ok("scene.spawn", {{"id", "lake"}, {"components", {{"Water", water}}}});
}

}  // namespace

TEST_CASE("vehicle.create builds every boat preset: it floats at its draught, upright, and gets under way") {
    REQUIRE(boat_presets().size() == 5);
    for (const BoatPreset& preset : boat_presets()) {
        CAPTURE(preset.name);
        Fixture f;
        add_lake(f);
        const Json r = f.ok("vehicle.create", {{"preset", preset.name}});
        CHECK(r["mode"] == "shapes");
        CHECK(r["warnings"].empty());
        CHECK(r["mass"].get<double>() == doctest::Approx(preset.mass));
        CHECK(r["units"].size() == preset.propellers.size() + preset.sails.size());
        const Entity root = f.find(r["entity"]);
        REQUIRE(f.world().get<Vehicle>(root) != nullptr);
        CHECK(f.world().get<Vehicle>(root)->kind == VehicleKind::Boat);
        CHECK(f.entities() == 2 + preset.propellers.size() + preset.sails.size() + preset.parts.size());
        f.e.step(60 * 30);
        const float draught = preset.draft * preset.size.y;
        CHECK(-f.at(root).y == doctest::Approx(draught).epsilon(0.06));
        CHECK(f.world().world_matrix(root).transform_point({0, 1, 0}).y - f.at(root).y > 0.99f);
        if (preset.propellers.front().name != "rudder") {  // the sailing boat has no engine
            f.world().get<Vehicle>(root)->throttle = 1.0f;
            f.e.step(60 * 10);
            CHECK(f.world().get<Vehicle>(root)->speed > 0.5f);
            CHECK(f.world().world_matrix(root).transform_point({0, 1, 0}).y - f.at(root).y > 0.97f);
        }
        f.undo(r);
        CHECK(f.entities() == 1);
    }
}

TEST_CASE("vehicle.create: the sailing boat rights itself and a preset scales with the mass asked for") {
    Fixture f;
    add_lake(f);
    const Json r = f.ok("vehicle.create", {{"preset", "sailingBoat"}});
    const Entity root = f.find(r["entity"]);
    f.world().get<Transform>(root)->rotation = {0, 0, 120};
    f.e.step(60 * 60);
    CHECK(f.world().world_matrix(root).transform_point({0, 1, 0}).y - f.at(root).y > 0.98f);

    const Json small =
        f.ok("vehicle.create", {{"preset", "motorboat"}, {"mass", 450}, {"scale", 0.8}, {"dryRun", true}});
    const Json full = f.ok("vehicle.create", {{"preset", "motorboat"}, {"dryRun", true}});
    CHECK(small["mass"].get<double>() == doctest::Approx(450));
    CHECK(small["size"][2].get<double>() == doctest::Approx(0.8 * full["size"][2].get<double>()));
    CHECK(f.entities() == 1 + 1 + find_boat_preset("sailingBoat")->propellers.size() +
                              find_boat_preset("sailingBoat")->sails.size() +
                              find_boat_preset("sailingBoat")->parts.size());
}

TEST_CASE("vehicle.create makes a boat of a model, turning its front to -z") {
    Fixture f;
    add_lake(f);
    f.p.write("assets/hull.gltf", gltf({{"hull", false, {0, 0.5f, 0}, {2, 1, 5}}}));
    const Json r = f.ok("vehicle.create", {{"preset", "motorboat"}, {"model", "assets/hull.gltf"}});
    CHECK(r["mode"] == "model");
    REQUIRE(r["warnings"].size() == 1);  // the front was taken to be +z
    CHECK(r["size"][0].get<double>() == doctest::Approx(2));
    CHECK(r["size"][2].get<double>() == doctest::Approx(5));
    const Entity root = f.find(r["entity"]);
    const Entity body = f.child(root, "body");
    const Vec3 front = f.world().world_matrix(body).transform_point({0, 0, 1}) - f.at(body);
    CHECK(front.z == doctest::Approx(-1));
    f.e.step(60 * 20);
    CHECK(f.at(root).y < 0.0f);
    CHECK(f.at(root).y > -0.6f);
    f.undo(r);
    CHECK(f.entities() == 1);
}

TEST_CASE("vehicle.create measures the hull of a yacht without its mast, sail and keel") {
    Fixture f;
    add_lake(f);
    const std::vector<Node> yacht = {{"Hull", false, {0, 0.6f, 0}, {2.4f, 1.2f, 7}},
                                     {"main_mast", false, {0, 5.5f, 1}, {0.1f, 9, 0.1f}},
                                     {"MainSail", false, {0, 5.5f, -0.5f}, {0.02f, 7, 3}},
                                     {"keel.001", false, {0, -0.6f, 0}, {0.1f, 1.2f, 1.5f}}};
    f.p.write("assets/yacht.gltf", gltf(yacht));
    const Json r = f.ok("vehicle.create", {{"preset", "sailingBoat"}, {"model", "assets/yacht.gltf"}});
    CHECK(r["size"][1].get<double>() == doctest::Approx(1.2));
    CHECK(r["mass"].get<double>() == doctest::Approx(1200));
    CHECK(r["ignored"].size() == 3);
    const Entity root = f.find(r["entity"]);
    f.e.step(60 * 20);
    CHECK(f.at(root).y == doctest::Approx(-0.42).epsilon(0.1));

    // The same in one mesh: what is far too tall for a hull is not taken for one.
    f.p.write("assets/one.gltf", gltf({{"yacht", false, {0, 5, 0}, {2.4f, 10, 7}}}));
    const Json one =
        f.ok("vehicle.create", {{"preset", "sailingBoat"}, {"model", "assets/one.gltf"}, {"dryRun", true}});
    CHECK(one["size"][1].get<double>() == doctest::Approx(1.2));
    CHECK(one["warnings"].dump().find("tall") != std::string::npos);
}

TEST_CASE("vehicle.create on an entity that shows a boat's model keeps how it looks and sails bow first") {
    Fixture f;
    add_lake(f);
    f.p.write("assets/hull.gltf",
              gltf({{"hull", false, {0, 0.5f, 0}, {2, 1, 5}}, {"bow", false, {0, 0.5f, 3}, {1, 1, 1}}}));
    f.ok("scene.spawn", {{"id", "boat"},
                         {"components",
                          {{"Transform", {{"rotation", {0, 30, 0}}, {"scale", {2, 2, 2}}}},
                           {"MeshRenderer", {{"mesh", "assets/hull.gltf"}, {"color", {1, 0, 0, 1}}}}}}});
    f.ok("scene.spawn",
         {{"id", "lamp"}, {"parent", "boat"}, {"components", {{"Transform", {{"position", {0, 1, 3}}}}}}});
    const Entity root = f.find("boat");
    const Vec3 bow = f.world().world_matrix(root).transform_point({0, 0.5f, 3.5f});
    const Vec3 lamp = f.at(f.find("lamp"));

    const Json r = f.ok("vehicle.create", {{"entity", "boat"}, {"preset", "motorboat"}});
    CHECK(r["mode"] == "model");
    CHECK(r["size"][2].get<double>() == doctest::Approx(12));
    CHECK(f.world().get<MeshRenderer>(root) == nullptr);
    const Entity body = f.child(root, "body");
    CHECK(f.world().get<MeshRenderer>(body)->color.r == doctest::Approx(1));
    CHECK(length(f.world().world_matrix(body).transform_point({0, 0.5f, 3.5f}) - bow) < 1e-3f);
    CHECK(length(f.at(f.find("lamp")) - lamp) < 1e-3f);
    f.e.step(60 * 10);
    f.world().get<Vehicle>(root)->throttle = 1.0f;
    f.e.step(60 * 10);
    const Vec3 went = f.at(root);
    CHECK(dot(went, normalize(Vec3{bow.x, 0, bow.z})) > 5.0f);  // towards where the bow is seen

    f.undo(r);
    CHECK(f.entities() == 3);
    CHECK(f.world().get<MeshRenderer>(root)->mesh == "assets/hull.gltf");
    CHECK(f.world().children(root).size() == 1);
}

TEST_CASE("vehicle.create and apply_preset refuse what does not fit a boat, and say what does") {
    Fixture f;
    const std::string typo = f.err("vehicle.create", {{"preset", "motorbot"}});
    CHECK(typo.find("motorboat") != std::string::npos);
    CHECK(typo.find("boats:") != std::string::npos);
    CHECK(f.err("vehicle.create", {{"preset", "motorboat"}, {"feel", "balanced"}}).find("/feel") != std::string::npos);
    CHECK(f.err("vehicle.create", {{"preset", "motorboat"}, {"wheels", {"a"}}}).find("/wheels") != std::string::npos);
    CHECK(f.err("vehicle.create", {{"preset", "motorboat"}, {"dir", "assets/x"}}).find("/dir") != std::string::npos);
    CHECK(f.err("vehicle.create", {{"preset", "motorboat"}, {"replace", true}}).find("/replace") != std::string::npos);
    CHECK_FALSE(f.call("vehicle.create", {{"preset", "motorboat"}, {"scale", 1000}}).ok);
    CHECK(f.entities() == 0);

    const Json r = f.ok("vehicle.create", {{"preset", "motorboat"}});
    CHECK(r["warnings"].size() == 1);  // no Water in the scene
    const std::string id = r["entity"];
    CHECK(f.err("vehicle.create", {{"entity", id}, {"preset", "ship"}}).find("already a vehicle") != std::string::npos);
    CHECK_FALSE(f.call("vehicle.create", {{"entity", id}}).ok);
    CHECK(f.err("vehicle.apply_preset", {{"entity", id}, {"preset", "cityCar"}}).find("boat") != std::string::npos);
    CHECK(f.err("vehicle.apply_preset", {{"entity", id}, {"preset", "ship"}}).find("boat") != std::string::npos);
    f.undo(r);
    CHECK(f.entities() == 0);
}

namespace {

// A runway for an aircraft preset to stand on, its top at height 0.
void add_runway(Fixture& f) {
    f.ok("scene.spawn", {{"id", "ground"},
                         {"components",
                          {{"Transform", {{"position", {0, -1, -2000}}}},
                           {"Collider3D", {{"shape", "box"}, {"size", {4000, 2, 8000}}}}}}});
}

float up_of(Fixture& f, Entity e) { return f.world().world_matrix(e).transform_point({0, 1, 0}).y - f.at(e).y; }

}  // namespace

TEST_CASE("vehicle.create builds every aircraft preset in every feel: it stands, takes off and stays upright") {
    for (const char* preset : {"lightPlane", "jet", "glider", "helicopter", "drone"})
        for (const char* feel : {"balanced", "arcade", "simulation"}) {
            CAPTURE(std::string(preset));
            CAPTURE(std::string(feel));
            Fixture f;
            add_runway(f);
            const std::size_t before = f.entities();
            const Json r = f.ok("vehicle.create", {{"preset", preset}, {"feel", feel}});
            CHECK(r["mode"] == "shapes");
            CHECK_MESSAGE(r["warnings"].empty(), r["warnings"].dump());
            const std::string id = r["entity"];
            const Entity root = f.find(id);
            REQUIRE(f.world().get<Aircraft>(root) != nullptr);
            const bool wings = r.contains("centerOfLift");
            CHECK(wings == (std::string(preset) != "helicopter" && std::string(preset) != "drone"));
            if (wings) {
                const std::optional<LiftBalance> balance = aircraft_balance(f.world(), root);
                REQUIRE(balance.has_value());
                CHECK(r["staticMargin"].get<double>() > 0.02);
                CHECK(balance->margin == doctest::Approx(r["staticMargin"].get<double>()).epsilon(0.05));
                CHECK(r["centerOfLift"][2].get<double>() > r["centerOfMass"][2].get<double>());
            }
            f.e.step(60 * 4);  // it rests where it was put
            CHECK(up_of(f, root) > 0.98f);
            CHECK(std::fabs(f.at(root).x) < 0.1f);
            CHECK(std::fabs(f.at(root).z) < 0.5f);
            CHECK(std::fabs(f.at(root).y) < 0.5f);
            if (std::string(feel) != "simulation") {
                const bool glider = std::string(preset) == "glider";
                if (wings) {
                    // The glider has no engine, so it starts in the air at its cruising speed.
                    if (glider) {
                        f.ok("scene.set_component",
                             {{"id", id}, {"component", "Transform"}, {"fields", {{"position", {0, 600, 0}}}}});
                        f.ok("scene.set_component",
                             {{"id", id}, {"component", "RigidBody3D"}, {"fields", {{"velocity", {0, 0, -28}}}}});
                        f.e.step(60 * 30);
                        CHECK(f.at(root).y < 600.0f);
                        CHECK(f.at(root).y > 450.0f);
                    } else {
                        f.world().get<Vehicle>(root)->throttle = 1.0f;
                        const float rotate = f.world().get<Aircraft>(root)->cruiseSpeed * 0.7f;
                        for (int i = 0; i < 60 * 40 && f.at(root).y < 60.0f; ++i) {
                            f.world().get<Aircraft>(root)->pitch =
                                f.world().get<Aircraft>(root)->airspeed > rotate ? 0.6f : 0.0f;
                            f.e.step(1);
                        }
                        CHECK(f.at(root).y >= 60.0f);
                        f.world().get<Aircraft>(root)->pitch = 0.0f;
                        f.world().get<Vehicle>(root)->throttle = 0.75f;
                        f.e.step(60 * 30);
                        CHECK(f.at(root).y > 40.0f);
                        CHECK(f.world().get<Aircraft>(root)->airspeed > 0.6f * rotate);
                    }
                } else {
                    f.world().get<Aircraft>(root)->climb = 1.0f;
                    f.e.step(60 * 5);
                    f.world().get<Aircraft>(root)->climb = 0.0f;
                    f.e.step(60 * 5);
                    const Vec3 held = f.at(root);
                    CHECK(held.y > 5.0f);
                    f.e.step(60 * 20);
                    CHECK(std::fabs(f.at(root).y - held.y) < 1.0f);
                    CHECK(std::fabs(f.at(root).x - held.x) < 3.0f);
                    CHECK(std::fabs(f.at(root).z - held.z) < 3.0f);
                }
                CHECK(up_of(f, root) > 0.9f);
            }
            if (std::string(preset) == "lightPlane") {  // round tyres on legs, not blocks floating under it
                CHECK(f.world().get<MeshRenderer>(f.child(root, "noseWheelTyre"))->mesh == "cylinder");
                CHECK(f.child(root, "mainWheelRLeg") != kNullEntity);
            }
            f.undo(r);
            CHECK(f.entities() == before);
        }
}

TEST_CASE("vehicle.create puts the wings, gear and propeller of a plane where the parts of its model are") {
    Fixture f;
    add_runway(f);
    // The nose looks to +z, as glTF has it, and the tail says so.
    f.p.write("assets/plane.gltf", gltf({{"fuselage", false, {0, 1.3f, 0}, {1.2f, 1.2f, 8}},
                                         {"wing", false, {0, 1.8f, 0.5f}, {11, 0.15f, 1.5f}},
                                         {"tail_plane", false, {0, 1.5f, -3.5f}, {3.6f, 0.1f, 0.9f}},
                                         {"fin", false, {0, 2.3f, -3.6f}, {0.1f, 1.2f, 0.9f}},
                                         {"propeller", false, {0, 1.3f, 4.1f}, {1.8f, 0.2f, 0.1f}},
                                         {"wheel_nose", true, {0, 0.3f, 2.6f}, {0.2f, 0.6f, 0.6f}},
                                         {"wheel_L", true, {1.3f, 0.3f, -0.1f}, {0.2f, 0.6f, 0.6f}},
                                         {"wheel_R", true, {-1.3f, 0.3f, -0.1f}, {0.2f, 0.6f, 0.6f}}}));
    const Json r = f.ok("vehicle.create", {{"preset", "lightPlane"}, {"model", "assets/plane.gltf"}});
    CHECK(r["mode"] == "model");
    CHECK_MESSAGE(r["warnings"].empty(), r["warnings"].dump());
    CHECK(r["size"][0].get<double>() == doctest::Approx(11));
    CHECK(r["staticMargin"].get<double>() > 0.02);
    const Entity root = f.find(r["entity"]);
    CHECK(std::fabs(f.world().get<Transform>(f.child(root, "body"))->rotation.y) == doctest::Approx(180));
    // Wheels are numbered front to back, then left to right, and stand where the model has them.
    const Vec3 nose = f.at(f.child(root, "wheel1")), left = f.at(f.child(root, "wheel2"));
    CHECK(nose.z < left.z);
    CHECK(left.x == doctest::Approx(-1.3f));
    CHECK(nose.y == doctest::Approx(0.3f));
    CHECK(f.world().get<Wheel>(f.child(root, "wheel1"))->radius == doctest::Approx(0.3f));
    CHECK(f.at(f.child(root, "engine")).z < nose.z);
    f.e.step(60 * 4);
    CHECK(up_of(f, root) > 0.98f);
    f.world().get<Vehicle>(root)->throttle = 1.0f;
    for (int i = 0; i < 60 * 40 && f.at(root).y < 30.0f; ++i) {
        f.world().get<Aircraft>(root)->pitch = f.world().get<Aircraft>(root)->airspeed > 35.0f ? 0.6f : 0.0f;
        f.e.step(1);
    }
    CHECK(f.at(root).y >= 30.0f);
    CHECK(std::fabs(f.at(root).x) < 5.0f);
    CHECK(up_of(f, root) > 0.9f);
    f.undo(r);
    CHECK(f.entities() == 1);
}

TEST_CASE("vehicle.create on an entity of parts turns the children that are rotors, and says which do not") {
    Fixture f;
    add_runway(f);
    const auto part = [&](const char* id, const char* parent, Vec3 at, Vec3 size) {
        f.ok("scene.spawn", {{"id", id},
                             {"name", id},
                             {"parent", parent},
                             {"components",
                              {{"Transform", {{"position", {at.x, at.y, at.z}}, {"scale", {size.x, size.y, size.z}}}},
                               {"MeshRenderer", {{"mesh", "cube"}}}}}});
    };
    f.ok("scene.spawn", {{"id", "heli"}, {"name", "heli"}, {"components", {{"Transform", Json::object()}}}});
    part("cabin", "heli", {0, 0.8f, 0}, {1.8f, 1.6f, 4});
    part("rotor", "heli", {0, 2.4f, 0}, {9, 0.05f, 0.3f});
    f.ok("scene.spawn", {{"id", "tailMount"},
                         {"name", "tailMount"},
                         {"parent", "heli"},
                         {"components", {{"Transform", {{"position", {0.2, 1.4, 4.6}}, {"rotation", {0, 0, -90}}}}}}});
    part("tail_rotor", "tailMount", {0, 0, 0}, {1.6f, 0.05f, 0.15f});
    const Json r = f.ok("vehicle.create", {{"entity", "heli"}, {"preset", "helicopter"}});
    CHECK(r["mode"] == "entity");
    CHECK_MESSAGE(r["warnings"].empty(), r["warnings"].dump());
    const Entity root = f.find("heli");
    const Entity back = f.child(root, "tailRotor");
    REQUIRE(f.world().get<Rotor>(back) != nullptr);
    CHECK(f.world().get<Rotor>(back)->visual == f.find("tail_rotor"));
    CHECK(f.world().get<Rotor>(back)->role == RotorRole::Tail);
    f.e.step(60 * 4);
    CHECK(up_of(f, root) > 0.98f);
    f.world().get<Aircraft>(root)->climb = 1.0f;
    f.e.step(60 * 6);
    CHECK(f.at(root).y > 5.0f);
    CHECK(up_of(f, root) > 0.9f);
    CHECK(std::fabs(f.world().get<Transform>(f.find("rotor"))->rotation.y) > 1.0f);
    f.undo(r);
    CHECK(f.world().get<Vehicle>(f.find("heli")) == nullptr);
    CHECK(f.entities() == 6);

    // A blade whose own Y is not the axle would tumble, so it stays and the result says why.
    f.ok("scene.set_component", {{"id", "rotor"}, {"component", "Transform"}, {"fields", {{"rotation", {0, 0, 10}}}}});
    const Json tilted = f.ok("vehicle.create", {{"entity", "heli"}, {"preset", "helicopter"}});
    CHECK(tilted["warnings"].dump().find("does not turn") != std::string::npos);
}

TEST_CASE("vehicle.create makes a small model aeroplane that does not rest on its bump stops") {
    Fixture f;
    add_runway(f);
    const Json r = f.ok("vehicle.create", {{"preset", "lightPlane"}, {"scale", 0.15}, {"position", {0, 0, 0}}});
    CHECK_MESSAGE(r["warnings"].dump().find("too stiff") == std::string::npos, r["warnings"].dump());
    const Entity root = f.find(r["entity"].get<std::string>());
    for (const char* name : {"noseWheel", "mainWheelR", "mainWheelL"}) {
        const Wheel* wheel = f.world().get<Wheel>(f.child(root, name));
        REQUIRE(wheel != nullptr);
        const auto problems = wheel_problems(*wheel);  // what `validate` says of it
        CHECK_MESSAGE(problems.empty(), (problems.empty() ? std::string() : problems.front().message));
    }
}

TEST_CASE("vehicle.create reads a drone's propellers as its rotors, in a plus too") {
    Fixture f;
    add_runway(f);
    const auto part = [&](const char* id, Vec3 at, Vec3 size) {
        f.ok("scene.spawn", {{"id", id},
                             {"name", id},
                             {"parent", "drone"},
                             {"components",
                              {{"Transform", {{"position", {at.x, at.y, at.z}}, {"scale", {size.x, size.y, size.z}}}},
                               {"MeshRenderer", {{"mesh", "cube"}}}}}});
    };
    f.ok("scene.spawn", {{"id", "drone"}, {"name", "drone"}, {"components", {{"Transform", Json::object()}}}});
    part("frame", {0, 0.05f, 0}, {0.2f, 0.1f, 0.2f});
    part("propeller_front", {0, 0.12f, -0.2f}, {0.2f, 0.01f, 0.02f});
    part("propeller_back", {0, 0.12f, 0.2f}, {0.2f, 0.01f, 0.02f});
    part("propeller_right", {0.2f, 0.12f, 0}, {0.2f, 0.01f, 0.02f});
    part("propeller_left", {-0.2f, 0.12f, 0}, {0.2f, 0.01f, 0.02f});
    const Json r = f.ok("vehicle.create", {{"entity", "drone"}, {"preset", "drone"}});
    CHECK_MESSAGE(r["warnings"].empty(), r["warnings"].dump());
    const Entity root = f.find("drone");
    const auto rotor = [&](const char* name) { return f.world().get<Rotor>(f.child(root, name)); };
    for (const char* name : {"rotorF", "rotorB", "rotorR", "rotorL"}) REQUIRE(rotor(name) != nullptr);
    CHECK(rotor("rotorF")->spin == rotor("rotorB")->spin);
    CHECK(rotor("rotorR")->spin == rotor("rotorL")->spin);
    CHECK(rotor("rotorF")->spin != rotor("rotorR")->spin);
    CHECK(rotor("rotorF")->visual == f.find("propeller_front"));
}

TEST_CASE("vehicle.create and apply_preset refuse what does not fit an aircraft, and say what does") {
    Fixture f;
    const std::string typo = f.err("vehicle.create", {{"preset", "helicoptr"}});
    CHECK(typo.find("helicopter") != std::string::npos);
    CHECK(typo.find("aircraft:") != std::string::npos);
    CHECK(f.err("vehicle.create", {{"preset", "drone"}, {"feel", "arcad"}}).find("/feel") != std::string::npos);
    CHECK(f.err("vehicle.create", {{"preset", "drone"}, {"wheels", {"a"}}}).find("/wheels") != std::string::npos);
    CHECK(f.err("vehicle.create", {{"preset", "drone"}, {"dir", "assets/x"}}).find("/dir") != std::string::npos);
    CHECK(f.err("vehicle.create", {{"preset", "drone"}, {"replace", true}}).find("/replace") != std::string::npos);
    CHECK(f.err("vehicle.create", {{"preset", "drone"}, {"sounds", true}}).find("/sounds") != std::string::npos);
    CHECK(f.err("vehicle.create", {{"preset", "drone"}, {"mass", 0.01}}).find("/mass") != std::string::npos);
    CHECK_FALSE(f.call("vehicle.create", {{"preset", "jet"}, {"scale", 1000}}).ok);
    CHECK(f.entities() == 0);

    // A toy of 250 g is a drone too, and a mass or a scale moves the rest with it.
    const Json toy = f.ok("vehicle.create", {{"preset", "drone"}, {"mass", 0.25}, {"dryRun", true}});
    CHECK(toy["mass"].get<double>() == doctest::Approx(0.25));
    const Json half = f.ok("vehicle.create", {{"preset", "lightPlane"}, {"scale", 0.5}, {"dryRun", true}});
    CHECK(half["size"][0].get<double>() == doctest::Approx(5.5));
    CHECK(half["mass"].get<double>() == doctest::Approx(1100.0 / 8));
    CHECK(f.entities() == 0);

    const Json r = f.ok("vehicle.create", {{"preset", "lightPlane"}});
    const std::string id = r["entity"];
    CHECK(f.err("vehicle.create", {{"entity", id}, {"preset", "jet"}}).find("already") != std::string::npos);
    CHECK(f.err("vehicle.create", {{"entity", id}}).find("aircraft") != std::string::npos);
    CHECK(f.err("vehicle.apply_preset", {{"entity", id}, {"preset", "cityCar"}}).find("aircraft") != std::string::npos);
    f.undo(r);
    const Json car = f.ok("vehicle.create", {{"preset", "cityCar"}, {"sounds", false}});
    CHECK(f.err("vehicle.apply_preset", {{"entity", car["entity"]}, {"preset", "jet"}}).find("aircraft") !=
          std::string::npos);
}
