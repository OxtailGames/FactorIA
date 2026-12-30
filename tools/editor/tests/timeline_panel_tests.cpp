// The Timeline panel built headless: what a still one costs, that a huge cutscene builds what a small one does, and that a
// gesture on the tracks is one edit and a cancelled one none.
#include <doctest.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <filesystem>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "shell.h"
#include "timeline_model.h"
#include "timeline_panel.h"

namespace stdfs = std::filesystem;
namespace toolui = fa::toolui;
using fa::Json;
using fa::editor::CutsceneFile;
using fa::editor::CutsceneHost;
using fa::editor::CutsceneIssue;
using fa::editor::CutsceneModel;
using fa::editor::ModelCall;
using fa::editor::TimelinePanel;
using toolui::InputEvent;
using toolui::UiKey;

namespace {

constexpr const char* kPath = "assets/timelines/a.timeline.json";

// A cutscene made in memory: `tracks` property tracks of `keys` keys each, then a card track with one card.
std::shared_ptr<const fa::TimelineDoc> cutscene(int tracks, int keys) {
    auto doc = std::make_shared<fa::TimelineDoc>();
    doc->duration = 10.0;
    for (int i = 0; i < tracks; ++i) {
        fa::TimelineTrack t;
        t.kind = fa::TimelineTrackKind::Property;
        t.name = "track" + std::to_string(i);
        t.property.field = "position";
        for (int k = 0; k < keys; ++k) {
            fa::ClipKey key;
            key.t = static_cast<float>(1.0 + 8.0 * k / std::max(1, keys));
            key.value = {static_cast<float>(k), 0.0f, 0.0f, 0.0f};
            t.property.keys.push_back(key);
        }
        t.property.channels = 3;
        doc->tracks.push_back(std::move(t));
    }
    fa::TimelineTrack card;
    card.kind = fa::TimelineTrackKind::Card;
    card.name = "titles";
    fa::TimelineItem item;
    item.at = 2.0;
    item.duration = 2.0;
    item.text = "One";
    card.items.push_back(item);
    doc->tracks.push_back(std::move(card));
    return doc;
}

struct Window {
    double time = 10.0;
    stdfs::path dir;
    CutsceneModel model;
    std::unique_ptr<fa::editor::Shell> shell;
    TimelinePanel panel;
    CutsceneHost host;
    std::array<bool, fa::editor::kShellPanels> on{};
    std::array<bool*, fa::editor::kShellPanels> flags{};
    std::vector<std::string> files{kPath};
    std::vector<CutsceneIssue> issues;
    std::vector<std::vector<ModelCall>> edits;
    std::vector<double> seeks;
    int plays = 0;
    static constexpr float kWidth = 1024.0f, kHeight = 642.0f;

