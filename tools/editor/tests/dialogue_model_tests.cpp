// The Dialogue panel's logic with no window: the buffer of a `.dialogue` file, parsed again after edits (counted in frames), its issues
// as line and column marks, the nodes with their line ranges, the colour spans of a line, the mark and line ends a save keeps, and what
// happens when the file changes on disk (dialogue_model.h).
#include <string>

#include "dialogue_model.h"
#include "doctest.h"

using namespace fa;
using namespace fa::editor;

namespace {

const char* kSample = "// The elder.\n"
                      "@start greeting\n"
                      "@speakers elder, player\n"
                      "@var gold = 10\n"
                      "\n"
                      "== greeting #mood:calm\n"
                      "elder: Hello {gold} coins. #id:a1f3c9\n"
                      "* [if $gold > 5] Buy a map #id:b2b2b2\n"
                      "    -> shop\n"
                      "* Goodbye #id:b3b3b3\n"
                      "    -> end\n"
                      "\n"
                      "== shop\n"
                      "elder: Nice. #id:c3c3c3\n"
                      "-> greeting\n";

std::string replace_first(std::string text, const std::string& from, const std::string& to) {
    const std::size_t at = text.find(from);
    REQUIRE(at != std::string::npos);
    return text.replace(at, from.size(), to);
}

std::string with_crlf(const std::string& text) {
    std::string out;
    for (char c : text) {
        if (c == '\n') out += '\r';
        out += c;
    }
    return out;
}

bool has_kind(const std::vector<DialogueSpan>& spans, DialogueSpanKind kind, std::string_view line,
              std::string_view text) {
    for (const DialogueSpan& s : spans)
        if (s.kind == kind && line.substr(std::size_t(s.begin), std::size_t(s.end - s.begin)) == text) return true;
    return false;
}

}  // namespace

TEST_CASE("dialogue model: a clean file has no issues and its nodes know their lines") {
    DialogueModel m;
    m.open("assets/dialogue/elder.dialogue", kSample);
    CHECK(m.is_open());
    CHECK(m.stem() == "elder");
    CHECK(m.errors() == 0);
    CHECK(m.warnings() == 0);
    CHECK_FALSE(m.dirty());
    REQUIRE(m.doc().nodes.size() == 2);
    CHECK(m.doc().nodes[0].name == "greeting");
    CHECK(m.doc().nodes[0].line == 6);
    CHECK(m.doc().nodes[0].endLine >= 11);
    CHECK(m.doc().nodes[1].name == "shop");
    CHECK(m.doc().nodes[1].line == 13);
    CHECK(m.line_count() == 16);  // 15 lines and the empty one after the last line end
    REQUIRE(m.node_at_line(9) != nullptr);
    CHECK(m.node_at_line(9)->name == "greeting");
    REQUIRE(m.node_at_line(14) != nullptr);
    CHECK(m.node_at_line(14)->name == "shop");
    CHECK(m.node_at_line(2) == nullptr);  // the directives come before the first node
}

TEST_CASE("dialogue model: an edit is parsed again after the quiet frames, not before") {
    DialogueModel m;
    m.open("assets/dialogue/elder.dialogue", kSample);
    const int parses = m.parse_count();
    m.text_ref() = replace_first(m.text(), "-> shop", "-> shpo");
    m.edited();
    CHECK(m.dirty());
    CHECK(m.stale());
    for (int i = 0; i < DialogueModel::kReparseIdleTicks - 1; ++i) m.tick();
    CHECK(m.parse_count() == parses);  // still typing
    CHECK(m.errors() == 0);            // the marks are those of the last parse
    m.tick();
    CHECK(m.parse_count() == parses + 1);
    CHECK_FALSE(m.stale());
    CHECK(m.errors() == 1);
    // another edit before the count ends starts the count again
    m.text_ref() += "\n";
    m.edited();
    for (int i = 0; i < DialogueModel::kReparseIdleTicks - 1; ++i) m.tick();
    m.text_ref() += "\n";
    m.edited();
    for (int i = 0; i < DialogueModel::kReparseIdleTicks - 1; ++i) m.tick();
    CHECK(m.stale());
    m.flush();
    CHECK_FALSE(m.stale());
}

