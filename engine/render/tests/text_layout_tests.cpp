// The text of a tool's interface (fa/render/text_layout.h): layout, carets, selection, elision, fonts and the cache.
// No World and no GPU; only the fonts of this repository.
#include <doctest.h>

#include <cmath>
#include <filesystem>
#include <fstream>
#include <iterator>
#include <limits>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/render/text_layout.h"
#include "fa_test_paths.h"

using namespace fa;
using namespace fa::render;

namespace {

std::filesystem::path data(const char* name) { return std::filesystem::path(FA_RENDER_DATA_DIR) / "fonts" / name; }

UiFont file_font(const std::filesystem::path& file) {
    Result<UiFont> f = UiFont::from_file(file);
    REQUIRE_MESSAGE(f.ok(), (f.ok() ? std::string() : f.error().message));
    return *f;
}

// The embedded font with a Japanese, a Korean, a Thai and a Devanagari face behind it.
const UiFont& world_font() {
    static const UiFont font = UiFont()
                                   .with_fallback(file_font(data("NotoSansJP-Regular-subset.ttf")))
                                   .with_fallback(file_font(data("NotoSansKR-Regular-subset.ttf")))
                                   .with_fallback(file_font(data("NotoSansThai-Regular-subset.ttf")))
                                   .with_fallback(file_font(std::filesystem::path(FA_RENDER_DATA_DIR) / ".." / ".." /
                                                            "assets" / "fonts" / "extra" / "Kalam-Regular.ttf"));
    return font;
}

UiTextStyle style_of(float size, const UiFont& font = UiFont()) {
    UiTextStyle s;
    s.font = font;
    s.size = size;
    return s;
}

UiTextBox wrapped(float width, int maxLines = 0, UiTextElide elide = UiTextElide::None) {
    UiTextBox b;
    b.width = width;
    b.wrap = true;
    b.maxLines = maxLines;
    b.elide = elide;
    return b;
}

UiTextBox elided(float width, UiTextElide how) {
    UiTextBox b;
    b.width = width;
    b.elide = how;
    return b;
}

// The bytes `text` holds between the caret stops of a layout are whole UTF-8 sequences.
bool on_boundary(const std::string& text, std::size_t byte) {
    return byte == text.size() || (static_cast<unsigned char>(text[byte]) & 0xC0) != 0x80;
}

// Every caret stop: its x belongs to it, and clicking that x comes back to a caret at the same x.
void check_round_trip(const std::string& text, const UiTextLayout& l, bool oneDirection) {
    for (std::size_t i = 0; i < l.lines().size(); ++i) {
        const UiTextLine& line = l.lines()[i];
        REQUIRE(line.stopCount >= 1);
        for (std::uint32_t s = line.firstStop; s < line.firstStop + line.stopCount; ++s) {
            const UiCaretStop stop = l.stops()[s];
            CAPTURE(i);
            CAPTURE(stop.byte);
            CHECK(on_boundary(text, stop.byte));
            if (s > line.firstStop) CHECK(stop.byte > l.stops()[s - 1].byte);
            const bool lineEnd =
                stop.byte == line.byteEnd && i + 1 < l.lines().size() && l.lines()[i + 1].byteBegin == stop.byte;
            const UiCaret c = l.caret(stop.byte, lineEnd);
            CHECK(c.line == int(i));
            CHECK(c.x == doctest::Approx(stop.x));
            const UiHit hit = l.byte_at(c.x, c.y + c.height * 0.5f);
            CHECK(hit.line == int(i));
            CHECK(l.caret(hit.byte, hit.lineEnd).x == doctest::Approx(c.x));
            if (oneDirection) CHECK(hit.byte == stop.byte);
        }
    }
}

}  // namespace

