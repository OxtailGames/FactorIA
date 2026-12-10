// project.validate and timeline documents (*.timeline.json, docs/animation/ANIMATION_TIMELINE.md): every problem at its JSON pointer, a
// sound that is not in the project, warnings that do not fail the project.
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

TEST_CASE("validate: a good timeline adds nothing; a typo, a command that is not allowed and overlapping fades are "
          "errors at their pointer") {
    Project p;
    p.file("assets/sfx/hit.wav", "RIFF");
    p.file("assets/t/good.timeline.json", R"({"format":"factoria.timeline/1","duration":10,"tracks":[
        {"kind":"card","items":[{"at":1,"duration":2,"text":"Hello"}]},
        {"kind":"sound","items":[{"at":2,"sound":"assets/sfx/hit.wav"}]},
        {"kind":"command","items":[{"at":3,"command":"feel.shake"}]}]})");
    p.file("assets/t/bad.timeline.json", R"({"format":"factoria.timeline/1","durration":10,"duration":10,"tracks":[
        {"kind":"command","items":[{"at":3,"command":"fs.delete"}]},
        {"kind":"fade","items":[{"at":0,"duration":4,"to":1},{"at":2,"duration":2,"to":0}]}]})");
    const ValidationReport r = validate_project(p.dir);
    CHECK_FALSE(r.ok);
    for (const auto& e : r.errors) CHECK_MESSAGE(e.file != "assets/t/good.timeline.json", e.to_string());
    const ValidationIssue* typo = find(r.errors, "assets/t/bad.timeline.json", "/durration");
    REQUIRE(typo);
    CHECK(typo->hint.find("duration") != std::string::npos);
    CHECK(find(r.errors, "assets/t/bad.timeline.json", "/tracks/0/items/0/command"));
    CHECK(find(r.errors, "assets/t/bad.timeline.json", "/tracks/1/items/1/at"));
}

TEST_CASE("validate: a missing sound of a timeline is an error with the fix, and a file that is not JSON is reported") {
    Project p;
    p.file("assets/t/gone.timeline.json", R"({"format":"factoria.timeline/1","duration":5,"tracks":[
        {"kind":"sound","items":[{"at":1,"sound":"assets/sfx/absent.wav"}]}]})");
    p.file("assets/t/notjson.timeline.json", "{ nope");
    const ValidationReport r = validate_project(p.dir);
    const ValidationIssue* sound = find(r.errors, "assets/t/gone.timeline.json", "/tracks/0/items/0/sound");
    REQUIRE(sound);
    CHECK_FALSE(sound->hint.empty());
    bool broken = false;
    for (const auto& e : r.errors) broken = broken || e.file == "assets/t/notjson.timeline.json";
    CHECK(broken);
}
