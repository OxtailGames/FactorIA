// Dialogue documents (fa/scene/dialogue.h, docs/DIALOGUE.md): every statement, every error with its line, column and hint, the
// printer's round trip, line ids and the checks.
#include <doctest.h>

#include <filesystem>
#include <fstream>
#include <set>
#include <sstream>
#include <string>

#include "fa/core/fs.h"
#include "fa/scene/dialogue.h"
#include "fa_test_paths.h"

using namespace fa;

namespace {

const DialogueIssue* find_issue(const std::vector<DialogueIssue>& v, const std::string& code) {
    for (const DialogueIssue& i : v)
        if (i.code == code) return &i;
    return nullptr;
}

// Parses text that must have no syntax error.
DialogueDoc parse_ok(const std::string& text, const std::string& file = "assets/dialogue/t.dialogue") {
    DialogueParse p = parse_dialogue(text, file);
    for (const DialogueIssue& i : p.issues) INFO(dialogue_issue_text(i));
    CHECK(p.ok());
    return p.doc;
}

std::string codes(const std::vector<DialogueIssue>& v) {
    std::string out;
    for (const DialogueIssue& i : v) out += i.code + (i.severity == DialogueSeverity::Warning ? "(w) " : " ");
    return out;
}

const char* kElder = R"(// The elder.
@start greeting
@speakers elder, player
@var gold = 10
@var met = false
@var mood = "calm"

// The first node.
== greeting #mood:calm #cam:"wide shot"
elder: Welcome, traveler. You carry {gold} coins. #id:a1 #voice:assets/v.ogg
: A cold wind blows. #id:a2
* [if not $met] Who are you? #id:a3
    -> who
* [enable $gold >= 5 else "You need 5 coins."] [once] Buy a map #id:a4
    set $gold -= 5
    call give_item("map", 1)
    elder: A fine choice. #id:a5
* Goodbye #id:a6
    -> end
-> greeting

== who
elder: I am the elder. #id:b1
set $met = true
if visits("who") > 1
    elder: Again? #id:b2
elif $gold > 50
    : Rich. #id:b3
else
    : Hm. #id:b4
-> greeting
)";

}  // namespace

TEST_CASE("dialogue: the example of every statement parses into the model") {
    DialogueDoc d = parse_ok(kElder, "assets/dialogue/elder.dialogue");
    CHECK(d.stem == "elder");
    CHECK(d.start == "greeting");
    CHECK(d.speakers == std::vector<std::string>{"elder", "player"});
    REQUIRE(d.vars.size() == 3);
    CHECK(d.vars[0].initial == ExprValue::from_number(10));
    CHECK(d.vars[2].initial == ExprValue::from_text("calm"));
    CHECK(d.comments == std::vector<std::string>{"The elder."});
    REQUIRE(d.nodes.size() == 2);
    const DialogueNode& g = d.nodes[0];
    CHECK(g.comments == std::vector<std::string>{"The first node."});
    CHECK(g.line == 9);
    REQUIRE(g.tags.size() == 2);
    CHECK(g.tags[1].value == "wide shot");
    REQUIRE(g.body.size() == 4);
    CHECK(g.body[0].kind == DialogueStmtKind::Line);
    CHECK(g.body[0].speaker == "elder");
    CHECK(g.body[0].text.id == "a1");
    CHECK(g.body[0].text.explicitId);
    CHECK(g.body[0].text.text == "Welcome, traveler. You carry {gold} coins.");
    REQUIRE(g.body[0].text.tags.size() == 1);
    CHECK(g.body[0].text.tags[0].name == "voice");
    CHECK(g.body[1].speaker.empty());
    const DialogueStmt& c = g.body[2];
    REQUIRE(c.kind == DialogueStmtKind::Choices);
    REQUIRE(c.choices.size() == 3);
    CHECK(!c.choices[0].showIf.empty());
    CHECK(c.choices[0].body[0].kind == DialogueStmtKind::Jump);
    CHECK(c.choices[1].once);
    CHECK(c.choices[1].disabledReason.text == "You need 5 coins.");
    CHECK(c.choices[1].disabledReason.id == "a4_why");
    REQUIRE(c.choices[1].body.size() == 3);
    CHECK(c.choices[1].body[0].kind == DialogueStmtKind::Set);
    CHECK(c.choices[1].body[0].compound == ExprOp::Sub);
    CHECK(c.choices[1].body[1].callName == "give_item");
    CHECK(c.choices[1].body[1].callArgs.size() == 2);
    CHECK(c.choices[2].body[0].kind == DialogueStmtKind::End);
    const DialogueNode& w = d.nodes[1];
    REQUIRE(w.body.size() == 4);
    CHECK(w.body[2].kind == DialogueStmtKind::If);
    CHECK(w.body[2].branches.size() == 3);
    CHECK(w.body[2].branches[2].isElse);
    CHECK(w.endLine == 31);
    CHECK(d.find_node("who") == &w);
    CHECK(d.find_node("nope") == nullptr);
    CHECK(d.start_node() == "greeting");
    CHECK(check_dialogue(d).empty());
}

