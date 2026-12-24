// Autotest section VH: the Vehicle window (vehicle_panel.cpp) and the vehicle overlay of the viewport. View > Vehicle opens
// it on the selected car; playing records it and the graphs, wheels and curves show it; a value dragged on the Tune tab while
// the car drives is kept and, after Stop, Apply writes it to the scene as one undo step; Check vehicle runs
// vehicle.tune_report; closing the window stops what it was recording.
#include <memory>

#include "autotest_common.h"
#include "editor_internal.h"
#include "fa/runtime/internal/engine_impl.h"
#include "fa/scene/vehicle.h"
#include "imgui_internal.h"
#include "sokol_app.h"

namespace fa::editor {

using namespace at_support;

namespace {

const char* kRoadScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "vh_camera", "components": { "Transform": { "position": [5, 3, 6], "rotation": [-20, 40, 0] },
        "Camera": { "projection": "perspective", "fov": 60, "primary": true } } },
    { "id": "vh_sun", "components": { "Transform": { "position": [0, 5, 0], "rotation": [-50, 30, 0] },
        "Light": { "intensity": 0.8 } } },
    { "id": "vh_ground", "components": { "Transform": { "position": [0, -0.5, 0], "scale": [400, 1, 400] },
        "MeshRenderer": { "mesh": "cube" }, "Collider3D": {} } }
  ]
})";

struct VehicleState {
    std::string car;
    float finalDrive = 0.0f, dragged = 0.0f;
    std::size_t undo0 = 0;
    Vec2 grab;
};

}  // namespace

