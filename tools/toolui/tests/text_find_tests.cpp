// Find and replace (fa/toolui/text_search.h) and the colour spans kept up to date (fa/toolui/text_highlight.h).
#include <doctest.h>

#include <memory>
#include <random>
#include <string>
#include <vector>

#include "fa/toolui/text_highlight.h"
#include "fa/toolui/text_search.h"

using namespace fa;
using namespace fa::toolui;

namespace {

TextPattern pattern(const std::string& what, bool regex = true, bool caseSensitive = false, bool word = false) {
    Result<TextPattern> out = TextPattern::compile({what, caseSensitive, word, regex});
    REQUIRE_MESSAGE(out.ok(), what);
    return out.value();
}

// Every match of the text between "<" and ">".
std::string marked(const TextPattern& p, const std::string& text) {
    TextSearchBudget budget;
    std::string out;
    std::size_t done = 0;
    for (const TextMatch& m : find_all(p, text, 1000, budget)) {
        out += text.substr(done, m.begin - done) + "<" + text.substr(m.begin, m.end - m.begin) + ">";
        done = m.end;
    }
    CHECK_FALSE(budget.out);
    return out + text.substr(done);
}

std::string compile_error(const std::string& what) {
    const Result<TextPattern> out = TextPattern::compile({what, false, false, true});
    REQUIRE_FALSE(out.ok());
    CHECK_FALSE(out.error().hint.empty());
    return out.error().message;
}

// Colours "/* */" comments, which go over lines.
class Comments : public TextTokenizer {
public:
    int tokenize(std::string_view line, int state, std::vector<TextToken>& out) const override {
        std::size_t from = 0, at = 0;
        while (at + 1 < line.size()) {
            const std::string_view two = line.substr(at, 2);
            if (!state && two == "/*") {
                state = 1;
                from = at;
                at += 2;
            } else if (state && two == "*/") {
                state = 0;
                at += 2;
                out.push_back({std::uint32_t(from), std::uint32_t(at), SyntaxRole::Comment});
            } else {
                ++at;
            }
        }
        if (state) out.push_back({std::uint32_t(from), std::uint32_t(line.size()), SyntaxRole::Comment});
        return state;
    }
};

}  // namespace

TEST_CASE("toolui text search: plain text, with and without case, and whole words") {
    CHECK(marked(pattern("ab", false), "ab AB aab") == "<ab> <AB> a<ab>");
    CHECK(marked(pattern("ab", false, true), "ab AB aab") == "<ab> AB a<ab>");
    CHECK(marked(pattern("a.b(", false), "a.b( axb(") == "<a.b(> axb(");
    CHECK(marked(pattern("cat", false, false, true), "cat concat cats _cat cat.") == "<cat> concat cats _cat <cat>.");
    CHECK(marked(pattern("++", false, false, true), "i++ ++j") == "i<++> <++>j");
    // Letters with accents, Greek and Cyrillic ignore case too.
    CHECK(marked(pattern("\xC3\xA9t\xC3\xA9", false), "\xC3\x89T\xC3\x89") == "<\xC3\x89T\xC3\x89>");
    CHECK(marked(pattern("\xCE\xB1\xD0\xB4", false), "\xCE\x91\xD0\x94") == "<\xCE\x91\xD0\x94>");
    CHECK(marked(pattern("1\n2", false), "1\r\n2 1\n2 12") == "<1\r\n2> <1\n2> 12");
}

