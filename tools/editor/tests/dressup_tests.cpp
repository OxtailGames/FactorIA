// The Dress-up section's model (dressup_model.h): the rows of a kit, what changing an item or a ramp writes, the hides rule, the Random
// seeds, a required slot that cannot be emptied, a kit that does not load, and Bake's arguments and result. No Engine, no files: the
// kit is parsed from text and the command is a fake. GPU-free.
#include <memory>
#include <set>
#include <string>

#include "doctest.h"
#include "dressup_model.h"

using namespace fa;
using namespace fa::editor;

namespace {

const char* kKit = R"({"format":"factoria.kit/1","mode":"frames","sheet":"assets/body.png",
  "slots":[{"id":"body","order":0,"required":true,"default":"body_b"},{"id":"top","order":2},{"id":"hair","order":3},
           {"id":"hat","order":4}],
  "items":[
    {"id":"body_a","slot":"body","sheet":"assets/body.png"},
    {"id":"body_b","slot":"body","sheet":"assets/body_b.png"},
    {"id":"shirt","slot":"top","sheet":"assets/shirt.png",
     "ramps":{"red":["#200000","#a02020","#ff8080"],"blue":["#000020","#2020a0","#8080ff"]}},
    {"id":"coat","slot":"top","sheet":"assets/coat.png","ramps":{"red":["#300000","#c03030"]}},
    {"id":"vest","slot":"top","sheet":"assets/vest.png"},
    {"id":"hair_short","slot":"hair","sheet":"assets/hair.png",
     "ramps":{"brown":["#2b1a10","#a8743a"],"black":["#050505","#3a3a3a"]}},
    {"id":"helmet","slot":"hat","sheet":"assets/helmet.png","hides":["hair"]}]})";

std::shared_ptr<const KitDoc> kit() {
    static const std::shared_ptr<const KitDoc> doc = [] {
        auto r = parse_kit(Json::parse(kKit), "hero.kit.json");
        REQUIRE(r.ok());
        return r.value();
    }();
    return doc;
}

Result<std::shared_ptr<const KitDoc>> loaded() { return kit(); }

CharacterAppearance dressed(const Json& items, const Json& ramps = Json::object(), int seed = 0) {
    CharacterAppearance c;
    c.kit = "assets/kits/hero.kit.json";
    c.items = items;
    c.ramps = ramps;
    c.seed = seed;
    return c;
}

// What scene.set_component does with the fields: the component after the edit.
CharacterAppearance applied(CharacterAppearance c, const Json& fields) {
    if (fields.contains("items")) c.items = fields["items"];
    if (fields.contains("ramps")) c.ramps = fields["ramps"];
    if (fields.contains("seed")) c.seed = fields["seed"].get<int>();
    return c;
}

const DressupSlot* slot_of(const DressupView& v, const std::string& id) {
    for (const DressupSlot& s : v.slots)
        if (s.id == id) return &s;
    return nullptr;
}

}  // namespace

TEST_CASE("dressup: the view lists every slot with its item, its choices and its ramp") {
    const DressupView v = dressup_view(
        dressed(Json::parse(R"({"top":"shirt","hair":"hair_short"})"), Json::parse(R"({"top":"blue"})")), loaded());
    REQUIRE(v.ok);
    CHECK(v.mode == KitMode::Frames);
    REQUIRE(v.slots.size() == 4);
    CHECK(v.slots[0].id == "body");  // the kit's file order
    CHECK(v.slots[3].id == "hat");
    const DressupSlot* top = slot_of(v, "top");
    REQUIRE(top);
    CHECK(top->item == "shirt");
    CHECK(top->ramp == "blue");
    REQUIRE(top->choices.size() == 3);
    CHECK(top->choices[0].id == "shirt");
    CHECK(top->choices[0].ramps == std::vector<std::string>{"red", "blue"});
    CHECK(top->choices[2].ramps.empty());
    CHECK(top->canBeNone);
    CHECK(slot_of(v, "hat")->item.empty());
    CHECK(v.problems.empty());
}

TEST_CASE("dressup: a required slot takes the kit's default and has no \"none\"") {
    const DressupView v = dressup_view(dressed(Json::object()), loaded());
    REQUIRE(v.ok);
    const DressupSlot* body = slot_of(v, "body");
    REQUIRE(body);
    CHECK(body->required);
    CHECK_FALSE(body->canBeNone);
    CHECK(body->item == "body_b");  // the slot's `default`

    const Result<Json> none = dressup_item_fields(*kit(), dressed(Json::object()), "body", "");
    REQUIRE_FALSE(none.ok());
    CHECK(none.error().message.find("required") != std::string::npos);
    CHECK(none.error().hint.find("body_a") != std::string::npos);

    // an optional slot can be emptied
    const Result<Json> hatOff = dressup_item_fields(*kit(), dressed(Json::parse(R"({"hat":"helmet"})")), "hat", "");
    REQUIRE(hatOff.ok());
    CHECK_FALSE(hatOff.value()["items"].contains("hat"));
    CHECK(hatOff.value()["items"]["body"] == "body_b");  // the default is written, the character does not change
}

