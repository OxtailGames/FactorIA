// The Dialogue panel's flow graph and its preview with no window: the links of a document (every kind of target, dangling ones), the
// summary of a box, the stable layout and the sidecar of dragged positions, and the preview driver that plays the buffer
// (dialogue_graph.h, dialogue_preview.h).
#include <string>

#include "dialogue_graph.h"
#include "dialogue_preview.h"
#include "doctest.h"

using namespace fa;
using namespace fa::editor;

namespace {

const char* kDoc = "@start greeting\n"
                   "@var gold = 10\n"
                   "@var met = false\n"
                   "\n"
                   "== greeting\n"
                   "elder: Hello {gold} coins. #id:a00001\n"
                   "* [if not $met] Who are you? #id:c00001\n"
                   "    set $met = true\n"
                   "    -> who\n"
                   "* [enable $gold >= 20 else \"Not enough gold.\"] Buy a drink. #id:c00002\n"
                   "    set $gold -= 20\n"
                   "    -> shop\n"
                   "* Leave. #id:c00003\n"
                   "    -> end\n"
                   "if $gold > 100\n"
                   "    -> rich\n"
                   "else\n"
                   "    -> nowhere\n"
                   "\n"
                   "== who\n"
                   "elder: I am the elder. #id:a00005\n"
                   "-> greeting\n"
                   "\n"
                   "== shop\n"
                   "elder: Cheers. #id:a00006\n"
                   "call log(\"bought\", $gold)\n"
                   "end\n"
                   "\n"
                   "== rich\n"
                   "elder: Rich! #id:a00007\n"
                   "-> end\n";

DialogueDoc parse(const std::string& text) {
    DialogueParse p = parse_dialogue(text, "assets/dialogue/elder.dialogue");
    return p.doc;
}

std::string add_node(std::string text, const std::string& name) {
    return text + "\n== " + name + "\nelder: New. #id:z" + name + "\n-> end\n";
}

}  // namespace

TEST_CASE("dialogue graph: links cover jumps, choices, branches, end and dangling targets") {
    const DialogueDoc doc = parse(kDoc);
    const std::vector<DialogueLink> links = dialogue_links(doc);
    REQUIRE(links.size() == 5);  // `-> end` is no link: the parser reads it as an `end` statement
    auto find = [&](const std::string& target, DialogueLinkKind kind) -> const DialogueLink* {
        for (const DialogueLink& l : links)
            if (l.target == target && l.kind == kind) return &l;
        return nullptr;
    };
    const DialogueLink* who = find("who", DialogueLinkKind::Choice);
    REQUIRE(who);
    CHECK(who->label == "Who are you?");
    CHECK(who->to >= 0);
    CHECK(doc.nodes[std::size_t(who->to)].name == "who");
    CHECK(doc.nodes[std::size_t(who->from)].name == "greeting");
    CHECK(who->line == 9);
    CHECK(who->column == 8);
    CHECK_FALSE(who->dangling);

    const DialogueLink* rich = find("rich", DialogueLinkKind::Branch);
    REQUIRE(rich);
    CHECK(rich->label == "if $gold > 100");
    const DialogueLink* nowhere = find("nowhere", DialogueLinkKind::Branch);
    REQUIRE(nowhere);
    CHECK(nowhere->label == "else");
    CHECK(nowhere->dangling);
    CHECK(nowhere->to == -1);

    const DialogueLink* back = find("greeting", DialogueLinkKind::Jump);
    REQUIRE(back);
    CHECK(back->label.empty());
    CHECK(doc.nodes[std::size_t(back->from)].name == "who");
}

TEST_CASE("dialogue graph: a node summary has the first lines, the counts and the end mark") {
    const DialogueDoc doc = parse(kDoc);
    const DialogueNodeSummary greeting = dialogue_node_summary(doc.nodes[0]);
    REQUIRE(greeting.preview.size() == 1);
    CHECK(greeting.preview[0] == "elder: Hello {gold} coins.");
    CHECK(greeting.lines == 1);
    CHECK(greeting.choices == 3);
    CHECK(greeting.ends);  // an `end` anywhere in the node (here inside a choice)
    const DialogueNodeSummary shop = dialogue_node_summary(*doc.find_node("shop"));
    CHECK(shop.ends);
    CHECK(dialogue_clip("a\nb", 10) == "a b");
    CHECK(dialogue_clip("abcdef", 3) == "abc...");
    CHECK(dialogue_clip("\xC3\xA9\xC3\xA9\xC3\xA9", 2) == "\xC3\xA9\xC3\xA9...");  // never cuts a character in two
}

