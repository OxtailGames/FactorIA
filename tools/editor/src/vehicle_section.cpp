#include "vehicle_section.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <optional>
#include <span>

#include "fa/toolui/widgets/menus.h"
#include "fa/toolui/widgets/plot.h"
#include "fa/scene/vehicle_math.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::Text;
using toolui::operator""_k;

namespace {

constexpr float kRadToDeg = 57.29578f;
constexpr const char* kGraphIds[] = {"speed", "rpm", "gear", "pedals", "steering", "g", "wheel"};
constexpr const char* kGraphFormats[] = {"{:.0f}", "{:.0f}", "{:.0f}", "{:.2f}", "{:.1f}", "{:.2f}"};
constexpr float kGraphLeast[] = {20.0f, 1000.0f, 2.0f, 1.0f, 10.0f, 1.0f};

constexpr TelemetryWheelChannel kWheelChannels[] = {TelemetryWheelChannel::Load, TelemetryWheelChannel::SlipRatio,
                                                    TelemetryWheelChannel::SlipAngle,
                                                    TelemetryWheelChannel::Compression};
constexpr float kWheelLeast[] = {100.0f, 0.2f, 5.0f, 0.05f};

std::string json_text(const Json& j, const char* key) {
    const auto it = j.find(key);
    return it != j.end() && it->is_string() ? it->get<std::string>() : std::string();
}

std::optional<double> json_number(const Json& j, const char* key) {
    const auto it = j.find(key);
    if (it == j.end() || !it->is_number()) return std::nullopt;
    return it->get<double>();
}

float field_number(const Json& j, const char* key) {
    const std::optional<double> v = json_number(j, key);
    return v ? static_cast<float>(std::clamp(*v, -1.0e30, 1.0e30)) : 0.0f;
}

void heading(toolui::Ui& ui, std::string_view key, const Text& text) { panel_note(ui, key, text, false, true, false); }

}  // namespace

// ---- the curves --------------------------------------------------------------------------------------------------------

toolui::CurveInfo VehicleSection::Curve::curve(std::size_t) const {
    toolui::CurveInfo info;
    info.key = "curve";
    info.name = name_;
    info.palette = palette_;
    info.editable = false;
    return info;
}

toolui::CurveKeyPoint VehicleSection::Curve::key(std::size_t, std::size_t k) const {
    toolui::CurveKeyPoint point;
    point.id = static_cast<std::uint32_t>(k + 1);
    point.t = static_cast<double>(points_[k].x);
    point.value = static_cast<double>(points_[k].y);
    return point;
}

void VehicleSection::Curve::sample(std::size_t, std::span<const double> times, std::span<double> values) const {
    for (std::size_t i = 0; i < times.size() && i < values.size(); ++i)
        values[i] = static_cast<double>(vehicle_curve_at(points_, static_cast<float>(times[i])));
}

void VehicleSection::Curve::set(std::vector<Vec2> points, std::string name, int palette) {
    const bool same = name == name_ && palette == palette_ && points.size() == points_.size() &&
                      std::equal(points.begin(), points.end(), points_.begin(),
                                 [](Vec2 a, Vec2 b) { return a.x == b.x && a.y == b.y; });
    if (same) return;
    points_ = std::move(points);
    name_ = std::move(name);
    palette_ = palette;
    ++revision_;
    view.request = toolui::CanvasRequest::Fit;
}

// ---- the section ---------------------------------------------------------------------------------------------------------

void VehicleSection::fold(toolui::Ui& ui, const VehicleHost& host, const char* key, const Text& name, bool& open) {
    toolui::SectionProps head;
    head.name = name;
    head.open = open;
    tool_mark(ui, host.named, std::string("veh:fold:") + key, key);
    if (host.named) host.named(std::string("veh:head:") + key, ui.child_id(key) + "/header");
    const toolui::SectionResult r = toolui::section_begin(ui, key, head);
    if (r.changed) {
        open = r.open;
        ui.invalidate();
    }
    if (r.open) {
        const std::string_view which = key;
        if (which == "graphs") declare_graphs(ui, host);
        if (which == "wheels") declare_wheels(ui, host);
        if (which == "curves") declare_curves(ui, host);
        if (which == "tune") declare_tune(ui, host);
        if (which == "report") declare_report(ui, host);
    }
    toolui::section_end(ui, r);
}