TEST_CASE("dialogue model: an issue is a mark on its line and column") {
    DialogueModel m;
    m.open("assets/dialogue/elder.dialogue", kSample);
    m.set_text(replace_first(m.text(), "-> shop", "-> shpo"));
    REQUIRE(m.errors() == 1);
    const DialogueIssue* bad = nullptr;
    for (const DialogueIssue& i : m.issues())
        if (i.severity == DialogueSeverity::Error) bad = &i;
    REQUIRE(bad != nullptr);
    CHECK(bad->line == 9);
    CHECK(bad->column == 8);  // `    -> shpo`: the name starts at the 8th character
    CHECK(bad->message.find("shpo") != std::string::npos);
    CHECK_FALSE(bad->hint.empty());
    CHECK(m.issues_on_line(9).size() == 1);
    CHECK(m.issues_on_line(2).empty());
    // the byte offset of the mark, and the way back
    const int at = m.offset_of(bad->line, bad->column);
    CHECK(m.text().substr(std::size_t(at), 4) == "shpo");
    int line = 0, column = 0;
    m.position_of(at, &line, &column);
    CHECK(line == 9);
    CHECK(column == 8);
    int errors = 0, warnings = 0;
    m.issue_counts(13, 15, &errors, &warnings);
    CHECK(errors == 0);
    m.issue_counts(6, 11, &errors, &warnings);
    CHECK(errors == 1);
    // the same per node, counted once per parse: the error is in the first node
    REQUIRE(m.doc().nodes.size() == 2);
    m.node_counts(0, &errors, &warnings);
    CHECK(errors == 1);
    m.node_counts(1, &errors, &warnings);
    CHECK(errors == 0);
    m.node_counts(7, &errors, &warnings);  // past the end: nothing
    CHECK(errors == 0);
    CHECK(warnings == 0);
}

TEST_CASE("dialogue model: texts without an id are warnings that fix_ids answers") {
    DialogueModel m;
    m.open("assets/dialogue/elder.dialogue", kSample);
    m.set_text(replace_first(m.text(), "Nice. #id:c3c3c3", "Nice."));
    CHECK(m.errors() == 0);
    CHECK(m.missing_ids() == 1);
    CHECK(m.warnings() >= 1);
}

TEST_CASE("dialogue model: columns count characters, not bytes") {
    DialogueModel m;
    m.open("a.dialogue", "== n\nelder: caf\xC3\xA9 bad\n");
    // line 2 is `elder: café bad`: the 'b' of bad is the 13th character and the 14th byte
    CHECK(m.offset_of(2, 13) == m.offset_of(2, 1) + 13);
    int line = 0, column = 0;
    m.position_of(m.offset_of(2, 13), &line, &column);
    CHECK(line == 2);
    CHECK(column == 13);
    CHECK(dialogue_column_to_byte("caf\xC3\xA9x", 5) == 5);
    CHECK(dialogue_column_to_byte("ab", 99) == 2);
}