TEST_CASE("dressup: changing an item writes the whole list and keeps the other slots") {
    const CharacterAppearance before = dressed(Json::parse(R"({"body":"body_a","top":"shirt","hair":"hair_short"})"),
                                               Json::parse(R"({"top":"red","hair":"black"})"));
    const Result<Json> f = dressup_item_fields(*kit(), before, "top", "coat");
    REQUIRE(f.ok());
    const CharacterAppearance after = applied(before, f.value());
    CHECK(after.items["top"] == "coat");
    CHECK(after.items["body"] == "body_a");
    CHECK(after.items["hair"] == "hair_short");
    CHECK(after.ramps["top"] == "red");  // the coat offers a ramp of that name: kept
    CHECK(after.ramps["hair"] == "black");
    CHECK(f.value()["seed"] == 0);

    const DressupView v = dressup_view(after, loaded());
    CHECK(slot_of(v, "top")->item == "coat");
    CHECK(slot_of(v, "top")->ramp == "red");
    CHECK(v.problems.empty());

    // a vest has no ramps: the ramp of the shirt goes with the item
    const CharacterAppearance vest = applied(before, dressup_item_fields(*kit(), before, "top", "vest").value());
    CHECK(vest.items["top"] == "vest");
    CHECK_FALSE(vest.ramps.contains("top"));
    CHECK(dressup_view(vest, loaded()).problems.empty());
}

TEST_CASE("dressup: a wrong slot or item is an error that says what to do") {
    const CharacterAppearance c = dressed(Json::object());
    const Result<Json> slot = dressup_item_fields(*kit(), c, "hatt", "helmet");
    REQUIRE_FALSE(slot.ok());
    CHECK(slot.error().message.find("hatt") != std::string::npos);
    CHECK(slot.error().hint.find("hat") != std::string::npos);  // did you mean
    const Result<Json> item = dressup_item_fields(*kit(), c, "hat", "shirt");
    REQUIRE_FALSE(item.ok());
    CHECK(item.error().message.find("not an item of slot 'hat'") != std::string::npos);
    const Result<Json> ramp = dressup_ramp_fields(*kit(), dressed(Json::parse(R"({"top":"shirt"})")), "top", "green");
    REQUIRE_FALSE(ramp.ok());
    CHECK(ramp.error().hint.find("red") != std::string::npos);
    const Result<Json> empty = dressup_ramp_fields(*kit(), c, "hat", "red");
    REQUIRE_FALSE(empty.ok());
    CHECK(empty.error().message.find("no item") != std::string::npos);
}

TEST_CASE("dressup: a ramp is chosen from the item's own and \"as drawn\" clears it") {
    const CharacterAppearance c = dressed(Json::parse(R"({"top":"shirt"})"));
    const CharacterAppearance red = applied(c, dressup_ramp_fields(*kit(), c, "top", "red").value());
    CHECK(red.ramps["top"] == "red");
    CHECK(slot_of(dressup_view(red, loaded()), "top")->ramp == "red");
    const CharacterAppearance drawn = applied(red, dressup_ramp_fields(*kit(), red, "top", "").value());
    CHECK_FALSE(drawn.ramps.contains("top"));
    CHECK(slot_of(dressup_view(drawn, loaded()), "top")->ramp.empty());
}

TEST_CASE("dressup: an item covered by another is greyed out with \"hidden by\"") {
    const CharacterAppearance c = dressed(Json::parse(R"({"hair":"hair_short","hat":"helmet"})"));
    const DressupView v = dressup_view(c, loaded());
    REQUIRE(v.ok);
    const DressupSlot* hair = slot_of(v, "hair");
    REQUIRE(hair);
    CHECK(hair->hidden);
    CHECK(hair->hiddenBy == "hat");
    CHECK(hair->hiddenNote == "hidden by hat");
    CHECK(hair->item == "hair_short");  // still chosen: taking the helmet off brings it back
    CHECK_FALSE(slot_of(v, "hat")->hidden);
    CHECK_FALSE(slot_of(v, "top")->hidden);

    // a ramp on the covered slot is a problem of kit_resolve and is shown
    const DressupView ramped = dressup_view(
        dressed(Json::parse(R"({"hair":"hair_short","hat":"helmet"})"), Json::parse(R"({"hair":"black"})")), loaded());
    REQUIRE_FALSE(ramped.problems.empty());
    CHECK(ramped.problems[0].find("hair") != std::string::npos);

    // ... and the Bake arguments leave it out, because kit.compose refuses a problem
    const Json choices = dressup_choices(
        *kit(), dressed(Json::parse(R"({"hair":"hair_short","hat":"helmet"})"), Json::parse(R"({"hair":"black"})")));
    CHECK(choices["items"]["hair"] == "hair_short");
    CHECK_FALSE(choices["ramps"].contains("hair"));
}

