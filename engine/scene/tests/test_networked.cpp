#include <doctest.h>

#include <string>
#include <vector>

#include "fa/scene/components.h"
#include "fa/scene/networked.h"
#include "fa/scene/serialize.h"
#include "fa/scene/world.h"

using namespace fa;

namespace {

std::vector<std::string> keys(const std::vector<NetField>& fields) {
    std::vector<std::string> out;
    for (const NetField& f : fields) out.push_back(f.key());
    return out;
}

// The first problem at `pointer`, or null.
const NetProblem* at(const std::vector<NetProblem>& problems, const std::string& pointer) {
    for (const NetProblem& p : problems)
        if (p.pointer == pointer) return &p;
    return nullptr;
}

const LoadMessage* message_at(const LoadReport& report, const std::string& pointer) {
    for (const LoadMessage& m : report.messages)
        if (m.pointer == pointer) return &m;
    return nullptr;
}

}  // namespace

TEST_CASE("networked: the default fields are the Transform's position and rotation, quantized") {
    ensure_builtin_components();
    std::vector<NetProblem> problems;
    const auto fields = resolve_net_fields(Json::array(), Json::object(), &problems);
    CHECK(problems.empty());
    REQUIRE(keys(fields) == std::vector<std::string>{"Transform.position", "Transform.rotation"});
    CHECK(fields[0].step == doctest::Approx(1.0 / 512.0));
    CHECK(fields[1].step == doctest::Approx(360.0 / 65536.0));
}

TEST_CASE("networked: components, wildcards, script fields and precision") {
    ensure_builtin_components();
    std::vector<NetProblem> problems;
    const auto fields = resolve_net_fields(Json{"Transform.*", "Sprite.color", "Script.score", "Script.enabled"},
                                           Json{{"Transform.position", 0.25}, {"Transform.scale", 0}}, &problems);
    CHECK(problems.empty());
    REQUIRE(keys(fields) == std::vector<std::string>{"Transform.position", "Transform.rotation", "Transform.scale",
                                                     "Sprite.color", "Script.score", "Script.enabled"});
    CHECK(fields[0].step == 0.25f);
    CHECK(fields[2].step == 0.0f);
    CHECK(fields[3].step == doctest::Approx(1.0 / 255.0));
    CHECK(fields[4].script());
    CHECK_FALSE(fields[5].script());  // the component's own field
}

TEST_CASE("networked: unknown names are refused with a suggestion") {
    ensure_builtin_components();
    std::vector<NetProblem> problems;
    const auto fields =
        resolve_net_fields(Json{"Transfrom", "Transform.positon", "Networked.owner", "Script.two words", 7},
                           Json{{"Sprite.color", 1}}, &problems);
    CHECK(fields.empty());
    REQUIRE(at(problems, "/fields/0"));
    CHECK(at(problems, "/fields/0")->hint.find("Transform") != std::string::npos);
    REQUIRE(at(problems, "/fields/1"));
    CHECK(at(problems, "/fields/1")->hint.find("position") != std::string::npos);
    CHECK(at(problems, "/fields/2"));
    CHECK(at(problems, "/fields/3"));
    CHECK(at(problems, "/fields/4"));
    CHECK(at(problems, "/precision/Sprite.color"));
}

TEST_CASE("networked: a scene load reports the component's mistakes with their pointer") {
    ensure_builtin_components();
    World world;
    const LoadReport report = load_scene(world, parse_json_lenient(R"({"entities": [
        {"id": "b", "components": {"Networked": {"fields": ["Transform.positon"]}}},
        {"id": "a", "components": {"Networked": {"fields": ["Sprite.color"]}}},
        {"id": "c", "components": {}}
    ]})"),
                                         "<test>");
    const LoadMessage* wrong = message_at(report, "/entities/0/components/Networked/fields/0");
    REQUIRE(wrong);
    CHECK(wrong->severity == LoadMessage::Severity::Error);
    CHECK(wrong->hint.find("position") != std::string::npos);
    const LoadMessage* absent = message_at(report, "/entities/1/components/Networked/fields");
    REQUIRE(absent);
    CHECK(absent->severity == LoadMessage::Severity::Warning);
    // The roster is by stable id, whatever order the file has.
    const NetRoster roster = collect_net_roster(world);
    CHECK(roster.ids == std::vector<std::string>{"a", "b"});
    CHECK(roster.hash != 0);
    CHECK(roster.sceneEntities.size() >= roster.ids.size());
}