TEST_CASE("toolui text search: regular expressions, line by line") {
    CHECK(marked(pattern("a+b*"), "xaab ab b a") == "x<aab> <ab> b <a>");
    CHECK(marked(pattern("a+?"), "aaa") == "<a><a><a>");
    CHECK(marked(pattern("colou?r|hue"), "color colour hue") == "<color> <colour> <hue>");
    CHECK(marked(pattern("^\\w+"), "one two\r\nthree\rfour\nfive") == "<one> two\r\n<three>\r<four>\n<five>");
    CHECK(marked(pattern("\\d+$"), "a1 2\r\n34\n5x") == "a1 <2>\r\n<34>\n5x");
    CHECK(marked(pattern("[^a-c ]{2,3}"), "abc defg hi j") == "abc <def>g <hi> j");
    CHECK(marked(pattern("[A-Z]x"), "ax Bx") == "<ax> <Bx>");
    CHECK(marked(pattern("\\bin\\b"), "in into bin in.") == "<in> into bin <in>.");
    CHECK(marked(pattern("a.c"), "abc a\nc") == "<abc> a\nc");
    CHECK(marked(pattern("(?:ab){2}c?"), "ababab abab c") == "<abab>ab <abab> c");
    CHECK(marked(pattern("x*"), "ax") == "<>a<x><>");
    CHECK(marked(pattern("a{x}"), "a{x}") == "<a{x}>");

    CHECK(compile_error("a(b").find("\"(\"") != std::string::npos);
    CHECK(compile_error("ab)").find("character 3") != std::string::npos);
    CHECK(compile_error("[ab").find("\"]\"") != std::string::npos);
    CHECK(compile_error("*a").find("nothing to repeat") != std::string::npos);
    CHECK(compile_error("\\q").find("escape") != std::string::npos);
    CHECK(compile_error("a{3,2}").find("wrong way") != std::string::npos);
    CHECK(compile_error("a{5000}").find("1000") != std::string::npos);
    CHECK(compile_error("(a{100}){100}").find("too long") != std::string::npos);
    CHECK(compile_error("((((x{0}){999}){999}){999}){999}").find("too long") != std::string::npos);
    CHECK_FALSE(TextPattern::compile({std::string(5000, 'a'), false, false, false}).ok());
}

TEST_CASE("toolui text search: a pattern that would take for ever costs what the text is long, and has a limit") {
    // A backtracking engine takes 2^n steps for these.
    const std::string text(20000, 'a');
    CHECK(marked(pattern("(a*)*b"), text) == text);
    CHECK(marked(pattern("(a|a)*c"), text) == text);
    TextSearchBudget budget;
    budget.steps = 5000;
    CHECK_FALSE(pattern("(a|a)*c").find(text, 0, budget));
    CHECK(budget.out);
    // A search that ran out changes nothing.
    TextEditor editor;
    REQUIRE(editor.set_text(text));
    budget = {};
    budget.steps = 5000;
    CHECK(replace_all(editor, pattern("a"), "b", budget) == 0);
    CHECK(budget.out);
    CHECK(editor.text() == text);
}

TEST_CASE("toolui text search: find next and previous go round, replace writes the groups") {
    TextEditor editor;
    REQUIRE(editor.set_text("k=1; key=22;\r\nk = 3"));
    const TextPattern p = pattern("(\\w+)\\s*=\\s*(\\d+)");
    TextSearchBudget budget;
    CHECK(find_next(editor, p, false, budget));
    CHECK(editor.selected_text() == "k=1");
    CHECK(find_next(editor, p, false, budget));
    CHECK(editor.selected_text() == "key=22");
    CHECK(find_next(editor, p, true, budget));
    CHECK(editor.selected_text() == "k=1");
    CHECK(find_next(editor, p, true, budget));
    CHECK(editor.selected_text() == "k = 3");
    CHECK(find_next(editor, p, false, budget));
    CHECK(editor.selected_text() == "k=1");

    CHECK(replace_current(editor, p, "$2:$1 $$", budget));
    CHECK(editor.text() == "1:k $; key=22;\r\nk = 3");
    CHECK(editor.selected_text() == "key=22");
    CHECK(replace_all(editor, p, "$1\\n$2", budget) == 2);
    CHECK(editor.text() == "1:k $; key\r\n22;\r\nk\r\n3");
    CHECK(editor.undo());  // all of them at once
    CHECK(editor.text() == "1:k $; key=22;\r\nk = 3");

    CHECK_FALSE(find_next(editor, pattern("absent"), false, budget));
    CHECK_FALSE(replace_current(editor, pattern("absent"), "x", budget));
    // A query that is not a regular expression writes what it says.
    CHECK(replace_all(editor, pattern("k", false), "$0\\n", budget) == 3);
    CHECK(editor.text() == "1:$0\\n $; $0\\ney=22;\r\n$0\\n = 3");
    // Read only finds and does not replace.
    editor.options.readOnly = true;
    CHECK(find_next(editor, p, false, budget));
    CHECK(replace_all(editor, p, "x", budget) == 0);
}

