// The windows of a layout beside the app's own, over a system that only remembers what it was told: opening and closing
// them, a tab dragged out and back, the keys that are the whole program's and when each asks to be drawn. No GPU.
#include <algorithm>
#include <functional>
#include <map>
#include <memory>
#include <optional>
#include <string>
#include <vector>

#include "dock_test_support.h"
#include "fa/toolui/tool_windows.h"
#include "fa/toolui/widgets/dock.h"
#include "widgets_test_support.h"

using namespace fa;
using namespace fa::toolui;
using namespace toolui_test;

namespace {

struct FakeWindow;

struct FakeDesktop {
    std::vector<FakeWindow*> windows;  // the ones that are open
    std::vector<ToolMonitor> monitors{{"left", {0, 0, 2560, 1440}, {0, 25, 2560, 1415}, 1.0f, 1.0f, true}};
    ToolWindowState main;
    std::optional<Vec2> pointer;
    std::optional<const ToolWindow*> under;
    ToolWindowDesc asked;  // of the last window made
    int made = 0, mainRaised = 0;
    bool refuses = false;
};

struct FakeWindow : ToolWindow {
    FakeDesktop& desktop;
    ToolWindowState now;
    std::vector<ToolEvent> events;
    std::string title;
    std::optional<DesktopRect> moved;
    Rect caret;
    bool typing = false, above = false;
    int raised = 0;

    FakeWindow(FakeDesktop& d, const ToolWindowDesc& desc) : desktop(d), title(desc.title), above(desc.aboveMain) {
        now.rect = desc.rect.width > 0 ? desc.rect : DesktopRect{1400, 200, 600, 400};
        now.framebufferWidth = now.rect.width;
        now.framebufferHeight = now.rect.height;
        desktop.windows.push_back(this);
    }
    ~FakeWindow() override { std::erase(desktop.windows, this); }

    ToolWindowState state() const override { return now; }
    std::vector<ToolEvent> take_events() override { return std::exchange(events, {}); }
    bool acquire(GfxSwapchain&) override { return false; }
    bool present(bool wait) override { return wait; }
    std::size_t surface_bytes() const override { return 0; }
    void set_title(std::string_view text) override { title = text; }
    void set_rect(const DesktopRect& rect) override { moved = now.rect = rect; }
    void raise() override { ++raised; }
    void set_cursor(AppCursor) override {}
    void set_text_input(bool wanted, const Rect& at, bool) override {
        typing = wanted;
        caret = at;
    }
    void set_icon(std::span<const std::uint8_t>, int, int) override {}
    void set_above_main(bool on) override { above = on; }
};

struct FakeSystem : ToolWindowSystem {
    FakeDesktop& desktop;
    explicit FakeSystem(FakeDesktop& d) : desktop(d) {}
    std::unique_ptr<ToolWindow> create(const ToolWindowDesc& desc, std::string& error) override {
        desktop.asked = desc;
        if (desktop.refuses) {
            error = "no more windows";
            return nullptr;
        }
        ++desktop.made;
        return std::make_unique<FakeWindow>(desktop, desc);
    }
    std::vector<ToolMonitor> monitors() const override { return desktop.monitors; }
    ToolWindowState main_window() const override { return desktop.main; }
    std::optional<Vec2> pointer() const override { return desktop.pointer; }
    std::optional<const ToolWindow*> window_under_pointer() const override { return desktop.under; }
    void raise_main() override { ++desktop.mainRaised; }
};

// An app: its own window, with the dock in it, and the others.
struct App {
    FakeDesktop desktop;
    Strings strings;
    Ui main{"test", strings};
    Theme theme = Theme::graphite();
    MemoryClipboard clipboard;
    PanelRegistry panels = dock_test::panels();
    DockLayout layout = DockLayout::standard(panels);
    std::map<std::uint32_t, std::vector<PanelTab>> refused;
    std::vector<std::string> failed;
    std::unique_ptr<ToolWindows> tools;
    bool unsaved = false;  // the profiler has work that would be lost
    std::string typed;
    int saves = 0, frames = 0;
    bool dialog = false;  // the main window has one up
    int answers = 0;
    double now = 0.0;
    std::function<void(std::uint32_t)> more;  // run once, by the next build of any window

