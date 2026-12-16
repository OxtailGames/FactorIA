// rock.cliff (docs/modeling/MODELING_SHAPES.md, "Cliffs"): the document it writes along a Spline and along the edge of a Terrain3D, the bake,
// the entity put in the scene, determinism and the errors with their JSON pointers.
#include <doctest.h>

#include <cmath>
#include <filesystem>

#include "asset_test_helpers.h"
#include "fa/core/fs.h"
#include "fa/scene/model_doc.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/tooling.h"

using namespace fa;
using namespace fa::testing;
namespace stdfs = std::filesystem;

namespace {

struct CliffProject {
    ScratchShareHome home;
    TempDir tmp;
    std::string dir;
    CommandRegistry reg;
    CliffProject() {
        dir = tmp.str();
        REQUIRE(create_project(dir, "3d-empty").ok());
        register_tooling_commands(reg, dir);
        Json scene = Json::object(
            {{"format", "factoria.scene/1"},
             {"entities",
              Json::array(
                  {Json::object(
                       {{"id", "ridge"},
                        {"name", "Ridge"},
                        {"components",
                         Json::object(
                             {{"Transform", Json::object({{"position", Json::array({10, 5, 0})}})},
                              {"Spline",
                               Json::object(
                                   {{"points",
                                     Json::array({Json::object({{"position", Json::array({0, 0, 0})}}),
                                                  Json::object({{"position", Json::array({20, 2, 0})}}),
                                                  Json::object({{"position", Json::array({40, 2, 15})}})})}})}})}}),
                   Json::object({{"id", "ground"},
                                 {"name", "Ground"},
                                 {"components",
                                  Json::object({{"Transform", Json::object({{"position", Json::array({0, 0, 0})}})},
                                                {"Terrain", Json::object({{"size", Json::array({60, 60})},
                                                                          {"heightOffset", 3}})}})}})})}});
        write(scene_path, scene.dump(2));
    }
    const std::string scene_path = "scenes/cliffs.scene.json";
    stdfs::path file(const std::string& rel) const {
        return stdfs::path(dir) / stdfs::path(std::u8string(rel.begin(), rel.end()));
    }
    void write(const std::string& rel, const std::string& text) const { write_all(file(rel), text); }
    bool exists(const std::string& rel) const { return stdfs::exists(file(rel)); }
    Json call(const Json& args) const { return reg.call("rock.cliff", args).result; }
    Json ok(const Json& args) const {
        CommandResult r = reg.call("rock.cliff", args);
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result;
    }
    CommandResult fails(const Json& args) const { return reg.call("rock.cliff", args); }
};

bool has(const std::string& s, const std::string& needle) { return s.find(needle) != std::string::npos; }

// Adds a Terrain entity `id` (size x size metres) to the scene of the project; `heightmap` names its file ("" = flat).
void add_terrain(CliffProject& p, const std::string& id, double size, const std::string& heightmap,
                 double heightScale) {
    Json scene = parse_json(read_all(p.file(p.scene_path)), "scene").value();
    Json terrain = Json::object({{"size", Json::array({size, size})}, {"heightOffset", 1}});
    if (!heightmap.empty()) {
        terrain["heightmap"] = heightmap;
        terrain["heightScale"] = heightScale;
    }
    scene["entities"].push_back(Json::object(
        {{"id", id},
         {"name", id},
         {"components",
          Json::object({{"Transform", Json::object({{"position", Json::array({0, 0, 0})}})}, {"Terrain", terrain}})}}));
    p.write(p.scene_path, scene.dump(2));
}

}  // namespace

