// The dialogue runner (fa/scene/dialogue_runner.h): stepping, choices, variables, visits, the saved state, events and errors.
#include <doctest.h>

#include <string>

#include "fa/core/json.h"
#include "fa/scene/components.h"
#include "fa/scene/dialogue.h"
#include "fa/scene/dialogue_runner.h"
#include "fa/scene/world.h"

using namespace fa;

namespace {

const char* kElder = R"(@start greeting
@speakers elder, player
@var gold = 10
@var met = false
@var name = "traveler"

== greeting #mood:calm
elder: Welcome, {name}. You carry {gold} coins. #id:a00001 #voice:none
: A cold wind blows. #id:a00002
* [if not $met] Who are you? #id:c00001
    set $met = true
    -> who
* [enable $gold >= 20 else "Not enough gold."] Buy a drink. #id:c00002
    set $gold -= 20
    elder: Cheers. #id:a00003
* [once] Take the old coin. #id:c00003
    set $gold += 1
* Leave. #id:c00004
    -> end
elder: Back again. #id:a00004
call log("done", $gold)
-> end

== who
elder: I am the elder. #id:a00005
if visits("who") > 1
    elder: Again? #id:a00006
elif $gold > 100
    elder: Rich! #id:a00007
else
    elder: Ask me later. #id:a00008
-> greeting
)";

// Plays documents from memory, records every event and every id shown.
struct Rig {
    World world;
    Entity e;
    DialogueHost host;
    std::vector<std::pair<std::string, Json>> events;
    std::vector<std::string> seen;
    std::string text = kElder;

    explicit Rig(const char* doc = nullptr) {
        ensure_builtin_components();
        if (doc) text = doc;
        e = world.create("elder", "elder");
        DialogueRunner& r = world.add<DialogueRunner>(e);
        r.file = "assets/dialogue/elder.dialogue";
        host.load = [this](const std::string& path) -> Result<std::shared_ptr<const DialogueDoc>> {
            DialogueParse p = parse_dialogue(text, path);
            if (!p.ok()) {
                for (const DialogueIssue& i : p.issues)
                    if (i.severity == DialogueSeverity::Error)
                        return make_error(path + ":" + std::to_string(i.line) + ":" + std::to_string(i.column) + ": " +
                                          i.message);
            }
            return std::make_shared<const DialogueDoc>(std::move(p.doc));
        };
        host.send_event = [this](const std::string& name, const Json& data, Entity) {
            events.emplace_back(name, data);
        };
        host.seen = [this](const std::string&, const std::string& id) { seen.push_back(id); };
    }
    DialogueRunner& rn() { return *world.get<DialogueRunner>(e); }
    std::vector<std::string> names() const {
        std::vector<std::string> out;
        for (const auto& ev : events) out.push_back(ev.first);
        return out;
    }
    const Json* last(const std::string& name) const {
        for (auto it = events.rbegin(); it != events.rend(); ++it)
            if (it->first == name) return &it->second;
        return nullptr;
    }
    Json view() { return dialogue_view(world, e, host); }
};

}  // namespace

TEST_CASE("dialogue runner: start shows the first line with its text, key, speaker, tags and events in order") {
    Rig r;
    REQUIRE(dialogue_start(r.world, r.e, r.host).ok());
    CHECK(r.rn().state == DialogueRunState::Line);
    CHECK(r.rn().node == "greeting");
    CHECK(r.rn().lineId == "a00001");
    CHECK(r.names() == std::vector<std::string>{"dialogue.started", "dialogue.node", "dialogue.line"});
    const Json& line = *r.last("dialogue.line");
    CHECK(line["id"] == "a00001");
    CHECK(line["key"] == "dialogue.elder.a00001");
    CHECK(line["speaker"] == "elder");
    CHECK(line["text"] == "Welcome, traveler. You carry 10 coins.");
    CHECK(line["node"] == "greeting");
    CHECK(line["entity"] == "elder");
    CHECK(r.rn().visits["greeting"] == 1);
    CHECK(r.rn().variables["gold"] == 10);
    CHECK(r.seen == std::vector<std::string>{"a00001"});
}