void VehicleSection::declare(toolui::Ui& ui, const VehicleHost& host) {
    if (!host.state || !host.vehicle) return;
    toolui::SectionProps head;
    head.name = "editor.vehicle.title"_k;
    head.open = open_;
    tool_mark(ui, host.named, "veh:section", "tool");
    const toolui::SectionResult section = toolui::section_begin(ui, "tool", head);
    if (section.changed) {
        open_ = section.open;
        ui.invalidate();
    }
    if (section.open) {
        declare_status(ui, host);
        declare_changes(ui, host);
        fold(ui, host, "graphs", "editor.vehicle.graphs"_k, graphsOpen_);
        fold(ui, host, "wheels", "editor.vehicle.wheels"_k, wheelsOpen_);
        fold(ui, host, "curves", "editor.vehicle.curves"_k, curvesOpen_);
        fold(ui, host, "tune", "editor.vehicle.tune"_k, tuneOpen_);
        fold(ui, host, "report", "editor.vehicle.report"_k, reportOpen_);
    }
    toolui::section_end(ui, section);
}

void VehicleSection::declare_status(toolui::Ui& ui, const VehicleHost& host) {
    const VehicleRecording* r = host.recording;
    const bool has = r && r->size() > 0;
    Text status = has ? "editor.vehicle.lastRun"_k : "editor.vehicle.pressPlay"_k;
    if (host.playing && has) {
        const int last = r->size() - 1;
        status = Text("editor.vehicle.live"_k,
                      Json{{"speed", std::format("{:.0f}", r->value(last, TelemetryChannel::Speed) * 3.6f)},
                           {"gear", std::format("{:.0f}", r->value(last, TelemetryChannel::Gear))},
                           {"rpm", std::format("{:.0f}", r->value(last, TelemetryChannel::Rpm))}});
    } else if (host.playing) {
        status = host.state->refused ? Text("editor.vehicle.notRecorded"_k, Json{{"max", kTelemetryMaxRecordings}})
                                     : Text("editor.vehicle.recording"_k);
    }
    tool_mark(ui, host.named, "veh:status", "status");
    panel_note(ui, "status", status);
}

// The changes made while the game ran: Stop throws the played scene away, so they are written on request.
void VehicleSection::declare_changes(toolui::Ui& ui, const VehicleHost& host) {
    VehiclePanelState& s = *host.state;
    bool apply = false;
    std::string forget;
    std::size_t index = 0;
    for (const auto& [scene, edits] : s.edits) {
        const bool open = scene == host.scene;
        const std::size_t count = edits.count();
        ui.keyed(std::format("changes{}", index++));
        const std::string_view suffix = open ? std::string_view() : std::string_view(scene);
        const auto name = [&](const char* base) {
            return suffix.empty() ? std::string(base) : std::string(base) + ":" + std::string(suffix);
        };
        if (open && host.playing) {
            tool_mark(ui, host.named, "veh:changedPlaying", "note");
            panel_note(ui, "note", Text("editor.vehicle.changedPlaying"_k, Json{{"count", count}}));
            ui.close();
            continue;
        }
        if (open) {
            heading(ui, "note", Text("editor.vehicle.changed"_k, Json{{"count", count}}));
            const std::size_t listed = std::min(count, kListedChanges);
            for (std::size_t i = 0; i < listed; ++i) {
                const VehicleEdits::Field& f = edits.fields()[i];
                const std::string of = host.nameOf ? host.nameOf(f.id) : std::string();
                const std::string value = f.value.is_number()
                                              ? std::format("{:g}", std::round(f.value.get<double>() * 1000.0) / 1000.0)
                                              : f.value.dump();
                ui.keyed(std::format("f{}", i));
                panel_note(
                    ui, "line",
                    literal_text(std::format("{}: {}.{} = {}", of.empty() ? f.id : of, f.component, f.field, value)));
                ui.close();
            }
            if (count > listed) panel_note(ui, "more", Text("editor.vehicle.more"_k, Json{{"count", count - listed}}));
        } else {
            panel_note(ui, "note", Text("editor.vehicle.changedElsewhere"_k, Json{{"count", count}, {"scene", scene}}));
        }
        if (discarding_ == scene) {
            panel_note(ui, "ask", Text("editor.vehicle.forgetAsk"_k, Json{{"count", count}}), true);
            ui.row("confirm", panel_wrapping_row());
            tool_mark(ui, host.named, "veh:discard:yes", "yes");
            if (tool_button(ui, "yes", "editor.vehicle.forget"_k, "editor.vehicle.discardTip"_k)) forget = scene;
            tool_mark(ui, host.named, "veh:discard:no", "no");
            if (tool_button(ui, "no", "editor.vehicle.keep"_k, "editor.vehicle.keepTip"_k)) {
                discarding_.clear();
                ui.invalidate();
            }
            ui.close();
        } else {
            ui.row("actions", panel_wrapping_row());
            if (open) {
                tool_mark(ui, host.named, "veh:apply", "apply");
                apply = tool_button(ui, "apply", Text("editor.vehicle.apply"_k, Json{{"count", count}}),
                                    "editor.vehicle.applyTip"_k) ||
                        apply;
            }
            tool_mark(ui, host.named, name("veh:discard"), "discard");
            if (tool_button(ui, "discard", "editor.vehicle.discard"_k, "editor.vehicle.discardTip"_k)) {
                discarding_ = scene;
                ui.invalidate();
            }
            ui.close();
        }
        ui.close();
    }
    if (!discarding_.empty() && !s.edits.contains(discarding_)) discarding_.clear();
    // After the walk: both change the list.
    if (apply && host.apply) host.apply();
    if (!forget.empty() && host.discard) {
        discarding_.clear();
        host.discard(forget);
    }
    if (apply || !forget.empty()) ui.invalidate();
}

