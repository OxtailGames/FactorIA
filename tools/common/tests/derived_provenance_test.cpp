// What vehicle.create and model.bake_cache record about the files they make out of a model: the credits, the AI
// disclosure and the validator read it as they read the model's own record.
#include <doctest.h>

#include <algorithm>
#include <filesystem>
#include <string>
#include <vector>

#include "fa/authoring/authoring.h"
#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/tooling/ai_disclosure.h"
#include "fa/tooling/credits.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/validate.h"
#include "fa_test_paths.h"
#include "test_helpers.h"
#include "vehicle_test_model.h"

using namespace fa;
using namespace fa::vehicle_test;
namespace stdfs = std::filesystem;

namespace {

// A project with the test car, with one texture, as assets/car.gltf.
struct Game {
    testing::TempDir tmp;
    std::string dir = tmp.sub("game");
    Engine e;

    explicit Game(const Json& record) {
        authoring::install();
        REQUIRE(create_project(dir, "3d-empty").ok());
        Json doc = parse_json(gltf(car())).value();
        doc["images"] = {
            {{"uri", "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGA"
                     "hWpRAQAAAABJRU5ErkJggg=="}}};
        doc["textures"] = {{{"source", 0}}};
        doc["materials"][0]["pbrMetallicRoughness"]["baseColorTexture"] = {{"index", 0}};
        testing::write_all(stdfs::path(dir) / "assets/car.gltf", doc.dump());
        stdfs::copy_file(fs::path_from_utf8(FA_REPO_ROOT) / "engine/render/tests/data/skinned_two_bone_uv.gltf",
                         fs::path_from_utf8(dir) / "assets/rig.gltf");
        if (!record.is_null()) {
            const Json manifest = {
                {"format", "factoria.assets/1"},
                {"assets",
                 {{"assets/car.gltf", {{"provenance", record}}}, {"assets/rig.gltf", {{"provenance", record}}}}}};
            testing::write_all(stdfs::path(dir) / "assets.json", manifest.dump());
        }
        EngineConfig c;
        c.projectDir = dir;
        c.headless = true;
        c.hotReload = false;
        std::string err;
        REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    }
    ~Game() { e.shutdown(); }

    Json ok(const char* command, const Json& args) {
        auto r = e.commands().call(command, args);
        REQUIRE_MESSAGE(r.ok, command << ": " << r.error.dump());
        return r.result;
    }
    Json manifest() const {
        auto j = load_json_file(dir + "/assets.json");
        REQUIRE(j.ok());
        return *j;
    }
    Json record(const std::string& path) const { return manifest()["assets"][path]["provenance"]; }
    void valid() const {
        const ValidationReport r = validate_project(dir);
        for (auto& error : r.errors) MESSAGE(error.to_string());
        CHECK(r.ok);
    }
};

const std::vector<std::string> kSplit = {"assets/vehicles/car/body.glb",     "assets/vehicles/car/tex1.png",
                                         "assets/vehicles/car/wheel_fl.glb", "assets/vehicles/car/wheel_fr.glb",
                                         "assets/vehicles/car/wheel_rl.glb", "assets/vehicles/car/wheel_rr.glb"};

// The assets of the credits group `title`.
std::vector<std::string> credited(const Json& credits, const std::string& title) {
    for (const Json& g : credits["groups"])
        if (g["title"] == title) return g["assets"].get<std::vector<std::string>>();
    return {};
}

bool has(const std::vector<std::string>& list, const std::string& path) {
    return std::find(list.begin(), list.end(), path) != list.end();
}

}  // namespace

