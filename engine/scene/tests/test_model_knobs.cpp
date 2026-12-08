// Model documents: knobs (a `knobs` section, {"$knob": name} references, overrides). Reading, resolution, every error with its pointer,
// the schema and "a document with no knobs reads as before". The commands are tested in tools/common/tests/model_doc_test.cpp.
#include <doctest.h>

#include <algorithm>

#include "fa/core/json_schema.h"
#include "fa/scene/model_doc.h"

using namespace fa;

namespace {

Json J(const char* text) { return parse_json(text, "test").value(); }

const char* kHouse = R"({"format": "factoria.model/1",
  "knobs": {
    "width": {"default": 4, "min": 2, "max": 8, "step": 0.5, "doc": "House width in metres"},
    "wall": {"default": "stone", "choices": ["stone", "wood"], "doc": "Which material the walls use"},
    "tint": {"default": [0.8, 0.2, 0.1], "doc": "Roof colour"},
    "chimney": {"default": true, "doc": "Whether the house has a chimney"}
  },
  "materials": {"stone": {"color": [0.5, 0.5, 0.5, 1]}, "wood": {"color": [0.5, 0.3, 0.1, 1]}},
  "nodes": [
    {"op": "box", "id": "walls", "size": [{"$knob": "width"}, 2, 3], "material": {"$knob": "wall"}},
    {"op": "box", "id": "roof", "size": [{"$knob": "width", "scale": 1.25, "offset": 0.5}, 0.2, 3.5],
     "position": [0, 1.1, 0], "color": {"$knob": "tint"}},
    {"op": "cylinder", "id": "flue", "radius": 0.2, "height": 1, "position": [1, 2, 0], "enabled": {"$knob": "chimney"}}]})";

std::vector<ModelIssue> issues_of(const Json& json, const ModelKnobValues* knobs = nullptr) {
    std::vector<ModelIssue> issues;
    auto doc = parse_model_doc(json, "house.model.json", &issues, knobs);
    CHECK(doc.ok() == issues.empty());
    return issues;
}

bool has_issue(const std::vector<ModelIssue>& issues, const std::string& pointer, const std::string& messagePart = {},
               const std::string& hintPart = {}) {
    for (const ModelIssue& i : issues)
        if (i.pointer == pointer && i.message.find(messagePart) != std::string::npos &&
            i.hint.find(hintPart) != std::string::npos)
            return true;
    return false;
}

std::string dump(const std::vector<ModelIssue>& issues) {
    std::string out;
    for (const ModelIssue& i : issues) out += i.pointer + ": " + i.message + " | " + i.hint + "\n";
    return out;
}

// the document with `text` instead of the first occurrence of `from`
Json edited(const char* from, const char* to) {
    std::string text = kHouse;
    const std::size_t at = text.find(from);
    REQUIRE(at != std::string::npos);
    text.replace(at, std::string(from).size(), to);
    return J(text.c_str());
}

}  // namespace