TEST_CASE(
    "dialogue graph: the layout puts layers from the start node and keeps places across an edit that adds a node") {
    DialogueDoc doc = parse(kDoc);
    DialogueLayout layout;
    layout.update(doc, dialogue_links(doc));
    REQUIRE(layout.node_count() == 4);
    const DialoguePoint start = layout.position(0);
    CHECK(start.x == 0.0f);
    CHECK(start.y == 0.0f);
    CHECK(layout.position(1).x == DialogueLayout::kColW);  // who: one layer after greeting
    std::vector<DialoguePoint> before;
    for (int i = 0; i < layout.node_count(); ++i) before.push_back(layout.position(i));
    // No two boxes share a place.
    for (int i = 0; i < 4; ++i)
        for (int j = i + 1; j < 4; ++j)
            CHECK((before[std::size_t(i)].x != before[std::size_t(j)].x ||
                   before[std::size_t(i)].y != before[std::size_t(j)].y));

    // Edit: a node is added at the end and another is inserted between: the old ones stay.
    std::string text = add_node(kDoc, "extra");
    const std::string inserted = "== inserted\nelder: Hi. #id:zi\n-> end\n\n== who\n";
    const std::size_t at = text.find("== who\n");
    text.replace(at, 7, inserted);
    doc = parse(text);
    layout.update(doc, dialogue_links(doc));
    REQUIRE(layout.node_count() == 6);
    for (int i = 0; i < layout.node_count(); ++i) {
        const std::string& name = doc.nodes[std::size_t(i)].name;
        for (int old = 0; old < 4; ++old) {
            static const char* names[] = {"greeting", "who", "shop", "rich"};
            if (name == names[old]) {
                CHECK(layout.position(i).x == before[std::size_t(old)].x);
                CHECK(layout.position(i).y == before[std::size_t(old)].y);
            }
        }
    }
    // The new ones stand on free places.
    for (int i = 0; i < layout.node_count(); ++i)
        for (int j = i + 1; j < layout.node_count(); ++j)
            CHECK((layout.position(i).x != layout.position(j).x || layout.position(i).y != layout.position(j).y));
}

TEST_CASE("dialogue graph: a renamed node keeps its place and positions from the sidecar win") {
    DialogueDoc doc = parse(kDoc);
    DialogueLayout layout;
    layout.update(doc, dialogue_links(doc));
    const DialoguePoint shopAt = layout.position(2);

    std::string text = kDoc;
    const std::size_t at = text.find("== shop");
    text.replace(at, 7, "== store");
    for (std::size_t p = text.find("-> shop"); p != std::string::npos; p = text.find("-> shop"))
        text.replace(p, 7, "-> store");
    doc = parse(text);
    layout.update(doc, dialogue_links(doc));
    int store = -1;
    for (int i = 0; i < layout.node_count(); ++i)
        if (doc.nodes[std::size_t(i)].name == "store") store = i;
    REQUIRE(store >= 0);
    CHECK(layout.position(store).x == shopAt.x);
    CHECK(layout.position(store).y == shopAt.y);

    // A pin wins over the automatic place, also for a node that is placed already, and survives an edit.
    layout.set_pins({{"greeting", DialoguePoint{500, 40}}, {"gone", DialoguePoint{1, 2}}});
    CHECK(layout.position(0).x == 500.0f);
    CHECK(layout.position(0).y == 40.0f);
    CHECK(layout.pinned(0));
    CHECK_FALSE(layout.pinned(1));
    doc = parse(add_node(text, "extra"));
    layout.update(doc, dialogue_links(doc));
    CHECK(layout.position(0).x == 500.0f);
    CHECK(layout.pins().size() == 2);  // the pin of a node that does not exist now is kept: it comes back with the node
    CHECK(layout.pin_count() == 2);
    // A fresh layout with the pins puts the node there from the start.
    DialogueLayout fresh;
    fresh.set_pins({{"who", DialoguePoint{-80, 300}}});
    fresh.update(doc, dialogue_links(doc));
    CHECK(fresh.position(1).x == -80.0f);
    CHECK(fresh.position(1).y == 300.0f);
}

