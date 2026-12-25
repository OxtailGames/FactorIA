#include "fa/runtime/vehicle_presets.h"

#include <algorithm>
#include <cmath>
#include <set>
#include <utility>

#include "embedded_runtime_data.h"
#include "fa/core/det_math.h"
#include "fa/core/log.h"
#include "fa/core/reflect.h"
#include "fa/scene/components.h"
#include "fa/scene/vehicle.h"
#include "fa/scene/vehicle_math.h"

namespace fa {

double vehicle_tidy(double v) {
    if (v == 0.0 || !std::isfinite(v)) return 0.0;
    const int digit = static_cast<int>(std::floor(det::f64::log10(std::fabs(v)))) - 4;
    const double p = det::f64::pow(10.0, std::abs(digit));
    return digit < 0 ? std::round(v * p) / p : std::round(v / p) * p;
}

namespace {

struct Data {
    std::vector<VehiclePreset> presets, tracked;
    std::vector<VehicleFeel> feels;
    std::vector<BoatPreset> boats, hovercraft;
};

Vec3 vec3_of(const Json& j) {
    FA_ASSERT(j.is_array() && j.size() == 3, "vehicle_presets.json: expected [x, y, z]");
    return {j[0].get<float>(), j[1].get<float>(), j[2].get<float>()};
}

BoatUnit unit_of(const Json& j, const char* name) {
    return {j.value("name", std::string(name)), vec3_of(j.at("at")), j.at("fields")};
}

Data load_data() {
    Data out;
    for (const auto& file : fa_runtime_data::files()) {
        if (file.path != "vehicle_presets.json") continue;
        auto parsed = parse_json(file.data, "vehicle_presets.json");
        FA_ASSERT(parsed.ok(), "engine/runtime/data/vehicle_presets.json is not valid JSON");
        const Json& root = parsed.value();
        for (const auto& [list, into] : {std::pair{"presets", &out.presets}, std::pair{"tracked", &out.tracked}})
            for (const Json& p : root.at(list)) {
                VehiclePreset v;
                v.name = p.at("name").get<std::string>();
                v.doc = p.at("doc").get<std::string>();
                const Json& n = p.at("nominal");
                v.size = vec3_of(n.at("size"));
                v.clearance = n.at("clearance").get<float>();
                v.wheelRadius = n.at("wheelRadius").get<float>();
                v.wheelWidth = n.at("wheelWidth").get<float>();
                v.rearWheelWidth = n.value("rearWheelWidth", v.wheelWidth);
                v.track = n.at("track").get<float>();
                v.axles = n.at("axles").get<std::vector<float>>();
                v.mass = n.at("mass").get<float>();
                v.comHeight = n.at("comHeight").get<float>();
                v.frontWeight = n.at("frontWeight").get<float>();
                v.hitchHeight = n.value("hitchHeight", 0.0f);
                for (const Json& b : n.at("boxes"))
                    v.boxes.push_back(
                        {b.at("name").get<std::string>(), vec3_of(b.at("size")), vec3_of(b.at("centre"))});
                v.fields = p.at("fields");
                if (p.contains("tracks")) v.tracks = p.at("tracks");
                into->push_back(std::move(v));
            }
        for (const Json& f : root.at("feels"))
            out.feels.push_back(
                {f.at("name").get<std::string>(), f.at("doc").get<std::string>(), f.at("scale"), f.at("set")});
        for (const auto& [list, into] : {std::pair{"boats", &out.boats}, std::pair{"hovercraft", &out.hovercraft}})
            for (const Json& p : root.at(list)) {
                BoatPreset b;
                b.name = p.at("name").get<std::string>();
                b.doc = p.at("doc").get<std::string>();
                b.size = vec3_of(p.at("size"));
                b.mass = p.at("mass").get<float>();
                b.draft = p.at("draft").get<float>();
                b.comHeight = p.at("comHeight").get<float>();
                for (const Json& point : p.at("points")) b.points.push_back(vec3_of(point));
                b.buoyancy = p.at("buoyancy");
                for (const Json& u : p.at("propellers")) b.propellers.push_back(unit_of(u, "propeller"));
                if (p.contains("sail")) b.sails.push_back(unit_of(p.at("sail"), "sail"));
                for (const Json& part : p.at("parts"))
                    b.parts.push_back(
                        {part.at("name").get<std::string>(), vec3_of(part.at("size")), vec3_of(part.at("centre"))});
                if (p.contains("cushion")) b.cushion = p.at("cushion");
                into->push_back(std::move(b));
            }
    }
    return out;
}

const Data& data() {
    static const Data d = load_data();
    return d;
}

const FieldInfo* field_of(const TypeInfo& type, std::string_view name) {
    for (const FieldInfo& f : type.fields)
        if (f.name == name) return &f;
    return nullptr;
}

// The component's default of every field in `names`, then the preset's own values.
Json base_fields(const TypeInfo& type, const std::set<std::string>& names, const Json& own, const Json* extra) {
    Json out = Json::object();
    DefaultObject defaults(type);
    for (const std::string& name : names) {
        const FieldInfo* f = field_of(type, name);
        if (!f || f->readOnly) continue;
        if (extra && extra->contains(name))
            out[name] = extra->at(name);
        else if (own.contains(name))
            out[name] = own.at(name);
        else
            out[name] = field_to_json(*f, defaults.get());
    }
    return out;
}

void set_number(const TypeInfo& type, Json& fields, const std::string& name, double value) {
    const FieldInfo* f = field_of(type, name);
    if (!f || !fields.contains(name)) return;
    if (f->minValue != f->maxValue) value = std::clamp(value, double(f->minValue), double(f->maxValue));
    fields[name] = vehicle_tidy(value);
}

void times(const TypeInfo& type, Json& fields, const std::string& name, double factor) {
    if (fields.contains(name) && fields[name].is_number())
        set_number(type, fields, name, fields[name].get<double>() * factor);
}

}  // namespace

const std::vector<BoatPreset>& boat_presets() { return data().boats; }

const std::vector<BoatPreset>& hover_presets() { return data().hovercraft; }

const BoatPreset* find_boat_preset(std::string_view name) {
    for (const auto* list : {&boat_presets(), &hover_presets()})
        for (const BoatPreset& p : *list)
            if (p.name == name) return &p;
    return nullptr;
}

std::vector<std::string> boat_preset_names() {
    std::vector<std::string> out;
    for (const auto* list : {&boat_presets(), &hover_presets()})
        for (const BoatPreset& p : *list) out.push_back(p.name);
    return out;
}

const std::vector<VehiclePreset>& vehicle_presets() { return data().presets; }

const std::vector<VehicleFeel>& vehicle_feels() { return data().feels; }

const std::vector<VehiclePreset>& tracked_presets() { return data().tracked; }

const VehiclePreset* find_vehicle_preset(std::string_view name) {
    for (const auto* list : {&vehicle_presets(), &tracked_presets()})
        for (const VehiclePreset& p : *list)
            if (p.name == name) return &p;
    return nullptr;
}

const VehicleFeel* find_vehicle_feel(std::string_view name) {
    for (const VehicleFeel& f : vehicle_feels())
        if (f.name == name) return &f;
    return nullptr;
}

std::vector<std::string> vehicle_preset_names() {
    std::vector<std::string> out;
    for (const auto* list : {&vehicle_presets(), &tracked_presets()})
        for (const VehiclePreset& p : *list) out.push_back(p.name);
    return out;
}

std::vector<std::string> vehicle_feel_names() {
    std::vector<std::string> out;
    for (const VehicleFeel& f : vehicle_feels()) out.push_back(f.name);
    return out;
}

VehicleTuning vehicle_tuning(const VehiclePreset& preset, const VehicleFeel& feel, double massRatio,
                             double radiusRatio) {
    ensure_builtin_components();
    const TypeInfo* vehicle = TypeRegistry::global().of<Vehicle>();
    const TypeInfo* wheel = TypeRegistry::global().of<Wheel>();
    VehicleTuning out{Json::object(), Json::object(), Json::object()};
    if (!vehicle || !wheel) return out;  // a build without 3D physics
    if (!(massRatio > 0.0) || !std::isfinite(massRatio)) massRatio = 1.0;
    if (!(radiusRatio > 0.0) || !std::isfinite(radiusRatio)) radiusRatio = 1.0;

    std::set<std::string> vehicleNames, wheelNames;
    for (const auto* list : {&vehicle_presets(), &tracked_presets()})
        for (const VehiclePreset& p : *list) {
            for (const auto& [key, value] : p.fields.at("Vehicle").items()) vehicleNames.insert(key);
            for (const char* part : {"Wheel", "frontWheel", "rearWheel"})
                for (const auto& [key, value] : p.fields.at(part).items()) wheelNames.insert(key);
        }
    for (const VehicleFeel& f : vehicle_feels())
        for (const auto& [key, value] : f.set.at("Vehicle").items()) vehicleNames.insert(key);

    out.vehicle = base_fields(*vehicle, vehicleNames, preset.fields.at("Vehicle"), nullptr);
    out.front = base_fields(*wheel, wheelNames, preset.fields.at("Wheel"), &preset.fields.at("frontWheel"));
    out.rear = base_fields(*wheel, wheelNames, preset.fields.at("Wheel"), &preset.fields.at("rearWheel"));

    const double torque = massRatio * radiusRatio;
    for (const char* name : {"engineInertia", "engineBraking", "clutchTorque", "frontDiffPreload", "rearDiffPreload"})
        times(*vehicle, out.vehicle, name, torque);
    for (const char* name : {"dragArea", "downforceArea"})
        times(*vehicle, out.vehicle, name, det::f64::pow(massRatio, 2.0 / 3.0));
    if (out.vehicle.contains("torqueCurve") && out.vehicle["torqueCurve"].is_array())
        for (Json& point : out.vehicle["torqueCurve"])
            if (point.is_array() && point.size() == 2) point[1] = vehicle_tidy(point[1].get<double>() * torque);
    for (const auto& [key, factor] : feel.scale.at("Vehicle").items())
        times(*vehicle, out.vehicle, key, factor.get<double>());
    for (const auto& [key, value] : feel.set.at("Vehicle").items())
        set_number(*vehicle, out.vehicle, key, value.get<double>());
    if (out.vehicle.contains("highSpeedSteerAngle") && out.vehicle.contains("maxSteerAngle"))
        set_number(
            *vehicle, out.vehicle, "highSpeedSteerAngle",
            std::min(out.vehicle["highSpeedSteerAngle"].get<double>(), out.vehicle["maxSteerAngle"].get<double>()));

    for (Json* w : {&out.front, &out.rear}) {
        for (const char* name : {"brakeTorque", "handbrakeTorque"}) times(*wheel, *w, name, torque);
        times(*wheel, *w, "antiRoll", massRatio);
        times(*wheel, *w, "inertia", torque * radiusRatio);
        for (const auto& [key, factor] : feel.scale.at("Wheel").items()) times(*wheel, *w, key, factor.get<double>());
        // A small vehicle keeps the spring's sag (it follows the frequency alone), so its travel cannot shrink with it.
        const double frequency = w->value("suspensionFrequency", 1.6);
        const double tau = 6.283185307179586;
        const double sag = kVehicleGravity / (tau * frequency * tau * frequency);
        const double stop = w->value("bumpStop", 0.04) * std::min(radiusRatio, 1.5);
        const double travel = std::max(w->value("suspensionTravel", 0.18) * radiusRatio, sag * 1.3 + stop);
        set_number(*wheel, *w, "bumpStop", stop);
        set_number(*wheel, *w, "suspensionTravel", travel);
    }
    return out;
}

}  // namespace fa