// ---- graphs --------------------------------------------------------------------------------------------------------------

void VehicleSection::read_graphs(const VehicleHost& host) {
    VehiclePanelState& s = *host.state;
    const VehicleRecording& r = *host.recording;
    if (graphsOf_ == host.recording && graphsSample_ == s.sample && graphsSeconds_ == s.seconds &&
        graphsChannel_ == s.wheelChannel)
        return;
    graphsOf_ = host.recording;
    graphsSample_ = s.sample;
    graphsSeconds_ = s.seconds;
    graphsChannel_ = s.wheelChannel;
    ++graphsRevision_;
    const auto series = [&](TelemetryChannel c, float scale) {
        std::vector<float> out = vehicle_series(r, c, kGraphPoints, s.seconds);
        for (float& f : out) f *= scale;
        return out;
    };
    constexpr float kG = 1.0f / kVehicleGravity;
    graphs_[0].series = {series(TelemetryChannel::Speed, 3.6f)};
    graphs_[1].series = {series(TelemetryChannel::Rpm, 1.0f)};
    graphs_[2].series = {series(TelemetryChannel::Gear, 1.0f)};
    graphs_[3].series = {series(TelemetryChannel::Throttle, 1.0f), series(TelemetryChannel::Brake, 1.0f),
                         series(TelemetryChannel::Handbrake, 1.0f)};
    graphs_[3].names = {"throttle", "brake", "handbrake"};
    graphs_[4].series = {series(TelemetryChannel::SteeringAngle, 1.0f)};
    graphs_[5].series = {series(TelemetryChannel::AccelLong, kG), series(TelemetryChannel::AccelLat, kG)};
    graphs_[5].names = {"forwards", "right"};
    Graph& wheel = graphs_[6];
    wheel.series.clear();
    wheel.names.clear();
    const std::size_t channel = static_cast<std::size_t>(s.wheelChannel);
    for (std::size_t i = 0; i < r.wheels().size() && i < toolui::kMaxPlotSeries; ++i) {
        wheel.series.push_back(vehicle_wheel_series(r, i, kWheelChannels[channel], kGraphPoints, s.seconds));
        const VehicleRecording::WheelInfo& info = r.wheels()[i];
        wheel.names.push_back(info.name.empty() ? info.id : info.name);
    }
    for (std::size_t g = 0; g < kGraphs; ++g)
        graphs_[g].range = graph_range(graphs_[g].series, g < 6 ? kGraphLeast[g] : kWheelLeast[channel]);
}

