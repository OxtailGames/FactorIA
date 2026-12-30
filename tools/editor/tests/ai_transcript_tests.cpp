// The AI Assistant's conversation on screen, headless: what a still one costs, what a long one costs, following a reply
// as it arrives, staying where it was read, selecting and copying across blocks, folding and links.
#include <doctest.h>

#include <algorithm>
#include <array>
#include <filesystem>
#include <memory>
#include <string>
#include <vector>

#include "ai_transcript.h"
#include "fa/platform/clipboard.h"
#include "shell.h"

namespace stdfs = std::filesystem;
namespace toolui = fa::toolui;
using fa::Json;
using fa::editor::AiConversation;
using fa::editor::AiTranscript;
using fa::editor::AiTranscriptHost;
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

ChatItem said(ChatItem::Kind kind, std::string text) {
    ChatItem c;
    c.kind = kind;
    c.text = std::move(text);
    return c;
}

struct Window {
    stdfs::path dir;
    fa::editor::Shell shell;
    std::vector<ChatItem> items;
    AiConversation conversation;
    AiTranscript view;
    AiTranscriptHost host;
    Board board;
    std::array<bool, fa::editor::kShellPanels> on{};
    std::array<bool*, fa::editor::kShellPanels> flags{};
    std::vector<std::string> opened;
    double time = 0.0;
    float scale = 1.0f;
    static constexpr float kWidth = 1024.0f, kHeight = 642.0f;

    explicit Window(const char* name)
        : dir(stdfs::temp_directory_path() / name),
          shell((stdfs::remove_all(dir), stdfs::create_directories(dir), dir / "layout.json"), dir / "missing.ini",
                {}) {
        for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &on[i];
        host.isLink = [](const std::string& target) { return target.ends_with(".js"); };
        host.openLink = [this](const std::string& target) { opened.push_back(target); };
        host.fold = [this](std::size_t block, bool open) { conversation.set_open(block, open, items); };
        shell.ui().set_clipboard(&board);
    }
    ~Window() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }

    void frame() {
        conversation.sync(items);
        shell.sync(flags);
        shell.begin(int(kWidth * scale), int(kHeight * scale), scale, 0.0f);
        toolui::Ui& ui = shell.ui();
        toolui::NodeDesc area;
        area.layout.width = 420.0f;
        area.layout.height = 500.0f;
        area.layout.shrink = 0.0f;
        ui.open("ai", area);
        view.declare(ui, "transcript", conversation, host);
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
    std::uint8_t command() { return shell.ui().input_settings().mac ? toolui::mods::kSuper : toolui::mods::kCtrl; }
    void click(float x, float y) {
        time += 1.0;
        send(InputEvent::move(x, y, time));
        send(InputEvent::down(x, y, time, toolui::PointerButton::Primary));
        send(InputEvent::up(x, y, time, toolui::PointerButton::Primary));
    }
    void click(const toolui::Node& node) { click(node.rect.x + node.rect.w * 0.5f, node.rect.y + node.rect.h * 0.5f); }
    const toolui::Node* find(toolui::Role role, const std::string& name) {
        const auto found = shell.ui().find(role, name);
        return found.empty() ? nullptr : found.front();
    }
    // The text node whose name starts with `text`.
    const toolui::Node* said_node(const std::string& text) {
        for (const toolui::Node& n : shell.ui().nodes())
            if (n.kind == "aiText" && n.name.starts_with(text)) return &n;
        return nullptr;
    }
    void wheel(float dy) {
        time += 1.0;
        send(InputEvent::wheel(100.0f, 200.0f, 0.0f, dy, false, time));
    }
    void talk(int messages) {
        for (int i = 0; i < messages; ++i)
            items.push_back(said(i % 2 ? ChatItem::Kind::Assistant : ChatItem::Kind::User,
                                 "message " + std::to_string(i) + "\n\nwith a second paragraph"));
    }
};

}  // namespace

TEST_CASE("the conversation view: still, it asks for no frame") {
    Window window("fa_ai_view_still");
    window.settle();
    CHECK(window.still());  // empty
    CHECK(window.find(toolui::Role::Group, "Conversation"));
    window.talk(30);
    window.settle();
    CHECK(window.said_node("message 29"));  // the newest is in sight
    CHECK(window.view.following());
    CHECK(window.still());
}

