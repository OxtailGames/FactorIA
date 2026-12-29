// The Vector panel built headless: what a still one costs, the controls by name, drawing, moving and editing nodes with
// the pointer, giving a gesture up, the layers, the files on disk, and a drawing of 20,000 paths.
#include <doctest.h>

#include <algorithm>
#include <array>
#include <filesystem>
#include <fstream>
#include <map>
#include <memory>
#include <string>
#include <vector>

#include "alloc_count.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/tooling/asset_import.h"
#include "shell.h"
#include "vector_panel.h"

namespace stdfs = std::filesystem;
namespace toolui = fa::toolui;
using namespace fa;
using namespace fa::editor;
using toolui::InputEvent;
using toolui::UiKey;

namespace {

struct Textures : PictureStore {
    std::uint64_t next = 0, live = 0;
    std::uint64_t make(int, int) override {
        ++live;
        return ++next;
    }
    void update(std::uint64_t, int, int, int, int, const std::uint8_t*, int) override {}
    void destroy(std::uint64_t) override { --live; }
    std::uint32_t view(std::uint64_t id) const override { return std::uint32_t(id); }
};

constexpr const char* kSvg = "assets/art/p.svg";
// Two squares and a triangle of three corners.
constexpr const char* kShapes = "<rect id=\"a\" x=\"10\" y=\"10\" width=\"20\" height=\"20\" fill=\"#d04030\"/>"
                                "<rect id=\"b\" x=\"50\" y=\"10\" width=\"20\" height=\"20\" fill=\"#3050d0\"/>"
                                "<path id=\"t\" d=\"M20 80 L40 50 L60 80 Z\" fill=\"#40a040\"/>";

struct Window {
    stdfs::path dir;
    CommandRegistry registry;
    std::unique_ptr<VectorModel> model;
    fa::editor::Shell shell;
    Textures textures;
    std::unique_ptr<VectorPanel> panel;
    VectorHost host;
    std::array<bool, kShellPanels> on{};
    std::array<bool*, kShellPanels> flags{};
    std::vector<VectorEditOutcome> edits;
    std::uint64_t files = 1;
    double time = 0.0;
    float areaHeight = 700.0f;  // of the room the panel is given
    bool declared = true;
    static constexpr float kWidth = 1280.0f, kHeight = 800.0f;

    explicit Window(const char* name, const std::string& body = kShapes, const char* viewBox = "0 0 100 100",
                    bool threaded = false)
        : dir(stdfs::temp_directory_path() / name),
          shell((stdfs::remove_all(dir), stdfs::create_directories(dir), dir / "layout.json"), dir / "missing.ini",
                {}) {
        for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &on[i];
        CHECK_FALSE(shell.ui().input_settings().pressTakesKeyboard);  // as in the editor's window
        register_asset_commands(registry, dir.string());
        model = std::make_unique<VectorModel>(
            dir.string(), [this](const std::string& n, const Json& args) { return registry.call(n, args); });
        panel = std::make_unique<VectorPanel>(textures, threaded);
        host.model = model.get();
        host.documents = [] { return std::vector<std::string>{kSvg}; };
        host.edited = [this](const VectorEditOutcome& out) { edits.push_back(out); };
        host.filesRevision = [this] { return files; };
        host.open = [this](const std::string& rel) {
            const bool ok = model->open(rel);
            panel->opened(*model, ok);
        };
        if (!body.empty()) {
            write(body, viewBox);
            host.open(kSvg);
            REQUIRE_MESSAGE(model->valid(), model->error());
            model->snapping.points = model->snapping.guides = false;
        }
        settle();
    }
    ~Window() {
        panel.reset();
        CHECK(textures.live == 0);
        model.reset();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }

    void write(const std::string& body, const char* viewBox = "0 0 100 100") {
        stdfs::create_directories((dir / kSvg).parent_path());
        std::ofstream out(dir / kSvg, std::ios::binary);
        out << "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"" << viewBox << "\">" << body << "</svg>";
    }
    std::string text() const {
        std::ifstream in(dir / kSvg, std::ios::binary);
        return std::string((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    }
    VecRect bounds(const std::string& ref) const {
        const int i = model->index_of(ref);
        REQUIRE_MESSAGE(i >= 0, ref);
        return model->scene().items[std::size_t(i)].bounds;
    }

    void frame() {
        toolui::Ui& ui = shell.ui();
        if (panel->update(ui, host)) ui.invalidate();
        shell.sync(flags);
        shell.begin(int(kWidth), int(kHeight), 1.0f, 0.0f);
        toolui::NodeDesc area;
        area.layout.height = areaHeight;
        area.layout.shrink = 0.0f;
        ui.open("vector-area", area);
        if (declared) panel->declare(ui, host);
        ui.close();
        shell.end(flags);
    }
    void settle() {
        for (int i = 0; i < 8; ++i) frame();
    }
    void send(const InputEvent& event) {
        (void)shell.ui().feed(event);
        settle();
    }
    toolui::FrameNeed need() {
        toolui::Ui& ui = shell.ui();
        return ui.next_frame(ui.now(), {int(kWidth), int(kHeight), 1.0f});
    }
    const toolui::Node* node(const std::string& name) {
        const std::string id = panel->node(name);
        return id.empty() ? nullptr : shell.ui().find(id);
    }
    void click(float x, float y) {
        time += 1.0;
        send(InputEvent::move(x, y, time));
        send(InputEvent::down(x, y, time));
        send(InputEvent::up(x, y, time));
    }
    void click_on(const std::string& name) {
        const toolui::Node* found = node(name);
        REQUIRE_MESSAGE(found, name);
        click(found->rect.x + found->rect.w * 0.5f, found->rect.y + found->rect.h * 0.5f);
    }
    // A point of the drawing in the window.
    Vec2 at(double x, double y) { return panel->drawing_to_window(shell.ui(), x, y); }
    void click_at(double x, double y) {
        const Vec2 p = at(x, y);
        click(p.x, p.y);
    }
    void drag(double x0, double y0, double x1, double y1, bool release = true) {
        time += 1.0;
        const Vec2 a = at(x0, y0), b = at(x1, y1);
        send(InputEvent::move(a.x, a.y, time));
        send(InputEvent::down(a.x, a.y, time));
        send(InputEvent::move(b.x, b.y, time));
        if (release) send(InputEvent::up(b.x, b.y, time));
    }
    void press(UiKey key) {
        time += 1.0;
        send(InputEvent::key_down(key, 0, time));
        send(InputEvent::key_up(key, 0, time));
    }
    void release_at(double x, double y) {
        const Vec2 p = at(x, y);
        send(InputEvent::up(p.x, p.y, time));
    }
};

void named_and_with_roles(Window& window) {
    for (const auto& [name, id] : window.panel->nodes()) {
        INFO(name, " ", id);
        const toolui::Node* found = window.shell.ui().find(id);
        REQUIRE(found);
        CHECK(found->role != toolui::Role::None);
        CHECK_FALSE(found->name.empty());
    }
}

}  // namespace

TEST_CASE("the Vector panel: with no drawing it offers a new one and asks for no frame") {
    Window window("fa_vector_panel_empty", "");
    CHECK(window.node("vec:open"));
    CHECK(window.node("vec:new"));
    CHECK_FALSE(window.node("vec:canvas"));
    const toolui::FrameNeed need = window.need();
    CHECK_FALSE(need.build);
    CHECK_FALSE(need.draw);
    CHECK(need.wakeIn < 0.0);
}

TEST_CASE("the Vector panel: New over a file that is there is another button, and Enter does not press it") {
    Window window("fa_vector_panel_new", "");
    std::vector<std::string> made;
    bool there = false;
    window.host.create = [&made](const std::string& name, int) { made.push_back(name); };
    window.host.exists = [&there](const std::string&) { return there; };
    window.click_on("vec:new");
    CHECK(window.node("vec:new:create"));
    CHECK_FALSE(window.node("vec:new:replace"));
    there = true;
    window.click_on("vec:new:name");
    window.press(UiKey::Enter);
    CHECK(made.empty());
    CHECK(window.node("vec:new:replace"));
    CHECK_FALSE(window.node("vec:new:create"));
    window.click_on("vec:new:replace");
    CHECK(made == std::vector<std::string>{"art/new"});
}

TEST_CASE(
    "the Vector panel: a still drawing asks for no frame and no memory, and every control has a role and a name") {
    Window window("fa_vector_panel_still");
    const toolui::FrameNeed need = window.need();
    CHECK_FALSE(need.build);
    CHECK_FALSE(need.draw);
    CHECK(need.wakeIn < 0.0);
    CHECK_FALSE(window.panel->picture_pending());

    for (const char* name : {"vec:canvas", "vec:tool:Select", "vec:tool:Node", "vec:tool:Pen", "vec:save", "vec:fit",
                             "vec:layer:a", "vec:layer:a:visible", "vec:layer:a:lock"})
        CHECK_MESSAGE(window.node(name), name);
    CHECK(window.panel->nodes().size() > 40);
    named_and_with_roles(window);
    window.click_on("vec:tool:Node");
    named_and_with_roles(window);

    // the ids are the same from one build to the next
    const auto ids = window.panel->nodes();
    window.shell.ui().invalidate();
    window.settle();
    CHECK(window.panel->nodes() == ids);

    // what runs once a frame with nothing new
    if constexpr (fa::editor::testing::kCountsAllocations) {
        const std::size_t before = fa::editor::testing::allocations();
        for (int i = 0; i < 100; ++i) (void)window.panel->update(window.shell.ui(), window.host);
        CHECK(fa::editor::testing::allocations() == before);
    }
}

TEST_CASE("the Vector panel: a drag of the Rectangle tool is one Undo step; Escape gives it up") {
    Window window("fa_vector_panel_rect");
    window.click_on("vec:tool:Rectangle");
    CHECK(window.panel->view().tool == VectorTool::Rectangle);
    window.drag(70, 60, 90, 90);
    REQUIRE(window.edits.size() == 1);
    CHECK_MESSAGE(window.edits[0].ok, window.edits[0].error);
    CHECK(window.edits[0].step != 0);
    REQUIRE(window.model->selection().size() == 1);
    const VecRect made = window.bounds(window.model->selection()[0]);
    CHECK(made.x0 == doctest::Approx(70).epsilon(0.02));
    CHECK(made.y1 == doctest::Approx(90).epsilon(0.02));

    const std::string before = window.text();
    window.drag(5, 40, 40, 45, false);
    CHECK(window.panel->dragging());
    window.press(UiKey::Escape);
    CHECK_FALSE(window.panel->dragging());
    window.release_at(40, 45);
    CHECK(window.edits.size() == 1);
    CHECK(window.text() == before);
}

TEST_CASE("the Vector panel: a shape is picked and dragged with the Select tool, and shows while it moves") {
    Window window("fa_vector_panel_move");
    window.click_at(20, 20);
    REQUIRE(window.model->selection() == std::vector<std::string>{"a"});
    CHECK(window.edits.empty());
    const std::string before = window.text();

    window.drag(20, 20, 30, 45, false);
    CHECK(window.model->previewing());
    CHECK(window.bounds("a").x0 == doctest::Approx(20).epsilon(0.02));
    CHECK(window.text() == before);  // not written yet
    window.release_at(30, 45);
    REQUIRE(window.edits.size() == 1);
    CHECK_MESSAGE(window.edits[0].ok, window.edits[0].error);
    CHECK(window.text() != before);
    CHECK(window.bounds("a").y0 == doctest::Approx(35).epsilon(0.02));

    // put away half way: the drawing is as it was
    const std::string moved = window.text();
    window.drag(30, 45, 60, 60, false);
    REQUIRE(window.panel->dragging());
    window.panel->idle(window.host);
    CHECK_FALSE(window.panel->dragging());
    CHECK_FALSE(window.model->previewing());
    CHECK(window.text() == moved);
    CHECK(window.edits.size() == 1);
}

TEST_CASE("the Vector panel: the Node tool drags an anchor in one step") {
    Window window("fa_vector_panel_node");
    window.click_on("vec:tool:Node");
    window.click_at(40, 70);  // inside the triangle
    REQUIRE(window.model->selection() == std::vector<std::string>{"t"});
    window.drag(40, 50, 44, 40);
    REQUIRE(window.edits.size() == 1);
    CHECK_MESSAGE(window.edits[0].ok, window.edits[0].error);
    CHECK(window.bounds("t").y0 == doctest::Approx(40).epsilon(0.02));
    CHECK(window.model->selected_nodes().size() == 1);
}

TEST_CASE("the Vector panel: the keys follow the last press, on the canvas and on a layer's row") {
    Window window("fa_vector_panel_keys");
    window.click_at(20, 20);
    REQUIRE(window.model->selection() == std::vector<std::string>{"a"});
    CHECK(window.panel->focused(window.shell.ui()));
    window.press(UiKey::Right);
    REQUIRE(window.edits.size() == 1);
    CHECK(window.bounds("a").x0 == doctest::Approx(11).epsilon(0.02));
    window.press(UiKey::Delete);
    REQUIRE(window.edits.size() == 2);
    CHECK(window.model->index_of("a") < 0);
    window.click_on("vec:layer:b");
    CHECK(window.panel->focused(window.shell.ui()));
    window.press(UiKey::Delete);
    REQUIRE(window.edits.size() == 3);
    CHECK(window.model->index_of("b") < 0);
    // Escape lets the selection go
    window.click_at(40, 70);
    REQUIRE(window.model->selection() == std::vector<std::string>{"t"});
    window.press(UiKey::Escape);
    CHECK(window.model->selection().empty());
}

TEST_CASE("the Vector panel: the Pen draws a path, Enter ends it") {
    Window window("fa_vector_panel_pen");
    window.click_on("vec:tool:Pen");
    const std::size_t shapes = window.model->scene().items.size();
    window.click_at(75, 50);
    window.click_at(90, 60);
    window.click_at(80, 90);
    CHECK(window.model->pen().active);
    CHECK(window.edits.empty());
    window.press(UiKey::Enter);
    CHECK_FALSE(window.model->pen().active);
    REQUIRE(window.edits.size() == 1);
    CHECK_MESSAGE(window.edits[0].ok, window.edits[0].error);
    CHECK(window.model->scene().items.size() == shapes + 1);
}

TEST_CASE("the Vector panel: a layer is picked, hidden and locked from its row") {
    Window window("fa_vector_panel_layers");
    window.click_on("vec:layer:b");
    CHECK(window.model->selection() == std::vector<std::string>{"b"});
    // what the inspector says of the shape, in words
    const auto nodes = window.shell.ui().nodes();
    CHECK(std::any_of(nodes.begin(), nodes.end(), [](const toolui::Node& n) { return n.name == "4 nodes, closed"; }));
    window.click_on("vec:layer:b:visible");
    REQUIRE(window.edits.size() == 1);
    CHECK_MESSAGE(window.edits[0].ok, window.edits[0].error);
    CHECK(window.model->scene().items[std::size_t(window.model->index_of("b"))].hidden);
    window.click_on("vec:layer:a:lock");
    REQUIRE(window.edits.size() == 2);
    CHECK(window.model->scene().items[std::size_t(window.model->index_of("a"))].locked);
    // a locked shape is not picked on the canvas
    window.click_at(95, 95);
    window.click_at(20, 20);
    CHECK(window.model->selection().empty());
}

TEST_CASE("the Vector panel: while the game runs nothing draws or moves") {
    Window window("fa_vector_panel_playing");
    window.host.editable = false;
    window.shell.ui().invalidate();
    window.settle();
    const std::string before = window.text();
    window.drag(20, 20, 40, 40);
    window.click_on("vec:layer:b:visible");
    CHECK(window.edits.empty());
    CHECK(window.text() == before);
}

TEST_CASE("the Vector panel: a file changed on disk is read again when the host says files changed") {
    Window window("fa_vector_panel_disk");
    window.write("<rect id=\"other\" x=\"1\" y=\"1\" width=\"8\" height=\"8\"/>");
    stdfs::last_write_time(window.dir / kSvg, stdfs::file_time_type::clock::now() + std::chrono::seconds(5));
    window.settle();
    CHECK(window.model->index_of("other") < 0);
    ++window.files;
    window.settle();
    CHECK(window.model->index_of("other") >= 0);
    CHECK(window.node("vec:layer:other"));
    CHECK_FALSE(window.node("vec:layer:a"));
}

TEST_CASE("the Vector panel: of 20,000 paths only those in sight are drawn and tried against the pointer") {
    // 200 x 100 squares, 10 apart
    std::string body;
    body.reserve(2'000'000);
    for (int i = 0; i < 20000; ++i) {
        const int x = (i % 200) * 10 + 1, y = (i / 200) * 10 + 1;
        body += "<path id=\"p" + std::to_string(i) + "\" d=\"M" + std::to_string(x) + " " + std::to_string(y) +
                "h8v8h-8z\"/>";
    }
    Window window("fa_vector_panel_many", body, "0 0 2000 1000");
    REQUIRE(window.model->scene().items.size() == 20000);
    CHECK_FALSE(window.need().build);
    // the layers are a virtual list: a few rows of the 20,000
    CHECK(window.panel->nodes().size() < 400);

    window.panel->view().canvas = {500.0, 300.0, 8.0, 8.0, toolui::CanvasRequest::None};
    window.shell.ui().invalidate();
    window.settle();
    const std::uint64_t before = window.shell.ui().work();
    window.shell.ui().invalidate();
    window.frame();
    // at 8 pixels a unit the canvas holds well under 200 x 100 units: some hundreds of squares
    CHECK(window.shell.ui().work() - before > 0);
    CHECK(window.shell.ui().work() - before < 1000);
    window.click_at(505, 305);  // the square at column 50 of row 30
    CHECK(window.model->selection() == std::vector<std::string>{"p6050"});

    // too large to run the command at every move: its outline moves, and the command runs when it is let go
    window.drag(505, 305, 525, 305, false);
    CHECK(window.panel->dragging());
    CHECK_FALSE(window.model->previewing());
    CHECK(window.edits.empty());
    window.release_at(525, 305);
    REQUIRE(window.edits.size() == 1);
    CHECK_MESSAGE(window.edits[0].ok, window.edits[0].error);
    CHECK(window.bounds("p6050").x0 == doctest::Approx(521).epsilon(0.001));
}

TEST_CASE("the Vector panel: a drawing opened while the panel has a passing size is fitted to the size it ends with") {
    Window window("fa_vector_panel_passing");
    const double fitted = window.panel->zoom();
    window.declared = false;
    window.settle();
    window.declared = true;
    window.areaHeight = 260.0f;
    window.host.open(kSvg);
    window.frame();  // a panel the dock has not placed yet: the canvas learns this size a build later
    window.areaHeight = 700.0f;
    window.frame();
    CHECK(window.panel->zoom() < fitted);
    window.settle();
    CHECK(window.panel->zoom() == doctest::Approx(fitted));
    CHECK_FALSE(window.need().build);
}

TEST_CASE("the Vector panel: a view that moved is drawn again once it rests, and the panel asks for that frame") {
    Window window("fa_vector_panel_settle");
    REQUIRE_FALSE(window.panel->picture_pending());
    const std::uint64_t drawn = window.panel->renderer().started();
    const VecRect before = window.panel->picture_region();
    const double zoom = window.panel->zoom();
    window.panel->view().canvas = {20.0, 20.0, zoom * 3.0, zoom * 3.0, toolui::CanvasRequest::None};
    window.shell.ui().invalidate();
    window.frame();
    CHECK(window.panel->picture_pending());
    CHECK(window.panel->renderer().started() == drawn);  // the old picture is stretched meanwhile
    toolui::Ui& ui = window.shell.ui();
    const toolui::FrameNeed waiting = ui.next_frame(ui.now(), {int(Window::kWidth), int(Window::kHeight), 1.0f});
    CHECK((waiting.build || (waiting.wakeIn >= 0.0 && waiting.wakeIn <= 0.2)));
    (void)ui.next_frame(ui.now() + 0.25, {int(Window::kWidth), int(Window::kHeight), 1.0f});
    ui.invalidate();
    window.settle();
    CHECK(window.panel->renderer().started() == drawn + 1);
    CHECK_FALSE(window.panel->picture_pending());
    CHECK(window.panel->picture_region().x0 > before.x0);
    const toolui::FrameNeed still = window.need();
    CHECK_FALSE(still.build);
    CHECK(still.wakeIn < 0.0);
}

TEST_CASE("the Vector panel: a drawing moved out of sight asks for no more frames") {
    Window window("fa_vector_panel_away");
    const double zoom = window.panel->zoom();
    window.panel->view().canvas = {20.0, 20.0, zoom * 3.0, zoom * 3.0, toolui::CanvasRequest::None};
    window.shell.ui().invalidate();
    window.frame();
    REQUIRE(window.panel->picture_pending());
    window.panel->view().canvas = {10000.0, 20.0, zoom * 3.0, zoom * 3.0, toolui::CanvasRequest::None};
    window.shell.ui().invalidate();
    window.settle();
    CHECK_FALSE(window.panel->picture_pending());
    CHECK(window.need().wakeIn < 0.0);
}

TEST_CASE("the Vector panel: a number typed and not confirmed is not set on the shape picked next") {
    Window window("fa_vector_panel_typed");
    window.click_at(20, 20);
    REQUIRE(window.model->selection() == std::vector<std::string>{"a"});
    window.settle();
    const VecRect a = window.bounds("a"), t = window.bounds("t");
    window.click_on("vec:insp:X");
    window.send(InputEvent::typed("33"));
    window.settle();
    window.click_at(40, 70);
    window.settle();
    REQUIRE(window.model->selection() == std::vector<std::string>{"t"});
    CHECK(window.bounds("t").x0 == doctest::Approx(t.x0));
    CHECK_FALSE(window.model->previewing());

    // confirmed, it is the shape's it was typed on (the click before may have confirmed the first one, on "a")
    CHECK((window.bounds("a").x0 == doctest::Approx(a.x0) || window.bounds("a").x0 == doctest::Approx(33)));
    window.edits.clear();
    window.click_on("vec:insp:X");
    window.send(InputEvent::typed("33"));
    window.press(UiKey::Enter);
    window.settle();
    CHECK(window.edits.size() == 1);
    CHECK(window.bounds("t").x0 == doctest::Approx(33).epsilon(0.02));
}

TEST_CASE("the Vector panel: Mod+G groups what is selected once, from the canvas and from the panel") {
    Window window("fa_vector_panel_group");
    window.model->select({"a", "b"});
    window.shell.ui().invalidate();
    window.settle();
    window.time += 1.0;
    const bool mac = window.shell.ui().input_settings().mac;
    const auto mod = static_cast<std::uint8_t>(mac ? toolui::mods::kSuper : toolui::mods::kCtrl);
    window.send(InputEvent::key_down(UiKey::G, mod, window.time));
    window.send(InputEvent::key_up(UiKey::G, mod, window.time));
    window.settle();
    CHECK(window.edits.size() <= 1);
    window.click_on("vec:layer:t");
    window.edits.clear();
    window.model->select({"a", "t"});
    window.shell.ui().invalidate();
    window.settle();
    window.time += 1.0;
    window.send(InputEvent::key_down(UiKey::G, mod, window.time));
    window.send(InputEvent::key_up(UiKey::G, mod, window.time));
    window.settle();
    CHECK(window.edits.size() == 1);
}

TEST_CASE("the Vector panel: the picture is drawn by a thread of its own and taken when it is done") {
    Window window("fa_vector_panel_thread", kShapes, "0 0 100 100", true);
    window.panel->renderer().finish();
    window.settle();
    CHECK_FALSE(window.panel->picture_pending());
    CHECK(window.panel->picture_region().width() > 0.0);
    CHECK(window.panel->renderer().started() == 1);
    for (int i = 0; i < 20; ++i) window.frame();
    CHECK(window.panel->renderer().started() == 1);
    // another drawing: the picture of the one before is not shown as this one's
    window.write("<rect id=\"other\" x=\"1\" y=\"1\" width=\"8\" height=\"8\"/>");
    window.host.open(kSvg);
    CHECK(window.panel->picture_region().width() == 0.0);
    window.settle();
    window.panel->renderer().finish();
    window.settle();
    CHECK(window.panel->picture_region().width() > 0.0);
    CHECK(window.panel->renderer().started() == 2);
}
