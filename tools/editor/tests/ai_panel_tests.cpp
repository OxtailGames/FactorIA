// The AI Assistant panel as a whole, headless and with scripted data: what a still one costs, the frames a run at work
// asks for, what only the person can answer, and that each control reaches the editor.
#include <doctest.h>

#include <algorithm>
#include <array>
#include <filesystem>
#include <functional>
#include <optional>
#include <string>
#include <vector>

#include <fstream>

#include "ai_link.h"
#include "ai_panel_view.h"
#include "ai_revert_view.h"
#include "review_model.h"
#include "review_view.h"
#include "fa/core/fs.h"
#include "fa/platform/clipboard.h"
#include "shell.h"

namespace stdfs = std::filesystem;
namespace toolui = fa::toolui;
using fa::Json;
using fa::editor::AiAnswer;
using fa::editor::AiChatRow;
using fa::editor::AiPanel;
using fa::editor::AiPanelCard;
using fa::editor::AiPanelHost;
using fa::editor::AiPanelState;
using fa::editor::ChatHistoryEntry;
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
    AiPanel panel;
    AiPanelState state;
    AiPanelHost host;
    std::vector<ChatItem> items;
    std::vector<AiPanelCard> cards;
    std::vector<ChatHistoryEntry> history;
    std::string draft, focus;
    int count = 2;
    Board board;
    std::array<bool, fa::editor::kShellPanels> on{};
    std::array<bool*, fa::editor::kShellPanels> flags{};
    std::vector<std::string> did;  // what the panel asked for, in order
    std::function<void(toolui::Ui&)> over;
    double time = 0.0;
    static constexpr float kWidth = 1024.0f, kHeight = 800.0f;
    float panelWidth = 420.0f, panelHeight = 760.0f;

    explicit Window(const char* name)
        : dir(stdfs::temp_directory_path() / name),
          shell((stdfs::remove_all(dir), stdfs::create_directories(dir), dir / "layout.json"), dir / "missing.ini",
                {}) {
        for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &on[i];
        shell.ui().set_clipboard(&board);
        state.chats = {{"a", "First", true, false, false}};
        state.chat = "a";
        state.items = &items;
        state.draft = &draft;
        state.reviewCount = &count;
        state.reviewFocus = &focus;
        state.maxReviewers = 5;
        state.now = 1800000000;
        host.newChat = [this] { did.push_back("new"); };
        host.selectChat = [this](const std::string& id) { did.push_back("select " + id); };
        host.closeChat = [this](const std::string& id) { did.push_back("close " + id); };
        host.history = [this] { return history; };
        host.chatBusy = [](const std::string& id) { return id == "busy"; };
        host.reopenChat = [this](const std::string& id) { did.push_back("reopen " + id); };
        host.eraseChat = [this](const std::string& id) {
            did.push_back("erase " + id);
            std::erase_if(history, [&id](const ChatHistoryEntry& h) { return h.id == id; });
        };
        host.openProviderDocs = [this] { did.push_back("docs"); };
        host.redetect = [this] { did.push_back("redetect"); };
        host.startReview = [this](const std::string& kind) { did.push_back("review " + kind); };
        host.openReviews = [this] { did.push_back("reviews"); };
        host.releaseLock = [this](const std::string& folder) { did.push_back("release " + folder); };
        host.stuckStop = [this] { did.push_back("stuck stop"); };
        host.stuckCheck = [this] { did.push_back("stuck check"); };
        host.answer = [this](std::uint64_t card, AiAnswer answer) {
            did.push_back("answer " + std::to_string(card) + " " + std::to_string(int(answer)));
        };
        host.revert = [this](std::size_t item) { did.push_back("revert " + std::to_string(item)); };
        host.undoRevert = [this](std::size_t item) { did.push_back("undo " + std::to_string(item)); };
        host.compose.send = [this](const std::string& text) { did.push_back("send " + text); };
        host.compose.stop = [this] { did.push_back("stop"); };
        host.compose.attachSession = [this] { did.push_back("session"); };
    }
    ~Window() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }

    void frame() {
        state.cards = cards;
        shell.sync(flags);
        shell.begin(int(kWidth), int(kHeight), 1.0f, 0.0f);
        toolui::Ui& ui = shell.ui();
        toolui::NodeDesc area;
        area.layout.width = panelWidth;
        area.layout.height = panelHeight;
        area.layout.shrink = 0.0f;
        ui.open("host", area);
        panel.declare(ui, state, host);
        ui.close();
        if (over) over(ui);  // what the editor declares over the whole window
        shell.end(flags);
    }
    void settle() {
        for (int i = 0; i < 6; ++i) frame();
    }
    toolui::FrameNeed need() {
        toolui::Ui& ui = shell.ui();
        return ui.next_frame(ui.now(), {int(kWidth), int(kHeight), 1.0f});
    }
    bool still() {
        toolui::Ui& ui = shell.ui();
        const toolui::FrameNeed n = ui.next_frame(ui.now() + 100.0, {int(kWidth), int(kHeight), 1.0f});
        return !n.build && !n.draw && n.wakeIn < 0.0;
    }
    void send(const InputEvent& event) {
        (void)shell.ui().feed(event);
        settle();
    }
    void press(UiKey key, std::uint8_t modifiers = 0) {
        send(InputEvent::key_down(key, modifiers, time));
        send(InputEvent::key_up(key, modifiers));
    }
    void click(const toolui::Node& node) {
        const float x = node.rect.x + node.rect.w * 0.5f, y = node.rect.y + node.rect.h * 0.5f;
        time += 1.0;
        send(InputEvent::move(x, y, time));
        send(InputEvent::down(x, y, time, toolui::PointerButton::Primary));
        send(InputEvent::up(x, y, time, toolui::PointerButton::Primary));
    }
    // The node an autotest and an agent know as `name`; nullptr when the panel does not show it.
    const toolui::Node* at(const std::string& name) {
        for (const auto& [known, id] : panel.nodes())
            if (known == name) return shell.ui().find(id);
        return nullptr;
    }
    const toolui::Node* button(const std::string& name) {
        const auto found = shell.ui().find(toolui::Role::Button, name);
        return found.empty() ? nullptr : found.front();
    }
    bool click_at(const std::string& name) {
        const toolui::Node* n = at(name);
        if (!n) return false;
        click(*n);
        return true;
    }
    bool click_button(const std::string& name) {
        const toolui::Node* n = button(name);
        if (!n) return false;
        click(*n);
        return true;
    }
    bool says(const std::string& text) {
        for (const toolui::Node& n : shell.ui().nodes())
            if (n.name.find(text) != std::string::npos) return true;
        return false;
    }
    bool asked(const std::string& what) const { return std::find(did.begin(), did.end(), what) != did.end(); }
};

}  // namespace

