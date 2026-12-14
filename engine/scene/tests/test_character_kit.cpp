// Character kits (*.kit.json): the parser of both modes, each error with its JSON pointer and its suggestion, kit_resolve (hides,
// defaults) and kit_random (deterministic, required slots, never an item in a hidden slot).
#include <doctest.h>

#include <chrono>
#include <filesystem>
#include <fstream>
#include <set>
#include <sstream>
#include <string>

#include "fa/core/fs.h"
#include "fa_test_paths.h"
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
        if (i.pointer == pointer &&
            (i.message.find(text) != std::string::npos || i.hint.find(text) != std::string::npos))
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

TEST_CASE("kit_ramp_color: lightness picks the ramp colour, alpha is kept, alpha 0 is left alone") {
    auto kit = parse_ok(Json::parse(R"({
      "format": "factoria.kit/1", "mode": "frames", "sheet": "a.png",
      "slots": [{"id": "hair"}],
      "items": [{"id": "h", "slot": "hair", "sheet": "h.png", "ramps": {
        "three": ["#102030", "#405060", "#a0b0c0"], "one": ["#ff0000"]}}]})"));
    const KitRamp& three = kit->items[0].ramps[0];
    const KitRamp& one = kit->items[0].ramps[1];
    using Px = std::array<std::uint8_t, 4>;
    CHECK(kit_ramp_color(three, Px{0, 0, 0, 255}) == Px{0x10, 0x20, 0x30, 255});        // black: the first colour
    CHECK(kit_ramp_color(three, Px{255, 255, 255, 255}) == Px{0xa0, 0xb0, 0xc0, 255});  // white: the last
    CHECK(kit_ramp_color(three, Px{128, 128, 128, 90}) ==
          Px{0x40, 0x50, 0x60, 90});                                         // mid grey: the middle, alpha kept
    CHECK(kit_ramp_color(three, Px{10, 200, 30, 0}) == Px{10, 200, 30, 0});  // transparent: untouched
    CHECK(kit_ramp_color(one, Px{0, 0, 0, 255}) == Px{255, 0, 0, 255});
    CHECK(kit_ramp_color(one, Px{255, 255, 255, 1}) == Px{255, 0, 0, 1});
    CHECK(kit_ramp_color(KitRamp{}, Px{1, 2, 3, 4}) == Px{1, 2, 3, 4});
}

TEST_CASE("kit_resolve: a rig kit lists the pictures of each bone in drawing order") {
    Json j = rig_kit();
    j["slots"].push_back({{"id", "hair"}, {"order", 3}});
    j["items"].push_back(Json::parse(R"({"id": "wig", "slot": "hair", "parts": {"head": "wig.png"}})"));
    auto kit = parse_ok(j);
    KitAppearance a;
    a.items = {{"hat", "cap"}, {"hair", "wig"}};
    KitResolved r = kit_resolve(*kit, a);
    REQUIRE(r.bones.count("head"));
    const auto& head = r.bones["head"];
    REQUIRE(head.size() == 3);
    CHECK(head[0].slot == "body");
    CHECK(head[0].image == "a.png");
    CHECK(head[1].slot == "hair");
    CHECK(head[1].image == "wig.png");
    CHECK(head[2].slot == "hat");
    CHECK(head[2].item == "cap");
    REQUIRE(r.bones["torso"].size() == 1);
    CHECK(r.bones.count("arm") == 0);
    // A hidden layer gives nothing to its bone.
    j["items"][1]["hides"] = Json::array({"hair"});
    auto kit2 = parse_ok(j);
    CHECK(kit_resolve(*kit2, a).bones["head"].size() == 2);
    // A frames kit has no bones.
    CHECK(kit_resolve(*parse_ok(frames_kit()), KitAppearance{}).bones.empty());
}