TEST_CASE("model knobs: the section is read in declared order, the type comes from the default, references resolve") {
    std::vector<ModelIssue> issues;
    auto doc = parse_model_doc(J(kHouse), "house.model.json", &issues);
    REQUIRE_MESSAGE(doc.ok(), dump(issues));
    CHECK(issues.empty());
    CHECK(doc->warnings.empty());
    REQUIRE(doc->knobs.size() == 4);
    CHECK(doc->knobs[0].name == "width");
    CHECK(doc->knobs[0].type == "number");
    CHECK(*doc->knobs[0].min == 2);
    CHECK(*doc->knobs[0].max == 8);
    CHECK(*doc->knobs[0].step == 0.5);
    CHECK(doc->knobs[0].doc == "House width in metres");
    CHECK(doc->knobs[1].type == "string");
    CHECK(doc->knobs[1].choices.size() == 2);
    CHECK(doc->knobs[2].type == "color");
    CHECK(doc->knobs[3].type == "boolean");
    CHECK_FALSE(doc->knobs[0].overridden);
    CHECK(doc->knobs[0].value == doc->knobs[0].def);
    // where each is used, by the pointer of the reference
    CHECK(doc->knobs[0].uses == std::vector<std::string>{"/nodes/0/size/0", "/nodes/1/size/0"});
    CHECK(doc->knobs[1].uses == std::vector<std::string>{"/nodes/0/material"});
    CHECK(doc->knobs[2].uses == std::vector<std::string>{"/nodes/1/color"});
    CHECK(doc->knobs[3].uses == std::vector<std::string>{"/nodes/2/enabled"});
    // the nodes hold the resolved values, every existing default and check still applying to them
    REQUIRE(doc->nodes.size() == 3);
    CHECK(doc->nodes[0].params["size"][0].get<double>() == 4);
    CHECK(doc->nodes[0].material == "stone");
    CHECK(doc->nodes[1].params["size"][0].get<double>() == 5.5);  // 4 * 1.25 + 0.5
    REQUIRE(doc->nodes[1].color.has_value());
    CHECK(doc->nodes[1].color->x == doctest::Approx(0.8f));
    CHECK(doc->nodes[2].enabled);
    CHECK(doc->knob("width") == &doc->knobs[0]);
    CHECK(doc->knob("nope") == nullptr);
}

TEST_CASE("model knobs: overrides replace the defaults and the evaluation follows; the result is deterministic") {
    const Json json = J(kHouse);
    const ModelKnobValues wide = {{"width", 8}, {"wall", "wood"}, {"chimney", false}};
    std::vector<ModelIssue> issues;
    auto base = parse_model_doc(json, "house.model.json", &issues);
    auto big = parse_model_doc(json, "house.model.json", &issues, &wide);
    REQUIRE_MESSAGE(base.ok(), dump(issues));
    REQUIRE_MESSAGE(big.ok(), dump(issues));
    CHECK(big->knobs[0].overridden);
    CHECK(big->knobs[0].def == 4);  // the declared default stays visible
    CHECK(big->knobs[0].value == 8);
    CHECK(big->nodes[0].material == "wood");
    CHECK_FALSE(big->nodes[2].enabled);
    auto a = evaluate_model(*base);
    auto b = evaluate_model(*big);
    auto b2 = evaluate_model(*parse_model_doc(json, "house.model.json", nullptr, &wide));
    REQUIRE(a.ok());
    REQUIRE(b.ok());
    REQUIRE(b2.ok());
    CHECK(b->stats.bmax.x - b->stats.bmin.x > a->stats.bmax.x - a->stats.bmin.x);
    CHECK(b->data.positions == b2->data.positions);  // the same override gives the same mesh
    CHECK(b->stats.triangles < a->stats.triangles);  // the chimney is off
}

TEST_CASE("model knobs: a document with no knobs reads exactly as before") {
    const Json json = J(R"({"format": "factoria.model/1", "nodes": [{"op": "box", "size": [1, 2, 3]}]})");
    std::vector<ModelIssue> issues;
    auto doc = parse_model_doc(json, "t.model.json", &issues);
    REQUIRE(doc.ok());
    CHECK(doc->knobs.empty());
    CHECK(doc->warnings.empty());
    CHECK(doc->nodes[0].params["size"] == J("[1, 2, 3]"));
    // asking for an override of a knob the document does not have is an error that says so
    const ModelKnobValues give = {{"width", 3}};
    std::vector<ModelIssue> bad;
    CHECK_FALSE(parse_model_doc(json, "t.model.json", &bad, &give).ok());
    CHECK_MESSAGE(has_issue(bad, "/knobs/width", "does not declare", "declares no knobs"), dump(bad));
}