TEST_CASE("dialogue runner: advance moves line by line to a choice list with conditions and reasons") {
    Rig r;
    REQUIRE(dialogue_start(r.world, r.e, r.host).ok());
    REQUIRE(dialogue_advance(r.world, r.e, r.host).ok());
    CHECK(r.rn().lineId == "a00002");
    CHECK((*r.last("dialogue.line"))["speaker"] == "");
    REQUIRE(dialogue_advance(r.world, r.e, r.host).ok());
    CHECK(r.rn().state == DialogueRunState::Choices);
    const Json& ch = (*r.last("dialogue.choices"))["choices"];
    REQUIRE(ch.size() == 4);
    CHECK(ch[0]["id"] == "c00001");
    CHECK(ch[0]["enabled"] == true);
    CHECK(ch[1]["enabled"] == false);
    CHECK(ch[1]["reason"] == "Not enough gold.");
    CHECK(ch[2]["index"] == 2);
    // advance is refused while a list waits; the error names the command to use.
    auto bad = dialogue_advance(r.world, r.e, r.host);
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("choice") != std::string::npos);
    CHECK(bad.error().hint.find("dialogue.choose") != std::string::npos);
}

TEST_CASE("dialogue runner: choose runs the body, set and jump, counts visits and hides a once choice") {
    Rig r;
    REQUIRE(dialogue_start(r.world, r.e, r.host).ok());
    CHECK(dialogue_advance(r.world, r.e, r.host).ok());
    CHECK(dialogue_advance(r.world, r.e, r.host).ok());
    REQUIRE(dialogue_choose(r.world, r.e, r.host, 0).ok());  // Who are you? -> set met, jump to who
    CHECK(r.rn().variables["met"] == true);
    CHECK(r.rn().node == "who");
    CHECK(r.rn().visits["who"] == 1);
    CHECK(r.last("dialogue.chosen") != nullptr);
    CHECK((*r.last("dialogue.chosen"))["id"] == "c00001");
    REQUIRE(dialogue_advance(r.world, r.e, r.host).ok());  // -> "Ask me later." (if/else branch)
    CHECK(r.rn().lineId == "a00008");
    REQUIRE(dialogue_advance(r.world, r.e, r.host).ok());  // -> greeting again
    CHECK(r.rn().node == "greeting");
    CHECK(r.rn().visits["greeting"] == 2);
    CHECK(dialogue_advance(r.world, r.e, r.host).ok());
    CHECK(dialogue_advance(r.world, r.e, r.host).ok());
    // `met` is true now: "Who are you?" is not listed; 3 left (Buy disabled, once coin, Leave).
    const Json& ch = (*r.last("dialogue.choices"))["choices"];
    REQUIRE(ch.size() == 3);
    CHECK(ch[0]["id"] == "c00002");
    // The once choice is taken and then hidden.
    REQUIRE(dialogue_choose(r.world, r.e, r.host, 1).ok());
    CHECK(r.rn().variables["gold"] == 11);
    CHECK(r.rn().chosen == Json::parse(R"(["c00003"])"));
    CHECK(r.rn().lineId == "a00004");                      // the flow goes on after the list
    REQUIRE(dialogue_advance(r.world, r.e, r.host).ok());  // call log + -> end
    CHECK(r.rn().state == DialogueRunState::Ended);
    CHECK((*r.last("dialogue.call"))["name"] == "log");
    CHECK((*r.last("dialogue.call"))["args"] == Json::parse(R"(["done",11])"));
    CHECK((*r.last("dialogue.ended"))["reason"] == "end");
    // The second visit of "who" takes the visits() branch.
    REQUIRE(dialogue_start(r.world, r.e, r.host).ok());
    CHECK(r.rn().variables["met"] == false);  // start resets everything
    CHECK(r.rn().chosen.empty());
}

TEST_CASE("dialogue runner: choose by index and id, errors with the valid range and the reason of a disabled option") {
    Rig r;
    CHECK(dialogue_start(r.world, r.e, r.host).ok());
    CHECK(dialogue_advance(r.world, r.e, r.host).ok());
    CHECK(dialogue_advance(r.world, r.e, r.host).ok());
    auto oor = dialogue_choose(r.world, r.e, r.host, 9);
    REQUIRE_FALSE(oor.ok());
    CHECK(oor.error().message.find("0..3") != std::string::npos);
    auto off = dialogue_choose(r.world, r.e, r.host, 1);
    REQUIRE_FALSE(off.ok());
    CHECK(off.error().message.find("Not enough gold.") != std::string::npos);
    auto badId = dialogue_choose_id(r.world, r.e, r.host, "c0000x");
    REQUIRE_FALSE(badId.ok());
    CHECK(badId.error().message.find("c0000x") != std::string::npos);
    CHECK(badId.error().hint.find("c00001") != std::string::npos);  // the listed ids
    CHECK(r.rn().state == DialogueRunState::Choices);               // nothing moved
    REQUIRE(dialogue_choose_id(r.world, r.e, r.host, "c00004").ok());
    CHECK(r.rn().state == DialogueRunState::Ended);
    // Not running any more.
    auto after = dialogue_advance(r.world, r.e, r.host);
    REQUIRE_FALSE(after.ok());
    CHECK(after.error().hint.find("dialogue.start") != std::string::npos);
}

