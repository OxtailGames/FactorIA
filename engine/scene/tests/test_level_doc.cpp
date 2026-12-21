// M113-P0: the level document (parse, write, teaching errors, limits, polygon checks, cells, schema), the declared brush kernel
// (level_brush.h, "not built yet") and the LevelGeometry component, which is only declared and reflected here.
#include <doctest.h>

#include <cmath>
#include <cstdint>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/core/json_schema.h"
#include "fa/core/reflect.h"
#include "fa/core/strings.h"
#include "fa/scene/components.h"
#include "fa/scene/level_brush.h"
#include "fa/scene/level_doc.h"
#include "fa/scene/serialize.h"
#include "fa/scene/world.h"
#include "fa_test_paths.h"

using namespace fa;

namespace {

struct TempDir {
    std::filesystem::path dir;
    explicit TempDir(const char* prefix) : dir(fs::make_temp_dir(prefix).value()) {}
    ~TempDir() {
        std::error_code ec;
        std::filesystem::remove_all(dir, ec);
    }
    TempDir(const TempDir&) = delete;
    TempDir& operator=(const TempDir&) = delete;
    std::string file(const char* name) const { return fs::path_to_utf8(dir / name); }
};

const FieldInfo* field_of(const char* type, const std::string& name) {
    ensure_builtin_components();
    const TypeInfo* t = TypeRegistry::global().find(type);
    if (!t) return nullptr;
    for (const FieldInfo& f : t->fields)
        if (f.name == name) return &f;
    return nullptr;
}

Json minimal() { return Json::parse(R"({"format": "factoria.level/1"})"); }

Json box_brush(const char* id = "b1") {
    Json b = Json::object();
    b["id"] = id;
    b["kind"] = "box";
    b["size"] = Json::parse("[4, 3, 4]");
    return b;
}

Json with_brush(Json brush) {
    Json j = minimal();
    j["brushes"] = Json::array({std::move(brush)});
    return j;
}

// A document with every kind of brush and every optional part.
Json full_doc() {
    return Json::parse(R"({
      "format": "factoria.level/1", "cellSize": 8, "gridSize": 0.5, "texelsPerMetre": 256,
      "materials": {
        "default": {"color": "#808080"},
        "brick": {"texture": "assets/tex/brick.png", "color": "#ffaa88", "roughness": 0.5, "metalness": 0.1,
                  "metresPerTile": 1.5, "offset": [0.25, -0.5], "rotation": 90, "scale": [2, -1]},
        "glass": {"material": "assets/materials/glass.material.json", "color": "#88ccff80"}},
      "groups": [{"id": "g1", "name": "Hall"}, {"id": "g2", "parent": "g1", "visible": false, "locked": true}],
      "brushes": [
        {"id": "b1", "name": "floor", "kind": "box", "position": [0, -0.5, 0], "size": [12, 1, 12], "group": "g1",
         "corners": {"+x+y+z": [0, 0.5, 0]}, "tags": ["room"]},
        {"id": "b2", "kind": "wedge", "position": [3, 1, 0], "rotation": [0, 90, 0], "size": [2, 2, 3],
         "flip": ["x"], "material": "brick", "faceMaterials": {"slope": "default", "-z": "glass"}},
        {"id": "b3", "kind": "cylinder", "mode": "subtract", "position": [0, 1, 0], "size": [3, 4, 3],
         "params": {"sides": 12}, "clips": [{"normal": [0, 1, 0], "offset": 1.5}], "faceMaterials": {"side": "brick"}},
        {"id": "b4", "kind": "stairs", "position": [-4, 1, 0], "size": [2, 2, 4], "params": {"steps": 6},
         "faceMaterials": {"tread": "brick", "riser0": "glass"}, "locked": true},
        {"id": "b5", "kind": "arch", "position": [0, 1.5, -6], "size": [4, 3, 0.5],
         "params": {"segments": 8, "openingWidth": 1.5, "openingHeight": 2.4}},
        {"id": "b6", "kind": "polygon", "position": [6, 1, 6], "size": [0, 2, 0],
         "params": {"points": [[0, 0], [0, 2], [1.5, 3], [3, 2], [3, 0]]}, "faceMaterials": {"+y": "brick", "side2": "glass"}}],
      "guides": {"jumpHeight": 1.5, "reach": 5},
      "texturing": {"brief": "stone walls", "seeds": [1, 2, 3]}, "kit": {"pieces": []}})");
}

Result<LevelDoc> parse(const Json& j) { return parse_level_doc(j, "t.level.json"); }

// The error of a parse that must fail, or a failed check.
Error parse_error(const Json& j) {
    auto r = parse(j);
    REQUIRE_FALSE(r.ok());
    return r.error();
}

void expect_error(const Json& j, const char* pointer, const char* text = "", const char* hint = "") {
    const Error e = parse_error(j);
    CAPTURE(e.message);
    CAPTURE(e.hint);
    CHECK(e.message.find("t.level.json: " + std::string(pointer)) == 0);
    if (*text) CHECK(e.message.find(text) != std::string::npos);
    if (*hint) CHECK(e.hint.find(hint) != std::string::npos);
    CHECK_FALSE(e.hint.empty());
}

}  // namespace

// ------------------------------------------------------------------------------------------------------- round trip --
TEST_CASE("level doc: a parse of what the writer wrote is the same document, and the text is deterministic") {
    auto a = parse(full_doc());
    REQUIRE_MESSAGE(a.ok(), (a.ok() ? "" : a.error().message));
    const Json written = level_doc_to_json(*a);
    auto b = parse(written);
    REQUIRE_MESSAGE(b.ok(), (b.ok() ? "" : b.error().message));
    CHECK(*a == *b);
    CHECK(level_doc_to_json(*b) == written);
    CHECK(level_doc_to_json(*b).dump(2) == written.dump(2));
    REQUIRE(a->brushes.size() == 6);
    CHECK(a->brushes[0].kind == LevelBrushKind::Box);
    CHECK(a->brushes[2].mode == LevelBrushMode::Subtract);
    CHECK(a->brushes[2].sides == 12);
    CHECK(a->brushes[3].steps == 6);
    CHECK(a->brushes[4].segments == 8);
    CHECK(a->brushes[5].points.size() == 5);
    CHECK(a->brushes[1].flip[0]);
    CHECK_FALSE(a->brushes[1].flip[1]);
    CHECK(a->brushes[0].corners[7].y == 0.5f);  // +x+y+z is index 7
    CHECK(a->brushes[2].clips.size() == 1);
    CHECK(a->materials.size() == 3);
    CHECK(a->materials[1].color == LevelColor{255, 170, 136, 255});
    CHECK(a->materials[2].color.a == 128);
    REQUIRE(a->guides.has_value());
    CHECK(a->guides->reach == 5.0f);
    CHECK(a->groups[1].parent == "g1");
    CHECK_FALSE(a->groups[1].visible);
    // the key order of a brush is fixed
    std::vector<std::string> keys;
    for (auto it = written["brushes"][2].begin(); it != written["brushes"][2].end(); ++it) keys.push_back(it.key());
    const std::vector<std::string> expected = {"id",   "kind",   "mode",  "position",     "rotation",
                                               "size", "params", "clips", "faceMaterials"};
    CHECK(keys == expected);
}