TEST_CASE("model knobs: every mistake of a reference has the pointer of the reference") {
    // unknown knob, with a suggestion
    auto issues = issues_of(edited(R"({"$knob": "width"}, 2, 3])", R"({"$knob": "widht"}, 2, 3])"));
    CHECK_MESSAGE(has_issue(issues, "/nodes/0/size/0", "unknown knob \"widht\"", "Did you mean 'width'"), dump(issues));
    CHECK(issues.size() == 1);  // the reference that failed does not also fail the size check

    // a document with references and no knobs says how to declare one
    issues = issues_of(J(R"({"format": "factoria.model/1", "nodes": [{"op": "box", "size": {"$knob": "w"}}]})"));
    CHECK_MESSAGE(has_issue(issues, "/nodes/0/size", "unknown knob \"w\"", "declares no knobs"), dump(issues));

    // the value is of the wrong type for the param: the problem names the knob it came from
    issues = issues_of(edited(R"("material": {"$knob": "wall"})", R"("material": {"$knob": "width"})"));
    CHECK_MESSAGE(has_issue(issues, "/nodes/0/material", "from knob \"width\"", "Change the knob"), dump(issues));

    // the value is outside the param's own range: the check of the param still applies
    issues = issues_of(edited(R"({"$knob": "width", "scale": 1.25, "offset": 0.5}, 0.2)",
                              R"({"$knob": "width", "scale": 1000, "offset": 0.5}, 0.2)"));
    CHECK_MESSAGE(has_issue(issues, "/nodes/1/size/0", "from knob \"width\""), dump(issues));

    // keys a reference does not have, scale on a knob that is not a number, a name that is not text
    issues = issues_of(edited(R"({"$knob": "width", "scale": 1.25)", R"({"$knob": "width", "scal": 1.25)"));
    CHECK_MESSAGE(has_issue(issues, "/nodes/1/size/0", "\"scal\" is not a field", "Did you mean 'scale'"),
                  dump(issues));
    issues = issues_of(edited(R"("material": {"$knob": "wall"})", R"("material": {"$knob": "wall", "scale": 2})"));
    CHECK_MESSAGE(has_issue(issues, "/nodes/0/material", "apply to number knobs"), dump(issues));
    issues = issues_of(edited(R"({"$knob": "width"}, 2, 3])", R"({"$knob": 3}, 2, 3])"));
    CHECK_MESSAGE(has_issue(issues, "/nodes/0/size/0", "must be the name of a knob"), dump(issues));
    issues = issues_of(edited(R"("scale": 1.25)", R"("scale": "big")"));
    CHECK_MESSAGE(has_issue(issues, "/nodes/1/size/0/scale", "scale must be a number"), dump(issues));
}

TEST_CASE("model knobs: the section is checked, each problem at its pointer") {
    auto issues = issues_of(J(R"({"format": "factoria.model/1", "knobs": {
        "1bad": {"default": 1, "doc": "x"},
        "noDoc": {"default": 1},
        "noDefault": {"doc": "x"},
        "badDefault": {"default": null, "doc": "x"},
        "range": {"default": 9, "min": 0, "max": 5, "doc": "x"},
        "inverted": {"default": 1, "min": 5, "max": 0, "doc": "x"},
        "step": {"default": 1, "step": 0, "doc": "x"},
        "textMin": {"default": "a", "min": 1, "doc": "x"},
        "pick": {"default": "c", "choices": ["a", "b"], "doc": "x"},
        "pickType": {"default": "a", "choices": ["a", 2], "doc": "x"},
        "flag": {"default": true, "choices": [true], "doc": "x"},
        "extra": {"default": 1, "doc": "x", "docs": "y"}},
      "nodes": [{"op": "box"}]})"));
    CHECK_MESSAGE(has_issue(issues, "/knobs/1bad", "a knob name is"), dump(issues));
    CHECK_MESSAGE(has_issue(issues, "/knobs/noDoc", "needs a \"doc\""), dump(issues));
    CHECK_MESSAGE(has_issue(issues, "/knobs/noDefault", "needs a \"default\""), dump(issues));
    CHECK_MESSAGE(has_issue(issues, "/knobs/badDefault/default", "default must be a number"), dump(issues));
    CHECK_MESSAGE(has_issue(issues, "/knobs/range/default", "default must be from 0 to 5, got 9"), dump(issues));
    CHECK_MESSAGE(has_issue(issues, "/knobs/inverted", "min 5 is above max 0"), dump(issues));
    CHECK_MESSAGE(has_issue(issues, "/knobs/step/step", "step must be above 0"), dump(issues));
    CHECK_MESSAGE(has_issue(issues, "/knobs/textMin/min", "min is for number knobs"), dump(issues));
    CHECK_MESSAGE(has_issue(issues, "/knobs/pick/default", "must be one of \"a\", \"b\", got \"c\""), dump(issues));
    CHECK_MESSAGE(has_issue(issues, "/knobs/pickType/choices/1", "choice must be text"), dump(issues));
    CHECK_MESSAGE(has_issue(issues, "/knobs/flag/choices", "no choices"), dump(issues));
    CHECK_MESSAGE(has_issue(issues, "/knobs/extra/docs", "not a field of a knob", "Did you mean 'doc'"), dump(issues));

    issues = issues_of(J(R"({"format": "factoria.model/1", "knobs": [], "nodes": [{"op": "box"}]})"));
    CHECK_MESSAGE(has_issue(issues, "/knobs", "knobs must be an object"), dump(issues));
}

