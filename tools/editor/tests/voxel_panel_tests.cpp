// The Voxel panel built headless: a still one asks for no frame, a big document builds what a small one does, a big slice is composed
// over several frames, a stroke is one command and a given up one none, and the keys stay with the slice after a button.
#include <doctest.h>

#include <array>
#include <filesystem>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "shell.h"
#include "voxel_panel.h"

namespace stdfs = std::filesystem;
namespace toolui = fa::toolui;
using fa::Json;
using fa::editor::PictureStore;
using fa::editor::VoxelHost;
using fa::editor::VoxelPanel;
using fa::editor::VoxelUi;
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

std::shared_ptr<const fa::VoxelDoc> document(int sx, int sy, int sz, int layers = 1, int frames = 1) {
    auto made = fa::make_voxel_doc({sx, sy, sz});
    REQUIRE(made.ok());
    auto doc = std::make_shared<fa::VoxelDoc>(std::move(*made));
    doc->palette[1] = {255, 0, 0, 255};
    doc->palette[2] = {0, 255, 0, 255};
    for (int l = 1; l < layers; ++l) doc->layers.push_back({"Layer " + std::to_string(l + 1), true});
    doc->frames.resize(static_cast<std::size_t>(frames));
    doc->grids.assign(static_cast<std::size_t>(layers) * static_cast<std::size_t>(frames), fa::VoxelGrid(sx, sy, sz));
    return doc;
}

struct Window {
    double time = 10.0;
    stdfs::path dir;
    std::unique_ptr<fa::editor::Shell> shell;
    Textures textures;
    std::unique_ptr<VoxelPanel> panel;
    VoxelUi state;
    VoxelHost host;
    std::array<bool, fa::editor::kShellPanels> on{};
    std::array<bool*, fa::editor::kShellPanels> flags{};
    std::vector<std::pair<std::string, Json>> commands;
    std::vector<std::string> opened;
    static constexpr float kWidth = 1024.0f, kHeight = 642.0f;

    Window() {
        dir = fa::fs::make_temp_dir("fa_voxel_window").value();
        shell = std::make_unique<fa::editor::Shell>(dir / "layout.json", dir / "missing.ini", nullptr);
        for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &on[i];
        panel = std::make_unique<VoxelPanel>(textures);
        host.state = &state;
        host.editable = true;
        host.open = [this](const std::string& p) { opened.push_back(p); };
        host.reload = [] {};
        host.run = [this](const std::string& command, const Json& args) { commands.emplace_back(command, args); };
        host.bake = [] {};
        host.cancelBake = [] {};
    }
    ~Window() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void open(std::shared_ptr<const fa::VoxelDoc> doc) {
        state.openPath = state.path = "assets/voxels/a.voxel.json";
        state.doc = std::move(doc);
        ++state.docVersion;
        state.sel.color = 1;
        settle();
    }
    void frame() {
        shell->sync(flags);
        shell->begin(int(kWidth), int(kHeight), 1.0f, 0.0f);
        toolui::Ui& ui = shell->ui();
        toolui::NodeDesc area;
        area.layout.height = 600.0f;
        area.layout.shrink = 0.0f;
        ui.open("voxel-area", area);
        panel->declare(ui, host);
        ui.close();
        shell->end(flags);
    }
    void settle() {
        for (int i = 0; i < 8; ++i) frame();
    }
    void send(const InputEvent& event) {
        (void)shell->ui().feed(event);
        frame();
        frame();
    }
    const toolui::Node* node(const std::string& name) {
        for (const auto& [at, id] : panel->nodes())
            if (at == name) return shell->ui().find(id);
        return nullptr;
    }
    void click(fa::Vec2 p) {
        time += 2.0;
        send(InputEvent::move(p.x, p.y, time));
        send(InputEvent::down(p.x, p.y, time));
        send(InputEvent::up(p.x, p.y, time + 0.05));
        settle();
    }
    void click(const std::string& name) {
        const toolui::Node* n = node(name);
        REQUIRE_MESSAGE(n, name);
        click(fa::Vec2{n->rect.x + n->rect.w * 0.5f, n->rect.y + n->rect.h * 0.5f});
    }
    void press(UiKey key) {
        time += 0.5;
        send(InputEvent::key_down(key, 0, time));
        send(InputEvent::key_up(key, 0, time + 0.05));
        settle();
    }
    // The window position of the middle of a cell of the slice.
    fa::Vec2 cell(int x, int z) {
        const toolui::Node* n = node("vox:canvas");
        REQUIRE(n);
        const fa::Vec2 at = panel->cell_middle(x, z);
        return {n->rect.x + at.x, n->rect.y + at.y};
    }
    bool still() {
        toolui::Ui& ui = shell->ui();
        const toolui::FrameNeed need = ui.next_frame(ui.now() + 100.0, {int(kWidth), int(kHeight), 1.0f});
        return !need.build && !need.draw && need.wakeIn < 0.0;
    }
};

}  // namespace

