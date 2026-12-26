// The editing core of the text editor (fa/toolui/text_editor.h): carets, commands, undo and changes from outside.
#include "fa/toolui/text_editor.h"

#include <doctest.h>

#include <algorithm>
#include <random>
#include <string>
#include <vector>

#include "fa/core/text_edit.h"

using namespace fa;
using namespace fa::toolui;

namespace {

// The text with "|" for a caret and "[" "]" around a selection ("]|" forwards, "|[" backwards).
std::string shown(const TextEditor& e) {
    std::string out = e.buffer().slice(0, e.buffer().size());
    for (auto it = e.carets().rbegin(); it != e.carets().rend(); ++it) {
        if (it->empty()) {
            out.insert(it->head, "|");
        } else {
            out.insert(it->end(), it->head > it->anchor ? "]|" : "]");
            out.insert(it->begin(), it->head > it->anchor ? "[" : "|[");
        }
    }
    return out;
}

// An editor with the text and the caret where "|" is.
TextEditor editor(std::string text, const char* language = "") {
    TextEditor e;
    e.language = text_language(language);
    const std::size_t at = text.find('|');
    if (at != std::string::npos) text.erase(at, 1);
    REQUIRE(e.set_text(text));
    e.set_caret(at == std::string::npos ? 0 : at);
    return e;
}

void type(TextEditor& e, const std::string& text) {
    for (std::size_t at = 0; at < text.size();) {
        const std::size_t next = text_edit::next_grapheme(text, at);
        e.insert(std::string_view(text).substr(at, next - at));
        at = next;
    }
}

void check_carets(const TextEditor& e) {
    REQUIRE_FALSE(e.carets().empty());
    std::size_t done = 0;
    for (const TextCaret& c : e.carets()) {
        REQUIRE(c.begin() >= done);
        REQUIRE(c.end() <= e.buffer().size());
        REQUIRE(e.snap(c.anchor) == c.anchor);
        REQUIRE(e.snap(c.head) == c.head);
        done = c.end();
    }
}

}  // namespace

TEST_CASE("toolui text editor: the caret moves by grapheme, word, line and text") {
    // e + U+0301 is one place to stop, a family emoji too.
    TextEditor e = editor("|e\xCC\x81 \xF0\x9F\x91\xA8\xE2\x80\x8D\xF0\x9F\x91\xA9 fin\r\nlast");
    e.move(TextMove::Right);
    CHECK(e.caret().head == 3);
    e.move(TextMove::Right);
    e.move(TextMove::Right);
    CHECK(e.caret().head == 15);
    e.move(TextMove::Left);
    CHECK(e.caret().head == 4);
    e.move(TextMove::LineEnd);
    CHECK(e.caret().head == 19);
    e.move(TextMove::Right);  // over both bytes of the line end
    CHECK(e.caret().head == 21);
    e.move(TextMove::Left);
    CHECK(e.caret().head == 19);
    e.move(TextMove::End);
    CHECK(e.caret().head == e.buffer().size());
    e.move(TextMove::Start);
    CHECK(e.caret().head == 0);

    e = editor("one two_2  ++ three|");
    e.move(TextMove::WordLeft);
    CHECK(shown(e) == "one two_2  ++ |three");
    e.move(TextMove::WordLeft);
    CHECK(shown(e) == "one two_2  |++ three");
    e.move(TextMove::WordLeft, true);
    CHECK(shown(e) == "one |[two_2  ]++ three");
    e.move(TextMove::Right);
    CHECK(shown(e) == "one two_2  |++ three");
    e.move(TextMove::WordRight);
    CHECK(shown(e) == "one two_2  ++| three");

    // Home goes to the first character that says something, and from there to the start.
    e = editor("    deep| line");
    e.move(TextMove::LineStart);
    CHECK(shown(e) == "    |deep line");
    e.move(TextMove::LineStart);
    CHECK(shown(e) == "|    deep line");
    e.move(TextMove::LineStart);
    CHECK(shown(e) == "    |deep line");
}