TEST_CASE("dialogue model: the colour spans of a line") {
    auto kinds = [](std::string_view line) {
        std::vector<DialogueSpan> s = dialogue_highlight_line(line);
        // contiguous from the first byte to the last
        if (!s.empty()) {
            CHECK(s.front().begin == 0);
            CHECK(s.back().end == int(line.size()));
            for (std::size_t i = 1; i < s.size(); ++i) CHECK(s[i].begin == s[i - 1].end);
        }
        return s;
    };
    CHECK(kinds("").empty());
    CHECK(kinds("   ").empty());

    std::string l = "// a comment";
    CHECK(has_kind(kinds(l), DialogueSpanKind::Comment, l, l));

    l = "@var gold = 10";
    auto s = kinds(l);
    CHECK(has_kind(s, DialogueSpanKind::Directive, l, "@var"));
    CHECK(has_kind(s, DialogueSpanKind::Variable, l, "gold"));
    CHECK(has_kind(s, DialogueSpanKind::Number, l, "10"));

    l = "== greeting #mood:calm";
    s = kinds(l);
    CHECK(has_kind(s, DialogueSpanKind::NodeMark, l, "=="));
    CHECK(has_kind(s, DialogueSpanKind::NodeName, l, "greeting"));
    CHECK(has_kind(s, DialogueSpanKind::Tag, l, "#mood:calm"));

    l = "elder: Hello {gold} \\# coins. #id:a1f3c9 #voice:\"a b\"";
    s = kinds(l);
    CHECK(has_kind(s, DialogueSpanKind::Speaker, l, "elder:"));
    CHECK(has_kind(s, DialogueSpanKind::Placeholder, l, "{gold}"));
    CHECK(has_kind(s, DialogueSpanKind::Escape, l, "\\#"));
    CHECK(has_kind(s, DialogueSpanKind::Tag, l, "#id:a1f3c9"));
    CHECK(has_kind(s, DialogueSpanKind::Tag, l, "#voice:\"a b\""));

    l = ": A cold wind.";
    CHECK(has_kind(kinds(l), DialogueSpanKind::Speaker, l, ":"));

    l = "* [if $gold > 5 and not $met] [enable visits(\"who\") >= 1 else \"No.\"] [once] Buy #id:x";
    s = kinds(l);
    CHECK(has_kind(s, DialogueSpanKind::ChoiceMark, l, "*"));
    CHECK(has_kind(s, DialogueSpanKind::Keyword, l, "if"));
    CHECK(has_kind(s, DialogueSpanKind::Variable, l, "$gold"));
    CHECK(has_kind(s, DialogueSpanKind::Keyword, l, "and"));
    CHECK(has_kind(s, DialogueSpanKind::Function, l, "visits"));
    CHECK(has_kind(s, DialogueSpanKind::String, l, "\"who\""));
    CHECK(has_kind(s, DialogueSpanKind::String, l, "\"No.\""));
    CHECK(has_kind(s, DialogueSpanKind::Keyword, l, "once"));
    CHECK(has_kind(s, DialogueSpanKind::Tag, l, "#id:x"));

    l = "    -> shop";
    s = kinds(l);
    CHECK(has_kind(s, DialogueSpanKind::Jump, l, "->"));
    CHECK(has_kind(s, DialogueSpanKind::NodeName, l, "shop"));

    l = "    set $gold -= 5";
    s = kinds(l);
    CHECK(has_kind(s, DialogueSpanKind::Keyword, l, "set"));
    CHECK(has_kind(s, DialogueSpanKind::Variable, l, "$gold"));

    l = "call give_item(\"map\", 1)";
    s = kinds(l);
    CHECK(has_kind(s, DialogueSpanKind::Keyword, l, "call"));
    CHECK(has_kind(s, DialogueSpanKind::Function, l, "give_item"));

    l = "elif $x == 2";
    CHECK(has_kind(kinds(l), DialogueSpanKind::Keyword, l, "elif"));
    l = "end";
    CHECK(has_kind(kinds(l), DialogueSpanKind::Keyword, l, "end"));
    // a word directly followed by a colon is a spoken line, also `end:` and `if:`
    l = "if: text";
    CHECK(has_kind(kinds(l), DialogueSpanKind::Speaker, l, "if:"));
    // a line that is no statement still gets spans (the checker says what is wrong)
    l = "what is this";
    CHECK(has_kind(kinds(l), DialogueSpanKind::Plain, l, l));
    // a # that is not after a space is text
    l = "elder: tag#not";
    CHECK_FALSE(has_kind(kinds(l), DialogueSpanKind::Tag, l, "#not"));
}