    explicit App(bool windows = true) {
        desktop.main.rect = {100, 100, 1200, 800};
        desktop.main.framebufferWidth = 1200;
        desktop.main.framebufferHeight = 800;
        ToolWindowsHooks hooks;
        hooks.declare = [this](Ui& ui, std::uint32_t window) { declare(ui, window); };
        hooks.setup = [this](Ui& ui) { ui.set_clipboard(&clipboard); };
        hooks.refused = [this](std::uint32_t window, const std::vector<PanelTab>& tabs) { refused[window] = tabs; };
        hooks.failed = [this](const std::string& why) { failed.push_back(why); };
        std::unique_ptr<ToolWindowSystem> system;
        if (windows) system = std::make_unique<FakeSystem>(desktop);
        tools = std::make_unique<ToolWindows>(layout, panels, strings, main, std::move(system), std::move(hooks));
        settle();
    }

    void declare(Ui& ui, std::uint32_t window) {
        if (window == 0) {
            NodeDesc save = button();
            save.input.shortcut = parse_shortcut("F").value();
            ui.leaf("save", save);
            saves += ui.response("test/save").clicks;
            if (dialog) {
                NodeDesc box;
                box.input.modal = true;
                ui.open("box", box);
                NodeDesc ok = button();
                ok.input.shortcut = parse_shortcut("Enter").value();
                ui.leaf("ok", ok);
                answers += ui.response("test/box/ok").clicks;
                ui.close();
            }
        }
        DockProps props;
        props.window = window;
        props.canFloat = true;
        props.body = [&](const PanelTab& tab) {
            if (tab.panel != "console") return;
            TextFieldProps field;
            field.name = literal_text("Filter");
            field.value = typed;
            typed = text_field(ui, "filter", field).value;
        };
        const DockResult said = dock(ui, "dock", layout, panels, props);
        if (said.floatAsked) tools->float_out(said.floatAsked->panel, said.floatAsked->file, window);
        if (more && window != 0) std::exchange(more, {})(window);
    }

    // One turn of the loop: the events, what needs a frame, the main window and the others.
    FrameRequest turn() {
        now += 1.0 / 60.0;
        tools->pump(now);
        FrameRequest request;
        tools->request_frames(now, request);
        const DrawSize size{1200, 800, 1.0f};
        if (main.next_frame(now, size).build || frames == 0) {
            main.begin(size, theme);
            declare(main, 0);
            main.end();
        }
        tools->build_due(now, theme);
        ++frames;
        return request;
    }

    void settle() {
        for (int i = 0; i < 8; ++i) turn();
        CHECK(main.errors().empty());
        for (const std::unique_ptr<ToolPane>& pane : tools->panes()) CHECK(pane->ui->errors().empty());
    }

    // The window of the system a panel is in; the test fails when it is in the main one.
    FakeWindow& window_of(const std::string& panel) {
        ToolPane* pane = tools->pane(layout.window_of(panel));
        REQUIRE(pane != nullptr);
        return *static_cast<FakeWindow*>(pane->window.get());
    }
    Ui& ui_of(const std::string& panel) { return *tools->ui_showing(panel); }
    std::string prefix(const std::string& panel) {
        const std::uint32_t id = layout.window_of(panel);
        return id == 0 ? "test/" : "tool" + std::to_string(id) + "/";
    }
    Vec2 middle_of(const std::string& panel, const std::string& id) {
        const Node* node = ui_of(panel).find(prefix(panel) + id);
        REQUIRE_MESSAGE(node != nullptr, "no node " << id);
        return {node->rect.x + node->rect.w * 0.5f, node->rect.y + node->rect.h * 0.5f};
    }