TEST_CASE("dialogue: the start node defaults") {
    CHECK(parse_ok("== a\nend\n== start\nend\n").start_node() == "start");
    CHECK(parse_ok("== a\nend\n== b\nend\n").start_node() == "a");
    CHECK(parse_ok("").start_node().empty());
}

TEST_CASE("dialogue: CRLF, a byte-order mark, blank lines and comments") {
    DialogueDoc d = parse_ok("\xEF\xBB\xBF== a\r\n\r\n// note\r\nx: hi\r\n   \r\nend\r\n");
    REQUIRE(d.nodes.size() == 1);
    CHECK(d.nodes[0].body.size() == 2);
    CHECK(d.nodes[0].body[0].text.text == "hi");
}

TEST_CASE("dialogue: a `//` inside a text stays text") {
    DialogueDoc d = parse_ok("== a\nx: see http://example.com/a\n");
    CHECK(d.nodes[0].body[0].text.text == "see http://example.com/a");
}

TEST_CASE("dialogue: escapes, tags and the words that are speakers") {
    DialogueDoc d =
        parse_ok("== a\nx: a\\nb \\# c \\\\ {{k}} #t #u:v #w:\"a \\\"b\\\"\"\nend: hi\nif: hi\n* \\[b]Bold #id:z\n");
    const DialogueStmt& s = d.nodes[0].body[0];
    CHECK(s.text.text == "a\nb # c \\ {{k}}");
    REQUIRE(s.text.tags.size() == 3);
    CHECK(s.text.tags[0].value.empty());
    CHECK(s.text.tags[1].value == "v");
    CHECK(s.text.tags[2].value == "a \"b\"");
    CHECK(d.nodes[0].body[1].speaker == "end");
    CHECK(d.nodes[0].body[2].speaker == "if");
    CHECK(d.nodes[0].body[3].choices[0].text.text == "[b]Bold");
}

TEST_CASE("dialogue: a bracket condition holding a string with a closing bracket") {
    DialogueDoc d = parse_ok("@var a = \"]\"\n== n\n* [if $a == \"]\"] ok\n");
    CHECK(d.nodes[0].body[0].choices[0].text.text == "ok");
    CHECK(!d.nodes[0].body[0].choices[0].showIf.empty());
}

TEST_CASE("dialogue: @var values and names") {
    DialogueDoc d = parse_ok("@var a = -2.5\n@var quest.stage = 1\n@var t = true\n");
    CHECK(d.vars[0].initial == ExprValue::from_number(-2.5));
    CHECK(d.vars[1].name == "quest.stage");
    CHECK(d.vars[2].initial == ExprValue::from_bool(true));
    CHECK(find_issue(parse_dialogue("@var and = 1\n").issues, "bad-directive"));
    CHECK(find_issue(parse_dialogue("@var a = $b + 1\n").issues, "bad-directive"));
    CHECK(find_issue(parse_dialogue("@var a = 1\n@var a = 2\n").issues, "duplicate-variable"));
}