TEST_CASE("dialogue model: the spans of the lines follow the buffer") {
    DialogueModel m;
    m.open("a.dialogue", "== a\nx: hi\n");
    CHECK(m.spans(0).size() >= 2);
    m.set_text("// now a comment\n== a\n");
    REQUIRE(m.spans(0).size() == 1);
    CHECK(m.spans(0)[0].kind == DialogueSpanKind::Comment);
    CHECK(m.spans(99).empty());
}

TEST_CASE("dialogue model: a mark and CRLF line ends come back exactly on save") {
    const std::string raw = "\xEF\xBB\xBF" + with_crlf(kSample);
    DialogueModel m;
    m.open("assets/dialogue/elder.dialogue", raw);
    CHECK(m.has_bom());
    CHECK(m.crlf());
    CHECK_FALSE(m.mixed_line_ends());
    CHECK(m.text().find('\r') == std::string::npos);
    CHECK(m.text().compare(0, 3, "\xEF\xBB\xBF") != 0);
    CHECK(m.errors() == 0);
    CHECK(m.raw_for_save() == raw);

    m.text_ref() = replace_first(m.text(), "Goodbye", "Farewell");
    m.edited();
    CHECK(m.dirty());
    const std::string saved = m.raw_for_save();
    CHECK(saved == "\xEF\xBB\xBF" + with_crlf(replace_first(kSample, "Goodbye", "Farewell")));
    m.mark_saved(saved);
    CHECK_FALSE(m.dirty());
    CHECK(m.disk_changed(saved) == DialogueDisk::Same);  // what the panel just wrote is no outside change

    DialogueModel plain;
    plain.open("a.dialogue", kSample);
    CHECK_FALSE(plain.has_bom());
    CHECK_FALSE(plain.crlf());
    CHECK(plain.raw_for_save() == kSample);
    // editing back to the saved text is clean again
    plain.text_ref() += "x";
    plain.edited();
    CHECK(plain.dirty());
    plain.text_ref().pop_back();
    plain.edited();
    CHECK_FALSE(plain.dirty());
}

TEST_CASE("dialogue model: a file with both kinds of line end is noted and saved with the first kind") {
    DialogueModel m;
    m.open("a.dialogue", "== a\r\nx: one\ny: two\r\n");
    CHECK(m.crlf());
    CHECK(m.mixed_line_ends());
    CHECK(m.raw_for_save() == "== a\r\nx: one\r\ny: two\r\n");
    DialogueModel lf;
    lf.open("a.dialogue", "== a\nx: one\r\n");
    CHECK_FALSE(lf.crlf());
    CHECK(lf.mixed_line_ends());
}

TEST_CASE("dialogue model: a file that changed on disk is taken when there are no edits, asked about when there are") {
    const std::string other = replace_first(kSample, "Nice.", "Fine.");
    DialogueModel m;
    m.open("assets/dialogue/elder.dialogue", kSample);
    CHECK(m.disk_changed(kSample) == DialogueDisk::Same);
    CHECK(m.disk_changed(other) == DialogueDisk::Reloaded);
    CHECK(m.text() == other);
    CHECK_FALSE(m.dirty());
    CHECK_FALSE(m.conflict());

    // with edits: nothing is touched and the question stays until it is answered
    m.text_ref() += "// mine\n";
    m.edited();
    const std::string mine = m.text();
    const std::string third = replace_first(kSample, "Nice.", "Great.");
    CHECK(m.disk_changed(third) == DialogueDisk::Conflict);
    CHECK(m.conflict());
    CHECK(m.text() == mine);
    CHECK(m.dirty());
    // keep mine: no more questions about that content, a different one asks again
    m.keep_mine();
    CHECK_FALSE(m.conflict());
    CHECK(m.disk_changed(third) == DialogueDisk::Same);
    CHECK(m.disk_changed(replace_first(kSample, "Nice.", "Grand.")) == DialogueDisk::Conflict);
    // take the disk text: the edits are gone
    m.take_disk(third);
    CHECK(m.text() == third);
    CHECK_FALSE(m.dirty());
    CHECK_FALSE(m.conflict());

    // a save writes over the file and ends the question
    m.text_ref() += "// again\n";
    m.edited();
    CHECK(m.disk_changed(other) == DialogueDisk::Conflict);
    m.mark_saved(m.raw_for_save());
    CHECK_FALSE(m.dirty());
    CHECK_FALSE(m.conflict());
}

