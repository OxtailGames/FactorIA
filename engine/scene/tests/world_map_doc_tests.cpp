// The documents of worlds from a painted map (fa/scene/world_map_doc.h): `*.biomes.json` and `*.worldmap.json`, their defaults,
// the round trip, and the errors that teach (pointer, what is wrong, how to fix it, a did-you-mean).
#include <doctest.h>

#include <cmath>

#include <string>
#include <vector>

#include "fa/core/world_map.h"
#include "fa/scene/world_map_doc.h"

using namespace fa;

namespace {

bool has(const std::string& s, const std::string& part) { return s.find(part) != std::string::npos; }

Error biomes_error(const char* text) {
    auto json = parse_json(text, "t.json");
    REQUIRE(json.ok());
    auto doc = parse_biomes(*json, "assets/t.biomes.json");
    REQUIRE_FALSE(doc.ok());
    return doc.error();
}

Error map_error(const char* text) {
    auto json = parse_json(text, "t.json");
    REQUIRE(json.ok());
    auto doc = parse_worldmap(*json, "assets/t.worldmap.json");
    REQUIRE_FALSE(doc.ok());
    return doc.error();
}

}  // namespace

TEST_CASE("biomes doc: the default set is valid, ordered and round-trips") {
    const BiomesDoc d = default_biomes();
    REQUIRE(d.biomes.size() == 9);
    CHECK(d.biomes.front().name == "ocean");
    CHECK(d.biomes.back().name == "grassland");  // the fallback covers everything
    const auto rules = biome_rules(d);
    CHECK(rules.size() == d.biomes.size());
    CHECK(validate_biome_rules(rules).ok());
    CHECK(rules.back().minHeight == 0.0f);
    CHECK(rules.back().maxHeight == 1.0f);

    const Json json = biomes_to_json(d);
    CHECK(json["format"] == "factoria.biomes/1");
    auto back = parse_biomes(json, "x");
    REQUIRE(back.ok());
    CHECK(*back == d);
    CHECK(biomes_to_json(*back) == json);
}

TEST_CASE("biomes doc: optional keys take their defaults and scatter rules are kept") {
    auto json = parse_json(R"({"format":"factoria.biomes/1","biomes":[
        {"name":"forest","minMoisture":0.4,"layer":2,"tilemapTerrain":"forest",
         "scatter":[{"meshes":[{"mesh":"assets/models/oak.glb","weight":2}],"density":0.02,"slopeRange":[0,30],"seed":3}]},
        {"name":"rest"}]})");
    REQUIRE(json.ok());
    auto doc = parse_biomes(*json, "f");
    REQUIRE(doc.ok());
    const BiomeDef& f = doc->biomes[0];
    CHECK(f.minMoisture == doctest::Approx(0.4f));
    CHECK(f.maxMoisture == 1.0f);
    CHECK(f.maxLatitude == 90.0f);
    CHECK(f.layer == 2);
    CHECK(f.tilemapTerrain == "forest");
    CHECK(f.scatter.size() == 1);
    const BiomeDef& r = doc->biomes[1];
    CHECK(r.layer == -1);
    CHECK(r.scatter.empty());
    CHECK(r.tilemapTerrain.empty());
    auto again = parse_biomes(biomes_to_json(*doc), "f");
    REQUIRE(again.ok());
    CHECK(*again == *doc);
}