TEST_CASE("level doc: a number is kept to 4 decimals, so the written document parses to itself") {
    Json b = box_brush();
    b["position"] = Json::parse("[0.123456789, -0.00001, 1.00005]");
    b["size"] = Json::parse("[4.33333333, 3, 4]");
    auto a = parse(with_brush(b));
    REQUIRE(a.ok());
    CHECK(a->brushes[0].position.x == doctest::Approx(0.1235f));
    CHECK(a->brushes[0].position.y == 0.0f);
    CHECK_FALSE(std::signbit(a->brushes[0].position.y));
    auto again = parse(level_doc_to_json(*a));
    REQUIRE(again.ok());
    CHECK(*again == *a);
    CHECK(level_doc_to_json(*again) == level_doc_to_json(*a));
}

TEST_CASE("level doc: defaults, the default slot and the optional parts written only as far as they differ") {
    auto d = parse(minimal());
    REQUIRE(d.ok());
    CHECK(d->cellSize == 16.0f);
    CHECK(d->gridSize == 0.25f);
    CHECK(d->texelsPerMetre == 128.0f);
    REQUIRE(d->materials.size() == 1);
    CHECK(d->materials[0].name == "default");
    CHECK(d->brushes.empty());
    CHECK_FALSE(d->guides.has_value());
    CHECK(d->texturing.is_null());
    CHECK(*d == make_level_doc());
    const Json j = level_doc_to_json(*d);
    CHECK_FALSE(j.contains("guides"));
    CHECK_FALSE(j.contains("texturing"));
    CHECK(j["format"] == "factoria.level/1");

    // a file with slots but no "default": the parse appends it, at the end (the other slots keep their indices)
    Json two = minimal();
    two["materials"] = Json::parse(R"({"brick": {}, "metal": {"metalness": 1}})");
    auto m = parse(two);
    REQUIRE(m.ok());
    REQUIRE(m->materials.size() == 3);
    CHECK(m->materials[0].name == "brick");
    CHECK(m->materials[2].name == "default");
    CHECK(level_material_index(*m, "metal") == 1);
    CHECK(level_material_index(*m, "nope") == -1);

    // a brush with only the required keys
    auto b = parse(with_brush(box_brush()));
    REQUIRE(b.ok());
    const LevelBrush& br = b->brushes[0];
    CHECK(br.mode == LevelBrushMode::Add);
    CHECK(br.position == Vec3{0, 0, 0});
    CHECK(br.material == "default");
    CHECK_FALSE(br.locked);
    const Json out = level_doc_to_json(*b)["brushes"][0];
    CHECK_FALSE(out.contains("params"));  // a box has none
    CHECK_FALSE(out.contains("corners"));
    CHECK_FALSE(out.contains("group"));
    CHECK_FALSE(out.contains("material"));
    CHECK(out["mode"] == "add");
}

TEST_CASE("level doc: texturing and kit are kept exactly as they were written") {
    Json j = full_doc();
    j["texturing"] = Json::parse(R"({"z": 1, "a": {"nested": [1, 2, {"k": "v"}], "n": null}, "brief": "mossy"})");
    j["kit"] = Json::parse(R"({"pieces": [{"id": "wall", "at": [1, 2, 3]}]})");
    auto d = parse(j);
    REQUIRE(d.ok());
    const Json out = level_doc_to_json(*d);
    CHECK(out["texturing"] == j["texturing"]);
    CHECK(out["texturing"].dump() == j["texturing"].dump());  // the order of the keys too
    CHECK(out["kit"] == j["kit"]);
    expect_error(
        [] {
            Json x = minimal();
            x["texturing"] = 3;
            return x;
        }(),
        "/texturing", "must be an object");
    expect_error(
        [] {
            Json x = minimal();
            x["kit"] = Json::array();
            return x;
        }(),
        "/kit", "must be an object");
}

TEST_CASE("level doc: $schema is kept when the document is written back") {
    Json j = minimal();
    j["$schema"] = "https://factoria.dev/schemas/level.schema.json";
    auto d = parse(j);
    REQUIRE(d.ok());
    CHECK(d->schemaRef == "https://factoria.dev/schemas/level.schema.json");
    CHECK(level_doc_to_json(*d)["$schema"] == j["$schema"]);
    auto back = parse(level_doc_to_json(*d));
    REQUIRE(back.ok());
    CHECK(*back == *d);
    CHECK_FALSE(level_doc_to_json(*parse(minimal())).contains("$schema"));
    Json bad = minimal();
    bad["$schema"] = 5;
    expect_error(bad, "/$schema", "must be a string");
}

TEST_CASE("level doc: a duplicate brush id is found among thousands, and names the first one") {
    LevelDoc doc = make_level_doc();
    for (int i = 0; i < 4000; ++i) {
        LevelBrush b;
        b.id = "b" + std::to_string(i);
        b.size = Vec3{1, 1, 1};
        b.position = Vec3{float(i % 50) * 2.0f, 0.5f, float(i / 50) * 2.0f};
        doc.brushes.push_back(b);
    }
    CHECK(level_doc_issues(doc).empty());
    doc.brushes[3000].id = "b17";
    const auto issues = level_doc_issues(doc);
    REQUIRE(issues.size() == 1);
    CHECK(issues[0].pointer == "/brushes/3000/id");
    CHECK(issues[0].message.find("/brushes/17") != std::string::npos);
}