TEST_CASE("text layout: the embedded font lays out the same on every platform") {
    const UiTextLayout l = layout_text("Hello, AVA fi 0123", style_of(32.0f));
    REQUIRE(l.lines().size() == 1);
    // DejaVu Sans at 32 px: its own advances, kerning and the "fi" ligature (18 characters, 17 glyphs).
    CHECK(l.width() == doctest::Approx(284.97f).epsilon(0.0005));
    CHECK(l.height() == doctest::Approx(37.0f));
    CHECK(l.lines()[0].baseline == doctest::Approx(30.0f));
    CHECK(l.x_of(5) == doctest::Approx(81.11f).epsilon(0.0005));
    CHECK(l.glyphs().size() == 17);
    CHECK(l.missing().empty());
    CHECK_FALSE(l.elided());
}

TEST_CASE("text layout: caret and byte round trip in every script") {
    const struct {
        const char* name;
        std::string text;
        bool oneDirection;
    } cases[] = {
        {"latin", "Hello office, fi ffl AVA.", true},
        {"arabic and digits", "\xD9\x85\xD8\xB1\xD8\xAD\xD8\xA8\xD8\xA7 123 \xD8\xA7\xD9\x84\xD9\x85 abc", false},
        {"devanagari",
         "\xE0\xA4\xA8\xE0\xA4\xAE\xE0\xA4\xB8\xE0\xA5\x8D\xE0\xA4\xA4\xE0\xA5\x87 "
         "\xE0\xA4\x95\xE0\xA4\xBF\xE0\xA4\xA4\xE0\xA4\xBE\xE0\xA4\xAC",
         true},
        {"thai", "\xE0\xB8\xAA\xE0\xB8\xA7\xE0\xB8\xB1\xE0\xB8\xAA\xE0\xB8\x94\xE0\xB8\xB5", true},
        {"cjk", "\xE6\x97\xA5\xE6\x9C\xAC\xE8\xAA\x9E\xE3\x81\xAE\xE6\x96\x87\xE7\xAB\xA0 \xED\x95\x9C\xEA\xB8\x80",
         true},
        {"emoji", "a \xF0\x9F\x98\x80 \xF0\x9F\x91\xA8\xE2\x80\x8D\xF0\x9F\x91\xA9 \xF0\x9F\x87\xAA\xF0\x9F\x87\xB8 b",
         true},
        {"combining", "e\xCC\x81 a\xCC\x8A\xCC\x81 x\ty", true},
        {"paragraphs", "one two\n\n  three\r\nfour ", true},
    };
    for (const auto& c : cases) {
        CAPTURE(c.name);
        for (float width : {0.0f, 70.0f}) {
            CAPTURE(width);
            const UiTextLayout l =
                layout_text(c.text, style_of(20.0f, world_font()), width > 0 ? wrapped(width) : UiTextBox{});
            CHECK_FALSE(l.truncated());
            check_round_trip(c.text, l, c.oneDirection);
            // Walking the stops forward and back passes through the same bytes.
            std::vector<std::size_t> forward{0};
            while (forward.size() < 500 && l.next_stop(forward.back()) != forward.back())
                forward.push_back(l.next_stop(forward.back()));
            CHECK(forward.back() == l.stops().back().byte);
            std::size_t at = forward.back();
            for (std::size_t i = forward.size(); i-- > 1;) {
                at = l.prev_stop(at);
                CHECK(at == forward[i - 1]);
            }
        }
    }
}

TEST_CASE("text layout: a grapheme is never cut by the caret") {
    const UiTextStyle style = style_of(20.0f, world_font());
    const auto stops = [&](const std::string& text) {
        const UiTextLayout l = layout_text(text, style);
        std::vector<std::size_t> out;
        for (const UiCaretStop& s : l.stops()) out.push_back(s.byte);
        return out;
    };
    CHECK(stops("e\xCC\x81x") == std::vector<std::size_t>{0, 3, 4});                     // e with a combining acute
    CHECK(stops("\xF0\x9F\x87\xAA\xF0\x9F\x87\xB8") == std::vector<std::size_t>{0, 8});  // a flag
    CHECK(stops("a\tb") == std::vector<std::size_t>{0, 1, 2, 3});                        // a tab is one step
    CHECK(stops("fi") == std::vector<std::size_t>{0, 1, 2});                             // a ligature still has two
    CHECK(stops("") == std::vector<std::size_t>{0});
    const UiTextLayout l = layout_text("e\xCC\x81x", style);
    CHECK(l.x_of(1) == l.x_of(0));  // inside a grapheme: its start
    CHECK(l.x_of(1000) == doctest::Approx(l.width()));
}

