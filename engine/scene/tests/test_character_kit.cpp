// Character kits (*.kit.json): the parser of both modes, each error with its JSON pointer and its suggestion, kit_resolve (hides,
// defaults) and kit_random (deterministic, required slots, never an item in a hidden slot).
#include <doctest.h>

#include <set>
#include <string>

#include "fa/scene/character_kit.h"

using namespace fa;

namespace {

Json frames_kit() {
    return Json::parse(R"({
      "format": "factoria.kit/1", "mode": "frames", "sheet": "assets/body.png",
      "slots": [
        {"id": "body", "order": 0, "required": true},
        {"id": "hair", "order": 3},
        {"id": "hat", "order": 4}
      ],
      "items": [
        {"id": "body_a", "slot": "body", "sheet": "assets/body_a.png"},
        {"id": "body_b", "slot": "body", "sheet": "assets/body_b.png"},
        {"id": "hair_short", "slot": "hair", "sheet": "assets/h1.png",
         "ramps": {"brown": ["#2b1a10", "#6b4423", "#A8743A"], "black": ["#000", "#333"]}},
        {"id": "hair_long", "slot": "hair", "sheet": "assets/h2.png"},
        {"id": "helmet", "slot": "hat", "sheet": "assets/helmet.png", "hides": ["hair"]}
      ]})");
}

Json rig_kit() {
    return Json::parse(R"({
      "format": "factoria.kit/1", "mode": "rig", "rig": "prefabs/hero.prefab.json",
      "slots": [{"id": "body", "required": true}, {"id": "hat", "order": 4}],
      "items": [
        {"id": "base", "slot": "body", "parts": {"head": "a.png", "torso": "b.png"}},
        {"id": "cap", "slot": "hat", "parts": {"head": "cap.png"}}
      ]})");
}

std::shared_ptr<const KitDoc> parse_ok(const Json& j) {
    auto r = parse_kit(j, "t.kit.json");
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().message));
    return *r;
}

// Parses (it must fail) and returns every issue.
std::vector<KitIssue> issues_of(const Json& j) {
    std::vector<KitIssue> issues;
    auto r = parse_kit(j, "t.kit.json", &issues);
    CHECK_FALSE(r.ok());
    return issues;
}

bool has_issue(const std::vector<KitIssue>& v, const std::string& pointer, const std::string& text) {
    for (const KitIssue& i : v)
        if (i.pointer == pointer && (i.message.find(text) != std::string::npos || i.hint.find(text) != std::string::npos))
            return true;
    return false;
}

}  // namespace

TEST_CASE("kit: a frames kit parses with slots, items, ramps and hides") {
    auto kit = parse_ok(frames_kit());
    CHECK(kit->mode == KitMode::Frames);
    CHECK(kit->sheet == "assets/body.png");
    REQUIRE(kit->slots.size() == 3);
    CHECK(kit->slots[0].required);
    CHECK(kit->slots[2].order == 4);
    REQUIRE(kit->items.size() == 5);
    const KitItem* hair = kit->find_item("hair_short");
    REQUIRE(hair);
    REQUIRE(hair->ramps.size() == 2);
    CHECK(hair->ramps[0].hex[2] == "#a8743a");
    CHECK(hair->ramps[1].colors[0] == std::array<std::uint8_t, 3>{0, 0, 0});
    CHECK(hair->ramps[1].hex[1] == "#333333");
    CHECK(kit->find_item("helmet")->hides == std::vector<std::string>{"hair"});
    CHECK(kit->items_of("body").size() == 2);
}

TEST_CASE("kit: a rig kit parses with parts per bone, and slot order defaults to the position") {
    auto kit = parse_ok(rig_kit());
    CHECK(kit->mode == KitMode::Rig);
    CHECK(kit->rig == "prefabs/hero.prefab.json");
    CHECK(kit->slots[0].order == 0);
    CHECK(kit->find_item("base")->parts.at("torso") == "b.png");
    CHECK(std::string(kit_mode_name(kit->mode)) == "rig");
}