// ------------------------------------------------------------------------------------------------------------ errors --
TEST_CASE("level doc: every error names the file, the JSON pointer and a fix") {
    SUBCASE("the document") {
        expect_error(Json::array(), "/", "JSON object");
        expect_error(Json::object(), "/format", "factoria.level/1");
        Json wrongFormat = minimal();
        wrongFormat["format"] = "factoria.voxel/1";
        expect_error(wrongFormat, "/format");
        Json unknown = minimal();
        unknown["cellsize"] = 4;
        expect_error(unknown, "/cellsize", "unknown key", "cellSize");
        Json cell = minimal();
        cell["cellSize"] = 0.5;
        expect_error(cell, "/cellSize", "outside");
        cell["cellSize"] = "big";
        expect_error(cell, "/cellSize", "must be a number");
        Json grid = minimal();
        grid["gridSize"] = 0;
        expect_error(grid, "/gridSize");
        Json texels = minimal();
        texels["texelsPerMetre"] = 99999;
        expect_error(texels, "/texelsPerMetre");
        Json inf = minimal();
        inf["cellSize"] = 1e30;
        expect_error(inf, "/cellSize", "far outside");
    }
    SUBCASE("kinds and modes, with did-you-mean") {
        Json b = box_brush();
        b["kind"] = "cylindar";
        expect_error(with_brush(b), "/brushes/0/kind", "not a brush kind", "cylinder");
        b["kind"] = "box";
        b["mode"] = "substract";
        expect_error(with_brush(b), "/brushes/0/mode", "not a brush mode", "subtract");
        Json noKind = box_brush();
        noKind.erase("kind");
        expect_error(with_brush(noKind), "/brushes/0/kind", "needs a \"kind\"", "polygon");
        Json noId = box_brush();
        noId.erase("id");
        expect_error(with_brush(noId), "/brushes/0/id", "needs an \"id\"");
        Json noSize = box_brush();
        noSize.erase("size");
        expect_error(with_brush(noSize), "/brushes/0/size", "missing");
        Json unknown = box_brush();
        unknown["materal"] = "x";
        expect_error(with_brush(unknown), "/brushes/0/materal", "unknown key", "material");
    }
    SUBCASE("ids") {
        Json two = with_brush(box_brush("b1"));
        two["brushes"].push_back(box_brush("b1"));
        expect_error(two, "/brushes/1/id", "two brushes have the id 'b1'", "level_new_brush_id");
        expect_error(with_brush(box_brush("has space")), "/brushes/0/id", "not a valid brush id");
        expect_error(with_brush(box_brush("a/b")), "/brushes/0/id", "not a valid brush id");
    }
    SUBCASE("sizes, positions and rotations") {
        Json b = box_brush();
        b["size"] = Json::parse("[4, 0, 4]");
        expect_error(with_brush(b), "/brushes/0/size/1", "outside");
        b["size"] = Json::parse("[4, 3]");
        expect_error(with_brush(b), "/brushes/0/size", "array of 3 numbers");
        b["size"] = Json::parse("[20000, 3, 4]");
        expect_error(with_brush(b), "/brushes/0/size/0", "outside");
        b["size"] = Json::parse("[4, 3, 4]");
        b["position"] = Json::parse("[0, 200000, 0]");
        expect_error(with_brush(b), "/brushes/0/position/1", "outside");
        b["position"] = Json::parse("[0, 0, \"x\"]");
        expect_error(with_brush(b), "/brushes/0/position/2", "must be a number");
        b["position"] = Json::parse("[0, 0, 0]");
        b["rotation"] = Json::parse("[0, 99999, 0]");
        expect_error(with_brush(b), "/brushes/0/rotation/1", "outside");
        b["rotation"] = Json::parse("[0, 0, 0]");
        b["flip"] = Json::parse("[\"w\"]");
        expect_error(with_brush(b), "/brushes/0/flip/0", "not an axis", "x");
        b["flip"] = Json::parse("[\"x\", \"x\"]");
        expect_error(with_brush(b), "/brushes/0/flip/1", "twice");
    }
    SUBCASE("the parameters of each kind") {
        Json b = box_brush();
        b["params"] = Json::parse(R"({"sides": 8})");
        expect_error(with_brush(b), "/brushes/0/params/sides", "a box has no parameter", "no parameters");
        Json cyl = box_brush();
        cyl["kind"] = "cylinder";
        cyl["params"] = Json::parse(R"({"sids": 8})");
        expect_error(with_brush(cyl), "/brushes/0/params/sids", "no parameter", "sides");
        cyl["params"] = Json::parse(R"({"sides": 2})");
        expect_error(with_brush(cyl), "/brushes/0/params/sides", "outside 3 to 64");
        cyl["params"] = Json::parse(R"({"sides": 65})");
        expect_error(with_brush(cyl), "/brushes/0/params/sides", "outside 3 to 64");
        cyl["params"] = Json::parse(R"({"sides": 8.5})");
        expect_error(with_brush(cyl), "/brushes/0/params/sides", "must be an integer");
        Json st = box_brush();
        st["kind"] = "stairs";
        st["params"] = Json::parse(R"({"steps": 0})");
        expect_error(with_brush(st), "/brushes/0/params/steps", "outside 1 to 128");
        st["params"] = Json::parse(R"({"steps": 129})");
        expect_error(with_brush(st), "/brushes/0/params/steps", "outside 1 to 128");
        Json arch = box_brush();
        arch["kind"] = "arch";
        arch["params"] = Json::parse(R"({"segments": 2})");
        expect_error(with_brush(arch), "/brushes/0/params/segments", "outside 3 to 32");
        arch["params"] = Json::parse(R"({"openingWidth": 4})");  // as wide as the wall
        expect_error(with_brush(arch), "/brushes/0/params/openingWidth", "outside", "narrower than the wall");
        arch["params"] = Json::parse(R"({"openingWidth": 2, "openingHeight": 0.5})");  // lower than half its width
        expect_error(with_brush(arch), "/brushes/0/params/openingHeight", "outside", "half its width");
        arch["params"] = Json::parse(R"({"openingWidth": 1, "openingHeight": 3})");  // as tall as the wall
        expect_error(with_brush(arch), "/brushes/0/params/openingHeight", "outside", "wall's height");
        Json corners = box_brush();
        corners["kind"] = "cylinder";
        corners["corners"] = Json::parse(R"({"+x+y+z": [0, 1, 0]})");
        expect_error(with_brush(corners), "/brushes/0/corners", "no corners to move", "box and a wedge");
    }
    SUBCASE("corners and clips") {
        Json b = box_brush();
        b["corners"] = Json::parse(R"({"+x+y": [0, 1, 0]})");
        expect_error(with_brush(b), "/brushes/0/corners/+x+y", "no corner", "+x+y+z");
        Json w = box_brush();
        w["kind"] = "wedge";
        w["corners"] = Json::parse(R"({"+x+y+z": [0, 1, 0]})");  // cut away by the slope
        expect_error(with_brush(w), "/brushes/0/corners/+x+y+z", "wedge has no corner");
        w["corners"] = Json::parse(R"({"+x-y+z": [0, 20000, 0]})");
        expect_error(with_brush(w), "/brushes/0/corners/+x-y+z/1", "outside");
        Json c = box_brush();
        c["clips"] = Json::parse(R"([{"normal": [0, 2, 0], "offset": 0}])");
        expect_error(with_brush(c), "/brushes/0/clips/0/normal", "must be 1", "Divide");
        c["clips"] = Json::parse(R"([{"normal": [0, 1, 0]}])");
        expect_error(with_brush(c), "/brushes/0/clips/0", "normal");
        Json many = Json::array();
        for (int i = 0; i < 9; ++i) many.push_back(Json::parse(R"({"normal": [0, 1, 0], "offset": 0})"));
        c["clips"] = many;
        expect_error(with_brush(c), "/brushes/0/clips", "at most 8");
    }
    SUBCASE("slots, faces and groups") {
        Json b = box_brush();
        b["material"] = "bric";
        Json doc = with_brush(b);
        doc["materials"] = Json::parse(R"({"default": {}, "brick": {}})");
        expect_error(doc, "/brushes/0/material", "not in \"materials\"", "brick");
        b["material"] = "default";
        b["faceMaterials"] = Json::parse(R"({"+w": "default"})");
        doc = with_brush(b);
        expect_error(doc, "/brushes/0/faceMaterials/+w", "a box has no face '+w'", "+x");
        b["faceMaterials"] = Json::parse(R"({"+x": "brik"})");
        doc = with_brush(b);
        doc["materials"] = Json::parse(R"({"default": {}, "brick": {}})");
        expect_error(doc, "/brushes/0/faceMaterials/+x", "material slot 'brik'", "brick");
        // side7 of a cylinder with 6 sides is no face; side2 and the wildcard are
        Json cyl = box_brush();
        cyl["kind"] = "cylinder";
        cyl["params"] = Json::parse(R"({"sides": 6})");
        cyl["faceMaterials"] = Json::parse(R"({"side7": "default"})");
        expect_error(with_brush(cyl), "/brushes/0/faceMaterials/side7", "no face 'side7'");
        cyl["faceMaterials"] = Json::parse(R"({"side2": "default", "side": "default", "clip": "default"})");
        // "clip" is a wildcard only when the brush has clips
        expect_error(with_brush(cyl), "/brushes/0/faceMaterials/clip", "no face 'clip'");
        cyl["faceMaterials"] = Json::parse(R"({"side2": "default", "side": "default"})");
        CHECK(parse(with_brush(cyl)).ok());
        Json g = box_brush();
        g["group"] = "hall";
        Json gdoc = with_brush(g);
        expect_error(gdoc, "/brushes/0/group", "not in \"groups\"", "groups");
        gdoc["groups"] = Json::parse(R"([{"id": "hal"}])");
        expect_error(gdoc, "/brushes/0/group", "not in \"groups\"", "hal");
    }
    SUBCASE("groups, materials and guides") {
        Json j = minimal();
        j["groups"] = Json::parse(R"([{"id": "a", "parent": "b"}, {"id": "b"}])");
        expect_error(j, "/groups/0/parent", "BEFORE");
        j["groups"] = Json::parse(R"([{"id": "a"}, {"id": "a"}])");
        expect_error(j, "/groups/1/id", "two groups");
        j["groups"] = Json::parse(R"([{"name": "x"}])");
        expect_error(j, "/groups/0/id", "needs an \"id\"");
        j["groups"] = Json::parse(R"([{"id": "a", "visble": true}])");
        expect_error(j, "/groups/0/visble", "unknown key", "visible");
        Json m = minimal();
        m["materials"] = Json::parse(R"({"bad name": {}})");
        expect_error(m, "/materials/bad name", "not a valid slot name");
        m["materials"] = Json::parse(R"({"a": {"color": "red"}})");
        expect_error(m, "/materials/a/color", "#rrggbb");
        m["materials"] = Json::parse(R"({"a": {"roughness": 2}})");
        expect_error(m, "/materials/a/roughness", "outside");
        m["materials"] = Json::parse(R"({"a": {"metresPerTile": 0}})");
        expect_error(m, "/materials/a/metresPerTile", "outside");
        m["materials"] = Json::parse(R"({"a": {"scale": [0, 1]}})");
        expect_error(m, "/materials/a/scale/0", "0.01 to 100");
        m["materials"] = Json::parse(R"({"a": {"material": "assets/x.json"}})");
        expect_error(m, "/materials/a/material", "not a *.material.json");
        m["materials"] = Json::parse(R"({"a": {"textur": "x"}})");
        expect_error(m, "/materials/a/textur", "unknown key", "texture");
        m["materials"] = Json::parse(R"({"a/b": {"color": 3}})");
        expect_error(m, "/materials/a~1b/color");  // a "/" in a key is escaped in the pointer
        Json guides = minimal();
        guides["guides"] = Json::parse(R"({"jumpHeight": 30})");
        expect_error(guides, "/guides/jumpHeight", "outside");
        guides["guides"] = Json::parse(R"({"jump": 3})");
        expect_error(guides, "/guides/jump", "unknown key", "jumpHeight");
        guides["guides"] = Json::parse(R"({"height": 0})");
        expect_error(guides, "/guides/height", "outside");
        guides["guides"] = Json::parse(R"({"radius": "wide"})");
        expect_error(guides, "/guides/radius");
        guides["guides"] = Json::parse(R"({"stepHeight": 60})");
        expect_error(guides, "/guides/stepHeight", "outside");
        guides["guides"] = Json::parse(R"({"slopeLimit": 90})");
        expect_error(guides, "/guides/slopeLimit", "outside");
    }
}