    // The pointer of the desktop, and what of this program is under it.
    void point(float x, float y, const ToolWindow* window, bool ours) {
        desktop.pointer = Vec2{x, y};
        desktop.under = ours ? std::optional<const ToolWindow*>(window) : std::nullopt;
    }
    // The tab of a panel of the main window taken and moved to a point of the desktop.
    void take(const std::string& panel) {
        const Vec2 at = middle_of(panel, "dock/tab/" + panel);
        point(100 + at.x, 100 + at.y, nullptr, true);
        tools->feed_main(InputEvent::move(at.x, at.y, now));
        tools->feed_main(InputEvent::down(at.x, at.y, now));
        turn();
        tools->feed_main(InputEvent::move(at.x + 40, at.y + 40, now));
        turn();
    }
    void carry(float x, float y, const ToolWindow* window, bool ours) {
        point(x, y, window, ours);
        tools->feed_main(InputEvent::move(x - 100, y - 100, now));
        turn();
    }
    void let_go(float x, float y) {
        tools->feed_main(InputEvent::up(x - 100, y - 100, now));
        settle();
    }
};

ToolEvent pointer(ToolEvent::Type type, float x, float y) {
    ToolEvent event;
    event.type = type;
    event.x = x;
    event.y = y;
    return event;
}

ToolEvent pressed(Key key) {
    ToolEvent event;
    event.type = ToolEvent::Type::KeyDown;
    event.key = key;
    return event;
}

ToolEvent of(ToolEvent::Type type) { return pointer(type, 0, 0); }

}  // namespace

TEST_CASE("tool windows: a panel floats into a window with its title, and closing it brings it home") {
    App app;
    REQUIRE(app.layout.open(app.panels, "console"));
    app.settle();
    CHECK(app.desktop.windows.empty());

    REQUIRE(app.tools->float_out("console", "", 0));
    app.settle();
    REQUIRE(app.desktop.windows.size() == 1);
    CHECK(app.desktop.made == 1);
    FakeWindow& window = app.window_of("console");
    CHECK(window.title == "console");
    CHECK(window.now.rect.x == 148);  // a step from the window it came from
    CHECK(window.now.rect.width == 360);
    CHECK(app.ui_of("console").find(app.prefix("console") + "dock/tab/console") != nullptr);
    CHECK(app.main.find("test/dock/tab/console") == nullptr);
    CHECK(app.layout.window(app.layout.window_of("console"))->monitor == "left");

    // Another panel moved into it: the same window of the system, named after what is in front.
    REQUIRE(app.layout.open(app.panels, "profiler"));
    REQUIRE(app.layout.float_panel(app.panels, "profiler", "", {}) != 0);
    app.settle();
    CHECK(app.desktop.windows.size() == 2);
    app.tools->set_above_main(true);
    CHECK(app.window_of("console").above);
    CHECK(app.window_of("profiler").above);

    CHECK(app.tools->reveal("console"));
    CHECK(app.window_of("console").raised == 1);
    CHECK(app.tools->reveal("viewport"));
    CHECK(app.desktop.mainRaised == 1);

    app.window_of("console").events.push_back(of(ToolEvent::Type::CloseRequest));
    app.settle();
    CHECK(app.desktop.windows.size() == 1);
    CHECK_FALSE(app.layout.contains("console"));  // closed with its window
    CHECK(app.refused.empty());
}