TEST_CASE("kit_resolve: a hidden item hides nothing, behind or in front; a cycle is won by the higher order") {
    Json j = Json::parse(R"({
      "format": "factoria.kit/1", "mode": "frames", "sheet": "a.png",
      "slots": [{"id": "cloak", "order": 1}, {"id": "hair", "order": 3}, {"id": "hat", "order": 4}],
      "items": [
        {"id": "cloak1", "slot": "cloak", "sheet": "c.png", "hides": ["hat"]},
        {"id": "hair1", "slot": "hair", "sheet": "h.png"},
        {"id": "hat1", "slot": "hat", "sheet": "t.png", "hides": ["hair"]}]})");
    auto kit = parse_ok(j);
    KitAppearance a;
    a.items = {{"cloak", "cloak1"}, {"hair", "hair1"}, {"hat", "hat1"}};
    KitResolved r = kit_resolve(*kit, a);
    // The cloak (behind) hides the hat, so the hat no longer hides the hair.
    REQUIRE(r.layers.size() == 2);
    CHECK(r.layers[0].slot == "cloak");
    CHECK(r.layers[1].slot == "hair");
    CHECK(r.hidden == std::vector<std::string>{"hat"});
    // A cycle: hair hides hat and hat hides hair; the hat has the higher order.
    j["items"][0]["hides"] = Json::array();
    j["items"][1]["hides"] = Json::array({"hat"});
    auto cyc = parse_ok(j);
    KitResolved c = kit_resolve(*cyc, a);
    REQUIRE(c.layers.size() == 2);
    CHECK(c.layers[1].slot == "hat");
    CHECK(c.hidden == std::vector<std::string>{"hair"});
    // Equal order: the slot first in `slots` wins.
    j["slots"][1]["order"] = 4;
    auto tie = parse_ok(j);
    CHECK(kit_resolve(*tie, a).hidden == std::vector<std::string>{"hat"});
    // kit_random follows the same rule: never an item in a slot the rule hides.
    for (std::uint64_t seed = 0; seed < 50; ++seed) {
        KitAppearance ra = kit_random(*cyc, seed);
        CHECK_FALSE((ra.items.count("hair") && ra.items.count("hat")));
        CHECK(kit_resolve(*cyc, ra).hidden.empty());
    }
}

TEST_CASE("kit_resolve: a cycle is settled by `order`, then by file order, never by slot names, and only a cycle's own "
          "slots win") {
    // Slots a and b hide each other. The winner is the higher `order`; with the same `order` the one first in `slots`, whatever the names
    // (alphabetically "alpha" < "zed", the files below put them both ways).
    auto kit_of = [](const char* first, const char* second, int orderFirst, int orderSecond) {
        Json j = Json::parse(R"({"format": "factoria.kit/1", "mode": "frames", "sheet": "a.png",
          "slots": [], "items": []})");
        const std::pair<const char*, int> parts[] = {{first, orderFirst}, {second, orderSecond}};
        for (const auto& [id, order] : parts) {
            j["slots"].push_back(Json::object({{"id", id}, {"order", order}}));
            j["items"].push_back(Json::object({{"id", std::string(id) + "_1"},
                                               {"slot", id},
                                               {"sheet", "s.png"},
                                               {"hides", Json::array({std::string(id) == first ? second : first})}}));
        }
        return parse_ok(j);
    };
    KitAppearance both;
    both.items = {{"alpha", "alpha_1"}, {"zed", "zed_1"}};
    CHECK(kit_resolve(*kit_of("alpha", "zed", 1, 1), both).hidden == std::vector<std::string>{"zed"});
    CHECK(kit_resolve(*kit_of("zed", "alpha", 1, 1), both).hidden == std::vector<std::string>{"alpha"});
    CHECK(kit_resolve(*kit_of("alpha", "zed", 1, 2), both).hidden ==
          std::vector<std::string>{"alpha"});  // the higher order wins
    CHECK(kit_resolve(*kit_of("zed", "alpha", 2, 1), both).hidden == std::vector<std::string>{"alpha"});
    // A slot with the highest order that only the cycle covers does not win: a and b hide each other, b hides c, c has the top order.
    // The winner is b (the higher of the cycle's), so c is hidden by it; before, c was made visible first and b still hid it.
    Json j = Json::parse(R"({
      "format": "factoria.kit/1", "mode": "frames", "sheet": "a.png",
      "slots": [{"id": "a", "order": 1}, {"id": "b", "order": 2}, {"id": "c", "order": 9}],
      "items": [
        {"id": "a1", "slot": "a", "sheet": "a.png", "hides": ["b"]},
        {"id": "b1", "slot": "b", "sheet": "b.png", "hides": ["a", "c"]},
        {"id": "c1", "slot": "c", "sheet": "c.png"}]})");
    auto kit = parse_ok(j);
    KitAppearance all;
    all.items = {{"a", "a1"}, {"b", "b1"}, {"c", "c1"}};
    const KitResolved r = kit_resolve(*kit, all);
    CHECK(r.hidden == std::vector<std::string>{"a", "c"});
    REQUIRE(r.layers.size() == 1);
    CHECK(r.layers[0].slot == "b");
    // A three slot cycle (a hides b, b hides c, c hides a): the highest order stays visible, deterministically.
    j = Json::parse(R"({
      "format": "factoria.kit/1", "mode": "frames", "sheet": "a.png",
      "slots": [{"id": "a", "order": 1}, {"id": "b", "order": 5}, {"id": "c", "order": 3}],
      "items": [
        {"id": "a1", "slot": "a", "sheet": "a.png", "hides": ["b"]},
        {"id": "b1", "slot": "b", "sheet": "b.png", "hides": ["c"]},
        {"id": "c1", "slot": "c", "sheet": "c.png", "hides": ["a"]}]})");
    auto ring = parse_ok(j);
    const KitResolved rr = kit_resolve(*ring, all);
    for (int i = 0; i < 3; ++i) CHECK(kit_resolve(*ring, all).hidden == rr.hidden);
    CHECK(rr.hidden == std::vector<std::string>{"c"});  // b wins, hides c; a (covered by c, which is hidden) shows
}