TEST_CASE("text layout: right to left text reads from the right") {
    const std::string arabic = "\xD9\x85\xD8\xB1\xD8\xAD\xD8\xA8\xD8\xA7 12";
    const UiTextLayout l = layout_text(arabic, style_of(20.0f));
    REQUIRE(l.lines().size() == 1);
    CHECK(l.lines()[0].rtl);
    CHECK(l.x_of(0) == doctest::Approx(l.width()));  // the first letter is at the right
    CHECK(l.x_of(2) < l.x_of(0));                    // and the next one to its left
    const std::vector<UiGrapheme>& g = l.graphemes();
    REQUIRE(g.size() == 8);
    CHECK(g[6].left < g[7].left);  // the digits read left to right, at the left end
    CHECK(g[6].left == doctest::Approx(0.0f));
    UiTextBox box;
    box.width = 300;
    const UiTextLayout inBox = layout_text(arabic, style_of(20.0f), box);
    CHECK(inBox.lines()[0].x == doctest::Approx(300.0f - std::round(inBox.width())).epsilon(0.01));
    // A Latin word after Arabic in a left-to-right paragraph: a selection across the two is two rectangles.
    const std::string mixed = "ab \xD9\x85\xD8\xB1\xD8\xAD cd";
    const UiTextLayout m = layout_text(mixed, style_of(20.0f));
    CHECK_FALSE(m.lines()[0].rtl);
    CHECK(m.selection(0, mixed.size()).size() == 1);
    CHECK(m.selection(1, 5).size() ==
          2);  // "b " and the first Arabic letter, which stands at the far right of its word
}

TEST_CASE("text layout: selection rectangles cover the lines") {
    const std::string text = "one two\n\nthree";
    const UiTextLayout l = layout_text(text, style_of(20.0f));
    REQUIRE(l.lines().size() == 3);
    const std::vector<Rect> all = l.selection(0, text.size());
    REQUIRE(all.size() == 3);  // the empty line shows as selected too
    CHECK(all[0].x == doctest::Approx(0.0f));
    CHECK(all[0].w == doctest::Approx(l.lines()[0].width));
    CHECK(all[1].w > 0);
    CHECK(all[2].y == doctest::Approx(l.lines()[2].top));
    CHECK(l.selection(4, 4).empty());
    CHECK(l.selection(7, 4).size() == 1);  // either order
}

TEST_CASE("text layout: wrapping, lines and alignment") {
    const std::string text = "alpha beta gamma delta epsilon zeta";
    const UiTextStyle style = style_of(16.0f);
    const UiTextLayout l = layout_text(text, style, wrapped(100.0f));
    REQUIRE(l.lines().size() > 2);
    for (const UiTextLine& line : l.lines()) {
        CHECK(line.width <= 100.0f);
        CHECK(line.byteEnd > line.byteBegin);
        CHECK(line.height == l.lines()[0].height);
    }
    CHECK(l.height() == doctest::Approx(l.lines()[0].height * float(l.lines().size())));

    // A word wider than the line is broken between its letters.
    const UiTextLayout word = layout_text("abcdefghijklmnopqrstuvwxyz", style, wrapped(50.0f));
    REQUIRE(word.lines().size() > 2);
    for (const UiTextLine& line : word.lines()) CHECK(line.width <= 50.0f);
    CHECK(word.lines()[1].byteBegin == word.lines()[0].byteEnd);
    check_round_trip("abcdefghijklmnopqrstuvwxyz", word, true);
    const std::size_t at = word.lines()[1].byteBegin;
    CHECK(word.caret(at).line == 1);
    CHECK(word.caret(at, true).line == 0);

    // The indentation of a line of code stays when the text wraps.
    const UiTextLayout indented = layout_text("    return", style, wrapped(300.0f));
    CHECK(indented.x_of(4) > 10.0f);

    UiTextBox right = wrapped(200.0f);
    right.align = UiTextAlign::End;
    const UiTextLayout r = layout_text("hi", style, right);
    CHECK(r.lines()[0].x + r.lines()[0].width == doctest::Approx(200.0f).epsilon(0.01));
    right.align = UiTextAlign::Center;
    CHECK(layout_text("hi", style, right).lines()[0].x == doctest::Approx((200.0f - r.width()) * 0.5f).epsilon(0.02));
}

