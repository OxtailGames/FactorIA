// The `spline` model operation and spline.bake_mesh (docs/modeling/MODELING_SPLINES.md, "Baking"): the baked document is the mesh the
// live SplineMesh makes, the command's errors, dryRun, LODs and `replace`.
#include <doctest.h>

#include <cmath>
#include <fstream>

#include "asset_test_helpers.h"
#include "fa/core/fs.h"
#include "fa/runtime/spline_mesh_system.h"
#include "fa/scene/components.h"
#include "fa/scene/model_doc.h"
#include "fa/scene/serialize.h"
#include "fa/scene/spline.h"
#include "fa/scene/spline_mesh.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/tooling.h"

using namespace fa;
using namespace fa::testing;
namespace stdfs = std::filesystem;

namespace {

const Json kPoints =
    Json::array({Json{{"position", {0, 0, 0}}, {"mode", "smooth"}}, Json{{"position", {10, 1, 4}}, {"mode", "smooth"}},
                 Json{{"position", {20, 0, 0}}, {"mode", "smooth"}}});

// A long winding cable: enough triangles for the LOD chain to make lower levels.
Json dense_entity(const char* name, Json extra = Json::object()) {
    Json points = Json::array();
    for (int i = 0; i < 24; ++i)
        points.push_back(Json{{"position", {i * 4.0, 0.0, 3.0 * std::sin(i * 0.7)}}, {"mode", "smooth"}});
    Json sm = {{"kind", "cable"}, {"radius", 0.1}, {"sides", 16}, {"sag", 0}};
    for (auto it = extra.begin(); it != extra.end(); ++it) sm[it.key()] = it.value();
    return Json{{"id", name}, {"name", name}, {"components", {{"Spline", {{"points", points}}}, {"SplineMesh", sm}}}};
}

Json road_entity(const char* name, Json splineMesh = {{"profile", "road"}}) {
    return Json{{"id", name},
                {"name", name},
                {"components",
                 {{"Transform", {{"position", {3, 0, 0}}}},
                  {"Spline", {{"points", kPoints}, {"width", 4}}},
                  {"SplineMesh", splineMesh}}}};
}

struct BakeProject {
    ScratchShareHome home;
    TempDir tmp;
    std::string dir;
    CommandRegistry reg;
    BakeProject() {
        dir = tmp.str();
        REQUIRE(create_project(dir, "3d-empty").ok());
        register_tooling_commands(reg, dir);
    }
    stdfs::path file(const std::string& rel) const {
        return stdfs::path(dir) / stdfs::path(std::u8string(rel.begin(), rel.end()));
    }
    bool exists(const std::string& rel) const { return stdfs::exists(file(rel)); }
    void write_scene(const Json& entities, const std::string& rel = "scenes/bake.scene.json") const {
        stdfs::create_directories(file(rel).parent_path());
        std::ofstream(file(rel), std::ios::binary)
            << Json{{"format", "factoria.scene/1"}, {"entities", entities}}.dump(2);
    }
    Json scene(const std::string& rel = "scenes/bake.scene.json") const {
        return parse_json(read_all(file(rel)), rel).value();
    }
    CommandResult call(const Json& args) const { return reg.call("spline.bake_mesh", args); }
    void ok_command(const std::string& name, const Json& args) const {
        CommandResult r = reg.call(name, args);
        REQUIRE_MESSAGE(r.ok, r.error.dump());
    }
    Json ok(const Json& args) const {
        CommandResult r = call(args);
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result;
    }
    std::string error(const Json& args) const {
        CommandResult r = call(args);
        REQUIRE_FALSE(r.ok);
        return r.error.dump();
    }
};

Json bake_args(const Json& extra = Json::object()) {
    Json a = {{"scene", "scenes/bake.scene.json"}, {"entity", "road"}, {"output", "assets/models/road.model.json"}};
    for (auto it = extra.begin(); it != extra.end(); ++it) a[it.key()] = it.value();
    return a;
}

bool has(const std::string& s, const std::string& needle) { return s.find(needle) != std::string::npos; }

// The mesh the live SplineMesh system makes for the entity `id` of these entities (the whole scene is loaded, so junctions trim it).
MeshData live_mesh(const Json& entities, const char* id = "road") {
    ensure_builtin_components();
    World world;
    SplineMeshCache cache;
    const LoadReport report = load_scene(world, Json{{"format", "factoria.scene/1"}, {"entities", entities}}, "test");
    REQUIRE_MESSAGE(report.ok(), report.summary());
    update_spline_meshes(world, cache, false);
    const Entity e = world.find(id);
    REQUIRE(e != kNullEntity);
    REQUIRE(world.children(e).size() >= 1);
    for (Entity child : world.children(e)) {
        const MeshRenderer* mr = world.get<MeshRenderer>(child);
        if (!mr) continue;
        const MeshStore::Entry* entry = world.meshes().find(mr->mesh);
        REQUIRE(entry != nullptr);
        return entry->data;
    }
    FAIL("the entity has no mesh child");
    return {};
}

ModelBuild baked_mesh(const BakeProject& p, const std::string& rel) {
    auto json = parse_json(read_all(p.file(rel)), rel);
    REQUIRE(json.ok());
    auto doc = parse_model_doc(*json, rel);
    REQUIRE_MESSAGE(doc.ok(), (doc.ok() ? std::string() : doc.error().message));
    auto built = evaluate_model(*doc);
    REQUIRE_MESSAGE(built.ok(), (built.ok() ? std::string() : built.error().message));
    return *built;
}

void check_same(const MeshData& a, const MeshData& b) {
    REQUIRE(a.positions.size() == b.positions.size());
    REQUIRE(a.uvs.size() == b.uvs.size());
    REQUIRE(a.indices.size() == b.indices.size());
    for (std::size_t i = 0; i < a.positions.size(); ++i) CHECK(std::fabs(a.positions[i] - b.positions[i]) < 1e-5f);
    for (std::size_t i = 0; i < a.uvs.size(); ++i) CHECK(std::fabs(a.uvs[i] - b.uvs[i]) < 1e-5f);
    REQUIRE(a.normals.size() == b.normals.size());
    for (std::size_t i = 0; i < a.normals.size(); ++i) CHECK(std::fabs(a.normals[i] - b.normals[i]) < 1e-5f);
    CHECK(a.indices == b.indices);
}

}  // namespace