TEST_CASE("dialogue runner: start options (node, variables), and dialogue_set_variable re-evaluates the list") {
    Rig r;
    DialogueStartOptions o;
    o.node = "greeting";
    o.variables = Json::parse(R"({"gold": 50})");
    REQUIRE(dialogue_start(r.world, r.e, r.host, o).ok());
    CHECK(r.rn().variables["gold"] == 50);
    CHECK(dialogue_advance(r.world, r.e, r.host).ok());
    CHECK(dialogue_advance(r.world, r.e, r.host).ok());
    CHECK(r.view()["choices"][1]["enabled"] == true);
    REQUIRE(dialogue_set_variable(r.world, r.e, r.host, "gold", 3).ok());
    CHECK(r.view()["choices"][1]["enabled"] == false);
    // The mistakes name what is declared.
    auto unknown = dialogue_set_variable(r.world, r.e, r.host, "gld", 3);
    REQUIRE_FALSE(unknown.ok());
    CHECK(unknown.error().hint.find("gold") != std::string::npos);
    auto kind = dialogue_set_variable(r.world, r.e, r.host, "gold", "lots");
    REQUIRE_FALSE(kind.ok());
    CHECK(kind.error().message.find("number") != std::string::npos);
    DialogueStartOptions badNode;
    badNode.node = "wh0";
    auto bn = dialogue_start(r.world, r.e, r.host, badNode);
    REQUIRE_FALSE(bn.ok());
    CHECK(bn.error().hint.find("who") != std::string::npos);
    DialogueStartOptions badVar;
    badVar.variables = Json::parse(R"({"nope": 1})");
    CHECK_FALSE(dialogue_start(r.world, r.e, r.host, badVar).ok());
    CHECK(r.rn().state == DialogueRunState::Choices);  // a start that fails changes nothing
}

TEST_CASE("dialogue runner: the state round trip through the component fields resumes mid-conversation exactly") {
    Rig r;
    CHECK(dialogue_start(r.world, r.e, r.host).ok());
    CHECK(dialogue_advance(r.world, r.e, r.host).ok());
    CHECK(dialogue_advance(r.world, r.e, r.host).ok());
    CHECK(dialogue_choose(r.world, r.e, r.host, 0).ok());
    CHECK(dialogue_advance(r.world, r.e, r.host).ok());  // inside the if/else of node `who`... now on its last line
    const Json snap = dialogue_snapshot(r.world, r.e);
    CHECK(snap["format"] == "factoria.dialogue/1");
    CHECK(snap["state"] == "line");

    // A second world: copy the reflected fields (what scene.save keeps), no runtime cache.
    Rig b;
    DialogueRunner& src = r.rn();
    DialogueRunner& dst = b.rn();
    dst.file = src.file;
    dst.state = src.state;
    dst.node = src.node;
    dst.lineId = src.lineId;
    dst.cursor = src.cursor;
    dst.variables = src.variables;
    dst.visits = src.visits;
    dst.chosen = src.chosen;
    update_dialogue(b.world, b.host);  // shows the saved line again
    REQUIRE(b.last("dialogue.line") != nullptr);
    CHECK((*b.last("dialogue.line"))["resumed"] == true);
    CHECK((*b.last("dialogue.line"))["id"] == src.lineId);

    // Both go on the same way.
    for (int i = 0; i < 3; ++i) {
        REQUIRE(dialogue_advance(r.world, r.e, r.host).ok());
        REQUIRE(dialogue_advance(b.world, b.e, b.host).ok());
        CHECK(dialogue_snapshot(r.world, r.e) == dialogue_snapshot(b.world, b.e));
    }

    // dialogue_resume puts a snapshot back too, and refuses one that does not fit the file.
    Rig c;
    REQUIRE(dialogue_resume(c.world, c.e, c.host, snap).ok());
    CHECK(dialogue_snapshot(c.world, c.e) == snap);
    CHECK((*c.last("dialogue.line"))["resumed"] == true);
    Json bad = snap;
    bad["node"] = "gone";
    Rig d;
    auto res = dialogue_resume(d.world, d.e, d.host, bad);
    REQUIRE_FALSE(res.ok());
    CHECK(res.error().message.find("gone") != std::string::npos);
    CHECK(d.rn().state == DialogueRunState::Idle);
    bad = snap;
    bad["cursor"] = Json::parse("[99]");
    CHECK_FALSE(dialogue_resume(d.world, d.e, d.host, bad).ok());
    bad = snap;
    bad["format"] = "x";
    CHECK_FALSE(dialogue_resume(d.world, d.e, d.host, bad).ok());
    bad = snap;
    bad["variables"]["gold"] = "text";
    CHECK_FALSE(dialogue_resume(d.world, d.e, d.host, bad).ok());
}