TEST_CASE("toolui text editor: up and down keep their column over shorter lines and count a tab as its width") {
    TextEditor e = editor("abcdefg|h\nab\n\tabcdefgh\n");
    e.move(TextMove::Down);
    CHECK(shown(e) == "abcdefgh\nab|\n\tabcdefgh\n");
    e.move(TextMove::Down);
    CHECK(e.column_of(e.caret().head) == 7);
    CHECK(shown(e) == "abcdefgh\nab\n\tabc|defgh\n");
    e.move(TextMove::Down);
    e.move(TextMove::Down);
    CHECK(e.caret().head == e.buffer().size());
    e.move(TextMove::PageUp, false, nullptr, 100);  // the column is still the one aimed at
    CHECK(shown(e) == "abcdefg|h\nab\n\tabcdefgh\n");
    e.move(TextMove::Up);  // above the first line: its start
    CHECK(e.caret().head == 0);
    e.go_to_line(2, 4);
    CHECK(shown(e) == "abcdefgh\nab\n\t|abcdefgh\n");
    e.go_to_line(99);
    CHECK(e.caret().head == e.buffer().size());
}

TEST_CASE("toolui text editor: several carets, words, lines and columns are selected") {
    TextEditor e = editor("alpha beta\nalpha gamma\nalpha");
    e.select_word(7);
    CHECK(shown(e) == "alpha [beta]|\nalpha gamma\nalpha");
    e.select_line(1);
    CHECK(shown(e) == "alpha beta\n[alpha gamma\n]|alpha");
    e.select_word(1);
    CHECK(e.add_next_occurrence());
    CHECK(e.add_next_occurrence());
    CHECK_FALSE(e.add_next_occurrence());
    CHECK(shown(e) == "[alpha]| beta\n[alpha]| gamma\n[alpha]|");
    CHECK(e.selected_text() == "alpha\nalpha\nalpha");
    type(e, "A");
    CHECK(shown(e) == "A| beta\nA| gamma\nA|");
    CHECK(e.undo());
    CHECK(shown(e) == "[alpha]| beta\n[alpha]| gamma\n[alpha]|");
    CHECK(e.collapse());
    CHECK(e.carets().size() == 1);
    CHECK(e.collapse());
    CHECK_FALSE(e.collapse());

    e = editor("abcd\nab\nabcdef");
    e.select_columns(0, 1, 2, 3);
    CHECK(shown(e) == "a[bc]|d\na[b]|\na[bc]|def");
    type(e, "-");
    CHECK(shown(e) == "a-|d\na-|\na-|def");

    e = editor("one\nt|wo\nthree");
    e.add_caret_vertical(-1);
    e.add_caret_vertical(1);
    CHECK(shown(e) == "o|ne\nt|wo\nt|hree");
    e.add_caret(e.buffer().size());
    CHECK(e.carets().size() == 4);
    e.add_caret(e.buffer().size());  // on a caret: takes it away
    CHECK(e.carets().size() == 3);
    // Two carets that meet are one.
    e.backspace();
    CHECK(shown(e) == "|ne\n|wo\n|hree");
    e.move(TextMove::Start);
    CHECK(e.carets().size() == 1);
}

TEST_CASE("toolui text editor: typing is undone a word at a time, and the carets come back") {
    TextEditor e = editor("|");
    type(e, "hello big world");
    CHECK(e.undo());
    CHECK(shown(e) == "hello big|");
    CHECK(e.undo());
    CHECK(shown(e) == "hello|");
    CHECK(e.redo());
    CHECK(shown(e) == "hello big|");
    CHECK(e.undo());
    CHECK(e.undo());
    CHECK(shown(e) == "|");
    CHECK_FALSE(e.can_undo());
    CHECK_FALSE(e.undo());

    // Moving the caret ends the run, even back to the same place.
    type(e, "ab");
    e.move(TextMove::Left);
    e.move(TextMove::Right);
    type(e, "cd");
    CHECK(e.undo());
    CHECK(shown(e) == "ab|");

    // Backspaces join, and so do deletes; each kind is a step.
    e = editor("abc|def");
    e.backspace();
    e.backspace();
    e.delete_forward();
    e.delete_forward();
    CHECK(shown(e) == "a|f");
    CHECK(e.undo());
    CHECK(shown(e) == "a|def");
    CHECK(e.undo());
    CHECK(shown(e) == "abc|def");

    // A new line and a paste are steps of their own.
    e = editor("|");
    type(e, "a");
    e.new_line();
    type(e, "b");
    e.paste("cd");
    CHECK(e.undo());
    CHECK(shown(e) == "a\nb|");
    CHECK(e.undo());
    CHECK(shown(e) == "a\n|");
    CHECK(e.undo());
    CHECK(shown(e) == "a|");
}

