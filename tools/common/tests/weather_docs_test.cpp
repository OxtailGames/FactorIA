// *.weather.json tooling (docs/OUTDOORS.md, "Weather"): the schema, project.validate, and the project graph edges from Weather.
#include <doctest.h>

#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/scene/weather.h"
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

TEST_CASE("weather schema: it is embedded, names every key of the parser, and its example loads") {
    auto text = bundled_read("schemas/weather.schema.json");
    REQUIRE(text.has_value());
    auto schema = parse_json(*text, "weather.schema.json");
    REQUIRE(schema.ok());
    CHECK((*schema)["additionalProperties"] == false);
    const Json& props = (*schema)["properties"];
    for (const char* key : {"version", "cloudCoverage", "cloudDensity", "fogDensity", "fogColor", "wind", "windSpeed",
                            "windGust", "precipitation", "precipitationKind", "wetness", "snowCover", "puddles",
                            "lightning", "sunDim", "exposure", "ambience", "ambienceVolume", "thunder"}) {
        INFO(key);
        REQUIRE(props.contains(key));
        CHECK(props[key].contains("description"));
    }
    CHECK(props.size() == 19);
    REQUIRE((*schema)["examples"].size() == 1);
    auto doc = parse_weather_state((*schema)["examples"][0], "example");
    CHECK_MESSAGE(doc.ok(), (doc.ok() ? "" : doc.error().message));
    const std::vector<std::string> schemas = bundled_list("schemas/");
    CHECK(std::find(schemas.begin(), schemas.end(), "schemas/weather.schema.json") != schemas.end());
}

TEST_CASE("validate: a good weather state adds nothing; each kind of mistake is an error at its pointer with a fix") {
    Project p;
    p.file("assets/audio/rain.wav", "x");
    p.file("assets/weather/good.weather.json", R"({"version":1,"cloudCoverage":0.9,"fogColor":[0.5,0.5,0.6],
        "precipitation":0.5,"precipitationKind":"rain","lightning":3,"ambience":"assets/audio/rain.wav",
        "ambienceVolume":0.5,"thunder":["assets/audio/rain.wav"]})");
    p.file("assets/weather/bad.weather.json", R"({"cloudCovrage":0.5,"windSpeed":-3,"sunDim":"lots",
        "precipitationKind":"rian","ambience":"assets/audio/gone.ogg","ambienceVolume":2,"thunder":[3,"assets/audio/nope.wav"]})");
    p.file("assets/weather/notjson.weather.json", "{ nope");
    const ValidationReport r = validate_project(p.dir);
    CHECK_FALSE(r.ok);
    for (const auto& e : r.errors) CHECK_MESSAGE(e.file != "assets/weather/good.weather.json", e.to_string());
    for (const auto& e : r.warnings) CHECK_MESSAGE(e.file != "assets/weather/good.weather.json", e.to_string());
    const std::string bad = "assets/weather/bad.weather.json";
    const ValidationIssue* typo = find(r.errors, bad, "/cloudCovrage");
    REQUIRE(typo);
    CHECK(typo->hint.find("cloudCoverage") != std::string::npos);
    const ValidationIssue* wind = find(r.errors, bad, "/windSpeed");
    REQUIRE(wind);
    CHECK(wind->message.find("0..1000") != std::string::npos);
    CHECK(find(r.errors, bad, "/sunDim"));
    const ValidationIssue* kind = find(r.errors, bad, "/precipitationKind");
    REQUIRE(kind);
    CHECK(kind->hint.find("rain") != std::string::npos);
    CHECK(find(r.errors, bad, "/ambience"));
    CHECK(find(r.errors, bad, "/ambienceVolume"));
    CHECK(find(r.errors, bad, "/thunder/0"));
    CHECK(find(r.errors, bad, "/thunder/1"));
    bool broken = false;
    for (const auto& e : r.errors) broken = broken || e.file == "assets/weather/notjson.weather.json";
    CHECK(broken);
}

TEST_CASE("validate: warnings for a state that falls nothing; a form the parser refuses is an error") {
    Project p;
    p.file("assets/weather/a.weather.json", R"({"precipitation":0.5,"precipitationKind":"none"})");
    p.file("assets/weather/b.weather.json", R"({"precipitationKind":"snow"})");
    p.file("assets/weather/c.weather.json", R"({"wind":"north"})");
    p.file("assets/weather/d.weather.json", "[]");
    p.file("assets/weather/e.weather.json", R"({"thunder":"x","fogColor":5})");
    const ValidationReport r = validate_project(p.dir);
    CHECK(find(r.warnings, "assets/weather/a.weather.json", "/precipitationKind"));
    CHECK(find(r.warnings, "assets/weather/b.weather.json", "/precipitationKind"));
    for (const char* name : {"c", "d", "e"}) {
        bool refused = false;
        for (const auto& e : r.errors) refused = refused || e.file == std::string("assets/weather/") + name + ".weather.json";
        CHECK_MESSAGE(refused, name);
    }
    CHECK(find(r.errors, "assets/weather/e.weather.json", "/thunder"));
}

