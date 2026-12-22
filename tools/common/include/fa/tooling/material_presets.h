// Physical values of surfaces and lights, by name: what material.check compares a material with, what the inspector's picker sets
// and what image.to_material clamps roughness to. The table is ours, written from public physics facts.
#pragma once

#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/math.h"
#include "fa/core/types.h"

namespace fa {

struct MaterialPreset {
    std::string name;  // "gold", "oak"
    std::string kind;  // the family: "metal", "wood", "stone"...
    std::string doc;
    // The range of the base colour, per channel, sRGB 0..1 (as material colours are written). For a metal it is its reflectance.
    Vec3 baseColorMin{}, baseColorMax{};
    float roughnessMin = 0, roughnessMax = 1;
    float metallic = 0;        // 0 or 1
    std::optional<float> ior;  // index of refraction; unset for metals
    float transmission = 0;    // the share of light that passes through (glass, water); 0 = opaque
};

struct LightPreset {
    std::string name;  // "candle", "overcast_sky"
    std::string kind;
    std::string doc;
    float temperature = 6500;  // kelvin, which gives the colour
    // A multiplier for Light.intensity relative to the other presets; not a photometric unit.
    float intensity = 1;
};

// The tables, in a fixed order.
const std::vector<MaterialPreset>& material_presets();
const std::vector<LightPreset>& light_presets();

// The preset with that name; the error of an unknown one says "did you mean" and lists the names.
Result<const MaterialPreset*> find_material_preset(std::string_view name);
Result<const LightPreset*> find_light_preset(std::string_view name);

// The one value a preset stands for: the middle of its ranges. The base colour is sRGB, rounded to 3 decimals.
Vec3 preset_base_color(const MaterialPreset& preset);
float preset_roughness(const MaterialPreset& preset);

// The colour (sRGB, largest channel 1, 3 decimals) of a black body at `kelvin`, clamped to 1667..25000: the published cubic
// approximation of the Planckian locus. A light's `color` is picked in sRGB, so this is the value to write.
Vec3 temperature_color(float kelvin);
Vec3 light_preset_color(const LightPreset& preset);

// sRGB <-> linear for one channel in 0..1, with deterministic math.
float preset_srgb_to_linear(float srgb);
float preset_linear_to_srgb(float linear);

}  // namespace fa