void VehicleSection::declare_graphs(toolui::Ui& ui, const VehicleHost& host) {
    VehiclePanelState& s = *host.state;
    if (!host.recording || host.recording->size() == 0) {
        tool_mark(ui, host.named, "veh:noRun", "empty");
        panel_note(ui, "empty", "editor.vehicle.noRun"_k);
        return;
    }
    tool_row(ui, "windowRow", "editor.vehicle.window"_k);
    tool_mark(ui, host.named, "veh:window", "window");
    if (tool_slider(ui, "window", "editor.vehicle.window"_k, s.seconds, 2.0f, static_cast<float>(kVehicleRecordSeconds),
                    1.0f, 0, "editor.vehicle.windowTip"_k))
        ui.invalidate();
    ui.close();
    s.wheelChannel = std::clamp(s.wheelChannel, 0, 3);
    read_graphs(host);

    const auto draw = [&](std::size_t g, const Text& title, std::string_view format) {
        const Graph& graph = graphs_[g];
        std::string line;
        std::array<toolui::PlotSeries, toolui::kMaxPlotSeries> series{};
        const std::size_t n = std::min(graph.series.size(), series.size());
        for (std::size_t i = 0; i < n; ++i) {
            const bool named = i < graph.names.size();
            series[i].name = literal_text(named ? graph.names[i] : std::string());
            series[i].values = graph.series[i];
            if (graph.series[i].empty()) continue;
            const float value = graph.series[i].back();
            line += std::format("{}{}{}{}", line.empty() ? "" : ", ", named ? graph.names[i] : std::string(),
                                named ? " " : "", std::vformat(format, std::make_format_args(value)));
        }
        ui.keyed(kGraphIds[g]);
        panel_note(ui, "title", title, false, true, false);
        panel_note(ui, "now", literal_text(line));
        toolui::PlotProps plot;
        plot.name = title;
        plot.series = std::span<const toolui::PlotSeries>(series.data(), n);
        plot.revision = graphsRevision_;
        plot.min = graph.range.low;
        plot.max = graph.range.high;
        plot.layout.height = ui.theme().size(toolui::Size::Control) * 2.5f;
        plot.layout.shrink = 0.0f;
        tool_mark(ui, host.named, std::string("veh:graph:") + kGraphIds[g], "plot");
        toolui::plot(ui, "plot", plot);
        ui.close();
    };
    draw(0, "editor.vehicle.speed"_k, kGraphFormats[0]);
    draw(1, "editor.vehicle.rpm"_k, kGraphFormats[1]);
    draw(2, "editor.vehicle.gear"_k, kGraphFormats[2]);
    draw(3, "editor.vehicle.pedals"_k, kGraphFormats[3]);
    draw(4, "editor.vehicle.steering"_k, kGraphFormats[4]);
    draw(5, "editor.vehicle.accel"_k, kGraphFormats[5]);

    static constexpr const char* kKeys[] = {"0", "1", "2", "3"};
    const std::array<toolui::DropOption, 4> channels{{{kKeys[0], "editor.vehicle.load"_k},
                                                      {kKeys[1], "editor.vehicle.slipRatio"_k},
                                                      {kKeys[2], "editor.vehicle.slipAngle"_k},
                                                      {kKeys[3], "editor.vehicle.compression"_k}}};
    tool_row(ui, "channelRow", "editor.vehicle.perWheel"_k);
    toolui::DropDownProps pick;
    pick.name = "editor.vehicle.perWheel"_k;
    pick.options = channels;
    pick.value = kKeys[s.wheelChannel];
    pick.tooltip = "editor.vehicle.perWheelTip"_k;
    pick.layout = tool_field_layout();
    tool_mark(ui, host.named, "veh:wheelgraph", "channel");
    const std::string node = host.named ? ui.child_id("channel") : std::string();
    const toolui::DropDownResult r = toolui::drop_down(ui, "channel", pick);
    if (r.open && host.named)
        for (const char* key : kKeys) host.named(std::string("veh:wheelgraph:") + key, node + ".list/rows/o:" + key);
    ui.close();
    if (r.changed && r.value.size() == 1) {
        s.wheelChannel = std::clamp(r.value[0] - '0', 0, 3);
        ui.invalidate();
    }
    const int channel = s.wheelChannel;
    static constexpr const char* kWheelFormats[] = {"{:.0f}", "{:.2f}", "{:.1f}", "{:.3f}"};
    const std::array<Text, 4> titles{"editor.vehicle.load"_k, "editor.vehicle.slipRatio"_k,
                                     "editor.vehicle.slipAngle"_k, "editor.vehicle.compression"_k};
    draw(6, titles[static_cast<std::size_t>(channel)], kWheelFormats[channel]);
}

// ---- the wheels from above ---------------------------------------------------------------------------------------------