TEST_CASE("the Voxel panel: still, it asks for no frame, with nothing open and with a document") {
    Window w;
    w.settle();
    CHECK(w.still());
    CHECK(w.node("vox:path"));
    CHECK_FALSE(w.node("vox:canvas"));
    w.open(document(8, 4, 8));
    REQUIRE(w.node("vox:canvas"));
    CHECK(w.node("vox:palette"));
    CHECK(w.node("vox:layers"));
    CHECK(w.node("vox:frames"));
    CHECK(w.node("vox:mode"));
    CHECK(w.still());
    CHECK(w.textures.live == 2);  // the slice and the palette
}

TEST_CASE("the Voxel panel: a big document makes the nodes that a small one makes") {
    std::array<std::size_t, 2> nodes{};
    const std::array<int, 2> side{8, 256};
    for (std::size_t n = 0; n < side.size(); ++n) {
        Window w;
        w.open(document(side[n], 4, side[n], 8, 8));
        nodes[n] = w.shell->ui().nodes().size();
        CHECK(w.still());
    }
    CHECK(nodes[1] == nodes[0]);
}

TEST_CASE("the Voxel panel: a slice bigger than one build's share is composed over several frames") {
    Window w;
    w.settle();
    w.state.openPath = "assets/voxels/a.voxel.json";
    w.state.doc = document(1024, 1, 512);  // four shares of VoxelPanel::kComposeCells
    ++w.state.docVersion;
    w.frame();
    w.frame();
    CHECK_FALSE(w.still());
    for (int i = 0; i < 12; ++i) w.frame();
    CHECK(w.still());
}

TEST_CASE("the Voxel panel: a drag on the slice is one voxel.set, the right button erases") {
    Window w;
    w.open(document(8, 4, 8));
    const fa::Vec2 from = w.cell(1, 2), to = w.cell(4, 2);
    w.send(InputEvent::move(from.x, from.y, 20.0));
    w.send(InputEvent::down(from.x, from.y, 20.0));
    w.send(InputEvent::move(to.x, to.y, 20.1));
    CHECK(w.commands.empty());
    w.send(InputEvent::up(to.x, to.y, 20.2));
    REQUIRE(w.commands.size() == 1);
    CHECK(w.commands[0].first == "voxel.set");
    REQUIRE(w.commands[0].second.contains("cells"));
    CHECK(w.commands[0].second["cells"].size() == 4);  // 1 to 4, no hole
    CHECK_FALSE(w.state.stroke.active());

    w.commands.clear();
    w.click(w.cell(3, 3));  // a click is a stroke of one cell
    CHECK(w.commands.size() == 1);

    w.commands.clear();
    const fa::Vec2 p = w.cell(2, 2);
    w.send(InputEvent::move(p.x, p.y, 40.0));
    w.send(InputEvent::down(p.x, p.y, 40.0, toolui::PointerButton::Secondary));
    w.send(InputEvent::up(p.x, p.y, 40.1, toolui::PointerButton::Secondary));
    REQUIRE(w.commands.size() == 1);
    REQUIRE(w.commands[0].second["cells"].size() == 1);
    CHECK(w.commands[0].second["cells"][0].dump().find('1') == std::string::npos);  // index 0: erased
}