TEST_CASE("dialogue runner: autostart, stop, and a changed file end the conversation") {
    Rig r;
    r.rn().autostart = true;
    update_dialogue(r.world, r.host);
    CHECK(r.rn().state == DialogueRunState::Line);
    const std::size_t n = r.events.size();
    update_dialogue(r.world, r.host);
    CHECK(r.events.size() == n);  // only once
    dialogue_stop(r.world, r.e, r.host);
    CHECK(r.rn().state == DialogueRunState::Ended);
    CHECK((*r.last("dialogue.ended"))["reason"] == "stopped");
    dialogue_stop(r.world, r.e, r.host);  // not running: nothing
    CHECK(r.events.size() == n + 1);

    CHECK(dialogue_start(r.world, r.e, r.host).ok());
    r.events.clear();
    r.rn().file = "assets/dialogue/other.dialogue";
    update_dialogue(r.world, r.host);
    CHECK(r.rn().state == DialogueRunState::Ended);
    CHECK((*r.last("dialogue.ended"))["reason"] == "stopped");
}

TEST_CASE("dialogue runner: a jump loop ends with an error after a fixed count of statements and sends only the ended "
          "event") {
    Rig r("== a\n-> b\n== b\n-> a\n");
    auto s = dialogue_start(r.world, r.e, r.host);
    REQUIRE_FALSE(s.ok());
    CHECK(s.error().message.find("10000") != std::string::npos);
    CHECK(r.rn().state == DialogueRunState::Ended);
    CHECK(r.names() == std::vector<std::string>{"dialogue.ended"});
    CHECK((*r.last("dialogue.ended"))["reason"] == "error");
}

TEST_CASE("dialogue runner: a condition that fails ends the conversation with the file and line in the error") {
    Rig r("== a\nx: hi #id:l00001\nif 1 / 0 > 1\n    x: no #id:l00002\n");
    REQUIRE(dialogue_start(r.world, r.e, r.host).ok());
    auto s = dialogue_advance(r.world, r.e, r.host);
    REQUIRE_FALSE(s.ok());
    CHECK(s.error().message.find("elder.dialogue: line 3") != std::string::npos);
    CHECK(r.rn().state == DialogueRunState::Ended);
    CHECK((*r.last("dialogue.ended"))["reason"] == "error");
}

TEST_CASE("dialogue runner: the first error of the file is the error of dialogue_start and it changes nothing") {
    Rig r("== a\nx: hi #id:l00001\n-> nowhere\n== a\n");
    auto s = dialogue_start(r.world, r.e, r.host);
    REQUIRE_FALSE(s.ok());
    CHECK(s.error().message.find("elder.dialogue:") != std::string::npos);
    CHECK(r.rn().state == DialogueRunState::Idle);
    CHECK(r.events.empty());
}

TEST_CASE("dialogue runner: no DialogueRunner and no entity are errors that teach") {
    Rig r;
    Entity plain = r.world.create("plain", "plain");
    auto s = dialogue_start(r.world, plain, r.host);
    REQUIRE_FALSE(s.ok());
    CHECK(s.error().message.find("no DialogueRunner") != std::string::npos);
    CHECK(s.error().hint.find("add_component") != std::string::npos);
    CHECK_FALSE(dialogue_start(r.world, Entity{}, r.host).ok());
}

