// project.validate and rewrite documents (*.rewrite.json, docs/ai-guide/AI_GUIDE_TILEMAPS_GENERATE.md, "Rewrite rules"): every problem at its
// JSON pointer, rules that can never match are warnings that do not fail the project.
#include <doctest.h>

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

TEST_CASE("validate: a good rewrite document adds nothing; a typo and a bad step are errors at their pointer") {
    Project p;
    p.file("rules/good.rewrite.json", R"({"format":"factoria.rewrite/1","values":{"water":1},
        "rules":{"grow":{"from":["water ."],"to":["water water"],"rotate":true}},
        "program":[{"apply":"grow","times":4}]})");
    p.file("rules/bad.rewrite.json", R"({"values":{"water":1},
        "rules":{"grow":{"from":["water ."],"to":["water water"],"wieght":2}},
        "program":[{"apply":"grow","times":4,"max":9},{"apply":"nope","times":1}]})");
    const ValidationReport r = validate_project(p.dir);
    CHECK_FALSE(r.ok);
    for (const auto& e : r.errors) CHECK_MESSAGE(e.file != "rules/good.rewrite.json", e.to_string());
    for (const auto& w : r.warnings) CHECK_MESSAGE(w.file != "rules/good.rewrite.json", w.to_string());
    const ValidationIssue* typo = find(r.errors, "rules/bad.rewrite.json", "/rules/grow/wieght");
    REQUIRE(typo);
    CHECK(typo->hint.find("weight") != std::string::npos);
    CHECK(find(r.errors, "rules/bad.rewrite.json", "/program/0/max"));
    CHECK(find(r.errors, "rules/bad.rewrite.json", "/program/1/apply"));
}

TEST_CASE("validate: a file that is not JSON is reported, and a rule that can never match is only a warning") {
    Project p;
    p.file("rules/notjson.rewrite.json", "{ nope");
    // `road` is a number nothing writes and no name gives: the rule needs a cell nobody can make.
    p.file("rules/never.rewrite.json", R"({"rules":{"pave":{"from":["7 ."],"to":["7 7"]}},
        "program":[{"apply":"pave","times":2}]})");
    const ValidationReport r = validate_project(p.dir);
    bool broken = false;
    for (const auto& e : r.errors) broken = broken || e.file == "rules/notjson.rewrite.json";
    CHECK(broken);
    for (const auto& e : r.errors) CHECK_MESSAGE(e.file != "rules/never.rewrite.json", e.to_string());
    const ValidationIssue* never = find(r.warnings, "rules/never.rewrite.json", "/program/0/apply");
    REQUIRE(never);
    CHECK_FALSE(never->hint.empty());
}

TEST_CASE(
    "validate: a rewrite document may use the names of a Tilemap's rules.values; a name known nowhere is an error") {
    Project p;
    p.file("scenes/map.scene.json", R"({"format":"factoria.scene/1","entities":[
        {"id":"map","components":{"Tilemap":{"tileSize":[16,16],"width":2,"height":2,"tiles":[0,0,0,0],
            "rules":{"values":{"water":1,"rock":7}}}}}]})");
    p.file("prefabs/pond.prefab.json", R"({"format":"factoria.prefab/1","entity":
        {"id":"pond","components":{"Tilemap":{"tileSize":[16,16],"width":1,"height":1,"tiles":[0],
            "rules":{"values":{"lava":9}}}}}})");
    // Names only the Tilemaps give (scene and prefab): no error.
    p.file("rules/names.rewrite.json", R"({"rules":{"grow":{"from":["water ."],"to":["water water"],"rotate":true},
        "burn":{"from":["lava"],"to":["rock"]}}, "program":[{"apply":"grow","times":4},{"apply":"burn","times":1}]})");
    // `watr` is no document value and no Tilemap value: still an error that suggests `water`.
    p.file("rules/typo.rewrite.json", R"({"rules":{"grow":{"from":["watr ."],"to":["water water"]}},
        "program":[{"apply":"grow","times":4}]})");
    // Needs the value 7, which only a Tilemap of the project gives: a grid with it may match, so no warning.
    p.file("rules/seven.rewrite.json", R"({"rules":{"pave":{"from":["7 ."],"to":["7 7"]}},
        "program":[{"apply":"pave","times":2}]})");
    // Needs 8, which nothing gives: the warning says what it assumed.
    p.file("rules/eight.rewrite.json", R"({"rules":{"pave":{"from":["8 ."],"to":["8 8"]}},
        "program":[{"apply":"pave","times":2}]})");
    // The document's own number wins over the project's: water is 2 here, 1 in the Tilemap, and that is no conflict.
    p.file("rules/own.rewrite.json",
           R"({"values":{"water":2},"rules":{"grow":{"from":["water ."],"to":["water water"]}},
        "program":[{"apply":"grow","times":4}]})");
    const ValidationReport r = validate_project(p.dir);
    for (const auto& e : r.errors) {
        CHECK_MESSAGE(e.file != "rules/own.rewrite.json", e.to_string());
        CHECK_MESSAGE(e.file != "rules/names.rewrite.json", e.to_string());
        CHECK_MESSAGE(e.file != "rules/seven.rewrite.json", e.to_string());
    }
    for (const auto& w : r.warnings) {
        CHECK_MESSAGE(w.file != "rules/seven.rewrite.json", w.to_string());
        CHECK_MESSAGE(w.file != "rules/own.rewrite.json", w.to_string());
    }
    const ValidationIssue* typo = nullptr;
    for (const auto& e : r.errors)
        if (e.file == "rules/typo.rewrite.json") typo = &e;
    REQUIRE(typo);
    CHECK(typo->message.find("watr") != std::string::npos);
    CHECK(typo->hint.find("water") != std::string::npos);
    const ValidationIssue* eight = find(r.warnings, "rules/eight.rewrite.json", "/program/0/apply");
    REQUIRE(eight);
    CHECK(eight->message.find("holds only 0") != std::string::npos);
}