TEST_CASE("dialogue graph: dragging pins a box, hit tests and bounds follow, and the pins change flag fires once") {
    const DialogueDoc doc = parse(kDoc);
    DialogueLayout layout;
    layout.update(doc, dialogue_links(doc));
    CHECK_FALSE(layout.take_pins_changed());
    layout.move(2, DialoguePoint{1000.4f, 700.6f});
    CHECK(layout.position(2).x == 1000.0f);
    CHECK(layout.position(2).y == 701.0f);
    CHECK(layout.take_pins_changed());
    CHECK_FALSE(layout.take_pins_changed());
    CHECK(layout.node_at(DialoguePoint{1010, 710}) == 2);
    CHECK(layout.node_at(DialoguePoint{-5000, 0}) == -1);
    float x0, y0, x1, y1;
    layout.bounds(&x0, &y0, &x1, &y1);
    CHECK(x1 == 1000.0f + DialogueLayout::kBoxW);
    CHECK(y1 == 701.0f + DialogueLayout::kBoxH);
    layout.unpin(2);
    CHECK(layout.take_pins_changed());
    CHECK_FALSE(layout.pinned(2));
}

TEST_CASE("dialogue graph: 500 nodes lay out with no overlaps") {
    std::string text = "@start n0\n\n";
    for (int i = 0; i < 500; ++i) {
        text += "== n" + std::to_string(i) + "\nnpc: Line. #id:l" + std::to_string(i) + "\n";
        text += i + 1 < 500 ? "-> n" + std::to_string(i + 1) + "\n" : "-> end\n";
        if (i % 7 == 0 && i + 3 < 500) text += "-> n" + std::to_string(i + 3) + "\n";
        text += "\n";
    }
    const DialogueDoc doc = parse(text);
    REQUIRE(doc.nodes.size() == 500);
    DialogueLayout layout;
    layout.update(doc, dialogue_links(doc));
    REQUIRE(layout.node_count() == 500);
    std::set<std::pair<float, float>> places;
    for (int i = 0; i < 500; ++i) places.insert({layout.position(i).x, layout.position(i).y});
    CHECK(places.size() == 500);
}

