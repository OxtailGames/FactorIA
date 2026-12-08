// model.variants and the `model` item of review.sheet / review.pick (docs/MODELING.md "Variants", docs/assets/ASSETS_REVIEW.md).
// Models are drawn by the software view of model.preview, so these tests need no GPU.
#include <doctest.h>

#include <cmath>
#include <fstream>
#include <set>

#include "asset_test_helpers.h"
#include "fa/core/fs.h"
#include "fa/scene/model_doc.h"
#include "fa/tooling/model_variants.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/tooling.h"

using namespace fa;
using namespace fa::testing;
namespace stdfs = std::filesystem;

namespace {

const char* kKit = R"({"format": "factoria.model/1", "doc": "a kit",
    "knobs": {
        "width": {"default": 2, "min": 1, "max": 4, "step": 0.5, "doc": "Width in metres."},
        "wall": {"default": "stone", "choices": ["stone", "wood"], "doc": "Which material the box uses."},
        "tall": {"default": false, "doc": "A boolean."}},
    "materials": {"stone": {"color": [0.5, 0.5, 0.5, 1]}, "wood": {"color": [0.5, 0.3, 0.1, 1]}},
    "nodes": [{"op": "box", "id": "body", "size": [{"$knob": "width"}, 1, 1], "material": {"$knob": "wall"}}]})";

struct VariantProject {
    ScratchShareHome home;
    TempDir tmp;
    std::string dir;
    CommandRegistry reg;
    VariantProject() {
        dir = tmp.str();
        REQUIRE(create_project(dir, "3d-empty").ok());
        register_tooling_commands(reg, dir);
        write_all(file("assets/models/kit.model.json"), kKit);
    }
    stdfs::path file(const std::string& rel) const {
        return stdfs::path(dir) / stdfs::path(std::u8string(rel.begin(), rel.end()));
    }
    bool exists(const std::string& rel) const { return stdfs::exists(file(rel)); }
    CommandResult call(const std::string& name, const Json& args) const { return reg.call(name, args); }
    Json ok(const std::string& name, const Json& args) const {
        CommandResult r = reg.call(name, args);
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result;
    }
    Json manifest(const std::string& sheet) const {
        return parse_json(read_all(file(".factoria/review/" + sheet + "/manifest.json")), "manifest").value();
    }
};

std::string text_of(const CommandResult& r) {
    return r.error.value("code", std::string()) + ": " + r.error.value("message", std::string()) + " | " +
           r.error.value("hint", std::string());
}
bool has(const std::string& s, const std::string& needle) { return s.find(needle) != std::string::npos; }

}  // namespace

TEST_CASE("model.variants: the same seed gives the same variants, ranges and steps are honoured, duplicates are skipped") {
    VariantProject p;
    const Json args = {{"path", "assets/models/kit.model.json"}, {"count", 6}, {"seed", 7}, {"dryRun", true},
                       {"ranges", {{"width", {2, 3}}}}};
    const Json a = p.ok("model.variants", args);
    const Json b = p.ok("model.variants", args);
    CHECK(a["variants"] == b["variants"]);
    CHECK(a["dryRun"] == true);
    CHECK_FALSE(p.exists("assets/models/kit.v1.model.json"));  // a dry run writes nothing
    REQUIRE(a["variants"].size() >= 1);
    std::set<std::string> seen;
    for (const Json& v : a["variants"]) {
        const double w = v["knobs"]["width"].get<double>();
        CHECK(w >= 2.0);
        CHECK(w <= 3.0);
        CHECK(w * 2 == doctest::Approx(std::round(w * 2)));  // step 0.5
        CHECK(v["knobs"].contains("wall"));
        CHECK_FALSE(v["knobs"].contains("tall"));  // booleans vary only when named
        CHECK(seen.insert(v["knobs"].dump()).second);
    }
    Json other = args;
    other["seed"] = 8;
    CHECK(p.ok("model.variants", other)["variants"] != a["variants"]);
    // Only 3 widths x 2 walls exist inside the range: asking for more gives fewer, with the reason.
    Json many = args;
    many["count"] = 20;
    const Json c = p.ok("model.variants", many);
    CHECK(c["variants"].size() <= 6);
    CHECK(c.contains("warnings"));
}

