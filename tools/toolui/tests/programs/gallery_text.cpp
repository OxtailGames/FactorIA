// The editor of several lines and the text area: colours, a selection over them, marks, a diagnostic, a hint, soft wrap,
// the find bar, and the field of several lines at rest, empty, off and grown.
#include "gallery_text.h"

#include <algorithm>
#include <cctype>
#include <memory>
#include <string>
#include <string_view>
#include <vector>

#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/text.h"

namespace toolui_gallery {

using namespace fa::toolui;

namespace {

// Enough of a language to show every colour.
class Script final : public TextTokenizer {
public:
    int tokenize(std::string_view line, int state, std::vector<TextToken>& out) const override {
        const auto add = [&](std::size_t from, std::size_t to, SyntaxRole role) {
            out.push_back({std::uint32_t(from), std::uint32_t(to), role});
        };
        const auto word = [&](std::size_t i) {
            return i < line.size() && (std::isalnum(static_cast<unsigned char>(line[i])) || line[i] == '_');
        };
        for (std::size_t i = 0; i < line.size();) {
            const std::size_t from = i;
            if (line.compare(i, 2, "--") == 0) {
                add(i, line.size(), SyntaxRole::Comment);
                break;
            }
            if (line[i] == '"') {
                const std::size_t close = line.find('"', i + 1);
                i = close == std::string_view::npos ? line.size() : close + 1;
                add(from, i, SyntaxRole::String);
            } else if (word(i)) {
                while (word(i)) ++i;
                const std::string_view name = line.substr(from, i - from);
                if (std::isdigit(static_cast<unsigned char>(line[from])))
                    add(from, i, SyntaxRole::Number);
                else if (name == "local" || name == "function" || name == "end" || name == "if" || name == "then" ||
                         name == "return")
                    add(from, i, SyntaxRole::Keyword);
                else if (i < line.size() && line[i] == '(')
                    add(from, i, SyntaxRole::Function);
                else if (std::isupper(static_cast<unsigned char>(line[from])))
                    add(from, i, SyntaxRole::Type);
            } else {
                if (std::string_view("=+-*/<>(){}.,:").find(line[i]) != std::string_view::npos)
                    add(i, i + 1, SyntaxRole::Punctuation);
                ++i;
            }
        }
        return state;
    }
};

const char* const kSource = "-- The player: moves, and jumps when it stands.\n"
                            "local Vector = require(\"math.vector\")\n"
                            "\n"
                            "function Player:update(dt)\n"
                            "    local speed = 12.5\n"
                            "    if self.grounded then\n"
                            "        self.velocity = Vector.new(speed, 0)\n"
                            "        self:jump(jumpHeigth)\n"
                            "    end\n"
                            "    return self.velocity * dt\n"
                            "end\n";

TextEditor& editor_of(Ui& ui, const char* key, const std::string& text) {
    struct Held {
        TextEditor editor;
        bool loaded = false;
    };
    Held& held = ui.state<Held>(ui.child_id(key));
    if (!held.loaded) {
        held.editor.options = {};
        held.editor.set_text(text);
        held.loaded = true;
    }
    return held.editor;
}

void caption(Ui& ui, std::string_view key, const char* text) {
    label(ui, key, {.text = literal_text(text), .dim = true, .font = FontStep::Small});
}

NodeDesc column_of(float width, Space gap = Space::X4) {
    NodeDesc desc;
    desc.layout.width = width;
    desc.layout.gap = gap;
    desc.layout.shrink = 0.0f;
    return desc;
}

void code(Ui& ui) {
    static const auto tokenizer = std::make_shared<Script>();
    ui.open("code", column_of(560));
    caption(ui, "title", "Code: colours, a selection, a warning, a mark, a hint, the keyboard");
    TextEditor& editor = editor_of(ui, "one", kSource);
    const std::string_view source = kSource;
    const std::size_t wrong = source.find("jumpHeigth");
    static std::vector<TextDiagnostic> diagnostics;
    diagnostics = {{wrong, wrong + 10, "unknown name \"jumpHeigth\": did you mean \"jumpHeight\"?", false}};
    static const std::vector<TextMark> marks{{6, ColorRole::Danger, "Breakpoint"}};
    static const std::vector<TextHint> hints{{4, "= 12.5"}};
    TextEditorProps props;
    props.name = literal_text("Script");
    props.tokenizer = tokenizer;
    props.diagnostics = diagnostics;
    props.marks = marks;
    props.hints = hints;
    props.layout.height = 300;
    text_editor(ui, "one", editor, props);
    caption(ui, "wraps", "Soft wrap with the find bar, out of focus");
    TextEditor& wrapped =
        editor_of(ui, "two",
                  "A note with a long paragraph that does not fit in one row and goes on to the next, "
                  "where the word paragraph is found again.\n\n"
                  "Second paragraph: may\xC3\xBAsculas and \xD7\xA9\xD7\x9C\xD7\x95\xD7\x9D, "
                  "right to left.");
    TextEditorProps prose;
    prose.name = literal_text("Note");
    prose.wrap = true;
    prose.monospace = false;
    prose.layout.height = 260;
    text_editor(ui, "two", wrapped, prose);
    ui.close();
}

void areas(Ui& ui) {
    ui.open("areas", column_of(320, Space::X8));
    const auto area = [&](const char* key, const char* title, const char* value, bool enabled) {
        caption(ui, std::string(key) + "-title", title);
        TextAreaProps props;
        props.name = literal_text(title);
        props.value = value;
        props.placeholder = literal_text("Write a message");
        props.submitOnEnter = true;
        props.enabled = enabled;
        if (!enabled) props.reason = literal_text("Not while the game runs");
        text_area(ui, key, props);
    };
    area("empty", "Empty", "", true);
    area("filled", "With text", "Make the jump higher and add a sound when it lands.", true);
    area("long", "Grown to its limit", "one\ntwo\nthree\nfour\nfive\nsix\nseven\neight\nnine\nten\neleven", true);
    area("off", "Off", "It cannot be written in now.", false);
    ui.close();
}

}  // namespace

void text_page(Ui& ui) {
    NodeDesc page = column_of(kAuto, Space::X16);
    page.layout.direction = Direction::Row;
    page.layout.paddingX = page.layout.paddingY = Space::X12;
    ui.open("page", page);
    code(ui);
    areas(ui);
    ui.close();
}

void text_page_states(Ui& ui, const Theme& theme, int width, int height, float scale) {
    const auto build = [&](int times) {
        for (int i = 0; i < times; ++i) {
            ui.begin({width, height, scale}, theme);
            text_page(ui);
            ui.end();
        }
    };
    const std::uint8_t mod = ui.input_settings().mac ? mods::kSuper : mods::kCtrl;
    build(2);
    ui.set_focus("text/page/code/two/view");
    build(1);
    ui.feed(InputEvent::key_down(UiKey::F, mod));
    build(3);
    ui.feed(InputEvent::typed("paragraph"));
    build(2);
    ui.feed(InputEvent::key_down(UiKey::Enter));
    build(2);
    // The other one takes the keyboard, with a selection across two colours.
    ui.set_focus("text/page/code/one/view");
    build(1);
    ui.feed(InputEvent::key_down(UiKey::Home, mod));
    for (int i = 0; i < 4; ++i) ui.feed(InputEvent::key_down(UiKey::Down));
    for (int i = 0; i < 10; ++i) ui.feed(InputEvent::key_down(UiKey::Right));
    ui.feed(InputEvent::key_down(UiKey::Down, mods::kShift));
    build(2);
}

}  // namespace toolui_gallery