TEST_CASE("tool windows: a tab dragged out of the main window becomes a window, and dragged back it joins") {
    App app;
    REQUIRE(app.layout.open(app.panels, "console"));
    app.settle();

    // Out: let go over the desktop, beside the main window.
    app.take("console");
    app.carry(1700, 300, nullptr, false);
    CHECK(app.desktop.windows.empty());  // nothing moves until it is let go
    app.let_go(1700, 300);
    REQUIRE(app.layout.window_of("console") != 0);
    REQUIRE(app.desktop.windows.size() == 1);
    CHECK(app.window_of("console").now.rect.x == 1640);
    CHECK(app.window_of("console").now.rect.y == 312);
    CHECK(app.main.drag_data() == nullptr);

    // Back: from its window over the main one, where the main one's dock takes it.
    FakeWindow& window = app.window_of("console");
    Ui& ui = app.ui_of("console");
    const Vec2 tab = app.middle_of("console", "dock/tab/console");
    const DesktopRect at = window.now.rect;
    app.point(float(at.x) + tab.x, float(at.y) + tab.y, &window, true);
    window.events = {pointer(ToolEvent::Type::PointerMove, tab.x, tab.y),
                     pointer(ToolEvent::Type::PointerDown, tab.x, tab.y)};
    app.turn();
    window.events = {pointer(ToolEvent::Type::PointerMove, tab.x + 40, tab.y + 40)};
    app.turn();
    CHECK(ui.drag_data() != nullptr);
    const Vec2 hierarchy = app.middle_of("hierarchy", "dock/panel/hierarchy");
    const float x = 100 + hierarchy.x, y = 100 + hierarchy.y;
    app.point(x, y, nullptr, true);
    window.events = {pointer(ToolEvent::Type::PointerMove, x - float(at.x), y - float(at.y))};
    app.turn();
    app.turn();
    REQUIRE(app.main.drag_data() != nullptr);
    CHECK(app.layout.window_of("console") != 0);
    window.events = {pointer(ToolEvent::Type::PointerUp, x - float(at.x), y - float(at.y))};
    app.turn();
    app.settle();
    CHECK(app.layout.window_of("console") == 0);
    CHECK(app.desktop.windows.empty());  // it was all that window had
    CHECK(app.main.find("test/dock/tab/console") != nullptr);
    CHECK(app.main.drag_data() == nullptr);
}

TEST_CASE("tool windows: a drag given up leaves no trace, and one let go inside the main window makes no window") {
    App app;
    REQUIRE(app.layout.open(app.panels, "console"));
    REQUIRE(app.layout.open(app.panels, "profiler"));
    REQUIRE(app.tools->float_out("profiler", "", 0));
    app.settle();
    FakeWindow& window = app.window_of("profiler");

    app.take("console");
    app.carry(float(window.now.rect.x + 100), float(window.now.rect.y + 200), &window, true);
    CHECK(app.ui_of("profiler").drag_data() != nullptr);
    app.tools->feed_main(InputEvent::key_down(UiKey::Escape, 0, app.now));
    app.settle();
    CHECK(app.ui_of("profiler").drag_data() == nullptr);
    CHECK(app.layout.window_of("console") == 0);
    app.tools->feed_main(InputEvent::up(0, 0, app.now));
    app.settle();

    app.take("console");
    app.carry(700, 500, nullptr, true);
    app.let_go(700, 500);
    CHECK(app.layout.window_of("console") == 0);
    CHECK(app.desktop.made == 1);

    // Into the other window: it lands there.
    app.take("console");
    app.carry(float(window.now.rect.x + 180), float(window.now.rect.y + 200), &window, true);
    app.turn();
    app.let_go(float(window.now.rect.x + 180), float(window.now.rect.y + 200));
    CHECK(app.layout.window_of("console") == app.layout.window_of("profiler"));
    CHECK(app.desktop.made == 1);
}

TEST_CASE("tool windows: a window that did not change asks for no frame, and one out of sight is never built") {
    App app;
    REQUIRE(app.layout.open(app.panels, "console"));
    REQUIRE(app.tools->float_out("console", "", 0));
    app.settle();
    FakeWindow& window = app.window_of("console");

    for (int i = 0; i < 20; ++i) {
        const FrameRequest still = app.turn();
        CHECK_FALSE(still.work);
        CHECK_FALSE(still.animate);
        CHECK(still.wakeIn < 0.0);
    }
    CHECK(app.tools->build_due(app.now, app.theme).empty());

    // Its content changes: only it is due.
    app.tools->ui_showing("console")->invalidate();
    FrameRequest request;
    app.tools->request_frames(app.now, request);
    CHECK(request.work);
    CHECK(std::string(request.workOwner) == "toolwindow");
    CHECK(app.tools->build_due(app.now, app.theme).size() == 1);

    // Covered or minimized: it waits, and is built when it shows again.
    for (const bool minimized : {false, true}) {
        window.now.covered = !minimized;
        window.now.minimized = minimized;
        app.tools->ui_showing("console")->invalidate();
        FrameRequest none;
        app.tools->request_frames(app.now, none);
        CHECK_FALSE(none.work);
        CHECK(none.wakeIn < 0.0);
        CHECK(app.tools->build_due(app.now, app.theme).empty());
        window.now.covered = window.now.minimized = false;
        window.events.push_back(of(ToolEvent::Type::Changed));
        app.tools->pump(app.now);
        CHECK(app.tools->build_due(app.now, app.theme).size() == 1);
    }

    // A window whose draw had no surface is tried again, without spinning.
    app.tools->missed(app.layout.window_of("console"));
    FrameRequest later;
    app.tools->request_frames(app.now, later);
    CHECK_FALSE(later.work);
    CHECK(later.wakeIn > 0.05);
    CHECK(app.tools->build_due(app.now, app.theme).size() == 1);

    // Moved and resized by the person: the layout keeps where it is.
    window.now.rect = {300, 200, 640, 480};
    window.now.framebufferWidth = 640;
    window.now.framebufferHeight = 480;
    window.events.push_back(of(ToolEvent::Type::Changed));
    app.settle();
    const DockWindow* kept = app.layout.window(app.layout.window_of("console"));
    REQUIRE(kept != nullptr);
    CHECK(kept->x == 300);
    CHECK(kept->width == 640);
    CHECK_FALSE(window.moved);  // and does not move the window back
}