void VehicleSection::declare_wheels(toolui::Ui& ui, const VehicleHost& host) {
    if (!host.layout) {
        panel_note(ui, "empty", "editor.vehicle.noWheels"_k);
        return;
    }
    const VehicleLayout& layout = *host.layout;
    const VehicleRecording* recording = host.recording;
    const int last = recording && recording->size() > 0 ? recording->size() - 1 : -1;

    toolui::CanvasViewProps canvas;
    canvas.name = "editor.vehicle.wheels"_k;
    canvas.tooltip = last >= 0 ? Text("editor.vehicle.topLive"_k) : Text("editor.vehicle.topRest"_k);
    canvas.grid = false;
    canvas.multiple = false;
    canvas.movable = false;
    canvas.snapItems = false;
    canvas.takesWheel = false;
    canvas.layout.height = ui.theme().size(toolui::Size::Control) * 11.0f;
    canvas.layout.shrink = 0.0f;
    canvas.constrain = [](toolui::CanvasView& view, Vec2) { view = toolui::CanvasView{}; };
    canvas.drawRevision = (host.state->sample * 1000003u + host.revision) * 2u + 1u;
    canvas.underlay = [&host, &layout, recording, last](toolui::CanvasPainter& painter) {
        using toolui::ColorRole;
        const float scale = std::max(painter.scale(), 0.01f);
        const Vec2 size = painter.size_px();
        const VehicleTopView view = vehicle_top_view(layout, size.x / scale, size.y / scale);
        const auto px = [&](Vec3 local) { return view.at(local) * scale; };
        const float em = 12.0f * scale;
        painter.px_box(Rect{0.0f, 0.0f, size.x, size.y}, painter.color(ColorRole::Sunken), 3.0f);
        const Color text = painter.color(ColorRole::Text), dim = painter.color(ColorRole::TextDim);
        toolui::CanvasTextLook faint;
        faint.color = ColorRole::TextDim;
        painter.px_text(Vec2{4.0f * scale, 2.0f * scale}, "front", faint);
        const auto circle = [&](Vec2 c, float radius, Color color) {
            painter.px_border(Rect{c.x - radius, c.y - radius, radius * 2.0f, radius * 2.0f}, color, radius / scale,
                              1.5f);
        };
        circle(px(layout.com), 4.0f * scale, text);  // the centre of mass
        const float restLoad = layout.mass * kVehicleGravity / static_cast<float>(layout.wheels.size());
        for (std::size_t w = 0; w < layout.wheels.size() && w < host.wheels.size(); ++w) {
            const VehicleWheelLayout& lw = layout.wheels[w];
            const VehicleWheelRef& ref = host.wheels[w];
            if (!ref.wheel) continue;
            int index = -1;
            if (last >= 0)
                for (std::size_t i = 0; i < recording->wheels().size(); ++i)
                    if (recording->wheels()[i].id == ref.id) index = static_cast<int>(i);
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
            const Vec2 centre = px(lw.centre);
            const float c = std::cos(angle / kRadToDeg), sn = std::sin(angle / kRadToDeg);
            const float halfWide = std::max(lw.width, 0.05f) * 0.5f * view.scale * scale,
                        halfLong = lw.radius * view.scale * scale;
            const auto corner = [&](float x, float y) {  // y down: a positive angle turns the front to the right
                return Vec2{centre.x + x * c - y * sn, centre.y + x * sn + y * c};
            };
            const std::array<Vec2, 5> quad{corner(-halfWide, -halfLong), corner(halfWide, -halfLong),
                                           corner(halfWide, halfLong), corner(-halfWide, halfLong),
                                           corner(-halfWide, -halfLong)};
            painter.px_path(quad, grounded ? text : dim, 1.5f);
            // The friction circle, its area with the load; the dot is what the tyre does, against the curve's peak.
            const float share = restLoad > 0.0f ? std::sqrt(std::clamp(load / restLoad, 0.0f, 4.0f)) : 0.0f;
            const float radius = std::max(em * 1.6f * share, 2.0f * scale);
            circle(centre, radius, painter.color(ColorRole::LineStrong));
            const Wheel& wheel = *ref.wheel;
            const float peak = tyre_peak(wheel_tyre_curve(wheel),
                                         wheel.tyreGrip * (wheel.surfaceGrip > 0.0f ? wheel.surfaceGrip : 1.0f));
            const Vec2 used = grip_used(longitudinal, lateral, load, peak);
            const Vec2 dot{centre.x + used.x * radius, centre.y - used.y * radius};
            const float magnitude = std::sqrt(used.x * used.x + used.y * used.y);
            const Color dotColor = painter.color(magnitude > 0.95f  ? ColorRole::Danger
                                                 : magnitude > 0.7f ? ColorRole::Selected
                                                                    : ColorRole::Ok);
            painter.px_line(centre, dot, dotColor, 2.0f);
            painter.px_dot(dot, 4.0f, dotColor);
            const float side = lw.centre.x < 0 ? -1.0f : 1.0f;
            const auto label = [&](const std::string& line, float row, const toolui::CanvasTextLook& look) {
                const float wide = painter.measure(line, look).x;
                const float edge = centre.x + side * (em * 1.8f + halfWide);
                const float x = std::clamp(side < 0 ? edge - wide : edge, 2.0f, std::max(2.0f, size.x - wide - 2.0f));
                painter.px_text(Vec2{x, centre.y - em * 1.5f + row * em * 1.2f}, line, look);
            };
            label(ref.name.empty() ? ref.id : ref.name, 0.0f, faint);
            label(grounded ? std::format("{:.1f} kN", load / 1000.0f) : std::string("in the air"), 1.0f, {});
            if (!surface.empty() && grounded) label(surface, 2.0f, faint);
        }
    };
    tool_mark(ui, host.named, "veh:top", "top");
    toolui::canvas_view(ui, "top", canvas);
    panel_note(ui, "hint", last >= 0 ? Text("editor.vehicle.topLive"_k) : Text("editor.vehicle.topRest"_k));
}