void Editor::at_section_VH(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    auto m = std::make_shared<VehicleState>();
    auto wait_until = [this, &step](std::function<bool()> cond, const char* what) {
        step(1, [this, cond, what] {
            atWaitCount_ = 0;
            atWaitUntil_ = cond;
            atWaitWhat_ = what;
        });
    };
    auto final_drive = [this, m] {
        const Entity e = world().find_by_id(m->car);
        const Vehicle* v = e.is_null() ? nullptr : world().get<Vehicle>(e);
        return v ? v->finalDrive : 0.0f;
    };
    auto recorded = [this](int samples) {
        return vehiclePanel_.recording && vehiclePanel_.recording->size() >= samples;
    };

    step(2, [this, project_file] {
        stop();
        write_file(project_file(scenePath_), kRoadScene);
        reload_scene_from_disk();
    });
    step(4, [this, m] {
        const CommandResult r =
            engine_->commands().call("vehicle.create", Json::object({{"preset", "cityCar"}, {"name", "vh_car"}}));
        at_check(r.ok, "vehicle.create makes a car: " + (r.ok ? std::string() : command_error_text(r.error)));
        const Entity car = world().find("vh_car");
        if (car.is_null()) return;
        m->car = world().id_of(car);
        engine_->commands().call(
            "scene.set_component",
            Json::object({{"id", m->car},
                          {"component", "Vehicle"},
                          {"fields", Json::object({{"inputActions", Json::object()}, {"throttle", 0.5}})}}));
        select_id(m->car);
        showColliders_ = true;
        dirty_ = false;
    });
    click("menu:view");
    step(3, [] {});
    click("menu:vehicle");
    step(3, [this] {
        at_check(showVehicle_, "View > Vehicle shows the Vehicle window");
        pendingFocus_ = "Vehicle";
    });
    wait_until([this] { return at_visible("vehicle:combo") && at_visible("vehicle:tab:report"); },
               "the Vehicle window with its tabs");
    step(2, [this, m] {
        at_check(vehiclePanel_.vehicle == m->car, "the window shows the selected car");
        if (ImGuiWindow* w = panel_window("Vehicle")) ImGui::DockContextQueueUndockWindow(GImGui, w);
    });
    step(4, [] {
        ImGui::SetWindowPos("Vehicle", ImVec2(20, 30));
        ImGui::SetWindowSize("Vehicle", ImVec2(600, 560));
    });
    step(2, [this] { play(); });
    wait_until([this, recorded] { return recorded(90) && at_visible("vehicle:graph:speed"); },
               "the graphs of a second and a half of driving");
    step(2, [this] {
        const VehicleRecording& r = *vehiclePanel_.recording;
        at_check(r.value(r.size() - 1, TelemetryChannel::Speed) > 0.5f, "the recording shows the car moving");
        at_check(engine_->runtime_impl().vehicles.telemetry().count() == 1, "the window records the shown car only");
    });
    snap("editor_vehicle_graphs");
    click("vehicle:tab:wheels");
    wait_until([this] { return at_visible("vehicle:top"); }, "the wheels from above");
    step(3, [] {});
    snap("editor_vehicle_wheels");
    click("vehicle:tab:curves");
    wait_until([this] { return at_visible("vehicle:tyre_of"); }, "the engine and tyre curves");
    step(3, [] {});
    snap("editor_vehicle_curves");
    click("vehicle:tab:tune");
    wait_until([this] { return at_shown("vehicle:tune:Vehicle.finalDrive"); }, "the Tune tab");
    step(3, [this, m, final_drive] {
        m->finalDrive = final_drive();
        m->grab = at_widget("vehicle:tune:Vehicle.finalDrive");
        inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, m->grab);
    });
    step(2, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, m->grab); });
    for (const float dx : {30.0f, 60.0f})
        step(2, [this, m, dx] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, Vec2{m->grab.x + dx, m->grab.y}); });
    step(3, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, Vec2{m->grab.x + 60.0f, m->grab.y}); });
    wait_until([this] { return !vehiclePanel_.edits.empty(); }, "the dragged value to be noted");
    step(3, [this, m, final_drive] {
        m->dragged = final_drive();
        at_check(m->dragged > m->finalDrive, "the drag changes the running car");
        at_check(vehiclePanel_.edits.begin()->second.count() == 1, "one value is kept for after Stop");
        stop();
    });
    wait_until([this] { return play_ == PlayState::Edit && at_visible("vehicle:apply"); },
               "the Apply button after Stop");
    step(2, [this, m, final_drive, recorded] {
        at_check(final_drive() == m->finalDrive, "Stop puts the scene's value back");
        at_check(recorded(90), "the recording of the last run is still shown");
        m->undo0 = undo_depth();
    });
    click("vehicle:apply");
    step(4, [this, m, final_drive] {
        at_check(final_drive() == m->dragged, "Apply writes the value to the scene");
        at_check(vehiclePanel_.edits.empty(), "nothing is left to apply");
        at_check(undo_depth() == m->undo0 + 1, "Apply is one undo step");
        undo();
    });
    step(4, [this, m, final_drive] { at_check(final_drive() == m->finalDrive, "Undo takes the applied value back"); });
    click("vehicle:tab:report");
    wait_until([this] { return at_visible("vehicle:check"); }, "the Report tab");
    click("vehicle:check");
    wait_until([this, m] { return vehiclePanel_.reportOf == m->car && vehiclePanel_.report.contains("findings"); },
               "the tune report");
    step(3, [this] { at_check(vehiclePanel_.report["ok"] == true, "the city car preset has no problem"); });
    snap("editor_vehicle_report");
    step(2, [this] { play(); });
    wait_until([this] { return engine_->runtime_impl().vehicles.telemetry().count() == 1; }, "a second run recorded");
    step(20, [] {});
    snap("editor_vehicle_overlay");
    // A small window: the list, the tabs and the tab's own button are still there.
    step(2, [] { ImGui::SetWindowSize("Vehicle", ImVec2(380, 360)); });
    wait_until(
        [this] {
            return at_visible("vehicle:combo") && at_visible("vehicle:tab:graphs") &&
                   at_visible("vehicle:tab:report") && at_visible("vehicle:check");
        },
        "the list, the tabs and Check vehicle in a small window");
    snap("editor_vehicle_small");
    step(3, [this] { showVehicle_ = false; });
    step(3, [this] {
        at_check(engine_->runtime_impl().vehicles.telemetry().count() == 0, "closing the window stops its recording");
        stop();
        showColliders_ = false;
        select_id("");
        dirty_ = false;
    });
}

}  // namespace fa::editor
