// The field the AI Assistant is written to, headless: sending and new lines, what Run and Stop say when they cannot,
// a draft written by the host, earlier messages, pictures (pasted, dropped, removed) and the height of the field.
#include <doctest.h>

#include <array>
#include <filesystem>
#include <string>
#include <vector>

#include "ai_composer.h"
#include "fa/platform/clipboard.h"
#include "shell.h"

namespace stdfs = std::filesystem;
namespace toolui = fa::toolui;
using fa::editor::AiComposer;
using fa::editor::AiComposerHost;
using fa::editor::AiComposerState;
using fa::editor::ChatAttachment;
using fa::editor::ChatItem;
using toolui::InputEvent;
using toolui::UiKey;

namespace {

struct Board : fa::Clipboard {
    std::string text;
    bool supported() const override { return true; }
    std::string get() override { return text; }
    void set(const std::string& value) override { text = value; }
};

struct Window {
    stdfs::path dir;
    fa::editor::Shell shell;
    AiComposer composer;
    AiComposerHost host;
    AiComposerState state;
    std::string draft;
    std::vector<ChatItem> items;
    std::vector<ChatAttachment> pending;
    Board board;
    std::array<bool, fa::editor::kShellPanels> on{};
    std::array<bool*, fa::editor::kShellPanels> flags{};
    std::vector<std::string> sent, attached;
    std::vector<std::size_t> removed;
    int stops = 0, picks = 0, pastes = 0, sessions = 0;
    double time = 0.0;
    static constexpr float kWidth = 1024.0f, kHeight = 642.0f;

    explicit Window(const char* name)
        : dir(stdfs::temp_directory_path() / name),
          shell((stdfs::remove_all(dir), stdfs::create_directories(dir), dir / "layout.json"), dir / "missing.ini",
                {}) {
        for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &on[i];
        host.send = [this](const std::string& text) { sent.push_back(text); };
        host.stop = [this] { ++stops; };
        host.pickPicture = [this] { ++picks; };
        host.pastePicture = [this] { ++pastes; };
        host.attach = [this](const std::string& path) { attached.push_back(path); };
        host.attachSession = [this] { ++sessions; };
        host.removePending = [this](std::size_t i) { removed.push_back(i); };
        shell.ui().set_clipboard(&board);
        settle();
    }
    ~Window() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }

    void frame() {
        state.chat = "one";
        state.draft = &draft;
        state.items = items;
        state.pending = pending;
        shell.sync(flags);
        shell.begin(int(kWidth), int(kHeight), 1.0f, 0.0f);
        toolui::Ui& ui = shell.ui();
        toolui::NodeDesc area;
        area.layout.width = 420.0f;
        area.layout.height = 500.0f;
        area.layout.shrink = 0.0f;
        ui.open("ai", area);
        composer.declare(ui, "composer", state, host);
        ui.close();
        shell.end(flags);
    }
    void settle() {
        for (int i = 0; i < 6; ++i) frame();
    }
    bool still() {
        toolui::Ui& ui = shell.ui();
        const toolui::FrameNeed need = ui.next_frame(ui.now() + 100.0, {int(kWidth), int(kHeight), 1.0f});
        return !need.build && !need.draw && need.wakeIn < 0.0;
    }
    void send(const InputEvent& event) {
        (void)shell.ui().feed(event);
        settle();
    }
    void press(UiKey key, std::uint8_t modifiers = 0) {
        send(InputEvent::key_down(key, modifiers, time));
        send(InputEvent::key_up(key, modifiers));
    }
    std::uint8_t command() {
        return shell.ui().input_settings().mac ? toolui::mods::kSuper : toolui::mods::kCtrl;
    }
    void type(const std::string& text) { send(InputEvent::typed(text)); }
    void click(const toolui::Node& node, toolui::PointerButton button = toolui::PointerButton::Primary) {
        const float x = node.rect.x + node.rect.w * 0.5f, y = node.rect.y + node.rect.h * 0.5f;
        time += 1.0;
        send(InputEvent::move(x, y, time));
        send(InputEvent::down(x, y, time, button));
        send(InputEvent::up(x, y, time, button));
    }
    const toolui::Node* find(toolui::Role role, const std::string& name) {
        const auto found = shell.ui().find(role, name);
        return found.empty() ? nullptr : found.front();
    }
    const toolui::Node& button(const std::string& name) {
        const toolui::Node* n = find(toolui::Role::Button, name);
        REQUIRE(n);
        return *n;
    }
    void focus() {
        composer.focus();
        shell.ui().invalidate();
        settle();
    }
};

}  // namespace

TEST_CASE("the AI composer: still, it asks for no frame") {
    Window window("fa_ai_composer_still");
    const std::vector<fa::editor::AiPlanRow> plan{{"5 hours  40% used", 0.4f, "resets in 2 h", "As of 10:00"}};
    window.state.plan = plan;
    window.state.provider = "Claude Code";
    window.pending = {{"a.png", "a.png"}};
    window.draft = "half a message";
    window.settle();
    CHECK(window.still());
    CHECK(window.find(toolui::Role::Text, "a.png"));
    CHECK(window.find(toolui::Role::Text, "5 hours  40% used"));
}

TEST_CASE("the AI composer: Enter sends, Shift+Enter and Ctrl+Enter start a new line") {
    Window window("fa_ai_composer_send");
    window.focus();
    window.type("first");
    CHECK(window.draft == "first");
    window.press(UiKey::Enter, toolui::mods::kShift);
    window.type("second");
    window.press(UiKey::Enter, window.command());
    window.type("third");
    CHECK(window.sent.empty());
    CHECK(window.draft == "first\nsecond\nthird");
    window.press(UiKey::Enter);
    CHECK(window.sent == std::vector<std::string>{"first\nsecond\nthird"});
    CHECK(window.draft.empty());
    CHECK(window.still());
}

