// The editor of several lines and the text area: what a build costs, the keys and the pointer, the input method, the
// find bar, the field of a chat, and that nothing is asked for while it is still.
#include <doctest.h>

#include <algorithm>
#include <chrono>
#include <memory>
#include <string>
#include <vector>

#include "fa/toolui/canvas.h"
#include "fa/toolui/paint.h"
#include "fa/toolui/widgets/text.h"
#include "widgets_test_support.h"

using namespace fa::toolui;
using fa::Json;
using toolui_test::edits;
using toolui_test::Stage;

namespace {

// Comments that open with "/*" and stay open, and words of digits: enough to have a state and colours.
class Counting final : public TextTokenizer {
public:
    mutable std::size_t calls = 0;
    int tokenize(std::string_view line, int state, std::vector<TextToken>& out) const override {
        ++calls;
        std::size_t from = 0;
        for (std::size_t i = 0; i < line.size(); ++i) {
            if (!state && line.compare(i, 2, "/*") == 0) {
                state = 1;
                from = i;
            } else if (state && line.compare(i, 2, "*/") == 0) {
                state = 0;
                out.push_back({std::uint32_t(from), std::uint32_t(i + 2), SyntaxRole::Comment});
            } else if (!state && line[i] >= '0' && line[i] <= '9') {
                out.push_back({std::uint32_t(i), std::uint32_t(i + 1), SyntaxRole::Number});
            }
        }
        if (state) out.push_back({std::uint32_t(from), std::uint32_t(line.size()), SyntaxRole::Comment});
        return state;
    }
};

std::string lines_of(std::size_t count) {
    std::string text;
    for (std::size_t i = 0; i < count; ++i) text += "value = " + std::to_string(i % 10) + " -- a line\n";
    text += "end";
    return text;
}

struct Code {
    TextEditor editor;
    TextEditorProps props;
    TextEditorResult result;
    std::size_t margin = 0;
    int margins = 0, submits = 0, changes = 0;
    Stage s;

    explicit Code(const std::string& text = "", std::shared_ptr<const TextTokenizer> tokenizer = nullptr)
        : s([this](Ui& ui) { declare(ui); }) {
        props.name = literal_text("Code");
        props.tokenizer = std::move(tokenizer);
        editor.set_text(text);
        rest();
        s.focus("code/view");
        rest();
    }
    void declare(Ui& ui) {
        result = text_editor(ui, "code", editor, props);
        if (result.marginClicked) {
            margin = *result.marginClicked;
            ++margins;
        }
        submits += result.submitted ? 1 : 0;
        changes += result.changed ? 1 : 0;
        ui.leaf("after", toolui_test::button());
    }
    // Builds until the measures and the colours have settled.
    void rest() {
        for (int i = 0; i < 4; ++i) s.frame();
    }
    const Node& view() { return s.at("code/view"); }
    const Canvas& canvas() {
        REQUIRE(view().canvas);
        return *view().canvas;
    }
    // Where offset `at` is in the window: where its caret is drawn. The caret is left there.
    fa::Vec2 point(std::size_t at) {
        editor.set_caret(at);
        s.frame();
        REQUIRE_FALSE(canvas().carets.empty());
        const fa::Rect caret = canvas().carets.front().rect;
        const fa::Rect r = view().rect;
        return {r.x + caret.x + 1.0f, r.y + caret.y + caret.h * 0.5f};
    }
    void press_at(fa::Vec2 p, double time, std::uint8_t modifiers = 0) {
        s.ui.feed(InputEvent::move(p.x, p.y, time));
        InputEvent down = InputEvent::down(p.x, p.y, time);
        down.modifiers = modifiers;
        s.ui.feed(down);
        s.frame();
        s.ui.feed(InputEvent::up(p.x, p.y, time));
        s.frame();
    }
};

bool drawn(const std::vector<CanvasBox>& boxes, const fa::Color& color) {
    for (const CanvasBox& box : boxes)
        if (box.color.to_rgba8() == color.to_rgba8()) return true;
    return false;
}

struct Cost {
    std::size_t lines = 0, layouts = 0, tokenized = 0;
};

// What typing, moving, scrolling and a still build cost in a file of `count` lines.
std::vector<Cost> costs(std::size_t count) {
    auto tokenizer = std::make_shared<Counting>();
    Code c(lines_of(count), tokenizer);
    std::vector<Cost> out;
    const auto measure = [&](const std::function<void()>& act) {
        tokenizer->calls = 0;
        act();
        out.push_back({c.result.linesDrawn, c.result.layoutsAsked, tokenizer->calls});
    };
    c.editor.go_to_line(40);
    c.rest();
    measure([&] { c.s.type("x"); });
    measure([&] { c.s.press(UiKey::Down); });
    measure([&] { c.s.press(UiKey::PageDown); });
    measure([&] {
        const fa::Vec2 at = toolui_test::middle(c.s, "code/view");
        c.s.ui.feed(InputEvent::wheel(at.x, at.y, 0.0f, 3.0f));
        c.s.frame();
    });
    measure([&] { c.s.frame(); });
    // At the end, once the colours have got there.
    c.s.press(UiKey::End, c.s.mod());
    for (int i = 0; i < 200; ++i) c.s.frame();
    measure([&] { c.s.type("y"); });
    measure([&] { c.s.press(UiKey::Up); });
    return out;
}

}  // namespace