TEST_CASE("the AI panel: with nothing running it asks for no frame") {
    Window window("fa_ai_panel_still");
    window.items = {said(ChatItem::Kind::User, "make a door"), said(ChatItem::Kind::Assistant, "Done.")};
    window.state.contextTokens = 12000;
    window.state.contextWindow = 200000;
    window.state.cost = 0.02;
    window.state.usage.inputTokens = 100;
    window.settle();
    CHECK(window.still());
    CHECK(window.says("Context 12k / 200k"));
    for (const char* name :
         {"ai:input", "ai:input:grip", "ai:run", "ai:message", "ai:review:art", "ai:review:game", "ai:review:list"}) {
        CAPTURE(name);
        CHECK(window.at(name));
    }
    CHECK_FALSE(window.at("ai:status"));
    CHECK_FALSE(window.at("ai:approve:yes"));
}

TEST_CASE("the AI panel: a long chat is read over a few frames that it asks for") {
    Window window("fa_ai_panel_long");
    for (int i = 0; i < 100; ++i) window.items.push_back(said(ChatItem::Kind::Assistant, std::string(4000, 'a')));
    window.frame();
    CHECK(window.panel.conversation().messages() < window.items.size());
    CHECK_FALSE(window.still());
    window.settle();
    CHECK(window.panel.conversation().messages() == window.items.size());
    CHECK(window.still());
}

TEST_CASE("the AI panel: a run at work asks for its few frames, and none once it ends") {
    Window window("fa_ai_panel_run");
    window.state.running = true;
    window.state.elapsed = 75.0;
    window.state.idle = 4.0;
    window.state.locks = {{"scripts", "scripts/"}};
    window.settle();
    CHECK(window.at("ai:status"));
    CHECK(window.says("running 1 min"));
    toolui::FrameNeed n = window.need();
    CHECK(n.wakeIn > 0.0);
    CHECK(n.wakeIn <= 0.2);
    CHECK(window.click_at("ai:lock:release:scripts"));
    CHECK(window.asked("release scripts"));

    window.state.running = false;
    window.state.locks.clear();
    window.settle();
    CHECK_FALSE(window.at("ai:status"));
    CHECK(window.still());
}