TEST_CASE("toolui text editor: line ends of the file, the indent kept on a new line, indent and outdent") {
    TextEditor e = editor("a\r\n    if (x) {|}\r\n", "js");
    e.new_line();
    CHECK(shown(e) == "a\r\n    if (x) {\r\n        |\r\n    }\r\n");
    e.paste("y();\nz();");
    CHECK(shown(e) == "a\r\n    if (x) {\r\n        y();\r\nz();|\r\n    }\r\n");

    e = editor("def f():|", "py");
    e.new_line();
    CHECK(shown(e) == "def f():\n    |");
    e = editor("    two   | ");
    e.new_line();
    CHECK(shown(e) == "    two   \n    | ");

    e = editor("one\n\ntwo\nthree");
    e.select(1, e.offset_at(3, 0));  // to the start of "three": that line stays
    e.tab();
    CHECK(shown(e) == "    o[ne\n\n    two\n]|three");
    CHECK(e.outdent());
    CHECK(shown(e) == "o[ne\n\ntwo\n]|three");
    CHECK_FALSE(e.outdent());
    e = editor("ab|c");
    e.tab();
    CHECK(shown(e) == "ab  |c");
    e.options.insertSpaces = false;
    e.tab();
    CHECK(shown(e) == "ab  \t|c");
    e = editor("\tx\n  y|");
    e.select_all();
    CHECK(e.outdent());
    CHECK(e.text() == "x\ny");
}

TEST_CASE("toolui text editor: comments are toggled as the language writes them") {
    TextEditor e = editor("  a();\n\n    b();|", "js");
    e.select_all();
    CHECK(e.toggle_comment());
    CHECK(e.text() == "  // a();\n\n  //   b();");
    CHECK(e.toggle_comment());
    CHECK(e.text() == "  a();\n\n    b();");
    e = editor("x = 1|", "py");
    CHECK(e.toggle_comment());
    CHECK(shown(e) == "# x = 1|");
    e = editor("  <b>|</b>", "html");
    CHECK(e.toggle_comment());
    CHECK(e.text() == "  <!-- <b></b> -->");
    CHECK(e.toggle_comment());
    CHECK(e.text() == "  <b></b>");
    e = editor("plain|");
    CHECK_FALSE(e.toggle_comment());
}

TEST_CASE("toolui text editor: a bracket finds its partner, across lines and past what does not count") {
    TextEditor e = editor("f(a[0], {\n  x: \")\",\n})", "js");
    // Without being told what a string is, the one in the quotes counts.
    CHECK(e.matching_bracket(1) == std::make_pair(std::size_t(1), e.text().find(')')));
    const std::size_t quote = e.text().find('"');
    const auto inString = [&](std::size_t at) { return at > quote && at < quote + 3; };
    const auto pair = e.matching_bracket(e.buffer().size(), inString);
    REQUIRE(pair);
    CHECK(pair->first == e.buffer().size() - 1);
    CHECK(pair->second == 1);
    CHECK_FALSE(e.matching_bracket(0));
    CHECK_FALSE(editor("((|").matching_bracket(1));
}

TEST_CASE("toolui text editor: read only changes nothing, and a length limit counts code points") {
    TextEditor e = editor("abc|");
    e.options.readOnly = true;
    CHECK_FALSE(e.insert("x"));
    CHECK_FALSE(e.backspace());
    CHECK_FALSE(e.new_line());
    CHECK_FALSE(e.indent());
    e.select_all();
    CHECK(e.cut() == "abc");
    CHECK(e.text() == "abc");
    CHECK(e.apply({{0, 0, "!"}}));  // the program still may
    CHECK(e.text() == "!abc");

    e = editor("ab|");
    e.options.maxLength = 5;
    CHECK(e.paste("c\xC3\xA9xyz"));
    CHECK(e.text() == "abc\xC3\xA9x");
    CHECK_FALSE(e.insert("q"));
    e.select(0, 2);
    CHECK(e.insert("Z"));  // the selection makes room
    CHECK(e.text() == "Zc\xC3\xA9x");
    // An emoji sequence of several code points goes in whole or not at all.
    e = editor("abc|");
    e.options.maxLength = 5;
    CHECK_FALSE(e.insert("\xF0\x9F\x91\xA8\xE2\x80\x8D\xF0\x9F\x91\xA9"));
    CHECK(e.text() == "abc");
}