TEST_CASE("model.variants: writes a document and a preview per variant that a game can bake") {
    VariantProject p;
    const Json r = p.ok("model.variants", {{"path", "assets/models/kit.model.json"}, {"count", 3}, {"seed", 1}});
    REQUIRE(r["variants"].size() == 3);
    for (const Json& v : r["variants"]) {
        const std::string doc = v["document"];
        CHECK(p.exists(doc));
        CHECK(p.exists(v["preview"].get<std::string>()));
        CHECK(doc.find(".v") != std::string::npos);
        auto loaded = load_model_doc(fs::path_to_utf8(p.file(doc)));
        REQUIRE(loaded.ok());
        REQUIRE(loaded->knobs.size() == 3);
        CHECK(loaded->knobs[0].def == v["knobs"]["width"]);
    }
    CHECK(r["reviewSheet"]["items"].size() == 3);
    // A second run would replace files it made: refused unless overwrite.
    const CommandResult again = p.call("model.variants", {{"path", "assets/models/kit.model.json"}, {"count", 3}, {"seed", 1}});
    CHECK_FALSE(again.ok);
    CHECK(again.error["code"] == "exists");
    p.ok("model.variants", {{"path", "assets/models/kit.model.json"}, {"count", 3}, {"seed", 1}, {"overwrite", true}});
}

TEST_CASE("model.variants: errors teach") {
    VariantProject p;
    write_all(p.file("assets/models/plain.model.json"),
              R"({"format": "factoria.model/1", "nodes": [{"op": "box", "id": "b", "size": [1, 1, 1]}]})");
    CommandResult r = p.call("model.variants", {{"path", "assets/models/plain.model.json"}, {"count", 2}});
    CHECK_FALSE(r.ok);
    CHECK(has(text_of(r), "knob"));
    CHECK(has(text_of(r), "model.edit"));
    r = p.call("model.variants", {{"path", "assets/models/kit.model.json"}, {"count", 1000}});
    CHECK_FALSE(r.ok);
    CHECK(has(text_of(r), "/count"));
    r = p.call("model.variants", {{"path", "assets/models/kit.model.json"}, {"vary", {"widht"}}});
    CHECK_FALSE(r.ok);
    CHECK(has(text_of(r), "width"));  // did you mean
    r = p.call("model.variants", {{"path", "assets/models/kit.model.json"}, {"ranges", {{"width", {0, 9}}}}});
    CHECK_FALSE(r.ok);
    CHECK(has(text_of(r), "/ranges/width"));
    r = p.call("model.variants", {{"path", "assets/models/kit.model.json"}, {"bogus", 1}});
    CHECK_FALSE(r.ok);
}

TEST_CASE("review.sheet: a model item is drawn with its knobs; review.pick bakes the kept variant and drops the rest") {
    VariantProject p;
    const Json v = p.ok("model.variants", {{"path", "assets/models/kit.model.json"}, {"count", 3}, {"seed", 3}});
    const Json sheet = p.ok("review.sheet", v["reviewSheet"]);
    REQUIRE(sheet["items"].size() == 3);
    for (const Json& item : sheet["items"]) {
        CHECK(item["type"] == "model");
        CHECK(item["ok"] == true);
        CHECK(item["candidate"] == true);
        CHECK(has(item["info"].get<std::string>(), "width"));
    }
    const std::string sheetId = sheet["sheet"];
    const std::string kept = sheet["items"][1]["source"];
    const std::string dropped = sheet["items"][0]["source"];
    const Json picked = p.ok("review.pick", {{"sheet", sheetId}, {"n", 2}});
    INFO(picked.dump());
    REQUIRE(picked.contains("type"));
    CHECK(picked["type"] == "model");
    CHECK_FALSE(p.exists(dropped));
    CHECK(p.exists(kept));
    REQUIRE(picked.contains("step"));
    REQUIRE_MESSAGE(picked["step"].contains("baked"), picked.dump());
    const std::string glb = picked["step"]["baked"]["output"];
    CHECK(p.exists(glb));
    // the recipe records the knob values of the kept variant
    const Json assets = parse_json(read_all(p.file("assets.json")), "assets.json").value();
    REQUIRE(assets["assets"].contains(glb));
    REQUIRE_MESSAGE(assets["assets"][glb].contains("provenance"), assets["assets"][glb].dump());
    REQUIRE_MESSAGE(assets["assets"][glb]["provenance"].contains("recipe"), assets["assets"][glb].dump());
    REQUIRE_MESSAGE(assets["assets"][glb]["provenance"]["recipe"].contains("args"), assets["assets"][glb].dump());
    CHECK(assets["assets"][glb]["provenance"]["recipe"]["args"]["knobs"] == v["variants"][1]["knobs"]);
    CHECK(p.manifest(sheetId)["picked"]["n"] == 2);
}

TEST_CASE("review.sheet: a model item must be a .model.json and knobs belong to model items") {
    VariantProject p;
    write_png(p.file("assets/red.png"), make_image(8, 8, {200, 30, 30, 255}));
    CommandResult r = p.call("review.sheet", {{"items", {{{"model", "assets/red.png"}}}}});
    CHECK_FALSE(r.ok);
    r = p.call("review.sheet", {{"items", {{{"image", "assets/red.png"}, {"knobs", {{"width", 2}}}}}}});
    CHECK_FALSE(r.ok);
    CHECK(has(text_of(r), "/items/0/knobs"));
}