TEST_CASE("toolui text highlight: only what a change can alter is read again") {
    TextBuffer buffer;
    std::string text;
    for (int i = 0; i < 1000; ++i) text += "code;\n";
    REQUIRE(buffer.set_text(text));
    TextHighlight highlight;
    highlight.set_tokenizer(std::make_shared<Comments>());
    CHECK(highlight.line(buffer, 999).empty());
    CHECK(highlight.tokenized() == 1000);
    CHECK(highlight.line(buffer, 500).empty());

    // Typing in a line that leaves the state as it was reads that line and the next.
    std::uint64_t before = highlight.tokenized();
    REQUIRE(buffer.replace(buffer.line_start(10), buffer.line_start(10), "x"));
    CHECK(highlight.line(buffer, 999).empty());
    CHECK(highlight.tokenized() - before <= 3);
    // A new line too.
    before = highlight.tokenized();
    REQUIRE(buffer.replace(buffer.line_start(10), buffer.line_start(10), "\n"));
    CHECK(highlight.line(buffer, 1000).empty());
    CHECK(highlight.tokenized() - before <= 4);

    // Opening a comment changes everything after it, and only that.
    before = highlight.tokenized();
    REQUIRE(buffer.replace(buffer.line_start(500), buffer.line_start(500), "/*"));
    REQUIRE(highlight.line(buffer, 900).size() == 1);
    CHECK(highlight.line(buffer, 900)[0].role == SyntaxRole::Comment);
    CHECK(highlight.tokenized() - before <= 403);
    CHECK(highlight.in_comment_or_string(buffer, buffer.line_start(700)));
    CHECK_FALSE(highlight.in_comment_or_string(buffer, buffer.line_start(499)));
    // Closing it again.
    REQUIRE(buffer.replace(buffer.line_stop(500), buffer.line_stop(500), "*/"));
    CHECK(highlight.line(buffer, 900).empty());
}

TEST_CASE("toolui text highlight: random changes give the same spans as reading it all again") {
    std::mt19937 rng(9);
    static const char* const kPieces[] = {"a", "/*", "*/", "\n", "x\n", " ", "/", "*"};
    TextBuffer buffer;
    TextHighlight kept;
    kept.set_tokenizer(std::make_shared<Comments>());
    for (int step = 0; step < 1500; ++step) {
        CAPTURE(step);
        const std::size_t at = rng() % (buffer.size() + 1);
        const std::size_t end = rng() % 5 == 0 ? std::min(buffer.size(), at + rng() % 40) : at;
        std::string with;
        for (int i = int(rng() % 4); i > 0; --i) with += kPieces[rng() % std::size(kPieces)];
        REQUIRE(buffer.replace(at, end, with));
        // Some changes pile up before anything is asked, and a line in the middle before the last.
        if (rng() % 3 == 0) continue;
        TextHighlight fresh;
        fresh.set_tokenizer(std::make_shared<Comments>());
        const std::size_t line = rng() % buffer.line_count();
        const std::vector<TextToken> a = kept.line(buffer, line), b = fresh.line(buffer, line);
        REQUIRE(a.size() == b.size());
        for (std::size_t i = 0; i < a.size(); ++i) {
            REQUIRE(a[i].begin == b[i].begin);
            REQUIRE(a[i].end == b[i].end);
        }
    }
}

TEST_CASE("toolui text search: a big text is searched a slice at a time, and what a slice does is bounded") {
    // The same work for every slice, whatever the size of the file: only the number of slices grows.
    for (const int lines : {100, 100000}) {
        CAPTURE(lines);
        std::string text;
        for (int i = 0; i < lines; ++i) text += "nothing to see on this line\n";
        text += "the needle";
        TextEditor editor;
        REQUIRE(editor.set_text(text));
        editor.set_caret(0);
        const TextPattern p = pattern("needle", false);
        TextFinder finder;
        finder.find(p, editor, false);
        int slices = 0;
        TextFind state = TextFind::Busy;
        while (state == TextFind::Busy) {
            state = finder.step(editor, TextFinder::kSliceSteps);
            REQUIRE(++slices < 1000);
        }
        CHECK(state == TextFind::Found);
        CHECK(editor.selected_text() == "needle");
        if (lines == 100) CHECK(slices == 1);
        if (lines == 100000) CHECK(slices > 1);
    }
}

