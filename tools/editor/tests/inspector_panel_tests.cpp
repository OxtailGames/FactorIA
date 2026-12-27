// What the Inspector asks of the editor itself: the list of files behind the file fields, and what a change of project
// forgets. No window: the editor is driven by hand.
#include <chrono>
#include <filesystem>
#include <fstream>
#include <memory>
#include <random>
#include <string>
#include <thread>

#include "doctest.h"
#include "editor_internal.h"
#include "fa/runtime/engine.h"
#include "inspector_drawers.h"

using namespace fa;
using namespace fa::editor;

// A folder of this run alone: two suites may run at once on one machine.
static std::string fresh(const char* name) { return name + ("_" + std::to_string(std::random_device{}())); }

TEST_CASE("inspector panel: a new file reaches the file lists while the Files panel is hidden") {
    namespace stdfs = std::filesystem;
    const stdfs::path dir = stdfs::temp_directory_path() / fresh("fa_inspector_files");
    stdfs::remove_all(dir);
    stdfs::create_directories(dir / "art");
    std::ofstream(dir / "art" / "a.png") << "a";
    {
        Editor ed{EditorOptions{}};
        ed.engine_ = std::make_unique<Engine>();
        ed.projectDir_ = dir.generic_string();
        AssetChoices choices;
        std::uint64_t revision = 0;
        const auto has = [&](const std::string& path) {
            for (const toolui::DropOption& o : choices.read("texture", ed.projBrowser_, true, revision))
                if (o.key == path) return true;
            return false;
        };
        const auto walked = [&](int scans) {  // the editor's frames, until walk number `scans` has arrived
            for (int i = 0; i < 30000; ++i) {
                ed.poll_files();
                if (ed.projBrowser_.scans >= scans) return true;
                std::this_thread::sleep_for(std::chrono::milliseconds(1));
            }
            return false;
        };
        ed.poll_files();  // the project's browser starts: hidden, it walks nothing by itself
        CHECK(ed.projBrowser_.scans == 0);
        CHECK_FALSE(has("art/a.png"));
        REQUIRE(walked(1));
        CHECK(has("art/a.png"));
        CHECK_FALSE(has("art/c.png"));

        std::ofstream(dir / "art" / "c.png") << "c";
        ed.projBrowser_.stale = true;  // as a write of the editor's or the window coming back leaves it
        ed.poll_files();
        CHECK(ed.projBrowser_.scans == 1);  // hidden and not asked for: still the old list
        (void)has("art/c.png");
        REQUIRE(walked(2));
        CHECK(has("art/c.png"));
    }
    std::error_code ignored;
    stdfs::remove_all(dir, ignored);
}

TEST_CASE("inspector panel: a change of project forgets what the Inspector kept of the last one") {
    Editor ed{EditorOptions{}};
    ed.sync_inspector();
    REQUIRE(ed.inspector_);
    ed.forget_project();
    CHECK_FALSE(ed.inspector_);
}

TEST_CASE("inspector panel: a drag over a selection is one call a frame and one undo step") {
    namespace stdfs = std::filesystem;
    const stdfs::path dir = stdfs::temp_directory_path() / fresh("fa_inspector_batch");
    stdfs::remove_all(dir);
    stdfs::create_directories(dir / "scenes");
    std::ofstream(dir / "factoria.json", std::ios::binary)
        << R"({"format":"factoria.project/1","name":"Batch","id":"com.example.batch","mainScene":"scenes/main.scene.json"})";
    std::ofstream(dir / "scenes/main.scene.json", std::ios::binary)
        << R"({"format":"factoria.scene/1","entities":[{"id":"a","components":{"Transform":{"position":[1,0,0]}}},
              {"id":"b","components":{"Transform":{"position":[2,0,0]}}}]})";
    {
        Editor ed{EditorOptions{}};
        ed.engine_ = std::make_unique<Engine>();
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.graphics = false;
        c.hotReload = false;
        c.editorMode = true;
        std::string err;
        REQUIRE_MESSAGE(ed.engine_->init(c, nullptr, &err), err);
        const auto x = [&](const char* id) { return ed.world().get<Transform>(ed.world().find(id))->position.x; };
        const auto write = [&](double first, double second) {
            const Json args = Json::object(
                {{"component", "Transform"},
                 {"entities",
                  Json::array(
                      {Json::object({{"id", "a"}, {"fields", {{"position", Json::array({first, 0, 0})}}}}),
                       Json::object({{"id", "b"}, {"fields", {{"position", Json::array({second, 0, 0})}}}})})}});
            std::string error;
            REQUIRE_MESSAGE(ed.edit_command("insp:a:Transform.position", "scene.set_components", args, &error).ok,
                            error);
        };
        write(10, 20);
        write(11, 21);
        write(12, 22);
        CHECK(x("a") == 12.0f);
        CHECK(ed.undo_depth() == 1);
        REQUIRE_FALSE(ed.undo_.empty());
        CHECK(ed.undo_.back().forward.size() == 1);
        CHECK(ed.undo_.back().inverse.size() == 1);
        ed.undo();
        CHECK(x("a") == 1.0f);
        CHECK(x("b") == 2.0f);
        ed.redo();
        CHECK(x("a") == 12.0f);
        CHECK(x("b") == 22.0f);
        ed.engine_->shutdown();
    }
    std::error_code ignored;
    stdfs::remove_all(dir, ignored);
}
