#include "fa/scene/gltf_file.h"

#include <cmath>
#include <format>

#include "fa/core/json.h"

namespace fa {
namespace {

// `value` clamped to lo..hi; NaN gives `fallback`. A clamp is reported once.
float clamp_reported(float value, float lo, float hi, float fallback, const char* name, const std::string& what,
                     std::vector<std::string>& warnings) {
    if (std::isnan(value)) {
        warnings.push_back(std::format("{}: {} is not a number, {} is used", what, name, fallback));
        return fallback;
    }
    if (value < lo || value > hi) {
        const float to = value < lo ? lo : hi;
        warnings.push_back(std::format("{}: {} {} is outside {}..{}, clamped to {}", what, name, value, lo, hi, to));
        return to;
    }
    return value;
}

// The JSON of an `extras` block, null when there is none or it is not valid.
Json extras_of(const cgltf_data* data, const cgltf_extras& extras) {
    if (!data || extras.start_offset == extras.end_offset) return Json();
    cgltf_size size = 0;
    if (cgltf_copy_extras_json(data, &extras, nullptr, &size) != cgltf_result_success || size == 0) return Json();
    std::string text(size, '\0');
    if (cgltf_copy_extras_json(data, &extras, text.data(), &size) != cgltf_result_success) return Json();
    Json out = parse_json_lenient(text);
    return out.is_discarded() ? Json() : out;
}

// One number of the hair block, clamped to lo..hi with a report; a missing key or a non-number keeps `current`.
float hair_number(const Json& h, const char* key, float lo, float hi, float current, const std::string& what,
                  std::vector<std::string>& warnings) {
    if (!h.contains(key) || !h[key].is_number()) return current;
    const double d = h[key].get<double>();
    // A JSON number is a double: a value beyond float range is clamped like any other value outside lo..hi.
    const float v = d > 1e30 ? 1e30f : (d < -1e30 ? -1e30f : float(d));
    return clamp_reported(v, lo, hi, current, (std::string("factoriaHair.") + key).c_str(), what, warnings);
}

void read_hair(const Json& extras, const std::string& what, MaterialLayers& out, std::vector<std::string>& warnings) {
    if (!extras.is_object() || !extras.contains("factoriaHair") || !extras["factoriaHair"].is_object()) return;
    const Json& h = extras["factoriaHair"];
    out.hair = hair_number(h, "strength", 0.0f, 1.0f, out.hair, what, warnings);
    out.hairShift = hair_number(h, "shift", -1.0f, 1.0f, out.hairShift, what, warnings);
    out.hairSecondaryShift = hair_number(h, "secondaryShift", -1.0f, 1.0f, out.hairSecondaryShift, what, warnings);
    out.hairWrap = hair_number(h, "wrap", 0.0f, 1.0f, out.hairWrap, what, warnings);
    if (h.contains("secondaryColor") && h["secondaryColor"].is_array() && h["secondaryColor"].size() >= 3) {
        for (std::size_t i = 0; i < 3; ++i) {
            const Json& c = h["secondaryColor"][i];
            if (!c.is_number()) continue;
            const double d = c.get<double>();
            const float v = d > 1e30 ? 1e30f : (d < -1e30 ? -1e30f : float(d));
            out.hairSecondaryColor[i] =
                clamp_reported(v, 0.0f, 4.0f, 1.0f, "factoriaHair.secondaryColor", what, warnings);
        }
    }
    if (h.contains("flowMap") && h["flowMap"].is_boolean()) out.hairFlowMap = h["flowMap"].get<bool>();
}

// The leaf block (M111.2): {"factoriaLeaf": {"transmission", "color": [r, g, b], "falloff"}}, clamped like the hair with a report.
void read_leaf(const Json& extras, const std::string& what, MaterialLayers& out, std::vector<std::string>& warnings) {
    if (!extras.is_object() || !extras.contains("factoriaLeaf") || !extras["factoriaLeaf"].is_object()) return;
    const Json& h = extras["factoriaLeaf"];
    auto number = [&](const char* key, float lo, float hi, float current) {
        if (!h.contains(key) || !h[key].is_number()) return current;
        const double d = h[key].get<double>();
        const float v = d > 1e30 ? 1e30f : (d < -1e30 ? -1e30f : float(d));
        return clamp_reported(v, lo, hi, current, (std::string("factoriaLeaf.") + key).c_str(), what, warnings);
    };
    out.leafTransmission = number("transmission", 0.0f, 1.0f, out.leafTransmission);
    out.leafBacklightFalloff = number("falloff", 0.0f, 16.0f, out.leafBacklightFalloff);
    if (h.contains("color") && h["color"].is_array() && h["color"].size() >= 3) {
        for (std::size_t i = 0; i < 3; ++i) {
            const Json& c = h["color"][i];
            if (!c.is_number()) continue;
            const double d = c.get<double>();
            const float v = d > 1e30 ? 1e30f : (d < -1e30 ? -1e30f : float(d));
            out.leafTransmissionColor[i] = clamp_reported(v, 0.0f, 4.0f, 1.0f, "factoriaLeaf.color", what, warnings);
        }
    }
}

}  // namespace

void read_material_layers(const cgltf_material& m, const std::string& what, MaterialLayers& out,
                          std::vector<std::string>& warnings, const cgltf_data* data) {
    out = MaterialLayers{};
    if (m.has_clearcoat) {
        out.clearcoat =
            clamp_reported(m.clearcoat.clearcoat_factor, 0.0f, 1.0f, 0.0f, "clearcoatFactor", what, warnings);
        out.clearcoatRoughness = clamp_reported(m.clearcoat.clearcoat_roughness_factor, 0.0f, 1.0f, 0.0f,
                                                "clearcoatRoughnessFactor", what, warnings);
    }
    if (m.has_sheen) {
        for (int i = 0; i < 3; ++i)
            out.sheenColor[std::size_t(i)] =
                clamp_reported(m.sheen.sheen_color_factor[i], 0.0f, 1.0f, 0.0f, "sheenColorFactor", what, warnings);
        out.sheenRoughness =
            clamp_reported(m.sheen.sheen_roughness_factor, 0.0f, 1.0f, 0.0f, "sheenRoughnessFactor", what, warnings);
    }
    if (m.has_anisotropy) {
        out.anisotropy =
            clamp_reported(m.anisotropy.anisotropy_strength, -1.0f, 1.0f, 0.0f, "anisotropyStrength", what, warnings);
        out.anisotropyRotation = std::isfinite(m.anisotropy.anisotropy_rotation)
                                     ? std::fmod(m.anisotropy.anisotropy_rotation, 6.2831853f)
                                     : 0.0f;
    }
    if (m.has_specular) {
        out.specular = clamp_reported(m.specular.specular_factor, 0.0f, 1.0f, 1.0f, "specularFactor", what, warnings);
        for (int i = 0; i < 3; ++i)
            out.specularColor[std::size_t(i)] = clamp_reported(m.specular.specular_color_factor[i], 0.0f, 16.0f, 1.0f,
                                                               "specularColorFactor", what, warnings);
    }
    if (m.has_transmission)
        out.transmission =
            clamp_reported(m.transmission.transmission_factor, 0.0f, 1.0f, 0.0f, "transmissionFactor", what, warnings);
    if (m.has_volume) {
        out.thickness =
            clamp_reported(m.volume.thickness_factor, 0.0f, 1000.0f, 0.0f, "thicknessFactor", what, warnings);
        for (int i = 0; i < 3; ++i)
            out.attenuationColor[std::size_t(i)] =
                clamp_reported(m.volume.attenuation_color[i], 0.0f, 1.0f, 1.0f, "attenuationColor", what, warnings);
        // glTF's default is infinity (no tint); cgltf reads an absent value as FLT_MAX. The engine's is 0. A value of 0 or less in the file
        // means no tint too.
        const float d = m.volume.attenuation_distance;
        out.attenuationDistance = (std::isnan(d) || std::isinf(d) || d >= 1e30f || d <= 0.0f)
                                      ? 0.0f
                                      : clamp_reported(d, 0.0f, 100000.0f, 0.0f, "attenuationDistance", what, warnings);
    }
    if (m.has_ior) out.ior = clamp_reported(m.ior.ior, 1.0f, 3.0f, 1.5f, "ior", what, warnings);
    const Json extras = extras_of(data, m.extras);
    read_hair(extras, what, out, warnings);
    read_leaf(extras, what, out, warnings);
}

}  // namespace fa