TEST_CASE("kit: errors name the pointer, what is wrong and the fix") {
    {  // unknown mode
        Json j = frames_kit();
        j["mode"] = "frame";
        auto v = issues_of(j);
        CHECK(has_issue(v, "/mode", "unknown mode"));
        CHECK(has_issue(v, "/mode", "frames"));  // did you mean
    }
    {  // duplicate slot
        Json j = frames_kit();
        j["slots"][2]["id"] = "hair";
        CHECK(has_issue(issues_of(j), "/slots/2/id", "already used by /slots/1"));
    }
    {  // duplicate item
        Json j = frames_kit();
        j["items"][1]["id"] = "body_a";
        CHECK(has_issue(issues_of(j), "/items/1/id", "already used by /items/0"));
    }
    {  // item in a slot that does not exist
        Json j = frames_kit();
        j["items"][2]["slot"] = "hairs";
        auto v = issues_of(j);
        CHECK(has_issue(v, "/items/2/slot", "does not declare"));
        CHECK(has_issue(v, "/items/2/slot", "hair"));
    }
    {  // hides toward an unknown slot, toward its own slot, listed twice
        Json j = frames_kit();
        j["items"][4]["hides"] = Json::array({"hiar", "hat", "hair", "hair"});
        auto v = issues_of(j);
        CHECK(has_issue(v, "/items/4/hides/0", "does not declare"));
        CHECK(has_issue(v, "/items/4/hides/0", "hair"));
        CHECK(has_issue(v, "/items/4/hides/1", "its own slot"));
        CHECK(has_issue(v, "/items/4/hides/3", "listed twice"));
    }
    {  // a required slot without items
        Json j = frames_kit();
        j["slots"].push_back({{"id", "legs"}, {"required", true}});
        CHECK(has_issue(issues_of(j), "/slots/3", "required but no item"));
    }
    {  // default must be an item of the slot
        Json j = frames_kit();
        j["slots"][0]["default"] = "body_c";
        auto v = issues_of(j);
        CHECK(has_issue(v, "/slots/0/default", "not an item of slot"));
        CHECK(has_issue(v, "/slots/0/default", "body_a"));
    }
    {  // mode-specific fields
        Json j = frames_kit();
        j.erase("sheet");
        j["items"][0].erase("sheet");
        j["items"][1]["parts"] = Json::object({{"head", "x.png"}});
        auto v = issues_of(j);
        CHECK(has_issue(v, "/sheet", "missing"));
        CHECK(has_issue(v, "/items/0/sheet", "missing"));
        CHECK(has_issue(v, "/items/1/parts", "mode \"rig\""));
        Json r = rig_kit();
        r["sheet"] = "a.png";
        r["items"][0].erase("parts");
        auto w = issues_of(r);
        CHECK(has_issue(w, "/sheet", "mode \"frames\""));
        CHECK(has_issue(w, "/items/0/parts", "missing"));
    }
    {  // colour, unknown key, format
        Json j = frames_kit();
        j["items"][2]["ramps"]["brown"][1] = "brown";
        j["items"][2]["colour"] = 1;
        j["format"] = "factoria.kit/2";
        auto v = issues_of(j);
        CHECK(has_issue(v, "/items/2/ramps/brown/1", "#rrggbb"));
        CHECK(has_issue(v, "/items/2/colour", "unknown key"));
        CHECK(has_issue(v, "/format", "factoria.kit/1"));
    }
    {  // the first problem is in the Error, with the count of the others
        Json j = frames_kit();
        j["mode"] = "x";
        j["slots"][2]["id"] = "hair";
        auto r = parse_kit(j, "k.kit.json");
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find("k.kit.json /mode") != std::string::npos);
        CHECK(r.error().message.find("more problem") != std::string::npos);
        CHECK_FALSE(r.error().hint.empty());
    }
    {  // not an object
        auto r = parse_kit(Json::array(), "k.kit.json");
        CHECK_FALSE(r.ok());
    }
}