TEST_CASE("validate: a Weather that names a state that is neither built-in nor a file is an error; the graph has the edges") {
    Project p;
    p.file("assets/weather/monsoon.weather.json", R"({"precipitation":0.8,"precipitationKind":"rain"})");
    p.file("assets/weather/lone.weather.json", R"({"cloudCoverage":0.2})");
    p.file("scenes/main.scene.json", R"({"format":"factoria.scene/1","entities":[
        {"id":"a","components":{"Weather":{"state":"assets/weather/monsoon.weather.json"}}},
        {"id":"b","components":{"Weather":{"state":"stom","mode":"schedule",
            "schedule":[{"hour":6,"state":"storm"},{"hour":9,"state":"assets/weather/gone.weather.json"}],
            "pool":[{"state":"assets/weather/monsoon.weather.json"},{"state":"cloudly"},7]}}}]})");
    const ValidationReport r = validate_project(p.dir);
    const ValidationIssue* name = find(r.errors, "scenes/main.scene.json", "/entities/1/components/Weather/state");
    REQUIRE(name);
    CHECK(name->hint.find("storm") != std::string::npos);
    const ValidationIssue* gone =
        find(r.errors, "scenes/main.scene.json", "/entities/1/components/Weather/schedule/1/state");
    REQUIRE(gone);
    CHECK(gone->message.find("gone.weather.json") != std::string::npos);
    CHECK(find(r.errors, "scenes/main.scene.json", "/entities/1/components/Weather/pool/1/state"));
    CHECK_FALSE(find(r.errors, "scenes/main.scene.json", "/entities/0/components/Weather/state"));
    CHECK_FALSE(find(r.errors, "scenes/main.scene.json", "/entities/1/components/Weather/schedule/0/state"));

    CommandRegistry registry;
    register_project_graph_commands(registry, p.dir);
    auto g = registry.call("project.graph", Json::parse(R"({"path":"assets/weather/monsoon.weather.json"})"));
    REQUIRE_MESSAGE(g.ok, g.error.dump());
    int edges = 0;
    for (const Json& e : g.result["usedBy"]["items"])
        if (e["path"] == "scenes/main.scene.json" && e["kind"] == "weather") ++edges;
    CHECK_MESSAGE(edges == 2, g.result.dump());
    auto unused = registry.call("project.graph", Json::parse(R"({"unused":true})"));
    REQUIRE(unused.ok);
    bool lone = false;
    for (const Json& u : unused.result["unused"]) {
        CHECK(u != "assets/weather/monsoon.weather.json");
        lone = lone || u == "assets/weather/lone.weather.json";
    }
    CHECK(lone);
}

TEST_CASE("project graph: a weather state's clips are edges of the document") {
    Project p;
    p.file("assets/audio/rain.wav", "x");
    p.file("assets/weather/wet.weather.json", R"({"ambience":"assets/audio/rain.wav"})");
    CommandRegistry registry;
    register_project_graph_commands(registry, p.dir);
    auto g = registry.call("project.graph", Json::parse(R"({"path":"assets/audio/rain.wav"})"));
    REQUIRE_MESSAGE(g.ok, g.error.dump());
    bool edge = false;
    for (const Json& e : g.result["usedBy"]["items"])
        edge = edge || (e["path"] == "assets/weather/wet.weather.json" && e["kind"] == "weather");
    CHECK_MESSAGE(edge, g.result.dump());
}

TEST_CASE("validate: malformed weather documents never abort the check") {
    Project p;
    p.file("assets/weather/m1.weather.json", R"({"thunder":[null,[1],{"a":1}],"ambience":[],"ambienceVolume":null})");
    p.file("assets/weather/m2.weather.json", R"({"precipitationKind":5,"fogDensity":"x","version":"1"})");
    p.file("assets/weather/m3.weather.json", "null");
    p.file("scenes/m.scene.json", R"({"format":"factoria.scene/1","entities":[
        {"id":"a","components":{"Weather":{"state":5,"schedule":[1,{"state":null},"x"],"pool":{"a":1}}}},
        {"id":"b","components":{"Weather":7}}]})");
    const ValidationReport r = validate_project(p.dir);
    CHECK_FALSE(r.ok);
    CHECK(find(r.errors, "assets/weather/m1.weather.json", "/thunder/0"));
    CHECK(find(r.errors, "assets/weather/m2.weather.json", "/precipitationKind"));
}
