// What the Vehicle section computes (vehicle_section.cpp declares it, docs/editor/EDITOR_PANELS_WORLD.md, "Vehicle section"): the series of its graphs,
// the view of the wheels from above, the fields it tunes and the changes made while the game runs. No window here.
#pragma once

#include <cstddef>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/runtime/vehicle_telemetry.h"

namespace fa::editor {

// The values of a recording for a graph: the samples of its last `seconds` (0 = all of them), thinned to at most `points`.
// Each point is the value furthest from zero of its stretch, so a spike is not lost.
std::vector<float> vehicle_series(const VehicleRecording& recording, TelemetryChannel channel, int points,
                                  float seconds);
std::vector<float> vehicle_wheel_series(const VehicleRecording& recording, std::size_t wheel,
                                        TelemetryWheelChannel channel, int points, float seconds);

// The vertical range of a graph: it holds zero and every value, and is at least `least` tall.
struct GraphRange {
    float low = 0.0f;
    float high = 1.0f;
};
GraphRange graph_range(const std::vector<std::vector<float>>& series, float least);

// The view from above: forwards is up. Pixels are measured from the top left of a box of width x height.
struct VehicleTopView {
    float scale = 1.0f;  // pixels per metre
    float left = 0.0f;   // pixel of x = 0 of the chassis
    float top = 0.0f;    // pixel of z = 0
    Vec2 at(Vec3 local) const { return {left + local.x * scale, top + local.z * scale}; }
};
VehicleTopView vehicle_top_view(const VehicleLayout& layout, float width, float height);

// The most friction a tyre's two curves reach, times `grip` (Wheel.tyreGrip times the surface's).
float tyre_peak(const TyreCurve& curve, float grip);
// The share of its grip a wheel is using: x to the right, y forwards, length 1 = all of it. Zero without load.
Vec2 grip_used(float longitudinal, float lateral, float load, float peak);

// A field the Tune fold edits, on the Vehicle or on every Wheel of an axle.
struct VehicleTuneField {
    const char* component;  // "Vehicle" or "Wheel"
    const char* field;
    const char* label;
    float speed;  // of the drag, units per pixel
    float low;
    float high;
    const char* format;
    const char* help;
};
const std::vector<VehicleTuneField>& vehicle_tune_fields();

// The changes made in the panel while the game runs, to write to the scene after Stop. The last value of a field wins.
class VehicleEdits {
public:
    void set(const std::string& id, const std::string& component, const std::string& field, const Json& value);
    bool empty() const { return fields_.empty(); }
    std::size_t count() const { return fields_.size(); }
    const Json* value(const std::string& id, const std::string& component, const std::string& field) const;
    // The arguments of the scene.set_component calls that write them: one per entity and component, in the order first set.
    std::vector<Json> calls() const;
    void clear() { fields_.clear(); }
    struct Field {
        std::string id, component, field;
        Json value;
    };
    // In the order first set.
    const std::vector<Field>& fields() const { return fields_; }

private:
    std::vector<Field> fields_;
};

}  // namespace fa::editor
