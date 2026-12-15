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
#include "fa/scene/spline.h"
#include "fa/scene/spline_mesh.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/tooling.h"

using namespace fa;
using namespace fa::testing;
namespace stdfs = std::filesystem;

namespace {

const Json kPoints = Json::array({Json{{"position", {0, 0, 0}}, {"mode", "smooth"}},
                                  Json{{"position", {10, 1, 4}}, {"mode", "smooth"}},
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
                {"components", {{"Transform", {{"position", {3, 0, 0}}}},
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

// The mesh the live SplineMesh system makes for `road`.
MeshData live_mesh(const Json& entity) {
    ensure_builtin_components();
    World world;
    SplineMeshCache cache;
    const Entity e = world.create("road", "road");
    const Json& c = entity["components"];
    world.add<Spline>(e).points = c["Spline"]["points"];
    world.get<Spline>(e)->width = c["Spline"].value("width", 1.0f);
    SplineMesh sm;
    sm.profile = c["SplineMesh"].value("profile", std::string("road"));
    if (c["SplineMesh"].contains("kind")) sm.kind = c["SplineMesh"]["kind"] == "cable" ? SplineMeshKind::Cable : sm.kind;
    if (c["SplineMesh"].contains("radius")) sm.radius = c["SplineMesh"]["radius"];
    if (c["SplineMesh"].contains("sag")) sm.sag = c["SplineMesh"]["sag"];
    if (c["SplineMesh"].contains("uScale")) sm.uScale = c["SplineMesh"]["uScale"];
    world.set(e, std::move(sm));
    update_spline_meshes(world, cache, false);
    REQUIRE(world.children(e).size() == 1);
    const MeshRenderer* mr = world.get<MeshRenderer>(world.children(e)[0]);
    REQUIRE(mr != nullptr);
    const MeshStore::Entry* entry = world.meshes().find(mr->mesh);
    REQUIRE(entry != nullptr);
    return entry->data;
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
    CHECK(a.indices == b.indices);
}

}  // namespace

TEST_CASE("spline.bake_mesh: the baked document is the mesh the live SplineMesh makes, vertex for vertex") {
    for (const Json& settings : {Json{{"profile", "road"}},
                                 Json{{"profile", "road"}, {"uScale", 0.5}},
                                 Json{{"kind", "cable"}, {"radius", 0.1}, {"sag", 1.5}}}) {
        BakeProject p;
        const Json entity = road_entity("road", settings);
        p.write_scene(Json::array({entity}));
        const Json r = p.ok(bake_args());
        CHECK(r["space"] == "local");
        CHECK(p.exists("assets/models/road.model.json"));
        CHECK(p.exists("assets/models/road.glb"));
        const MeshData live = live_mesh(entity);
        const ModelBuild baked = baked_mesh(p, "assets/models/road.model.json");
        check_same(live, baked.data);
        // evaluating the document again gives the same mesh
        check_same(baked.data, baked_mesh(p, "assets/models/road.model.json").data);
    }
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
        auto doc = parse_model_doc(Json{{"format", "factoria.model/1"}, {"nodes", Json::array({node})}}, "x.model.json", &issues);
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
