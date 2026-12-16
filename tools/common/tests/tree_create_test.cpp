// tree.create (docs/MODELING.md, "Trees"): the document, textures and bake of a preset tree.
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

struct TreeProject {
    ScratchShareHome home;
    TempDir tmp;
    std::string dir;
    CommandRegistry reg;
    TreeProject() {
        dir = tmp.str();
        REQUIRE(create_project(dir, "3d-empty").ok());
        register_tooling_commands(reg, dir);
    }
    bool exists(const std::string& rel) const {
        return stdfs::exists(stdfs::path(dir) / stdfs::path(std::u8string(rel.begin(), rel.end())));
    }
    std::string text(const std::string& rel) const {
        return read_all(stdfs::path(dir) / stdfs::path(std::u8string(rel.begin(), rel.end())));
    }
};

Json parsed(const std::string& text) { return parse_json(text, "doc").value(); }

}  // namespace

TEST_CASE("tree.create writes the document, the textures and the baked files, and the document is valid") {
    TreeProject p;
    CommandResult r =
        p.reg.call("tree.create", Json::object({{"path", "assets/models/oak.model.json"}, {"preset", "oak"}, {"seed", 5}}));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(p.exists("assets/models/oak.model.json"));
    CHECK(p.exists("assets/textures/oak_bark.png"));
    CHECK(p.exists("assets/textures/oak_leaf.png"));
    CHECK(p.exists("assets/models/oak.glb"));
    CHECK(p.exists("assets/models/oak.lod1.glb"));
    std::set<std::string> listed;
    for (const Json& f : r.result["files"]) listed.insert(f["path"].get<std::string>());
    CHECK(listed.count("assets/models/oak.lod1.glb") == 1);
    CHECK(r.result["trees"].size() == 1);
    CHECK(r.result["trees"][0]["leaves"].get<int>() > 0);

    const Json json = parsed(p.text("assets/models/oak.model.json"));
    std::vector<ModelIssue> issues;
    auto doc = parse_model_doc(json, "assets/models/oak.model.json", &issues);
    CHECK_MESSAGE(doc.ok(), (doc.ok() ? "" : doc.error().message));
    CHECK(json["nodes"][0]["op"] == "tree");
    CHECK(json["materials"]["leaf"]["doubleSided"] == true);
    CHECK(json["materials"]["leaf"]["alphaMode"] == "clip");
    CHECK(json["materials"]["leaf"]["leaf"]["transmission"].get<double>() > 0.5);
    CHECK(json["gameReady"]["collider"]["part"] == "trunk");
    for (const char* knob : {"seed", "height", "trunkRadius", "leafSize"}) {
        REQUIRE(json["knobs"].contains(knob));
        CHECK(json["knobs"][knob].contains("min"));
        CHECK(json["knobs"][knob].contains("max"));
        CHECK(json["knobs"][knob].contains("step"));
    }
}

TEST_CASE("tree.create makes every preset a valid document") {
    TreeProject p;
    for (const char* preset : {"conifer", "palm", "bush", "dead", "grass"}) {
        const std::string path = std::string("assets/models/") + preset + ".model.json";
        CommandResult r = p.reg.call("tree.create", Json::object({{"path", path}, {"preset", preset}, {"dryRun", true}}));
        CHECK_MESSAGE(r.ok, r.error.dump());
        CHECK(!p.exists(path));
    }
}

TEST_CASE("tree.create refuses to overwrite and dryRun writes nothing") {
    TreeProject p;
    const Json dry = {{"path", "assets/models/pine.model.json"}, {"preset", "conifer"}, {"dryRun", true}};
    CommandResult d = p.reg.call("tree.create", dry);
    REQUIRE_MESSAGE(d.ok, d.error.dump());
    CHECK(d.result["dryRun"] == true);
    CHECK(!p.exists("assets/models/pine.model.json"));
    CHECK(!p.exists("assets/textures/pine_bark.png"));
    CHECK(!p.exists("assets/models/pine.glb"));

    const Json real = {{"path", "assets/models/pine.model.json"}, {"preset", "conifer"}};
    REQUIRE(p.reg.call("tree.create", real).ok);
    const std::string before = p.text("assets/models/pine.model.json");
    CommandResult again = p.reg.call("tree.create", real);
    CHECK(!again.ok);
    CHECK(again.error.value("code", std::string()) == "exists");
    CHECK(p.text("assets/models/pine.model.json") == before);
    CommandResult over = p.reg.call("tree.create", Json{{"path", "assets/models/pine.model.json"},
                                                       {"preset", "conifer"},
                                                       {"seed", 9},
                                                       {"overwrite", true}});
    CHECK_MESSAGE(over.ok, over.error.dump());
    CHECK(p.text("assets/models/pine.model.json") != before);
}

TEST_CASE("tree.create: a wrong preset is an error with a suggestion") {
    TreeProject p;
    CommandResult r = p.reg.call("tree.create", Json{{"path", "assets/models/x.model.json"}, {"preset", "okk"}});
    CHECK(!r.ok);
    CHECK(r.error.dump().find("oak") != std::string::npos);
}

TEST_CASE("model.variants draws different trees from a tree.create document") {
    TreeProject p;
    REQUIRE(p.reg.call("tree.create", Json{{"path", "assets/models/bush.model.json"}, {"preset", "bush"}}).ok);
    CommandResult r = p.reg.call("model.variants", Json{{"path", "assets/models/bush.model.json"},
                                                        {"count", 3},
                                                        {"seed", 4},
                                                        {"preview", false}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    std::set<std::string> seen;
    for (const Json& v : r.result["variants"]) seen.insert(v["knobs"].dump());
    CHECK(seen.size() == 3);
    std::set<std::string> docs;
    for (const Json& v : r.result["variants"]) docs.insert(p.text(v["document"].get<std::string>()));
    CHECK(docs.size() == 3);
}

TEST_CASE("tree.create with impostor bakes the atlas") {
    TreeProject p;
    CommandResult r = p.reg.call("tree.create", Json{{"path", "assets/models/tuft.model.json"},
                                                     {"preset", "grass"},
                                                     {"impostor", true}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(p.exists("assets/models/tuft.glb"));
    CHECK(p.exists("assets/models/tuft.impostor.json"));
}
