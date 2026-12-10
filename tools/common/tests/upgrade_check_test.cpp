// project.upgrade_check (fa/tooling/upgrade_check.h): the version compare and the first report (from, to, installed).
#include <doctest.h>

#include "fa/core/engine_version.h"
#include "fa/tooling/upgrade_check.h"
#include "test_helpers.h"

using namespace fa;

namespace {

std::string project_with_engine(const testing::TempDir& tmp, const std::string& engineLine) {
    const std::string dir = tmp.sub("game");
    testing::write_all(std::filesystem::path(dir) / "factoria.json",
                       "{\"format\":\"factoria.project/1\",\"name\":\"Up\"" + engineLine + "}");
    return dir;
}

}  // namespace

TEST_CASE("upgrade check: versions of one to three numbers compare by number, not by text") {
    std::array<int, 3> v{};
    CHECK(parse_engine_version("0.52", v));
    CHECK(v == std::array<int, 3>{0, 52, 0});
    CHECK(parse_engine_version("0.52.1", v));
    CHECK(v == std::array<int, 3>{0, 52, 1});
    for (const char* bad : {"", "unreleased", "0.5.x", "0..1", "0.1.2.3", ".5", "1.", "99999.0", "-1.0"})
        CHECK_MESSAGE(!parse_engine_version(bad, v), bad);
    CHECK(compare_engine_versions("0.52", "0.52.0") == 0);
    CHECK(compare_engine_versions("0.9", "0.10") < 0);
    CHECK(compare_engine_versions("0.52.1", "0.52") > 0);
    CHECK(compare_engine_versions("1.0", "0.99.9") > 0);
}

TEST_CASE("upgrade check: the report names from, to and installed, with empty sections for now") {
    testing::TempDir tmp;
    UpgradeCheckOptions o;
    o.projectDir = project_with_engine(tmp, ",\"engine\":\"0.52\"");
    auto r = upgrade_check(o);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    CHECK(r->value("from", "") == "0.52");
    CHECK(r->value("to", "") == FA_ENGINE_VERSION);
    CHECK(r->value("installed", "") == FA_ENGINE_VERSION);
    for (const char* key : {"breaking", "new", "deprecated", "kit"}) CHECK((*r)["summary"].value(key, -1) == 0);
    for (const char* key : {"components", "commands", "script", "edits", "nextSteps"}) {
        INFO(key);
        CHECK((*r)[key].is_array());
    }
    CHECK((*r)["menuKit"]["files"].is_array());

    o.to = "0.52.1";
    auto explicitTo = upgrade_check(o);
    REQUIRE(explicitTo.ok());
    CHECK(explicitTo->value("to", "") == "0.52.1");
}

TEST_CASE("upgrade check: a game from a newer engine, a bad version and a missing project are errors that teach") {
    testing::TempDir tmp;
    UpgradeCheckOptions o;
    o.projectDir = project_with_engine(tmp, ",\"engine\":\"99.0\"");
    auto newer = upgrade_check(o);
    REQUIRE_FALSE(newer.ok());
    CHECK(newer.error().message.find("#/engine 99.0 is newer") != std::string::npos);
    CHECK_FALSE(newer.error().hint.empty());

    o.projectDir = project_with_engine(tmp, ",\"engine\":\"soon\"");
    auto bad = upgrade_check(o);
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("#/engine") != std::string::npos);

    o.projectDir = project_with_engine(tmp, ",\"engine\":\"0.1\"");
    o.to = "99.0";
    auto future = upgrade_check(o);
    REQUIRE_FALSE(future.ok());
    CHECK(future.error().message.find("newer than this engine") != std::string::npos);
    o.to = "x";
    CHECK_FALSE(upgrade_check(o).ok());

    o.to.clear();
    o.projectDir = tmp.sub("nothing");
    auto missing = upgrade_check(o);
    REQUIRE_FALSE(missing.ok());
    CHECK(missing.error().message.find("factoria.json") != std::string::npos);

    // No "engine" key: checked from the first version, and the next steps say to set it.
    o.projectDir = project_with_engine(tmp, "");
    auto none = upgrade_check(o);
    REQUIRE(none.ok());
    CHECK(none->value("from", "") == "0.1");
    CHECK((*none)["nextSteps"].size() == 1);
}