TEST_CASE("dialogue: errors carry line, column and a fix") {
    SUBCASE("a tab") {
        DialogueParse p = parse_dialogue("== a\n\tx: hi\n", "f.dialogue");
        const DialogueIssue* i = find_issue(p.issues, "bad-indent");
        REQUIRE(i);
        CHECK(i->line == 2);
        CHECK(i->column == 1);
        CHECK(i->file == "f.dialogue");
        CHECK(!i->hint.empty());
        CHECK(dialogue_issue_text(*i).find("f.dialogue: line 2, column 1: ") == 0);
    }
    SUBCASE("unknown statement with did you mean") {
        DialogueParse p = parse_dialogue("== a\nsett $x = 1\n");
        const DialogueIssue* i = find_issue(p.issues, "unknown-statement");
        REQUIRE(i);
        CHECK(i->line == 2);
        CHECK(i->hint.find("'set'") != std::string::npos);
    }
    SUBCASE("unknown directive") {
        DialogueParse p = parse_dialogue("@spekers a\n");
        const DialogueIssue* i = find_issue(p.issues, "unknown-directive");
        REQUIRE(i);
        CHECK(i->hint.find("'speakers'") != std::string::npos);
    }
    SUBCASE("an expression error points inside the line") {
        DialogueParse p = parse_dialogue("== a\nif $x +\n    end\n");
        const DialogueIssue* i = find_issue(p.issues, "bad-expression");
        REQUIRE(i);
        CHECK(i->line == 2);
        CHECK(i->column > 3);
        DialogueParse q = parse_dialogue("== a\nset $x = flor(2)\n");
        const DialogueIssue* j = find_issue(q.issues, "bad-expression");
        REQUIRE(j);
        CHECK(j->column == 10);
        CHECK(j->hint.find("floor") != std::string::npos);
    }
    SUBCASE("columns count characters, not bytes") {
        DialogueParse p = parse_dialogue("== a\n* [if $\xC3\xA9 +] x\n");
        const DialogueIssue* i = find_issue(p.issues, "bad-expression");
        REQUIRE(i);
        CHECK(i->line == 2);
    }
    SUBCASE("a stray hash and a bad escape") {
        CHECK(find_issue(parse_dialogue("== a\nx: item#3\n").issues, "bad-tag"));
        DialogueParse p = parse_dialogue("== a\nx: a \\q\n");
        const DialogueIssue* i = find_issue(p.issues, "bad-escape");
        REQUIRE(i);
        CHECK(i->column == 6);
    }
    SUBCASE("nodes") {
        CHECK(find_issue(parse_dialogue("== a\n== a\n").issues, "duplicate-node"));
        CHECK(find_issue(parse_dialogue("== end\n").issues, "bad-node-name"));
        CHECK(find_issue(parse_dialogue("== a-b\n").issues, "bad-node-name"));
        CHECK(find_issue(parse_dialogue("x: hi\n").issues, "statement-outside-node"));
        CHECK(find_issue(parse_dialogue("== a\n@var x = 1\n").issues, "directive-after-node"));
    }
    SUBCASE("indentation") {
        CHECK(find_issue(parse_dialogue("== a\n  x: hi\n").issues, "bad-indent"));
        CHECK(find_issue(parse_dialogue("== a\nif true\n    x: a\n  x: b\n").issues, "bad-indent"));
        CHECK(find_issue(parse_dialogue("== a\nif true\nx: a\n").issues, "empty-block"));
        CHECK(find_issue(parse_dialogue("== a\nelse\n    x: a\n").issues, "orphan-branch"));
    }
    SUBCASE("choices") {
        CHECK(find_issue(parse_dialogue("== a\n* [whn $x] t\n").issues, "unknown-condition"));
        CHECK(find_issue(parse_dialogue("== a\n* [once] [once] t\n").issues, "duplicate-condition"));
        CHECK(find_issue(parse_dialogue("== a\n* [if $x t\n").issues, "bad-choice"));
        CHECK(find_issue(parse_dialogue("== a\n* [enable $x else nope] t\n").issues, "bad-choice"));
        CHECK(find_issue(parse_dialogue("== a\n* \n").issues, "empty-text"));
        std::string many = "== a\n";
        for (int i = 0; i < 17; ++i) many += "* o" + std::to_string(i) + "\n";
        CHECK(find_issue(parse_dialogue(many).issues, "too-many-choices"));
    }
    SUBCASE("set, call, jump, tags") {
        CHECK(find_issue(parse_dialogue("== a\nset x = 1\n").issues, "bad-set"));
        CHECK(find_issue(parse_dialogue("== a\nset $x 1\n").issues, "bad-set"));
        CHECK(find_issue(parse_dialogue("== a\ncall f(1,\n").issues, "bad-call"));
        CHECK(find_issue(parse_dialogue("== a\ncall f(1, , 2)\n").issues, "bad-expression"));
        CHECK(find_issue(parse_dialogue("== a\ncall f(1,2,3,4,5,6,7,8,9)\n").issues, "too-many-arguments"));
        CHECK(find_issue(parse_dialogue("== a\n->\n").issues, "bad-jump"));
        CHECK(find_issue(parse_dialogue("== a\nx: hi #id:a #id:b\n").issues, "bad-id"));
        CHECK(find_issue(parse_dialogue("== a\nx: hi #id\n").issues, "bad-id"));
        CHECK(find_issue(parse_dialogue("== a\nx: hi #t:\"open\n").issues, "bad-tag"));
        CHECK(find_issue(parse_dialogue("== a\nx: hi #t trailing\n").issues, "bad-tag"));
        CHECK(find_issue(parse_dialogue("== a\nx: {oops\n").issues, "bad-placeholder"));
    }
    SUBCASE("limits") {
        CHECK(find_issue(parse_dialogue("== a\nx: " + std::string(4001, 'a') + "\n").issues, "text-too-long"));
        std::string deep = "== a\n";
        for (int i = 0; i < 18; ++i) deep += std::string(std::size_t(i) * 4, ' ') + "if true\n";
        deep += std::string(18 * 4, ' ') + "end\n";
        CHECK(find_issue(parse_dialogue(deep).issues, "too-deep"));
        CHECK(find_issue(parse_dialogue(std::string(kDialogueMaxFileBytes + 1, ' ')).issues, "file-too-big"));
        CHECK(find_issue(parse_dialogue("== a\nx: \xFF\n").issues, "bad-utf8"));
    }
    SUBCASE("every problem is listed, and the nodes it understood are kept") {
        DialogueParse p = parse_dialogue("== a\nbad line\nx: ok\nset y\n== b\nend\n");
        CHECK(p.issues.size() >= 2);
        CHECK(p.doc.nodes.size() == 2);
        CHECK(p.doc.nodes[0].body.size() == 1);
    }
}