TEST_CASE("vehicle.create: the files split out of an AI-made model are credited and disclosed as the model is") {
    Game g({{"origin", "generated"},
            {"ai", true},
            {"provider", "fake"},
            {"model", "fake-3d"},
            {"license", "Provider terms"},
            {"date", "2026-05-01"}});
    g.ok("vehicle.create", {{"model", "assets/car.gltf"}, {"name", "car"}});
    const Json manifest = g.manifest();
    const std::vector<std::string> files = credit_files_of(g.dir);
    const Json credits = build_credits(manifest, files);
    const std::string disclosure = ai_content_disclosure(manifest, files);
    const std::vector<std::string> ai = credited(credits, "Made with AI");
    CHECK(has(ai, "assets/car.gltf"));
    for (const std::string& path : kSplit) {
        INFO(path);
        CHECK(has(ai, path));
        CHECK(disclosure.find("`" + path + "`") != std::string::npos);
        const Json made = g.record(path);
        CHECK(made["origin"] == "generated");
        CHECK(made["provider"] == "fake");
        CHECK(made["model"] == "fake-3d");
        CHECK(made["license"] == "Provider terms");
        CHECK(made["date"] == "2026-05-01");
        CHECK(made["derivedFrom"] == "assets/car.gltf");
    }
    g.valid();
}

TEST_CASE("vehicle.create: the files split out of a CC-BY model carry its author, license and source") {
    Game g({{"origin", "imported"},
            {"ai", false},
            {"licenseId", "CC-BY-4.0"},
            {"author", "Jane Doe"},
            {"source", "https://example.org/car"},
            {"date", "2026-05-01"}});
    const Json made = g.ok("vehicle.create", {{"model", "assets/car.gltf"}, {"name", "car"}});
    Json manifest = g.manifest();
    std::vector<std::string> files = credit_files_of(g.dir);
    Json credits = build_credits(manifest, files);
    const std::vector<std::string> by = credited(credits, "Jane Doe");
    CHECK(has(by, "assets/car.gltf"));
    for (const std::string& path : kSplit) {
        INFO(path);
        CHECK(has(by, path));
        CHECK(g.record(path)["ai"] == false);
        CHECK(g.record(path)["source"] == "https://example.org/car");
    }
    CHECK(credits.dump().find("body.glb by Jane Doe (CC-BY-4.0), https://example.org/car") != std::string::npos);
    CHECK(ai_content_disclosure(manifest, files).find("None of the assets is recorded as made with AI") !=
          std::string::npos);
    g.valid();

    // The record of the model changes and the split does not: replace brings the split's records up to date.
    manifest["assets"]["assets/car.gltf"]["provenance"]["author"] = "John Roe";
    testing::write_all(stdfs::path(g.dir) / "assets.json", manifest.dump());
    g.ok("vehicle.create", {{"entity", made["entity"]}, {"replace", true}});
    for (const std::string& path : kSplit) CHECK(g.record(path)["author"] == "John Roe");
}

TEST_CASE("vehicle.create: from a model with no record, the split files claim neither an author nor that no AI did") {
    Game g(nullptr);
    g.ok("vehicle.create", {{"model", "assets/car.gltf"}, {"name", "car"}});
    for (const std::string& path : kSplit) {
        INFO(path);
        const Json made = g.record(path);
        CHECK(made["origin"] == "imported");
        CHECK_FALSE(made.contains("ai"));
        CHECK_FALSE(made.contains("author"));
        CHECK_FALSE(made.contains("source"));
    }
    g.valid();
}

TEST_CASE("model.bake_cache: the cache carries the record of the model it recorded, and assets.json stays valid") {
    Game g({{"origin", "generated"},
            {"ai", true},
            {"provider", "fake"},
            {"licenseId", "CC-BY-4.0"},
            {"author", "Jane Doe"},
            {"date", "2026-05-01"}});
    g.ok("scene.spawn", {{"id", "art"}, {"components", {{"MeshRenderer", {{"mesh", "assets/rig.gltf"}}}}}});
    g.ok("model.bake_cache", {{"entity", "art"}, {"duration", 0.1}, {"path", "assets/art.fageo"}});
    const Json made = g.record("assets/art.fageo");
    CHECK(made["tool"] == "model.bake_cache");
    CHECK(made["ai"] == true);
    CHECK(made["provider"] == "fake");
    CHECK(made["licenseId"] == "CC-BY-4.0");
    CHECK(made["author"] == "Jane Doe");
    CHECK(made["notes"].get<std::string>().find("duration 0.1 s, 30 fps") != std::string::npos);
    CHECK(has(credited(build_credits(g.manifest(), credit_files_of(g.dir)), "Made with AI"), "assets/art.fageo"));
    g.valid();
}