TEST_CASE("the Voxel panel: Escape, losing the window and a running game give a stroke up") {
    Window w;
    w.open(document(8, 4, 8));
    const fa::Vec2 from = w.cell(1, 1), to = w.cell(5, 1);
    const auto begin = [&](double t) {
        w.send(InputEvent::move(from.x, from.y, t));
        w.send(InputEvent::down(from.x, from.y, t));
        w.send(InputEvent::move(to.x, to.y, t + 0.1));
        CHECK(w.state.stroke.active());
    };
    const auto release = [&](double t) { w.send(InputEvent::up(to.x, to.y, t)); };

    begin(20.0);
    w.send(InputEvent::key_down(UiKey::Escape, 0, 20.2));
    release(20.3);
    CHECK_FALSE(w.state.stroke.active());

    begin(30.0);
    ++w.host.focusLosses;
    w.send(InputEvent::window_focus(false, 30.2));
    release(30.3);
    CHECK_FALSE(w.state.stroke.active());
    w.send(InputEvent::window_focus(true, 30.4));

    begin(40.0);
    w.host.editable = false;
    w.settle();
    release(40.3);
    CHECK_FALSE(w.state.stroke.active());
    CHECK(w.commands.empty());

    // and while the game runs no stroke starts
    w.send(InputEvent::down(from.x, from.y, 50.0));
    CHECK_FALSE(w.state.stroke.active());
    release(50.1);
    CHECK(w.commands.empty());
}

TEST_CASE("the Voxel panel: a press on a button leaves the keys on the slice") {
    Window w;
    w.open(document(8, 4, 8));
    w.click(w.cell(1, 1));
    const std::string canvas = w.shell->ui().focus();
    REQUIRE(canvas == w.node("vox:canvas")->id);
    w.click("vox:fit");
    CHECK(w.shell->ui().focus() == canvas);
    // the same from a button before anything had the keyboard in the slice
    Window other;
    other.open(document(8, 4, 8));
    other.click("vox:add-layer");
    CHECK(other.commands.size() == 1);
    CHECK(other.commands[0].first == "voxel.add_layer");
    const fa::Vec2 from = other.cell(1, 1), to = other.cell(5, 1);
    other.send(InputEvent::move(from.x, from.y, 90.0));
    other.send(InputEvent::down(from.x, from.y, 90.0));
    other.send(InputEvent::move(to.x, to.y, 90.1));
    other.send(InputEvent::key_down(UiKey::Escape, 0, 90.2));
    other.send(InputEvent::up(to.x, to.y, 90.3));
    CHECK(other.commands.size() == 1);
}

TEST_CASE("the Voxel panel: text left in a field is written before the button that took the keyboard acts") {
    // a press and its release that arrive in one frame: the field gives its text up in the build that sees the click
    const auto type_and_press = [](Window& w, const char* field, const char* text, const char* button) {
        REQUIRE(w.node(field));
        w.shell->reveal(std::string(w.node(field)->id));  // the frames are under the fold of a short panel
        w.settle();
        w.click(field);
        CHECK(w.shell->ui().focus().starts_with(w.node(field)->id));
        w.send(InputEvent::key_down(
            UiKey::A, w.shell->ui().input_settings().mac ? toolui::mods::kSuper : toolui::mods::kCtrl, w.time + 0.2));
        w.send(InputEvent::typed(text));
        CHECK(w.commands.empty());
        const toolui::Node* n = w.node(button);
        REQUIRE(n);
        const fa::Vec2 at{n->rect.x + n->rect.w * 0.5f, n->rect.y + n->rect.h * 0.5f};
        toolui::Ui& ui = w.shell->ui();
        (void)ui.feed(InputEvent::move(at.x, at.y, w.time + 1.0));
        (void)ui.feed(InputEvent::down(at.x, at.y, w.time + 1.0));
        (void)ui.feed(InputEvent::up(at.x, at.y, w.time + 1.05));
        w.settle();
    };
    {
        Window w;
        w.open(document(8, 4, 8, 3));
        w.state.sel.layer = 1;
        w.settle();
        type_and_press(w, "vox:layer-name", "Roof", "vox:remove-layer");
        REQUIRE(w.commands.size() == 2);
        CHECK(w.commands[0].first == "voxel.set_layer");
        CHECK(w.commands[0].second["layer"].get<int>() == 1);
        CHECK(w.commands[0].second["name"].get<std::string>() == "Roof");
        CHECK(w.commands[1].first == "voxel.remove_layer");
        CHECK(w.commands[1].second["layer"].get<int>() == 1);
    }
    {
        Window w;
        w.open(document(8, 4, 8, 1, 3));
        w.state.sel.frame = 1;
        w.settle();
        type_and_press(w, "vox:duration", "0.5", "vox:remove-frame");
        REQUIRE(w.commands.size() == 2);
        CHECK(w.commands[0].first == "voxel.set_frame");
        CHECK(w.commands[0].second["frame"].get<int>() == 1);
        CHECK(w.commands[1].first == "voxel.remove_frame");
        CHECK(w.commands[1].second["frame"].get<int>() == 1);
    }
}