TEST_CASE("biomes doc: errors name the file, the pointer, the problem and the fix") {
    Error e = biomes_error(R"({"format":"factoria.biomes/1","biomes":[{"name":"a","minHigth":0.2}]})");
    CHECK(has(e.message, "assets/t.biomes.json"));
    CHECK(has(e.message, "/biomes/0/minHigth"));
    CHECK(has(e.hint, "minHeight"));  // did you mean

    e = biomes_error(R"({"format":"factoria.biome/1","biomes":[{"name":"a"}]})");
    CHECK(has(e.message, "/format"));
    CHECK(has(e.hint, "factoria.biomes/1"));

    e = biomes_error(R"({"format":"factoria.biomes/1","bioms":[]})");
    CHECK(has(e.message, "/bioms"));
    CHECK(has(e.hint, "biomes"));

    e = biomes_error(R"({"format":"factoria.biomes/1","biomes":[]})");
    CHECK(has(e.message, "/biomes"));

    e = biomes_error(R"({"format":"factoria.biomes/1","biomes":[{"name":"a","minHeight":0.9,"maxHeight":0.1}]})");
    CHECK(has(e.message, "/biomes/0/minHeight"));
    CHECK_FALSE(e.hint.empty());

    e = biomes_error(R"({"format":"factoria.biomes/1","biomes":[{"name":"a","maxMoisture":2}]})");
    CHECK(has(e.message, "/biomes/0/maxMoisture"));
    CHECK(has(e.message, "outside 0 to 1"));

    e = biomes_error(R"({"format":"factoria.biomes/1","biomes":[{"name":"a"},{"name":"a"}]})");
    CHECK(has(e.message, "/biomes/1/name"));
    CHECK(has(e.message, "two biomes"));

    e = biomes_error(R"({"format":"factoria.biomes/1","biomes":[{"name":"a","layer":8}]})");
    CHECK(has(e.message, "/biomes/0/layer"));
    CHECK(has(e.hint, "Terrain.layers"));

    e = biomes_error(R"({"format":"factoria.biomes/1","biomes":[{"name":"a","tilemapTerrain":3}]})");
    CHECK(has(e.message, "/biomes/0/tilemapTerrain"));

    e = biomes_error(
        R"({"format":"factoria.biomes/1","biomes":[{"name":"a","scatter":[{"meshes":[{"mesh":"m.glb"}]}]}]})");
    CHECK(has(e.message, "/biomes/0/scatter"));
    CHECK(has(e.message, "needs a terrain \"layer\""));

    e = biomes_error(
        R"({"format":"factoria.biomes/1","biomes":[{"name":"a","layer":0,"scatter":[{"meshes":[{"mesh":"m.glb"}],"densty":1}]}]})");
    CHECK(has(e.message, "/biomes/0/scatter/0/densty"));
    CHECK(has(e.hint, "density"));

    e = biomes_error(
        R"({"format":"factoria.biomes/1","biomes":[{"name":"a","layer":0,"scatter":[{"meshes":[{"mesh":"m.glb"}],"layerMask":1}]}]})");
    CHECK(has(e.message, "/biomes/0/scatter/0/layerMask"));
    CHECK(has(e.hint, "layer"));

    e = biomes_error(R"({"format":"factoria.biomes/1","biomes":[{"name":"a","layer":0,"scatter":[{"meshes":[]}]}]})");
    CHECK(has(e.message, "/biomes/0/scatter/0/meshes"));

    e = biomes_error(
        R"({"format":"factoria.biomes/1","biomes":[{"name":"a","layer":0,"scatter":[{"meshes":[{"mesh":"m.glb","wieght":1}]}]}]})");
    CHECK(has(e.message, "/biomes/0/scatter/0/meshes/0/wieght"));
    CHECK(has(e.hint, "weight"));

    e = biomes_error(
        R"({"format":"factoria.biomes/1","biomes":[{"name":"a","layer":0,"scatter":[{"meshes":[{"mesh":"m.glb"}],"slopeRange":[40,10]}]}]})");
    CHECK(has(e.message, "/biomes/0/scatter/0/slopeRange"));

    e = biomes_error("[1]");
    CHECK(has(e.message, "JSON object"));
}

TEST_CASE("world map doc: only elevation is required and every other field has its default") {
    auto json = parse_json(R"({"format":"factoria.worldmap/1","elevation":"assets/maps/island.png"})");
    REQUIRE(json.ok());
    auto doc = parse_worldmap(*json, "w");
    REQUIRE(doc.ok());
    const WorldMapDoc defaults;
    CHECK(doc->elevation == "assets/maps/island.png");
    CHECK(doc->rainfall.empty());
    CHECK(doc->biomes.empty());
    CHECK(doc->sculpt.empty());
    CHECK(doc->seed == 0);
    CHECK(doc->size == defaults.size);
    CHECK(doc->heightScale == defaults.heightScale);
    CHECK(doc->seaLevel == defaults.seaLevel);
    CHECK(doc->latitudeMin == defaults.latitudeMin);
    CHECK(doc->latitudeMax == defaults.latitudeMax);
    CHECK(doc->windDirection == defaults.windDirection);

    const WorldMapParams p = world_map_params(*doc);
    CHECK(p.size == defaults.size);
    CHECK(p.latitudeMax == defaults.latitudeMax);
    CHECK(validate_world_map_params(p).ok());
}

TEST_CASE("world map doc: a full document round-trips") {
    WorldMapDoc d;
    d.elevation = "assets/maps/a.png";
    d.rainfall = "assets/maps/a.rain.png";
    d.seed = 123456789012ull;
    d.size = 4096.0f;
    d.heightScale = 650.5f;
    d.seaLevel = 0.2f;
    d.latitudeMin = -10.5f;
    d.latitudeMax = 35.0f;
    d.windDirection = 270.0f;
    d.biomes = "assets/maps/a.biomes.json";
    d.sculpt = "assets/maps/a.sculpt.png";
    const Json json = worldmap_to_json(d);
    CHECK(json["format"] == "factoria.worldmap/1");
    CHECK(json["latitude"].size() == 2);
    auto back = parse_worldmap(json, "w");
    REQUIRE(back.ok());
    CHECK(*back == d);
    CHECK(worldmap_to_json(*back) == json);
    // The text form too.
    auto reparsed = parse_json(json.dump(2), "w");
    REQUIRE(reparsed.ok());
    auto again = parse_worldmap(*reparsed, "w");
    REQUIRE(again.ok());
    CHECK(*again == d);
}

