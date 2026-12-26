// The lines of an editor's text (fa/toolui/text_buffer.h): bytes kept as they are, a line index that follows the edits,
// and random edits held against a plain string.
#include "fa/toolui/text_buffer.h"

#include <doctest.h>

#include <algorithm>
#include <chrono>
#include <random>
#include <string>
#include <vector>

#include "fa/core/utf8.h"

using namespace fa;
using namespace fa::toolui;

namespace {

// The lines of a text with their ends, found the slow and obvious way.
std::vector<std::string> split(const std::string& text) {
    std::vector<std::string> out(1);
    for (std::size_t i = 0; i < text.size(); ++i) {
        out.back() += text[i];
        if (text[i] == '\n' || (text[i] == '\r' && (i + 1 >= text.size() || text[i + 1] != '\n'))) out.emplace_back();
    }
    return out;
}

void check_against(const TextBuffer& buffer, const std::string& oracle) {
    REQUIRE(buffer.text() == oracle);
    REQUIRE(buffer.size() == oracle.size());
    REQUIRE(buffer.code_points() == utf8_length(oracle));
    const std::vector<std::string> lines = split(oracle);
    REQUIRE(buffer.line_count() == lines.size());
    std::size_t at = 0;
    for (std::size_t i = 0; i < lines.size(); ++i) {
        REQUIRE(std::string(buffer.line(i)) + std::string(buffer.line_end(i)) == lines[i]);
        REQUIRE(buffer.line_start(i) == at);
        REQUIRE(buffer.line_of(at) == i);
        if (!lines[i].empty()) REQUIRE(buffer.line_of(at + lines[i].size() - 1) == i);
        at += lines[i].size();
    }
    REQUIRE(buffer.line_of(oracle.size()) == lines.size() - 1);
}

// Bytes that make trouble: line ends, halves of characters, bytes that are never UTF-8.
std::string random_bytes(std::mt19937& rng, std::size_t length) {
    static const char* const kPieces[] = {"a",    "b",    " ",        "\n",       "\r",           "\r\n",
                                          "\t",   "\xC3", "\xA9",     "\xC3\xA9", "\xF0\x9F\x98", "\x80",
                                          "\xFF", "x",    "\xE2\x80", "\xCC\x81", "\n\n",         "lorem"};
    std::string out;
    for (std::size_t i = 0; i < length; ++i) out += kPieces[rng() % std::size(kPieces)];
    return out;
}

double ms_since(std::chrono::steady_clock::time_point start) {
    return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - start).count();
}

}  // namespace

TEST_CASE("toolui text buffer: the BOM, the line ends and bytes that are not UTF-8 are written back as they were") {
    TextBuffer buffer;
    CHECK(buffer.line_count() == 1);
    CHECK(buffer.text().empty());
    CHECK(buffer.newline() == "\n");

    const std::string file = "\xEF\xBB\xBF"
                             "one\r\ntwo\rthree\n\xFF\xC3 four\r\n";
    REQUIRE(buffer.set_text(file));
    CHECK(buffer.text() == file);
    CHECK(buffer.has_bom());
    CHECK(buffer.size() == file.size() - 3);
    CHECK(buffer.newline() == "\r\n");
    CHECK(buffer.line_count() == 5);
    CHECK(buffer.line(0) == "one");
    CHECK(buffer.line_end(0) == "\r\n");
    CHECK(buffer.line_end(1) == "\r");
    CHECK(buffer.line_end(2) == "\n");
    CHECK(buffer.line(3) == "\xFF\xC3 four");
    CHECK(buffer.line(4).empty());
    CHECK(buffer.line_end(4).empty());

    // An edit leaves the rest alone.
    REQUIRE(buffer.replace(0, 1, "O"));
    CHECK(buffer.text() == "\xEF\xBB\xBF"
                           "One\r\ntwo\rthree\n\xFF\xC3 four\r\n");

    REQUIRE(buffer.set_text("a\rb\nc"));
    CHECK_FALSE(buffer.has_bom());
    CHECK(buffer.newline() == "\r");
    CHECK(buffer.text() == "a\rb\nc");
}

TEST_CASE("toolui text buffer: a carriage return and a line feed that meet are one line end, and part again") {
    TextBuffer buffer;
    REQUIRE(buffer.set_text("a\rb"));
    CHECK(buffer.line_count() == 2);
    REQUIRE(buffer.replace(2, 3, "\n"));  // "a\r\n"
    CHECK(buffer.line_count() == 2);
    CHECK(buffer.line_end(0) == "\r\n");
    REQUIRE(buffer.replace(2, 2, "x"));  // "a\rx\n"
    CHECK(buffer.line_count() == 3);
    REQUIRE(buffer.replace(2, 3, ""));
    CHECK(buffer.line_count() == 2);
    REQUIRE(buffer.replace(1, 2, ""));  // "a\n"
    CHECK(buffer.line_end(0) == "\n");
    REQUIRE(buffer.replace(1, 1, "\r"));
    CHECK(buffer.line_count() == 2);
    CHECK(buffer.line_end(0) == "\r\n");
}