    Window() {
        dir = fa::fs::make_temp_dir("fa_timeline_window").value();
        shell = std::make_unique<fa::editor::Shell>(dir / "layout.json", dir / "missing.ini", nullptr);
        for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &on[i];
        host.model = &model;
        host.hasProject = true;
        host.files = &files;
        host.filesRevision = 1;
        host.issues = &issues;
        host.open = [](const std::string&) {};
        host.create = [](const std::string&, double) {};
        host.edit = [this](const std::string&, const std::vector<ModelCall>& calls) {
            edits.push_back(calls);
            return true;
        };
        host.seek = [this](double t) { seeks.push_back(t); };
        host.togglePlay = [this] { ++plays; };
        host.stop = [] {};
        host.check = [] {};
        host.setLoop = [](bool) {};
        host.showIssue = [](const CutsceneIssue&) {};
        host.liveValue = [](const std::string&, const std::string&, const std::string&) -> std::optional<Json> {
            return std::nullopt;
        };
        host.notify = [](const toolui::Text&, int) {};
    }
    ~Window() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void open(std::shared_ptr<const fa::TimelineDoc> doc) {
        model.path = kPath;
        CutsceneFile file;
        file.doc = std::move(doc);
        file.raw = Json::object({{"duration", 10.0}});
        model.take(std::move(file));
        panel.opened();
        settle();
    }
    void frame() {
        shell->sync(flags);
        shell->begin(int(kWidth), int(kHeight), 1.0f, 0.0f);
        toolui::Ui& ui = shell->ui();
        toolui::NodeDesc area;
        area.layout.height = 500.0f;
        area.layout.shrink = 0.0f;
        ui.open("timeline-area", area);
        panel.declare(ui, host);
        ui.close();
        shell->end(flags);
    }
    void settle() {
        for (int i = 0; i < 6; ++i) frame();
    }
    void send(const InputEvent& event) {
        (void)shell->ui().feed(event);
        frame();
        frame();
    }
    const toolui::Node* node(const std::string& name) {
        for (const auto& [at, id] : panel.nodes())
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
    fa::Vec2 at(double seconds, int row) {
        const auto p = panel.time_px(shell->ui(), seconds, row);
        REQUIRE(p);
        return *p;
    }
    bool still() {
        toolui::Ui& ui = shell->ui();
        const toolui::FrameNeed need = ui.next_frame(ui.now() + 100.0, {int(kWidth), int(kHeight), 1.0f});
        return !need.build && !need.draw && need.wakeIn < 0.0;
    }
};

}  // namespace

TEST_CASE("the Timeline panel: still, it asks for no frame, with nothing open and with a cutscene") {
    Window w;
    w.settle();
    CHECK(w.still());
    w.open(cutscene(4, 3));
    REQUIRE(w.node("tl:play"));
    REQUIRE(w.node("tl:ruler"));
    CHECK(w.node("tl:add"));
    CHECK(w.node("tl:check"));
    CHECK(w.still());
}

TEST_CASE("the Timeline panel: 2,000 tracks with 20,000 keys make the nodes that 40 tracks make") {
    std::array<std::size_t, 2> nodes{};
    const std::array<int, 2> tracks{40, 2000};
    for (std::size_t n = 0; n < tracks.size(); ++n) {
        Window w;
        w.open(cutscene(tracks[n], 10));
        nodes[n] = w.shell->ui().nodes().size();
        CHECK(w.still());
    }
    CHECK(nodes[1] == nodes[0]);
}

TEST_CASE("the Timeline panel: a press on the ruler moves the playhead, a key dragged is one edit, Escape none") {
    Window w;
    w.open(cutscene(2, 3));
    const fa::Vec2 r = w.at(3.0, -1);
    w.send(InputEvent::move(r.x, r.y, 1.0));
    w.send(InputEvent::down(r.x, r.y, 1.0));
    w.send(InputEvent::up(r.x, r.y, 1.0));
    REQUIRE_FALSE(w.seeks.empty());
    CHECK(w.seeks.back() == doctest::Approx(3.0).epsilon(0.02));
    CHECK(w.edits.empty());

    // The first key of the first track is at 1 s.
    const fa::Vec2 from = w.at(1.0, 0), to = w.at(2.0, 0);
    w.send(InputEvent::move(from.x, from.y, 3.0));
    w.send(InputEvent::down(from.x, from.y, 3.0));
    w.send(InputEvent::move(to.x, to.y, 3.1));
    CHECK(w.edits.empty());
    w.send(InputEvent::up(to.x, to.y, 3.2));
    REQUIRE(w.edits.size() == 1);
    CHECK_FALSE(w.edits[0].empty());

    w.send(InputEvent::move(from.x, from.y, 6.0));
    w.send(InputEvent::down(from.x, from.y, 6.0));
    w.send(InputEvent::move(to.x, to.y, 6.1));
    w.send(InputEvent::key_down(UiKey::Escape, 0, 6.2));
    w.send(InputEvent::up(to.x, to.y, 6.3));
    CHECK(w.edits.size() == 1);
    CHECK(w.still());
}

TEST_CASE("the Timeline panel: while the game runs a drag edits nothing") {
    Window w;
    w.host.canEdit = false;
    w.open(cutscene(2, 3));
    const fa::Vec2 from = w.at(1.0, 0), to = w.at(2.0, 0);
    w.send(InputEvent::move(from.x, from.y, 1.0));
    w.send(InputEvent::down(from.x, from.y, 1.0));
    w.send(InputEvent::move(to.x, to.y, 1.1));
    w.send(InputEvent::up(to.x, to.y, 1.2));
    CHECK(w.edits.empty());
}

TEST_CASE("the Timeline panel: the keys answer after a press on the tracks, and after one on a control") {
    Window w;
    w.open(cutscene(2, 3));
    w.click(w.at(1.0, 0));
    REQUIRE(w.model.selection.keys.size() == 1);
    // Nobody gave the panel the keyboard: the press did.
    w.press(UiKey::Space);
    CHECK(w.plays == 1);
    const std::size_t seeks = w.seeks.size();
    w.press(UiKey::Period);
    CHECK(w.seeks.size() == seeks + 1);
    // A press on a control of the panel leaves the keyboard on the tracks.
    w.click("tl:snap");
    w.press(UiKey::Space);
    CHECK(w.plays == 2);
    w.click("tl:tab:markers");
    w.press(UiKey::Period);
    CHECK(w.seeks.size() == seeks + 2);
    CHECK(w.edits.empty());
    w.press(UiKey::Delete);
    CHECK(w.edits.size() == 1);
}