TEST_CASE("rock.cliff: a Spline becomes a cliff document, a baked mesh with a LOD1 and an entity in the scene") {
    CliffProject p;
    const Json r = p.ok(Json::object({{"scene", p.scene_path},
                                      {"path", "assets/models/ridge.model.json"},
                                      {"spline", "ridge"},
                                      {"height", 6},
                                      {"depth", 2.5},
                                      {"step", 6}}));
    CHECK(r["placed"] == true);
    CHECK(r["triangles"].get<int>() > 200);
    CHECK(r["points"].get<int>() >= 5);
    // the entity stands at the first point, in world space (the spline's own transform counts)
    CHECK(r["position"][0].get<double>() == doctest::Approx(10));
    CHECK(r["position"][1].get<double>() == doctest::Approx(5));
    CHECK(p.exists("assets/models/ridge.model.json"));
    CHECK(p.exists("assets/models/ridge.glb"));
    CHECK(p.exists("assets/models/ridge.lod1.glb"));
    const std::string doc = read_all(p.file("assets/models/ridge.model.json"));
    CHECK(has(doc, "\"cliff\""));
    CHECK(has(doc, "strata"));
    const std::string scene = read_all(p.file(p.scene_path));
    CHECK(has(scene, "\"cliff\""));
    CHECK(has(scene, "ridge.glb"));
    CHECK(has(scene, "Collider3D"));
    // a second cliff in the same scene gets its own id
    const Json again =
        p.ok(Json::object({{"scene", p.scene_path}, {"path", "assets/models/ridge2.model.json"}, {"spline", "ridge"}}));
    CHECK(again["entity"] == "cliff_2");
}

TEST_CASE("rock.cliff: the same arguments give the same document and the same mesh bytes") {
    CliffProject a, b;
    const Json args = Json::object({{"scene", "scenes/cliffs.scene.json"},
                                    {"path", "assets/models/c.model.json"},
                                    {"spline", "ridge"},
                                    {"seed", 4}});
    a.ok(args);
    b.ok(args);
    CHECK(read_all(a.file("assets/models/c.model.json")) == read_all(b.file("assets/models/c.model.json")));
    CHECK(read_all(a.file("assets/models/c.glb")) == read_all(b.file("assets/models/c.glb")));
}

TEST_CASE("rock.cliff: the edge of a terrain follows its height, and place:false leaves the scene alone") {
    CliffProject p;
    const std::string before = read_all(p.file(p.scene_path));
    const Json r = p.ok(Json::object({{"scene", p.scene_path},
                                      {"path", "assets/models/edge.model.json"},
                                      {"terrain", "ground"},
                                      {"edge", "north"},
                                      {"height", 5},
                                      {"place", false},
                                      {"strata", false}}));
    CHECK(r["placed"] == false);
    CHECK(read_all(p.file(p.scene_path)) == before);
    // the north edge is z = -30 (inset half the depth = 1.5), at the terrain's flat height 3
    CHECK(r["position"][1].get<double>() == doctest::Approx(3));
    CHECK(r["position"][2].get<double>() == doctest::Approx(-28.5));
    CHECK(r["components"].contains("MeshRenderer"));
    CHECK(!has(read_all(p.file("assets/models/edge.model.json")), "strata"));
}

TEST_CASE("rock.cliff: a long line raises the step and says so; dryRun writes nothing") {
    CliffProject p;
    // a 24 m square is a 96 m ring: 192 points at step 0.5, three times the cap of 64 (a small terrain keeps a Debug build quick)
    add_terrain(p, "plot", 24, "", 0);
    const Json r = p.ok(Json::object({{"scene", p.scene_path},
                                      {"path", "assets/models/ring.model.json"},
                                      {"terrain", "plot"},
                                      {"step", 0.5},
                                      {"voxelSize", 0.5},
                                      {"dryRun", true}}));
    CHECK(r["points"].get<int>() <= 64);
    CHECK(r["step"].get<double>() > 0.5);
    REQUIRE(r.contains("warnings"));
    CHECK(has(r["warnings"][0].get<std::string>(), "step was raised"));
    CHECK(!p.exists("assets/models/ring.model.json"));
}