TEST_CASE("text layout: elided text keeps its graphemes whole and fits") {
    const UiTextStyle style = style_of(14.0f, world_font());
    const std::string name = "A rather long asset name e\xCC\x81 e\xCC\x81 e\xCC\x81 e\xCC\x81 e\xCC\x81";
    const float full = layout_text(name, style).width();
    for (float width = 10.0f; width < full; width += 7.0f) {
        for (UiTextElide how : {UiTextElide::End, UiTextElide::Middle}) {
            CAPTURE(width);
            const UiTextLayout l = layout_text(name, style, elided(width, how));
            CHECK(l.elided());
            REQUIRE(l.lines().size() == 1);
            if (width > 16.0f) CHECK(l.width() <= width + 0.01f);
            for (const UiGrapheme& g : l.graphemes()) {
                CHECK(on_boundary(name, g.byteBegin));
                CHECK(on_boundary(name, g.byteEnd));
                if (g.byteEnd < name.size()) CHECK(name.compare(g.byteEnd, 2, "\xCC\x81") != 0);
            }
            CHECK(l.stops().back().byte == name.size());
        }
    }
    CHECK_FALSE(layout_text(name, style, elided(full + 1.0f, UiTextElide::End)).elided());

    // A path keeps its file name.
    const std::string path = "assets/scenes/levels/world-two/the_castle.scene.json";
    const float nameWidth = layout_text("the_castle.scene.json", style).width();
    const UiTextLayout p = layout_text(path, style, elided(nameWidth + 60.0f, UiTextElide::Middle));
    CHECK(p.elided());
    const std::size_t slash = path.rfind('/');
    std::size_t kept = 0;
    for (const UiGrapheme& g : p.graphemes())
        if (g.byteBegin >= slash) ++kept;
    CHECK(kept == path.size() - slash);
    CHECK(p.graphemes().front().byteBegin == 0);

    // Wrapped text ends in "…" at its last line.
    const UiTextLayout two = layout_text(name + "\nand more", style, wrapped(90.0f, 2, UiTextElide::End));
    REQUIRE(two.lines().size() == 2);
    CHECK(two.elided());
    CHECK(two.lines()[1].width <= 90.01f);
    const UiTextLayout cut = layout_text(name, style, wrapped(90.0f, 2));
    CHECK(cut.lines().size() == 2);
    CHECK(cut.truncated());
    // With elide and no wrap a line break is a space.
    CHECK(layout_text("a\nb", style, elided(500.0f, UiTextElide::End)).lines().size() == 1);
}

TEST_CASE("text layout: figures of equal width, letter spacing, bold and line height") {
    UiTextStyle style = style_of(32.0f, world_font());
    const std::filesystem::path kalam =
        std::filesystem::path(FA_RENDER_DATA_DIR) / ".." / ".." / "assets" / "fonts" / "extra" / "Kalam-Regular.ttf";
    style.font = file_font(kalam);
    const auto width = [&](const char* s) { return layout_text(s, style).width(); };
    const float ones = width("1111"), zeros = width("0000");
    style.tabularFigures = true;
    CHECK(width("1111") == doctest::Approx(width("0000")));
    CHECK(width("4747") == doctest::Approx(width("0000")));
    CHECK(ones != doctest::Approx(zeros));  // the font's own figures are not equal: the style made them so

    style = style_of(20.0f);
    const float plain = layout_text("Hello", style).width();
    style.letterSpacing = 3.0f;
    CHECK(layout_text("Hello", style).width() == doctest::Approx(plain + 15.0f).epsilon(0.001));
    const std::string arabic = "\xD9\x85\xD8\xB1\xD8\xAD";
    const float joined = layout_text(arabic, style).width();
    style.letterSpacing = 0.0f;
    CHECK(layout_text(arabic, style).width() == doctest::Approx(joined));  // joined letters are not pulled apart
    style.bold = true;
    const UiTextLayout bold = layout_text("Hello", style);
    CHECK(bold.width() > plain);
    CHECK(bold.glyphs().front().synthBold);
    style.font = UiFont().with_bold(file_font(kalam));
    CHECK_FALSE(layout_text("Hello", style).glyphs().front().synthBold);

    style = style_of(20.0f);
    style.lineHeight = 2.0f;
    const UiTextLayout tall = layout_text("a\nb", style);
    CHECK(tall.height() == doctest::Approx(80.0f));
    CHECK(tall.lines()[1].top == doctest::Approx(40.0f));
}