TEST_CASE("dialogue: print and parse again give the same document") {
    DialogueParse p = parse_dialogue(kElder, "elder.dialogue");
    REQUIRE(p.ok());
    const std::string printed = print_dialogue(p.doc);
    DialogueParse q = parse_dialogue(printed, "elder.dialogue");
    for (const DialogueIssue& i : q.issues) INFO(dialogue_issue_text(i));
    REQUIRE(q.ok());
    CHECK(print_dialogue(q.doc) == printed);
    CHECK(q.doc.comments == p.doc.comments);
    CHECK(q.doc.nodes[0].comments == p.doc.nodes[0].comments);
    CHECK(q.doc.nodes[0].tags.size() == 2);
    CHECK(printed.find("== greeting #mood:calm #cam:\"wide shot\"") != std::string::npos);
    CHECK(printed.find("    set $gold -= 5") != std::string::npos);
    CHECK(printed.find("* [enable $gold >= 5 else \"You need 5 coins.\"] [once] Buy a map #id:a4") !=
          std::string::npos);
    CHECK(printed.find("\n\n// The first node.\n== greeting") != std::string::npos);
}

TEST_CASE("dialogue: the printer escapes what would read back differently") {
    DialogueDoc d =
        parse_ok("== a\nx: a\\nb \\# \\\\ q #t:\"a b\"\n* \\[b]x #id:q\n* [if true] [once] y\n    -> end\n");
    const std::string printed = print_dialogue(d);
    DialogueDoc e = parse_ok(printed);
    CHECK(print_dialogue(e) == printed);
    CHECK(e.nodes[0].body[0].text.text == "a\nb # \\ q");
    CHECK(e.nodes[0].body[1].choices[0].text.text == "[b]x");
    CHECK(print_dialogue(parse_ok("// only a comment\n")) == "// only a comment\n");
    CHECK(print_dialogue(parse_ok("// top\n\n// node\n== a\nend\n")) == "// top\n\n// node\n== a\nend\n");
}

TEST_CASE("dialogue: provisional ids and the ids of the tools") {
    DialogueDoc d = parse_ok("== a\nx: one\n* two\n    y: three\n    * four\n== b\nx: five #id:b_1\n");
    CHECK(d.nodes[0].body[0].text.id == "a_1");
    CHECK(d.nodes[0].body[1].choices[0].text.id == "a_2");
    CHECK(d.nodes[0].body[1].choices[0].body[0].text.id == "a_3");
    CHECK(d.nodes[0].body[1].choices[0].body[1].choices[0].text.id == "a_4");
    CHECK(d.nodes[0].body[0].text.explicitId == false);
    // A provisional id is never a duplicate of a written one.
    DialogueDoc e = parse_ok("== a\nx: one #id:a_2\nx: two\n");
    CHECK(!find_issue(check_dialogue(e), "duplicate-id"));
    CHECK(find_issue(check_dialogue(e), "missing-id"));
}