TEST_CASE("kit_resolve: a ramp of an unknown, empty or hidden slot is a problem") {
    auto kit = parse_ok(frames_kit());
    KitAppearance a;
    a.items = {{"hair", "hair_short"}, {"hat", "helmet"}};
    a.ramps = {{"hiar", "brown"}, {"hair", "brown"}, {"hat", "red"}};
    KitResolved r = kit_resolve(*kit, a);
    REQUIRE(r.problems.size() == 3);
    // In slot-name order: hair (hidden by the helmet), hat (the helmet has no ramps), hiar (not a slot).
    CHECK(r.problems[0].find("hidden") != std::string::npos);
    CHECK(r.problems[1].find("no ramps") != std::string::npos);
    CHECK(r.problems[2].find("does not have") != std::string::npos);
    CHECK(r.problems[2].find("hair") != std::string::npos);  // did you mean
    a.items = {{"hair", "hair_short"}};
    a.ramps = {{"hat", "red"}};
    CHECK(kit_resolve(*kit, a).problems[0].find("no item") != std::string::npos);
    a.ramps = {{"hair", "brwon"}};
    CHECK(kit_resolve(*kit, a).problems[0].find("brown") != std::string::npos);
}

TEST_CASE("kit: a default on an optional slot, a bad id, and a bad order are errors that teach") {
    Json j = frames_kit();
    j["slots"][1]["default"] = "hair_long";
    CHECK(has_issue(issues_of(j), "/slots/1/default", "required"));
    j = frames_kit();
    j["items"][3]["id"] = "h\u00e9";
    auto v = issues_of(j);
    CHECK(has_issue(v, "/items/3/id", "letters, digits"));
    j = frames_kit();
    j["items"][3]["id"] = "bad id";
    j["items"][3]["slot"] = "nope";
    CHECK(has_issue(issues_of(j), "/items/3/slot", "the item at /items/3"));
    j = frames_kit();
    j["slots"][1]["order"] = 1.5;
    CHECK(has_issue(issues_of(j), "/slots/1/order", "integer"));
    j = frames_kit();
    j["slots"][1]["order"] = -2;  // negative is allowed: drawn behind the body
    CHECK(parse_kit(j, "k.kit.json").ok());
}