TEST_CASE("spline.bake_mesh: the baked document is the mesh the live SplineMesh makes, vertex for vertex") {
    Json closed = road_entity("road", {{"profile", "wall"}});
    closed["components"]["Spline"]["closed"] = true;
    Json flat = road_entity("road", {{"profile", "road"}});
    flat["components"]["Spline"]["space"] = "2d";
    Json ranged = road_entity("road", {{"profile", "road"}, {"rangeStart", 3.0}, {"rangeEnd", 15.5}});
    Json repeat =
        road_entity("road", {{"kind", "repeat"}, {"piece", "assets/models/post.model.json"}, {"spacing", 2.0}});
    Json cable = road_entity("road", {{"kind", "cable"}, {"radius", 0.1}, {"sag", 1.5}});
    Json scaled = road_entity("road", {{"profile", "road"}, {"uScale", 0.5}});
    for (const Json& entity : {road_entity("road"), scaled, cable, closed, flat, ranged, repeat}) {
        BakeProject p;
        p.ok_command("model.create", {{"path", "assets/models/post.model.json"},
                                      {"nodes", Json::array({Json{{"op", "box"}, {"id", "b"}}})},
                                      {"bake", false}});
        const stdfs::path savedRoot = fs::project_root();
        fs::set_project_root(p.dir);
        p.write_scene(Json::array({entity}));
        const Json r = p.ok(bake_args());
        CHECK(r["space"] == "local");
        CHECK(p.exists("assets/models/road.model.json"));
        CHECK(p.exists("assets/models/road.glb"));
        const MeshData live = live_mesh(Json::array({entity}));
        const ModelBuild baked = baked_mesh(p, "assets/models/road.model.json");
        check_same(live, baked.data);
        // evaluating the document again gives the same mesh
        check_same(baked.data, baked_mesh(p, "assets/models/road.model.json").data);
        fs::set_project_root(savedRoot);
    }
}

