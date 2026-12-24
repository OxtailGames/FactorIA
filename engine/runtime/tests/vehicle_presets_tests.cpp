// The vehicle presets (engine/runtime/data/vehicle_presets.json). vehicle_tuning skips a field it does not know without a
// word, so every name the data uses is checked here against the components.
#include <doctest.h>

#include <string>

#include "fa/core/reflect.h"
#include "fa/runtime/vehicle_presets.h"
#include "fa/scene/components.h"
#include "fa/scene/vehicle.h"

using namespace fa;

TEST_CASE("vehicle presets: every field a preset or a feel names exists on its component and can be written") {
    ensure_builtin_components();
    const TypeInfo* vehicle = TypeRegistry::global().of<Vehicle>();
    const TypeInfo* wheel = TypeRegistry::global().of<Wheel>();
    REQUIRE(vehicle);
    REQUIRE(wheel);

    auto check = [](const TypeInfo& type, const Json& fields, bool factors) {
        for (const auto& [key, value] : fields.items()) {
            CAPTURE(type.name);
            CAPTURE(key);
            const FieldInfo* found = nullptr;
            for (const FieldInfo& f : type.fields)
                if (f.name == key) found = &f;
            REQUIRE(found);
            CHECK_FALSE(found->readOnly);
            if (factors) {  // a feel multiplies a number
                CHECK((found->kind == FieldKind::Float || found->kind == FieldKind::Int));
                CHECK(value.is_number());
            }
        }
    };
    REQUIRE_FALSE(vehicle_presets().empty());
    for (const VehiclePreset& preset : vehicle_presets()) {
        CAPTURE(preset.name);
        CHECK(preset.fields.size() == 4);
        check(*vehicle, preset.fields.at("Vehicle"), false);
        for (const char* part : {"Wheel", "frontWheel", "rearWheel"}) check(*wheel, preset.fields.at(part), false);
    }
    for (const VehicleFeel& feel : vehicle_feels()) {
        CAPTURE(feel.name);
        CHECK(feel.scale.size() == 2);
        check(*vehicle, feel.scale.at("Vehicle"), true);
        check(*wheel, feel.scale.at("Wheel"), true);
        // Every feel says every driving aid, so choosing a feel never leaves one from the feel before.
        check(*vehicle, feel.set.at("Vehicle"), false);
        CHECK(feel.set.at("Vehicle").size() == 7);
    }
}