TEST_CASE("dressup: Random is a pure function of the component's seed and the same seed gives the same character") {
    CHECK(dressup_next_seed(dressed(Json::object())) == 1);
    CHECK(dressup_next_seed(dressed(Json::object(), Json::object(), 41)) == 42);
    CHECK(dressup_next_seed(dressed(Json::object(), Json::object(), int(kDressupMaxSeed))) == 1);  // wraps, never 0

    const Json a = dressup_random_fields(*kit(), 7);
    const Json b = dressup_random_fields(*kit(), 7);
    CHECK(a == b);
    CHECK(a["seed"] == 7);
    const KitAppearance expected = kit_random(*kit(), 7);
    CHECK(a["items"].size() == [&] {
        std::size_t n = 0;
        for (const auto& [slot, item] : expected.items) n += item.empty() ? 0 : 1;
        return n;
    }());
    for (const auto& [slot, item] : expected.items)
        if (!item.empty()) CHECK(a["items"][slot] == item);

    // different seeds reach more than one character
    std::set<std::string> seen;
    for (int s = 1; s <= 16; ++s) seen.insert(dressup_random_fields(*kit(), s)["items"].dump());
    CHECK(seen.size() > 1);

    // the character a seed makes shows no problem, and the view of the component equals the view of its fields
    for (int s = 1; s <= 16; ++s) {
        const CharacterAppearance c = applied(dressed(Json::object()), dressup_random_fields(*kit(), s));
        const DressupView v = dressup_view(c, loaded());
        CHECK(v.problems.empty());
        CHECK(c.seed == s);
    }
}

TEST_CASE("dressup: a component with only a seed shows the character that seed makes") {
    const DressupView v = dressup_view(dressed(Json::object(), Json::object(), 5), loaded());
    REQUIRE(v.ok);
    const KitAppearance expected = kit_random(*kit(), 5);
    for (const auto& [slot, item] : expected.items) {
        const DressupSlot* row = slot_of(v, slot);
        REQUIRE(row);
        if (!row->hidden) CHECK(row->item == item);
    }
    // an edit turns it into an explicit list and drops the seed
    const Result<Json> f = dressup_item_fields(*kit(), dressed(Json::object(), Json::object(), 5), "hat", "helmet");
    REQUIRE(f.ok());
    CHECK(f.value()["seed"] == 0);
    CHECK(f.value()["items"]["hat"] == "helmet");
    for (const auto& [slot, item] : expected.items)
        if (slot != "hat" && !item.empty()) CHECK(f.value()["items"][slot] == item);
}

TEST_CASE("dressup: a kit that does not load is an error with a hint, not a list") {
    const auto broken =
        parse_kit(Json::parse(R"({"format":"factoria.kit/1","mode":"frames","slots":[],"items":[]})"), "bad.kit.json");
    REQUIRE_FALSE(broken.ok());
    const DressupView v = dressup_view(dressed(Json::object()), broken);
    CHECK_FALSE(v.ok);
    CHECK(v.slots.empty());
    CHECK(v.error.find("bad.kit.json") != std::string::npos);
    CHECK_FALSE(v.hint.empty());
    CHECK(v.kitPath == "assets/kits/hero.kit.json");

    const DressupView missing =
        dressup_view(dressed(Json::object()), Result<std::shared_ptr<const KitDoc>>(Error{"no such file", ""}));
    CHECK_FALSE(missing.ok);
    CHECK(missing.error == "no such file");
    CHECK(missing.hint.find("kit.check") != std::string::npos);

    CharacterAppearance noKit;
    const DressupView empty = dressup_view(noKit, Result<std::shared_ptr<const KitDoc>>(Error{"", ""}));
    CHECK_FALSE(empty.ok);
    CHECK(empty.error.find("no kit") != std::string::npos);
}