TEST_CASE("spline.bake_mesh: a road that meets a junction is baked trimmed like the live one, and replace refuses") {
    Json other = road_entity("other");
    other["components"]["Transform"]["position"] = Json::array({20, 0, 0});
    other["components"]["Spline"]["points"] = Json::array(
        {Json{{"position", {0, 0, 0}}, {"mode", "corner"}}, Json{{"position", {20, 0, 0}}, {"mode", "corner"}}});
    Json road = road_entity("road");
    road["components"]["Spline"]["points"] = Json::array(
        {Json{{"position", {0, 0, 0}}, {"mode", "corner"}}, Json{{"position", {20, 0, 0}}, {"mode", "corner"}}});
    road["components"]["Transform"]["position"] = Json::array({0, 0, 0});
    other["components"]["Spline"]["points"] = Json::array(
        {Json{{"position", {0, 0, 0}}, {"mode", "corner"}}, Json{{"position", {20, 0, 0}}, {"mode", "corner"}}});
    other["components"]["Transform"] = {{"position", {20, 0, 0}}};
    Json junction = {{"id", "junction"},
                     {"name", "junction"},
                     {"components",
                      {{"Transform", {{"position", {20, 0, 0}}}},
                       {"SplineJunction",
                        {{"arms", Json::array({Json{{"spline", "road"}, {"end", "end"}},
                                               Json{{"spline", "other"}, {"end", "start"}}})}}}}}};
    const Json entities = Json::array({road, other, junction});
    BakeProject p;
    p.write_scene(entities);
    p.ok(bake_args());
    const MeshData live = live_mesh(entities);
    const ModelBuild baked = baked_mesh(p, "assets/models/road.model.json");
    check_same(live, baked.data);
    // the junction really cut it: the whole 20 m road would reach x = 20
    CHECK(live.bmax.x < 19.9f);
    const std::string err = p.error(bake_args({{"replace", true}, {"overwrite", true}}));
    CHECK(has(err, "junction_trim"));
    CHECK(has(err, "/entities/2/components/SplineJunction/arms/0"));
    CHECK(has(err, "junction"));
}

TEST_CASE("spline.bake_mesh: dryRun measures and writes nothing") {
    BakeProject p;
    p.write_scene(Json::array({road_entity("road")}));
    const std::string before = read_all(p.file("scenes/bake.scene.json"));
    const Json r = p.ok(bake_args({{"dryRun", true}, {"replace", true}}));
    CHECK(r["dryRun"] == true);
    CHECK(r["vertices"].get<int>() > 4);
    CHECK_FALSE(p.exists("assets/models/road.model.json"));
    CHECK_FALSE(p.exists("assets/models/road.glb"));
    CHECK(read_all(p.file("scenes/bake.scene.json")) == before);
}

TEST_CASE("spline.bake_mesh: lods writes the lower levels and a prefab with the chain") {
    BakeProject p;
    p.write_scene(Json::array({dense_entity("road")}));
    const Json r = p.ok(bake_args({{"lods", 2}}));
    CHECK(p.exists("assets/models/road.glb"));
    CHECK(p.exists("assets/models/road.lod1.glb"));
    CHECK(has(r.dump(), "lod"));
}

TEST_CASE("spline.bake_mesh: replace swaps the SplineMesh for a MeshRenderer and a second run changes nothing") {
    BakeProject p;
    Json e = dense_entity("road", {{"material", "assets/road.material.json"}, {"castShadows", false}});
    p.write_scene(Json::array({e}));
    const Json r = p.ok(bake_args({{"replace", true}, {"collider", "mesh"}, {"lods", 1}}));
    CHECK(r["replaced"] == true);
    const Json after = p.scene();
    const Json& c = after["entities"][0]["components"];
    CHECK_FALSE(c.contains("SplineMesh"));
    CHECK(c["Spline"]["points"].size() == 24);
    REQUIRE(c.contains("MeshRenderer"));
    CHECK(c["MeshRenderer"]["mesh"] == "assets/models/road.glb");
    CHECK(c["MeshRenderer"]["material"] == "assets/road.material.json");
    CHECK(c["MeshRenderer"]["castShadows"] == false);
    CHECK(c["MeshRenderer"].contains("lods"));
    CHECK(c["RigidBody3D"]["type"] == "static");
    CHECK(c["Collider3D"]["shape"] == "mesh");
    CHECK(c["Collider3D"]["mesh"] == "assets/models/road.glb");

    const std::string sceneText = read_all(p.file("scenes/bake.scene.json"));
    const Json again = p.ok(bake_args({{"replace", true}, {"collider", "mesh"}, {"lods", 1}}));
    CHECK(again["replaced"] == false);
    CHECK(again["alreadyReplaced"] == true);
    CHECK(read_all(p.file("scenes/bake.scene.json")) == sceneText);
}