TEST_CASE("the AI panel: in a short window the plan gives way, and Stop stays in sight") {
    Window window("fa_ai_panel_short");
    window.panelWidth = 290.0f;
    window.panelHeight = 520.0f;
    REQUIRE(window.shell.strings().set_language("pseudo"));  // the longest texts there are
    fa::editor::ProviderLimits limits;
    limits.updated = window.state.now;
    limits.windows = {{"five_hour", 0.4, window.state.now + 3600}, {"seven_day", 0.2, window.state.now + 86400}};
    window.state.limits = &limits;
    window.state.limitsName = "claude-code";
    window.state.provider = "claude-code";
    window.state.contextTokens = 5000;
    window.state.contextWindow = 1000000;
    window.state.cost = 0.0123;
    window.state.usage.inputTokens = 100;
    window.state.usage.outputTokens = 20;
    window.state.running = true;
    window.state.detached = true;
    window.settle();
    for (const char* name : {"ai:run", "ai:stop", "ai:input"}) {
        CAPTURE(name);
        const toolui::Node* n = window.at(name);
        REQUIRE(n);
        CHECK(n->rect.h > 0.0f);
        CHECK(n->rect.y + n->rect.h <= window.panelHeight);
    }
    // A wrapped row is not squeezed to make room: its buttons never cover each other.
    std::vector<fa::Rect> seen;
    for (const toolui::Node& n : window.shell.ui().nodes()) {
        if (n.role != toolui::Role::Button) continue;
        CAPTURE(n.name);
        for (const fa::Rect& other : seen)
            CHECK_FALSE((n.rect.x < other.x + other.w && other.x < n.rect.x + n.rect.w &&
                         n.rect.y < other.y + other.h && other.y < n.rect.y + n.rect.h));
        seen.push_back(n.rect);
    }
    // At the height the panel has in a 1024x642 window, the attach buttons that wrap below Stop are in sight too.
    window.panelHeight = 560.0f;
    window.settle();
    int buttons = 0;
    for (const toolui::Node& n : window.shell.ui().nodes()) {
        if (n.role != toolui::Role::Button) continue;
        ++buttons;
        CAPTURE(n.name);
        CHECK(n.rect.y + n.rect.h <= window.panelHeight);
    }
    CHECK(buttons >= 4);  // Run, Stop and the two that attach
}

TEST_CASE("the AI panel: a run that looks stuck offers to stop it or to look at it") {
    Window window("fa_ai_panel_stuck");
    window.state.running = window.state.stuck = window.state.detached = true;
    window.state.idle = 600.0;
    window.settle();
    CHECK(window.at("ai:stuck"));
    CHECK(window.at("ai:detached"));
    CHECK(window.click_at("ai:stuck:check"));
    CHECK(window.click_at("ai:stuck:stop"));
    CHECK(window.click_at("ai:stop"));
    CHECK(window.did == std::vector<std::string>{"stuck check", "stuck stop", "stop"});
}

TEST_CASE("the AI panel: only the person answers a paid call, and no key does it by habit") {
    Window window("fa_ai_panel_ask");
    window.items = {said(ChatItem::Kind::User, "a picture of a door")};
    window.settle();
    window.cards = {{7, "Generate an image", "provider / model", "0.04 USD", "a wooden door"}};
    window.state.running = true;
    window.settle();
    REQUIRE(window.at("ai:approve:yes"));
    REQUIRE(window.at("ai:approve:all"));
    REQUIRE(window.at("ai:approve:cancel"));
    CHECK(window.says("a wooden door"));
    CHECK(window.says("0.04 USD"));
    // Enter, Space and Escape with the keyboard where the question left it answer nothing.
    window.press(UiKey::Enter);
    window.press(UiKey::Space);
    window.press(UiKey::Escape);
    window.press(UiKey::Enter, toolui::mods::kCtrl);
    window.press(UiKey::Enter, toolui::mods::kSuper);
    CHECK(window.did.empty());
    CHECK(window.click_at("ai:approve:yes"));
    CHECK(window.asked("answer 7 0"));
    window.did.clear();
    CHECK(window.click_at("ai:approve:cancel"));
    CHECK(window.asked("answer 7 2"));
    // From the keyboard: the person puts it on the button and presses it.
    window.did.clear();
    const toolui::Node* all = window.at("ai:approve:all");
    REQUIRE(all);
    window.shell.ui().set_focus(std::string(all->id));
    window.settle();
    window.press(UiKey::Space);
    CHECK(window.asked("answer 7 1"));
}

TEST_CASE("the AI panel: Revert is on the run's block, and off while the chat may still write") {
    Window window("fa_ai_panel_revert");
    ChatItem run = said(ChatItem::Kind::Run, "");
    run.modified = {"scripts/a.js"};
    run.checkpointId = "c1";
    window.items = {said(ChatItem::Kind::User, "change it"), run};
    window.settle();
    CHECK(window.click_at("ai:revert"));
    CHECK(window.asked("revert 1"));
    window.did.clear();
    window.state.busy = true;
    window.settle();
    const toolui::Node* off = window.at("ai:revert");
    REQUIRE(off);
    CHECK_FALSE(off->enabled);
    CHECK_FALSE(off->reason.empty());
    window.click(*off);
    CHECK(window.did.empty());
}