TEST_CASE("tool windows: the shortcuts of the program work from every window, the keys a field takes stay in it") {
    App app;
    REQUIRE(app.layout.open(app.panels, "console"));
    REQUIRE(app.tools->float_out("console", "", 0));
    app.settle();
    FakeWindow& window = app.window_of("console");
    Ui& ui = app.ui_of("console");

    window.events = {pressed(Key::F)};
    app.settle();
    CHECK(app.saves == 1);

    ui.set_focus(app.prefix("console") + "dock/panel/console/filter");
    app.settle();
    CHECK(window.typing);
    CHECK(window.caret.h > 0.0f);
    ToolEvent text = of(ToolEvent::Type::Text);
    text.text = "f";
    window.events = {pressed(Key::F), text};
    app.settle();
    CHECK(app.saves == 1);
    CHECK(app.typed == "f");
}

TEST_CASE("tool windows: a key of a tool window does not answer a dialog of the main one") {
    App app;
    REQUIRE(app.layout.open(app.panels, "console"));
    REQUIRE(app.tools->float_out("console", "", 0));
    app.settle();
    app.dialog = true;
    app.main.invalidate();
    app.settle();
    FakeWindow& window = app.window_of("console");
    window.events = {pressed(Key::Enter), pressed(Key::F)};
    app.settle();
    CHECK(app.answers == 0);
    CHECK(app.saves == 0);
    app.dialog = false;
    app.main.invalidate();
    app.settle();
    window.events = {pressed(Key::F)};
    app.settle();
    CHECK(app.saves == 1);
}