// ---- curves --------------------------------------------------------------------------------------------------------------

void VehicleSection::declare_curves(toolui::Ui& ui, const VehicleHost& host) {
    VehiclePanelState& s = *host.state;
    const Vehicle& v = *host.vehicle;
    const VehicleRecording* r = host.recording;
    const int last = host.playing && r && r->size() > 0 ? r->size() - 1 : -1;

    std::vector<Vec2> torque = vehicle_torque_curve(v);
    std::vector<Vec2> power;  // kW
    for (std::size_t i = 0; i < torque.size(); ++i) {
        const Vec2 a = torque[i], b = i + 1 < torque.size() ? torque[i + 1] : torque[i];
        const int steps = i + 1 < torque.size() ? 8 : 1;
        for (int k = 0; k < steps; ++k) {
            const float t = static_cast<float>(k) / 8.0f;
            const float rpm = a.x + (b.x - a.x) * t, nm = a.y + (b.y - a.y) * t;
            power.push_back({rpm, nm * rpm_to_omega(rpm) / 1000.0f});
        }
    }
    const float xMax = std::max(v.maxRpm, 1.0f);
    const auto held = [](std::vector<Vec2>& points, float end) {  // the last value holds
        if (!points.empty() && points.back().x < end) points.push_back({end, points.back().y});
    };
    held(torque, xMax);
    held(power, xMax);
    std::optional<double> rpm;
    if (last >= 0) rpm = static_cast<double>(std::round(r->value(last, TelemetryChannel::Rpm)));

    const auto draw = [&](std::size_t i, const char* id, const Text& title, std::vector<Vec2> points, int palette,
                          std::optional<double> marker) {
        ui.keyed(id);
        float peak = 0.0f;
        for (const Vec2& p : points) peak = std::max(peak, p.y);
        panel_note(ui, "title", title, false, true, false);
        if (points.empty() || peak <= 0.0f) {
            panel_note(ui, "none", "editor.vehicle.none"_k);
            ui.close();
            return;
        }
        panel_note(ui, "peak", Text("editor.vehicle.peak"_k, Json{{"value", std::format("{:.2f}", peak)}}));
        Curve& curve = curves_[i];
        curve.set(std::move(points), id, palette);
        toolui::CurveEditorProps props;
        props.name = title;
        props.model = &curve;
        props.view = &curve.view;
        props.fields = false;
        props.takesWheel = false;
        props.playhead = marker;
        props.layout.height = ui.theme().size(toolui::Size::Control) * 5.0f;
        props.layout.shrink = 0.0f;
        tool_mark(ui, host.named, std::string("veh:curve:") + id, "curve");
        toolui::curve_editor(ui, "curve", props);
        ui.close();
    };
    draw(0, "torque", "editor.vehicle.torque"_k, std::move(torque), 0, rpm);
    draw(1, "power", "editor.vehicle.power"_k, std::move(power), 1, rpm);
    std::string gears;
    for (float g : vehicle_gear_ratios(v)) gears += std::format(" {:g}", g);
    panel_note(ui, "gears",
               Text("editor.vehicle.gears"_k, Json{{"gears", gears}, {"final", std::format("{:g}", v.finalDrive)}}));

    if (host.wheels.empty()) return;
    std::size_t at = 0;
    for (std::size_t i = 0; i < host.wheels.size(); ++i)
        if (host.wheels[i].id == s.tyreWheel) at = i;
    std::vector<toolui::DropOption> options;
    options.reserve(host.wheels.size());
    for (const VehicleWheelRef& w : host.wheels)
        options.push_back({w.id, literal_text(w.name.empty() ? w.id : w.name)});
    tool_row(ui, "tyreRow", "editor.vehicle.tyreOf"_k);
    toolui::DropDownProps pick;
    pick.name = "editor.vehicle.tyreOf"_k;
    pick.options = options;
    pick.value = host.wheels[at].id;
    pick.tooltip = "editor.vehicle.tyreOfTip"_k;
    pick.layout = tool_field_layout();
    tool_mark(ui, host.named, "veh:tyre_of", "tyre");
    const std::string node = host.named ? ui.child_id("tyre") : std::string();
    const toolui::DropDownResult picked = toolui::drop_down(ui, "tyre", pick);
    if (picked.open && host.named)
        for (const VehicleWheelRef& w : host.wheels)
            host.named("veh:tyre_of:" + (w.name.empty() ? w.id : w.name), node + ".list/rows/o:" + w.id);
    ui.close();
    if (picked.changed) {
        s.tyreWheel = picked.value;
        ui.invalidate();
    }
    const Wheel* wheel = host.wheels[at].wheel;
    if (!wheel) return;
    const TyreCurve tyre = wheel_tyre_curve(*wheel);
    std::optional<double> along, across;
    if (last >= 0) {
        for (std::size_t i = 0; i < r->wheels().size(); ++i)
            if (r->wheels()[i].id == host.wheels[at].id &&
                r->wheel_value(last, static_cast<int>(i), TelemetryWheelChannel::Grounded) > 0.5f) {
                const auto value = [&](TelemetryWheelChannel c) {
                    return std::fabs(r->wheel_value(last, static_cast<int>(i), c));
                };
                along = std::round(static_cast<double>(value(TelemetryWheelChannel::SlipRatio)) * 100.0) / 100.0;
                across = std::round(static_cast<double>(value(TelemetryWheelChannel::SlipAngle)) * 10.0) / 10.0;
            }
    }
    const auto grip = [&](std::vector<Vec2> points, float least) {
        if (points.empty()) return points;
        if (points.front().x > 0.0f) points.insert(points.begin(), Vec2{0.0f, 0.0f});
        for (Vec2& p : points) p.y *= wheel->tyreGrip;
        held(points, std::max(points.back().x * 1.5f, least));
        return points;
    };
    draw(2, "along", "editor.vehicle.along"_k, grip(tyre.longitudinal, 0.5f), 2, along);
    draw(3, "across", "editor.vehicle.across"_k, grip(tyre.lateral, 20.0f), 2, across);
}