TEST_CASE("the conversation view: 2,000 messages make the nodes and the layouts of 40") {
    std::array<std::size_t, 2> nodes{};
    std::array<std::uint64_t, 2> layouts{};
    const std::array<int, 2> counts{40, 2000};
    for (std::size_t n = 0; n < counts.size(); ++n) {
        Window window("fa_ai_view_size");
        window.talk(counts[n]);
        window.settle();
        CHECK(window.said_node("message " + std::to_string(counts[n] - 1)));
        nodes[n] = window.shell.ui().nodes().size();
        layouts[n] = window.view.laid_out();
        CHECK(window.still());
    }
    CHECK(nodes[0] == nodes[1]);
    CHECK(layouts[0] == layouts[1]);
}

TEST_CASE("the conversation view: a piece of a reply lays out the end of it, not what is above") {
    Window window("fa_ai_view_stream");
    window.talk(20);
    window.items.push_back(said(ChatItem::Kind::Assistant, "Start."));
    window.settle();
    const std::uint64_t before = window.view.laid_out();
    for (int i = 0; i < 100; ++i) {
        window.items.back().text += " more words";
        window.frame();
    }
    CHECK(window.view.laid_out() - before <= 110);
    CHECK(window.view.following());
    CHECK(window.said_node("Start. more words"));
}

TEST_CASE("the conversation view: a reply of 1 MB lays out only what is seen") {
    Window window("fa_ai_view_long");
    std::string reply;
    while (reply.size() < (1u << 20)) reply += "Words of a paragraph that goes on for a while, then stops here.\n";
    window.items.push_back(said(ChatItem::Kind::Assistant, std::move(reply)));
    window.settle();
    CHECK(window.view.laid_out() < 30);
    CHECK(window.view.shown() < 8);
    CHECK(window.still());
    // Up to the top and down again, with the bar's keys.
    window.click(100.0f, 200.0f);
    window.press(UiKey::Home);
    CHECK(window.view.first_shown() == 0);
    CHECK_FALSE(window.view.following());
    window.press(UiKey::End);
    CHECK(window.view.following());
    CHECK(window.view.laid_out() < 80);
}

TEST_CASE("the conversation view: what is read stays while more arrives, and the way back counts it") {
    Window window("fa_ai_view_read");
    window.talk(40);
    window.settle();
    window.wheel(-6.0f);
    window.wheel(-6.0f);
    REQUIRE_FALSE(window.view.following());
    const std::size_t first = window.view.first_shown();
    const toolui::Node* read = nullptr;
    std::string name;
    for (const toolui::Node& n : window.shell.ui().nodes())
        if (n.kind == "aiText" && n.rect.y > 60.0f && !read) read = &n, name = n.name;
    REQUIRE(read);
    const float y = read->rect.y;
    window.items.push_back(said(ChatItem::Kind::Assistant, "A reply"));
    window.settle();
    for (int i = 0; i < 30; ++i) window.items.back().text += "\n\nand another paragraph";
    window.settle();
    window.items.push_back(said(ChatItem::Kind::Info, "a note"));
    window.settle();
    CHECK(window.view.first_shown() == first);
    REQUIRE(window.said_node(name));
    CHECK(window.said_node(name)->rect.y == y);
    CHECK(window.view.unseen() == 2);
    const toolui::Node* back = window.find(toolui::Role::Button, "Go to the end (2 new)");
    REQUIRE(back);
    window.click(*back);
    CHECK(window.view.following());
    CHECK(window.said_node("a note"));
    CHECK_FALSE(window.find(toolui::Role::Button, "Go to the end"));
}