TEST_CASE("text layout: a character no font has draws nothing and is reported") {
    const UiTextLayout l = layout_text("a\xE0\xA4\x95z", style_of(20.0f));
    REQUIRE(l.missing().size() == 1);
    CHECK(l.missing()[0] == char32_t(0x915));
    for (const UiGlyph& g : l.glyphs()) CHECK(g.gid != 0);
    CHECK(l.glyphs().size() == 2);
    CHECK(l.x_of(4) > l.x_of(1));
    CHECK_FALSE(UiFont().has_glyph(0x915));
    CHECK(world_font().has_glyph(0x915));
}

TEST_CASE("text layout: hostile text and numbers") {
    const UiTextStyle style = style_of(14.0f);
    for (const std::string& bad : {std::string("\xFF\xFE\x80"
                                               "abc\xC3"),
                                   std::string("\xE2\x80"), std::string("a\0b", 3),
                                   std::string("\xED\xA0\x80\xF4\x90\x80\x80"), std::string("\x01\x02\x7F\r\r"),
                                   std::string("\xE2\x80\xAE"
                                               "abc\xE2\x81\xA6")}) {
        for (const UiTextBox& box : {UiTextBox{}, wrapped(1.0f), elided(1.0f, UiTextElide::Middle)}) {
            const UiTextLayout l = layout_text(bad, style, box);
            REQUIRE_FALSE(l.lines().empty());
            for (const UiCaretStop& s : l.stops()) CHECK(s.byte <= bad.size());
            l.byte_at(-1.0e30f, 1.0e30f);
            l.selection(0, std::size_t(-1));
            l.caret(std::size_t(-1));
        }
    }
    const float nan = std::numeric_limits<float>::quiet_NaN(), inf = std::numeric_limits<float>::infinity();
    UiTextStyle odd = style_of(nan);
    odd.letterSpacing = inf;
    odd.lineHeight = -inf;
    CHECK(layout_text("abc", odd).size() == doctest::Approx(13.0f));
    CHECK(layout_text("abc", style_of(1.0e9f), wrapped(nan)).size() == doctest::Approx(400.0f));
    CHECK(layout_text("abc def", style, wrapped(-5.0f)).lines().size() == 1);
    CHECK(layout_text("abc def", style, elided(inf, UiTextElide::End)).lines().size() == 1);

    const UiTextLayout many = layout_text(std::string(100000, '\n'), style);
    CHECK(many.lines().size() == UiTextLayout::kMaxLines);
    CHECK(many.truncated());
    std::string big;
    while (big.size() <= UiTextLayout::kMaxTextBytes) big += "word \xE6\x97\xA5 ";
    const UiTextLayout cut = layout_text(big, style, elided(200.0f, UiTextElide::End));
    CHECK(cut.truncated());
    CHECK(cut.width() <= 200.01f);
    for (const UiCaretStop& s : cut.stops()) CHECK(s.byte <= UiTextLayout::kMaxTextBytes);
}