TEST_CASE("rock.cliff: mistakes name the argument and suggest the fix") {
    CliffProject p;
    auto message = [&](Json args) {
        args["scene"] = p.scene_path;
        args["path"] = "assets/models/x.model.json";
        CommandResult r = p.fails(args);
        REQUIRE_FALSE(r.ok);
        return r.error.dump();
    };
    CHECK(has(message(Json::object({{"spline", "rigde"}})), "ridge"));
    CHECK(has(message(Json::object({})), "neither"));
    CHECK(has(message(Json::object({{"spline", "ridge"}, {"terrain", "ground"}})), "both"));
    CHECK(has(message(Json::object({{"terrain", "ground"}, {"edge", "nort"}})), "north"));
    CHECK(has(message(Json::object({{"spline", "ground"}})), "no Spline"));
    CHECK(has(message(Json::object({{"spline", "ridge"}, {"height", 900}})), "/height"));
    CHECK(has(message(Json::object({{"spline", "ridge"}, {"voxelSize", 0.01}, {"height", 150}, {"step", 40}})),
              "voxelSize"));
}

TEST_CASE("rock.cliff: a long spline up a slope (30 m of climb) bakes with the automatic voxelSize") {
    CliffProject p;
    Json scene = parse_json(read_all(p.file(p.scene_path)), "scene").value();
    scene["entities"].push_back(Json::object(
        {{"id", "slope"},
         {"name", "Slope"},
         {"components",
          Json::object(
              {{"Transform", Json::object({{"position", Json::array({0, 0, 0})}})},
               {"Spline", Json::object({{"points", Json::array({Json::object({{"position", Json::array({0, 0, 0})}}),
                                                                Json::object({{"position", Json::array({50, 15, 5})}}),
                                                                Json::object({{"position",
                                                                               Json::array({100, 30, 0})}})})}})}})}}));
    p.write(p.scene_path, scene.dump(2));
    const Json r =
        p.ok(Json::object({{"scene", p.scene_path}, {"path", "assets/models/slope.model.json"}, {"spline", "slope"}}));
    CHECK(r["triangles"].get<int>() > 200);
    CHECK(p.exists("assets/models/slope.glb"));
}

TEST_CASE("rock.cliff: no two consecutive points of the line sit closer than a quarter of a step") {
    CliffProject p;
    Json scene = parse_json(read_all(p.file(p.scene_path)), "scene").value();
    Json ring = Json::object(
        {{"id", "loop"},
         {"name", "Loop"},
         {"components",
          Json::object(
              {{"Transform", Json::object({{"position", Json::array({0, 0, 0})}})},
               {"Spline",
                Json::object({{"closed", true},
                              {"points", Json::array({Json::object({{"position", Json::array({0, 0, 0})}}),
                                                      Json::object({{"position", Json::array({13, 0, 0})}}),
                                                      Json::object({{"position", Json::array({13, 0, 9})}}),
                                                      Json::object({{"position", Json::array({0, 0, 9})}})})}})}})}});
    scene["entities"].push_back(ring);
    p.write(p.scene_path, scene.dump(2));
    for (double step : {3.0, 4.0, 5.0, 6.0}) {
        const Json r = p.ok(Json::object({{"scene", p.scene_path},
                                          {"path", "assets/models/loop.model.json"},
                                          {"spline", "loop"},
                                          {"step", step},
                                          {"overwrite", true},
                                          {"strata", false}}));
        const Json doc = parse_json(read_all(p.file("assets/models/loop.model.json")), "doc").value();
        const Json& pts = doc["nodes"][0]["points"];
        REQUIRE(pts.size() >= 3);
        for (std::size_t k = 1; k < pts.size(); ++k) {
            double d2 = 0;
            for (int c = 0; c < 3; ++c) {
                const double dd = pts[k][c].get<double>() - pts[k - 1][c].get<double>();
                d2 += dd * dd;
            }
            CHECK_MESSAGE(std::sqrt(d2) >= 0.25 * r["step"].get<double>() - 1e-3, "step ", step, " point ", k);
        }
        // a closed line ends where it began
        CHECK(pts.front() == pts.back());
    }
}