TEST_CASE("dialogue graph: the sidecar round-trips, names its path and reports a wrong shape with a pointer") {
    CHECK(dialogue_layout_path("assets/dialogue/elder.dialogue") ==
          ".factoria/dialogue-layout/assets__dialogue__elder.dialogue.json");
    const std::map<std::string, DialoguePoint> pins{{"greeting", {12.0f, -30.0f}}, {"shop", {400.0f, 150.0f}}};
    const Json json = dialogue_layout_to_json("assets/dialogue/elder.dialogue", pins);
    CHECK(json["format"] == kDialogueLayoutFormat);
    CHECK(json["nodes"]["greeting"]["x"] == 12);
    auto back = dialogue_layout_from_json(json);
    REQUIRE(back.ok());
    CHECK(back.value().size() == 2);
    CHECK(back.value().at("shop").y == 150.0f);

    Json bad = json;
    bad["nodes"]["shop"]["x"] = "left";
    auto err = dialogue_layout_from_json(bad);
    REQUIRE_FALSE(err.ok());
    CHECK(err.error().message.find("/nodes/shop/x") != std::string::npos);

    Json big = json;
    big["nodes"]["shop"]["x"] = 1e12;
    auto clamped = dialogue_layout_from_json(big);
    REQUIRE(clamped.ok());
    CHECK(clamped.value().at("shop").x == 100000.0f);

    CHECK_FALSE(dialogue_layout_from_json(Json::array()).ok());
    CHECK_FALSE(dialogue_layout_from_json(Json::object({{"format", "other/1"}})).ok());
    // a wrong type anywhere is an error with a pointer, never an exception
    for (const Json& wrong : {Json(5), Json(nullptr), Json(true), Json::array(), Json::object()}) {
        auto r = dialogue_layout_from_json(Json::object({{"format", wrong}}));
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find("/format") != std::string::npos);
    }
    CHECK_FALSE(dialogue_layout_from_json(Json::object({{"nodes", Json::object()}})).ok());
    const Json fmt = kDialogueLayoutFormat;
    CHECK_FALSE(dialogue_layout_from_json(Json::object({{"format", fmt}, {"nodes", 5}})).ok());
    CHECK_FALSE(dialogue_layout_from_json(Json::object({{"format", fmt}, {"nodes", Json::object({{"a", 5}})}})).ok());
    CHECK_FALSE(
        dialogue_layout_from_json(
            Json::object({{"format", fmt}, {"nodes", Json::object({{"a", Json::object({{"x", 1}, {"y", nullptr}})}})}}))
            .ok());
    CHECK(dialogue_layout_from_json(Json::object({{"format", fmt}, {"file", 7}}))
              .ok());  // "file" is informative, never read

    // two different paths never share a file, and the characters a Windows file name refuses are replaced
    CHECK(dialogue_layout_path("a/b__c.dialogue") != dialogue_layout_path("a__b/c.dialogue"));
    CHECK(dialogue_layout_path("a_/b.dialogue") != dialogue_layout_path("a/_b.dialogue"));
    CHECK(dialogue_layout_path("a/b.dialogue") == ".factoria/dialogue-layout/a__b.dialogue.json");
    CHECK(dialogue_layout_path("a/b_c.dialogue") == ".factoria/dialogue-layout/a__b_uc.dialogue.json");
    const std::string odd =
        dialogue_layout_path("x/a:b*c?d\"e<f>g|h.dialogue").substr(std::string(".factoria/dialogue-layout/").size());
    CHECK(odd.find_first_of(":*?\"<>|/\\") == std::string::npos);
    // a name Windows reserves for a device (whatever follows the first dot) is prefixed; others and "_r" itself are not confused
    const std::string dir = ".factoria/dialogue-layout/";
    CHECK(dialogue_layout_path("con.dialogue") == dir + "_rcon.dialogue.json");
    CHECK(dialogue_layout_path("NUL.dialogue") == dir + "_rNUL.dialogue.json");
    CHECK(dialogue_layout_path("Com1.dialogue") == dir + "_rCom1.dialogue.json");
    CHECK(dialogue_layout_path("lpt9.dialogue") == dir + "_rlpt9.dialogue.json");
    CHECK(dialogue_layout_path("aux.dialogue") == dir + "_raux.dialogue.json");
    CHECK(dialogue_layout_path("prn.dialogue") == dir + "_rprn.dialogue.json");
    CHECK(dialogue_layout_path("com0.dialogue") == dir + "com0.dialogue.json");
    CHECK(dialogue_layout_path("console.dialogue") == dir + "console.dialogue.json");
    CHECK(dialogue_layout_path("a/con.dialogue") == dir + "a__con.dialogue.json");
    CHECK(dialogue_layout_path("con.dialogue") != dialogue_layout_path("_rcon.dialogue"));
}

TEST_CASE("dialogue graph: the line and column of a runner error") {
    const std::string message = "assets/dialogue/elder.dialogue: line 12: `$gold / 0`: division by zero.";
    CHECK(dialogue_error_line(message) == 12);
    CHECK(dialogue_error_line("no position here") == 0);
    CHECK(dialogue_error_column(message, "    if $gold / 0 > 1") == 8);
    CHECK(dialogue_error_column(message, "    something else") == 1);
    // a column counts characters: a tab is one, a multibyte character is one, and a CRLF line end is not part of the line
    CHECK(dialogue_error_column(message, "\tif $gold / 0 > 1") == 5);
    CHECK(dialogue_error_column(message, "if \xC3\xA9\xC3\xA9 $gold / 0 > 1") == 7);
    CHECK(dialogue_error_column(message, "    if $gold / 0 > 1\r") == 8);
    CHECK(dialogue_error_column(message, "\t\xE2\x82\xAC if $gold / 0 > 1\r") == 7);
}