TEST_CASE("the AI panel: Compare on a run that changed the scene, off with its reason when there is no picture") {
    Window window("fa_ai_panel_compare");
    ChatItem run = said(ChatItem::Kind::Run, "");
    run.checkpointId = "c1";
    run.sceneChanged = true;
    fa::editor::AiCompareButton compare;
    window.host.compare = [&](std::size_t) { return compare; };
    window.host.change = [&](std::size_t item, std::size_t, std::size_t, const std::string& act) {
        window.did.push_back(act + " " + std::to_string(item));
    };
    window.items = {said(ChatItem::Kind::User, "change it"), run};
    window.settle();
    CHECK(window.click_at("ai:change:compare"));
    CHECK(window.asked("compare 1"));
    compare.open = true;
    window.state.busy = true;  // looking is not writing: it can be while the chat works
    window.settle();
    CHECK(window.button("Close comparison"));
    window.did.clear();
    using toolui::operator""_k;
    compare = {false, "editor.ai.changes.compareNone"_k};
    window.settle();
    const toolui::Node* off = window.at("ai:change:compare");
    REQUIRE(off);
    CHECK_FALSE(off->enabled);
    CHECK_FALSE(off->reason.empty());
    window.click(*off);
    CHECK(window.did.empty());
}

TEST_CASE("the AI panel: Revert asks with what goes back, what cannot, and the other chats' files") {
    using fa::editor::AiRevertChoice;
    Window window("fa_ai_revert_ask");
    fa::CheckpointDiff diff;
    diff.modified = {"scripts/a.js", "scripts/b.js"};
    diff.added = {"scripts/new.js"};
    fa::editor::RevertPlan plan;
    fa::editor::AiRevertView view{false, &diff, &plan, 1};
    std::vector<std::pair<std::string, std::string>> nodes;
    std::optional<AiRevertChoice> chosen;
    bool open = true;
    window.over = [&](toolui::Ui& ui) {
        if (!open) return;
        nodes.clear();
        const AiRevertChoice now = fa::editor::declare_ai_revert(ui, view, &nodes);
        if (now == AiRevertChoice::None) return;
        chosen = now;
        open = false;
        ui.invalidate();
    };
    const auto ask = [&] {
        open = false;
        window.settle();
        chosen.reset();
        open = true;
        window.shell.ui().invalidate();
        window.settle();
    };
    const auto node = [&](const std::string& name) -> const toolui::Node* {
        for (const auto& [known, id] : nodes)
            if (known == name) return window.shell.ui().find(id);
        return nullptr;
    };
    ask();
    CHECK(window.says("2 files written back to their earlier content"));
    CHECK(window.says("1 file deleted"));
    CHECK(window.says("Added since, to be deleted: scripts/new.js"));
    CHECK(window.says("the later run is taken back too"));
    CHECK(window.says("edited by hand"));
    CHECK(window.still());
    CHECK(node("ai:revert:confirm-all") == nullptr);
    window.press(UiKey::Enter);  // the keyboard starts on the way out: Return reverts nothing
    CHECK(chosen == AiRevertChoice::Cancel);
    ask();
    window.press(UiKey::Escape);
    CHECK(chosen == AiRevertChoice::Cancel);
    ask();
    REQUIRE(node("ai:revert:confirm"));
    window.click(*node("ai:revert:confirm"));
    CHECK(chosen == AiRevertChoice::Revert);

    plan.whole = false;
    plan.shared = {{"scripts/b.js", {"Doors"}}};
    plan.running = {"Lights"};
    plan.sceneShared = true;
    ask();
    CHECK(window.says("scripts/b.js  (\"Doors\")"));
    CHECK(window.says("Still running: \"Lights\""));
    CHECK(window.says("The open scene was edited by another chat as well."));
    CHECK(window.button("Revert, keep their changes"));
    REQUIRE(node("ai:revert:confirm-all"));
    window.click(*node("ai:revert:confirm-all"));
    CHECK(chosen == AiRevertChoice::RevertAll);

    view.undo = true;
    ask();
    CHECK(window.button("Undo revert"));
    CHECK(node("ai:revert:confirm-all") == nullptr);
    CHECK(node("ai:revert:cancel") != nullptr);
}