TEST_CASE("the conversation view: selecting across blocks and copying") {
    Window window("fa_ai_view_copy");
    window.items = {said(ChatItem::Kind::User, "please"),
                    said(ChatItem::Kind::Assistant, "Some **bold** text.\n\n```js\na();\n```\n")};
    window.settle();
    const toolui::Node* first = window.said_node("please");
    const toolui::Node* last = window.said_node("a();");
    REQUIRE(first);
    REQUIRE(last);
    const float x0 = first->rect.x + 0.5f, y0 = first->rect.y + first->rect.h * 0.5f;
    const float x1 = last->rect.x + last->rect.w - 2.0f, y1 = last->rect.y + last->rect.h * 0.5f;
    window.time += 1.0;
    window.send(InputEvent::move(x0, y0, window.time));
    window.send(InputEvent::down(x0, y0, window.time, toolui::PointerButton::Primary));
    window.send(InputEvent::move(x1, y1, window.time));
    window.send(InputEvent::up(x1, y1, window.time, toolui::PointerButton::Primary));
    CHECK(window.view.has_selection());
    window.press(UiKey::C, window.command());
    CHECK(window.board.text == "please\n\nAssistant\n\nSome bold text.\n\na();");
    CHECK(window.view.selected_text(window.conversation, true) ==
          "please\n\n**Assistant**\n\nSome **bold** text.\n\n```js\na();\n```");
    window.press(UiKey::A, window.command());
    window.press(UiKey::C, window.command());
    CHECK(window.board.text.starts_with("You\n\nplease"));
    CHECK(window.still());
}

TEST_CASE("the conversation view: copying a code block, unfolding a tool call and opening a link") {
    Window window("fa_ai_view_actions");
    ChatItem tool;
    tool.kind = ChatItem::Kind::Tool;
    tool.tool = "scene.create_entity";
    tool.input = Json{{"name", "Box"}};
    tool.done = true;
    tool.result = "made";
    window.items = {said(ChatItem::Kind::Assistant, "See scripts/a.js and b.txt\n\n```js\none();\ntwo();\n```\n"),
                    tool};
    window.settle();
    const toolui::Node* copy = window.find(toolui::Role::Button, "Copy");
    REQUIRE(copy);
    window.click(*copy);
    CHECK(window.board.text == "one();\ntwo();");
    const toolui::Node* link = window.find(toolui::Role::Link, "scripts/a.js");
    REQUIRE(link);
    CHECK_FALSE(window.find(toolui::Role::Link, "b.txt"));
    // Where a link goes is told before it is pressed, also when its words say something else.
    CHECK(window.shell.ui().tooltip_of(toolui::NodeIndex(link - &window.shell.ui().node(0))) == "Open scripts/a.js");
    window.click(*link);
    CHECK(window.opened == std::vector<std::string>{"scripts/a.js"});
    window.items.push_back(said(ChatItem::Kind::Assistant, "[the docs](scripts/b.js)\n"));
    window.settle();
    const toolui::Node* worded = window.find(toolui::Role::Link, "scripts/b.js");
    REQUIRE(worded);
    CHECK(window.shell.ui().tooltip_of(toolui::NodeIndex(worded - &window.shell.ui().node(0))) == "Open scripts/b.js");
    const toolui::Node* fold = window.find(toolui::Role::Button, "tool: scene.create_entity (ok)");
    REQUIRE(fold);
    CHECK_FALSE(window.said_node("arguments"));
    window.click(*fold);
    CHECK(window.said_node("arguments"));
    CHECK(window.still());
}

TEST_CASE("the conversation view: at any scale the newest is at the bottom and the oldest at the top") {
    for (const float scale : {1.0f, 2.0f}) {
        Window window("fa_ai_view_scale");
        window.scale = scale;
        window.talk(40);
        window.settle();
        const toolui::Node* view = window.find(toolui::Role::Group, "Conversation");
        const toolui::Node* last = window.said_node("message 39");
        REQUIRE(view);
        REQUIRE(last);
        const fa::Rect in = view->rect;
        // The last block of the last message is its second paragraph: the view ends there.
        float bottom = 0.0f;
        for (const toolui::Node& n : window.shell.ui().nodes())
            if (n.kind == "aiText") bottom = std::max(bottom, n.rect.y + n.rect.h);
        CHECK(bottom <= in.y + in.h + 1.0f);
        CHECK(bottom >= in.y + in.h - 24.0f * scale);
        window.click(100.0f * scale, 200.0f * scale);
        window.press(UiKey::Home);
        const toolui::Node* first = window.said_node("message 0");
        REQUIRE(first);
        CHECK(first->rect.y >= in.y - 1.0f);
        CHECK(first->rect.y <= in.y + 80.0f * scale);
    }
}