TEST_CASE("dressup: Bake's arguments carry the character as it is and refuse a wrong file name") {
    const CharacterAppearance c =
        dressed(Json::parse(R"({"top":"shirt","hat":"helmet"})"), Json::parse(R"({"top":"red"})"));
    const Result<Json> args =
        dressup_bake_args(*kit(), c, c.kit, DressupBakeAs::Sheet, "assets/hero_dressed.png", false);
    REQUIRE(args.ok());
    CHECK(args.value()["kit"] == "assets/kits/hero.kit.json");
    CHECK(args.value()["as"] == "sheet");
    CHECK(args.value()["out"] == "assets/hero_dressed.png");
    CHECK(args.value()["overwrite"] == false);
    CHECK(args.value()["items"]["top"] == "shirt");
    CHECK(args.value()["items"]["body"] == "body_b");
    CHECK(args.value()["ramps"]["top"] == "red");

    const Result<Json> noOut = dressup_bake_args(*kit(), c, c.kit, DressupBakeAs::Sheet, "", false);
    REQUIRE_FALSE(noOut.ok());
    CHECK(noOut.error().message.find("/out") != std::string::npos);
    const Result<Json> wrongExt = dressup_bake_args(*kit(), c, c.kit, DressupBakeAs::Prefab, "assets/hero.png", false);
    REQUIRE_FALSE(wrongExt.ok());
    CHECK(wrongExt.error().message.find(".prefab.json") != std::string::npos);
    CHECK(dressup_bake_args(*kit(), c, c.kit, DressupBakeAs::Prefab, "prefabs/Hero.PREFAB.JSON", true).ok());

    CHECK(dressup_default_out("assets/kits/hero.kit.json", "", DressupBakeAs::Sheet) == "assets/hero_dressed.png");
    CHECK(dressup_default_out("assets/kits/hero.kit.json", "npc 1", DressupBakeAs::Prefab) ==
          "prefabs/npc_1.prefab.json");
}

TEST_CASE("dressup: Bake calls kit.compose and keeps the undo it answers with, or shows its error") {
    std::string seenCommand;
    Json seenArgs;
    const DressupCaller ok = [&](const std::string& name, const Json& args) {
        seenCommand = name;
        seenArgs = args;
        CommandResult r;
        r.ok = true;
        r.result = Json::object({{"out", "assets/hero_dressed.png"},
                                 {"undo", Json::object({{"command", "kit.restore"},
                                                        {"args", Json::object({{"path", "assets/hero_dressed.png"},
                                                                               {"png", nullptr},
                                                                               {"entry", nullptr}})}})}});
        return r;
    };
    const Json args = Json::object({{"kit", "k.kit.json"}, {"out", "assets/hero_dressed.png"}, {"as", "sheet"}});
    const DressupBake b = dressup_bake(ok, args);
    REQUIRE(b.ok);
    CHECK(seenCommand == "kit.compose");
    CHECK(seenArgs == args);
    CHECK(b.out == "assets/hero_dressed.png");
    CHECK(b.undo["command"] == "kit.restore");
    CHECK(b.undo["args"]["path"] == "assets/hero_dressed.png");
    CHECK(b.note.find("assets/hero_dressed.png") != std::string::npos);

    const DressupCaller refuses = [](const std::string&, const Json&) {
        CommandResult r;
        r.error = Json::object({{"message", "kit.compose: 'x.png' exists."}, {"hint", "Pass overwrite: true."}});
        return r;
    };
    const DressupBake bad = dressup_bake(refuses, args);
    CHECK_FALSE(bad.ok);
    CHECK(bad.error.find("exists") != std::string::npos);
    CHECK(bad.error.find("overwrite") != std::string::npos);
    CHECK(bad.undo.empty());

    CHECK_FALSE(dressup_bake(DressupCaller{}, args).ok);
}

TEST_CASE("dressup: a prefab Bake keeps the undo with a list of files, as kit.compose answers") {
    Json seenArgs;
    const DressupCaller prefab = [&](const std::string&, const Json& args) {
        seenArgs = args;
        CommandResult r;
        r.ok = true;
        r.result = Json::object(
            {{"out", "prefabs/hero.prefab.json"},
             {"undo",
              Json::object(
                  {{"command", "kit.restore"},
                   {"args", Json::object({{"files", Json::array({Json::object({{"path", "prefabs/hero.png"},
                                                                               {"data", nullptr},
                                                                               {"entry", nullptr}}),
                                                                 Json::object({{"path", "prefabs/hero.prefab.json"},
                                                                               {"data", nullptr},
                                                                               {"entry", nullptr}})})}})}})}});
        return r;
    };
    const Json args = Json::object({{"kit", "k.kit.json"}, {"out", "prefabs/hero.prefab.json"}, {"as", "prefab"}});
    const DressupBake b = dressup_bake(prefab, args);
    REQUIRE(b.ok);
    CHECK(seenArgs == args);
    CHECK(b.out == "prefabs/hero.prefab.json");
    CHECK(b.undo["command"] == "kit.restore");
    REQUIRE(b.undo["args"]["files"].is_array());
    CHECK(b.undo["args"]["files"].size() == 2);
    CHECK(b.undo["args"]["files"][1]["path"] == "prefabs/hero.prefab.json");
    CHECK_FALSE(b.undo["args"].contains("path"));
    CHECK(b.note.find("prefab") != std::string::npos);
}