TEST_CASE("tool windows: a drag leaves no picture and no hover behind, whatever ends it") {
    App app;
    REQUIRE(app.layout.open(app.panels, "console"));
    REQUIRE(app.layout.open(app.panels, "profiler"));
    REQUIRE(app.tools->float_out("profiler", "", 0));
    app.settle();
    FakeWindow& other = app.window_of("profiler");
    Ui& there = app.ui_of("profiler");
    const float x = float(other.now.rect.x) + 100.0f, y = float(other.now.rect.y) + 100.0f;

    // Over the other window and off it again.
    app.take("console");
    app.carry(x, y, &other, true);
    REQUIRE(there.drag_data() != nullptr);
    app.carry(3000, 1000, nullptr, false);
    CHECK(there.drag_data() == nullptr);
    CHECK_FALSE(there.pointer());
    CHECK(there.hot().empty());

    // Escape, in the window the drag is over.
    app.carry(x, y, &other, true);
    REQUIRE(there.drag_data() != nullptr);
    other.events = {pressed(Key::Escape)};
    app.settle();
    CHECK(app.main.drag_data() == nullptr);
    CHECK(there.drag_data() == nullptr);
    CHECK_FALSE(there.pointer());
    app.let_go(x, y);
    CHECK(app.layout.window_of("console") == 0);

    // Dropped there: nothing stays hovered.
    app.take("console");
    app.carry(x, y, &other, true);
    app.let_go(x, y);
    CHECK(app.layout.window_of("console") == app.layout.window_of("profiler"));
    CHECK(there.drag_data() == nullptr);
    CHECK_FALSE(there.pointer());

    // The system takes the pointer from the window that holds the button: given up, not dropped.
    REQUIRE(app.layout.join(app.panels, "console"));
    app.settle();
    REQUIRE(app.tools->float_out("console", "", 0));
    app.settle();
    FakeWindow& source = app.window_of("console");
    const Vec2 held = app.middle_of("console", "dock/tab/console");
    app.point(float(source.now.rect.x) + held.x, float(source.now.rect.y) + held.y, &source, true);
    source.events = {pointer(ToolEvent::Type::PointerMove, held.x, held.y),
                     pointer(ToolEvent::Type::PointerDown, held.x, held.y)};
    app.turn();
    source.events = {pointer(ToolEvent::Type::PointerMove, held.x + 40, held.y + 40)};
    app.turn();
    app.point(300, 300, nullptr, true);
    source.events = {pointer(ToolEvent::Type::PointerMove, -500, -100)};
    app.turn();
    REQUIRE(app.main.drag_data() != nullptr);
    source.events = {of(ToolEvent::Type::PointerCancel)};
    app.settle();
    CHECK(app.main.drag_data() == nullptr);
    CHECK(app.ui_of("console").drag_data() == nullptr);
    CHECK(app.layout.window_of("console") != 0);
    REQUIRE(app.layout.join(app.panels, "console"));
    app.settle();

    // The window it comes from goes halfway: the two panels share it again.
    app.take("console");
    app.carry(x, y, &other, true);
    app.let_go(x, y);
    REQUIRE(app.layout.window_of("console") == app.layout.window_of("profiler"));
    const Vec2 tab = app.middle_of("console", "dock/tab/console");
    app.point(float(other.now.rect.x) + tab.x, float(other.now.rect.y) + tab.y, &other, true);
    other.events = {pointer(ToolEvent::Type::PointerMove, tab.x, tab.y),
                    pointer(ToolEvent::Type::PointerDown, tab.x, tab.y)};
    app.turn();
    other.events = {pointer(ToolEvent::Type::PointerMove, tab.x + 40, tab.y + 40)};
    app.turn();
    app.point(300, 300, nullptr, true);
    other.events = {pointer(ToolEvent::Type::PointerMove, -500, -100)};
    app.turn();
    REQUIRE(app.main.drag_data() != nullptr);
    REQUIRE(app.layout.close(app.panels, "console") == DockClose::Closed);
    REQUIRE(app.layout.close(app.panels, "profiler") == DockClose::Closed);
    app.settle();
    CHECK(app.tools->panes().empty());
    CHECK(app.main.drag_data() == nullptr);
    CHECK_FALSE(app.main.pointer());
}

TEST_CASE("tool windows: unsaved work keeps its window, and a system without windows folds them into the main one") {
    App app;
    PanelDef notes = dock_test::panel("notes", DockPlace::Bottom);
    notes.canClose = [&app](const std::string&) { return !app.unsaved; };
    REQUIRE(app.panels.add(notes));
    REQUIRE(app.layout.open(app.panels, "notes"));
    REQUIRE(app.tools->float_out("notes", "", 0));
    app.settle();
    app.unsaved = true;
    const std::uint32_t id = app.layout.window_of("notes");
    app.window_of("notes").events.push_back(of(ToolEvent::Type::CloseRequest));
    app.settle();
    CHECK(app.layout.window_of("notes") == id);
    CHECK(app.desktop.windows.size() == 1);
    CHECK(app.window_of("notes").raised == 1);
    REQUIRE(app.refused[id].size() == 1);
    CHECK(app.refused[id][0].panel == "notes");
    CHECK(app.layout.unsaved(app.panels).size() == 1);

    // No window from the system: the panel stays in the main one and the host hears why.
    REQUIRE(app.layout.open(app.panels, "console"));
    app.desktop.refuses = true;
    REQUIRE(app.tools->float_out("console", "", 0));
    app.settle();
    CHECK(app.layout.window_of("console") == 0);
    REQUIRE(app.failed.size() == 1);
    CHECK(app.failed[0] == "no more windows");

    App bare(false);
    CHECK_FALSE(bare.tools->supported());
    REQUIRE(bare.layout.open(bare.panels, "console"));
    CHECK_FALSE(bare.tools->float_out("console", "", 0));
    REQUIRE(bare.layout.float_panel(bare.panels, "console", "", {}) != 0);  // a layout read from a file
    bare.settle();
    CHECK(bare.layout.windows().size() == 1);
    CHECK(bare.main.find("test/dock/tab/console") != nullptr);
}