TEST_CASE("the conversation view: a picture is small, and large when pressed") {
    Window window("fa_ai_view_picture");
    window.host.picture = [](const std::string& path) -> std::optional<toolui::Thumbnail> {
        if (path != "a.png") return std::nullopt;
        toolui::Thumbnail t;
        t.view = 7;
        t.size = {640.0f, 480.0f};
        return t;
    };
    ChatItem said_with = said(ChatItem::Kind::User, "look");
    said_with.images = {"a.png", "gone.png"};
    window.items = {said_with};
    window.settle();
    const toolui::Node* small = window.find(toolui::Role::Button, "a.png");
    REQUIRE(small);
    CHECK(small->rect.w <= AiTranscript::kThumb + 1.0f);
    const toolui::Node* missing = window.find(toolui::Role::Button, "image");
    REQUIRE(missing);
    CHECK_FALSE(missing->enabled);
    window.click(*small);
    const toolui::Node* close = window.find(toolui::Role::Button, "Close");
    REQUIRE(close);
    window.press(UiKey::Escape);
    CHECK_FALSE(window.find(toolui::Role::Button, "Close"));
    window.click(*window.find(toolui::Role::Button, "a.png"));
    window.click(*window.find(toolui::Role::Button, "Close"));
    CHECK_FALSE(window.find(toolui::Role::Button, "Close"));
    CHECK(window.still());
}

TEST_CASE("the conversation view: the pictures of a long message take more rows, a warning is named one") {
    Window window("fa_ai_view_rows");
    window.host.picture = [](const std::string&) -> std::optional<toolui::Thumbnail> {
        toolui::Thumbnail t;
        t.view = 7;
        t.size = {64.0f, 64.0f};
        return t;
    };
    ChatItem many = said(ChatItem::Kind::User, "ten of them");
    for (int i = 0; i < 10; ++i) many.images.push_back(std::to_string(i) + ".png");
    ChatItem warning = said(ChatItem::Kind::Info, "the run stopped early");
    warning.isError = true;
    window.items = {many, warning};
    window.settle();
    const toolui::Node* view = window.find(toolui::Role::Group, "Conversation");
    const toolui::Node* first = window.find(toolui::Role::Button, "0.png");
    const toolui::Node* last = window.find(toolui::Role::Button, "9.png");
    const toolui::Node* after = window.said_node("the run stopped early");
    REQUIRE(view);
    REQUIRE(first);
    REQUIRE(last);
    REQUIRE(after);
    CHECK(last->rect.y > first->rect.y);
    CHECK(last->rect.x + last->rect.w <= view->rect.x + view->rect.w + 1.0f);
    CHECK(after->rect.y >= last->rect.y + last->rect.h);
    CHECK(window.find(toolui::Role::Text, "Warning"));
    CHECK(window.still());
}

TEST_CASE("the conversation view: the buttons under a block are pressed, and say why when they cannot be") {
    Window window("fa_ai_view_buttons");
    std::vector<std::string> pressed;
    window.host.buttons = [](const fa::editor::AiBlock& block, std::vector<fa::editor::AiBlockButton>& out) {
        if (block.kind != fa::editor::AiBlockKind::Paragraph) return;
        out.push_back(
            {.key = "yes", .track = "ai:approve:yes", .name = toolui::literal_text("Approve"), .primary = true});
        out.push_back({.key = "no",
                       .track = "ai:approve:cancel",
                       .name = toolui::literal_text("Cancel"),
                       .enabled = false,
                       .reason = toolui::literal_text("Not now")});
    };
    window.host.press = [&](const fa::editor::AiBlock&, const std::string& key) { pressed.push_back(key); };
    window.items = {said(ChatItem::Kind::Assistant, "May I?")};
    window.settle();
    const toolui::Node* yes = window.find(toolui::Role::Button, "Approve");
    const toolui::Node* no = window.find(toolui::Role::Button, "Cancel");
    const toolui::Node* text = window.said_node("May I?");
    REQUIRE(yes);
    REQUIRE(no);
    REQUIRE(text);
    CHECK(yes->rect.y >= text->rect.y + text->rect.h);
    CHECK_FALSE(no->enabled);
    REQUIRE(window.view.tracked().size() == 3);
    CHECK(window.view.tracked()[0].first == "ai:message");
    CHECK(window.view.tracked()[1].first == "ai:approve:yes");
    CHECK(window.view.tracked()[1].second == yes->id);
    // Return with nothing focused presses nothing.
    window.press(UiKey::Enter);
    CHECK(pressed.empty());
    window.click(*yes);
    window.click(*window.find(toolui::Role::Button, "Cancel"));
    CHECK(pressed == std::vector<std::string>{"yes"});
    CHECK(window.still());
}