TEST_CASE("the AI panel: after Stop the play session can be attached") {
    Window window("fa_ai_panel_notice");
    window.settle();
    CHECK_FALSE(window.button("Attach"));
    const toolui::Text notice = toolui::literal_text("The play session logged 2 errors.");
    window.state.playNotice = &notice;
    window.settle();
    CHECK(window.says("logged 2 errors"));
    CHECK(window.click_button("Attach"));
    CHECK(window.asked("session"));
}

TEST_CASE("the AI panel: a tab picks its chat, and the history deletes in two presses") {
    Window window("fa_ai_panel_history");
    window.state.chats = {{"a", "First", true, false, false}, {"b", "Second", false, false, false}};
    window.history = {{"a", "First", 1800000000}, {"old", "The old one", 1700000000}, {"busy", "At work", 1690000000}};
    window.settle();
    const auto tabs = window.shell.ui().find(toolui::Role::Tab, "Second");
    REQUIRE_FALSE(tabs.empty());
    window.click(*tabs.front());
    CHECK(window.asked("select b"));
    CHECK(window.click_button("New chat"));
    CHECK(window.asked("new"));

    CHECK(window.click_button("History"));
    CHECK(window.says("The old one"));
    CHECK(window.says("First  (open)"));
    CHECK(window.click_button("The old one"));
    CHECK(window.asked("reopen old"));
    CHECK_FALSE(window.says("The old one"));  // it closed

    CHECK(window.click_button("History"));
    window.did.clear();
    const auto deletes = window.shell.ui().find(toolui::Role::Button, "Delete");
    REQUIRE(deletes.size() == 3);
    CHECK_FALSE(deletes[2]->enabled);  // its chat is at work
    window.click(*deletes[1]);
    CHECK(window.did.empty());
    CHECK(window.click_button("Delete for good?"));
    CHECK(window.asked("erase old"));
    CHECK_FALSE(window.says("The old one"));
}

TEST_CASE("the AI panel: a review costs tokens, so its button only asks") {
    Window window("fa_ai_panel_review");
    window.host.reviewRole = [](const std::string& kind) {
        return fa::editor::AiPanelReviewRole{kind == "art" ? "Art critic" : "Reviewer", "claude", "opus", false};
    };
    window.settle();
    CHECK(window.click_at("ai:review:art"));
    CHECK(window.did.empty());
    REQUIRE(window.at("ai:review:start"));
    CHECK(window.says("Art critique: 2 reviewers"));
    CHECK(window.says("claude / opus"));
    // Enter with the keyboard where the question left it starts nothing.
    window.press(UiKey::Enter);
    CHECK_FALSE(window.asked("review art"));

    CHECK(window.click_at("ai:review:cancel"));
    CHECK_FALSE(window.at("ai:review:start"));
    CHECK(window.did.empty());
    CHECK(window.click_at("ai:review:game"));
    REQUIRE(window.at("ai:review:start"));
    CHECK(window.click_at("ai:review:start"));
    CHECK(window.asked("review game"));
    CHECK_FALSE(window.at("ai:review:start"));

    window.state.gameRuns = true;
    window.settle();
    const toolui::Node* art = window.at("ai:review:art");
    REQUIRE(art);
    CHECK_FALSE(art->enabled);
    CHECK(art->reason.find("press Stop") != std::string::npos);
}

TEST_CASE("the AI panel: Reviews... leaves for the Reports panel, where they are read") {
    Window window("fa_ai_panel_reviews");
    window.settle();
    CHECK(window.click_at("ai:review:list"));
    CHECK(window.asked("reviews"));
    CHECK(window.at("ai:input"));
}

TEST_CASE("the AI panel: no provider says how to get one") {
    Window window("fa_ai_panel_none");
    window.state.providers = fa::editor::AiProviders::None;
    window.state.noProvider = true;
    window.state.configError = "ai.json line 3: expected a value";
    window.settle();
    CHECK(window.says("No AI provider is configured."));
    CHECK(window.says("ai.json line 3"));
    CHECK(window.click_button("Open AI_PROVIDERS.md"));
    CHECK(window.click_button("Re-detect"));
    CHECK(window.did == std::vector<std::string>{"docs", "redetect"});
}