TEST_CASE("tool windows: a window kept on a monitor that is gone opens where it can be seen") {
    App app;
    REQUIRE(app.layout.open(app.panels, "console"));
    DockWindow far_away;
    far_away.monitor = "right";
    far_away.x = 6000;
    far_away.y = 3000;
    far_away.width = 500;
    far_away.height = 400;
    REQUIRE(app.layout.float_panel(app.panels, "console", "", far_away) != 0);
    app.settle();
    const DesktopRect at = app.window_of("console").now.rect;
    CHECK(at.x >= 0);
    CHECK(at.x + at.width <= 2560);
    CHECK(at.y >= 0);
    CHECK(at.y + at.height <= 1440);
}

TEST_CASE("tool windows: the panel alone over one window stays so whatever happens in the others") {
    App app;
    REQUIRE(app.layout.open(app.panels, "console"));
    REQUIRE(app.tools->float_out("console", "", 0));
    app.settle();
    const std::uint32_t other = app.layout.window_of("console");
    REQUIRE(app.layout.open(app.panels, "profiler"));
    const std::uint32_t group = app.layout.group_of("console")->id;
    REQUIRE(app.layout.move(app.panels, "profiler", "", {group, DockZone::Into}));

    REQUIRE(app.layout.maximize("hierarchy"));
    app.settle();
    CHECK(app.main.find("test/dock/panel/viewport") == nullptr);
    REQUIRE(app.layout.activate("console"));
    app.settle();
    CHECK(app.main.find("test/dock/panel/viewport") == nullptr);
    CHECK(app.layout.maximized().has_value());

    REQUIRE(app.layout.maximize("console"));
    app.settle();
    CHECK(app.ui_of("console").find(app.prefix("console") + "dock/tab/profiler") == nullptr);
    CHECK(app.main.find("test/dock/panel/viewport") == nullptr);
    app.layout.restore();
    app.settle();
    CHECK(app.main.find("test/dock/panel/viewport") != nullptr);
    CHECK(app.layout.maximized(other).has_value());
    CHECK(app.ui_of("console").find(app.prefix("console") + "dock/tab/profiler") == nullptr);
    REQUIRE(app.layout.activate("profiler"));
    app.settle();
    CHECK_FALSE(app.layout.maximized(other));
    CHECK(app.ui_of("console").find(app.prefix("console") + "dock/tab/console") != nullptr);
}

TEST_CASE("tool windows: two presses on a tab put back the panel of that window alone") {
    App app;
    REQUIRE(app.layout.open(app.panels, "console"));
    REQUIRE(app.tools->float_out("console", "", 0));
    app.settle();
    const std::uint32_t other = app.layout.window_of("console");
    REQUIRE(app.layout.open(app.panels, "profiler"));
    REQUIRE(app.layout.move(app.panels, "profiler", "", {app.layout.group_of("console")->id, DockZone::Into}));
    REQUIRE(app.layout.maximize("hierarchy"));
    REQUIRE(app.layout.maximize("console"));
    app.settle();

    const Node* tab = app.ui_of("console").find(app.prefix("console") + "dock/tab/console");
    REQUIRE(tab);
    const float x = tab->rect.x + tab->rect.w / 2, y = tab->rect.y + tab->rect.h / 2;
    for (int press = 0; press < 2; ++press) {
        app.window_of("console").events = {pointer(ToolEvent::Type::PointerMove, x, y),
                                           pointer(ToolEvent::Type::PointerDown, x, y),
                                           pointer(ToolEvent::Type::PointerUp, x, y)};
        app.turn();
    }
    app.settle();
    CHECK_FALSE(app.layout.maximized(other));
    CHECK(app.layout.maximized().has_value());
}