TEST_CASE("the conversation view: files dropped on it are attached") {
    Window window("fa_ai_view_drop");
    std::vector<std::string> attached;
    window.host.attach = [&](const std::string& path) { attached.push_back(path); };
    window.talk(2);
    window.settle();
    const toolui::Node* view = window.find(toolui::Role::Group, "Conversation");
    REQUIRE(view);
    window.shell.ui().drop_files({"one.png", "two.png"}, view->rect.x + 30.0f, view->rect.y + view->rect.h * 0.5f);
    window.settle();
    CHECK(attached == std::vector<std::string>{"one.png", "two.png"});
}

TEST_CASE("the conversation view: a selection dragged past the edge scrolls, and asks for the frames to do it") {
    Window window("fa_ai_view_drag");
    window.talk(60);
    window.settle();
    window.click(100.0f, 200.0f);
    window.press(UiKey::Home);
    REQUIRE(window.view.first_shown() == 0);
    const toolui::Node* first = window.said_node("message 0");
    REQUIRE(first);
    const toolui::Node* view = window.find(toolui::Role::Group, "Conversation");
    const float x = first->rect.x + 2.0f, y = first->rect.y + 4.0f;  // on its first line
    const float below = view->rect.y + view->rect.h + 60.0f;
    window.time += 1.0;
    window.send(InputEvent::move(x, y, window.time));
    window.send(InputEvent::down(x, y, window.time, toolui::PointerButton::Primary));
    window.send(InputEvent::move(x + 40.0f, below, window.time));
    CHECK_FALSE(window.still());
    for (int i = 0; i < 20; ++i) window.frame();
    CHECK(window.view.first_shown() > 0);
    window.send(InputEvent::up(x + 40.0f, below, window.time, toolui::PointerButton::Primary));
    CHECK(window.still());
    CHECK(window.view.selected_text(window.conversation, false).starts_with("message 0"));
}

namespace {

// A run that changed `fields` values of one entity, and a second entity with one.
std::shared_ptr<const fa::editor::ChangeModel> run_model(std::size_t fields) {
    auto m = std::make_shared<fa::editor::ChangeModel>();
    m->checkpoint = "c1";
    const auto group = [&](const char* entity, std::size_t count) {
        fa::editor::ChangeGroup g;
        g.entity = entity;
        g.title = entity;
        g.first = static_cast<std::uint32_t>(m->changes.size());
        g.count = static_cast<std::uint32_t>(count);
        for (std::size_t i = 0; i < count; ++i) {
            fa::editor::Change c;
            c.group = static_cast<std::uint32_t>(m->groups.size());
            c.component = entity;
            c.field = "v" + std::to_string(i);
            c.beforeText = "1";
            c.afterText = "2";
            m->changes.push_back(std::move(c));
        }
        m->groups.push_back(std::move(g));
    };
    group("player", fields);
    group("crate", 1);
    return m;
}

// The view of one run's changes.
struct ChangeWindow : Window {
    std::shared_ptr<const fa::editor::ChangeModel> model;
    std::shared_ptr<fa::editor::ChangeMarks> marks = std::make_shared<fa::editor::ChangeMarks>();
    std::vector<std::string> acts;

    ChangeWindow(const char* name, std::size_t fields) : Window(name), model(run_model(fields)) {
        ChatItem run = said(ChatItem::Kind::Run, "");
        run.checkpointId = "c1";
        run.modified = {"scripts/a.js"};
        items = {run};
        conversation.set_changes([this](const ChatItem&) { return fa::editor::AiChanges{model, marks, ""}; });
        host.change = [this](const fa::editor::AiBlock& b, std::string_view act) {
            acts.push_back(std::string(act) + " " + std::to_string(static_cast<int>(b.kind)) + " " +
                           std::to_string(b.row));
        };
    }
    const toolui::Node* row(const std::string& text) {
        for (const toolui::Node& n : shell.ui().nodes())
            if (n.kind == "aiChange" && n.name.starts_with(text)) return &n;
        return nullptr;
    }
    std::string said_act(const char* act, fa::editor::AiBlockKind kind, int at) const {
        return std::string(act) + " " + std::to_string(static_cast<int>(kind)) + " " + std::to_string(at);
    }
};

}  // namespace

