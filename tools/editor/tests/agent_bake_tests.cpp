// The dress-up bake, which writes on a thread. Pressed by an agent it is held by the agent's guards: noted as its run's,
// refused without the capability and in a folder another run holds. A project closed while one is running waits for it,
// and takes back what a cancelled or stale one wrote.
#include <filesystem>
#include <fstream>
#include <iterator>
#include <memory>
#include <random>
#include <string>

#include "ai_runs.h"
#include "doctest.h"
#include "editor_internal.h"
#include "fa/runtime/engine.h"
#include "fa/tooling/tooling.h"
#include "inspector_drawers.h"
#include "tool_sections.h"

using namespace fa;
using namespace fa::editor;
namespace stdfs = std::filesystem;

namespace {

constexpr const char* kOut = "assets/baked/hero.png";

struct Dressed {
    stdfs::path dir;
    std::unique_ptr<Editor> ed;

    Dressed() {
        // Canonical: the files a command writes are reported so, and macOS's temporary folder is behind a link.
        dir = stdfs::canonical(stdfs::temp_directory_path()) /
              ("fa_agent_bake_" + std::to_string(std::random_device{}()));
        stdfs::create_directories(dir / "scenes");
        stdfs::create_directories(dir / "assets");
        write("factoria.json", R"({"format":"factoria.project/1","name":"B","id":"com.example.bake",)"
                               R"("mainScene":"scenes/main.scene.json"})");
        write("scenes/main.scene.json",
              R"({"format":"factoria.scene/1","entities":[{"id":"hero","components":{"Transform":{},)"
              R"("CharacterAppearance":{"kit":"assets/hero.kit.json","items":{"body":"body_a"}}}}]})");
        write("assets/hero.kit.json", R"({"format":"factoria.kit/1","mode":"frames","sheet":"assets/body.png",)"
                                      R"("slots":[{"id":"body","order":0,"required":true,"default":"body_a"}],)"
                                      R"("items":[{"id":"body_a","slot":"body","sheet":"assets/body.png"}]})");
        write("assets.json", R"({"format":"factoria.assets/1","assets":{"assets/body.png":{"sheet":)"
                             R"({"columns":4,"rows":1,"frameWidth":4,"frameHeight":4,"frames":4}}}})");
        Image body;
        body.width = 16;
        body.height = 4;
        body.rgba.assign(16u * 4u * 4u, 180);
        REQUIRE(save_png(body, (dir / "assets/body.png").generic_string()).ok());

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
        register_project_commands(*ed->engine_, ed->projectDir_);  // as the editor does: the guards look them up
        ed->install_command_overrides();
        REQUIRE(ed->engine_->commands().call("scene.load", Json{{"path", "scenes/main.scene.json"}}).ok);
        ed->sync_scene_path();
        InspectorDrawers drawers;
        ed->add_tool_sections(drawers);
        ed->dressup_.bakeOut = kOut;
        for (const char* chat : {"chat-a", "chat-b"}) {
            ed->aiRuns_.push_back(std::make_unique<AiRun>(chat));
            ed->aiTouch_.begin(chat);
        }
    }
    ~Dressed() {
        ed->toolSections_.reset();
        ed->aiRuns_.clear();
        if (ed->engine_) ed->engine_->shutdown();
        ed.reset();
        std::error_code ignored;
        stdfs::remove_all(dir, ignored);
    }
    void write(const char* path, const std::string& text) const { std::ofstream(dir / path, std::ios::binary) << text; }

    // The Bake button, pressed by an agent of chat-a.
    void press(const CapabilitySet& caps, const std::string& run = "chat-a") {
        ed->agent_held(caps, run, [this] {
            std::string error;
            (void)ed->dressup_bake_start("hero", &error);
        });
    }
    bool written() const { return stdfs::exists(dir / kOut); }
    std::string read(const char* path) const {
        std::ifstream in(dir / path, std::ios::binary);
        return {std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>()};
    }
};

}  // namespace

TEST_CASE("agent bake: written inside the press and noted as its run's") {
    Dressed d;
    d.press(capability_sets::agent());
    CHECK(d.written());  // by the time the press is over: no thread was left writing
    d.ed->update_dressup();
    CHECK_FALSE(d.ed->dressup_.messageBad);
    CHECK(d.ed->dressup_.bakes == 1);
    CHECK(d.ed->aiTouch_.touched("chat-a").count(kOut) == 1);
    CHECK(d.ed->aiLocks_.holder("assets/baked") == "chat-a");
    CHECK(d.ed->aiTouch_.touched("chat-b").empty());
}

TEST_CASE("agent bake: refused without the capability, with a chat or without one") {
    for (const char* run : {"chat-a", ""}) {
        CAPTURE(run);
        Dressed d;
        d.press(CapabilitySet{}, run);
        d.ed->update_dressup();
        CHECK(d.ed->dressup_.messageBad);
        CHECK(d.ed->dressup_.message.find("capability") != std::string::npos);
        CHECK_FALSE(d.written());
        CHECK(d.ed->undo_.empty());
    }
}

TEST_CASE("agent bake: refused in a folder another run holds") {
    Dressed d;
    std::vector<std::string> taken;
    REQUIRE_FALSE(d.ed->aiLocks_.acquire("chat-b", {"assets/baked/other.png"}, &taken).has_value());
    d.press(capability_sets::agent());
    d.ed->update_dressup();
    CHECK(d.ed->dressup_.messageBad);
    CHECK(d.ed->dressup_.message.find("writing in assets/baked/") != std::string::npos);
    CHECK(d.ed->aiLocks_.holder("assets/baked") == "chat-b");
    CHECK_FALSE(d.written());
    CHECK(d.ed->aiTouch_.touched("chat-a").empty());
}

TEST_CASE("closing with a bake still running: a cancelled or stale one is taken back, another's file stays") {
    for (const std::string road : {"cancelled", "stale", "finished"}) {
        CAPTURE(road);
        Dressed d;
        stdfs::create_directories(d.dir / "assets/baked");
        Image kept;  // the picture the person had at the path the bake is asked to replace
        kept.width = kept.height = 2;
        kept.rgba.assign(16, 9);
        REQUIRE(save_png(kept, (d.dir / kOut).generic_string()).ok());
        const std::string before = d.read(kOut);
        const std::string manifest = d.read("assets.json");
        d.ed->dressup_.bakeOverwrite = true;
        std::string error;
        REQUIRE_MESSAGE(d.ed->dressup_bake_start("hero", &error), error);
        REQUIRE(d.ed->dressup_baking());  // nobody has taken its result
        if (road == "cancelled") d.ed->toolSections_->dressup.cancelled = true;
        if (road == "stale") REQUIRE(d.ed->engine_->commands().call("scene.destroy", Json{{"id", "hero"}}).ok);
        d.ed->on_cleanup();  // the editor closes
        CHECK_FALSE(d.ed->dressup_baking());
        if (road == "finished") {
            CHECK(d.read(kOut).starts_with("\x89PNG"));
            CHECK(d.read(kOut) != before);
        } else {
            CHECK(d.read(kOut) == before);
            CHECK(Json::parse(d.read("assets.json")) == Json::parse(manifest));
        }
    }
}