// ----------------------------------------------------------------------------------------------------------- polygons --
namespace {
Json polygon_brush(const char* points) {
    Json b = Json::object();
    b["id"] = "p";
    b["kind"] = "polygon";
    b["size"] = Json::parse("[0, 2, 0]");
    b["params"] = Json::object();
    b["params"]["points"] = Json::parse(points);
    return b;
}
}  // namespace

TEST_CASE("level doc: a polygon must be a simple outline with an area, counter-clockwise from above") {
    CHECK(parse(with_brush(polygon_brush("[[0, 0], [0, 3], [4, 3], [4, 0]]")))
              .ok());  // seen from above (+X right, +Z down the picture)
    // clockwise
    expect_error(with_brush(polygon_brush("[[0, 0], [4, 0], [4, 3], [0, 3]]")), "/brushes/0/params/points/0",
                 "clockwise", "Reverse");
    // a bow tie crosses itself
    expect_error(with_brush(polygon_brush("[[0, 0], [4, 3], [4, 0], [0, 3]]")), "/brushes/0/params/points/", "crosses");
    // a point on another edge touches it
    expect_error(with_brush(polygon_brush("[[0, 0], [4, 0], [4, 4], [2, 0], [0, 4]]")), "/brushes/0/params/points/",
                 "crosses or touches");
    // no area: collinear
    expect_error(with_brush(polygon_brush("[[0, 0], [2, 0], [4, 0]]")), "/brushes/0/params/points/", "folds back");
    expect_error(with_brush(polygon_brush("[[0, 0], [0, 0.002], [0.04, 0]]")), "/brushes/0/params/points/", "no area");
    // a repeated point
    expect_error(with_brush(polygon_brush("[[0, 0], [4, 0], [4, 0], [4, 3]]")), "/brushes/0/params/points/1",
                 "shorter than 1 mm");
    // too few and too many points
    expect_error(with_brush(polygon_brush("[[0, 0], [4, 0]]")), "/brushes/0/params/points", "needs 3 to 64");
    {
        std::string many = "[";
        for (int i = 0; i < 65; ++i) {
            const double a = 6.2831853 * i / 65.0;
            many += (i ? "," : "") + std::string("[") + std::to_string(10 * std::cos(a)) + "," +
                    std::to_string(-10 * std::sin(a)) + "]";
        }
        many += "]";
        expect_error(with_brush(polygon_brush(many.c_str())), "/brushes/0/params/points", "at most 64");
    }
    // size must be [0, h, 0]
    Json sized = polygon_brush("[[0, 0], [4, 0], [4, 3]]");
    sized["size"] = Json::parse("[2, 2, 0]");
    expect_error(with_brush(sized), "/brushes/0/size/0", "[0, height, 0]");
    Json noPoints = polygon_brush("[]");
    noPoints["params"] = Json::object();
    expect_error(with_brush(noPoints), "/brushes/0/params/points", "needs \"points\"");
    Json noParams = polygon_brush("[]");
    noParams.erase("params");
    expect_error(with_brush(noParams), "/brushes/0/params", "needs \"params\"");
    // a concave polygon is fine, and so is a long thin one
    CHECK(parse(with_brush(polygon_brush("[[0, 0], [0, 6], [2, 6], [2, 2], [4, 2], [4, 6], [6, 6], [6, 0]]"))).ok());
    CHECK(parse(with_brush(polygon_brush("[[0, 0], [0, 0.01], [100, 0.01], [100, 0]]"))).ok());
}

