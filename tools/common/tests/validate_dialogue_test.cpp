// project.validate and dialogue files (*.dialogue, docs/DIALOGUE.md): errors with line and column, stem collisions, translations and
// voice files against the line ids.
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
                            const std::string& text) {
    for (const auto& i : list)
        if (i.file == file && i.message.find(text) != std::string::npos) return &i;
    return nullptr;
}

}  // namespace

TEST_CASE("validate: a good dialogue adds no error; a jump to a missing node is an error with its line") {
    Project p;
    p.file("assets/dialogue/good.dialogue", "@start a\n== a\nelder: Hi. #id:111111\nend\n");
    p.file("assets/dialogue/bad.dialogue", "@start a\n== a\nelder: Hi. #id:111111\n-> nowhere\n");
    const ValidationReport r = validate_project(p.dir);
    CHECK_FALSE(r.ok);
    for (const auto& e : r.errors) CHECK_MESSAGE(e.file != "assets/dialogue/good.dialogue", e.to_string());
    const ValidationIssue* jump = find(r.errors, "assets/dialogue/bad.dialogue", "line 4");
    REQUIRE(jump);
    CHECK_FALSE(jump->hint.empty());
}

TEST_CASE("validate: two dialogues with one name are an error; a line without an id is a warning") {
    Project p;
    p.file("assets/a/Elder.dialogue", "== start\nelder: Hi.\nend\n");
    p.file("assets/b/elder.dialogue", "== start\nelder: Hi. #id:111111\nend\n");
    const ValidationReport r = validate_project(p.dir);
    CHECK(find(r.errors, "assets/a/Elder.dialogue", "shares its file name"));
    CHECK(find(r.errors, "assets/b/elder.dialogue", "shares its file name"));
    CHECK(find(r.warnings, "assets/a/Elder.dialogue", "id"));
}

TEST_CASE("validate: translations and voice files that match no line are warnings") {
    Project p;
    p.file("factoria.json",
           R"({"format":"factoria.project/1","name":"g","id":"com.example.g","mainScene":"scenes/main.scene.json",
        "localization":{"defaultLanguage":"en","languages":["en","es"]}})");
    p.file("assets/dialogue/elder.dialogue", "== start\nelder: Hi. #id:111111\nelder: Bye. #id:222222\nend\n");
    p.file("locales/en.json", R"({"dialogue":{"elder":{"111111":"Hi.","222222":"Bye."}}})");
    p.file("locales/es.json", R"({"dialogue":{"elder":{"111111":"Hola.","999999":"?"}}})");
    p.file("assets/voice/es/elder/111111.ogg", "x");
    p.file("assets/voice/es/elder/777777.ogg", "x");
    const ValidationReport r = validate_project(p.dir);
    CHECK(find(r.warnings, "assets/dialogue/elder.dialogue", "222222"));  // missing in es
    CHECK(find(r.warnings, "locales/es.json", "dialogue.elder.999999"));
    CHECK(find(r.warnings, "assets/voice/es/elder/777777.ogg", "has no such line"));
    CHECK_FALSE(find(r.warnings, "assets/voice/es/elder/111111.ogg", "has no such line"));
}