TEST_CASE("text layout: fonts from bytes, files and collections") {
    CHECK(UiFont().embedded());
    CHECK(UiFont().name() == "builtin");
    CHECK(UiFont::engine("").value().embedded());
    CHECK_FALSE(UiFont::engine("builtin:pixel").value().embedded());
    CHECK_FALSE(UiFont::engine("builtin:nonsense").ok());
    CHECK_FALSE(UiFont::from_bytes({1, 2, 3, 4}, "bad.ttf").ok());
    CHECK_FALSE(UiFont::from_bytes({}, "empty.ttf").ok());
    CHECK_FALSE(UiFont::from_file(data("no-such-font.ttf")).ok());
    CHECK_FALSE(UiFont::from_file(std::filesystem::path(FA_RENDER_DATA_DIR)).ok());

    // A collection of two faces, both the Korean fixture: a 20 byte header, then the font with its table offsets moved.
    std::ifstream in(data("NotoSansKR-Regular-subset.ttf"), std::ios::binary);
    const std::vector<std::uint8_t> font{std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>()};
    REQUIRE(font.size() > 100);
    std::vector<std::uint8_t> ttc = {'t', 't', 'c', 'f', 0, 1, 0, 0, 0, 0, 0, 2, 0, 0, 0, 20, 0, 0, 0, 20};
    const std::size_t header = ttc.size();
    ttc.insert(ttc.end(), font.begin(), font.end());
    const std::size_t tables = std::size_t(font[4]) * 256 + font[5];
    for (std::size_t i = 0; i < tables; ++i) {
        std::uint8_t* at = &ttc[header + 12 + 16 * i + 8];
        std::uint32_t offset =
            std::uint32_t(at[0]) << 24 | std::uint32_t(at[1]) << 16 | std::uint32_t(at[2]) << 8 | at[3];
        offset += std::uint32_t(header);
        for (int b = 0; b < 4; ++b) at[b] = std::uint8_t(offset >> (24 - 8 * b));
    }
    const Result<UiFont> second = UiFont::from_bytes(ttc, "two.ttc", 1);
    REQUIRE_MESSAGE(second.ok(), (second.ok() ? std::string() : second.error().message));
    CHECK(second->has_glyph(0xD55C));
    CHECK_FALSE(UiFont::from_bytes(ttc, "two.ttc", 2).ok());
    CHECK_FALSE(UiFont::from_bytes(ttc, "two.ttc", -1).ok());
    CHECK_FALSE(UiFont::from_bytes(ttc, "two.ttc", 4000000).ok());
    CHECK_FALSE(UiFont::from_bytes({ttc.begin(), ttc.begin() + 18}, "cut.ttc", 1).ok());

    // The first candidate that can be read and parsed; the embedded font when none can.
    const SystemFont missing{"none", {data("no-such-font.ttf"), 0}, {}};
    const SystemFont broken{"not a font", {data("make_subsets.py"), 0}, {}};  // readable, refused by the parser
    const SystemFont good{"kr", {data("NotoSansKR-Regular-subset.ttf"), 0}, {data("no-such-font.ttf"), 0}};
    CHECK(UiFont::first_of({missing, broken, good}).name() == "NotoSansKR-Regular-subset.ttf");
    CHECK(UiFont::first_of({missing}).embedded());
    CHECK(UiFont::first_of({}).embedded());
    for (SystemFontRole role : {SystemFontRole::Interface, SystemFontRole::Monospace}) {
        const UiFont system = UiFont::system(role);  // whatever this machine has: it lays Latin text out
        CHECK(layout_text("Hello 123", style_of(13.0f, system)).width() > 20.0f);
        CHECK(system.id() == UiFont::system(role).id());
    }
}