TEST_CASE("dialogue preview: start at a node with variables, choose, see lines and end") {
    const DialogueDoc doc = parse(kDoc);
    DialoguePreview pv;
    pv.load(doc, "assets/dialogue/elder.dialogue");
    REQUIRE(pv.variables().size() == 2);
    CHECK(pv.variables()[0].name == "gold");
    CHECK(pv.variables()[0].value == 10);
    CHECK_FALSE(pv.set_variable("gold", "many"));  // a text for a number
    CHECK(pv.error().find("number") != std::string::npos);
    CHECK_FALSE(pv.set_variable("nope", 1));
    REQUIRE(pv.set_variable("gold", 25));

    REQUIRE(pv.start("greeting"));
    CHECK(pv.state() == DialoguePreview::State::Line);
    REQUIRE(pv.current_line());
    CHECK(pv.current_line()->speaker == "elder");
    CHECK(pv.current_line()->text == "Hello 25 coins.");
    CHECK(pv.node() == "greeting");
    REQUIRE(pv.advance());
    REQUIRE(pv.state() == DialoguePreview::State::Choices);
    REQUIRE(pv.choices().size() == 3);
    CHECK(pv.choices()[1].enabled);  // 25 gold buys the drink
    REQUIRE(pv.choose(1));
    CHECK(pv.node() == "shop");
    REQUIRE(pv.current_line());
    CHECK(pv.current_line()->text == "Cheers.");
    CHECK(pv.visited("greeting"));
    CHECK(pv.visited("shop"));
    CHECK_FALSE(pv.visited("who"));
    CHECK(pv.traversed("greeting", "shop"));
    bool goldChanged = false;
    for (const DialoguePreview::Var& v : pv.variables())
        if (v.name == "gold") {
            CHECK(v.value == 5);
            goldChanged = v.changed;
        }
    CHECK(goldChanged);
    REQUIRE(pv.advance());
    CHECK(pv.state() == DialoguePreview::State::Ended);
    bool sawCall = false, sawEnded = false;
    for (const DialoguePreview::Entry& e : pv.transcript()) {
        if (e.kind == DialoguePreview::Entry::Kind::Call && e.text == "log(\"bought\", 5)") sawCall = true;
        if (e.kind == DialoguePreview::Entry::Kind::Ended) sawEnded = true;
    }
    CHECK(sawCall);
    CHECK(sawEnded);
    CHECK_FALSE(pv.advance());  // nothing to continue from

    // Restart begins again with the first values the user set.
    REQUIRE(pv.restart());
    CHECK(pv.current_line()->text == "Hello 25 coins.");
    CHECK(pv.path().size() == 1);
}

TEST_CASE(
    "dialogue preview: a disabled choice is refused with its reason, a variable set while running changes the list") {
    const DialogueDoc doc = parse(kDoc);
    DialoguePreview pv;
    pv.load(doc, "assets/dialogue/elder.dialogue");
    REQUIRE(pv.start(""));  // "" = the start node
    REQUIRE(pv.advance());
    REQUIRE(pv.choices().size() == 3);
    CHECK_FALSE(pv.choices()[1].enabled);
    CHECK(pv.choices()[1].reason == "Not enough gold.");
    CHECK_FALSE(pv.choose(1));
    CHECK(pv.error().find("Not enough gold.") != std::string::npos);
    CHECK(pv.state() == DialoguePreview::State::Choices);
    REQUIRE(pv.set_variable("gold", 30));
    CHECK(pv.choices()[1].enabled);
    REQUIRE(pv.choose(0));
    CHECK(pv.node() == "who");
    pv.stop();
    CHECK(pv.state() == DialoguePreview::State::Ended);
}

TEST_CASE("dialogue preview: a runner error ends the conversation and names the line") {
    const std::string text = "@start a\n"
                             "@var n = 0\n"
                             "\n"
                             "== a\n"
                             "if 1 / $n > 1\n"
                             "    npc: never. #id:a1\n"
                             "npc: after. #id:a2\n"
                             "-> missing\n";
    DialogueParse parsed = parse_dialogue(text, "assets/dialogue/bad.dialogue");
    DialoguePreview pv;
    pv.load(parsed.doc, "assets/dialogue/bad.dialogue");
    CHECK_FALSE(pv.start(""));
    CHECK(pv.state() == DialoguePreview::State::Ended);
    CHECK_FALSE(pv.error().empty());
    CHECK(pv.error_line() == 5);
    REQUIRE_FALSE(pv.transcript().empty());
    CHECK(pv.transcript().back().kind == DialoguePreview::Entry::Kind::Error);

    CHECK_FALSE(pv.start("nowhere"));  // a node that does not exist
    CHECK(pv.error().find("nowhere") != std::string::npos);
}

TEST_CASE(
    "dialogue preview: it plays the buffer it was given, not a file, and a new load keeps the values the user set") {
    DialoguePreview pv;
    pv.load(parse(kDoc), "assets/dialogue/elder.dialogue");
    REQUIRE(pv.set_variable("gold", 42));
    std::string edited = kDoc;
    edited.replace(edited.find("Hello"), 5, "Goodbye");
    pv.load(parse(edited), "assets/dialogue/elder.dialogue");
    REQUIRE(pv.start(""));
    CHECK(pv.current_line()->text == "Goodbye 42 coins.");
}
