// project.validate and the palette field of PostProcess: a built-in name is accepted, a misspelt one gets "did you mean" over the
// built-in names, a missing file keeps the plain "create the file" hint.
#include <doctest.h>

#include <filesystem>

#include "fa/scene/serialize.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/validate.h"
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

ValidationReport validate_with_palette(const char* palette) {
    testing::TempDir tmp;
    REQUIRE(create_project(tmp.sub("game"), "2d-empty").ok());
    const std::string dir = tmp.sub("game");
    stdfs::create_directories(stdfs::path(dir) / "scenes");
    const Json scene = Json::parse(std::string(R"({"format": "factoria.scene/1", "entities": [
        {"id": "camera", "components": {"Camera": {}, "PostProcess": {"paletteEnabled": true, "palette": ")") +
                                   palette + R"("}}}]})");
    REQUIRE(save_scene_json_file(dir + "/scenes/main.scene.json", scene).ok());
    return validate_project(dir);
}

std::string palette_problems(const ValidationReport& r) {
    std::string out;
    for (const auto& e : r.errors)
        if (e.message.find("(palette)") != std::string::npos) out += e.message + " | " + e.hint + "\n";
    return out;
}

}  // namespace

TEST_CASE("validate: a built-in palette name is not a missing file") {
    CHECK(palette_problems(validate_with_palette("handheld4")).empty());
}

TEST_CASE("validate: a misspelt built-in palette name suggests the built-in names") {
    const std::string problems = palette_problems(validate_with_palette("handheld5"));
    CHECK(problems.find("does not exist") != std::string::npos);
    CHECK(problems.find("Did you mean 'handheld4'?") != std::string::npos);
    CHECK(problems.find("pc16") != std::string::npos);  // the list of valid names
}

TEST_CASE("validate: a palette file that is missing keeps the plain hint") {
    const std::string problems = palette_problems(validate_with_palette("assets/palettes/none.hex"));
    CHECK(problems.find("does not exist") != std::string::npos);
    CHECK(problems.find("Did you mean 'handheld4'") == std::string::npos);
}