namespace {
struct TempKitProject {
    std::filesystem::path dir, oldRoot;
    TempKitProject() {
        oldRoot = fs::project_root();
        dir = std::filesystem::temp_directory_path() /
              ("fa_test_kit_" + std::to_string(std::chrono::steady_clock::now().time_since_epoch().count()));
        std::filesystem::create_directories(dir);
        fs::set_project_root(dir);
        clear_kit_cache();
    }
    ~TempKitProject() {
        fs::set_project_root(oldRoot);
        clear_kit_cache();
        std::error_code ec;
        std::filesystem::remove_all(dir, ec);
    }
    void write(const std::string& path, const std::string& text) { REQUIRE(fs::write_text(path, text).ok()); }
};
}  // namespace

TEST_CASE(
    "load_kit: reads the file, shares the cached kit, reads again when the size changes, and says what is wrong") {
    clear_kit_cache();  // no kit that an earlier case cached can answer for these paths
    TempKitProject p;
    const std::string text = frames_kit().dump();
    p.write("a.kit.json", text);
    auto a = load_kit("a.kit.json");
    REQUIRE_MESSAGE(a.ok(), (a.ok() ? std::string() : a.error().message));
    auto b = load_kit("a.kit.json");
    REQUIRE(b.ok());
    CHECK(a->get() == b->get());  // one shared KitDoc
    CHECK((*a)->path == "a.kit.json");
    // Changed size (the modification time may be the same on a slow file system): read again.
    Json j = frames_kit();
    j["doc"] = "now with a longer description of the kit";
    p.write("a.kit.json", j.dump());
    auto c = load_kit("a.kit.json");
    REQUIRE(c.ok());
    CHECK((*c)->doc == "now with a longer description of the kit");
    CHECK(c->get() != a->get());
    // CRLF and a byte order mark.
    std::string crlf;
    for (char ch : frames_kit().dump(2)) {
        if (ch == '\n') crlf += '\r';
        crlf += ch;
    }
    p.write("crlf.kit.json", crlf);
    CHECK(load_kit("crlf.kit.json").ok());
    p.write("bom.kit.json", std::string("\xEF\xBB\xBF") + frames_kit().dump());
    CHECK(load_kit("bom.kit.json").ok());
    // Broken JSON, a file that does not exist, and a kit with a problem.
    p.write("broken.kit.json", "{\"format\": ");
    auto broken = load_kit("broken.kit.json");
    REQUIRE_FALSE(broken.ok());
    CHECK(broken.error().message.find("broken.kit.json") != std::string::npos);
    auto missing = load_kit("nope.kit.json");
    REQUIRE_FALSE(missing.ok());
    CHECK(missing.error().message.find("nope.kit.json: cannot read the kit") != std::string::npos);
    CHECK_FALSE(missing.error().hint.empty());
    Json bad = frames_kit();
    bad["mode"] = "frame";
    p.write("bad.kit.json", bad.dump());
    std::vector<KitIssue> issues;
    auto badKit = load_kit("bad.kit.json", &issues);
    REQUIRE_FALSE(badKit.ok());
    CHECK(badKit.error().message.find("bad.kit.json /mode") != std::string::npos);
    CHECK(has_issue(issues, "/mode", "frames"));
}

TEST_CASE("kit docs: the two examples of docs/animation/ANIMATION_KITS.md pass the parser") {
    std::ifstream f(std::string(FA_REPO_ROOT) + "/docs/animation/ANIMATION_KITS.md", std::ios::binary);
    REQUIRE(f.good());
    std::stringstream ss;
    ss << f.rdbuf();
    const std::string text = ss.str();
    int found = 0;
    std::set<std::string> modes;
    for (std::size_t at = text.find("```json"); at != std::string::npos; at = text.find("```json", at + 7)) {
        const std::size_t begin = text.find('\n', at) + 1;
        const std::size_t end = text.find("```", begin);
        REQUIRE(end != std::string::npos);
        auto json = parse_json(text.substr(begin, end - begin), "ANIMATION_KITS.md");
        REQUIRE_MESSAGE(json.ok(), (json.ok() ? std::string() : json.error().message));
        auto kit = parse_kit(*json, "ANIMATION_KITS.md example");
        CHECK_MESSAGE(kit.ok(), (kit.ok() ? std::string() : kit.error().message));
        if (kit.ok()) modes.insert(kit_mode_name((*kit)->mode));
        ++found;
    }
    CHECK(found == 2);
    CHECK(modes == std::set<std::string>{"frames", "rig"});
}