TEST_CASE("the AI composer: Run and Stop only when they can, and they say why not") {
    Window window("fa_ai_composer_disabled");
    CHECK_FALSE(window.button("Run").enabled);
    CHECK_FALSE(window.button("Stop").enabled);
    window.draft = "do it";
    window.settle();
    CHECK(window.button("Run").enabled);
    window.state.gameRuns = true;
    window.shell.ui().invalidate();
    window.settle();
    CHECK_FALSE(window.button("Run").enabled);
    window.focus();
    window.press(UiKey::Enter);
    CHECK(window.sent.empty());
    CHECK(window.draft == "do it");
    window.state.gameRuns = false;
    window.state.running = true;
    window.shell.ui().invalidate();
    window.settle();
    CHECK_FALSE(window.button("Run").enabled);
    window.click(window.button("Stop"));
    CHECK(window.stops == 1);
    window.state.running = false;
    window.state.atCap = 2;
    window.shell.ui().invalidate();
    window.settle();
    CHECK_FALSE(window.button("Run").enabled);
    window.state.atCap = 0;
    window.shell.ui().invalidate();
    window.settle();
    window.click(window.button("Run"));
    CHECK(window.sent == std::vector<std::string>{"do it"});
}

TEST_CASE("the AI composer: what the host writes is in the field, and the keyboard goes after it") {
    Window window("fa_ai_composer_handoff");
    window.draft = "fix this error";
    window.focus();
    window.type(" please");
    CHECK(window.draft == "fix this error please");
}

TEST_CASE("the AI composer: Up and Down bring earlier messages back") {
    Window window("fa_ai_composer_recall");
    for (const char* text : {"one", "two"}) {
        ChatItem said;
        said.kind = ChatItem::Kind::User;
        said.text = text;
        window.items.push_back(said);
        ChatItem answer;
        answer.kind = ChatItem::Kind::Assistant;
        answer.text = "ok";
        window.items.push_back(answer);
    }
    window.focus();
    window.press(UiKey::Up);
    CHECK(window.draft == "two");
    window.press(UiKey::Up);
    CHECK(window.draft == "one");
    window.press(UiKey::Up);
    CHECK(window.draft == "one");
    window.press(UiKey::Down);
    CHECK(window.draft == "two");
    window.press(UiKey::Down);
    CHECK(window.draft.empty());
    window.type("mine");
    window.press(UiKey::Up);  // a message being written is not thrown away
    CHECK(window.draft == "mine");
}

TEST_CASE("the AI composer: the buttons, pictures dropped or pasted and the menu of the field") {
    Window window("fa_ai_composer_pictures");
    window.pending = {{"a.png", "a.png"}, {"b.png", "b.png"}};
    window.settle();
    window.click(window.button("Attach image..."));
    window.click(window.button("Attach last play session"));
    CHECK(window.picks == 1);
    CHECK(window.sessions == 1);
    const auto removes = window.shell.ui().find(toolui::Role::Button, "Remove");
    REQUIRE(removes.size() == 2);
    window.click(*removes[1]);
    CHECK(window.removed == std::vector<std::size_t>{1});

    window.focus();
    window.press(UiKey::V, window.command());  // nothing to paste as text: perhaps a picture
    CHECK(window.pastes == 1);
    window.board.text = "words";
    window.press(UiKey::V, window.command());
    CHECK(window.pastes == 1);
    CHECK(window.draft == "words");

    const toolui::Node* field = window.find(toolui::Role::TextField, "Message to the assistant");
    REQUIRE(field);
    window.shell.ui().drop_files({"c.png", "d.txt"}, field->rect.x + 5.0f, field->rect.y + 5.0f);
    window.settle();
    CHECK(window.attached == std::vector<std::string>{"c.png", "d.txt"});

    window.press(UiKey::A, window.command());
    window.click(*window.find(toolui::Role::TextField, "Message to the assistant"),
                 toolui::PointerButton::Secondary);
    const toolui::Node* cut = window.find(toolui::Role::MenuItem, "Cut");
    REQUIRE(cut);
    window.board.text.clear();
    window.click(*cut);
    CHECK(window.board.text == "words");
    CHECK(window.draft.empty());
}

TEST_CASE("the AI composer: the field grows with its text, or keeps the height it was given") {
    Window window("fa_ai_composer_height");
    const toolui::Node* grip = window.find(toolui::Role::Splitter, "Height of the message box");
    REQUIRE(grip);
    window.shell.ui().set_focus(grip->id);  // Tab reaches it
    window.settle();
    CHECK(window.composer.height() == 0.0f);
    window.press(UiKey::Up);
    const float taller = window.composer.height();
    CHECK(taller > 0.0f);
    window.press(UiKey::Up);
    CHECK(window.composer.height() > taller);
    // Dragged upwards, it is taller by what the pointer went.
    grip = window.find(toolui::Role::Splitter, "Height of the message box");
    const float x = grip->rect.x + grip->rect.w * 0.5f, y = grip->rect.y + grip->rect.h * 0.5f;
    const float before = window.composer.height();
    window.time += 1.0;
    window.send(InputEvent::move(x, y, window.time));
    window.send(InputEvent::down(x, y, window.time, toolui::PointerButton::Primary));
    window.send(InputEvent::move(x, y - 40.0f, window.time));
    window.send(InputEvent::up(x, y - 40.0f, window.time, toolui::PointerButton::Primary));
    CHECK(window.composer.height() > before + 30.0f);
    CHECK(window.still());
}
