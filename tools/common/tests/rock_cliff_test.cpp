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
    const Json r = p.ok(Json::object({{"scene", p.scene_path},
                                      {"path", "assets/models/ring.model.json"},
                                      {"terrain", "ground"},
                                      {"step", 0.5},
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
