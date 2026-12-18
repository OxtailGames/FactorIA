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