// ---- tuning ---------------------------------------------------------------------------------------------------------------

void VehicleSection::declare_tune(toolui::Ui& ui, const VehicleHost& host) {
    tool_mark(ui, host.named, "veh:tuneHint", "hint");
    panel_note(ui, "hint", host.playing ? Text("editor.vehicle.tunePlay"_k) : Text("editor.vehicle.tuneEdit"_k));
    if (!host.component || !host.tune) return;
    const auto row = [&](const VehicleTuneField& f, float current, bool differs, const std::string& mark,
                         const std::vector<std::string>& ids) {
        std::string label = f.label;
        if (differs) label += " *";
        std::string tip = std::format("{}.{}: {}", f.component, f.field, f.help);
        if (differs) tip += " The wheels of the axle differ: a change sets them all.";
        tool_row(ui, f.field, literal_text(label));
        toolui::NumberFieldProps props;
        props.name = literal_text(label);
        props.value = static_cast<double>(current);
        props.min = static_cast<double>(f.low);
        props.max = static_cast<double>(f.high);
        props.step = static_cast<double>(f.speed);
        props.decimals = f.format[2] - '0';  // "%.2f"
        props.tooltip = literal_text(tip);
        props.layout = tool_field_layout();
        tool_mark(ui, host.named, mark, "value");
        const toolui::NumberFieldResult r = toolui::number_field(ui, "value", props);
        ui.close();
        if (r.changed && std::isfinite(r.value))
            host.tune(ids, f.component, f.field, static_cast<float>(std::clamp(r.value, props.min, props.max)));
        if ((r.committed || r.cancelled) && host.tuneEnd) host.tuneEnd(r.cancelled);
    };
    heading(ui, "chassis", "editor.vehicle.chassis"_k);
    ui.keyed("chassisValues");
    const std::vector<std::string> self{host.id};
    const Json current = host.component(host.id, "Vehicle");
    for (const VehicleTuneField& f : vehicle_tune_fields())
        if (std::string_view(f.component) == "Vehicle")
            row(f, field_number(current, f.field), false, std::string("veh:tune:Vehicle.") + f.field, self);
    ui.close();
    if (!host.layout) return;

    std::map<int, std::vector<std::string>> axles;
    for (std::size_t i = 0; i < host.layout->wheels.size() && i < host.wheels.size(); ++i)
        axles[host.layout->wheels[i].slot.axle].push_back(host.wheels[i].id);
    for (const auto& [axle, ids] : axles) {
        const Text title = axles.size() == 1               ? Text("editor.vehicle.wheels"_k)
                           : axle == axles.begin()->first  ? Text("editor.vehicle.frontWheels"_k)
                           : axle == axles.rbegin()->first ? Text("editor.vehicle.rearWheels"_k)
                                                           : Text("editor.vehicle.axle"_k, Json{{"axle", axle}});
        ui.keyed(std::format("axle{}", axle));
        heading(ui, "title", title);
        std::vector<Json> wheels;
        wheels.reserve(ids.size());
        for (const std::string& id : ids) wheels.push_back(host.component(id, "Wheel"));
        for (const VehicleTuneField& f : vehicle_tune_fields()) {
            if (std::string_view(f.component) != "Wheel") continue;
            const float first = field_number(wheels.front(), f.field);
            bool differs = false;
            for (const Json& c : wheels) differs = differs || field_number(c, f.field) != first;
            row(f, first, differs, std::format("veh:tune:Wheel.{}:{}", f.field, axle), ids);
        }
        ui.close();
    }
}