TEST_CASE("a link or a picture of a chat goes to the web, the project or an entity, and nowhere else") {
    using fa::editor::AiLinkKind;
    const stdfs::path base = stdfs::temp_directory_path() / "fa_ai_links";
    stdfs::remove_all(base);
    const stdfs::path root = base / "project";
    stdfs::create_directories(root / "scripts");
    stdfs::create_directories(root / ".factoria" / "ai" / "attachments");
    std::ofstream(root / "scripts" / "a.js") << "x";
    std::ofstream(root / ".factoria" / "ai" / "attachments" / "shot.png") << "x";
    std::ofstream(base / "secret.txt") << "x";
    const auto entity = [](const std::string& name) { return name == "Door"; };
    const auto kind = [&](const std::string& target) { return fa::editor::ai_link(target, root, entity).kind; };

    CHECK(kind("https://example.com/a?b=1") == AiLinkKind::Web);
    CHECK(kind("http://127.0.0.1:8080/") == AiLinkKind::Web);  // a page of this computer
    CHECK(kind("scripts/a.js") == AiLinkKind::File);
    CHECK(kind("res://scripts/a.js") == AiLinkKind::File);
    CHECK(kind("Door") == AiLinkKind::Entity);
    for (const char* refused :
         {"", "file:///etc/passwd", "javascript:alert(1)", "data:text/html,x", "vscode://open", "https:example.com",
          "http://example.com", "http://127.0.0.1.example.com:80/", "http://127.0.0.1:@example.com/", "https://",
          "https://exa mple.com", "https://ex\xc3\xa1mple.com", "../secret.txt", "scripts/../../secret.txt",
          "res://../secret.txt", "//server/share/a.js", "\\\\server\\share\\a.js", "res:////server/a.js", "Window"}) {
        CAPTURE(refused);
        CHECK(kind(refused) == AiLinkKind::None);
    }
    const std::string outside = fa::fs::path_to_utf8(base / "secret.txt");
    CHECK(kind(outside) == AiLinkKind::None);

    CHECK(fa::editor::ai_picture_file(root, ".factoria/ai/attachments/shot.png"));
    CHECK(fa::editor::ai_picture_file(root, fa::fs::path_to_utf8(root / "scripts" / "a.js")));
    for (const std::string& refused : {std::string("../secret.txt"), outside, std::string("file:///etc/hosts"),
                                       std::string("//server/x.png"), std::string("https://example.com/x.png")}) {
        CAPTURE(refused);
        CHECK_FALSE(fa::editor::ai_picture_file(root, refused));
    }
    // A link of the project that leaves it is followed to where it goes, and refused there.
    std::error_code ec;
    stdfs::create_symlink(base / "secret.txt", root / "scripts" / "out.txt", ec);
    if (!ec) {
        CHECK(kind("scripts/out.txt") == AiLinkKind::None);
        CHECK_FALSE(fa::editor::ai_picture_file(root, "scripts/out.txt"));
    }
    stdfs::remove_all(base);
}

namespace {

fa::editor::ReviewSheetView sheet_of_four() {
    Json items = Json::array();
    for (int i = 0; i < 4; ++i)
        items.push_back({{"n", i + 1},
                         {"type", "image"},
                         {"label", "hero " + std::to_string(i + 1)},
                         {"source", "art/hero" + std::to_string(i + 1) + ".png"},
                         {"thumb", "item-" + std::to_string(i + 1) + ".png"},
                         {"info", "48x32"},
                         {"ok", true},
                         {"candidate", true},
                         {"cell", {{"x", 10 + 100 * i}, {"y", 30}, {"w", 90}, {"h", 100}}}});
    return fa::editor::review_sheet_view(
        {{"id", "sheet-0002"},
         {"label", "Which hero?"},
         {"createdAt", "today"},
         {"sheet",
          {{"file", ".factoria/review/sheet-0002/sheet.png"}, {"width", 420}, {"height", 140}, {"columns", 4}}},
         {"items", items}});
}

}  // namespace