TEST_CASE("dialogue: assign_dialogue_ids is deterministic, keeps written ids and avoids collisions") {
    const std::string text = "== a\nx: hello\nx: hello\n* [enable $g else \"no\"] pick\n    y: z #id:keep\n    end\n";
    DialogueDoc d = parse_ok("@var g = true\n" + text, "assets/dialogue/e.dialogue");
    DialogueDoc d2 = parse_ok("@var g = true\n" + text, "assets/dialogue/e.dialogue");
    CHECK(assign_dialogue_ids(d) == 3);
    CHECK(assign_dialogue_ids(d2) == 3);
    CHECK(assign_dialogue_ids(d) == 0);
    CHECK(print_dialogue(d) == print_dialogue(d2));
    std::set<std::string> ids;
    for (const DialogueTextRef& r : dialogue_texts(d)) {
        CHECK(r.explicitId);
        if (r.kind != "reason") CHECK(ids.insert(r.id).second);
        if (r.kind == "line" && r.text == "hello") CHECK(r.id.size() == 6);
    }
    CHECK(ids.count("keep") == 1);
    CHECK(check_dialogue(d).empty());
    // The same text twice gets two ids (the second hashes `NUL 2` too).
    const auto& body = d.nodes[0].body;
    CHECK(body[0].text.id != body[1].text.id);
    // The hash is of stem, node, speaker and text: another stem, another id.
    DialogueDoc d3 = parse_ok("@var g = true\n" + text, "assets/dialogue/other.dialogue");
    assign_dialogue_ids(d3);
    CHECK(d3.nodes[0].body[0].text.id != body[0].text.id);
    // The reason follows its choice.
    const auto& pick = d.nodes[0].body[2].choices[0];
    CHECK(pick.disabledReason.id == pick.text.id + "_why");
    // An id that is written is not changed when the text is.
    d.nodes[0].body[0].text.text = "edited";
    CHECK(assign_dialogue_ids(d) == 0);
}

TEST_CASE("dialogue: the ids are pinned (FNV-1a 64 of stem NUL node NUL speaker NUL text, top 6 hex digits)") {
    DialogueDoc d = parse_ok("== a\nnpc: hello\nnpc: hello\n* pick\n    end\n", "assets/dialogue/e.dialogue");
    CHECK(assign_dialogue_ids(d) == 3);
    CHECK(d.nodes[0].body[0].text.id == "321083");             // "e\0a\0npc\0hello"
    CHECK(d.nodes[0].body[1].text.id == "970e12");             // the same plus "\0" "2"
    CHECK(d.nodes[0].body[2].choices[0].text.id == "079169");  // "e\0a\0\0pick": a choice has no speaker
}

TEST_CASE("dialogue: texts and ids follow the file order, options before their bodies") {
    DialogueDoc d = parse_ok("== a\n* one\n    x: in one\n* two\n    x: in two\nx: last\n");
    const auto refs = dialogue_texts(d);
    REQUIRE(refs.size() == 5);
    for (std::size_t i = 1; i < refs.size(); ++i) CHECK(refs[i - 1].line <= refs[i].line);
    CHECK(refs[0].text == "one");
    CHECK(refs[1].text == "in one");
    CHECK(refs[2].text == "two");
    // The later of two equal explicit ids is the one that is named as the copy.
    DialogueDoc e = parse_ok("== a\n* one #id:dup\n    x: in #id:dup\n* two #id:dup\n");
    const auto issues = check_dialogue(e);
    const DialogueIssue* dup = find_issue(issues, "duplicate-id");
    REQUIRE(dup);
    CHECK(dup->message.find("line 2") != std::string::npos);
}

TEST_CASE("dialogue: a hostile line stops at 200 problems") {
    std::string hostile = "== a\nx: ";
    for (int i = 0; i < 300000; ++i) hostile += "\\q";
    hostile += "\nend\n";
    const DialogueParse p = parse_dialogue(hostile, "t.dialogue");
    std::string tabs(300000, '\t');
    const DialogueParse q = parse_dialogue(tabs + "x: hi\n", "t.dialogue");
    CHECK(!p.ok());
    CHECK(p.issues.size() <= 201);
    REQUIRE(!p.issues.empty());
    CHECK(p.issues.back().code == "too-many-errors");
    CHECK(!p.issues.back().hint.empty());
    CHECK(q.issues.size() <= 201);
    CHECK(q.issues.back().code == "too-many-errors");
}

