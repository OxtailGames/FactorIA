// The Vehicle window and the vehicle overlay of the viewport: graphs of what the shown vehicle does in play, its wheels from
// above with the grip each one uses, the curves of its engine and tyres, the values that are tuned while driving and the
// report of vehicle.tune_report (docs/editor/EDITOR_PANELS_WORLD.md, "Vehicle window"; the model is vehicle_panel_model.cpp).
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <format>
#include <span>

#include "editor_internal.h"
#include "fa/physics/physics.h"
#include "fa/physics/wheels.h"
#include "fa/runtime/internal/engine_impl.h"
#include "fa/scene/vehicle.h"
#include "imgui_internal.h"

namespace fa::editor {

namespace {

constexpr double kRecordSeconds = 30.0;
constexpr int kGraphPoints = 360;
constexpr float kRadToDeg = 57.29578f;

// Mid tones: readable on a light and on a dark window.
constexpr ImU32 kSeries[] = {IM_COL32(56, 132, 230, 255), IM_COL32(230, 130, 25, 255), IM_COL32(45, 160, 80, 255),
                             IM_COL32(165, 90, 215, 255), IM_COL32(215, 65, 70, 255),  IM_COL32(20, 165, 170, 255),
                             IM_COL32(190, 150, 20, 255), IM_COL32(200, 80, 150, 255)};
constexpr ImU32 series_color(std::size_t i) { return kSeries[i % std::size(kSeries)]; }

void legend(const std::string& text, ImU32 color) {
    ImGui::SameLine();
    ImGui::PushStyleColor(ImGuiCol_Text, color);
    ImGui::TextUnformatted(text.c_str());
    ImGui::PopStyleColor();
}

// Series over time that share one vertical range; the newest sample is at the right edge.
void draw_graph(const char* title, const std::vector<std::vector<float>>& series, const std::vector<std::string>& names,
                float least, const char* format, float seconds) {
    const float em = ImGui::GetFontSize();
    ImGui::TextUnformatted(title);
    for (std::size_t i = 0; i < series.size() && i < names.size(); ++i) {
        std::string value = names[i];
        if (!series[i].empty()) {
            char buffer[32];
            std::snprintf(buffer, sizeof buffer, format, static_cast<double>(series[i].back()));
            value += value.empty() ? "" : " ";
            value += buffer;
        }
        legend(value, series_color(i));
    }
    const ImVec2 size(std::max(ImGui::GetContentRegionAvail().x, em * 8), em * 4.5f);
    const ImVec2 min = ImGui::GetCursorScreenPos();
    const ImVec2 max(min.x + size.x, min.y + size.y);
    ImGui::PushID(title);
    ImGui::InvisibleButton("##graph", size);
    ImGui::PopID();
    ImDrawList* dl = ImGui::GetWindowDrawList();
    dl->AddRectFilled(min, max, ImGui::GetColorU32(ImGuiCol_FrameBg), 3.0f);
    const GraphRange range = graph_range(series, least);
    const float span = std::max(range.high - range.low, 1e-6f);
    const auto y_of = [&](float v) { return max.y - 2.0f - (v - range.low) / span * (size.y - 4.0f); };
    dl->AddLine(ImVec2(min.x, y_of(0.0f)), ImVec2(max.x, y_of(0.0f)), ImGui::GetColorU32(ImGuiCol_TextDisabled, 0.6f));
    std::vector<ImVec2> points;
    for (std::size_t s = 0; s < series.size(); ++s) {
        const std::size_t n = series[s].size();
        if (n < 2) continue;
        points.clear();
        for (std::size_t i = 0; i < n; ++i)
            points.push_back(
                ImVec2(min.x + size.x * static_cast<float>(i) / static_cast<float>(n - 1), y_of(series[s][i])));
        dl->AddPolyline(points.data(), static_cast<int>(points.size()), series_color(s), ImDrawFlags_None, 1.5f);
    }
    char top[32], bottom[32];
    std::snprintf(top, sizeof top, format, static_cast<double>(range.high));
    std::snprintf(bottom, sizeof bottom, format, static_cast<double>(range.low));
    dl->AddText(ImVec2(min.x + 3, min.y + 1), ImGui::GetColorU32(ImGuiCol_TextDisabled), top);
    if (range.low < 0.0f)
        dl->AddText(ImVec2(min.x + 3, max.y - em - 1), ImGui::GetColorU32(ImGuiCol_TextDisabled), bottom);
    if (ImGui::IsItemHovered() && !series.empty() && series[0].size() > 1) {
        const float at = std::clamp((ImGui::GetIO().MousePos.x - min.x) / size.x, 0.0f, 1.0f);
        dl->AddLine(ImVec2(min.x + at * size.x, min.y), ImVec2(min.x + at * size.x, max.y),
                    ImGui::GetColorU32(ImGuiCol_Text, 0.5f));
        ImGui::BeginTooltip();
        ImGui::Text("%.1f s ago", static_cast<double>((1.0f - at) * seconds));
        for (std::size_t s = 0; s < series.size() && s < names.size(); ++s) {
            if (series[s].empty()) continue;
            const std::size_t i = static_cast<std::size_t>(std::lround(at * static_cast<float>(series[s].size() - 1)));
            char buffer[32];
            std::snprintf(buffer, sizeof buffer, format, static_cast<double>(series[s][i]));
            ImGui::TextColored(ImGui::ColorConvertU32ToFloat4(series_color(s)), "%s %s", names[s].c_str(), buffer);
        }
        ImGui::EndTooltip();
    }
}

// y over x for a curve given as points, with a marker at `marker` (none when negative).
void draw_curve(const char* title, const std::vector<Vec2>& points, float xMax, float marker, const char* xName,
                ImU32 color) {
    const float em = ImGui::GetFontSize();
    ImGui::TextUnformatted(title);
    float yMax = 0.0f;
    for (const Vec2& p : points) yMax = std::max(yMax, p.y);
    if (points.empty() || yMax <= 0.0f || xMax <= 0.0f) {
        ImGui::TextDisabled("(none)");
        return;
    }
    const ImVec2 size(std::max(ImGui::GetContentRegionAvail().x, em * 8), em * 5.5f);
    const ImVec2 min = ImGui::GetCursorScreenPos();
    const ImVec2 max(min.x + size.x, min.y + size.y);
    ImGui::PushID(title);
    ImGui::InvisibleButton("##curve", size);
    ImGui::PopID();
    ImDrawList* dl = ImGui::GetWindowDrawList();
    dl->AddRectFilled(min, max, ImGui::GetColorU32(ImGuiCol_FrameBg), 3.0f);
    const auto at = [&](float x, float y) {
        return ImVec2(min.x + std::clamp(x / xMax, 0.0f, 1.0f) * size.x, max.y - 2.0f - y / yMax * (size.y - em - 4));
    };
    ImVec2 before = at(points.front().x, points.front().y);
    for (std::size_t i = 1; i < points.size(); ++i) {
        const ImVec2 next = at(points[i].x, points[i].y);
        dl->AddLine(before, next, color, 2.0f);
        before = next;
    }
    dl->AddLine(before, at(xMax, points.back().y), color, 2.0f);  // the last value holds
    if (marker >= 0.0f) {
        const float y = vehicle_curve_at(points, marker);
        dl->AddLine(ImVec2(at(marker, 0).x, min.y), ImVec2(at(marker, 0).x, max.y),
                    ImGui::GetColorU32(ImGuiCol_Text, 0.6f));
        dl->AddCircleFilled(at(marker, y), 4.0f, ImGui::GetColorU32(ImGuiCol_Text));
    }
    const std::string label = std::format("peak {:.2f}, {} 0..{:g}", yMax, xName, xMax);
    dl->AddText(ImVec2(min.x + 3, min.y + 1), ImGui::GetColorU32(ImGuiCol_TextDisabled), label.c_str());
    if (ImGui::IsItemHovered()) {
        const float x = std::clamp((ImGui::GetIO().MousePos.x - min.x) / size.x, 0.0f, 1.0f) * xMax;
        ImGui::SetTooltip("%s %.2f: %.2f", xName, static_cast<double>(x),
                          static_cast<double>(vehicle_curve_at(points, x)));
    }
}

std::string vehicle_label(const World& w, Entity e) {
    const std::string& name = w.info(e).name;
    const std::string& id = w.id_of(e);
    return name.empty() || name == id ? id : name + "  (" + id + ")";
}

// Wheels are told apart by their names (wheel_fl...); two wheels of one name still need their own ImGui id.
std::string wheel_label(const World& w, Entity e) {
    const std::string& name = w.info(e).name;
    const std::string& id = w.id_of(e);
    return name.empty() ? id : name + "##" + id;
}

}  // namespace

// ------------------------------------------------------------------------------------------ recording

// Records the shown vehicle while the game runs, and stops what the panel itself started when it is not shown any more.
void Editor::update_vehicle_recording() {
    VehiclePanelState& vp = vehiclePanel_;
    if (!engine_) {
        vp.own.reset();
        return;
    }
    VehicleTelemetry& telemetry = engine_->runtime_impl().vehicles.telemetry();
    Entity shown = kNullEntity;
    if (showVehicle_ && play_ != PlayState::Edit && !vp.vehicle.empty()) shown = world().find_by_id(vp.vehicle);
    if (!shown.is_null() && (!world().alive(shown) || !world().has<Vehicle>(shown))) shown = kNullEntity;
    if (vp.own && shown != vp.ownEntity) {
        if (telemetry.find(vp.ownEntity) == vp.own) telemetry.stop(vp.ownEntity);
        vp.own.reset();
    }
    if (shown.is_null()) return;
    std::shared_ptr<VehicleRecording> ring = telemetry.find(shown);
    if (!ring) {
        ring = telemetry.start(world(), shown, kRecordSeconds, static_cast<float>(engine_->fixed_dt()));
        vp.own = ring;
        vp.ownEntity = shown;
    }
    if (ring) {
        vp.recording = ring;
        vp.recordingOf = vp.vehicle;
    }
}

// ------------------------------------------------------------------------------------------ the window

void Editor::draw_vehicle_panel() {
    VehiclePanelState& vp = vehiclePanel_;
    World& w = world();
    const std::vector<Entity> vehicles = w.entities_with<Vehicle>();
    // The combo follows the selection: a vehicle, or a part of one (a wheel, the body).
    const std::string& selection = selection_peek().primary();
    if (selection != vp.followed) {
        vp.followed = selection;
        for (Entity e = selected(); !e.is_null() && w.alive(e); e = w.parent(e))
            if (w.has<Vehicle>(e)) {
                vp.vehicle = w.id_of(e);
                break;
            }
    }
    Entity vehicle = vp.vehicle.empty() ? kNullEntity : w.find_by_id(vp.vehicle);
    if (vehicle.is_null() || !w.alive(vehicle) || !w.has<Vehicle>(vehicle)) {
        vehicle = vehicles.empty() ? kNullEntity : vehicles.front();
        vp.vehicle = vehicle.is_null() ? std::string() : w.id_of(vehicle);
    }
    update_vehicle_recording();

    // A newly shown panel joins the Console's tab bar instead of floating.
    if (ImGuiWindow* console = ImGui::FindWindowByName("Console"); console && console->DockId != 0)
        ImGui::SetNextWindowDockID(console->DockId, ImGuiCond_FirstUseEver);
    ImGui::SetNextWindowSize(ImVec2(640, 420), ImGuiCond_FirstUseEver);
    if (!ImGui::Begin("Vehicle", &showVehicle_)) {
        ImGui::End();
        return;
    }
    const float em = ImGui::GetFontSize();
    if (vehicle.is_null()) {
        ImGui::TextWrapped("The scene has no vehicle. The vehicle.create command makes one, from a model or "
                           "from nothing.");
        draw_vehicle_apply();
        ImGui::End();
        return;
    }
    ImGui::SetNextItemWidth(std::min(em * 16, ImGui::GetContentRegionAvail().x));
    if (ImGui::BeginCombo("##vehicle", vehicle_label(w, vehicle).c_str())) {
        for (Entity e : vehicles) {
            const bool current = e == vehicle;
            if (ImGui::Selectable(vehicle_label(w, e).c_str(), current)) {
                vp.vehicle = w.id_of(e);
                vehicle = e;
            }
            at_track("vehicle:pick:" + w.id_of(e));
            if (current) ImGui::SetItemDefaultFocus();
        }
        ImGui::EndCombo();
    }
    at_track("vehicle:combo");
    ImGui::SetItemTooltip("The vehicle shown. It follows the selection.");
    const VehicleRecording* recording = vp.recording && vp.recordingOf == vp.vehicle ? vp.recording.get() : nullptr;
    ImGui::SameLine();
    if (ImGui::GetContentRegionAvail().x < em * 13) ImGui::NewLine();
    const Vehicle& v = *w.get<Vehicle>(vehicle);
    if (play_ == PlayState::Edit)
        ImGui::TextDisabled(recording && recording->size() > 0 ? "last run" : "press Play to record");
    else if (recording)
        ImGui::Text("%.0f km/h, gear %d, %.0f rpm", static_cast<double>(v.speed) * 3.6, v.currentGear,
                    static_cast<double>(v.rpm));
    else
        ImGui::TextDisabled("not recorded (no wheels, or %d vehicles already are)", kTelemetryMaxRecordings);

    draw_vehicle_apply();

    if (ImGui::BeginTabBar("##vehicle_tabs")) {
        const auto tab = [&](const char* label, const char* id, auto&& body) {
            const bool open = ImGui::BeginTabItem(label);
            at_track(std::string("vehicle:tab:") + id);
            if (!open) return;
            if (ImGui::BeginChild(id)) body();
            ImGui::EndChild();
            ImGui::EndTabItem();
        };
        tab("Graphs", "graphs", [&] { draw_vehicle_graphs(recording); });
        tab("Wheels", "wheels", [&] { draw_vehicle_wheels(vehicle, recording); });
        tab("Curves", "curves", [&] { draw_vehicle_curves(vehicle); });
        tab("Tune", "tune", [&] { draw_vehicle_tune(vehicle); });
        tab("Report", "report", [&] { draw_vehicle_report(); });
        ImGui::EndTabBar();
    }
    ImGui::End();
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
        notify("Not every change was applied: " + error, 2);
    else
        vp.edits.erase(scenePath_);
    return !failed;
}

// The changes made while the game ran: Stop throws the played scene away, so they are written on request.
void Editor::draw_vehicle_apply() {
    VehiclePanelState& vp = vehiclePanel_;
    std::string forget;
    bool drop = false;
    for (const auto& [scene, edits] : vp.edits) {
        const bool open = scene == scenePath_;
        const std::size_t count = edits.count();
        if (open && play_ != PlayState::Edit) {
            ImGui::TextDisabled("%zu changed while playing: Stop, then apply them to the scene.", count);
            continue;
        }
        ImGui::PushID(scene.c_str());
        if (open) {
            const bool apply = ImGui::Button(std::format("Apply to scene ({})", count).c_str());
            at_track("vehicle:apply");
            ImGui::SetItemTooltip("Writes the values changed during Play into the scene, as one undo step.");
            if (apply) {
                apply_vehicle_edits();
                ImGui::PopID();
                break;  // the list changed: the rest of it is drawn in the next frame
            }
        } else {
            ImGui::TextDisabled("%zu changes of %s are kept: open it to apply them.", count, scene.c_str());
        }
        ImGui::SameLine();
        if (ImGui::Button("Discard...")) ImGui::OpenPopup("##vehicle_discard");
        at_track(open ? std::string("vehicle:discard") : "vehicle:discard:" + scene);
        ImGui::SetItemTooltip("Forgets the values changed during Play.");
        if (ImGui::BeginPopup("##vehicle_discard")) {
            ImGui::Text("Forget %zu changed values?", count);
            if (ImGui::Button("Forget them")) {
                forget = scene;
                drop = true;
                ImGui::CloseCurrentPopup();
            }
            at_track("vehicle:discard:yes");
            ImGui::SameLine();
            if (ImGui::Button("Keep")) ImGui::CloseCurrentPopup();
            ImGui::EndPopup();
        }
        ImGui::PopID();
    }
    if (drop) vp.edits.erase(forget);
}

void Editor::draw_vehicle_graphs(const VehicleRecording* recording) {
    VehiclePanelState& vp = vehiclePanel_;
    if (!recording || recording->size() == 0) {
        ImGui::TextWrapped("Press Play and drive: speed, engine, pedals, steering, g and every wheel are recorded.");
        return;
    }
    const float em = ImGui::GetFontSize();
    ImGui::SetNextItemWidth(em * 9);
    ImGui::SliderFloat("Window", &vp.seconds, 2.0f, static_cast<float>(kRecordSeconds), "%.0f s",
                       ImGuiSliderFlags_AlwaysClamp);
    at_track("vehicle:window");
    const float held = static_cast<float>(recording->size()) * recording->step();
    const float seconds = std::min(vp.seconds, held);
    const auto series = [&](TelemetryChannel c, float scale) {
        std::vector<float> out = vehicle_series(*recording, c, kGraphPoints, vp.seconds);
        for (float& f : out) f *= scale;
        return out;
    };
    draw_graph("Speed (km/h)", {series(TelemetryChannel::Speed, 3.6f)}, {""}, 20.0f, "%.0f", seconds);
    at_track("vehicle:graph:speed");
    draw_graph("Engine (rpm)", {series(TelemetryChannel::Rpm, 1.0f)}, {""}, 1000.0f, "%.0f", seconds);
    draw_graph("Gear", {series(TelemetryChannel::Gear, 1.0f)}, {""}, 2.0f, "%.0f", seconds);
    draw_graph("Pedals",
               {series(TelemetryChannel::Throttle, 1.0f), series(TelemetryChannel::Brake, 1.0f),
                series(TelemetryChannel::Handbrake, 1.0f)},
               {"throttle", "brake", "handbrake"}, 1.0f, "%.2f", seconds);
    draw_graph("Steering (deg)", {series(TelemetryChannel::SteeringAngle, 1.0f)}, {""}, 10.0f, "%.1f", seconds);
    draw_graph("Acceleration (g)",
               {series(TelemetryChannel::AccelLong, 1.0f / kVehicleGravity),
                series(TelemetryChannel::AccelLat, 1.0f / kVehicleGravity)},
               {"forwards", "right"}, 1.0f, "%.2f", seconds);

    static constexpr const char* kWheelGraphs[] = {"Load (N)", "Slip ratio", "Slip angle (deg)", "Compression (m)"};
    static constexpr TelemetryWheelChannel kWheelChannels[] = {
        TelemetryWheelChannel::Load, TelemetryWheelChannel::SlipRatio, TelemetryWheelChannel::SlipAngle,
        TelemetryWheelChannel::Compression};
    static constexpr float kLeast[] = {100.0f, 0.2f, 5.0f, 0.05f};
    static constexpr const char* kFormats[] = {"%.0f", "%.2f", "%.1f", "%.3f"};
    vp.wheelChannel = std::clamp(vp.wheelChannel, 0, 3);
    ImGui::Separator();
    for (int i = 0; i < 4; ++i) {
        if (i > 0) ImGui::SameLine();
        ImGui::RadioButton(kWheelGraphs[i], &vp.wheelChannel, i);
        at_track("vehicle:wheelgraph:" + std::to_string(i));
    }
    std::vector<std::vector<float>> wheels;
    std::vector<std::string> names;
    for (std::size_t i = 0; i < recording->wheels().size(); ++i) {
        wheels.push_back(
            vehicle_wheel_series(*recording, i, kWheelChannels[vp.wheelChannel], kGraphPoints, vp.seconds));
        const auto& info = recording->wheels()[i];
        names.push_back(info.name.empty() ? info.id : info.name);
    }
    draw_graph(kWheelGraphs[vp.wheelChannel], wheels, names, kLeast[vp.wheelChannel], kFormats[vp.wheelChannel],
               seconds);
}

void Editor::draw_vehicle_wheels(Entity vehicle, const VehicleRecording* recording) {
    World& w = world();
    VehicleLayout layout;
    if (!wheeled_vehicle_layout(w, vehicle, static_cast<float>(engine_->fixed_dt()), layout)) {
        ImGui::TextWrapped("The vehicle has no wheels: add children with a Wheel.");
        return;
    }
    const float em = ImGui::GetFontSize();
    const ImVec2 avail = ImGui::GetContentRegionAvail();
    const ImVec2 size(std::max(avail.x, em * 14), std::clamp(avail.y - em * 1.5f, em * 16, em * 30));
    const ImVec2 min = ImGui::GetCursorScreenPos();
    ImGui::InvisibleButton("##top", size);
    at_track("vehicle:top");
    ImDrawList* dl = ImGui::GetWindowDrawList();
    dl->AddRectFilled(min, ImVec2(min.x + size.x, min.y + size.y), ImGui::GetColorU32(ImGuiCol_FrameBg), 3.0f);
    const VehicleTopView view = vehicle_top_view(layout, size.x, size.y);
    const auto px = [&](Vec3 local) {
        const Vec2 p = view.at(local);
        return ImVec2(min.x + p.x, min.y + p.y);
    };
    const ImU32 text = ImGui::GetColorU32(ImGuiCol_Text);
    const ImU32 dim = ImGui::GetColorU32(ImGuiCol_TextDisabled);
    dl->AddText(ImVec2(min.x + 4, min.y + 2), dim, "front");
    dl->AddCircle(px(layout.com), 4.0f, text, 12, 1.5f);  // the centre of mass
    const int last = recording && recording->size() > 0 ? recording->size() - 1 : -1;
    const float restLoad = layout.mass * kVehicleGravity / static_cast<float>(layout.wheels.size());
    for (const VehicleWheelLayout& lw : layout.wheels) {
        const Wheel& wheel = *w.get<Wheel>(lw.wheel);
        const std::string& id = w.id_of(lw.wheel);
        int index = -1;
        if (last >= 0)
            for (std::size_t i = 0; i < recording->wheels().size(); ++i)
                if (recording->wheels()[i].id == id) index = static_cast<int>(i);
        float load = lw.cornerMass * kVehicleGravity, longitudinal = 0.0f, lateral = 0.0f, angle = lw.angle;
        bool grounded = true;
        std::string surface;
        if (index >= 0) {
            const auto value = [&](TelemetryWheelChannel c) { return recording->wheel_value(last, index, c); };
            load = value(TelemetryWheelChannel::Load);
            longitudinal = value(TelemetryWheelChannel::Longitudinal);
            lateral = value(TelemetryWheelChannel::Lateral);
            angle = value(TelemetryWheelChannel::WheelAngle);
            grounded = value(TelemetryWheelChannel::Grounded) > 0.5f;
            surface = recording->surface_name(value(TelemetryWheelChannel::Surface));
        }
        const ImVec2 centre = px(lw.centre);
        const float c = std::cos(angle / kRadToDeg), s = std::sin(angle / kRadToDeg);
        const float halfWide = std::max(lw.width, 0.05f) * 0.5f * view.scale, halfLong = lw.radius * view.scale;
        const auto corner = [&](float x, float y) {  // y down the screen; a positive angle turns the front to the right
            return ImVec2(centre.x + x * c - y * s, centre.y + x * s + y * c);
        };
        const ImVec2 quad[4] = {corner(-halfWide, -halfLong), corner(halfWide, -halfLong), corner(halfWide, halfLong),
                                corner(-halfWide, halfLong)};
        dl->AddPolyline(quad, 4, grounded ? text : dim, ImDrawFlags_Closed, 1.5f);
        // The friction circle, its area with the load; the dot is what the tyre does, against the peak of its curve.
        const float share = restLoad > 0.0f ? std::sqrt(std::clamp(load / restLoad, 0.0f, 4.0f)) : 0.0f;
        const float radius = std::max(em * 1.6f * share, 2.0f);
        dl->AddCircle(centre, radius, series_color(0), 32, 1.5f);
        const float peak =
            tyre_peak(wheel_tyre_curve(wheel), wheel.tyreGrip * (wheel.surfaceGrip > 0.0f ? wheel.surfaceGrip : 1.0f));
        const Vec2 used = grip_used(longitudinal, lateral, load, peak);
        const ImVec2 dot(centre.x + used.x * radius, centre.y - used.y * radius);
        const float magnitude = std::sqrt(used.x * used.x + used.y * used.y);
        const ImU32 dotColor = magnitude > 0.95f  ? series_color(4)
                               : magnitude > 0.7f ? series_color(1)
                                                  : series_color(2);
        dl->AddLine(centre, dot, dotColor, 2.0f);
        dl->AddCircleFilled(dot, 4.0f, dotColor);
        std::string line = grounded ? std::format("{:.1f} kN", load / 1000.0f) : std::string("in the air");
        const float side = lw.centre.x < 0 ? -1.0f : 1.0f;
        const auto label = [&](const std::string& s2, float row, ImU32 color) {
            const float wide = ImGui::CalcTextSize(s2.c_str()).x;
            const float edge = centre.x + side * (em * 1.8f + halfWide);
            const float x = std::clamp(side < 0 ? edge - wide : edge, min.x + 2.0f, min.x + size.x - wide - 2.0f);
            dl->AddText(ImVec2(x, centre.y - em * 1.5f + row * em), color, s2.c_str());
        };
        label(w.info(lw.wheel).name.empty() ? id : w.info(lw.wheel).name, 0.0f, dim);
        label(line, 1.0f, text);
        if (!surface.empty() && grounded) label(surface, 2.0f, dim);
    }
    ImGui::TextDisabled(last >= 0 ? "Circle: load. Dot: share of the tyre's grip in use (right, forwards)."
                                  : "At rest. Press Play to see loads and grip in use.");
}

void Editor::draw_vehicle_curves(Entity vehicle) {
    VehiclePanelState& vp = vehiclePanel_;
    World& w = world();
    const Vehicle& v = *w.get<Vehicle>(vehicle);
    const std::vector<Vec2> torque = vehicle_torque_curve(v);
    std::vector<Vec2> power;  // kW
    for (std::size_t i = 0; i < torque.size(); ++i) {
        const Vec2 a = torque[i], b = i + 1 < torque.size() ? torque[i + 1] : torque[i];
        for (int k = 0; k < 8; ++k) {
            const float t = static_cast<float>(k) / 8.0f;
            const float rpm = a.x + (b.x - a.x) * t, nm = a.y + (b.y - a.y) * t;
            power.push_back({rpm, nm * rpm_to_omega(rpm) / 1000.0f});
        }
    }
    const float xMax = std::max(v.maxRpm, 1.0f);
    const float rpm = play_ == PlayState::Edit ? -1.0f : v.rpm;
    draw_curve("Engine torque (Nm)", torque, xMax, rpm, "rpm", series_color(0));
    draw_curve("Engine power (kW)", power, xMax, rpm, "rpm", series_color(1));
    std::string gears = "Gears:";
    for (float g : vehicle_gear_ratios(v)) gears += std::format(" {:g}", g);
    gears += std::format("   final drive {:g}", v.finalDrive);
    ImGui::TextWrapped("%s", gears.c_str());

    VehicleLayout layout;
    if (!wheeled_vehicle_layout(w, vehicle, static_cast<float>(engine_->fixed_dt()), layout)) return;
    vp.curveWheel = std::clamp(vp.curveWheel, 0, static_cast<int>(layout.wheels.size()) - 1);
    const Entity wheelEntity = layout.wheels[static_cast<std::size_t>(vp.curveWheel)].wheel;
    ImGui::SetNextItemWidth(ImGui::GetFontSize() * 12);
    if (ImGui::BeginCombo("Tyre of", wheel_label(w, wheelEntity).c_str())) {
        for (std::size_t i = 0; i < layout.wheels.size(); ++i)
            if (ImGui::Selectable(wheel_label(w, layout.wheels[i].wheel).c_str(), static_cast<int>(i) == vp.curveWheel))
                vp.curveWheel = static_cast<int>(i);
        ImGui::EndCombo();
    }
    at_track("vehicle:tyre_of");
    const Wheel& wheel = *w.get<Wheel>(wheelEntity);
    const TyreCurve tyre = wheel_tyre_curve(wheel);
    const auto curve = [&](const char* title, std::vector<Vec2> points, float least, float marker, const char* xName) {
        if (points.empty() || points.front().x > 0.0f) points.insert(points.begin(), Vec2{0.0f, 0.0f});
        for (Vec2& p : points) p.y *= wheel.tyreGrip;
        const float end = std::max(points.back().x * 1.5f, least);
        draw_curve(title, points, end, marker, xName, series_color(2));
    };
    const bool live = play_ != PlayState::Edit && wheel.grounded;
    curve("Grip along the wheel", tyre.longitudinal, 0.5f, live ? std::fabs(wheel.slipRatio) : -1.0f, "slip ratio");
    curve("Grip across the wheel", tyre.lateral, 20.0f, live ? std::fabs(wheel.slipAngle) : -1.0f, "slip angle (deg)");
}

void Editor::draw_vehicle_tune(Entity vehicle) {
    VehiclePanelState& vp = vehiclePanel_;
    World& w = world();
    if (play_ == PlayState::Edit)
        ImGui::TextWrapped("Changes go to the scene (Ctrl+Z undoes them).");
    else
        ImGui::TextWrapped("Changes apply to the running game. Apply them to the scene after Stop.");
    VehicleLayout layout;
    wheeled_vehicle_layout(w, vehicle, static_cast<float>(engine_->fixed_dt()), layout);
    const TypeInfo* vehicleType = TypeRegistry::global().find("Vehicle");
    const TypeInfo* wheelType = TypeRegistry::global().find("Wheel");
    if (!vehicleType || !wheelType) return;

    // One write; in play it is also noted for after Stop, unless the game is in another scene or made the entity itself.
    const auto write = [&](Entity e, const char* component, const char* field, float value, const std::string& key) {
        const std::string id = w.id_of(e);
        const bool keep = play_ != PlayState::Edit && world().scene_path() == scenePath_ && !w.info(e).scriptSpawned;
        std::string error;
        const Json args =
            Json::object({{"id", id}, {"component", component}, {"fields", Json::object({{field, value}})}});
        if (!edit_command(key, "scene.set_component", args, &error).ok) {
            notify(error, 2);
            return;
        }
        if (keep) {
            vp.edits[scenePath_].set(id, component, field, value);
        }
    };
    const auto row = [&](const VehicleTuneField& f, float current, bool differs, const std::string& track, float& out) {
        ImGui::TableNextRow();
        ImGui::TableNextColumn();
        ImGui::AlignTextToFramePadding();
        ImGui::TextUnformatted(f.label);
        ImGui::SetItemTooltip("%s.%s: %s%s", f.component, f.field, f.help,
                              differs ? " The wheels of the axle differ: a change sets them all." : "");
        if (differs) legend("*", series_color(1));
        ImGui::TableNextColumn();
        ImGui::SetNextItemWidth(-FLT_MIN);
        out = current;
        ImGui::PushID(track.c_str());
        const bool changed =
            ImGui::DragFloat("##value", &out, f.speed, f.low, f.high, f.format, ImGuiSliderFlags_AlwaysClamp);
        ImGui::PopID();
        at_track(track);
        ImGui::SetItemTooltip("%s Drag, or double click to type.", f.help);
        return changed && std::isfinite(out);
    };
    const auto number = [](const Json& j, const char* field) {
        const auto it = j.find(field);
        return it != j.end() && it->is_number() ? it->get<float>() : 0.0f;
    };
    const auto table = [&](const char* title, const char* id, auto&& rows) {
        ImGui::SeparatorText(title);
        if (ImGui::BeginTable(id, 2, ImGuiTableFlags_SizingStretchProp)) {
            ImGui::TableSetupColumn("name", ImGuiTableColumnFlags_WidthStretch, 0.45f);
            ImGui::TableSetupColumn("value", ImGuiTableColumnFlags_WidthStretch, 0.55f);
            rows();
            ImGui::EndTable();
        }
    };
    table("Vehicle", "##tune_vehicle", [&] {
        const Json current = component_to_json(w, vehicle, *vehicleType, true, false);
        for (const VehicleTuneField& f : vehicle_tune_fields()) {
            if (std::string_view(f.component) != "Vehicle") continue;
            float value = 0.0f;
            if (row(f, number(current, f.field), false, std::string("vehicle:tune:Vehicle.") + f.field, value))
                write(vehicle, "Vehicle", f.field, value, std::string("vehicle:tune:") + f.field);
        }
    });
    std::map<int, std::vector<Entity>> axles;
    for (const VehicleWheelLayout& lw : layout.wheels) axles[lw.slot.axle].push_back(lw.wheel);
    for (const auto& [axle, wheels] : axles) {
        const std::string title = axles.size() == 1               ? std::string("Wheels")
                                  : axle == axles.begin()->first  ? std::string("Front wheels")
                                  : axle == axles.rbegin()->first ? std::string("Rear wheels")
                                                                  : "Axle " + std::to_string(axle);
        const std::string tableId = "##tune_axle" + std::to_string(axle);
        table(title.c_str(), tableId.c_str(), [&] {
            std::vector<Json> current;
            for (Entity e : wheels) current.push_back(component_to_json(w, e, *wheelType, true, false));
            for (const VehicleTuneField& f : vehicle_tune_fields()) {
                if (std::string_view(f.component) != "Wheel") continue;
                const float first = number(current.front(), f.field);
                bool differs = false;
                for (const Json& c : current) differs = differs || number(c, f.field) != first;
                float value = 0.0f;
                const std::string track = std::string("vehicle:tune:Wheel.") + f.field + ":" + std::to_string(axle);
                if (row(f, first, differs, track, value))
                    for (Entity e : wheels) write(e, "Wheel", f.field, value, track);
            }
        });
    }
}

void Editor::draw_vehicle_report() {
    VehiclePanelState& vp = vehiclePanel_;
    if (ImGui::Button("Check vehicle")) {
        const CommandResult r = engine_->commands().call("vehicle.tune_report", Json::object({{"entity", vp.vehicle}}));
        if (r.ok) {
            vp.report = r.result;
            vp.reportOf = vp.vehicle;
            vp.reportScene = world().scene_path();
        } else {
            notify(command_error_text(r.error), 2);
        }
    }
    at_track("vehicle:check");
    ImGui::SetItemTooltip("vehicle.tune_report: test drives a copy of it in a world of its own. The scene is not "
                          "touched.");
    if (vp.reportOf != vp.vehicle || vp.reportScene != world().scene_path() || !vp.report.is_object()) return;
    ImGui::SameLine();
    ImGui::TextDisabled("as the values were when checked");
    const auto text = [](const Json& j, const char* key) {
        const auto it = j.find(key);
        return it != j.end() && it->is_string() ? it->get<std::string>() : std::string();
    };
    const auto findings = vp.report.find("findings");
    if (findings != vp.report.end() && findings->is_array()) {
        if (findings->empty()) ImGui::TextUnformatted("Nothing to change.");
        for (const Json& f : *findings) {
            const bool problem = text(f, "severity") == "problem";
            ImGui::TextColored(ImGui::ColorConvertU32ToFloat4(series_color(problem ? 4 : 0)), "%s",
                               problem ? "Problem" : "Note");
            ImGui::SameLine();
            ImGui::TextWrapped("%s", text(f, "message").c_str());
            const std::string field = text(f, "field"), entity = text(f, "entity");
            const Entity named = entity.empty() ? kNullEntity : world().find_by_id(entity);
            const std::string name = named.is_null() ? std::string() : world().info(named).name;
            if (!field.empty())
                ImGui::TextDisabled("    %s of %s", field.c_str(), name.empty() ? entity.c_str() : name.c_str());
        }
    }
    const auto measured = vp.report.find("measured");
    if (measured == vp.report.end() || !measured->is_object()) return;
    ImGui::SeparatorText("Measured");
    const auto line = [](const Json& j, const char* key, const char* format) {
        const auto it = j.find(key);
        if (it != j.end() && it->is_number()) ImGui::Text(format, it->get<double>());
    };
    line(*measured, "zeroTo100", "0 to 100 km/h: %.1f s");
    line(*measured, "topSpeedKmh", "Top speed reached: %.0f km/h");
    line(*measured, "gearedTopSpeedKmh", "At the limiter in top gear: %.0f km/h");
    if (const auto braking = measured->find("braking"); braking != measured->end() && braking->is_object()) {
        const auto distance = braking->find("distance"), from = braking->find("fromKmh");
        if (distance != braking->end() && distance->is_number() && from != braking->end() && from->is_number())
            ImGui::Text("Braking distance: %.1f m from %.0f km/h", distance->get<double>(), from->get<double>());
    }
    if (const auto corner = measured->find("cornering"); corner != measured->end() && corner->is_object()) {
        line(*corner, "maxLateralG", "Cornering: %.2f g");
        const std::string balance = text(*corner, "balance");
        if (!balance.empty()) ImGui::Text("Balance: %s", balance.c_str());
    }
}

// ------------------------------------------------------------------------------------------ the viewport

void Editor::draw_vehicle_debug(ImDrawList* dl, Renderer& renderer, ImVec2 imgMin, ImVec2 size) {
    World& w = world();
    const float tw = static_cast<float>(renderer.target_width()), th = static_cast<float>(renderer.target_height());
    Vec3 eye, forward;
    renderer.view_screen_ray(Vec2{tw * 0.5f, th * 0.5f}, eye, forward);
    constexpr float kNear = 0.05f;
    const auto depth = [&](Vec3 p) { return dot(p - eye, forward); };
    const auto at = [&](Vec3 p) {
        const Vec2 d = renderer.view_world_to_screen(p);
        return ImVec2(imgMin.x + d.x / tw * size.x, imgMin.y + d.y / th * size.y);
    };
    // Cut in front of the camera: a point behind it projects mirrored.
    const auto line = [&](Vec3 a, Vec3 b, ImU32 col, float thick) {
        const float da = depth(a), db = depth(b);
        if (da <= kNear && db <= kNear) return;
        if (da <= kNear) a = a + (b - a) * ((kNear - da) / (db - da));
        if (db <= kNear) b = b + (a - b) * ((kNear - db) / (da - db));
        dl->AddLine(at(a), at(b), col, thick);
    };
    const auto arrow = [&](Vec3 from, Vec3 vector, ImU32 col) {
        if (length(vector) < 0.02f) return;
        const Vec3 to = from + vector;
        line(from, to, col, 2.0f);
        if (depth(to) > kNear) dl->AddCircleFilled(at(to), 3.0f, col, 8);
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
                 grounded ? IM_COL32(90, 220, 110, 255) : IM_COL32(160, 160, 160, 255), 1.5f);
            if (!running) continue;
            const WheelState* state = nullptr;
            for (const WheelState& s : engine_->physics().wheel_states())
                if (s.wheel == lw.wheel) state = &s;
            if (!state || !state->grounded) continue;
            if (depth(state->point) > kNear)
                dl->AddCircleFilled(at(state->point), 4.0f, IM_COL32(255, 235, 80, 255), 12);
            const float metres = lw.radius * 2.0f / weight;  // the weight standing still is a wheel's height
            arrow(state->point, state->normal * (state->load * metres), IM_COL32(90, 180, 255, 255));
            arrow(state->point, (state->force - state->normal * dot(state->force, state->normal)) * metres,
                  IM_COL32(255, 140, 50, 255));
        }
        const Vec3 com = layout.to_world(layout.com);
        if (depth(com) > kNear) {
            const ImVec2 c = at(com);
            dl->AddCircle(c, 6.0f, IM_COL32(255, 90, 200, 255), 16, 2.0f);
            dl->AddLine(ImVec2(c.x - 9, c.y), ImVec2(c.x + 9, c.y), IM_COL32(255, 90, 200, 255), 1.5f);
            dl->AddLine(ImVec2(c.x, c.y - 9), ImVec2(c.x, c.y + 9), IM_COL32(255, 90, 200, 255), 1.5f);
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
            line(before, next, IM_COL32(200, 160, 255, 255), 1.5f);
            before = next;
        }
        line(layout.to_world(Vec3{0, ground, layout.turnZ}), layout.to_world(centre), IM_COL32(200, 160, 255, 120),
             1.0f);
    }
}

}  // namespace fa::editor