TEST_CASE("the AI panel: the review sheets are picked with the keys and the pointer, compared and remembered") {
    Window window("fa_ai_sheets");
    fa::editor::ReviewState view;
    view.show = view.listLoaded = true;
    view.sheetId = "sheet-0002";
    view.rows = {{"sheet-0002", "Which hero?", "today", "", "", "", 4, 0},
                 {"sheet-0001", "Older", "yesterday", "assetCandidates", "b", "assets/hero.png", 2, 1}};
    view.sheet = sheet_of_four();
    fa::editor::ReviewNodes nodes;
    std::vector<std::string> read;
    fa::editor::ReviewViewHost host;
    std::string refusal;
    host.picture = [&](const std::string& key, const stdfs::path&, int, bool, bool may) {
        if (may) read.push_back(key);
        return fa::editor::ReviewPicture{1, 420.0f, 140.0f, {}};
    };
    host.refusal = [&](int) { return refusal.empty() ? toolui::Text() : toolui::literal_text(refusal); };
    host.show = [&](const std::string& id) { window.did.push_back("show " + id); };
    host.pick = [&](int n) { window.did.push_back("pick " + std::to_string(n)); };
    host.refresh = [&] { window.did.push_back("refresh"); };
    host.back = [&] { window.did.push_back("back"); };
    window.state.sheetsShown = true;
    window.host.sheets = [&](toolui::Ui& ui) {
        nodes.clear();
        fa::editor::declare_review(ui, view, stdfs::path("project"), host, nodes);
    };
    const auto node = [&](const std::string& name) -> const toolui::Node* {
        for (const auto& [known, id] : nodes)
            if (known == name) return window.shell.ui().find(id);
        return nullptr;
    };
    const auto press = [&](const std::string& name) {
        REQUIRE_MESSAGE(node(name), name);
        window.click(*node(name));
    };
    const auto did = [&] { return window.did.empty() ? std::string() : window.did.back(); };
    view.focus = true;
    view.selected = 1;
    window.settle();
    CHECK(window.still());
    CHECK_FALSE(view.focus);
    for (const std::string name :
         {"review:window", "review:refresh", "review:back", "review:row:sheet-0002", "review:tab:Sheet",
          "review:picture", "review:item:4", "review:selection", "review:pick"})
        CHECK_MESSAGE(node(name), name);
    CHECK(window.says("Waiting for an answer"));

    // The keys: a number or the arrows select, the same number again or Enter asks to pick it.
    window.press(UiKey::Right);
    CHECK(view.selected == 2);
    window.press(UiKey::End);  // not one of its keys
    CHECK(view.selected == 2);
    const std::size_t before = window.did.size();
    window.press(UiKey::Num4);
    CHECK(view.selected == 4);
    CHECK(window.did.size() == before);
    window.press(UiKey::Enter);
    CHECK(did() == "pick 4");
    // The pointer: a press selects, a second one asks.
    press("review:item:2");
    CHECK(view.selected == 2);
    press("review:item:2");
    CHECK(did() == "pick 2");
    press("review:pick");
    CHECK(did() == "pick 2");
    refusal = "A pick is running: wait for it to finish.";
    window.did.clear();
    window.shell.ui().invalidate();
    window.settle();
    press("review:pick");
    CHECK(window.did.empty());
    refusal.clear();
    press("review:zoom-in");
    CHECK(view.zoom > 0.5f);
    press("review:zoom-actual");
    CHECK(view.zoom == doctest::Approx(1.0f));
    press("review:zoom-fit");
    CHECK(view.zoom == 0.0f);
    press("review:row:sheet-0001");
    CHECK(did() == "show sheet-0001");
    press("review:refresh");
    CHECK(did() == "refresh");
    press("review:back");
    CHECK(did() == "back");

    // Compare: two numbers, their own pictures or the thumbnails.
    press("review:tab:Compare");
    CHECK(view.tab == 1);
    press("review:cmp-a:3");
    press("review:cmp-b:4");
    CHECK(view.compareA == 3);
    CHECK(view.compareB == 4);
    CHECK(node("review:cmp-picture-a"));
    CHECK(node("review:cmp-title-b"));
    CHECK(std::ranges::count(read, "src:3") > 0);
    read.clear();
    press("review:cmp-source");
    CHECK_FALSE(view.compareSource);
    CHECK(std::ranges::count(read, "thumb:3") > 0);
    view.compareSource = true;
    view.pickBusy = true;  // a pick is moving the files: none of them is opened
    read.clear();
    window.shell.ui().invalidate();
    window.settle();
    CHECK(std::ranges::count(read, "src:3") == 0);
    view.pickBusy = false;
    press("review:cmp-pick-b");
    CHECK(did() == "pick 4");
    CHECK(window.still());

    // History: what was picked, what moved, and the sheet again.
    fa::editor::ReviewHistoryRow past;
    past.id = "sheet-0001";
    past.label = "Older";
    past.who = "you";
    past.n = 1;
    past.count = 2;
    past.pickedLabel = "b";
    past.note = "round";
    past.dropped = {{2, "c", "art/c.png", ".factoria/review/dropped/sheet-0001/c.png", "expired"}};
    view.history = {past};
    view.pickMessage = toolui::literal_text("Picked #1.");
    view.pickLines.clear();
    for (const char* w : {"one", "two", "three", "four", "five"}) view.pickLines.push_back(toolui::literal_text(w));
    press("review:tab:History");
    CHECK(view.tab == 2);
    CHECK(window.says("picked by you"));
    CHECK(window.says("Note: round"));
    CHECK(window.says("(expired)"));
    press("review:history-open:sheet-0001");
    CHECK(did() == "show sheet-0001");
    CHECK(view.tab == 0);
    window.shell.ui().invalidate();
    window.settle();
    CHECK(node("review:pick-message"));
    CHECK(window.says("and 2 more lines"));
    CHECK(window.still());
}