TEST_CASE("ui font: a candidate's files are opened at the first use of a face, not before") {
    namespace fs = std::filesystem;
    const fs::path kalam =
        fs::path(FA_RENDER_DATA_DIR) / ".." / ".." / "assets" / "fonts" / "extra" / "Kalam-Regular.ttf";
    const fs::path dir = fa::fs::make_temp_dir("uifont").value();
    const fs::path regular = dir / "regular.ttf", bold = dir / "bold.ttf";
    fs::copy_file(kalam, regular);
    fs::copy_file(data("NotoSansKR-Regular-subset.ttf"), bold);
    {
        // Taken away before anything asked for a face: had first_of opened it, the font would hold it.
        const UiFont gone = UiFont::first_of({{"gone", {regular, 0}, {}}});
        fs::remove(regular);
        CHECK(gone.embedded());
        CHECK(gone.name() == "builtin");
    }
    fs::copy_file(kalam, regular);
    {
        const UiFont both = UiFont::first_of({{"two", {regular, 0}, {bold, 0}}});
        UiTextStyle style = style_of(20.0f, both);
        const float plain = layout_text("Hello", style).width();
        CHECK(both.name() == "regular.ttf");
        // The bold file is opened by the first bold text, and not by the plain one above.
        fs::remove(bold);
        style.bold = true;
        const float thickened = layout_text("Hello", style).width();
        CHECK(thickened == doctest::Approx(plain).epsilon(0.15));  // the regular face, emboldened by the engine
    }
    std::error_code ec;
    fs::remove_all(dir, ec);
}

TEST_CASE("text layout cache: what is asked again is not shaped again") {
    UiTextCache cache(64);
    const UiTextStyle style = style_of(13.0f);
    const auto first = cache.layout("row 1", style);
    CHECK(cache.layout("row 1", style) == first);
    CHECK(cache.shaped() == 1);
    CHECK(cache.hits() == 1);
    CHECK(cache.layout("row 1", style_of(14.0f)) != first);
    CHECK(cache.layout("row 1", style, elided(20.0f, UiTextElide::End)) != first);
    UiTextStyle bold = style;
    bold.bold = true;
    CHECK(cache.layout("row 1", bold) != first);
    CHECK(cache.shaped() == 4);

    // A list of 100,000 rows scrolled a page at a time: only the rows on screen are ever laid out.
    cache.clear();
    const std::uint64_t before = cache.shaped();
    for (int frame = 0; frame < 30; ++frame) {
        cache.begin_frame();
        for (int row = 0; row < 40; ++row)
            cache.layout("entity " + std::to_string((frame * 3300 + row) % 100000), style);
        CHECK(cache.size() <= 64 + 40);  // what the last frame did not use goes
    }
    CHECK(cache.shaped() - before == 30 * 40);
    cache.begin_frame();
    const std::uint64_t shaped = cache.shaped();
    for (int row = 0; row < 40; ++row) cache.layout("entity " + std::to_string((29 * 3300 + row) % 100000), style);
    CHECK(cache.shaped() == shaped);

    UiTextCache tiny(2);
    for (int i = 0; i < 100; ++i) tiny.layout(std::to_string(i), style);  // no begin_frame: it still stays bounded
    CHECK(tiny.size() <= 8);
}

namespace {
// The places of a layout's carets, one of each.
std::vector<std::size_t> stop_bytes(const UiTextLayout& l) {
    std::vector<std::size_t> out;
    for (const UiCaretStop& s : l.stops())
        if (out.empty() || out.back() != s.byte) out.push_back(s.byte);
    return out;
}

std::vector<std::size_t> every_byte(const std::string& text) {
    std::vector<std::size_t> out(text.size() + 1);
    for (std::size_t i = 0; i < out.size(); ++i) out[i] = i;
    return out;
}
}  // namespace

TEST_CASE("text layout: CR LF is one line break, with no place between its two bytes") {
    const UiTextStyle style = style_of(16.0f);
    CHECK(stop_bytes(layout_text("a\r\nb", style)) == std::vector<std::size_t>{0, 1, 3, 4});
    CHECK(stop_bytes(layout_text("a\r\n\r\nb", style)) == std::vector<std::size_t>{0, 1, 3, 5, 6});
    // As one line it is one space.
    const UiTextLayout one = layout_text("a\r\nb", style, elided(500.0f, UiTextElide::End));
    CHECK(stop_bytes(one) == std::vector<std::size_t>{0, 1, 3, 4});
}

