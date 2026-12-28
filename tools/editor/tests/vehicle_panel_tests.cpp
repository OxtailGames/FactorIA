// The model of the Vehicle section (vehicle_panel_model.h): graph series and ranges, the view from above, the grip in use,
// the tuned fields against the component's own ranges and the changes kept while the game runs. No window or ImGui.
#include <cmath>
#include <limits>
#include <string>
#include <vector>

#include "doctest.h"
#include "fa/core/reflect.h"
#include "fa/scene/components.h"
#include "fa/scene/vehicle.h"
#include "fa/scene/world.h"
#include "vehicle_panel_model.h"

using namespace fa;
using namespace fa::editor;

namespace {

// A recording of `samples` steps of a car whose throttle is the step's number / 1000.
VehicleRecording recorded(int samples) {
    World world;
    const Entity car = world.create("car", "car");
    world.add<Vehicle>(car);
    const Entity wheel = world.create("wheel", "wheel");
    world.add<Wheel>(wheel);
    VehicleRecording recording({{wheel, "wheel", {}}}, 600, 1.0f / 60.0f);
    for (int i = 0; i < samples; ++i) {
        world.get<Vehicle>(car)->throttle = static_cast<float>(i) / 1000.0f;
        world.get<Wheel>(wheel)->load = static_cast<float>(1000 + i);
        recording.sample(world, {}, car, 1.0f / 60.0f);
    }
    return recording;
}

}  // namespace

TEST_CASE("vehicle panel: a graph shows the last seconds, thinned without losing the newest or a spike") {
    const VehicleRecording recording = recorded(300);
    const std::vector<float> all = vehicle_series(recording, TelemetryChannel::Throttle, 1000, 0.0f);
    REQUIRE(all.size() == 300);
    CHECK(all.front() == 0.0f);
    CHECK(all.back() == doctest::Approx(0.299f));
    const std::vector<float> last = vehicle_series(recording, TelemetryChannel::Throttle, 1000, 1.0f);
    CHECK(last.size() >= 60);
    CHECK(last.size() <= 61);
    CHECK(last.back() == doctest::Approx(0.299f));
    const std::vector<float> few = vehicle_series(recording, TelemetryChannel::Throttle, 10, 0.0f);
    REQUIRE(few.size() == 10);
    CHECK(few.back() == doctest::Approx(0.299f));  // the largest of the last stretch
    const std::vector<float> load = vehicle_wheel_series(recording, 0, TelemetryWheelChannel::Load, 1000, 0.0f);
    REQUIRE(load.size() == 300);
    CHECK(load.back() == 1299.0f);
    CHECK(vehicle_wheel_series(recording, 1, TelemetryWheelChannel::Load, 1000, 0.0f).empty());
    CHECK(vehicle_series(recorded(0), TelemetryChannel::Speed, 100, 0.0f).empty());
}

TEST_CASE("vehicle panel: a graph's range holds zero and every value") {
    const GraphRange small = graph_range({{0.1f, 0.2f}}, 1.0f);
    CHECK(small.low == 0.0f);
    CHECK(small.high == 1.0f);
    const GraphRange both = graph_range({{-3.0f, 1.0f}, {std::numeric_limits<float>::quiet_NaN(), 5.0f}}, 1.0f);
    CHECK(both.low == -3.0f);
    CHECK(both.high == 5.0f);
}

TEST_CASE("vehicle panel: the view from above keeps every wheel inside, forwards up") {
    VehicleLayout layout;
    for (const float x : {-0.8f, 0.8f})
        for (const float z : {-1.3f, 1.2f}) {
            VehicleWheelLayout w;
            w.centre = {x, 0.0f, z};
            layout.wheels.push_back(w);
        }
    const VehicleTopView view = vehicle_top_view(layout, 400.0f, 300.0f);
    for (const VehicleWheelLayout& w : layout.wheels) {
        const Vec2 p = view.at(w.centre);
        CHECK(p.x > 0.0f);
        CHECK(p.x < 400.0f);
        CHECK(p.y > 0.0f);
        CHECK(p.y < 300.0f);
    }
    CHECK(view.at({0, 0, -1.3f}).y < view.at({0, 0, 1.2f}).y);
}

TEST_CASE("vehicle panel: the grip in use is the tyre's force against the peak of its curve") {
    TyreCurve curve;
    curve.longitudinal = {{0.1f, 1.0f}, {1.0f, 0.8f}};
    curve.lateral = {{8.0f, 1.2f}};
    CHECK(tyre_peak(curve, 1.0f) == doctest::Approx(1.2f));
    CHECK(tyre_peak(curve, 0.5f) == doctest::Approx(0.6f));
    const Vec2 half = grip_used(0.0f, 600.0f, 1000.0f, 1.2f);
    CHECK(half.x == doctest::Approx(0.5f));
    CHECK(half.y == 0.0f);
    CHECK(grip_used(1200.0f, 0.0f, 1000.0f, 1.2f).y == doctest::Approx(1.0f));
    CHECK(grip_used(9000.0f, 0.0f, 1000.0f, 1.2f).y == doctest::Approx(1.5f));  // capped
    CHECK(grip_used(100.0f, 100.0f, 0.0f, 1.2f).x == 0.0f);                     // in the air
}

TEST_CASE("vehicle panel: every tuned field is a number of the component, within its range") {
    ensure_builtin_components();
    for (const VehicleTuneField& f : vehicle_tune_fields()) {
        CAPTURE(f.field);
        const TypeInfo* type = TypeRegistry::global().find(f.component);
        REQUIRE(type);
        const FieldInfo* field = type->field(f.field);
        REQUIRE(field);
        CHECK(f.low < f.high);
        if (field->minValue < field->maxValue) {
            CHECK(f.low >= field->minValue);
            CHECK(f.high <= field->maxValue);
        }
    }
}

TEST_CASE("vehicle panel: the last value of a field wins and each entity gets one call per component") {
    VehicleEdits edits;
    CHECK(edits.empty());
    edits.set("car", "Vehicle", "finalDrive", 4.0f);
    edits.set("fl", "Wheel", "tyreGrip", 1.1f);
    edits.set("car", "Vehicle", "maxRpm", 7000.0f);
    edits.set("car", "Vehicle", "finalDrive", 4.5f);
    CHECK(edits.count() == 3);
    REQUIRE(edits.value("car", "Vehicle", "finalDrive"));
    CHECK(edits.value("car", "Vehicle", "finalDrive")->get<float>() == 4.5f);
    CHECK_FALSE(edits.value("car", "Vehicle", "dragArea"));
    const std::vector<Json> calls = edits.calls();
    REQUIRE(calls.size() == 2);
    CHECK(calls[0]["id"] == "car");
    CHECK(calls[0]["fields"].size() == 2);
    CHECK(calls[1]["component"] == "Wheel");
    edits.clear();
    CHECK(edits.empty());
}