TEST_CASE("the AI panel: a pick is asked with the files it moves, a note cut to size, and nothing on Escape") {
    using fa::editor::ReviewPickChoice;
    Window window("fa_ai_sheet_pick");
    const fa::editor::ReviewSheetView sheet = sheet_of_four();
    bool open = false, keep = false;
    std::string note;
    std::optional<ReviewPickChoice> chosen;
    fa::editor::ReviewNodes nodes;
    window.over = [&](toolui::Ui& ui) {
        if (!open) return;
        nodes.clear();
        const fa::editor::ReviewPickPlan plan = fa::editor::review_pick_plan(sheet, 2, !keep, note);
        const ReviewPickChoice now = fa::editor::declare_review_pick(ui, sheet, 2, plan, keep, note, nodes);
        if (now == ReviewPickChoice::None) return;
        chosen = now;
        open = false;
        ui.invalidate();
    };
    const auto ask = [&] {
        open = false;
        window.settle();
        chosen.reset();
        open = true;
        window.shell.ui().invalidate();
        window.settle();
    };
    const auto node = [&](const std::string& name) -> const toolui::Node* {
        for (const auto& [known, id] : nodes)
            if (known == name) return window.shell.ui().find(id);
        return nullptr;
    };
    ask();
    CHECK(window.says("These 3 files are MOVED to"));
    CHECK(window.says("art/hero3.png"));
    CHECK(node("review:confirm-moves"));
    REQUIRE(node("review:keep-files"));
    window.click(*node("review:keep-files"));
    CHECK(keep);
    CHECK(window.says("only the choice is recorded"));
    REQUIRE(node("review:note"));
    window.click(*node("review:note"));
    std::string longNote;
    for (int i = 0; i < 300; ++i) longNote += "\xc3\xa9";  // 600 bytes of two each
    window.send(InputEvent::commit(longNote));
    CHECK(note.size() == fa::editor::kReviewNoteMaxBytes);
    window.press(UiKey::Escape);  // the field gives the text up first
    if (!chosen) window.press(UiKey::Escape);
    CHECK(chosen == ReviewPickChoice::Cancel);
    ask();
    window.press(UiKey::Enter);
    CHECK(chosen == ReviewPickChoice::Pick);
    ask();
    REQUIRE(node("review:cancel"));
    window.click(*node("review:cancel"));
    CHECK(chosen == ReviewPickChoice::Cancel);
}

TEST_CASE("the AI panel: a run's review sheet is a block of numbered thumbnails, chosen by click or number") {
    Window window("fa_ai_sheet_block");
    std::vector<std::pair<std::string, int>> chosen;
    window.host.openSheet = [&](const std::string& id, int n) { chosen.emplace_back(id, n); };
    ChatItem sheet;
    sheet.kind = ChatItem::Kind::Info;
    sheet.sheet = "sheet-20260101-000000-a";
    sheet.text = "Review sheet sheet-20260101-000000-a";
    for (int i = 1; i <= 24; ++i)
        sheet.images.push_back(".factoria/review/sheet-20260101-000000-a/thumbs/" + std::to_string(i) + ".png");
    // Saved with the chat.
    CHECK(ChatItem::from_json(sheet.to_json()).sheet == sheet.sheet);
    CHECK(ChatItem::from_json(sheet.to_json()).images == sheet.images);
    window.items = {said(ChatItem::Kind::User, "make candidates"), sheet};
    window.settle();
    CHECK(window.still());
    CHECK(window.says("#24"));  // every number, not only the first ten a message's pictures show
    const auto node = [&](const std::string& name) -> const toolui::Node* {
        for (const auto& [known, id] : window.panel.transcript().tracked())
            if (known == name) return window.shell.ui().find(id);
        return nullptr;
    };
    const std::string base = "ai:sheet:" + sheet.sheet;
    REQUIRE(node(base + ":3"));
    window.click(*node(base + ":3"));
    REQUIRE(chosen.size() == 1);
    CHECK(chosen.back() == std::pair<std::string, int>{sheet.sheet, 3});
    window.press(UiKey::Num2);  // the keyboard is not in the block: a digit is not a pick
    CHECK(chosen.size() == 1);
    REQUIRE(node(base + ":5"));
    window.shell.ui().set_focus(node(base + ":5")->id);
    window.shell.ui().invalidate();
    window.settle();
    window.press(UiKey::Num2);  // now it is
    REQUIRE(chosen.size() == 2);
    CHECK(chosen.back().second == 2);
    REQUIRE(node(base));
    window.click(*node(base));
    CHECK(chosen.back().second == 0);
    CHECK(window.still());
}