TEST_CASE("kit_resolve: required slots take their defaults and the layers come back to front") {
    auto kit = parse_ok(frames_kit());
    KitAppearance a;
    a.items["hair"] = "hair_long";
    KitResolved r = kit_resolve(*kit, a);
    REQUIRE(r.layers.size() == 2);
    CHECK(r.layers[0].slot == "body");
    CHECK(r.layers[0].item == "body_a");  // the first item of the required slot
    CHECK(r.layers[1].item == "hair_long");
    CHECK(r.problems.empty());

    Json j = frames_kit();
    j["slots"][0]["default"] = "body_b";
    auto kit2 = parse_ok(j);
    CHECK(kit_resolve(*kit2, KitAppearance{}).layers[0].item == "body_b");
}

TEST_CASE("kit_resolve: a visible helmet hides the hair; the front item wins when two hide each other") {
    auto kit = parse_ok(frames_kit());
    KitAppearance a;
    a.items = {{"hair", "hair_short"}, {"hat", "helmet"}};
    a.ramps["hair"] = "brown";
    KitResolved r = kit_resolve(*kit, a);
    REQUIRE(r.layers.size() == 2);
    CHECK(r.layers[1].slot == "hat");
    CHECK(r.hidden == std::vector<std::string>{"hair"});

    Json j = frames_kit();
    j["items"][2]["hides"] = Json::array({"hat"});  // the hair hides the hat, the helmet hides the hair
    auto kit2 = parse_ok(j);
    KitResolved r2 = kit_resolve(*kit2, a);
    REQUIRE(r2.layers.size() == 2);
    CHECK(r2.layers[1].slot == "hat");  // the hat is in front: it hides the hair, the hair then hides nothing
}

TEST_CASE("kit_resolve: a wrong entry is dropped and explained, a ramp is kept only when the item has it") {
    auto kit = parse_ok(frames_kit());
    KitAppearance a;
    a.items = {{"hiar", "hair_long"}, {"hair", "hair_longg"}, {"hat", "hair_short"}, {"body", "body_b"}};
    a.ramps = {{"body", "gold"}};
    KitResolved r = kit_resolve(*kit, a);
    REQUIRE(r.layers.size() == 1);
    CHECK(r.layers[0].item == "body_b");
    CHECK(r.layers[0].ramp.empty());
    REQUIRE(r.problems.size() == 4);
    a.items = {{"hair", "hair_short"}};
    a.ramps = {{"hair", "black"}};
    KitResolved ok = kit_resolve(*kit, a);
    CHECK(ok.layers.back().ramp == "black");
}

TEST_CASE("kit_random: the same seed gives the same character, required slots are filled, hidden slots stay empty") {
    auto kit = parse_ok(frames_kit());
    std::set<std::string> bodies;
    bool sawHelmet = false, sawHairOutsideHelmet = false;
    for (std::uint64_t seed = 0; seed < 200; ++seed) {
        KitAppearance a = kit_random(*kit, seed);
        KitAppearance b = kit_random(*kit, seed);
        CHECK(a.items == b.items);
        CHECK(a.ramps == b.ramps);
        CHECK(a.seed == seed);
        REQUIRE(a.items.count("body"));
        bodies.insert(a.items["body"]);
        if (a.items.count("hat") && a.items["hat"] == "helmet") {
            sawHelmet = true;
            CHECK_FALSE(a.items.count("hair"));  // never an item in a hidden slot
        } else if (a.items.count("hair")) {
            sawHairOutsideHelmet = true;
        }
        for (const auto& [slot, ramp] : a.ramps) {
            const KitItem* it = kit->find_item(a.items[slot]);
            REQUIRE(it);
            bool found = false;
            for (const KitRamp& r : it->ramps) found = found || r.name == ramp;
            CHECK(found);
        }
        CHECK(kit_resolve(*kit, a).problems.empty());
    }
    CHECK(bodies.size() == 2);
    CHECK(sawHelmet);
    CHECK(sawHairOutsideHelmet);
    // Different seeds do not all give one character.
    std::set<std::string> seen;
    for (std::uint64_t seed = 0; seed < 20; ++seed) {
        KitAppearance a = kit_random(*kit, seed);
        std::string key;
        for (const auto& [s, i] : a.items) key += s + "=" + i + ";";
        seen.insert(key);
    }
    CHECK(seen.size() > 3);
}