TEST_CASE("the conversation view: a few changes are shown as rows, before -> after") {
    using fa::editor::AiBlockKind;
    ChangeWindow window("fa_ai_view_changes", 3);
    window.settle();
    CHECK(window.still());
    REQUIRE(window.row("player"));
    REQUIRE(window.row("player.v0: 1 -> 2"));
    CHECK(window.row("crate.v0: 1 -> 2"));
    // Nothing to press until a row is under the pointer or has the focus.
    CHECK_FALSE(window.find(toolui::Role::Button, "Undo"));
    const toolui::Node* row = window.row("player.v1");
    REQUIRE(row);
    const auto at = row->rect;
    window.time += 1.0;
    window.send(InputEvent::move(at.x + 4.0f, at.y + at.h * 0.5f, window.time));
    REQUIRE(window.find(toolui::Role::Button, "Undo"));
    CHECK(window.find(toolui::Role::Button, "Keep"));
    CHECK_FALSE(window.find(toolui::Role::Button, "Put back"));
    window.click(*window.find(toolui::Role::Button, "Undo"));
    CHECK(window.acts == std::vector<std::string>{window.said_act("undo", AiBlockKind::ChangeEntry, 1)});
    // A click on the row itself shows what changed: it undoes nothing.
    window.acts.clear();
    row = window.row("player.v2");
    REQUIRE(row);
    window.click(row->rect.x + 4.0f, row->rect.y + row->rect.h * 0.5f);
    CHECK(window.acts == std::vector<std::string>{window.said_act("open", AiBlockKind::ChangeEntry, 2)});
    // With the focus on the row, Enter shows it too and Tab reaches its buttons.
    window.acts.clear();
    window.press(UiKey::Enter);
    CHECK(window.acts == std::vector<std::string>{window.said_act("open", AiBlockKind::ChangeEntry, 2)});
    window.acts.clear();
    window.press(UiKey::Tab);
    window.press(UiKey::Enter);
    CHECK(window.acts == std::vector<std::string>{window.said_act("keep", AiBlockKind::ChangeEntry, 2)});
    CHECK(window.still());
}

TEST_CASE("the conversation view: an entry kept or undone says so, and only what fits it is offered") {
    ChangeWindow window("fa_ai_view_marks", 3);
    window.marks->set(0, fa::editor::ChangeMark::Undone);
    window.settle();
    const toolui::Node* row = window.row("player.v0");
    REQUIRE(row);
    window.time += 1.0;
    window.send(InputEvent::move(row->rect.x + 4.0f, row->rect.y + row->rect.h * 0.5f, window.time));
    CHECK(window.find(toolui::Role::Button, "Put back"));
    CHECK_FALSE(window.find(toolui::Role::Button, "Undo"));
    CHECK_FALSE(window.find(toolui::Role::Button, "Keep"));
    CHECK(window.find(toolui::Role::Text, "Undone"));
}

TEST_CASE("the conversation view: a file that is not text says its size before and after") {
    ChangeWindow window("fa_ai_view_changes_binary", 1);
    auto files = std::make_shared<fa::editor::ChangeModel>(*window.model);
    fa::editor::ChangeGroup group;
    group.isFile = true;
    group.path = group.title = "assets/hero.png";
    group.first = static_cast<std::uint32_t>(files->changes.size());
    group.count = 1;
    fa::editor::Change file;
    file.kind = fa::editor::ChangeKind::File;
    file.group = static_cast<std::uint32_t>(files->groups.size());
    file.sizeBefore = 812;
    file.sizeAfter = 4300;
    files->changes.push_back(file);
    files->groups.push_back(group);
    window.model = files;
    window.settle();
    CHECK(window.row("assets/hero.png  812 B -> 4.2 KB"));
}