TEST_CASE("toolui text editor: a build costs what is on screen, not the file") {
    const std::vector<Cost> small = costs(100);
    const std::vector<Cost> big = costs(100'000);
    REQUIRE(small.size() == big.size());
    for (std::size_t i = 0; i < small.size(); ++i) {
        CAPTURE(i);
        CHECK(small[i].lines > 10);
        CHECK(small[i].lines < 60);
        CHECK(big[i].lines == small[i].lines);
        CHECK(big[i].layouts == small[i].layouts);
        CHECK(big[i].tokenized == small[i].tokenized);
        CHECK(big[i].tokenized <= 2 * big[i].lines + 4);  // the lines on screen, again after a change
    }
}

TEST_CASE("toolui text editor: a still editor asks for no frame but the caret's blink, which rests") {
    Code c(lines_of(2000), std::make_shared<Counting>());
    double time = 100.0;
    int builds = 0, draws = 0;
    const auto tick = [&](double seconds) {
        time += seconds;
        const FrameNeed need = c.s.ui.next_frame(time, {c.s.width, c.s.height, c.s.scale});
        if (need.build) {
            c.s.frame();
            ++builds;
        }
        draws += need.draw ? 1 : 0;
        return need;
    };
    c.editor.set_caret(3);
    c.s.press(UiKey::Right);
    for (int i = 0; i < 10; ++i) tick(1.0 / 60.0);
    builds = draws = 0;
    for (int i = 0; i < 500; ++i) tick(0.01);
    CHECK(builds == 0);
    CHECK(draws <= 11);  // two a second
    for (int i = 0; i < 100; ++i) tick(0.2);
    draws = 0;
    FrameNeed need;
    for (int i = 0; i < 100; ++i) need = tick(0.2);
    CHECK(builds == 0);
    CHECK(draws == 0);
    CHECK(need.wakeIn < 0);
    // Without the window's focus nothing blinks.
    c.s.press(UiKey::Right);
    c.s.ui.feed(InputEvent::window_focus(false, time));
    for (int i = 0; i < 10; ++i) tick(1.0 / 60.0);
    draws = 0;
    for (int i = 0; i < 100; ++i) need = tick(0.05);
    CHECK(draws == 0);
    CHECK(need.wakeIn < 0);
}

TEST_CASE("toolui text editor: the keys of code") {
    Code c("if x then\n    y()\nend");
    c.editor.set_caret(c.editor.buffer().line_stop(1));
    c.s.press(UiKey::Enter);
    c.s.type("z()");
    CHECK(c.editor.text() == "if x then\n    y()\n    z()\nend");
    CHECK(c.changes >= 2);
    c.s.press(UiKey::Up);
    CHECK(c.editor.buffer().line_of(c.editor.caret().head) == 1);
    c.s.press(UiKey::Tab);
    CHECK(c.editor.buffer().line(1).size() > std::string("    y()").size());
    c.s.press(UiKey::Z, c.s.mod());
    CHECK(c.editor.text() == "if x then\n    y()\n    z()\nend");
    c.s.press(UiKey::A, c.s.mod());
    c.s.press(UiKey::C, c.s.mod());
    CHECK(c.s.clipboard.get() == c.editor.text());
    // Escape lets go of the selection, a second one lets the next Tab leave.
    c.s.press(UiKey::Escape);
    CHECK(c.editor.caret().empty());
    CHECK(c.view().value.at("lines") == 4);
    const std::string before = c.editor.text();
    c.s.press(UiKey::Escape);
    c.s.press(UiKey::Tab);
    CHECK(c.editor.text() == before);
    CHECK(c.s.ui.focus() != "test/code/view");
}

TEST_CASE("toolui text editor: submitting, read only and AltGr") {
    Code c("abc");
    c.s.press(UiKey::Enter, c.s.mod());
    CHECK(c.submits == 1);
    CHECK(c.editor.text() == "abc");
    // AltGr is Ctrl+Alt: it types, it is no chord.
    c.editor.set_caret(3);
    c.s.press(UiKey::A, std::uint8_t(mods::kCtrl | mods::kAlt));
    CHECK(c.editor.caret().empty());
    c.props.readOnly = true;
    c.rest();
    c.s.type("x");
    c.s.press(UiKey::Backspace);
    CHECK(c.editor.text() == "abc");
    c.s.press(UiKey::A, c.s.mod());
    CHECK(c.editor.selected_text() == "abc");
}

TEST_CASE("toolui text editor: the pointer places, takes words and lines, drags and adds carets") {
    Code c("alpha beta gamma\nsecond line here\nthird");
    const fa::Vec2 inBeta = c.point(8);
    const fa::Vec2 inSecond = c.point(c.editor.buffer().line_start(1) + 9);
    c.editor.set_caret(0);
    c.press_at(inBeta, 10.0);
    CHECK(c.editor.caret().head == 8);
    CHECK(c.editor.caret().empty());
    c.press_at(inBeta, 10.1);
    CHECK(c.editor.selected_text() == "beta");
    c.press_at(inBeta, 10.2);
    CHECK(c.editor.selected_text() == "alpha beta gamma\n");
    c.press_at(inBeta, 20.0);
    c.press_at(inSecond, 30.0, mods::kShift);
    CHECK(c.editor.selected_text() == "ta gamma\nsecond li");
    CHECK(drawn(c.canvas().under, c.s.theme.color(ColorRole::Selected)));
    c.press_at(inBeta, 40.0);
    c.press_at(inSecond, 50.0, mods::kAlt);
    CHECK(c.editor.carets().size() == 2);
    CHECK(c.canvas().carets.size() == 2);
    // A drag selects from where it began.
    c.editor.set_caret(0);
    c.s.frame();
    c.s.drag(inBeta, inSecond);
    CHECK(c.editor.caret().anchor == 8);
    CHECK(c.editor.caret().head == c.editor.buffer().line_start(1) + 9);
    // The numbers are the margin: a press there is the host's.
    const fa::Rect r = c.view().rect;
    c.press_at({r.x + 4.0f, inSecond.y}, 60.0);
    CHECK(c.margins == 1);
    CHECK(c.margin == 1);
}

TEST_CASE("toolui text editor: a drag past the bottom scrolls") {
    Code c(lines_of(500));
    const fa::Vec2 from = c.point(0);
    const fa::Rect r = c.view().rect;
    c.s.ui.feed(InputEvent::move(from.x, from.y, 1.0));
    c.s.ui.feed(InputEvent::down(from.x, from.y, 1.0));
    c.s.frame();
    c.s.ui.feed(InputEvent::move(from.x + 30.0f, r.y + r.h + 40.0f, 1.1));
    for (int i = 0; i < 80; ++i) c.s.frame();
    c.s.ui.feed(InputEvent::up(from.x + 30.0f, r.y + r.h + 40.0f, 2.0));
    c.s.frame();
    CHECK(c.editor.buffer().line_of(c.editor.caret().head) > 60);
    CHECK(c.editor.caret().anchor == 0);
    // It stays where it was taken.
    const std::size_t head = c.editor.caret().head;
    c.rest();
    CHECK(c.editor.caret().head == head);
}

TEST_CASE("toolui text editor: what an input method composes is shown at the caret and is not in the text") {
    Code c("ab\ncd");
    c.editor.set_caret(1);
    c.s.frame();
    const fa::Rect plain = c.s.ui.text_input().caret;
    c.s.ui.feed(InputEvent::composition("ni", 2));
    c.s.frame();
    CHECK(c.editor.text() == "ab\ncd");
    bool shown = false;
    for (const CanvasText& text : c.canvas().texts) shown = shown || (text.layout && text.layout->width() > 0);
    CHECK(shown);
    CHECK(c.s.ui.text_input().caret.x > plain.x);
    CHECK(c.s.ui.text_input().caret.y == plain.y);
    c.s.ui.feed(InputEvent::composition("", 0));
    c.s.frame();
    CHECK(c.s.ui.text_input().caret.x == plain.x);
    c.s.ui.feed(InputEvent::composition("ni", 2));
    c.s.frame();
    c.s.ui.feed(InputEvent::commit("\xE4\xBD\xA0"));
    c.s.frame();
    CHECK(c.editor.text() == "a\xE4\xBD\xA0"
                             "b\ncd");
    c.s.press(UiKey::Z, c.s.mod());
    CHECK(c.editor.text() == "ab\ncd");
}

TEST_CASE("toolui text editor: the spaces swallowed at a wrap show as selected") {
    Code c("aaaaaaaaaaaaaaaaaaaaaaaa          bbbbbbbbbbbbbbbbbbbbbbbb");
    c.props.wrap = true;
    c.props.lineNumbers = false;
    c.s.width = 260;
    c.rest();
    c.editor.select(27, 31);  // spaces alone, some of them past the first row's end
    c.s.frame();
    CHECK(drawn(c.canvas().under, c.s.theme.color(ColorRole::Selected)));
}

TEST_CASE("toolui text editor: a large paste is one step, and one line a caret") {
    Code c("one\ntwo");
    std::string big;
    for (int i = 0; i < 100'000; ++i) big += "pasted line " + std::to_string(i) + "\n";
    c.s.clipboard.set(big);
    c.editor.set_caret(0);
    c.s.press(UiKey::V, c.s.mod());
    CHECK(c.editor.buffer().line_count() == 100'002);
    c.s.press(UiKey::Z, c.s.mod());
    CHECK(c.editor.text() == "one\ntwo");
    c.editor.set_caret(3);
    c.editor.add_caret(c.editor.buffer().size());
    c.s.clipboard.set("A\nB");
    c.s.press(UiKey::V, c.s.mod());
    CHECK(c.editor.text() == "oneA\ntwoB");
}

TEST_CASE("toolui text editor: find, replace and go to line") {
    Code c("cat dog cat\ncat");
    c.editor.set_caret(0);
    c.s.press(UiKey::F, c.s.mod());
    c.rest();
    REQUIRE(c.s.has("code/bar/find/text"));
    CHECK(c.s.ui.focus() == "test/code/bar/find/text");
    c.s.type("cat");
    c.rest();
    c.s.press(UiKey::Enter);
    c.rest();
    CHECK(c.editor.caret().begin() == 0);
    CHECK(c.editor.selected_text() == "cat");
    c.s.press(UiKey::Enter);
    c.rest();
    CHECK(c.editor.caret().begin() == 8);
    c.s.press(UiKey::Enter, mods::kShift);
    c.rest();
    CHECK(c.editor.caret().begin() == 0);
    c.s.press(UiKey::Escape);
    c.rest();
    CHECK_FALSE(c.s.has("code/bar"));
    CHECK(c.s.ui.focus() == "test/code/view");

    const bool mac = c.s.ui.input_settings().mac;
    c.editor.set_caret(0);
    c.s.press(mac ? UiKey::F : UiKey::H, mac ? std::uint8_t(mods::kSuper | mods::kAlt) : mods::kCtrl);
    c.rest();
    REQUIRE(c.s.has("code/bar/replace/with"));
    c.s.focus("code/bar/replace/with");
    c.s.type("bird");
    c.rest();
    c.s.click_on("code/bar/replace/all");
    c.rest();
    CHECK(c.editor.text() == "bird dog bird\nbird");
    CHECK(c.s.has("code/bar/status"));
    c.s.click_on("code/bar/find/close");
    c.rest();
    CHECK_FALSE(c.s.has("code/bar"));
    c.s.press(UiKey::Z, c.s.mod());
    CHECK(c.editor.text() == "cat dog cat\ncat");

    c.editor.set_caret(0);
    c.s.press(UiKey::G, mods::kCtrl);
    c.rest();
    c.s.type("2");
    c.s.press(UiKey::Enter);
    c.rest();
    CHECK(c.editor.buffer().line_of(c.editor.caret().head) == 1);
    CHECK_FALSE(c.s.has("code/bar"));
    CHECK(c.s.ui.focus() == "test/code/view");
}

TEST_CASE("toolui text editor: diagnostics, marks, hints and the word under the pointer") {
    Code c("local alpha = beta\nprint(alpha)");
    const std::vector<TextDiagnostic> diagnostics{{14, 18, "unknown name", false}};
    const std::vector<TextMark> marks{{1, ColorRole::Danger, "a breakpoint"}};
    const std::vector<TextHint> hints{{0, "= 3"}};
    c.props.diagnostics = diagnostics;
    c.props.marks = marks;
    c.props.hints = hints;
    c.props.hover = true;
    c.rest();
    CHECK(drawn(c.canvas().over, c.s.theme.color(ColorRole::Danger)));
    const fa::Vec2 inBeta = c.point(15);
    c.s.ui.feed(InputEvent::move(inBeta.x, inBeta.y));
    c.rest();
    CHECK(c.s.ui.tooltip_of(fa::toolui::NodeIndex(&c.view() - &c.s.ui.node(0))) == "unknown name");
    REQUIRE(c.result.hover);
    CHECK(c.result.hover->word == "beta");
    CHECK(c.result.hover->begin == 14);
    CHECK(c.result.hover->rect.w > 0);
}

TEST_CASE("toolui text editor: a new editor at the same address starts the view again") {
    Code c(lines_of(20));
    c.s.press(UiKey::F, c.s.mod());
    c.rest();
    REQUIRE(c.s.has("code/bar"));
    c.editor = TextEditor{};
    REQUIRE(c.editor.set_text(lines_of(300)));
    c.rest();
    CHECK_FALSE(c.s.has("code/bar"));
}

TEST_CASE("toolui text editor: a tree of another editor starts again") {
    TextEditor first, second;
    first.set_text(lines_of(300));
    second.set_text("short");
    TextEditor* shown = &first;
    TextEditorProps props;
    props.name = literal_text("Code");
    Stage s([&](Ui& ui) { text_editor(ui, "code", *shown, props); });
    s.focus("code/view");
    s.press(UiKey::End, s.mod());
    s.frame();
    shown = &second;
    s.frame();
    s.frame();
    REQUIRE(s.at("code/view").canvas);
    CHECK(s.at("code/view").canvas->texts.size() == 2);  // the number and the line
}

namespace {

struct Chat {
    std::string value;
    TextAreaProps props;
    TextAreaResult result;
    int commits = 0, cancels = 0, submits = 0;
    std::string sent;

    void declare(Ui& ui) {
        props.value = value;
        result = text_area(ui, "chat", props);
        value = result.value;
        commits += result.committed ? 1 : 0;
        cancels += result.cancelled ? 1 : 0;
        if (result.submitted) {
            ++submits;
            sent = result.value;
        }
    }
};

}  // namespace

TEST_CASE("toolui text area: Enter sends, Shift+Enter is a new line, Escape brings back what was") {
    Chat chat;
    chat.props.name = literal_text("Message");
    chat.props.submitOnEnter = true;
    Stage s([&](Ui& ui) {
        chat.declare(ui);
        ui.leaf("after", toolui_test::button());
    });
    s.focus("chat");
    s.type("hi");
    s.press(UiKey::Enter, mods::kShift);
    s.type("there");
    CHECK(chat.value == "hi\nthere");
    CHECK(chat.commits == 0);
    s.press(UiKey::Enter);
    CHECK(chat.submits == 1);
    CHECK(chat.commits == 1);
    CHECK(chat.sent == "hi\nthere");
    CHECK(edits(s.ui) == "begin \"\"\nchange \"hi\\nthere\"\ncommit \"hi\\nthere\"\n");

    s.type("!");
    s.press(UiKey::Escape);
    CHECK(chat.value == "hi\nthere");
    CHECK(chat.cancels == 1);
    CHECK(chat.commits == 1);
    CHECK(edits(s.ui) == "begin \"hi\\nthere\"\nchange \"hi\\nthere!\"\ncancel \"hi\\nthere\"\n");
    CHECK(s.ui.focus() != "");
    s.press(UiKey::Escape);  // nothing left to give up: the keyboard leaves the box
    CHECK(s.ui.focus() == "");
    CHECK(chat.cancels == 1);
    s.focus("chat");

    // The caller empties it, as a chat does after sending.
    chat.value = "";
    s.frame();
    CHECK(s.at("chat").value == "");
    s.type("a");
    CHECK(chat.value == "a");
    s.press(UiKey::Tab);
    CHECK(s.ui.focus() == "test/after");
    CHECK(chat.commits == 2);
    CHECK(edits(s.ui) == "begin \"\"\nchange \"a\"\ncommit \"a\"\n");
    chat.value = "from outside";
    s.frame();
    CHECK(s.at("chat").value == "from outside");
}

TEST_CASE("toolui text area: it grows with its text up to a limit, and takes no more than maxLength") {
    Chat chat;
    chat.props.name = literal_text("Message");
    chat.props.rows = 2;
    chat.props.maxRows = 4;
    chat.props.maxLength = 20;
    Stage s([&](Ui& ui) {
        ui.column("panel");
        chat.declare(ui);
        ui.close();
    });
    s.frame();
    const float two = s.at("panel/chat").rect.h;
    s.focus("panel/chat");
    s.type("a");
    s.press(UiKey::Enter);
    s.press(UiKey::Enter);
    s.frame();
    const float three = s.at("panel/chat").rect.h;
    CHECK(three > two);
    for (int i = 0; i < 6; ++i) s.press(UiKey::Enter);
    s.frame();
    const float four = s.at("panel/chat").rect.h;
    CHECK(four > three);
    CHECK(four < three * 1.6f);
    s.press(UiKey::A, s.mod());
    s.type("0123456789012345678901234567890");
    CHECK(chat.value == "01234567890123456789");
}

TEST_CASE("toolui text area: it is the same from data") {
    toolui_test::check_same_as_data(
        [](Ui& ui) {
            TextAreaProps props;
            props.name = literal_text("Notes");
            props.value = "a\nb";
            props.placeholder = literal_text("Say something");
            text_area(ui, "notes", props);
        },
        R"({"kind": "textArea", "id": "notes", "name": "Notes",
            "props": {"value": "a\nb", "placeholder": "Say something"}})");
}

// The numbers of docs/design/TOOLUI_TEXT.md, from a Release build: a frame is the build and the drawing list, what the
// processor does between an input and the upload.
TEST_CASE("toolui text editor: what a frame costs in a file of 100000 lines") {
    TextEditor editor;
    editor.set_text(lines_of(100'000));
    TextEditorProps props;
    props.name = literal_text("Code");
    props.tokenizer = std::make_shared<Counting>();
    Stage s([&](Ui& ui) { text_editor(ui, "code", editor, props); });
    s.ui.set_font(fa::render::UiFont::system(fa::SystemFontRole::Interface));
    s.ui.set_mono_font(fa::render::UiFont::system(fa::SystemFontRole::Monospace));
    s.width = 2880;
    s.height = 1800;
    s.scale = 2.0f;
    IconAtlas icons;
    icons.attach(5);
    fa::render::UiGlyphAtlas glyphs;
    std::vector<fa::render::UiGlyphQuad> scratch;
    DrawList list;
    const auto frame = [&] {
        s.frame();
        glyphs.begin_frame();
        icons.begin_frame();
        list.begin({s.width, s.height, s.scale}, icons.white());
        paint(s.ui, list, icons, glyphs, scratch);
    };
    for (int i = 0; i < 4; ++i) frame();
    s.focus("code/view");
    editor.go_to_line(50'000);
    for (int i = 0; i < 200; ++i) frame();  // the colours get there

    std::vector<double> times;
    const auto measure = [&](int count, const std::function<void(int)>& act) {
        times.clear();
        for (int i = 0; i < count; ++i) {
            const auto from = std::chrono::steady_clock::now();
            act(i);
            frame();
            times.push_back(std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - from).count());
        }
        std::sort(times.begin(), times.end());
    };
    const auto report = [&](const char* what) {
        MESSAGE(std::string(what) << ": median " << times[times.size() / 2] << " ms, 99th "
                                  << times[times.size() * 99 / 100] << " ms, worst " << times.back() << " ms");
        CHECK(times[times.size() / 2] < 100.0);  // far above the budget: a loaded machine and a debug build
    };
    measure(300, [&](int i) { s.ui.feed(InputEvent::typed(i % 40 == 39 ? " " : "a")); });
    report("typing");
    const fa::Vec2 at = toolui_test::middle(s, "code/view");
    measure(300, [&](int i) { s.ui.feed(InputEvent::wheel(at.x, at.y, 0.0f, i < 150 ? 1.0f : -1.0f)); });
    report("scrolling");
    measure(300, [&](int) { s.ui.feed(InputEvent::key_down(UiKey::Down)); });
    report("moving the caret down");
    // A comment opened high up: every state below changes, a slice a frame.
    editor.go_to_line(10);
    frame();
    s.type("/*");
    editor.go_to_line(90'000);
    measure(80, [](int) {});
    report("colouring after a comment was opened");
    s.press(UiKey::F, s.mod());
    frame();
    s.type("nowhere to be found");
    frame();
    s.press(UiKey::Enter);
    measure(80, [](int) {});
    report("searching");
}