TEST_CASE("toolui text editor: a change from outside keeps the carets and what can still be undone") {
    TextEditor e = editor("first\nsecond\nthird|");
    type(e, " mine");
    e.set_caret(e.offset_at(1, 3));
    // Above and below the user's change.
    CHECK(e.apply({{0, 5, "1st"}}));
    CHECK(shown(e) == "1st\nsec|ond\nthird mine");
    CHECK(e.apply({{e.buffer().size(), e.buffer().size(), "\nfourth"}}));
    CHECK(e.undo());
    CHECK(e.text() == "1st\nsecond\nthird\nfourth");
    CHECK(e.redo());
    CHECK(e.text() == "1st\nsecond\nthird mine\nfourth");

    // Over the user's change: it cannot be taken back any more, but what is older and apart can.
    e = editor("|alpha\nbeta");
    type(e, "1");
    e.set_caret(e.buffer().size());
    type(e, "2");
    e.set_caret(0);
    e.move(TextMove::LineEnd);
    type(e, "3");
    CHECK(e.text() == "1alpha3\nbeta2");
    CHECK(e.apply({{0, 1, "X"}}));  // over the first change
    CHECK(e.undo());
    CHECK(e.undo());
    CHECK(e.text() == "Xalpha\nbeta");
    CHECK_FALSE(e.can_undo());
    CHECK(e.redo());
    CHECK(e.redo());
    CHECK(e.text() == "Xalpha3\nbeta2");

    // A redo that is written over is forgotten as well.
    CHECK(e.undo());
    CHECK(e.apply({{0, e.buffer().size(), "new"}}));
    CHECK_FALSE(e.redo());
    CHECK(shown(e) == "new|");
}

TEST_CASE("toolui text editor: random editing, then undo to the start and redo to the end") {
    static const char* const kPieces[] = {"a",  "b",    " ",  "\n",   "(",        ")",         "{",
                                          "}",  "\t",   "//", "->",   "\xC3\xA9", "e\xCC\x81", "\xF0\x9F\x98\x80",
                                          "if", "\r\n", "  ", "\xFF", "x_1"};
    std::mt19937 rng(77);
    for (int run = 0; run < 40; ++run) {
        CAPTURE(run);
        std::string start;
        for (int i = int(rng() % 60); i > 0; --i) start += kPieces[rng() % std::size(kPieces)];
        TextEditor e = editor(start, run % 4 == 0 ? "html" : run % 2 ? "js" : "");
        std::vector<std::string> seen{e.text()};
        for (int step = 0; step < 120; ++step) {
            CAPTURE(step);
            const std::size_t at = e.buffer().size() == 0 ? 0 : rng() % (e.buffer().size() + 1);
            switch (rng() % 20) {
                case 0: e.set_caret(at, rng() % 3 == 0); break;
                case 1: e.add_caret(at); break;
                case 2: e.select_word(at, rng() % 2 == 0); break;
                case 3: e.move(TextMove(rng() % 12), rng() % 3 == 0); break;
                case 4: e.backspace(rng() % 4 == 0); break;
                case 5: e.delete_forward(rng() % 4 == 0); break;
                case 6: e.new_line(); break;
                case 7: e.indent(); break;
                case 8: e.outdent(); break;
                case 9: e.toggle_comment(); break;
                case 10: e.cut(); break;
                case 11: e.paste(std::string(kPieces[rng() % std::size(kPieces)]) + "\nq"); break;
                case 12: e.select_columns(rng() % 5, rng() % 8, rng() % 9, rng() % 8); break;
                case 13: e.add_caret_vertical(rng() % 2 ? 1 : -1); break;
                case 14: e.add_next_occurrence(); break;
                case 15: e.collapse(); break;
                case 16: e.tab(); break;
                default: e.insert(kPieces[rng() % std::size(kPieces)]); break;
            }
            check_carets(e);
        }
        const std::string last = e.text();
        std::size_t back = 0;
        while (e.undo()) {
            check_carets(e);
            ++back;
        }
        REQUIRE(e.text() == seen.front());
        for (std::size_t i = 0; i < back; ++i) REQUIRE(e.redo());
        REQUIRE_FALSE(e.redo());
        REQUIRE(e.text() == last);
    }
}