// ---- the report ----------------------------------------------------------------------------------------------------------

void VehicleSection::declare_report(toolui::Ui& ui, const VehicleHost& host) {
    VehiclePanelState& s = *host.state;
    tool_mark(ui, host.named, "veh:check", "check");
    const bool checking = s.checkingOf == host.id && s.checkingScene == host.worldScene;
    const toolui::Text name =
        checking ? toolui::Text("editor.vehicle.checking"_k) : toolui::Text("editor.vehicle.check"_k);
    if (tool_button(ui, "check", name, "editor.vehicle.checkTip"_k, !checking) && host.check) {
        host.check();
        ui.invalidate();
    }
    if (s.reportOf != host.id || s.reportScene != host.worldScene || !s.report.is_object()) return;
    tool_mark(ui, host.named, "veh:report", "asChecked");
    panel_note(ui, "asChecked", "editor.vehicle.asChecked"_k);
    const auto findings = s.report.find("findings");
    if (findings != s.report.end() && findings->is_array()) {
        if (findings->empty()) panel_note(ui, "nothing", "editor.vehicle.nothing"_k);
        std::size_t i = 0;
        for (const Json& f : *findings) {
            if (!f.is_object() || i >= kListedChanges) break;
            const bool problem = json_text(f, "severity") == "problem";
            ui.keyed(std::format("finding{}", i++));
            panel_note(ui, "message",
                       Text(problem ? "editor.vehicle.problem"_k : "editor.vehicle.note"_k,
                            Json{{"message", json_text(f, "message")}}),
                       problem, true, false);
            const std::string field = json_text(f, "field"), entity = json_text(f, "entity");
            if (!field.empty()) {
                std::string of = entity.empty() || !host.nameOf ? std::string() : host.nameOf(entity);
                if (of.empty()) of = entity;
                panel_note(ui, "of", literal_text(of.empty() ? field : std::format("{}, {}", field, of)));
            }
            ui.close();
        }
    }
    const auto measured = s.report.find("measured");
    if (measured == s.report.end() || !measured->is_object()) return;
    heading(ui, "measured", "editor.vehicle.measured"_k);
    const auto number = [&](const Json& j, const char* key, const char* id, toolui::TextKey text, int decimals) {
        if (const std::optional<double> v = json_number(j, key))
            panel_note(ui, id, Text(text, Json{{"value", std::format("{:.{}f}", *v, decimals)}}));
    };
    number(*measured, "zeroTo100", "zeroTo100", "editor.vehicle.zeroTo100"_k, 1);
    number(*measured, "topSpeedKmh", "topSpeed", "editor.vehicle.topSpeed"_k, 0);
    number(*measured, "gearedTopSpeedKmh", "geared", "editor.vehicle.gearedTopSpeed"_k, 0);
    if (const auto braking = measured->find("braking"); braking != measured->end() && braking->is_object()) {
        const std::optional<double> distance = json_number(*braking, "distance"),
                                    from = json_number(*braking, "fromKmh");
        if (distance && from)
            panel_note(ui, "braking",
                       Text("editor.vehicle.braking"_k, Json{{"distance", std::format("{:.1f}", *distance)},
                                                             {"from", std::format("{:.0f}", *from)}}));
    }
    if (const auto corner = measured->find("cornering"); corner != measured->end() && corner->is_object()) {
        number(*corner, "maxLateralG", "cornering", "editor.vehicle.cornering"_k, 2);
        const std::string balance = json_text(*corner, "balance");
        if (!balance.empty()) panel_note(ui, "balance", Text("editor.vehicle.balance"_k, Json{{"value", balance}}));
    }
}

}  // namespace fa::editor