TEST_CASE("world map doc: errors name the file, the pointer, the problem and the fix") {
    Error e = map_error(R"({"format":"factoria.worldmap/1"})");
    CHECK(has(e.message, "assets/t.worldmap.json"));
    CHECK(has(e.message, "/elevation"));
    CHECK(has(e.hint, "gray PNG"));

    e = map_error(R"({"format":"factoria.worldmap/1","elevation":"a.png","heigthScale":3})");
    CHECK(has(e.message, "/heigthScale"));
    CHECK(has(e.hint, "heightScale"));

    e = map_error(R"({"format":"factoria.world/1","elevation":"a.png"})");
    CHECK(has(e.message, "/format"));
    CHECK(has(e.hint, "factoria.worldmap/1"));

    e = map_error(R"({"format":"factoria.worldmap/1","elevation":"a.jpg"})");
    CHECK(has(e.message, "/elevation"));
    CHECK(has(e.hint, ".png"));

    e = map_error(R"({"format":"factoria.worldmap/1","elevation":"a.png","rainfall":""})");
    CHECK(has(e.message, "/rainfall"));

    e = map_error(R"({"format":"factoria.worldmap/1","elevation":"a.png","seed":-3})");
    CHECK(has(e.message, "/seed"));

    e = map_error(R"({"format":"factoria.worldmap/1","elevation":"a.png","seed":1.5})");
    CHECK(has(e.message, "/seed"));

    e = map_error(R"({"format":"factoria.worldmap/1","elevation":"a.png","size":0})");
    CHECK(has(e.message, "/size"));

    e = map_error(R"({"format":"factoria.worldmap/1","elevation":"a.png","heightScale":"tall"})");
    CHECK(has(e.message, "/heightScale"));
    CHECK(has(e.message, "must be a number"));

    e = map_error(R"({"format":"factoria.worldmap/1","elevation":"a.png","seaLevel":1.5})");
    CHECK(has(e.message, "/seaLevel"));

    e = map_error(R"({"format":"factoria.worldmap/1","elevation":"a.png","windDirection":361})");
    CHECK(has(e.message, "/windDirection"));

    e = map_error(R"({"format":"factoria.worldmap/1","elevation":"a.png","latitude":[10]})");
    CHECK(has(e.message, "/latitude"));

    e = map_error(R"({"format":"factoria.worldmap/1","elevation":"a.png","latitude":[10,95]})");
    CHECK(has(e.message, "/latitude/1"));

    e = map_error(R"({"format":"factoria.worldmap/1","elevation":"a.png","latitude":[50,30]})");
    CHECK(has(e.message, "/latitude/0"));
    CHECK(has(e.hint, "south"));

    e = map_error(R"({"format":"factoria.worldmap/1","elevation":"a.png","biomes":5})");
    CHECK(has(e.message, "/biomes"));

    e = map_error(R"({"format":"factoria.worldmap/1","elevation":"a.png","sculpt":"s.exr"})");
    CHECK(has(e.message, "/sculpt"));
}

TEST_CASE("world map doc: a document that cannot be read says where to look") {
    auto missing = load_worldmap("no/such/file.worldmap.json");
    REQUIRE_FALSE(missing.ok());
    CHECK(has(missing.error().message, "no/such/file.worldmap.json"));
    CHECK_FALSE(missing.error().hint.empty());
    auto biomes = load_biomes("no/such/file.biomes.json");
    REQUIRE_FALSE(biomes.ok());
    CHECK(has(biomes.error().message, "no/such/file.biomes.json"));
}

TEST_CASE("world map doc: floats are written rounded to 4 decimals, so a file stays clean") {
    WorldMapDoc d;
    d.elevation = "a.png";
    d.seaLevel = 0.1f;
    d.size = 2048.12345f;
    const Json json = worldmap_to_json(d);
    CHECK(json["seaLevel"].dump() == "0.1");
    CHECK(std::abs(json["size"].get<double>() - 2048.1235) < 1e-3);
    auto back = parse_worldmap(json, "w");
    REQUIRE(back.ok());
    CHECK(std::abs(back->size - d.size) < 1e-3f);
    CHECK(worldmap_to_json(*back) == json);
    BiomesDoc b = default_biomes();
    b.biomes[0].maxHeight = 0.1f;
    CHECK(biomes_to_json(b)["biomes"][0]["maxHeight"].dump() == "0.1");
}