TEST_CASE("spline.bake_mesh: errors name the pointer, the closest entity and the component to add") {
    BakeProject p;
    Json noMesh = {{"id", "bare"}, {"name", "bare"}, {"components", {{"Spline", {{"points", kPoints}}}}}};
    Json noSpline = {{"id", "lonely"}, {"name", "lonely"}, {"components", {{"SplineMesh", {{"profile", "road"}}}}}};
    Json other = road_entity("other");
    other["components"]["SplineMesh"]["spline"] = "road";
    p.write_scene(Json::array({road_entity("road"), noMesh, noSpline, other}));

    const std::string typo = p.error(bake_args({{"entity", "raod"}}));
    CHECK(has(typo, "/entity"));
    CHECK(has(typo, "road"));
    CHECK(has(p.error(bake_args({{"entity", "bare"}})), "no SplineMesh"));
    const std::string ns = p.error(bake_args({{"entity", "lonely"}}));
    CHECK(has(ns, "no Spline component"));
    CHECK(has(p.error(bake_args({{"output", "assets/models/road.glb"}})), ".model.json"));
    CHECK(has(p.error(bake_args({{"scene", "scenes/none.scene.json"}})), "/scene"));
    CHECK(has(p.error(bake_args({{"collider", "pieces"}})), "/collider"));
    CHECK(has(p.error(bake_args({{"collider", "mesh"}})), "replace"));
    CHECK(has(p.error(bake_args({{"lods", 99}})), "/lods"));
    // a SplineMesh that follows another entity cannot become a MeshRenderer of its own entity
    CHECK(has(p.error(bake_args({{"entity", "other"}, {"replace", true}})), "/replace"));
    // nothing was written by any of them
    CHECK_FALSE(p.exists("assets/models/road.model.json"));

    // a document that exists is not replaced without overwrite
    p.ok(bake_args());
    CHECK(has(p.error(bake_args()), "overwrite"));
    p.ok(bake_args({{"overwrite", true}}));
}

TEST_CASE("model document: a spline node checks its points and settings with a JSON pointer") {
    auto check = [](Json node) {
        node["op"] = "spline";
        node["id"] = "s";
        std::vector<ModelIssue> issues;
        auto doc = parse_model_doc(Json{{"format", "factoria.model/1"}, {"nodes", Json::array({node})}}, "x.model.json",
                                   &issues);
        std::string all;
        for (const ModelIssue& i : issues) all += i.pointer + " " + i.message + "\n";
        return std::pair<bool, std::string>(doc.ok(), all);
    };
    CHECK(check({{"points", kPoints}}).first);
    const auto few = check({{"points", Json::array({kPoints[0]})}});
    CHECK_FALSE(few.first);
    CHECK(has(few.second, "/nodes/0/points"));
    const auto closed = check({{"points", Json::array({kPoints[0], kPoints[1]})}, {"closed", true}});
    CHECK_FALSE(closed.first);
    const auto bad = check({{"points", kPoints}, {"profile", "raod"}});
    CHECK_FALSE(bad.first);
    CHECK(has(bad.second, "/nodes/0/profile"));
}

TEST_CASE("spline.bake_mesh: replace keeps the collider of the live component, keeps what the entity has, and refuses "
          "a renderer of another mesh") {
    Json e = dense_entity("road", {{"collider", "segments"}});
    BakeProject p;
    p.write_scene(Json::array({e}));
    const std::string before = read_all(p.file("scenes/bake.scene.json"));
    // dryRun with replace leaves the scene byte for byte
    const Json dry = p.ok(bake_args({{"replace", true}, {"dryRun", true}}));
    CHECK(dry["wouldReplace"] == true);
    CHECK(read_all(p.file("scenes/bake.scene.json")) == before);
    // the live collider became a mesh collider, with a note
    const Json r = p.ok(bake_args({{"replace", true}}));
    CHECK(has(r.dump(), "static mesh collider"));
    CHECK(p.scene()["entities"][0]["components"]["Collider3D"]["shape"] == "mesh");

    // a collider the entity has is kept, a non-static body is reported
    Json f = dense_entity("road");
    f["components"]["RigidBody3D"] = {{"type", "dynamic"}};
    BakeProject q;
    q.write_scene(Json::array({f}));
    const Json rq = q.ok(bake_args({{"replace", true}, {"collider", "mesh"}}));
    CHECK(has(rq["warnings"].dump(), "not static"));

    // a collider that is dropped is said
    Json g = dense_entity("road", {{"collider", "pieces"}});
    BakeProject w;
    w.write_scene(Json::array({g}));
    CHECK(has(w.ok(bake_args({{"replace", true}}))["warnings"].dump(), "pieces"));

    // another mesh already on the entity is not overwritten
    Json h = dense_entity("road");
    h["components"]["MeshRenderer"] = {{"mesh", "assets/models/other.glb"}};
    BakeProject m;
    m.write_scene(Json::array({h}));
    CHECK(has(m.error(bake_args({{"replace", true}})), "existing_mesh_renderer"));
    CHECK_FALSE(m.exists("assets/models/road.model.json"));

    // a SplineMesh.spline that names the entity by its other name is the entity itself
    Json k = dense_entity("road");
    k["components"]["SplineMesh"]["spline"] = "road";
    k["id"] = "road-id";
    BakeProject n;
    n.write_scene(Json::array({k}));
    n.ok(bake_args({{"entity", "road-id"}, {"replace", true}}));
}