TEST_CASE("dialogue: issues come in file order, and check issues point at the token") {
    const DialogueParse p = parse_dialogue("== a\nx: ok\n\tx: tab\nx: b\\q\n", "t.dialogue");
    for (std::size_t i = 1; i < p.issues.size(); ++i) CHECK(p.issues[i - 1].line <= p.issues[i].line);
    DialogueParse q =
        parse_dialogue("@start nowhere\n@var n = 1\n== a\nset $n = $zzz + 1\nif $n\n    -> gone\nend\n", "t.dialogue");
    REQUIRE(q.ok());
    const auto issues = check_dialogue(q.doc);
    const DialogueIssue* start = find_issue(issues, "missing-target");
    REQUIRE(start);
    CHECK(start->line == 1);
    CHECK(start->column == 8);
    CHECK(start->length == 7);
    const DialogueIssue* var = find_issue(issues, "unknown-variable");
    REQUIRE(var);
    CHECK(var->line == 4);
    CHECK(var->column == 10);
    CHECK(var->length == 4);
    bool jump = false;
    for (const DialogueIssue& i : issues)
        if (i.code == "missing-target" && i.line == 6) {
            jump = true;
            CHECK(i.column == 8);
            CHECK(i.length == 4);
        }
    CHECK(jump);
}

TEST_CASE("dialogue: the reason of [enable] follows the escape rule, and $else is a variable") {
    const DialogueParse p =
        parse_dialogue("@var g = true\n== a\n* [enable $g else \"a\\q\"] pick\n    end\n", "t.dialogue");
    CHECK(find_issue(p.issues, "bad-escape"));
    DialogueDoc d = parse_ok("@var else = true\n== a\n* [enable $else else \"a\\\"b\\\\\"] pick\n    end\n");
    CHECK(d.nodes[0].body[0].choices[0].disabledReason.text == "a\"b\\");
    CHECK(!d.nodes[0].body[0].choices[0].enableIf.empty());
}

TEST_CASE("dialogue: keys, reasons and voice paths") {
    CHECK(dialogue_text_key("elder", "a1f3c9") == "dialogue.elder.a1f3c9");
    CHECK(dialogue_reason_id("a4") == "a4_why");
    CHECK(dialogue_voice_base("es", "elder", "a1") == "assets/voice/es/elder/a1");
    DialogueDoc d = parse_ok(kElder, "assets/dialogue/elder.dialogue");
    const auto texts = dialogue_texts(d);
    CHECK(texts.size() == 11);  // 7 lines, 3 choices, 1 reason
}