TEST_CASE("toolui text search: slices give what one search gives, and a change starts it again") {
    std::mt19937 rng(21);
    static const char* const kPieces[] = {"a", "b", " ", "\n", "\r\n", "ab", "1", "_"};
    static const char* const kQueries[] = {"a+b", "^b.*$", "\\bab\\b", "(a|b)1", "b\nb", "x*", "\\d\\w"};
    for (int round = 0; round < 40; ++round) {
        CAPTURE(round);
        std::string text;
        for (int i = int(rng() % 4000); i > 0; --i) text += kPieces[rng() % std::size(kPieces)];
        const TextPattern p = pattern(kQueries[rng() % std::size(kQueries)]);
        TextBuffer buffer;
        REQUIRE(buffer.set_text(text));
        std::size_t from = rng() % (text.size() + 1);
        while (from > 0 && from < text.size() && text[from] == '\n' && text[from - 1] == '\r') --from;
        TextSearchBudget budget;
        const std::optional<TextMatch> whole = p.find(text, from, budget);
        TextScan scan(p, from);
        for (int slice = 0;; ++slice) {
            REQUIRE(slice < 100000);
            std::uint64_t steps = 200;
            if (scan.step(buffer, steps)) break;
        }
        REQUIRE(scan.match().has_value() == whole.has_value());
        if (whole) {
            CHECK(scan.match()->begin == whole->begin);
            CHECK(scan.match()->end == whole->end);
            CHECK(scan.match()->groups == whole->groups);
        }
    }

    TextEditor editor;
    REQUIRE(editor.set_text(std::string(200000, '.') + "end"));
    editor.set_caret(0);
    TextFinder finder;
    finder.replace_all(pattern("end", false), "END");
    CHECK(finder.step(editor, 100) == TextFind::Busy);
    editor.set_caret(0);
    REQUIRE(editor.insert("end "));
    TextFind state = TextFind::Busy;
    for (int slice = 0; state == TextFind::Busy && slice < 100000; ++slice) state = finder.step(editor);
    CHECK(state == TextFind::Replaced);
    CHECK(finder.replaced() == 2);
    CHECK(editor.text().substr(0, 4) == "END ");
}

TEST_CASE("toolui text highlight: a far line is reached a slice at a time") {
    for (const int lines : {100, 100000}) {
        CAPTURE(lines);
        std::string text = "/*\n";
        for (int i = 0; i < lines; ++i) text += "code;\n";
        TextBuffer buffer;
        REQUIRE(buffer.set_text(text));
        TextHighlight highlight;
        highlight.set_tokenizer(std::make_shared<Comments>());
        const std::size_t last = buffer.line_count() - 2;
        int slices = 0;
        for (;;) {
            const std::uint64_t before = highlight.tokenized();
            std::size_t bytes = TextHighlight::kSliceBytes;
            const bool there = highlight.advance(buffer, last, bytes);
            // A line costs its bytes and 64.
            CHECK(highlight.tokenized() - before <= TextHighlight::kSliceBytes / 64 + 1);
            ++slices;
            if (there) break;
            REQUIRE(slices < 1000);
            CHECK_FALSE(highlight.in_comment_or_string(buffer, buffer.line_start(last)));
        }
        REQUIRE(highlight.line(buffer, last).size() == 1);
        CHECK((slices == 1) == (lines == 100));
    }
}

TEST_CASE("toolui text search: a line longer than a window with others after it") {
    TextEditor editor;
    const std::string as(20000, 'a'), bs(20000, 'b');
    REQUIRE(editor.set_text(as + "\nfoo\n" + bs + "\nfoo"));
    editor.set_caret(0);
    const TextPattern p = pattern("foo", false);
    TextFinder finder;
    const auto run = [&] {
        TextFind state = TextFind::Busy;
        for (int slice = 0; state == TextFind::Busy; ++slice) {
            REQUIRE(slice < 1000);
            state = finder.step(editor);
        }
        return state;
    };
    finder.find(p, editor, false);
    CHECK(run() == TextFind::Found);
    CHECK(editor.caret().begin() == 20001);
    finder.find(p, editor, false);
    CHECK(run() == TextFind::Found);
    CHECK(editor.caret().begin() == 40006);
    finder.find(p, editor, true);
    CHECK(run() == TextFind::Found);
    CHECK(editor.caret().begin() == 20001);
    finder.replace_all(p, "bar");
    CHECK(run() == TextFind::Replaced);
    CHECK(finder.replaced() == 2);
    CHECK(editor.text() == as + "\nbar\n" + bs + "\nbar");
}

TEST_CASE("toolui text highlight: another text at the same address is read from the start") {
    TextHighlight highlight;
    highlight.set_tokenizer(std::make_shared<Comments>());
    std::vector<TextEditor> editors(2);
    REQUIRE(editors[0].set_text("a\nb"));
    REQUIRE(editors[1].set_text("/* one\ntwo\nthree"));
    CHECK(editors[0].buffer().revision() != editors[1].buffer().revision());
    CHECK(highlight.line(editors[0].buffer(), 1).empty());
    editors.erase(editors.begin());
    CHECK(highlight.line(editors[0].buffer(), 2).size() == 1);  // inside the comment
    editors[0] = TextEditor{};
    REQUIRE(editors[0].set_text("x\ny\nz\n/*\nw"));
    CHECK(highlight.line(editors[0].buffer(), 4).size() == 1);
    CHECK(highlight.line(editors[0].buffer(), 0).empty());
}