TEST_CASE("tool windows: a build that opens or closes windows and reveals a panel does it once none is walked") {
    App app;
    REQUIRE(app.layout.open(app.panels, "console"));
    REQUIRE(app.tools->float_out("console", "", 0));
    app.settle();

    // A button of a floating panel that opens another window and shows it.
    bool done = false;
    app.more = [&](std::uint32_t window) {
        REQUIRE(app.layout.open(app.panels, "profiler"));
        REQUIRE(app.tools->float_out("profiler", "", window));
        CHECK(app.tools->reveal("profiler"));
        CHECK(app.tools->panes().size() == 1);
        done = true;
    };
    app.ui_of("console").invalidate();
    app.settle();
    REQUIRE(done);
    REQUIRE(app.tools->panes().size() == 2);
    CHECK(app.window_of("profiler").raised == 1);

    // A button of a floating panel that joins itself to the main window and shows itself: the window that is being
    // built goes only after its build.
    done = false;
    app.more = [&](std::uint32_t window) {
        const std::string panel = window == app.layout.window_of("console") ? "console" : "profiler";
        REQUIRE(app.layout.join(app.panels, panel));
        CHECK(app.tools->reveal(panel));
        CHECK(app.tools->pane(window) != nullptr);
        done = true;
    };
    app.ui_of("console").invalidate();
    app.settle();
    REQUIRE(done);
    CHECK(app.layout.window_of("console") == 0);
    CHECK(app.tools->panes().size() == 1);
    CHECK(app.desktop.mainRaised == 1);
}

TEST_CASE("tool windows: a window of panels nobody registered waits, kept in the layout, until one is") {
    App app;
    PanelRegistry more = dock_test::panels();
    REQUIRE(more.add(dock_test::panel("baker", DockPlace::Bottom)));
    REQUIRE(app.layout.open(more, "baker"));  // as a file of a session with the plugin says
    DockWindow where;
    where.width = 500;
    where.height = 400;
    const std::uint32_t id = app.layout.float_panel(more, "baker", "", where);
    REQUIRE(id != 0);
    app.settle();
    CHECK(app.tools->panes().empty());
    CHECK(app.desktop.made == 0);
    REQUIRE(app.layout.window(id) != nullptr);
    CHECK(app.layout.window(id)->width == 500);

    REQUIRE(app.panels.add(dock_test::panel("baker", DockPlace::Bottom)));
    app.settle();
    REQUIRE(app.tools->panes().size() == 1);
    CHECK(app.window_of("baker").title == "baker");
    CHECK_FALSE(app.desktop.asked.focus);
}

TEST_CASE("tool windows: the events of a window of the system as the events of a Ui") {
    ToolEvent wheel = pointer(ToolEvent::Type::Wheel, 10, 20);
    wheel.dy = 3.0f;
    wheel.precise = true;
    const std::optional<InputEvent> scrolled = tool_input(wheel, 2.0);
    REQUIRE(scrolled);
    CHECK(scrolled->type == EventType::Wheel);
    ToolEvent right = pointer(ToolEvent::Type::PointerDown, 1, 2);
    right.button = 1;
    REQUIRE(tool_input(right, 0.0));
    CHECK(tool_input(right, 0.0)->button == PointerButton::Secondary);
    ToolEvent menu = of(ToolEvent::Type::KeyDown);
    menu.menuKey = true;
    REQUIRE(tool_input(menu, 0.0));
    CHECK(tool_input(menu, 0.0)->key == UiKey::Menu);
    for (const Key key : {Key::A, Key::Escape, Key::Enter, Key::Delete, Key::PageDown, Key::F12, Key::Left})
        CHECK(tool_input(pressed(key), 0.0).has_value());
    CHECK_FALSE(tool_input(of(ToolEvent::Type::CloseRequest), 0.0));
    CHECK_FALSE(tool_input(of(ToolEvent::Type::Changed), 0.0));
}