TEST_CASE("model knobs: an override is checked like a default, at /knobs/<name>") {
    const Json json = J(kHouse);
    auto bad = [&](const ModelKnobValues& give) { return issues_of(json, &give); };
    auto issues = bad({{"widht", 3}});
    CHECK_MESSAGE(has_issue(issues, "/knobs/widht", "does not declare", "Did you mean 'width'"), dump(issues));
    issues = bad({{"width", 9}});
    CHECK_MESSAGE(has_issue(issues, "/knobs/width", "must be from 2 to 8, got 9", "House width in metres"),
                  dump(issues));
    issues = bad({{"width", "wide"}});
    CHECK_MESSAGE(has_issue(issues, "/knobs/width", "must be a number"), dump(issues));
    issues = bad({{"wall", "glass"}});
    CHECK_MESSAGE(has_issue(issues, "/knobs/wall", "must be one of \"stone\", \"wood\""), dump(issues));
    issues = bad({{"chimney", 1}});
    CHECK_MESSAGE(has_issue(issues, "/knobs/chimney", "must be true or false"), dump(issues));
    issues = bad({{"tint", "red"}});
    CHECK_MESSAGE(has_issue(issues, "/knobs/tint", "must be a colour"), dump(issues));
    // a colour as text is fine
    CHECK(bad({{"tint", "#336699"}}).empty());
    // a failed override leaves the default in place, and every bad one is listed
    issues = bad({{"width", 9}, {"wall", "glass"}});
    CHECK(issues.size() == 2);
}

TEST_CASE("model knobs: a knob nothing refers to is a warning, not an error") {
    std::vector<ModelIssue> issues;
    auto doc = parse_model_doc(
        J(R"({"format": "factoria.model/1", "knobs": {"spare": {"default": 1, "doc": "unused"}}, "nodes": [{"op": "box"}]})"),
        "t.model.json", &issues);
    REQUIRE(doc.ok());
    REQUIRE(doc->warnings.size() == 1);
    CHECK(doc->warnings[0].pointer == "/knobs/spare");
    CHECK(doc->warnings[0].message.find("not used") != std::string::npos);
    CHECK(doc->warnings[0].hint.find("{\"$knob\": \"spare\"}") != std::string::npos);
    CHECK(issues.empty());
}

TEST_CASE("model knobs: the schema accepts references and knob sections and rejects a malformed knob") {
    const Json schema = model_doc_schema();
    for (const SchemaError& e : validate_json(schema, J(kHouse))) FAIL_CHECK(e.to_string());
    CHECK_FALSE(validate_json(schema, edited(R"("doc": "House width in metres")", R"("docs": "House width in metres")"))
                    .empty());
    CHECK_FALSE(validate_json(schema, edited(R"("min": 2)", R"("min": "low")")).empty());
    CHECK_FALSE(validate_json(schema, edited(R"({"$knob": "width"}, 2, 3])", R"({"$knob": "width", "oops": 1}, 2, 3])"))
                    .empty());
    CHECK(schema["$defs"].contains("knob_ref"));
    CHECK(schema["properties"].contains("knobs"));
}