TEST_CASE("toolui text editor: random changes from outside among the user's own keep every step sound") {
    std::mt19937 rng(5);
    for (int run = 0; run < 60; ++run) {
        CAPTURE(run);
        TextEditor e = editor("one two three\nfour five six\nseven eight nine\n");
        for (int step = 0; step < 60; ++step) {
            const std::size_t size = e.buffer().size();
            const std::size_t at = size == 0 ? 0 : rng() % (size + 1);
            switch (rng() % 8) {
                case 0: e.set_caret(at); break;
                case 1: e.add_caret(at); break;
                case 2: e.backspace(); break;
                case 3: e.undo(); break;
                case 4: e.redo(); break;
                case 5: e.apply({{at, std::min(size, at + rng() % 3), rng() % 2 ? "Q" : ""}}); break;
                default: e.insert(rng() % 5 ? "x" : "\n"); break;
            }
            check_carets(e);
        }
        // Everything that says it can be undone is, and comes back the same.
        const std::string now = e.text();
        std::size_t back = 0;
        while (e.undo()) ++back;
        for (std::size_t i = 0; i < back; ++i) REQUIRE(e.redo());
        REQUIRE(e.text() == now);
        // No step ever wrote outside the text: the lines still add up.
        std::size_t bytes = 0;
        for (std::size_t i = 0; i < e.buffer().line_count(); ++i)
            bytes += e.buffer().line(i).size() + e.buffer().line_end(i).size();
        REQUIRE(bytes == e.buffer().size());
    }
}

TEST_CASE("toolui text editor: what is written before a combining mark leaves the caret past both") {
    TextEditor e = editor("|\xCC\x81x");
    REQUIRE(e.insert("e"));
    CHECK(e.caret().head == 3);  // e and its accent are one now
    REQUIRE(e.insert("f"));
    CHECK(e.text() == "e\xCC\x81"
                      "fx");
    CHECK(e.caret().head == 4);
    check_carets(e);
    REQUIRE(e.undo());
    CHECK(e.text() == "\xCC\x81x");
    CHECK(e.caret().head == 0);
}

TEST_CASE("toolui text editor: the next occurrence of megabytes is found without copying them over and over") {
    std::string block;
    while (block.size() < (1u << 20)) block += std::to_string(block.size()) + ' ';
    TextEditor e;
    REQUIRE(e.set_text(block + std::string(2u << 20, '.') + block));
    e.select(0, block.size());
    const std::uint64_t before = e.buffer().copied();
    REQUIRE(e.add_next_occurrence());
    CHECK(e.carets().size() == 2);
    CHECK(e.carets().back().begin() == block.size() + (2u << 20));
    CHECK(e.buffer().copied() - before < 3 * e.buffer().size());
}

TEST_CASE("toolui text editor: edits made together are undone and redone as one by one, near and far") {
    std::mt19937 rng(5);
    for (int round = 0; round < 60; ++round) {
        CAPTURE(round);
        std::string text;
        const char* const pieces[] = {"a", "bb", " ", "\n", "\r\n", "\r", "0123456789", "x"};
        for (int i = int(rng() % 3000); i > 0; --i) text += pieces[rng() % std::size(pieces)];
        if (round % 4 == 0) text += std::string(20000, 'y') + "\nz";
        TextEditor e;
        REQUIRE(e.set_text(text));
        std::vector<std::string> states{text};
        for (int step = 0; step < 8; ++step) {
            std::vector<TextEdit> edits;
            std::string expected = states.back();
            std::size_t at = 0;
            const std::size_t apart = rng() % 2 ? 40 : 9000;
            while ((at += 1 + rng() % apart) < e.buffer().size()) {
                const std::size_t begin = e.snap(at);
                const std::size_t end = e.snap(std::min(e.buffer().size(), begin + rng() % 4));
                if (begin < (edits.empty() ? 0 : edits.back().end + 1)) continue;
                std::string with = rng() % 3 == 0 ? "" : rng() % 2 ? "new\nlines" : "Q";
                edits.push_back({begin, end, with});
                at = end;
            }
            std::string newline(e.buffer().newline());
            for (auto it = edits.rbegin(); it != edits.rend(); ++it) {
                std::string with = it->text;
                const std::size_t n = with.find('\n');
                if (n != std::string::npos) with.replace(n, 1, newline);
                expected.replace(it->begin, it->end - it->begin, with);
            }
            if (!e.replace(edits)) continue;
            REQUIRE(e.text() == expected);
            states.push_back(expected);
        }
        for (std::size_t i = states.size(); i-- > 1;) {
            REQUIRE(e.undo());
            REQUIRE(e.text() == states[i - 1]);
        }
        for (std::size_t i = 1; i < states.size(); ++i) {
            REQUIRE(e.redo());
            REQUIRE(e.text() == states[i]);
        }
    }
}