TEST_CASE("text layout: a kept indent stays when its word does not fit after it") {
    const UiTextStyle style = style_of(16.0f);
    const float indent = layout_text("    ", style).width();
    const float word = layout_text("return", style).width();
    // "return" fits a line but not after the indent: the indent has a line of its own.
    const std::string code = "    return";
    const UiTextLayout own = layout_text(code, style, wrapped(word + indent * 0.5f));
    REQUIRE(own.lines().size() == 2);
    CHECK(own.lines()[0].byteBegin == 0);
    CHECK(own.lines()[0].byteEnd == 4);
    CHECK(own.lines()[1].byteBegin == 4);
    CHECK(own.lines()[1].byteEnd == 10);
    CHECK(stop_bytes(own) == every_byte(code));

    // A word no line can hold starts after the indent.
    const std::string url = "    https://una/url/larga";
    const UiTextLayout broken = layout_text(url, style, wrapped(60.0f));
    REQUIRE(broken.lines().size() > 1);
    CHECK(broken.lines()[0].byteBegin == 0);
    CHECK(broken.lines()[0].byteEnd > 4);
    for (const UiTextLine& line : broken.lines()) CHECK(line.byteEnd > line.byteBegin);
    CHECK(stop_bytes(broken) == every_byte(url));

    // An indent wider than the line.
    CHECK(stop_bytes(layout_text(code, style, wrapped(indent * 0.5f))) == every_byte(code));
}

TEST_CASE("text layout: when only line breaks are cut off the dots go at the end") {
    const UiTextStyle style = style_of(16.0f);
    for (const UiTextElide how : {UiTextElide::End, UiTextElide::Middle}) {
        CAPTURE(int(how));
        const UiTextLayout l = layout_text("a\nb", style, wrapped(500.0f, 1, how));
        REQUIRE(l.lines().size() == 1);
        CHECK(l.elided());
        CHECK(l.width() == doctest::Approx(layout_text("a b\xE2\x80\xA6", style).width()));
        CHECK(l.graphemes().back().byteBegin == 3);

        // The text fits but not with the dots: it loses its end, never its middle.
        const float width = layout_text("hello world more", style).width() + 0.5f;
        const UiTextLayout cut = layout_text("hello world\nmore", style, wrapped(width, 1, how));
        const std::vector<UiGrapheme>& g = cut.graphemes();
        REQUIRE(g.size() > 2);
        CHECK(cut.width() <= width + 0.01f);
        for (std::size_t i = 0; i + 2 < g.size(); ++i) CHECK(g[i + 1].byteBegin == g[i].byteEnd);
        CHECK(g.back().byteBegin >= g[g.size() - 2].byteEnd);
        CHECK(g.back().byteEnd == 16);
    }
}

TEST_CASE("text layout: the spaces a wrap swallows keep their caret stops") {
    const UiTextStyle style = style_of(16.0f);
    const std::string text = "aaaa     aaaa";
    const float word = layout_text("aaaa", style).width();
    const float space = layout_text("    ", style).width() / 4.0f;
    const float width = word + space * 2.5f;
    const UiTextLayout l = layout_text(text, style, wrapped(width));
    REQUIRE(l.lines().size() == 2);
    CHECK(l.lines()[0].width == doctest::Approx(word));  // the spaces are still no part of the line
    CHECK(l.lines()[0].byteEnd == 4);
    CHECK(l.lines()[1].byteBegin == 9);
    CHECK(stop_bytes(l) == every_byte(text));
    CHECK(l.caret(5).x > l.caret(4).x);
    CHECK(l.caret(6).x > l.caret(5).x);
    for (std::size_t byte = 4; byte < 9; ++byte) {
        CHECK(l.caret(byte).line == 0);
        CHECK(l.caret(byte).x <= width + 0.01f);
    }
    CHECK(l.caret(9).line == 1);
    CHECK(l.next_stop(4) == 5);
    CHECK(l.prev_stop(9) == 8);

    // In a right-to-left paragraph they are left of the line, inside the box.
    UiTextBox box = wrapped(width);
    box.direction = UiTextDirection::Rtl;
    const UiTextLayout r = layout_text(text, style, box);
    REQUIRE(r.lines().size() == 2);
    CHECK(r.caret(5).x < r.lines()[0].x);
    CHECK(r.caret(8).x >= 0.0f);
}