TEST_CASE("rock.cliff: the whole edge of a terrain (edge all) bakes into a closed ring with a mesh collider") {
    CliffProject p;
    add_terrain(p, "plot", 24, "", 0);
    const Json r = p.ok(Json::object({{"scene", p.scene_path},
                                      {"path", "assets/models/ring.model.json"},
                                      {"terrain", "plot"},
                                      {"edge", "all"},
                                      {"height", 4},
                                      {"depth", 2},
                                      {"step", 6},
                                      {"strata", false}}));
    CHECK(r["placed"] == true);
    CHECK(r["triangles"].get<int>() > 200);
    CHECK(p.exists("assets/models/ring.glb"));
    CHECK(p.exists("assets/models/ring.lod1.glb"));
    // the line goes round the four corners and ends where it began; the document keeps the corners as points
    const Json doc = parse_json(read_all(p.file("assets/models/ring.model.json")), "doc").value();
    const Json& pts = doc["nodes"][0]["points"];
    REQUIRE(pts.size() >= 5);
    CHECK(pts.front() == pts.back());
    // the scene entity carries the mesh and a mesh collider of the baked file
    const Json scene = parse_json(read_all(p.file(p.scene_path)), "scene").value();
    bool collider = false;
    for (const Json& e : scene["entities"])
        if (e.value("id", std::string()) == r["entity"].get<std::string>() && e["components"].contains("Collider3D"))
            collider = e["components"]["Collider3D"].value("mesh", std::string()) == "assets/models/ring.glb";
    CHECK(collider);
    // the ring is one closed surface where its two ends meet (the corner pads close the sampled field), with no hole in it
    CommandResult info = p.reg.call("model.info", Json::object({{"path", "assets/models/ring.model.json"}}));
    REQUIRE_MESSAGE(info.ok, info.error.dump());
    CHECK(info.result["measurements"]["closed"] == true);
    CHECK(info.result["measurements"]["boundaryEdges"].get<int>() == 0);
}

TEST_CASE("rock.cliff: along the edge of a terrain with a real heightmap the line follows the ground") {
    CliffProject p;
    // 33 x 33 raw 16-bit samples, a ramp rising along x: 0 at the west edge, white at the east one
    std::string raw;
    for (int row = 0; row < 33; ++row)
        for (int col = 0; col < 33; ++col) {
            const int v = col * 65535 / 32;
            raw.push_back(char(v & 0xff));
            raw.push_back(char((v >> 8) & 0xff));
        }
    p.write("assets/terrain/ramp.r16", raw);
    add_terrain(p, "hill", 40, "assets/terrain/ramp.r16", 20);
    const Json r = p.ok(Json::object({{"scene", p.scene_path},
                                      {"path", "assets/models/hillwall.model.json"},
                                      {"terrain", "hill"},
                                      {"edge", "north"},
                                      {"height", 4},
                                      {"step", 5},
                                      {"strata", false},
                                      {"bake", false},
                                      {"place", false}}));
    // the entity stands at the north-west end, 1.5 m in (half the default depth 3), on the ground there
    CHECK(r["position"][0].get<double>() == doctest::Approx(-18.5));
    const double west = r["position"][1].get<double>();
    CHECK(west > 1.0);  // heightOffset 1 plus the ramp at x = -18.5 (0.75 m)
    CHECK(west < 3.5);
    const Json doc = parse_json(read_all(p.file("assets/models/hillwall.model.json")), "doc").value();
    const Json& pts = doc["nodes"][0]["points"];
    REQUIRE(pts.size() >= 3);
    // points are relative to the first: the last one is 37 m east and about 19.5 m higher
    CHECK(pts.back()[0].get<double>() == doctest::Approx(37.0).epsilon(0.02));
    CHECK(pts.back()[1].get<double>() > 15.0);
    CHECK(pts.back()[1].get<double>() < 20.0);
    for (std::size_t k = 1; k < pts.size(); ++k) CHECK(pts[k][1].get<double>() > pts[k - 1][1].get<double>());
}