TEST_CASE("dialogue: check finds what needs the whole document") {
    auto check = [](const std::string& text, DialogueCheckOptions o = {}) {
        DialogueParse p = parse_dialogue(text, "t.dialogue");
        for (const DialogueIssue& i : p.issues) INFO(dialogue_issue_text(i));
        CHECK(p.ok());
        return check_dialogue(p.doc, o);
    };
    SUBCASE("missing target with did you mean") {
        auto v = check("== hub\n-> hup\n");
        const DialogueIssue* i = find_issue(v, "missing-target");
        REQUIRE(i);
        CHECK(i->line == 2);
        CHECK(i->severity == DialogueSeverity::Error);
        CHECK(i->hint.find("'hub'") != std::string::npos);
        CHECK(find_issue(check("@start nope\n== a\nend\n"), "missing-target"));
        CHECK(find_issue(check("== a\nif visits(\"b\") > 0\n    end\nend\n"), "missing-target"));
    }
    SUBCASE("unreachable nodes and dead ends") {
        auto v = check("== a\nx: hi\n== b\nend\n");
        const DialogueIssue* u = find_issue(v, "unreachable-node");
        REQUIRE(u);
        CHECK(u->line == 3);
        CHECK(u->severity == DialogueSeverity::Warning);
        const DialogueIssue* e = find_issue(v, "dead-end");
        REQUIRE(e);
        CHECK(e->line == 2);
        CHECK(codes(check("== a\n-> b\n== b\nend\n")).find("unreachable") == std::string::npos);
        CHECK(!find_issue(check("== a\nif true\n    end\nelse\n    -> a\n"), "dead-end"));
        CHECK(find_issue(check("== a\nif true\n    end\n"), "dead-end"));
        CHECK(!find_issue(check("== a\n* x\n    end\n* y\n    -> a\n"), "dead-end"));
        CHECK(find_issue(check("== a\n* x\n    end\n* y\n    x: z\n"), "dead-end"));
    }
    SUBCASE("variables") {
        auto v = check("@var gold = 1\n== a\nif $gld > 0\n    set $gol = 1\nend\n");
        CHECK(find_issue(v, "unknown-variable"));
        int n = 0;
        for (const DialogueIssue& i : v) n += i.code == "unknown-variable";
        CHECK(n == 2);
        CHECK(find_issue(v, "unknown-variable")->hint.find("'gold'") != std::string::npos);
        CHECK(find_issue(check("== a\nx: you have {gold}\nend\n"), "unknown-placeholder"));
        CHECK(!find_issue(check("== a\nx: {{gold}}\nend\n"), "unknown-placeholder"));
        CHECK(!find_issue(check("@var gold = 1\n== a\nx: {gold:number:1}\nend\n"), "unknown-placeholder"));
    }
    SUBCASE("unknown names point at their own token") {
        // `set $gol`: the column of the `$`, not of the statement.
        auto v = check("@var gold = 1\n== a\nset $gol = 1\nend\n");
        const DialogueIssue* set = find_issue(v, "unknown-variable");
        REQUIRE(set);
        CHECK(set->line == 3);
        CHECK(set->column == 5);
        CHECK(set->length == 4);
        // `{gold}` in a line: the column of the `{`; an escape before it counts as the two characters written.
        auto p = check("== a\nx: you have {gold}\nend\n");
        const DialogueIssue* ph = find_issue(p, "unknown-placeholder");
        REQUIRE(ph);
        CHECK(ph->line == 2);
        CHECK(ph->column == 13);
        CHECK(ph->length == 6);
        auto esc = check("== a\nx: a\\nb {gold}\nend\n");
        const DialogueIssue* eph = find_issue(esc, "unknown-placeholder");
        REQUIRE(eph);
        CHECK(eph->column == 9);
        // The reason of a disabled choice: the column is inside its quotes.
        auto r = check("== a\n* go [enable false else \"need {gold}\"]\n    end\nend\n");
        const DialogueIssue* rph = find_issue(r, "unknown-placeholder");
        REQUIRE(rph);
        CHECK(rph->line == 2);
        CHECK(rph->column == 31);
    }
    SUBCASE("kinds") {
        CHECK(find_issue(check("@var n = 1\n== a\nset $n = \"many\"\nend\n"), "type-mismatch"));
        CHECK(find_issue(check("@var n = 1\n== a\nset $n += \"x\"\nend\n"), "type-mismatch"));
        CHECK(find_issue(check("@var t = \"a\"\n== a\nset $t -= 1\nend\n"), "type-mismatch"));
        CHECK(find_issue(check("@var b = true\n== a\nset $b += true\nend\n"), "type-mismatch"));
        CHECK(!find_issue(check("@var t = \"a\"\n== a\nset $t += \"b\"\nend\n"), "type-mismatch"));
        CHECK(!find_issue(check("@var n = 1\n== a\nset $n *= 2 + 3\nend\n"), "type-mismatch"));
        CHECK(find_issue(check("@var n = 1\n== a\nif $n\n    end\nend\n"), "bad-condition"));
    }
    SUBCASE("speakers and calls") {
        auto v = check("@speakers elder, player\n== a\nelde: hi\nend\n");
        const DialogueIssue* i = find_issue(v, "unknown-speaker");
        REQUIRE(i);
        CHECK(i->hint.find("'elder'") != std::string::npos);
        DialogueCheckOptions o;
        o.knownSpeakers = {"guard"};
        CHECK(!find_issue(check("@speakers elder\n== a\nguard: hi\nend\n", o), "unknown-speaker"));
        CHECK(!find_issue(check("== a\nanyone: hi\nend\n"), "unknown-speaker"));
        DialogueCheckOptions c;
        c.knownCalls = {"give_item"};
        CHECK(find_issue(check("== a\ncall giv_item()\nend\n", c), "unknown-call"));
        CHECK(!find_issue(check("== a\ncall give_item(1)\nend\n", c), "unknown-call"));
        CHECK(!find_issue(check("== a\ncall whatever()\nend\n"), "unknown-call"));
    }
    SUBCASE("ids") {
        auto v = check("== a\nx: one #id:q\nx: two #id:q\nend\n");
        const DialogueIssue* i = find_issue(v, "duplicate-id");
        REQUIRE(i);
        CHECK(i->line == 3);
        CHECK(i->message.find("line 2") != std::string::npos);
        auto w = check("== a\nx: one\nend\n");
        const DialogueIssue* m = find_issue(w, "missing-id");
        REQUIRE(m);
        CHECK(m->severity == DialogueSeverity::Warning);
        CHECK(m->hint.find("fix_ids") != std::string::npos);
    }
    SUBCASE("a choice list nothing can show") {
        CHECK(find_issue(check("== a\n* [if false] x\n* [if not true] y\n"), "no-listable-choice"));
        CHECK(!find_issue(check("== a\n* [if false] x\n* y\n"), "no-listable-choice"));
    }
    SUBCASE("a file name that is no stem") {
        DialogueParse p = parse_dialogue("== a\nend\n", "assets/dialogue/a.b.dialogue");
        CHECK(find_issue(check_dialogue(p.doc), "bad-stem"));
        CHECK(!find_issue(check_dialogue(parse_dialogue("== a\nend\n", "assets/dialogue/a-b_1.dialogue").doc),
                          "bad-stem"));
    }
    SUBCASE("issues come in file order") {
        auto v = check("== a\n-> x\nx: hi\n-> y\n");
        for (std::size_t i = 1; i < v.size(); ++i) CHECK(v[i - 1].line <= v[i].line);
    }
}

