// project.validate and level documents (*.level.json, docs/modeling/MODELING_LEVELS.md): a document that does not load is an error at its
// JSON pointer, and a LevelGeometry that names a document that is not there (or is not a level document) is an error with the fix.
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
        REQUIRE(create_project(tmp.sub("game"), "3d-empty").ok());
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

std::string scene_with(const std::string& document) {
    return R"({"format":"factoria.scene/1","entities":[{"id":"lvl","components":{"LevelGeometry":{"document":")" +
           document + R"("}}}]})";
}

}  // namespace

TEST_CASE("validate: a good level document adds nothing; a typo, a bad size and a file that is not JSON are errors") {
    Project p;
    p.file("assets/l/good.level.json",
           R"({"format":"factoria.level/1","brushes":[{"id":"a","kind":"box","size":[2,2,2]}]})");
    p.file("assets/l/typo.level.json",
           R"({"format":"factoria.level/1","brushes":[{"id":"a","kind":"bxo","size":[2,2,2]}]})");
    p.file("assets/l/size.level.json",
           R"({"format":"factoria.level/1","brushes":[{"id":"a","kind":"box","size":[0,2,2]}]})");
    p.file("assets/l/notjson.level.json", "{ nope");
    const ValidationReport r = validate_project(p.dir);
    CHECK(find(r.errors, "assets/l/good.level.json", "") == nullptr);
    CHECK(find(r.warnings, "assets/l/good.level.json", "") == nullptr);
    const ValidationIssue* typo = find(r.errors, "assets/l/typo.level.json", "/brushes/0/kind");
    REQUIRE(typo);
    CHECK_FALSE(typo->hint.empty());
    CHECK(find(r.errors, "assets/l/size.level.json", "/brushes/0/size/0"));
    CHECK(find(r.errors, "assets/l/notjson.level.json", ""));
}

TEST_CASE("validate: a slot whose texture or material file is missing is a warning at its pointer") {
    Project p;
    p.file("assets/l/a.level.json",
           R"({"format":"factoria.level/1","materials":{"brick":{"texture":"assets/tex/brick.png"},
               "wall":{"material":"assets/m/wall.material.json"}},
               "brushes":[{"id":"a","kind":"box","size":[2,2,2],"material":"brick"}]})");
    ValidationReport r = validate_project(p.dir);
    CHECK(find(r.errors, "assets/l/a.level.json", "") == nullptr);
    CHECK(find(r.warnings, "assets/l/a.level.json", "/materials/brick/texture"));
    CHECK(find(r.warnings, "assets/l/a.level.json", "/materials/wall/material"));
    p.file("assets/tex/brick.png", "x");
    r = validate_project(p.dir);
    CHECK(find(r.warnings, "assets/l/a.level.json", "/materials/brick/texture") == nullptr);
}

TEST_CASE("validate: a LevelGeometry must name an existing *.level.json") {
    Project p;
    p.file("assets/l/real.level.json", R"({"format":"factoria.level/1"})");
    p.file("assets/v/vox.voxel.json", R"({"format":"factoria.voxel/1","size":[2,2,2]})");
    p.file("scenes/ok.scene.json", scene_with("assets/l/real.level.json"));
    p.file("scenes/gone.scene.json", scene_with("assets/l/rael.level.json"));
    p.file("scenes/wrong.scene.json", scene_with("assets/v/vox.voxel.json"));
    const ValidationReport r = validate_project(p.dir);
    const std::string ptr = "/entities/0/components/LevelGeometry/document";
    CHECK(find(r.errors, "scenes/ok.scene.json", ptr) == nullptr);
    const ValidationIssue* gone = find(r.errors, "scenes/gone.scene.json", ptr);
    REQUIRE(gone);
    CHECK(gone->message.find("does not exist") != std::string::npos);
    CHECK(gone->hint.find("assets/l/real.level.json") != std::string::npos);
    const ValidationIssue* wrong = find(r.errors, "scenes/wrong.scene.json", ptr);
    REQUIRE(wrong);
    CHECK(wrong->message.find("not a level document") != std::string::npos);
    CHECK(wrong->hint.find("assets/l/real.level.json") != std::string::npos);
}

TEST_CASE("validate: a project with no level document is told how to make one") {
    Project p;
    p.file("scenes/gone.scene.json", scene_with("assets/l/none.level.json"));
    const ValidationReport r = validate_project(p.dir);
    const ValidationIssue* gone =
        find(r.errors, "scenes/gone.scene.json", "/entities/0/components/LevelGeometry/document");
    REQUIRE(gone);
    CHECK(gone->hint.find("level.create") != std::string::npos);
}