TEST_CASE("the conversation view: 5,000 changes make the nodes of 50") {
    std::array<std::size_t, 2> nodes{};
    const std::array<std::size_t, 2> counts{50, 5000};
    for (std::size_t n = 0; n < counts.size(); ++n) {
        ChangeWindow window("fa_ai_view_many", counts[n]);
        window.settle();
        CHECK(window.still());
        // Many changes start folded: one row for each entity.
        CHECK(window.row("crate"));
        CHECK_FALSE(window.row("player.v"));
        std::size_t heading = 0;
        while (heading < window.conversation.size() &&
               window.conversation.block(heading).kind != fa::editor::AiBlockKind::ChangeGroup)
            ++heading;
        window.conversation.set_open(heading, true, window.items);
        window.settle();
        CHECK(window.still());
        CHECK(window.view.following());
        nodes[n] = window.shell.ui().nodes().size();
        CHECK(window.row("player.v" + std::to_string(counts[n] - 1)));
    }
    CHECK(nodes[0] == nodes[1]);
}

TEST_CASE("the conversation view: a run the person folded or acted on keeps its changes after another run") {
    for (const bool acted : {false, true}) {
        ChangeWindow window(acted ? "fa_ai_view_acted" : "fa_ai_view_folded", 3);
        window.settle();
        REQUIRE(window.conversation.block(0).changes);
        if (acted)
            window.conversation.keep_model(0);
        else
            window.conversation.set_open(0, false, window.items);
        ChatItem later = window.items.front();
        later.checkpointId = "c2";
        window.items.push_back(later);
        window.settle();
        CHECK(window.conversation.block(0).changes);  // its marks are still counted in the heading
        CHECK(window.conversation.block(0).files > 0);
    }
}

TEST_CASE("the conversation view: under a long list of changes the buttons are there again, in view") {
    using fa::editor::AiBlockKind;
    for (const std::size_t fields : {std::size_t(0), std::size_t(1), std::size_t(10)}) {
        ChangeWindow window(("fa_ai_view_foot" + std::to_string(fields)).c_str(), fields);
        std::vector<AiBlockKind> asked;
        window.host.buttons = [&](const fa::editor::AiBlock& b, std::vector<fa::editor::AiBlockButton>& out) {
            if (b.kind != AiBlockKind::Change && b.kind != AiBlockKind::ChangeFoot) return;
            using toolui::operator""_k;
            fa::editor::AiBlockButton button{"revert", "ai:revert", "editor.ai.panel.revert"_k, {}};
            out.push_back(std::move(button));
        };
        window.settle();
        CHECK(window.still());
        const std::size_t last = window.conversation.size() - 1;
        CAPTURE(fields);
        CAPTURE(window.conversation.size());
        CHECK((window.conversation.block(last).kind == AiBlockKind::ChangeFoot) == (fields > 0));
        if (fields == 0) continue;
        window.conversation.set_open(0, false, window.items);  // folded: the heading alone
        window.settle();
        CHECK(window.conversation.size() == 1);
    }
}

TEST_CASE("the conversation view: a run without entries lists its files, and a question waits under its heading") {
    using fa::editor::AiBlockKind;
    ChangeWindow window("fa_ai_view_ask", 2);
    const auto model = window.model;
    window.model = nullptr;
    window.settle();
    REQUIRE(window.conversation.size() == 1);
    CHECK(window.conversation.block(0).text.find("scripts/a.js") != std::string::npos);
    window.model = model;
    window.conversation.set_changes(
        [&window](const ChatItem&) { return fa::editor::AiChanges{window.model, window.marks, "player / player.v0"}; });
    std::vector<std::string> keys;
    window.host.buttons = [&](const fa::editor::AiBlock& b, std::vector<fa::editor::AiBlockButton>&) {
        if (b.kind == AiBlockKind::ChangeAsk) keys.push_back(b.text);
    };
    window.settle();
    REQUIRE(window.conversation.size() > 2);
    CHECK(window.conversation.block(0).kind == AiBlockKind::Change);
    CHECK(window.conversation.block(0).row == 3);  // entries nobody has looked at
    CHECK(window.conversation.block(1).kind == AiBlockKind::ChangeAsk);
    CHECK(!keys.empty());
    CHECK(keys.front() == "player / player.v0");
}
