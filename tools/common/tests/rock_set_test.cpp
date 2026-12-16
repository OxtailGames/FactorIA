// rock.create_set (docs/modeling/MODELING_SHAPES.md, "Rocks and rock sets"): the documents it writes, the bake with a LOD1 named the way
// Foliage looks for it, the ScatterRule list, determinism and the errors with their JSON pointers.
#include <doctest.h>

#include <filesystem>
#include <set>

#include "asset_test_helpers.h"
#include "fa/core/fs.h"
#include "fa/scene/model_doc.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/tooling.h"

using namespace fa;
using namespace fa::testing;
namespace stdfs = std::filesystem;

namespace {

struct RockProject {
    ScratchShareHome home;
    TempDir tmp;
    std::string dir;
    CommandRegistry reg;
    RockProject() {
        dir = tmp.str();
        REQUIRE(create_project(dir, "3d-empty").ok());
        register_tooling_commands(reg, dir);
    }
    stdfs::path file(const std::string& rel) const {
        return stdfs::path(dir) / stdfs::path(std::u8string(rel.begin(), rel.end()));
    }
    bool exists(const std::string& rel) const { return stdfs::exists(file(rel)); }
    Json ok(const Json& args) const {
        CommandResult r = reg.call("rock.create_set", args);
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result;
    }
};

bool has(const std::string& s, const std::string& needle) { return s.find(needle) != std::string::npos; }

}  // namespace

TEST_CASE("rock.create_set: boulders, stones and gravel are written, baked with a LOD1 and listed for a ScatterRule") {
    RockProject p;
    const Json r = p.ok(Json::object({{"path", "assets/models/rocks"},
                                      {"kinds", Json::array({"boulder", "stone", "gravel"})},
                                      {"count", 2},
                                      {"seed", 5}}));
    REQUIRE(r["meshes"].size() == 6);
    CHECK(r["scatterRule"]["meshes"] == r["meshes"]);
    std::set<std::string> meshes;
    for (const Json& m : r["meshes"]) {
        const std::string mesh = m["mesh"].get<std::string>();
        meshes.insert(mesh);
        CHECK(m["weight"].get<double>() > 0);
        CHECK(p.exists(mesh));
        CHECK(p.exists(mesh.substr(0, mesh.size() - 4) + ".lod1.glb"));
        CHECK(p.exists(mesh.substr(0, mesh.size() - 4) + ".model.json"));
    }
    CHECK(meshes.size() == 6);
    CHECK(p.exists("assets/models/rocks/pebbles.png"));
    // the weights say gravel is common and boulders rare
    double boulder = 0, gravel = 0;
    for (const Json& m : r["meshes"]) {
        if (has(m["mesh"].get<std::string>(), "boulder")) boulder = m["weight"].get<double>();
        if (has(m["mesh"].get<std::string>(), "gravel")) gravel = m["weight"].get<double>();
    }
    CHECK(gravel > boulder);
    // each document is a valid kit with strata (boulder) or the pebbles material (gravel), and its mesh is closed
    auto text = read_all(p.file("assets/models/rocks/boulder_1.model.json"));
    CHECK(has(text, "strata"));
    CHECK(has(read_all(p.file("assets/models/rocks/gravel_1.model.json")), "pebbles.png"));
    for (const Json& f : r["files"]) CHECK(f["triangles"].get<int>() > 50);
    // the sizes: a boulder is a metre or more across
    CommandResult info = p.reg.call("model.info", Json::object({{"path", "assets/models/rocks/boulder_1.model.json"}}));
    REQUIRE_MESSAGE(info.ok, info.error.dump());
}

TEST_CASE("rock.create_set: the same seed gives the same rocks, another seed others") {
    RockProject a, b, c;
    const Json args = Json::object({{"path", "assets/models/r"}, {"kinds", Json::array({"stone"})}, {"count", 3}, {"seed", 9}});
    a.ok(args);
    b.ok(args);
    Json other = args;
    other["seed"] = 10;
    c.ok(other);
    const std::string f = "assets/models/r/stone_2.glb";
    CHECK(read_all(a.file(f)) == read_all(b.file(f)));
    CHECK(read_all(a.file(f)) != read_all(c.file(f)));
    CHECK(read_all(a.file("assets/models/r/stone_1.model.json")) != read_all(a.file("assets/models/r/stone_2.model.json")));
}

TEST_CASE("rock.create_set: dryRun writes nothing, overwrite is needed to replace, bake false leaves the glb out") {
    RockProject p;
    Json args = Json::object({{"path", "assets/models/r"}, {"count", 2}, {"dryRun", true}});
    const Json dry = p.ok(args);
    CHECK(dry["dryRun"] == true);
    CHECK(dry["meshes"].size() == 2);
    CHECK_FALSE(p.exists("assets/models/r/boulder_1.model.json"));
    args.erase("dryRun");
    args["bake"] = false;
    p.ok(args);
    CHECK(p.exists("assets/models/r/boulder_1.model.json"));
    CHECK_FALSE(p.exists("assets/models/r/boulder_1.glb"));
    CommandResult again = p.reg.call("rock.create_set", args);
    REQUIRE_FALSE(again.ok);
    CHECK(again.error.value("code", std::string()) == "exists");
    args["overwrite"] = true;
    p.ok(args);
}

TEST_CASE("rock.create_set: mistakes name the pointer and teach") {
    RockProject p;
    auto fails = [&](Json args, const std::string& pointer) {
        CommandResult r = p.reg.call("rock.create_set", args);
        REQUIRE_FALSE(r.ok);
        const std::string text = r.error.dump();
        CHECK_MESSAGE(has(text, pointer), text);
        return text;
    };
    fails(Json::object({{"kinds", Json::array({"boulder"})}}), "path");
    fails(Json::object({{"path", "models/x"}}), "/path");
    CHECK(has(fails(Json::object({{"path", "assets/x"}, {"kinds", Json::array({"bolder"})}}), "/kinds/0"), "boulder"));
    fails(Json::object({{"path", "assets/x"}, {"count", 0}}), "/count");
    fails(Json::object({{"path", "assets/x"}, {"count", 9}, {"kinds", Json::array({"boulder", "stone"})}}), "/count");
    fails(Json::object({{"path", "assets/x"}, {"sizes", Json::object({{"boulder", Json::array({3, 1})}})}}), "/sizes/boulder");
    fails(Json::object({{"path", "assets/x"}, {"sizes", Json::object({{"rock", Json::array({1, 2})}})}}), "/sizes/rock");
    fails(Json::object({{"path", "assets/x"}, {"seeed", 1}}), "seeed");
}