TEST_CASE("dialogue runner: tags raise dialogue.tag events and the localizer and voice hosts are used") {
    Rig r("== a #n:1\nx: hi #id:l00001 #shake:2 #voice:vo/x.ogg\n");
    r.host.localize = [](const std::string& key, const std::string& text, const Json&) {
        return "[" + key + "] " + text;
    };
    r.host.voice = [](const std::string& stem, const std::string& id, const std::string& tag) {
        return stem + "/" + id + "/" + tag;
    };
    REQUIRE(dialogue_start(r.world, r.e, r.host).ok());
    const Json& line = *r.last("dialogue.line");
    CHECK(line["text"] == "[dialogue.elder.l00001] hi");
    CHECK(line["speaker"] == "[speaker.x] x");
    CHECK(line["voice"] == "elder/l00001/vo/x.ogg");
    CHECK(line["tags"] == Json::parse(R"({"shake":"2"})"));
    CHECK((*r.last("dialogue.tag"))["name"] == "shake");
    CHECK((*r.last("dialogue.node"))["tags"] == Json::parse(R"({"n":"1"})"));
}

namespace {

// What a scene loaded in the middle of a conversation holds: the reflected fields, no runtime cache (`rt.seen` is false).
void load_fields(const DialogueRunner& src, DialogueRunner& dst) {
    dst.file = src.file;
    dst.state = src.state;
    dst.node = src.node;
    dst.lineId = src.lineId;
    dst.cursor = src.cursor;
    dst.variables = src.variables;
    dst.visits = src.visits;
    dst.chosen = src.chosen;
}

}  // namespace

TEST_CASE("dialogue runner: an advance or a choice right after a scene load shows each line once") {
    Rig a;
    REQUIRE(dialogue_start(a.world, a.e, a.host).ok());
    SUBCASE("advance before update_dialogue") {
        Rig b;
        load_fields(a.rn(), b.rn());
        REQUIRE(dialogue_advance(b.world, b.e, b.host).ok());  // a00001 -> a00002
        const std::size_t n = b.events.size();
        CHECK((*b.last("dialogue.line"))["id"] == "a00002");
        update_dialogue(b.world, b.host);
        CHECK(b.events.size() == n);  // nothing shown a second time
    }
    SUBCASE("choose before update_dialogue") {
        REQUIRE(dialogue_advance(a.world, a.e, a.host).ok());
        REQUIRE(dialogue_advance(a.world, a.e, a.host).ok());
        REQUIRE(a.rn().state == DialogueRunState::Choices);
        Rig b;
        load_fields(a.rn(), b.rn());
        REQUIRE(dialogue_choose(b.world, b.e, b.host, 0).ok());  // Who are you? -> who
        const std::size_t n = b.events.size();
        update_dialogue(b.world, b.host);
        CHECK(b.events.size() == n);
    }
    SUBCASE("set_variable shows nothing, so the resumed line still comes with the new value") {
        Rig b;
        load_fields(a.rn(), b.rn());
        REQUIRE(dialogue_set_variable(b.world, b.e, b.host, "gold", 3).ok());
        CHECK(b.events.empty());
        update_dialogue(b.world, b.host);
        REQUIRE(b.last("dialogue.line") != nullptr);
        CHECK((*b.last("dialogue.line"))["resumed"] == true);
        CHECK((*b.last("dialogue.line"))["text"] == "Welcome, traveler. You carry 3 coins.");
    }
}

TEST_CASE("dialogue runner: a saved position the file no longer has ends the conversation with an error") {
    Rig a;
    REQUIRE(dialogue_start(a.world, a.e, a.host).ok());
    SUBCASE("update_dialogue, node gone") {
        Rig b("== other\nx: hi #id:l00001\n");
        load_fields(a.rn(), b.rn());
        update_dialogue(b.world, b.host);
        CHECK(b.rn().state == DialogueRunState::Ended);
        REQUIRE(b.last("dialogue.ended") != nullptr);
        CHECK((*b.last("dialogue.ended"))["reason"] == "error");
        CHECK((*b.last("dialogue.ended"))["message"].get<std::string>().find("greeting") != std::string::npos);
    }
    SUBCASE("update_dialogue, cursor gone") {
        Rig b;
        load_fields(a.rn(), b.rn());
        b.rn().cursor = Json::parse("[99]");
        update_dialogue(b.world, b.host);
        CHECK(b.rn().state == DialogueRunState::Ended);
        CHECK((*b.last("dialogue.ended"))["reason"] == "error");
        CHECK(b.last("dialogue.line") == nullptr);
    }
    SUBCASE("dialogue_advance, node gone") {
        Rig b("== other\nx: hi #id:l00001\n");
        load_fields(a.rn(), b.rn());
        auto res = dialogue_advance(b.world, b.e, b.host);
        REQUIRE_FALSE(res.ok());
        CHECK(b.rn().state == DialogueRunState::Ended);
        CHECK((*b.last("dialogue.ended"))["reason"] == "error");
    }
    SUBCASE("dialogue_advance, cursor gone") {
        Rig b;
        load_fields(a.rn(), b.rn());
        b.rn().cursor = Json::parse("[99]");
        REQUIRE_FALSE(dialogue_advance(b.world, b.e, b.host).ok());
        CHECK(b.rn().state == DialogueRunState::Ended);
        CHECK((*b.last("dialogue.ended"))["reason"] == "error");
    }
}

