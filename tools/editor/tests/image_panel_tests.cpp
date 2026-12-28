// The Image panel built headless: what a still one costs, the controls by name, painting and cancelling with the pointer,
// the layers, playback and the ants by the wake list.
#include <doctest.h>

#include <array>
#include <filesystem>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "eyedropper.h"
#include "fa/tooling/asset_import.h"
#include "image_panel.h"
#include "shell.h"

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

constexpr const char* kDoc = "assets/art/p.image.json";

struct Window {
    stdfs::path dir;
    CommandRegistry registry;
    std::unique_ptr<ImageModel> model;
    fa::editor::Shell shell;
    Textures textures;
    std::unique_ptr<ImagePanel> panel;
    ImageHost host;
    std::array<bool, kShellPanels> on{};
    std::array<bool*, kShellPanels> flags{};
    std::vector<ImageEditOutcome> edits;
    double time = 0.0;
    static constexpr float kWidth = 1280.0f, kHeight = 800.0f;

    explicit Window(const char* name, bool withDocument = true)
        : dir(stdfs::temp_directory_path() / name),
          shell((stdfs::remove_all(dir), stdfs::create_directories(dir), dir / "layout.json"), dir / "missing.ini",
                {}) {
        for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &on[i];
        register_asset_commands(registry, dir.string());
        model = std::make_unique<ImageModel>(
            dir.string(), [this](const std::string& n, const Json& args) { return registry.call(n, args); });
        panel = std::make_unique<ImagePanel>(textures, false);
        host.model = model.get();
        host.documents = [] { return std::vector<std::string>{kDoc}; };
        host.command = [this](const std::string& n, const Json& args) { return registry.call(n, args); };
        host.edited = [this](const ImageEditOutcome& out) { edits.push_back(out); };
        host.open = [this](const std::string& rel) {
            const bool ok = model->open(rel);
            panel->opened(*model, ok);
            return ok;
        };
        if (withDocument) {
            const CommandResult r =
                registry.call("image.create",
                              Json::object({{"path", kDoc}, {"width", 64}, {"height", 48}, {"layers", Json::array()}}));
            REQUIRE_MESSAGE(r.ok, r.error.dump());
            REQUIRE(host.open(kDoc));
            REQUIRE(model->add_layer("pixels").ok);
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

    void frame() {
        toolui::Ui& ui = shell.ui();
        if (panel->update(ui, host)) ui.invalidate();
        shell.sync(flags);
        shell.begin(int(kWidth), int(kHeight), 1.0f, 0.0f);
        toolui::NodeDesc area;
        area.layout.height = 700.0f;
        area.layout.shrink = 0.0f;
        ui.open("img", area);
        panel->declare(ui, host);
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
        return ui.next_frame(ui.now() + 100.0, {int(kWidth), int(kHeight), 1.0f});
    }
    const toolui::Node* node(const std::string& name) {
        const std::string id = panel->node(name);
        return id.empty() ? nullptr : shell.ui().find(id);
    }
    void click_on(const std::string& name) {
        const toolui::Node* found = node(name);
        REQUIRE_MESSAGE(found, name);
        click(found->rect.x + found->rect.w * 0.5f, found->rect.y + found->rect.h * 0.5f);
    }
    void click(float x, float y) {
        time += 1.0;
        send(InputEvent::move(x, y, time));
        send(InputEvent::down(x, y, time));
        send(InputEvent::up(x, y, time));
    }
    // A button of a widget's own, by the end of its id.
    const toolui::Node* part(std::string_view tail) {
        for (const toolui::Node& n : shell.ui().nodes())
            if (n.id.ends_with(tail) && n.shown) return &n;
        return nullptr;
    }
    // A point of the picture in the window.
    Vec2 at(float x, float y) { return panel->image_to_window(shell.ui(), x, y); }
    void drag(float x0, float y0, float x1, float y1, bool release = true) {
        time += 1.0;
        const Vec2 a = at(x0, y0), b = at(x1, y1);
        send(InputEvent::move(a.x, a.y, time));
        send(InputEvent::down(a.x, a.y, time));
        send(InputEvent::move(b.x, b.y, time));
        if (release) send(InputEvent::up(b.x, b.y, time));
    }
    int alpha(int x, int y) {
        ImageModel other(dir.string(),
                         [this](const std::string& n, const Json& args) { return registry.call(n, args); });
        REQUIRE(other.open(kDoc));
        const Image& p = other.picture();
        return p.rgba[(std::size_t(y) * std::size_t(p.width) + std::size_t(x)) * 4 + 3];
    }
};

}  // namespace

TEST_CASE("the Image panel: with no document it offers a new one and asks for no frame") {
    Window window("fa_image_panel_empty", false);
    CHECK(window.node("img:open"));
    CHECK(window.node("img:new"));
    CHECK_FALSE(window.node("img:canvas"));
    const toolui::FrameNeed need = window.need();
    CHECK_FALSE(need.build);
    CHECK_FALSE(need.draw);
    CHECK(need.wakeIn < 0.0);
}

TEST_CASE("the Image panel: a still document asks for no frame, and every control has a role and a name") {
    Window window("fa_image_panel_still");
    const toolui::FrameNeed need = window.need();
    CHECK_FALSE(need.build);
    CHECK_FALSE(need.draw);
    CHECK(need.wakeIn < 0.0);

    CHECK(window.panel->nodes().size() > 30);
    for (const auto& [name, id] : window.panel->nodes()) {
        INFO(name, " ", id);
        const toolui::Node* found = window.shell.ui().find(id);
        REQUIRE(found);
        CHECK(found->role != toolui::Role::None);
        CHECK_FALSE(found->name.empty());
    }
}

TEST_CASE("the Image panel: the pointer paints one Undo step; Escape gives a stroke up") {
    Window window("fa_image_panel_paint");
    window.click_on("img:tool:brush");
    CHECK(window.panel->view().tool == ImageTool::Brush);
    window.panel->view().brush.size = 6;
    window.drag(10, 20, 40, 20);
    REQUIRE(window.edits.size() == 1);
    CHECK_MESSAGE(window.edits[0].ok, window.edits[0].error);
    CHECK(window.alpha(25, 20) == 255);
    CHECK(window.alpha(25, 40) == 0);

    window.drag(10, 35, 40, 35, false);
    CHECK(window.panel->dragging());
    window.send(InputEvent::key_down(UiKey::Escape, 0, window.time));
    CHECK_FALSE(window.panel->dragging());
    const Vec2 end = window.at(40, 35);
    window.send(InputEvent::up(end.x, end.y, window.time));
    CHECK(window.edits.size() == 1);
    CHECK(window.alpha(25, 35) == 0);
}

TEST_CASE("the Image panel: Escape and Enter of a polygon work from a button of the panel and over the canvas") {
    Window window("fa_image_panel_confirm");
    window.click_on("img:tool:polygon");
    const auto corners = [&] {
        for (const auto& [x, y] : {std::pair{10.0f, 10.0f}, {40.0f, 10.0f}, {40.0f, 30.0f}}) {
            const Vec2 p = window.at(x, y);
            window.click(p.x, p.y);
        }
    };
    const auto press = [&](UiKey k) {
        window.time += 1.0;
        window.send(InputEvent::key_down(k, 0, window.time));
        window.send(InputEvent::key_up(k, 0, window.time));
    };
    // the keyboard on a button of the panel, the pointer away
    corners();
    REQUIRE_FALSE(window.model->has_selection());
    window.click_on("img:grid");
    window.send(InputEvent::move(1200, 780, window.time));
    press(UiKey::Enter);
    CHECK(window.model->has_selection());
    REQUIRE(window.model->deselect().ok);
    window.settle();

    corners();
    window.click_on("img:grid");
    press(UiKey::Escape);
    press(UiKey::Enter);  // nothing left to close
    CHECK_FALSE(window.model->has_selection());

    // the last press outside the panel: only with the pointer over the canvas
    corners();
    window.click(1200, 780);
    press(UiKey::Enter);
    CHECK_FALSE(window.model->has_selection());
    const Vec2 over = window.at(20, 40);
    window.send(InputEvent::move(over.x, over.y, window.time));
    press(UiKey::Enter);
    CHECK(window.model->has_selection());
}

TEST_CASE("the Image panel: a gesture is given up when the panel is put away") {
    Window window("fa_image_panel_idle");
    window.click_on("img:tool:brush");
    window.drag(10, 20, 40, 20, false);
    REQUIRE(window.panel->dragging());
    window.panel->idle(window.host);
    CHECK_FALSE(window.panel->dragging());
    CHECK(window.edits.empty());
    CHECK(window.alpha(25, 20) == 0);
}

TEST_CASE("the Image panel: playback wakes itself by the frame's time, and only while it plays") {
    Window window("fa_image_panel_play");
    CHECK_FALSE(window.node("img:frame:play"));  // a picture of one frame has no frame bar
    REQUIRE(window.model->add_frame(false).ok);
    window.settle();
    window.click_on("img:frame:add");
    REQUIRE(window.model->frame_count() == 3);
    window.click_on("img:frame:play");
    CHECK(window.panel->view().playing);
    window.send(InputEvent::move(1.0f, 1.0f, window.time));  // a build for something else keeps the wake
    toolui::Ui& ui = window.shell.ui();
    const toolui::FrameNeed playing = ui.next_frame(ui.now(), {int(Window::kWidth), int(Window::kHeight), 1.0f});
    CHECK((playing.build || playing.wakeIn >= 0.0));
    const int before = window.model->frame();
    ui.next_frame(ui.now() + window.model->frame_duration(before) / 1000.0 + 0.001,
                  {int(Window::kWidth), int(Window::kHeight), 1.0f});
    window.frame();
    CHECK(window.model->frame() != before);
    window.click_on("img:frame:play");
    CHECK_FALSE(window.panel->view().playing);
    window.settle();
    const toolui::FrameNeed still = window.need();
    CHECK_FALSE(still.build);
    CHECK(still.wakeIn < 0.0);
}

TEST_CASE("the Image panel: Check art opens its section in the side column, with a line per rule") {
    Window window("fa_image_panel_art");
    window.panel->view().brush.size = 8;
    window.drag(20, 20, 40, 20);
    window.panel->view().artOpen = true;
    window.shell.ui().invalidate();
    window.settle();
    window.click_on("img:art:check");
    CHECK(window.panel->art().open);
    CHECK_MESSAGE(window.panel->art().error.empty(), window.panel->art().error);
    CHECK(window.node("art:verdict"));
    CHECK(window.node("art:check"));
    window.click_on("art:close");
    CHECK_FALSE(window.panel->art().open);
    CHECK_FALSE(window.node("art:verdict"));
}

TEST_CASE("eyedropper: the pixel of a picture drawn into a rectangle; none outside it") {
    Image picture;
    picture.width = 4;
    picture.height = 2;
    picture.rgba.assign(4 * 2 * 4, 0);
    picture.set_pixel(3, 1, Color{1, 0, 0, 0.5f});
    const auto hit = eyedrop_picture(picture, {100, 50}, {40, 20}, {139.9f, 69.9f});
    REQUIRE(hit);
    CHECK(hit->r == doctest::Approx(1.0f));
    CHECK(hit->a == 1.0f);  // what is on screen is opaque
    CHECK(eyedrop_picture(picture, {100, 50}, {40, 20}, {100, 50})->r == doctest::Approx(0.0f));
    CHECK_FALSE(eyedrop_picture(picture, {100, 50}, {40, 20}, {140, 60}));
    CHECK_FALSE(eyedrop_picture(picture, {100, 50}, {40, 20}, {99.9f, 60}));
    CHECK_FALSE(eyedrop_picture(Image{}, {100, 50}, {40, 20}, {110, 60}));
}

TEST_CASE("the Image panel: the colour's dropper reads the canvas between two frames; Escape gives it up") {
    Window window("fa_image_panel_dropper");
    Eyedropper dropper;
    int asked = 0;
    window.host.dropper = dropper.host([&asked] { ++asked; });
    window.click_on("img:tool:brush");
    ImageBrushSettings& brush = window.panel->view().brush;
    brush.size = 8;
    brush.color = Color{1, 0, 0, 1};
    window.drag(20, 20, 40, 20);
    brush.color = Color{0, 1, 0, 1};

    const auto arm = [&window] {
        window.click_on("img:color");
        const toolui::Node* button = window.part("/dropper");
        REQUIRE(button);
        window.click(button->rect.x + button->rect.w * 0.5f, button->rect.y + button->rect.h * 0.5f);
    };
    arm();
    REQUIRE(window.part("/catcher"));
    window.send(InputEvent::key_down(UiKey::Escape, 0, window.time += 1.0));
    window.send(InputEvent::key_up(UiKey::Escape, 0, window.time += 1.0));
    CHECK_FALSE(window.part("/catcher"));  // given up: the picker stays, nothing was asked
    CHECK(asked == 0);
    const toolui::Node* button = window.part("/dropper");
    REQUIRE(button);
    window.click(button->rect.x + button->rect.w * 0.5f, button->rect.y + button->rect.h * 0.5f);
    const Vec2 on = window.at(30, 20);
    window.click(on.x, on.y);
    REQUIRE(dropper.waiting());
    CHECK(asked == 1);
    CHECK(window.alpha(30, 20) == 255);
    dropper.answer([&window](Vec2 pixel) { return window.panel->sample(window.shell.ui(), *window.model, pixel); });
    window.settle();
    CHECK_FALSE(dropper.waiting());
    CHECK(window.edits.size() == 1);  // the press that picked painted nothing
    CHECK(window.panel->view().brush.color.r > 0.9f);
    CHECK(window.panel->view().brush.color.g < 0.1f);
}
