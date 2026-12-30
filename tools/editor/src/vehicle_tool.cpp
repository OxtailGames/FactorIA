// The vehicle's part of the editor outside its Inspector section (vehicle_section.cpp): the recording the section's
// graphs read, the values tuned from it, the changes kept while the game runs, and the overlay of the viewport
// (docs/editor/EDITOR_PANELS_WORLD.md, "Vehicle section").
#include <algorithm>
#include <chrono>
#include <cmath>
#include <format>
#include <thread>
#include <utility>

#include "editor_internal.h"
#include "fa/physics/physics.h"
#include "fa/physics/wheels.h"
#include "fa/runtime/internal/engine_impl.h"
#include "fa/runtime/vehicle_tune.h"
#include "fa/scene/vehicle.h"
#include "inspector_drawers.h"
#include "shell.h"
#include "tool_sections.h"

namespace fa::editor {

using toolui::operator""_k;

namespace {

constexpr float kRadToDeg = 57.29578f;
constexpr double kShownEvery = 1.0 / kVehicleLiveHz;

}  // namespace

Entity Editor::vehicle_of(Entity e) {
    if (!engine_ || e.is_null() || !world().alive(e)) return kNullEntity;
    World& w = world();
    if (w.has<Vehicle>(e)) return e;
    if (!w.has<Wheel>(e)) return kNullEntity;
    for (Entity up = w.parent(e); !up.is_null() && w.alive(up); up = w.parent(up))
        if (w.has<Vehicle>(up)) return up;
    return kNullEntity;
}

// ------------------------------------------------------------------------------------------ recording

// The section as the last build laid it out: folded, hidden behind another tab or scrolled away records nothing.
bool Editor::vehicle_section_in_sight() {
    if (!toolSections_ || !shell_ || !showInspector_ || !shell_->shown("inspector") || !toolSections_->vehicle.live())
        return false;
    const toolui::Node* at = shell_->ui().find(toolSections_->bodyId + "/section-vehicle");
    return at && at->shown && at->rect.h > 0.0f && at->clip.h > 0.0f && at->rect.y < at->clip.y + at->clip.h &&
           at->rect.y + at->rect.h > at->clip.y;
}

// Records the vehicle of the selection while the game runs and its section is in sight, and stops what the section
// itself started when it is not. Its live values are shown again at most ten times a second.
void Editor::update_vehicle_recording() {
    VehiclePanelState& vp = vehiclePanel_;
    if (!engine_) {
        vp.own.reset();
        return;
    }
    VehicleTelemetry& telemetry = engine_->runtime_impl().vehicles.telemetry();
    const Entity picked =
        play_ != PlayState::Edit && selection_peek().size() == 1 ? vehicle_of(selected()) : kNullEntity;
    const Entity shown = !picked.is_null() && vehicle_section_in_sight() ? picked : kNullEntity;
    // The section's own recording ends with Play, when the section shows another vehicle, and when the person folds it
    // away with the vehicle still selected. Selecting something else leaves it running: coming back shows the whole run.
    const bool folded = picked == vp.ownEntity && shown.is_null();
    const bool another = !shown.is_null() && shown != vp.ownEntity;
    if (vp.own && (play_ == PlayState::Edit || folded || another || !world().alive(vp.ownEntity))) {
        if (telemetry.find(vp.ownEntity) == vp.own) telemetry.stop(vp.ownEntity);
        vp.own.reset();
    }
    if (shown.is_null()) {
        vp.refused = false;
        return;
    }
    std::shared_ptr<VehicleRecording> ring = telemetry.find(shown);
    if (!ring) {
        ring = telemetry.start(world(), shown, kVehicleRecordSeconds, static_cast<float>(engine_->fixed_dt()));
        vp.own = ring;
        vp.ownEntity = shown;
    }
    const bool refused = !ring;
    bool changed = refused != vp.refused;
    vp.refused = refused;
    if (ring) {
        const std::string& id = world().id_of(shown);
        if (ring != vp.recording || vp.recordingOf != id) {
            vp.recording = ring;
            vp.recordingOf = id;
            vp.sampled = 0;
            vp.sampledAt = -1.0;
            changed = true;
        }
        const std::uint64_t total = static_cast<std::uint64_t>(ring->total());
        if (total != vp.sampled) {
            const double due = vp.sampledAt + kShownEvery - time_;
            if (vp.sampledAt < 0.0 || due <= 0.0) {
                vp.sampled = total;
                vp.sampledAt = time_;
                ++vp.sample;
                changed = true;
            } else {
                wake_in(due, "inspector");
            }
        }
    }
    if (!changed) return;
    shell_->ui().invalidate();
    wake_in(0.0, "inspector");
}

// ------------------------------------------------------------------------------------------ changes

// At Stop: what was changed during Play waits for Apply, whatever is selected now, so it is said once, with where.
void Editor::tell_waiting_vehicle_changes() {
    const auto mine = vehiclePanel_.edits.find(scenePath_);
    if (mine == vehiclePanel_.edits.end() || mine->second.empty()) return;
    World& w = world();
    std::string names;
    std::vector<Entity> said;
    for (const VehicleEdits::Field& f : mine->second.fields()) {
        const Entity car = vehicle_of(w.find_by_id(f.id));
        if (car.is_null() || std::find(said.begin(), said.end(), car) != said.end()) continue;
        said.push_back(car);
        names += (names.empty() ? "'" : ", '") + w.info(car).name + "'";
    }
    if (names.empty()) return;
    notify(toolui::Text("editor.vehicle.say.valuesOfChangedDuringPlay"_k, Json{{"names", names}}), 1);
}

// Writes what was changed during Play in the open scene, as one undo step.
bool Editor::apply_vehicle_edits() {
    VehiclePanelState& vp = vehiclePanel_;
    const auto mine = vp.edits.find(scenePath_);
    if (mine == vp.edits.end()) return true;
    std::string error;
    bool failed = false;
    for (const Json& call : mine->second.calls()) {
        std::string why;
        if (!edit_command("vehicle:apply", "scene.set_component", call, &why).ok && !failed) {
            failed = true;
            error = why;
        }
    }
    if (failed)
        notify(toolui::Text("editor.vehicle.say.notEveryChangeWasApplied"_k, Json{{"error", error}}), 2);
    else
        vp.edits.erase(scenePath_);
    return !failed;
}

// One value of the Tune fold. In play it is also noted for after Stop, unless the game is in another scene or made
// the entity itself. From the first write to vehicle_tune_end() is one undo step.
void Editor::vehicle_tune(const std::vector<std::string>& ids, const std::string& component, const std::string& field,
                          float value) {
    VehiclePanelState& vp = vehiclePanel_;
    if (!engine_ || ids.empty()) return;
    World& w = world();
    const std::string key = std::format("vehicle:tune:{}.{}:{}", component, field, ids.front());
    EditGesture& g = vp.typed;
    if (g.active && g.key != key) vehicle_tune_end(false);
    if (!g.active) {
        g = EditGesture{};
        g.active = true;
        g.key = key;
        g.redoBefore = redo_;
        g.dirtyBefore = dirty_;
        vp.typedBefore = vp.edits;
        vp.typedStart.clear();
        const TypeInfo* type = TypeRegistry::global().find(component);
        for (const std::string& id : ids) {
            const Entity e = w.find_by_id(id);
            if (!type || e.is_null()) continue;
            const Json now = component_to_json(w, e, *type, true, false);
            if (const auto it = now.find(field); it != now.end())
                vp.typedStart.push_back(
                    Json::object({{"id", id}, {"component", component}, {"fields", Json::object({{field, *it}})}}));
        }
    }
    if (lastEditKey_ == g.key) lastEditTime_ = time_;  // however long it rests
    for (const std::string& id : ids) {
        const Entity e = w.find_by_id(id);
        if (e.is_null()) continue;
        const bool keep = play_ != PlayState::Edit && w.scene_path() == scenePath_ && !w.info(e).scriptSpawned;
        const Json args =
            Json::object({{"id", id}, {"component", component}, {"fields", Json::object({{field, value}})}});
        std::string error;
        if (!edit_command(key, "scene.set_component", args, &error).ok) {
            notify(toolui::literal_text(error), 2);
            continue;
        }
        g.wrote = true;
        if (keep) vp.edits[scenePath_].set(id, component, field, value);
    }
}

void Editor::vehicle_tune_end(bool cancel) {
    VehiclePanelState& vp = vehiclePanel_;
    EditGesture& g = vp.typed;
    if (!g.active) return;
    if (cancel && g.wrote && engine_) {
        // (wheels of one axle may have differed: each gets its own value back)
        for (const Json& call : vp.typedStart) {
            std::string error;
            if (!edit_command(g.key, "scene.set_component", call, &error).ok) notify(toolui::literal_text(error), 2);
        }
        vp.edits = std::move(vp.typedBefore);
    }
    vp.typedBefore.clear();
    vp.typedStart.clear();
    end_edit_gesture(g, cancel);
}

// ------------------------------------------------------------------------------------------ the report

// vehicle.tune_report of the section's vehicle. The vehicle is read here; the test drives, which take a tenth of a second,
// run on a thread over the copy.
void Editor::check_vehicle() {
    VehiclePanelState& vp = vehiclePanel_;
    if (!toolSections_ || !engine_) return;
    World& w = world();
    const Entity car = w.find_by_id(vp.vehicle);
    if (car.is_null() || !w.has<Vehicle>(car)) return;
    const Engine::Impl& engine = engine_->runtime_impl();
    const VehicleTuneSettings settings{static_cast<float>(engine.fixedDt), engine.project.pixelsPerMeter};
    std::function<Json()> drive;
    try {
        drive = vehicle_tune_prepare(w, car, engine.project.surfaces, settings);
    } catch (const std::exception& e) {
        notify(toolui::Text("editor.vehicle.say.couldNotCheckTheVehicle"_k, Json{{"e", e.what()}}), 2);
        return;
    }
    vp.checkingOf = vp.vehicle;
    vp.checkingScene = w.scene_path();
    vp.report = Json();
    vp.reportOf.clear();
    toolSections_->vehicleReport.start("vehicle report", [drive = std::move(drive)](const std::atomic<bool>&) {
        try {  // an exception that leaves a thread ends the editor
            return drive();
        } catch (const std::exception& e) {
            return Json{{"error", e.what()}};
        }
    });
}

// Every frame: takes the report the thread finished. One that comes when something else is selected is dropped.
void Editor::vehicle_report_poll() {
    VehiclePanelState& vp = vehiclePanel_;
    if (!toolSections_ || !toolSections_->vehicleReport.ready()) return;
    Json report = toolSections_->vehicleReport.take();
    const std::string of = std::exchange(vp.checkingOf, {});
    if (!engine_) return;
    if (shell_) shell_->ui().invalidate();
    if (report.contains("error")) {
        notify(toolui::Text("editor.vehicle.say.couldNotCheckTheVehicle2"_k,
                            Json{{"get", report["error"].get<std::string>()}}),
               2);
        return;
    }
    World& w = world();
    const Entity car = vehicle_of(selected());
    if (car.is_null() || w.id_of(car) != of || w.scene_path() != vp.checkingScene) return;
    vp.report = std::move(report);
    vp.reportOf = of;
    vp.reportScene = vp.checkingScene;
    if (shell_) shell_->ui().invalidate();
    wake_in(0.0, "inspector");
}

// Before the project is let go: the drives hold copies only, and are over in a moment.
void Editor::vehicle_report_settle() {
    if (!toolSections_) return;
    while (toolSections_->vehicleReport.running()) std::this_thread::sleep_for(std::chrono::milliseconds(2));
    toolSections_->vehicleReport.cancel();
    vehiclePanel_.checkingOf.clear();
}

// ------------------------------------------------------------------------------------------ the section

void Editor::declare_vehicle_section(toolui::Ui& ui, InspectorHost& host, const std::string& id, bool playing) {
    if (!toolSections_) return;
    World& w = world();
    const Entity e = vehicle_of(w.find_by_id(id));
    if (e.is_null()) return;
    VehiclePanelState& vp = vehiclePanel_;
    vp.vehicle = w.id_of(e);
    VehicleLayout layout;
    VehicleHost h;
    h.state = &vp;
    h.playing = playing;
    h.scene = scenePath_;
    h.worldScene = w.scene_path();
    h.id = vp.vehicle;
    h.vehicle = w.get<Vehicle>(e);
    h.revision = w.entity_revision(e);
    if (wheeled_vehicle_layout(w, e, static_cast<float>(engine_->fixed_dt()), layout)) {
        h.layout = &layout;
        for (const VehicleWheelLayout& lw : layout.wheels) {
            h.wheels.push_back({w.id_of(lw.wheel), w.info(lw.wheel).name, w.get<Wheel>(lw.wheel)});
            h.revision = h.revision * 31u + w.entity_revision(lw.wheel);
        }
    }
    if (vp.recording && vp.recordingOf == vp.vehicle) h.recording = vp.recording.get();
    h.component = [this](const std::string& of, const char* component) {
        const TypeInfo* type = TypeRegistry::global().find(component);
        const Entity en = world().find_by_id(of);
        return type && !en.is_null() ? component_to_json(world(), en, *type, true, false) : Json::object();
    };
    h.nameOf = [this](const std::string& of) {
        const Entity en = world().find_by_id(of);
        return en.is_null() ? std::string() : world().info(en).name;
    };
    h.tune = [this](const std::vector<std::string>& ids, const char* component, const char* field, float value) {
        vehicle_tune(ids, component, field, value);
    };
    h.tuneEnd = [this](bool cancel) { vehicle_tune_end(cancel); };
    h.apply = [this] { apply_vehicle_edits(); };
    h.discard = [this](const std::string& scene) { vehiclePanel_.edits.erase(scene); };
    h.check = [this] { check_vehicle(); };
    h.named = [&host](std::string_view name, std::string_view node) { host.named(std::string(name), node, true); };
    toolSections_->vehicle.declare(ui, h);
}

// ------------------------------------------------------------------------------------------ the viewport

void Editor::draw_vehicle_debug(SceneOverlay& dl, Renderer& renderer, Vec2 imgMin, Vec2 size) {
    World& w = world();
    const float tw = static_cast<float>(renderer.target_width()), th = static_cast<float>(renderer.target_height());
    Vec3 eye, forward;
    renderer.view_screen_ray(Vec2{tw * 0.5f, th * 0.5f}, eye, forward);
    constexpr float kNear = 0.05f;
    const auto depth = [&](Vec3 p) { return dot(p - eye, forward); };
    const auto at = [&](Vec3 p) {
        const Vec2 d = renderer.view_world_to_screen(p);
        return Vec2(imgMin.x + d.x / tw * size.x, imgMin.y + d.y / th * size.y);
    };
    // Cut in front of the camera: a point behind it projects mirrored.
    const auto line = [&](Vec3 a, Vec3 b, Color col, float thick) {
        const float da = depth(a), db = depth(b);
        if (da <= kNear && db <= kNear) return;
        if (da <= kNear) a = a + (b - a) * ((kNear - da) / (db - da));
        if (db <= kNear) b = b + (a - b) * ((kNear - db) / (da - db));
        dl.line(at(a), at(b), col, thick);
    };
    const auto arrow = [&](Vec3 from, Vec3 vector, Color col) {
        if (length(vector) < 0.02f) return;
        const Vec3 to = from + vector;
        line(from, to, col, 2.0f);
        if (depth(to) > kNear) dl.circle_filled(at(to), 3.0f, col);
    };
    const bool running = play_ != PlayState::Edit;
    for (const Entity e : w.entities_with<Vehicle>()) {
        if (!w.active_in_hierarchy(e)) continue;
        VehicleLayout layout;
        if (!wheeled_vehicle_layout(w, e, static_cast<float>(engine_->fixed_dt()), layout)) continue;
        const Vehicle& v = *w.get<Vehicle>(e);
        const float weight = std::max(layout.mass * kVehicleGravity / static_cast<float>(layout.wheels.size()), 1.0f);
        for (const VehicleWheelLayout& lw : layout.wheels) {
            const Wheel& wheel = *w.get<Wheel>(lw.wheel);
            const float compression = running ? wheel.compression : lw.sag;
            const Vec3 hub = layout.to_world(lw.centre) + layout.y * (compression - lw.sag);
            const Vec3 bottom = hub - layout.y * lw.radius;
            const bool grounded = !running || wheel.grounded;
            // The suspension ray: from the top of the travel to the bottom of the tyre.
            line(hub + layout.y * (lw.travel - compression), bottom,
                 grounded ? Color::rgba8(90, 220, 110, 255) : Color::rgba8(160, 160, 160, 255), 1.5f);
            if (!running) continue;
            const WheelState* state = nullptr;
            for (const WheelState& s : engine_->physics().wheel_states())
                if (s.wheel == lw.wheel) state = &s;
            if (!state || !state->grounded) continue;
            if (depth(state->point) > kNear) dl.circle_filled(at(state->point), 4.0f, Color::rgba8(255, 235, 80, 255));
            const float metres = lw.radius * 2.0f / weight;  // the weight standing still is a wheel's height
            arrow(state->point, state->normal * (state->load * metres), Color::rgba8(90, 180, 255, 255));
            arrow(state->point, (state->force - state->normal * dot(state->force, state->normal)) * metres,
                  Color::rgba8(255, 140, 50, 255));
        }
        const Vec3 com = layout.to_world(layout.com);
        if (depth(com) > kNear) {
            const Vec2 c = at(com);
            dl.circle(c, 6.0f, Color::rgba8(255, 90, 200, 255), 2.0f);
            dl.line(Vec2(c.x - 9, c.y), Vec2(c.x + 9, c.y), Color::rgba8(255, 90, 200, 255), 1.5f);
            dl.line(Vec2(c.x, c.y - 9), Vec2(c.x, c.y + 9), Color::rgba8(255, 90, 200, 255), 1.5f);
        }
        // The circle the steering asks for (the tyres slip, so the vehicle runs a little wide of it).
        const float angle = std::fabs(v.steeringAngle);
        if (angle < 0.5f || layout.wheelbase < 0.01f) continue;
        const float radius = layout.wheelbase / std::tan(std::min(angle, 80.0f) / kRadToDeg);
        if (!(radius < 200.0f)) continue;
        const float side = v.steeringAngle > 0.0f ? 1.0f : -1.0f;
        const float ground = layout.wheels.front().centre.y - layout.wheels.front().radius;
        const Vec3 centre{side * radius, ground, layout.turnZ};
        const float sweep = std::min(3.14159f, 30.0f / radius);
        Vec3 before = layout.to_world(centre + Vec3{-side * radius, 0, 0});
        for (int i = 1; i <= 32; ++i) {
            const float t = sweep * static_cast<float>(i) / 32.0f;
            const Vec3 next = layout.to_world(centre + Vec3{-side * radius * std::cos(t), 0, -radius * std::sin(t)});
            line(before, next, Color::rgba8(200, 160, 255, 255), 1.5f);
            before = next;
        }
        line(layout.to_world(Vec3{0, ground, layout.turnZ}), layout.to_world(centre), Color::rgba8(200, 160, 255, 120),
             1.0f);
    }
}

}  // namespace fa::editor