TEST_CASE("level doc: level_polygon_area is positive counter-clockwise and exact on the 0.1 mm grid") {
    const std::vector<Vec2> ccw = {{0, 0}, {0, 3}, {4, 3}, {4, 0}};
    CHECK(level_polygon_area(ccw) == doctest::Approx(12.0));
    const std::vector<Vec2> cw = {{0, 0}, {4, 0}, {4, 3}, {0, 3}};
    CHECK(level_polygon_area(cw) == doctest::Approx(-12.0));
    CHECK_FALSE(level_polygon_check(ccw).has_value());
    const auto problem = level_polygon_check(cw);
    REQUIRE(problem.has_value());
    CHECK(problem->message.find("clockwise") != std::string::npos);
    const std::vector<Vec2> far = {
        {-99999, -99999}, {-99999, 99999}, {99999, 99999}, {99999, -99999}};  // the largest outline: no overflow
    CHECK(level_polygon_area(far) == doctest::Approx(4.0 * 99999.0 * 99999.0).epsilon(1e-9));
    CHECK_FALSE(level_polygon_check(far).has_value());
}

// -------------------------------------------------------------------------------------------------------------- limits --
TEST_CASE("level doc: the limits are checked before anything is built, and 10x below them everything works") {
    // brushes
    Json many = minimal();
    many["brushes"] = Json::array();
    for (int i = 0; i < kLevelMaxBrushes + 1; ++i)
        many["brushes"].push_back(Json::object());  // not even read: the count is checked first
    expect_error(many, "/brushes", "at most 8192", "LevelGeometry");
    Json some = minimal();
    some["brushes"] = Json::array();
    for (int i = 0; i < 800; ++i) {
        Json b = box_brush(("b" + std::to_string(i + 1)).c_str());
        b["position"] = Json::array({(i % 40) * 2.0, 0, (i / 40) * 2.0});
        some["brushes"].push_back(b);
    }
    auto ok = parse(some);
    REQUIRE_MESSAGE(ok.ok(), (ok.ok() ? "" : ok.error().message));
    CHECK(level_new_brush_id(*ok) == "b801");
    // groups
    Json groups = minimal();
    groups["groups"] = Json::array();
    for (int i = 0; i < kLevelMaxGroups + 1; ++i) groups["groups"].push_back(Json::parse(R"({"id": "g"})"));
    expect_error(groups, "/groups", "at most 256");
    // materials
    Json mats = minimal();
    mats["materials"] = Json::object();
    for (int i = 0; i < kLevelMaxMaterials + 1; ++i) mats["materials"]["m" + std::to_string(i)] = Json::object();
    expect_error(mats, "/materials", "at most 64");
    // tags
    Json tags = box_brush();
    tags["tags"] = Json::array();
    for (int i = 0; i < kLevelMaxTags + 1; ++i) tags["tags"].push_back("t");
    expect_error(with_brush(tags), "/brushes/0/tags", "at most 16");
    tags["tags"] = Json::parse(R"([""])");
    expect_error(with_brush(tags), "/brushes/0/tags/0", "1 to 48");
    // a file larger than the cap is refused before it is read
    TempDir tmp("fa-level-limit");
    const std::string big = tmp.file("big.level.json");
    {
        std::ofstream out(std::filesystem::path(big), std::ios::binary);
        out.seekp(kLevelMaxFileBytes + 10);
        out.put('x');
    }
    auto tooBig = load_level_doc(big);
    REQUIRE_FALSE(tooBig.ok());
    CHECK(tooBig.error().message.find("32 MiB") != std::string::npos);
    CHECK(tooBig.error().message.find(big) != std::string::npos);
}

