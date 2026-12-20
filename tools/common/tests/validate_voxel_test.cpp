// project.validate and voxel documents (*.voxel.json, docs/modeling/MODELING_VOXELS.md): a document that does not load is an error at its
// JSON pointer, and a VoxelVolume that names a document that is not there (or is not a voxel document) is an error with the fix.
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

}  // namespace

TEST_CASE("validate: a good voxel document adds nothing; a typo, a bad size and a file that is not JSON are errors") {
    Project p;
    p.file("assets/v/good.voxel.json", R"({"format":"factoria.voxel/1","size":[2,2,2],"palette":["#ff0000"]})");
    p.file("assets/v/typo.voxel.json", R"({"format":"factoria.voxel/1","size":[2,2,2],"pallete":["#ff0000"]})");
    p.file("assets/v/size.voxel.json", R"({"format":"factoria.voxel/1","size":[0,2,2]})");
    p.file("assets/v/notjson.voxel.json", "{ nope");
    const ValidationReport r = validate_project(p.dir);
    CHECK_FALSE(r.ok);
    for (const auto& e : r.errors) CHECK_MESSAGE(e.file != "assets/v/good.voxel.json", e.to_string());
    const ValidationIssue* typo = find(r.errors, "assets/v/typo.voxel.json", "/pallete");
    REQUIRE_MESSAGE(typo, "no error at /pallete");
    CHECK(typo->hint.find("palette") != std::string::npos);
    CHECK(find(r.errors, "assets/v/size.voxel.json", "/size/0"));
    bool broken = false;
    for (const auto& e : r.errors) broken = broken || e.file == "assets/v/notjson.voxel.json";
    CHECK(broken);
}

TEST_CASE("validate: a VoxelVolume whose document is missing or is not a voxel document is an error with the fix") {
    Project p;
    p.file("assets/v/tree.voxel.json", R"({"format":"factoria.voxel/1","size":[2,2,2]})");
    p.file("assets/v/other.json", "{}");
    p.file("scenes/vox.scene.json", R"({"format":"factoria.scene/1","entities":[
        {"id":"ok","components":{"VoxelVolume":{"document":"assets/v/tree.voxel.json"}}},
        {"id":"gone","components":{"VoxelVolume":{"document":"assets/v/tre.voxel.json"}}},
        {"id":"wrong","components":{"VoxelVolume":{"document":"assets/v/other.json"}}}]})");
    const ValidationReport r = validate_project(p.dir);
    const std::string base = "/entities/";
    CHECK_FALSE(find(r.errors, "scenes/vox.scene.json", base + "0/components/VoxelVolume/document"));
    const ValidationIssue* gone = find(r.errors, "scenes/vox.scene.json", base + "1/components/VoxelVolume/document");
    REQUIRE(gone);
    CHECK(gone->hint.find("assets/v/tree.voxel.json") != std::string::npos);
    const ValidationIssue* wrong = find(r.errors, "scenes/vox.scene.json", base + "2/components/VoxelVolume/document");
    REQUIRE(wrong);
    CHECK(wrong->message.find(".voxel.json") != std::string::npos);
}
