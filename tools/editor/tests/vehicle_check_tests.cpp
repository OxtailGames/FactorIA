// "Check vehicle" of the Inspector's Vehicle section: the report's test drives run on a thread, and a report that comes
// when something else is selected is dropped.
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
#include "tool_sections.h"

using namespace fa;
using namespace fa::editor;
namespace stdfs = std::filesystem;

namespace {

struct Garage {
    stdfs::path dir;
    std::unique_ptr<Editor> ed;
    std::string carId;

    Garage() {
        dir = stdfs::temp_directory_path() / ("fa_vehicle_check_" + std::to_string(std::random_device{}()));
        stdfs::create_directories(dir / "scenes");
        std::ofstream(dir / "factoria.json", std::ios::binary)
            << R"({"format":"factoria.project/1","name":"G","id":"com.example.garage",)"
               R"("mainScene":"scenes/main.scene.json"})";
        std::ofstream(dir / "scenes/main.scene.json", std::ios::binary)
            << R"({"format":"factoria.scene/1","entities":[{"id":"box","components":{"Transform":{}}}]})";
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
        REQUIRE(ed->engine_->commands().call("scene.load", Json{{"path", "scenes/main.scene.json"}}).ok);
        const CommandResult made =
            ed->engine_->commands().call("vehicle.create", Json{{"preset", "cityCar"}, {"name", "car"}});
        REQUIRE_MESSAGE(made.ok, made.error.dump());
        carId = made.result.value("entity", std::string());
        REQUIRE(!ed->world().find_by_id(carId).is_null());
        ed->sync_scene_path();
        InspectorDrawers drawers;
        ed->add_tool_sections(drawers);
    }
    ~Garage() {
        ed->toolSections_.reset();
        if (ed->engine_) ed->engine_->shutdown();
        ed.reset();
        std::error_code ignored;
        stdfs::remove_all(dir, ignored);
    }
    void check() {
        ed->select_id(carId);
        ed->vehiclePanel_.vehicle = carId;
        ed->check_vehicle();
    }
    void wait() {
        const auto until = std::chrono::steady_clock::now() + std::chrono::seconds(60);
        while (ed->toolSections_->vehicleReport.running() && std::chrono::steady_clock::now() < until)
            std::this_thread::sleep_for(std::chrono::milliseconds(2));
        REQUIRE(ed->toolSections_->vehicleReport.ready());
        ed->vehicle_report_poll();
    }
};

}  // namespace

TEST_CASE("check vehicle: the report a thread works out is the command's") {
    Garage g;
    const CommandResult command = g.ed->engine_->commands().call("vehicle.tune_report", Json{{"entity", g.carId}});
    REQUIRE(command.ok);
    g.check();
    CHECK(g.ed->vehiclePanel_.checkingOf == g.carId);
    CHECK(g.ed->vehiclePanel_.reportOf.empty());
    g.wait();
    CHECK(g.ed->vehiclePanel_.checkingOf.empty());
    CHECK(g.ed->vehiclePanel_.reportOf == g.carId);
    CHECK(g.ed->vehiclePanel_.report == command.result);
}

TEST_CASE("check vehicle: a report that comes with something else selected is dropped") {
    Garage g;
    g.check();
    g.ed->select_id("box");
    g.wait();
    CHECK(g.ed->vehiclePanel_.checkingOf.empty());
    CHECK(g.ed->vehiclePanel_.reportOf.empty());
    CHECK(g.ed->vehiclePanel_.report.is_null());
}

TEST_CASE("check vehicle: closing the project waits for the drives and forgets them") {
    Garage g;
    g.check();
    g.ed->vehicle_report_settle();
    CHECK_FALSE(g.ed->toolSections_->vehicleReport.valid());
    CHECK(g.ed->vehiclePanel_.checkingOf.empty());
}