TEST_CASE("level doc: the cells of a level, and the limit on how many columns it may cover") {
    LevelBrush b;
    b.size = Vec3{16, 4, 16};
    b.position = Vec3{8, 0, 8};  // exactly the column (0, 0) of a 16 m grid
    LevelCellRange r = level_brush_cell_range(b, 16.0f);
    CHECK(r == LevelCellRange{false, 0, 0, 0, 0});
    CHECK(r.count() == 1);
    // the same wall turned 90 degrees is still one column (the bounds' rounding does not spill over the border)
    b.rotation = Vec3{0, 90, 0};
    r = level_brush_cell_range(b, 16.0f);
    CHECK(r.count() == 1);
    b.rotation = Vec3{0, 0, 0};
    b.position = Vec3{-8, 0, 8};
    r = level_brush_cell_range(b, 16.0f);
    CHECK(r == LevelCellRange{false, -1, 0, -1, 0});
    b.size = Vec3{40, 4, 4};
    b.position = Vec3{0, 0, 0};
    r = level_brush_cell_range(b, 16.0f);
    CHECK(r == LevelCellRange{false, -2, -1, 1, 0});  // x from -20 to 20: columns -2..1; z from -2 to 2: columns -1..0
    CHECK(r.count() == 8);
    std::int32_t cx = 0, cz = 0;
    level_cell_of(16.0f, -0.5f, 31.9f, cx, cz);
    CHECK(cx == -1);
    CHECK(cz == 1);
    CHECK(level_cell_range(make_level_doc()).empty);
    CHECK(level_cell_range(make_level_doc()).count() == 0);

    // a level of 64 x 64 columns is the largest: 4096; one more column is refused, naming the brush that pushed it over
    Json j = minimal();
    j["cellSize"] = 1;
    Json a = box_brush("a");
    a["size"] = Json::parse("[64, 1, 64]");
    a["position"] = Json::parse("[32, 0, 32]");
    j["brushes"] = Json::array({a});
    auto fits = parse(j);
    REQUIRE_MESSAGE(fits.ok(), (fits.ok() ? "" : fits.error().message));
    CHECK(level_cell_range(*fits).count() == 4096);
    Json c = box_brush("c");
    c["size"] = Json::parse("[1, 1, 1]");
    c["position"] = Json::parse("[64.5, 0, 0.5]");
    j["brushes"].push_back(c);
    expect_error(j, "/brushes/1", "columns", "cellSize");
    // ... and a far brush with a larger cellSize is fine
    j["cellSize"] = 32;
    CHECK(parse(j).ok());
}

TEST_CASE("level doc: the bounds of a brush follow its rotation, flip, corners and polygon outline") {
    LevelBrush b;
    b.size = Vec3{2, 4, 6};
    b.position = Vec3{1, 2, 3};
    LevelBounds bb = level_brush_bounds(b);
    CHECK(bb.min.x == doctest::Approx(0.0f));
    CHECK(bb.max.z == doctest::Approx(6.0f));
    b.rotation = Vec3{0, 90, 0};
    bb = level_brush_bounds(b);
    CHECK(bb.min.x == doctest::Approx(-2.0f).epsilon(1e-4));
    CHECK(bb.max.x == doctest::Approx(4.0f).epsilon(1e-4));
    CHECK(bb.max.z == doctest::Approx(4.0f).epsilon(1e-4));
    b.rotation = Vec3{0, 0, 0};
    b.corners[7] = Vec3{1, 0, 0};  // +x+y+z moves out by one
    bb = level_brush_bounds(b);
    CHECK(bb.max.x == doctest::Approx(3.0f));
    b.kind = LevelBrushKind::Polygon;
    b.size = Vec3{0, 2, 0};
    b.points = {{0, 0}, {4, 5}, {4, 0}};
    bb = level_brush_bounds(b);
    CHECK(bb.min.x == doctest::Approx(1.0f));
    CHECK(bb.max.x == doctest::Approx(5.0f));
    CHECK(bb.max.z == doctest::Approx(8.0f));
    CHECK(bb.max.y == doctest::Approx(3.0f));
    // the matrix mirrors with a flip
    LevelBrush f;
    f.flip = {true, false, false};
    const Vec3 p = level_brush_matrix(f).transform_point(Vec3{1, 0, 0});
    CHECK(p.x == doctest::Approx(-1.0f));
}

// ------------------------------------------------------------------------------------------------------------- faces --
TEST_CASE("level doc: the face keys of each kind are fixed, with their wildcards") {
    LevelBrush b;
    CHECK(level_face_keys(b) == std::vector<std::string>{"+x", "-x", "+y", "-y", "+z", "-z"});
    b.kind = LevelBrushKind::Wedge;
    CHECK(level_face_keys(b) == std::vector<std::string>{"slope", "-z", "-y", "+x", "-x"});
    b.kind = LevelBrushKind::Cylinder;
    b.sides = 3;
    CHECK(level_face_keys(b) == std::vector<std::string>{"+y", "-y", "side0", "side1", "side2"});
    CHECK(level_face_wildcards(b) == std::vector<std::string>{"side"});
    b.kind = LevelBrushKind::Stairs;
    b.steps = 2;
    CHECK(level_face_keys(b) ==
          std::vector<std::string>{"-y", "-z", "+x", "-x", "tread0", "tread1", "riser0", "riser1"});
    CHECK(level_face_wildcards(b) == std::vector<std::string>{"tread", "riser"});
    b.kind = LevelBrushKind::Arch;
    CHECK(level_face_keys(b) == std::vector<std::string>{"+z", "-z", "+y", "-y", "+x", "-x", "inner"});
    b.kind = LevelBrushKind::Polygon;
    b.points = {{0, 0}, {0, 1}, {1, 0}};
    CHECK(level_face_keys(b) == std::vector<std::string>{"+y", "-y", "side0", "side1", "side2"});
    b.clips.push_back(LevelClip{});
    b.clips.push_back(LevelClip{});
    CHECK(level_face_keys(b).back() == "clip1");
    CHECK(level_face_wildcards(b) == std::vector<std::string>{"side", "clip"});

    // which slot a face uses: the exact key, then the wildcard, then the brush's material
    b.kind = LevelBrushKind::Stairs;
    b.steps = 4;
    b.material = "stone";
    b.faceMaterials = {{"tread", "wood"}, {"tread2", "gold"}, {"-y", "dark"}};
    CHECK(level_face_material(b, "tread0") == "wood");
    CHECK(level_face_material(b, "tread2") == "gold");
    CHECK(level_face_material(b, "riser0") == "stone");
    CHECK(level_face_material(b, "-y") == "dark");
    CHECK(level_face_material(b, "+x") == "stone");

    // corners
    CHECK(level_corner_key(0) == "-x-y-z");
    CHECK(level_corner_key(7) == "+x+y+z");
    CHECK(level_corner_key(5) == "+x-y+z");
    CHECK(level_corner_key(8).empty());
    for (int i = 0; i < 8; ++i) CHECK(level_corner_index(level_corner_key(i)) == i);
    CHECK(level_corner_index("+x+y") == -1);
    CHECK(level_corner_valid(LevelBrushKind::Box, 7));
    CHECK_FALSE(level_corner_valid(LevelBrushKind::Wedge, 7));
    CHECK(level_corner_valid(LevelBrushKind::Wedge, 5));
    CHECK_FALSE(level_corner_valid(LevelBrushKind::Cylinder, 0));
}