TEST_CASE("dialogue model: a missing file keeps the buffer") {
    DialogueModel m;
    m.open("a.dialogue", "== a\nx: hi\n");
    m.disk_gone();
    CHECK(m.missing());
    CHECK(m.text() == "== a\nx: hi\n");
    CHECK(m.disk_changed("== a\nx: hi\n") == DialogueDisk::Same);
    CHECK_FALSE(m.missing());
}

TEST_CASE("dialogue model: a reload keeps the parse in step with the new text") {
    DialogueModel m;
    m.open("a.dialogue", "== a\nx: hi\n");
    CHECK(m.doc().nodes.size() == 1);
    CHECK(m.disk_changed("== a\nx: hi\n== b\ny: yo\n") == DialogueDisk::Reloaded);
    CHECK(m.doc().nodes.size() == 2);
    CHECK_FALSE(m.stale());
    m.close();
    CHECK_FALSE(m.is_open());
}

TEST_CASE("dialogue model: a parse made elsewhere is taken only for the text it read") {
    fa::editor::DialogueModel m;
    m.open("assets/a.dialogue", "== a\nx: One.\n-> end\n");
    const std::uint64_t replaced = m.replaced();
    m.edit_text("== a\nx: One.\n-> nowhere\n");
    CHECK(m.stale());
    CHECK(m.replaced() == replaced);  // typing replaces nothing
    CHECK(m.errors() == 0);
    const std::uint64_t asked = m.revision();
    fa::editor::DialogueParsed parsed = fa::editor::parse_dialogue_text(m.text(), m.path());
    fa::editor::DialogueParsed late = parsed;
    CHECK(m.adopt(std::move(parsed), asked));
    CHECK_FALSE(m.stale());
    CHECK(m.errors() > 0);
    m.edit_text("== a\nx: Two.\n-> end\n");
    CHECK_FALSE(m.adopt(std::move(late), asked));
    CHECK(m.stale());
    // Closing does not start the stamps over: what was asked for the closed file passes for nothing.
    const std::uint64_t before = m.revision();
    m.close();
    CHECK(m.revision() > before);
    m.open("assets/a.dialogue", "== a\n-> END\n");
    CHECK(m.replaced() > replaced);
}

TEST_CASE("dialogue model: a long load is left to be parsed aside, with nothing of the file before") {
    fa::editor::DialogueModel m;
    m.parse_at_once_up_to(40);
    m.open("assets/a.dialogue", "== a\n-> nowhere\n");
    CHECK_FALSE(m.stale());
    CHECK(m.errors() == 1);
    const int parsed = m.parse_count();
    m.open("assets/b.dialogue", "== first\nx: A line that makes the file longer.\n-> end\n");
    CHECK(m.stale());
    CHECK(m.parse_count() == parsed);
    CHECK(m.errors() == 0);
    CHECK(m.issues().empty());
    CHECK(m.issues_on_line(2).empty());
    CHECK(m.doc().nodes.empty());
    m.flush();
    CHECK(m.doc().nodes.size() == 1);
    // Closing keeps the limit.
    m.close();
    m.open("assets/c.dialogue", "== first\nx: A line that makes the file longer.\n-> end\n");
    CHECK(m.stale());
}
