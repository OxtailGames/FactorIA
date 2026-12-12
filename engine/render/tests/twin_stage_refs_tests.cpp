// "vsFrom" / "fsFrom" in a shader twin (M108.1): the tooling writes the name of a program instead of a stage that is byte-identical to that
// program's, the renderer puts the text back. No graphics device needed.
#include <doctest.h>

#include <string>

#include "fa/core/json.h"
#include "render_internal.h"

using namespace fa;
using namespace fa::render;

TEST_CASE("twin stage refs: fsFrom and vsFrom are replaced by the text of the program they name") {
    Json programs = Json::parse(R"({
        "mesh": {"vs": "VS-A", "fs": "FS-A", "reflection": {}},
        "mesh_skin": {"vs": "VS-B", "fsFrom": "mesh", "reflection": {}},
        "mesh_morph": {"vsFrom": "mesh_skin", "fsFrom": "mesh", "reflection": {}}
    })");
    REQUIRE(expand_twin_stage_refs(programs, "materials/x.material.json").ok());
    CHECK(programs["mesh_skin"]["fs"] == "FS-A");
    CHECK(programs["mesh_morph"]["fs"] == "FS-A");
    CHECK(programs["mesh_morph"]["vs"] == "VS-B");
    CHECK_FALSE(programs["mesh_skin"].contains("fsFrom"));
    CHECK_FALSE(programs["mesh_morph"].contains("vsFrom"));
    CHECK(programs["mesh"]["fs"] == "FS-A");
}

TEST_CASE("twin stage refs: a twin without refs is left as it is, and `only` expands one program") {
    Json plain = Json::parse(R"({"mesh": {"vs": "V", "fs": "F"}})");
    const Json before = plain;
    REQUIRE(expand_twin_stage_refs(plain, "m").ok());
    CHECK(plain == before);

    Json two = Json::parse(
        R"({"a": {"vs": "V", "fs": "F"}, "b": {"vs": "V2", "fsFrom": "a"}, "c": {"vs": "V3", "fsFrom": "a"}})");
    const std::string only = "c";
    REQUIRE(expand_twin_stage_refs(two, "m", &only).ok());
    CHECK(two["c"]["fs"] == "F");
    CHECK(two["b"].contains("fsFrom"));
    CHECK_FALSE(two["b"].contains("fs"));
}

TEST_CASE(
    "twin stage refs: a reference that does not resolve is an error that names the program, the key and the material") {
    // a program that is not there
    {
        Json programs = Json::parse(R"({"mesh": {"vs": "V", "fsFrom": "nope"}})");
        auto r = expand_twin_stage_refs(programs, "materials/x.material.json");
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find("'mesh'") != std::string::npos);
        CHECK(r.error().message.find("fsFrom") != std::string::npos);
        CHECK(r.error().message.find("nope") != std::string::npos);
        CHECK(r.error().message.find("materials/x.material.json") != std::string::npos);
        CHECK_FALSE(r.error().hint.empty());
    }
    // a reference to a reference (the target has no text of its own)
    {
        Json programs = Json::parse(
            R"({"a": {"vs": "V", "fs": "F"}, "b": {"vs": "V", "fsFrom": "a"}, "c": {"vs": "V", "fsFrom": "b"}})");
        CHECK_FALSE(expand_twin_stage_refs(programs, "m").ok());
    }
    // both the text and a reference; a reference that is not a name
    {
        Json both = Json::parse(R"({"a": {"vs": "V", "fs": "F"}, "b": {"vs": "V", "fs": "F", "fsFrom": "a"}})");
        CHECK_FALSE(expand_twin_stage_refs(both, "m").ok());
        Json number = Json::parse(R"({"a": {"vs": "V", "fs": "F"}, "b": {"vs": "V", "fsFrom": 3}})");
        CHECK_FALSE(expand_twin_stage_refs(number, "m").ok());
    }
}