TEST_CASE("level doc: the slot lookup of the kernel works") {
    LevelDoc doc = make_level_doc();
    LevelMaterial brick;
    brick.name = "brick";
    doc.materials.push_back(brick);
    LevelBrush b;
    b.id = "b1";
    b.material = "brick";
    b.faceMaterials = {{"+y", "default"}};
    doc.brushes.push_back(b);
    const LevelSlotOfFace slots = level_slot_function(doc, doc.brushes[0]);
    CHECK(slots("+y") == 0);
    CHECK(slots("-y") == 1);
    b.material = "missing";
    CHECK(level_slot_function(doc, b)("-y") == 0);  // an unknown slot falls back to "default"
    CHECK(brush_mesh(doc, 0).ok());
    CHECK(brush_mesh(doc.brushes[0], slots).ok());
}

// --------------------------------------------------------------------------------------------------------------- issues --
TEST_CASE("level doc: level_doc_issues reports what a hand-built document breaks, at most the cap") {
    LevelDoc doc = make_level_doc();
    CHECK(level_doc_issues(doc).empty());
    doc.cellSize = 0.0f;
    doc.brushes.resize(100);
    for (std::size_t i = 0; i < doc.brushes.size(); ++i) {
        doc.brushes[i].id = "same";
        doc.brushes[i].size = Vec3{0, 0, 0};
    }
    const auto issues = level_doc_issues(doc);
    CHECK(issues.size() == kLevelMaxIssues);
    CHECK(issues[0].pointer == "/cellSize");
    CHECK(level_doc_issues(doc, 3).size() == 3);
    // a document that is not valid is not written
    TempDir tmp("fa-level-save");
    const std::string path = tmp.file("bad.level.json");
    auto saved = save_level_doc(path, doc);
    REQUIRE_FALSE(saved.ok());
    CHECK(saved.error().message.find("/cellSize") != std::string::npos);
    CHECK_FALSE(std::filesystem::exists(fs::path_from_utf8(path)));
    // a missing "default" slot
    LevelDoc noDefault;
    const auto missing = level_doc_issues(noDefault);
    REQUIRE_FALSE(missing.empty());
    CHECK(missing[0].pointer == "/materials");
}

// ---------------------------------------------------------------------------------------------------------------- files --
TEST_CASE(
    "level doc: save and load write through a temporary file, in a folder with an accent, and say why they cannot") {
    TempDir tmp("fa-level-io");
    const std::filesystem::path folder = tmp.dir / std::filesystem::path(u8"niveles/sal\u00f3n");
    const std::string path = fs::path_to_utf8(folder / "hall.level.json");  // UTF-8, as fa::fs wants it
    auto original = parse(full_doc());
    REQUIRE(original.ok());
    REQUIRE_MESSAGE(save_level_doc(path, *original).ok(), "save");
    auto loaded = load_level_doc(path);
    REQUIRE_MESSAGE(loaded.ok(), (loaded.ok() ? "" : loaded.error().message));
    CHECK(*loaded == *original);
    auto text = fs::read_text(path);
    REQUIRE(text.ok());
    CHECK(text->back() == '\n');
    CHECK(text->find('\r') == std::string::npos);
    // no temporary file is left next to it
    int files = 0;
    for (const auto& e : std::filesystem::directory_iterator(folder)) {
        (void)e;
        ++files;
    }
    CHECK(files == 1);
    // it is read again every time (no cache): a change shows
    LevelDoc changed = *original;
    changed.cellSize = 32.0f;
    REQUIRE(save_level_doc(path, changed).ok());
    auto again = load_level_doc(path);
    REQUIRE(again.ok());
    CHECK(again->cellSize == 32.0f);

    REQUIRE(fs::write_text(path, "{ not json").ok());
    CHECK_FALSE(load_level_doc(path).ok());
    REQUIRE(fs::write_text(path, R"({"format": "factoria.level/1", "brushes": [{"id": "a", "kind": "box"}]})").ok());
    auto noSize = load_level_doc(path);
    REQUIRE_FALSE(noSize.ok());
    CHECK(noSize.error().message.find(path) != std::string::npos);
    CHECK(noSize.error().message.find("/brushes/0/size") != std::string::npos);
    auto missing = load_level_doc(tmp.file("nope.level.json"));
    REQUIRE_FALSE(missing.ok());
    CHECK(missing.error().message.find("cannot read the level document") != std::string::npos);
    CHECK(missing.error().hint.find("level.json") != std::string::npos);
}