TEST_CASE("toolui text search: replace all in a long line copies the line a few times and not once a match") {
    TextEditor editor;
    std::string text;
    for (int i = 0; i < 50000; ++i) text += "ab";
    REQUIRE(editor.set_text(text));
    editor.set_caret(0);
    TextFinder finder;
    finder.replace_all(pattern("a", false), "cc");
    std::uint64_t before = editor.buffer().copied();
    TextFind state = TextFind::Busy;
    for (int slice = 0; state == TextFind::Busy && slice < 100000; ++slice) state = finder.step(editor);
    REQUIRE(state == TextFind::Replaced);
    CHECK(finder.replaced() == 50000);
    CHECK(editor.buffer().copied() - before < 8 * editor.buffer().size());
    before = editor.buffer().copied();
    REQUIRE(editor.undo());
    CHECK(editor.text() == text);
    CHECK(editor.buffer().copied() - before < 8 * editor.buffer().size());
    before = editor.buffer().copied();
    REQUIRE(editor.redo());
    CHECK(editor.buffer().size() == 150000);
    CHECK(editor.buffer().copied() - before < 8 * editor.buffer().size());
}

TEST_CASE("toolui text search: what is copied of the text is a few times its size and previous stops at the caret") {
    TextEditor editor;
    const auto copied = [&](const TextPattern& p, bool backwards, TextFind expected, int most) {
        TextFinder finder;
        finder.find(p, editor, backwards);
        const std::uint64_t before = editor.buffer().copied();
        TextFind state = TextFind::Busy;
        int slices = 0;
        while (state == TextFind::Busy && slices < most) {
            state = finder.step(editor);
            ++slices;
        }
        CHECK(state == expected);
        return editor.buffer().copied() - before;
    };
    // One long line that holds no match, and many matches one after the other.
    REQUIRE(editor.set_text(std::string(100000, 'x')));
    editor.set_caret(0);
    CHECK(copied(pattern("[yz]", true), false, TextFind::NotFound, 1000) < 3 * editor.buffer().size());
    REQUIRE(editor.set_text(std::string(20000, 'e')));
    editor.set_caret(0);
    CHECK(copied(pattern("e", false), true, TextFind::Found, 1000) < 3 * editor.buffer().size());
    CHECK(editor.caret().begin() == 19999);  // round the end

    // With a match behind the caret, what comes after it is not read.
    std::string text = "needle ";
    for (int i = 0; i < 100000; ++i) text += "needle\n";
    REQUIRE(editor.set_text(text));
    editor.set_caret(7);
    CHECK(copied(pattern("needle", false), true, TextFind::Found, 1) <= 2 * 16 * 1024 + 64);
    CHECK(editor.caret().begin() == 0);
}

TEST_CASE("toolui text search: replace all in a text that keeps changing says so") {
    const auto state_of = [&](bool typing) {
        TextEditor editor;
        REQUIRE(editor.set_text(std::string(200000, '.')));
        TextFinder finder;
        finder.replace_all(pattern("end", false), "END", 2000);
        TextFind state = TextFind::Busy;
        for (int slice = 0; state == TextFind::Busy && slice < 1000; ++slice) {
            state = finder.step(editor, 100);
            if (typing && slice % 3 == 2) REQUIRE(editor.insert("."));
        }
        return state;
    };
    CHECK(state_of(false) == TextFind::OutOfSteps);
    CHECK(state_of(true) == TextFind::Changed);
}

TEST_CASE("toolui text search: the ranges of a class count as steps") {
    std::string many = "[";
    for (int i = 0; i < 100; ++i) many += "0-1";
    many += "]";
    const std::string text(1000, 'a');
    const auto spent = [&](const std::string& what) {
        TextSearchBudget budget;
        CHECK_FALSE(pattern(what).find(text, 0, budget).has_value());
        CHECK_FALSE(budget.out);
        return TextSearchBudget::kSteps - budget.steps;
    };
    CHECK(spent(many) >= spent("[0-1]") + 20 * text.size());
    CHECK(marked(pattern("(?:[a-c0-9]x){3}"), "axbx1x axbx") == "<axbx1x> axbx");
}
