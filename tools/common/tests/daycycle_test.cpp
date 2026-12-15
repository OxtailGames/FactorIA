// *.daycycle.json tooling (docs/OUTDOORS.md): the schema, project.validate, and the project graph edge from TimeOfDay.cycle.
#include <doctest.h>

#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/scene/time_of_day.h"
#include "fa/tooling/bundle.h"
#include "fa/tooling/project_graph.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/validate.h"
#include "test_helpers.h"

using namespace fa;

namespace {

struct Project {
    testing::TempDir tmp;
    std::string dir;
    Project() {
        REQUIRE(create_project(tmp.sub("game"), "2d-empty").ok());
        dir = tmp.sub("game");
    }
    void file(const std::string& rel, const std::string& text) const {
        REQUIRE(fs::write_text(dir + "/" + rel, text).ok());
    }
};

const ValidationIssue* find(const std::vector<ValidationIssue>& list, const std::string& file,
                            const std::string& pointer) {
    for (const auto& i : list)
        if (i.file == file && i.pointer == pointer) return &i;
    return nullptr;
}

}  // namespace

TEST_CASE("daycycle schema: it is embedded, names every curve of the parser, and its example loads") {
    auto text = bundled_read("schemas/daycycle.schema.json");
    REQUIRE(text.has_value());
    auto schema = parse_json(*text, "daycycle.schema.json");
    REQUIRE(schema.ok());
    const Json& curves = (*schema)["properties"]["curves"]["properties"];
    for (const std::string& name : daycycle_curve_names()) {
        INFO(name);
        REQUIRE(curves.contains(name));
        CHECK(curves[name].contains("description"));
    }
    CHECK(curves.size() == daycycle_curve_names().size());
    CHECK((*schema)["properties"].contains("events"));
    REQUIRE((*schema)["examples"].size() == 1);
    auto doc = parse_daycycle((*schema)["examples"][0], "example");
    CHECK_MESSAGE(doc.ok(), (doc.ok() ? "" : doc.error().message));
    const std::vector<std::string> schemas = bundled_list("schemas/");
    CHECK(std::find(schemas.begin(), schemas.end(), "schemas/daycycle.schema.json") != schemas.end());
}

TEST_CASE("validate: a good day cycle adds nothing; each kind of mistake is an error at its pointer with a fix") {
    Project p;
    p.file("assets/cycles/good.daycycle.json", R"({"version":1,"curves":{
        "sunIntensity":[[0,0],[6,0],[8,1],[18,1],[20,0],[24,0]],
        "ambientLight":[[0,"#101830"],[12,"#8090b0"],[24,"#101830"]]},
        "events":[{"hour":6,"name":"dawn"}]})");
    p.file("assets/cycles/bad.daycycle.json", R"({"version":1,"curves":{
        "sunIntensty":[[0,0],[24,0]],
        "sunIntensity":[[0,0],[30,1]],
        "cloudCoverage":[[0,0.5],[12,2],[24,0.5]],
        "skyStars":[[0,1],[12,0],[6,0.5],[24,1]]},
        "events":[{"hour":24,"name":"late"}]})");
    p.file("assets/cycles/notjson.daycycle.json", "{ nope");
    const ValidationReport r = validate_project(p.dir);
    CHECK_FALSE(r.ok);
    for (const auto& e : r.errors) CHECK_MESSAGE(e.file != "assets/cycles/good.daycycle.json", e.to_string());
    for (const auto& e : r.warnings) CHECK_MESSAGE(e.file != "assets/cycles/good.daycycle.json", e.to_string());
    const std::string bad = "assets/cycles/bad.daycycle.json";
    const ValidationIssue* typo = find(r.errors, bad, "/curves/sunIntensty");
    REQUIRE(typo);
    CHECK(typo->hint.find("sunIntensity") != std::string::npos);  // did you mean
    const ValidationIssue* hour = find(r.errors, bad, "/curves/sunIntensity/1/0");
    REQUIRE(hour);
    CHECK(hour->message.find("outside 0..24") != std::string::npos);
    const ValidationIssue* value = find(r.errors, bad, "/curves/cloudCoverage/1/1");
    REQUIRE(value);
    CHECK(value->message.find("0..1") != std::string::npos);
    CHECK(find(r.errors, bad, "/events/0/hour"));
    const ValidationIssue* order = find(r.warnings, bad, "/curves/skyStars");
    REQUIRE(order);
    CHECK(order->message.find("not in order") != std::string::npos);
    bool broken = false;
    for (const auto& e : r.errors) broken = broken || e.file == "assets/cycles/notjson.daycycle.json";
    CHECK(broken);
}