TEST_CASE("dialogue runner: resuming over a file that gained an @var gives the new variable its first value") {
    Rig a;
    REQUIRE(dialogue_start(a.world, a.e, a.host).ok());
    const Json snap = dialogue_snapshot(a.world, a.e);
    std::string grown = kElder;
    grown.replace(grown.find("@var gold = 10"), 14, "@var gold = 10\n@var extra = 5");
    Rig b(grown.c_str());
    REQUIRE(dialogue_resume(b.world, b.e, b.host, snap).ok());
    CHECK(b.rn().variables["extra"] == 5);
    CHECK(b.rn().variables["gold"] == 10);
}

TEST_CASE(
    "dialogue runner: a start that is refused changes nothing, a start over a running conversation ends it first") {
    Rig r;
    REQUIRE(dialogue_start(r.world, r.e, r.host).ok());
    REQUIRE(dialogue_advance(r.world, r.e, r.host).ok());
    const auto docBefore = r.rn().rt.doc;
    const Json varsBefore = r.rn().variables;
    const Json cursorBefore = r.rn().cursor;
    r.events.clear();
    SUBCASE("a start node the new file lacks") {
        r.text = "== other\nx: hi #id:l00001\n";
        DialogueStartOptions o;
        o.node = "greeting";
        REQUIRE_FALSE(dialogue_start(r.world, r.e, r.host, o).ok());
        CHECK(r.rn().rt.doc == docBefore);  // the document of the running conversation stays
        CHECK(r.rn().state == DialogueRunState::Line);
        CHECK(r.rn().variables == varsBefore);
        CHECK(r.rn().cursor == cursorBefore);
        CHECK(r.events.empty());
    }
    SUBCASE("a variable that is not declared") {
        DialogueStartOptions o;
        o.variables = Json::parse("{\"nope\": 1}");
        REQUIRE_FALSE(dialogue_start(r.world, r.e, r.host, o).ok());
        CHECK(r.rn().rt.doc == docBefore);
        CHECK(r.rn().state == DialogueRunState::Line);
        CHECK(r.events.empty());
    }
    SUBCASE("a start over a running conversation") {
        REQUIRE(dialogue_start(r.world, r.e, r.host).ok());
        const std::vector<std::string> names = r.names();
        REQUIRE(names.size() >= 3);
        CHECK(names[0] == "dialogue.ended");
        CHECK((*r.last("dialogue.ended"))["reason"] == "stopped");
        CHECK(names[1] == "dialogue.started");
        CHECK(r.rn().state == DialogueRunState::Line);
    }
}

TEST_CASE("dialogue runner: dialogue_view writes nothing to the component and follows dialogue_set_variable") {
    Rig a;
    REQUIRE(dialogue_start(a.world, a.e, a.host).ok());
    SUBCASE("a runner loaded from a scene: no document is cached by a view") {
        Rig b;
        load_fields(a.rn(), b.rn());
        const Json v = b.view();
        CHECK(v["state"] == "line");
        CHECK(v["line"]["id"] == "a00001");
        CHECK(b.rn().rt.doc == nullptr);
        CHECK_FALSE(b.rn().rt.seen);
    }
    SUBCASE("the listed options follow a variable change, and choose takes the same list") {
        REQUIRE(dialogue_advance(a.world, a.e, a.host).ok());
        REQUIRE(dialogue_advance(a.world, a.e, a.host).ok());
        REQUIRE(a.rn().state == DialogueRunState::Choices);
        CHECK(a.view()["choices"][1]["enabled"] == false);
        REQUIRE(dialogue_set_variable(a.world, a.e, a.host, "gold", 30).ok());
        const std::size_t listedBefore = a.rn().rt.listed.size();
        const Json v = a.view();
        CHECK(v["choices"][1]["enabled"] == true);
        CHECK_FALSE(a.rn().rt.listedValid);  // the view stored nothing
        CHECK(a.rn().rt.listed.size() == listedBefore);
        REQUIRE(dialogue_choose(a.world, a.e, a.host, 1).ok());  // Buy a drink
        CHECK(a.rn().variables["gold"] == 10);
    }
}
