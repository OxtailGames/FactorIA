// The Timeline panel's edits through a real editor, headless: an edit is made of what the one before it wrote, also in a
// cutscene large enough to be read in the background.
#include <algorithm>
#include <cmath>
#include <filesystem>
#include <fstream>
#include <memory>
#include <random>
#include <string>

#include "doctest.h"
#include "editor_internal.h"
#include "fa/runtime/engine.h"
#include "imgui.h"
#include "timeline_panel.h"

using namespace fa;
using namespace fa::editor;

namespace {

namespace stdfs = std::filesystem;

constexpr const char* kPath = "assets/timelines/big.timeline.json";

struct Rig {
    stdfs::path dir;
    std::unique_ptr<Editor> ed;
    ImGuiContext* imgui = nullptr;

    // A cutscene of `tracks` property tracks with `keys` keys each, half a second apart.
    Rig(int tracks, int keys) {
        dir = stdfs::temp_directory_path() / ("fa_timeline_editor_" + std::to_string(std::random_device{}()));
        stdfs::create_directories(dir / "scenes");
        stdfs::create_directories(dir / "assets" / "timelines");
        write("factoria.json", R"({"format":"factoria.project/1","name":"Cut","id":"com.example.cut",)"
                               R"("mainScene":"scenes/main.scene.json"})");
        write("scenes/main.scene.json",
              R"({"format":"factoria.scene/1","entities":[{"id":"hero","components":{"Transform":{}}}]})");
        Json list = Json::array();
        for (int t = 0; t < tracks; ++t) {
            Json track = Json::array();
            for (int k = 0; k < keys; ++k) track.push_back(Json::object({{"t", k * 0.5}, {"value", k * 1.0}}));
            list.push_back(Json::object({{"kind", "property"},
                                         {"name", "track" + std::to_string(t)},
                                         {"entity", "hero" + std::to_string(t)},
                                         {"component", "Transform"},
                                         {"field", "position.x"},
                                         {"keys", track}}));
        }
        write(kPath,
              Json::object({{"format", "factoria.timeline/1"}, {"duration", keys * 0.5 + 10.0}, {"tracks", list}})
                  .dump(2));

        ed = std::make_unique<Editor>(EditorOptions{});
        ed->engine_ = std::make_unique<Engine>();
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.graphics = false;
        c.hotReload = false;
        c.editorMode = true;
        std::string err;
        REQUIRE_MESSAGE(ed->engine_->init(c, nullptr, &err), err);
        ed->projectDir_ = dir.generic_string();
        ed->install_command_overrides();
        REQUIRE(ed->engine_->commands().call("scene.load", Json{{"path", "scenes/main.scene.json"}}).ok);
        ed->sync_scene_path();
        imgui = ImGui::CreateContext();
        ed->shell_ = std::make_unique<Shell>(dir / ".factoria" / "layout.json", dir / ".factoria" / "imgui.ini",
                                             [](std::size_t) {});
        ed->timeline_switch(kPath, true);
        ed->timeline_reload(true);
        REQUIRE_MESSAGE(ed->timeline_.model.doc(), ed->timeline_.model.error);
    }
    ~Rig() {
        ed->timeline_.loading.cancel();
        ed->shell_.reset();
        ed->engine_->shutdown();
        ed.reset();
        ImGui::DestroyContext(imgui);
        std::error_code ignored;
        stdfs::remove_all(dir, ignored);
    }
    void write(const char* rel, const std::string& text) const { std::ofstream(dir / rel, std::ios::binary) << text; }
    std::string text() const {
        std::ifstream in(dir / kPath, std::ios::binary);
        return {std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>()};
    }
    CutsceneModel& model() { return ed->timeline_.model; }
    bool edit(const char* key, const std::vector<ModelCall>& calls) {
        std::string error;
        const bool ok = ed->timeline_edit(key, calls, &error);
        CHECK_MESSAGE(ok, error);
        return ok;
    }
};

bool has_key(const TimelineDoc& doc, std::size_t track, double t) {
    const auto& keys = doc.tracks.at(track).property.keys;
    return std::any_of(keys.begin(), keys.end(), [t](const ClipKey& k) { return std::fabs(k.t - t) < 1e-6; });
}

}  // namespace

TEST_CASE("the Timeline panel: two edits in a row of a large cutscene are both in the file") {
    Rig r(8, 400);
    REQUIRE(r.text().size() > 128 * 1024);  // large enough to be read in the background when it changes outside
    const std::string before = r.text();
    const std::size_t undos = r.ed->undo_depth();

    // Two drags with no frame between them: the second starts from what the first one wrote.
    REQUIRE(r.edit("one", r.model().move({CutsceneModel::key_id(0, 2.0)}, 0.25)));
    REQUIRE(r.model().doc());
    CHECK(has_key(*r.model().doc(), 0, 2.25));
    CHECK_FALSE(has_key(*r.model().doc(), 0, 2.0));
    REQUIRE(r.edit("two", r.model().move({CutsceneModel::key_id(0, 2.25)}, 0.05)));
    CHECK(has_key(*r.model().doc(), 0, 2.3));
    CHECK_FALSE(has_key(*r.model().doc(), 0, 2.25));
    const std::size_t keys = r.model().doc()->tracks[0].property.keys.size();
    CHECK(keys == 400);

    // A track added is there at once, so it can be the selected one.
    const std::size_t tracks = r.model().doc()->tracks.size();
    REQUIRE(r.edit("three", {{"timeline.add_track", Json::object({{"path", kPath}, {"kind", "card"}})}}));
    CHECK(r.model().doc()->tracks.size() == tracks + 1);

    CHECK(r.ed->undo_depth() == undos + 3);
    for (int i = 0; i < 3; ++i) r.ed->undo();
    CHECK(has_key(*r.model().doc(), 0, 2.0));
    CHECK(Json::parse(r.text()) == Json::parse(before));
}