TEST_CASE("validate: a day that does not join up at midnight is a warning, and a form the parser refuses is an error") {
    Project p;
    p.file("assets/cycles/jump.daycycle.json", R"({"version":1,"curves":{"sunIntensity":[[0,0],[12,1],[24,0.5]]}})");
    p.file("assets/cycles/form.daycycle.json", R"({"version":1,"curves":{"sunIntensity":[[0,"x"]]}})");
    const ValidationReport r = validate_project(p.dir);
    const ValidationIssue* jump = find(r.warnings, "assets/cycles/jump.daycycle.json", "/curves/sunIntensity");
    REQUIRE(jump);
    CHECK(jump->message.find("midnight") != std::string::npos);
    bool form = false;
    for (const auto& e : r.errors) form = form || e.file == "assets/cycles/form.daycycle.json";
    CHECK(form);
}

TEST_CASE(
    "validate: a TimeOfDay whose cycle file is not in the project is an error, and the project graph has the edge") {
    Project p;
    p.file("assets/cycles/day.daycycle.json", R"({"version":1,"curves":{"sunIntensity":[[0,0],[12,1],[24,0]]}})");
    p.file("scenes/main.scene.json", R"({"format":"factoria.scene/1","entities":[
        {"id":"sky","components":{"TimeOfDay":{"cycle":"assets/cycles/day.daycycle.json"}}},
        {"id":"sky2","components":{"TimeOfDay":{"cycle":"assets/cycles/gone.daycycle.json"}}}]})");
    const ValidationReport r = validate_project(p.dir);
    bool missing = false;
    for (const auto& e : r.errors)
        missing = missing ||
                  (e.file == "scenes/main.scene.json" && e.message.find("gone.daycycle.json") != std::string::npos);
    CHECK(missing);

    CommandRegistry registry;
    register_project_graph_commands(registry, p.dir);
    auto g = registry.call("project.graph", Json::parse(R"({"path":"assets/cycles/day.daycycle.json"})"));
    REQUIRE_MESSAGE(g.ok, g.error.dump());
    bool edge = false;
    for (const Json& e : g.result["usedBy"]["items"])
        edge = edge || (e["path"] == "scenes/main.scene.json" && e["kind"] == "daycycle");
    CHECK_MESSAGE(edge, g.result.dump());
    auto unused = registry.call("project.graph", Json::parse(R"({"unused":true})"));
    REQUIRE(unused.ok);
    for (const Json& u : unused.result["unused"]) CHECK(u != "assets/cycles/day.daycycle.json");
}

TEST_CASE("validate: malformed keys and object-form curves never abort the check") {
    Project p;
    p.file("assets/cycles/a.daycycle.json", R"({"version":1,"curves":{"sunIntensity":[["x",1],[12,0.5],[24,0]]}})");
    p.file("assets/cycles/b.daycycle.json", R"({"version":1,"curves":{"sunIntensity":[5,[12,1],[24,0]]}})");
    p.file("assets/cycles/c.daycycle.json", R"({"version":1,"curves":{"sunIntensity":[[0,1],[12,0.5],[]]}})");
    p.file("assets/cycles/d.daycycle.json",
           R"({"version":1,"curves":{"cloudCoverage":{"keys":[[0,0.2],[12,3],[24,0.9]],"interp":"smooth"}}})");
    const ValidationReport r = validate_project(p.dir);  // must not throw
    for (const char* f : {"a", "b", "c"}) {
        bool err = false;
        for (const auto& e : r.errors) err = err || e.file == std::string("assets/cycles/") + f + ".daycycle.json";
        CHECK_MESSAGE(err, f);  // the parser refuses the malformed key
    }
    const std::string d = "assets/cycles/d.daycycle.json";
    CHECK(find(r.errors, d, "/curves/cloudCoverage/keys/1/1"));
    CHECK(find(r.warnings, d, "/curves/cloudCoverage"));  // 0.2 at hour 0, 0.9 at hour 24
}
