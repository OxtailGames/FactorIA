#include "vehicle_panel_model.h"

#include <algorithm>
#include <cmath>

namespace fa::editor {

namespace {

template <typename Value>
std::vector<float> thinned(const VehicleRecording& recording, int points, float seconds, Value value) {
    std::vector<float> out;
    const std::size_t size = static_cast<std::size_t>(std::max(recording.size(), 0));
    if (size == 0 || points < 1) return out;
    std::size_t first = 0;
    if (seconds > 0.0f && recording.step() > 0.0f) {
        const float wanted = std::ceil(seconds / recording.step());
        if (wanted < static_cast<float>(size)) first = size - static_cast<std::size_t>(wanted);
    }
    const std::size_t count = size - first;
    const std::size_t n = std::min(count, static_cast<std::size_t>(points));
    out.reserve(n);
    for (std::size_t i = 0; i < n; ++i) {
        const std::size_t a = first + i * count / n, b = first + (i + 1) * count / n;
        float best = value(a);
        for (std::size_t k = a + 1; k < b; ++k) {
            const float v = value(k);
            if (std::fabs(v) > std::fabs(best)) best = v;
        }
        out.push_back(best);
    }
    return out;
}

}  // namespace

std::vector<float> vehicle_series(const VehicleRecording& recording, TelemetryChannel channel, int points,
                                  float seconds) {
    return thinned(recording, points, seconds,
                   [&](std::size_t i) { return recording.value(static_cast<int>(i), channel); });
}

std::vector<float> vehicle_wheel_series(const VehicleRecording& recording, std::size_t wheel,
                                        TelemetryWheelChannel channel, int points, float seconds) {
    if (wheel >= recording.wheels().size()) return {};
    return thinned(recording, points, seconds, [&](std::size_t i) {
        return recording.wheel_value(static_cast<int>(i), static_cast<int>(wheel), channel);
    });
}

GraphRange graph_range(const std::vector<std::vector<float>>& series, float least) {
    float low = 0.0f, high = 0.0f;
    for (const std::vector<float>& s : series)
        for (const float v : s) {
            if (!std::isfinite(v)) continue;
            low = std::min(low, v);
            high = std::max(high, v);
        }
    if (high - low < least) high = low + least;
    return {low, high};
}

VehicleTopView vehicle_top_view(const VehicleLayout& layout, float width, float height) {
    float left = 0.0f, right = 0.0f, front = 0.0f, back = 0.0f;
    bool first = true;
    for (const VehicleWheelLayout& w : layout.wheels) {
        left = first ? w.centre.x : std::min(left, w.centre.x);
        right = first ? w.centre.x : std::max(right, w.centre.x);
        front = first ? w.centre.z : std::min(front, w.centre.z);
        back = first ? w.centre.z : std::max(back, w.centre.z);
        first = false;
    }
    // Room round the outer wheels for their circles.
    const float across = std::max(right - left, 0.5f) * 1.8f;
    const float along = std::max(back - front, 0.5f) * 1.5f;
    VehicleTopView view;
    view.scale = std::max(1.0f, std::min(width / across, height / along));
    view.left = 0.5f * width - 0.5f * (left + right) * view.scale;
    view.top = 0.5f * height - 0.5f * (front + back) * view.scale;
    return view;
}

float tyre_peak(const TyreCurve& curve, float grip) {
    float peak = 0.0f;
    for (const Vec2& p : curve.longitudinal) peak = std::max(peak, p.y);
    for (const Vec2& p : curve.lateral) peak = std::max(peak, p.y);
    return peak * std::max(grip, 0.0f);
}

Vec2 grip_used(float longitudinal, float lateral, float load, float peak) {
    const float most = load * peak;
    if (!(most > 1.0f) || !std::isfinite(longitudinal) || !std::isfinite(lateral)) return {};
    Vec2 used{lateral / most, longitudinal / most};
    const float size = std::sqrt(used.x * used.x + used.y * used.y);
    if (size > 1.5f) used = {used.x * 1.5f / size, used.y * 1.5f / size};  // a jolt does not leave the view
    return used;
}

const std::vector<VehicleTuneField>& vehicle_tune_fields() {
    static const std::vector<VehicleTuneField> fields = {
        {"Vehicle", "finalDrive", "Final drive", 0.01f, 0.5f, 12.0f, "%.2f",
         "Higher: faster off the line and a lower top speed."},
        {"Vehicle", "maxRpm", "Limiter (rpm)", 20.0f, 1000.0f, 20000.0f, "%.0f", "No torque at or above it."},
        {"Vehicle", "shiftUpRpm", "Shift up (rpm)", 20.0f, 500.0f, 20000.0f, "%.0f", "Automatic gearbox only."},
        {"Vehicle", "shiftDownRpm", "Shift down (rpm)", 20.0f, 0.0f, 20000.0f, "%.0f", "Automatic gearbox only."},
        {"Vehicle", "maxSteerAngle", "Steering lock (deg)", 0.2f, 0.0f, 70.0f, "%.1f", "At a standstill."},
        {"Vehicle", "highSpeedSteerAngle", "Lock at speed (deg)", 0.2f, 0.0f, 70.0f, "%.1f",
         "Reached at Vehicle.steerFadeSpeed."},
        {"Vehicle", "dragArea", "Drag area (m2)", 0.01f, 0.0f, 10.0f, "%.2f", "Air resistance: it sets the top speed."},
        {"Wheel", "suspensionFrequency", "Spring (Hz)", 0.02f, 0.5f, 8.0f, "%.2f", "Higher is stiffer."},
        {"Wheel", "suspensionTravel", "Travel (m)", 0.002f, 0.02f, 1.0f, "%.3f",
         "From fully extended to fully compressed."},
        {"Wheel", "bumpDamping", "Bump damping", 0.005f, 0.0f, 2.0f, "%.2f", "While the spring is compressed."},
        {"Wheel", "reboundDamping", "Rebound damping", 0.005f, 0.0f, 2.0f, "%.2f", "While the spring extends."},
        {"Wheel", "antiRoll", "Anti-roll (N)", 100.0f, 0.0f, 200000.0f, "%.0f", "Against leaning in a turn."},
        {"Wheel", "tyreGrip", "Grip", 0.005f, 0.05f, 4.0f, "%.2f", "Times the friction of the tyre."},
        {"Wheel", "brakeTorque", "Brake torque (Nm)", 10.0f, 0.0f, 50000.0f, "%.0f", "At the full pedal."},
    };
    return fields;
}

void VehicleEdits::set(const std::string& id, const std::string& component, const std::string& field,
                       const Json& value) {
    for (Field& f : fields_)
        if (f.id == id && f.component == component && f.field == field) {
            f.value = value;
            return;
        }
    fields_.push_back({id, component, field, value});
}

const Json* VehicleEdits::value(const std::string& id, const std::string& component, const std::string& field) const {
    for (const Field& f : fields_)
        if (f.id == id && f.component == component && f.field == field) return &f.value;
    return nullptr;
}

std::vector<Json> VehicleEdits::calls() const {
    std::vector<Json> out;
    for (const Field& f : fields_) {
        Json* call = nullptr;
        for (Json& c : out)
            if (c["id"] == f.id && c["component"] == f.component) call = &c;
        if (!call) {
            out.push_back(Json::object({{"id", f.id}, {"component", f.component}, {"fields", Json::object()}}));
            call = &out.back();
        }
        (*call)["fields"][f.field] = f.value;
    }
    return out;
}

}  // namespace fa::editor