TEST_CASE("dialogue: the code blocks marked dialogue in docs/DIALOGUE.md parse and check clean") {
    std::ifstream in(std::filesystem::path(FA_REPO_ROOT) / "docs" / "DIALOGUE.md", std::ios::binary);
    REQUIRE(in.good());
    std::stringstream ss;
    ss << in.rdbuf();
    std::string md = ss.str();
    std::erase(md, '\r');  // a Windows checkout has CRLF line ends
    int blocks = 0;
    for (std::size_t at = md.find("```dialogue\n"); at != std::string::npos; at = md.find("```dialogue\n", at + 1)) {
        const std::size_t from = at + 12;
        const std::size_t to = md.find("```", from);
        REQUIRE(to != std::string::npos);
        DialogueParse p = parse_dialogue(md.substr(from, to - from), "assets/dialogue/elder.dialogue");
        std::vector<DialogueIssue> all = p.issues;
        for (const DialogueIssue& i : check_dialogue(p.doc)) all.push_back(i);
        for (const DialogueIssue& i : all) INFO(dialogue_issue_text(i));
        CHECK(all.empty());
        ++blocks;
    }
    CHECK(blocks >= 1);
}

TEST_CASE("dialogue: load_dialogue reads, caches and reports") {
    const std::filesystem::path dir = std::filesystem::temp_directory_path() / "fa_test_dialogue";
    std::filesystem::create_directories(dir);
    const std::string path = (dir / "load.dialogue").generic_string();
    clear_dialogue_cache();
    {
        std::ofstream(path, std::ios::binary) << "== a\nx: hi #id:q\nend\n";
    }
    auto a = load_dialogue(path);
    REQUIRE(a);
    CHECK((*a)->stem == "load");
    CHECK((*a)->mtime > 0);
    auto b = load_dialogue(path);
    REQUIRE(b);
    CHECK(a->get() == b->get());  // two unchanged loads share one document
    std::vector<DialogueIssue> issues;
    auto c = load_dialogue(path, &issues);
    REQUIRE(c);
    CHECK(issues.empty());
    {
        std::ofstream(path, std::ios::binary) << "== a\nx: hi #id:q\n-> nowhere\n";
    }
    std::vector<DialogueIssue> issues2;
    auto d = load_dialogue(path, &issues2);
    REQUIRE(d);  // a missing target does not fail a load: the checker reports it
    CHECK(find_issue(issues2, "missing-target"));
    {
        std::ofstream(path, std::ios::binary) << "== a\nbad line here\n";
    }
    auto e = load_dialogue(path);
    CHECK(!e);
    if (!e) CHECK(e.error().message.find("line 2") != std::string::npos);
    CHECK(!load_dialogue((dir / "missing.dialogue").generic_string()));
    clear_dialogue_cache();
    std::filesystem::remove_all(dir);
}