TEST_CASE("toolui text buffer: random edits against a plain string, with the lines each one changed") {
    std::mt19937 rng(1234);
    for (int run = 0; run < 12; ++run) {
        CAPTURE(run);
        // Some runs have thousands of lines, so blocks are cut and emptied.
        std::string oracle = random_bytes(rng, run % 3 == 0 ? 6000 : 40);
        if (run % 3 == 0)
            for (int i = 0; i < 3000; ++i) oracle += "line\n";
        TextBuffer buffer;
        REQUIRE(buffer.set_text(oracle));
        std::vector<std::string> mirror = split(oracle);
        for (int step = 0; step < (run % 3 == 0 ? 60 : 300); ++step) {
            CAPTURE(step);
            const std::size_t begin = oracle.empty() ? 0 : rng() % (oracle.size() + 1);
            std::size_t length = rng() % 6;
            if (rng() % 17 == 0) length = rng() % (oracle.size() + 1);  // a large cut
            const std::size_t end = std::min(oracle.size(), begin + length);
            const std::string with = random_bytes(rng, rng() % 23 == 0 ? 3000 : rng() % 5);
            const std::uint64_t before = buffer.revision();
            REQUIRE(buffer.replace(begin, end, with));
            oracle.replace(begin, end - begin, with);

            std::vector<TextChange> changes;
            REQUIRE(buffer.changes_since(before, changes));
            const bool nothing = begin == end && with.empty();
            REQUIRE(changes.size() == (nothing ? 0u : 1u));
            for (const TextChange& c : changes) {
                REQUIRE(c.first + c.removed <= mirror.size());
                mirror.erase(mirror.begin() + std::ptrdiff_t(c.first),
                             mirror.begin() + std::ptrdiff_t(c.first + c.removed));
                for (std::size_t i = c.first; i < c.first + c.added; ++i)
                    mirror.insert(mirror.begin() + std::ptrdiff_t(i),
                                  std::string(buffer.line(i)) + std::string(buffer.line_end(i)));
            }
            REQUIRE(mirror == split(oracle));
            if (run % 3 != 0 || step % 10 == 0) check_against(buffer, oracle);
            const std::size_t a = oracle.empty() ? 0 : rng() % oracle.size();
            const std::size_t b = std::min(oracle.size(), a + rng() % 200);
            REQUIRE(buffer.slice(a, b) == oracle.substr(a, b - a));
        }
        check_against(buffer, oracle);
    }
}

TEST_CASE("toolui text buffer: the changes kept are bounded, and too long a text is refused whole") {
    TextBuffer buffer;
    const std::uint64_t start = buffer.revision();
    for (std::size_t i = 0; i < TextBuffer::kMaxChanges; ++i) REQUIRE(buffer.replace(0, 0, "a"));
    std::vector<TextChange> changes;
    CHECK(buffer.changes_since(start, changes));
    CHECK(changes.size() == TextBuffer::kMaxChanges);
    REQUIRE(buffer.replace(0, 0, "a"));
    CHECK_FALSE(buffer.changes_since(start, changes));
    CHECK(buffer.changes_since(buffer.revision(), changes));
    CHECK(changes.empty());
    // What another text has had is not a place in this one's history, and a copy goes its own way.
    TextBuffer other;
    CHECK(other.revision() != start);
    CHECK_FALSE(buffer.changes_since(other.revision(), changes));
    TextBuffer copy = buffer;
    CHECK(copy.revision() == buffer.revision());
    REQUIRE(copy.replace(0, 0, "b"));
    REQUIRE(buffer.replace(0, 0, "c"));
    CHECK(copy.revision() != buffer.revision());
    CHECK_FALSE(buffer.changes_since(copy.revision(), changes));
    REQUIRE(buffer.replace(0, 1, ""));

    const std::string big(TextBuffer::kMaxBytes - 1, 'x');
    CHECK_FALSE(buffer.replace(0, 0, big));
    CHECK(buffer.size() == TextBuffer::kMaxChanges + 1);
    CHECK_FALSE(buffer.set_text(big + "yy"));
    CHECK(buffer.size() == TextBuffer::kMaxChanges + 1);
}

TEST_CASE(
    "toolui text buffer: typing in a 10 MB file and in a line of 100,000 characters costs the line, not the file") {
    std::string file;
    while (file.size() < 10u << 20) file += "    const value = lorem(ipsum, 42);  // a line of code\n";
    TextBuffer buffer;
    REQUIRE(buffer.set_text(file));
    auto start = std::chrono::steady_clock::now();
    for (int i = 0; i < 1000; ++i) REQUIRE(buffer.replace(buffer.size(), buffer.size(), "a"));
    const double end = ms_since(start) / 1000;
    start = std::chrono::steady_clock::now();
    for (int i = 0; i < 1000; ++i) REQUIRE(buffer.replace(10, 10, "a"));
    const double top = ms_since(start) / 1000;

    REQUIRE(buffer.set_text(std::string(100000, 'x') + "\nend"));
    start = std::chrono::steady_clock::now();
    for (int i = 0; i < 1000; ++i) REQUIRE(buffer.replace(50000, 50000, "a"));
    const double line = ms_since(start) / 1000;
    MESSAGE("a keystroke: ", end, " ms at the end of 10 MB, ", top, " ms at its start, ", line,
            " ms in a line of 100,000 characters");
    // Under 1 ms in Release is the aim; the limit here is for a Debug build on a loaded machine.
    CHECK(end < 20);
    CHECK(top < 20);
    CHECK(line < 20);
}