// ------------------------------------------------------------------------------------------------------------- schema --
TEST_CASE("level schema: schemas/level.schema.json is the schema the code builds, and documents pass it") {
    namespace stdfs = std::filesystem;
    const stdfs::path file = stdfs::path(FA_REPO_ROOT) / "schemas" / "level.schema.json";
    const Json built = level_schema();
    if (const char* regenerate = std::getenv("FA_REGENERATE_LEVEL_SCHEMA");
        regenerate && std::string(regenerate) == "1") {
        std::ofstream out(file, std::ios::binary);
        out << built.dump(2) << "\n";
    }
    auto text = fs::read_text(fs::path_to_utf8(file));
    REQUIRE(text.ok());
    auto schema = parse_json(*text, "level.schema.json");
    REQUIRE(schema.ok());
    CHECK_MESSAGE(
        *schema == built,
        "schemas/level.schema.json is out of date: run the tests with FA_REGENERATE_LEVEL_SCHEMA=1 to write it again");
    CHECK(check_schema_patterns(*schema).empty());
    for (const char* k : {"format", "cellSize", "gridSize", "texelsPerMetre", "materials", "groups", "brushes",
                          "guides", "texturing", "kit"})
        CHECK_MESSAGE((*schema)["properties"].contains(k), k);
    CHECK(validate_json(*schema, minimal()).empty());
    auto doc = parse(full_doc());
    REQUIRE(doc.ok());
    const Json full = level_doc_to_json(*doc);
    const auto errors = validate_json(*schema, full);
    CHECK_MESSAGE(errors.empty(), (errors.empty() ? "" : errors[0].to_string()));
    Json bad = full;
    bad["brushes"][0]["kind"] = "sphere";
    CHECK_FALSE(validate_json(*schema, bad).empty());
    Json bad2 = full;
    bad2["brushes"][0]["size"] = Json::parse("[1, 2]");
    CHECK_FALSE(validate_json(*schema, bad2).empty());
    Json bad3 = full;
    bad3["bogus"] = 1;
    CHECK_FALSE(validate_json(*schema, bad3).empty());
    Json bad4 = full;
    bad4["brushes"][0]["corners"]["+x+y"] = Json::parse("[0, 0, 0]");
    CHECK_FALSE(validate_json(*schema, bad4).empty());
    Json bad5 = full;
    bad5["materials"]["brick"]["color"] = "red";
    CHECK_FALSE(validate_json(*schema, bad5).empty());
}

// ------------------------------------------------------------------------------------------------------------- components --
TEST_CASE("level components: LevelGeometry is reflected, every field with a doc string") {
    ensure_builtin_components();
    const std::vector<std::string> names = {"document",    "enabled",       "collision",   "occluders",
                                            "castShadows", "lightmapScale", "guideEntity", "baked"};
    const TypeInfo* t = TypeRegistry::global().find("LevelGeometry");
    REQUIRE(t != nullptr);
    CHECK(t->doc.size() > 100);
    CHECK(t->fields.size() == names.size());  // the runtime slot is not reflected
    for (const std::string& n : names) {
        CAPTURE(n);
        const FieldInfo* f = field_of("LevelGeometry", n);
        REQUIRE(f != nullptr);
        CHECK(f->doc.size() > 30);
        CHECK(f->serialized);
    }
    CHECK(field_of("LevelGeometry", "collision")->kind == FieldKind::Enum);
    CHECK(field_of("LevelGeometry", "guideEntity")->kind == FieldKind::Entity);
}

TEST_CASE("level components: the defaults are stored as nothing, and a scene keeps the values it was given") {
    World w;
    const Json scene = Json::parse(R"({"format":"factoria.scene/1","entities":[
      {"id":"hall","components":{"LevelGeometry":{"document":"assets/levels/hall.level.json"}}},
      {"id":"cave","components":{"LevelGeometry":{"document":"assets/levels/cave.level.json","enabled":false,
          "collision":"none","occluders":true,"castShadows":false,"lightmapScale":2.5,"guideEntity":"hero",
          "baked":"assets/levels/cave_baked"}}},
      {"id":"hero","components":{}}]})");
    const LoadReport report = load_scene(w, scene, "level.scene.json");
    INFO(report.summary());
    REQUIRE(report.ok());
    CHECK(report.messages.empty());
    const Json saved = save_scene(w);
    for (const Json& e : saved["entities"])
        if (e["id"] == "hall") {
            const Json& v = e["components"]["LevelGeometry"];
            CHECK(v.size() == 1);
            CHECK(v["document"] == "assets/levels/hall.level.json");
        }
    World again;
    REQUIRE(load_scene(again, saved, "again.scene.json").ok());
    CHECK(save_scene(again) == saved);
    const LevelGeometry* hall = again.get<LevelGeometry>(again.find("hall"));
    REQUIRE(hall != nullptr);
    CHECK(hall->enabled);
    CHECK(hall->collision == LevelCollision::Mesh);
    CHECK_FALSE(hall->occluders);
    CHECK(hall->castShadows);
    CHECK(hall->lightmapScale == 1.0f);
    CHECK(hall->guideEntity == kNullEntity);
    CHECK(hall->baked.empty());
    CHECK(hall->runtime.state == nullptr);
    const LevelGeometry* cave = again.get<LevelGeometry>(again.find("cave"));
    REQUIRE(cave != nullptr);
    CHECK_FALSE(cave->enabled);
    CHECK(cave->collision == LevelCollision::None);
    CHECK(cave->occluders);
    CHECK_FALSE(cave->castShadows);
    CHECK(cave->lightmapScale == 2.5f);
    CHECK(cave->guideEntity == again.find("hero"));
    CHECK(cave->baked == "assets/levels/cave_baked");
    // a collision mode that does not exist is refused, naming the field
    World bad;
    const LoadReport badReport = load_scene(bad, Json::parse(R"({"format":"factoria.scene/1","entities":[
      {"id":"v","components":{"LevelGeometry":{"collision":"solid"}}}]})"),
                                            "bad.scene.json");
    CHECK_FALSE(badReport.ok());
}

TEST_CASE("level doc: the character body of the guides is optional and written only when set") {
    Json j = minimal();
    j["guides"] =
        Json::parse(R"({"jumpHeight": 1.5, "height": 2.0, "radius": 0.3, "stepHeight": 0.4, "slopeLimit": 50})");
    auto d = parse(j);
    REQUIRE(d.ok());
    REQUIRE(d->guides.has_value());
    CHECK(d->guides->height == std::optional<float>(2.0f));
    CHECK(d->guides->radius == std::optional<float>(0.3f));
    CHECK(d->guides->stepHeight == std::optional<float>(0.4f));
    CHECK(d->guides->slopeLimit == std::optional<float>(50.0f));
    const Json out = level_doc_to_json(*d);
    CHECK(out["guides"]["height"].get<double>() == doctest::Approx(2.0));
    auto again = parse(out);
    REQUIRE(again.ok());
    CHECK(*again == *d);
    // a level that does not set them writes none of the four keys
    j["guides"] = Json::parse(R"({"jumpHeight": 1.5})");
    auto plain = parse(j);
    REQUIRE(plain.ok());
    CHECK_FALSE(plain->guides->height.has_value());
    const Json plainOut = level_doc_to_json(*plain);
    CHECK_FALSE(plainOut["guides"].contains("height"));
    CHECK_FALSE(plainOut["guides"].contains("slopeLimit"));
}
