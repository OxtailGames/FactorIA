// The table behind material.presets (fa/tooling/material_presets.h): our own, from public physics facts (measured reflectance of
// metals, indices of refraction, the colour of a black body). Values are rounded on purpose: a surface varies more than a third
// decimal.
#include "fa/tooling/material_presets.h"

#include <algorithm>
#include <cmath>

#include "fa/core/det_math.h"
#include "fa/core/strings.h"

namespace fa {

namespace {

float round3(double v) { return float(std::floor(v * 1000.0 + 0.5) / 1000.0); }

double to_linear(double v) { return v <= 0.04045 ? v / 12.92 : det::f64::pow((v + 0.055) / 1.055, 2.4); }
double to_srgb(double v) { return v <= 0.0031308 ? v * 12.92 : 1.055 * det::f64::pow(v, 1.0 / 2.4) - 0.055; }

// A dielectric, its base colour range written as sRGB bytes.
MaterialPreset solid(const char* name, const char* kind, const char* doc, int r0, int g0, int b0, int r1, int g1,
                     int b1, float rough0, float rough1, float ior) {
    MaterialPreset p;
    p.name = name;
    p.kind = kind;
    p.doc = doc;
    p.baseColorMin = {round3(r0 / 255.0), round3(g0 / 255.0), round3(b0 / 255.0)};
    p.baseColorMax = {round3(r1 / 255.0), round3(g1 / 255.0), round3(b1 / 255.0)};
    p.roughnessMin = rough0;
    p.roughnessMax = rough1;
    p.ior = ior;
    return p;
}

MaterialPreset clear(MaterialPreset p, float transmission) {
    p.transmission = transmission;
    return p;
}

// A metal, its reflectance at normal incidence written LINEAR (the way it is measured); the range is 10% below to 8% above.
MaterialPreset metal(const char* name, const char* doc, double r, double g, double b, float rough0, float rough1) {
    MaterialPreset p;
    p.name = name;
    p.kind = "metal";
    p.doc = doc;
    auto at = [](double v, double scale) { return round3(to_srgb(std::min(v * scale, 1.0))); };
    p.baseColorMin = {at(r, 0.9), at(g, 0.9), at(b, 0.9)};
    p.baseColorMax = {at(r, 1.08), at(g, 1.08), at(b, 1.08)};
    p.roughnessMin = rough0;
    p.roughnessMax = rough1;
    p.metallic = 1;
    return p;
}

std::vector<MaterialPreset> make_materials() {
    return {
        metal("gold", "Pure gold.", 1.00, 0.77, 0.34, 0.1f, 0.5f),
        metal("silver", "Pure silver, the most reflective metal.", 0.95, 0.93, 0.88, 0.05f, 0.45f),
        metal("copper", "Clean copper (tarnished copper is darker and not a metal where the patina is).", 0.93, 0.62,
              0.52, 0.15f, 0.55f),
        metal("aluminium", "Bare aluminium, brushed or cast.", 0.91, 0.92, 0.92, 0.15f, 0.6f),
        metal("iron", "Clean iron (rust is not a metal: metallic 0 where it has rusted).", 0.56, 0.57, 0.58, 0.3f,
              0.7f),
        metal("stainless_steel", "Stainless steel, from polished to brushed.", 0.67, 0.64, 0.60, 0.1f, 0.6f),
        metal("chromium", "Chrome plating, usually polished.", 0.55, 0.56, 0.55, 0.02f, 0.3f),
        metal("titanium", "Bare titanium, a dull warm grey.", 0.54, 0.50, 0.45, 0.2f, 0.6f),
        metal("nickel", "Nickel, a warm white metal.", 0.66, 0.61, 0.53, 0.1f, 0.5f),
        metal("platinum", "Platinum.", 0.67, 0.64, 0.59, 0.05f, 0.45f),
        metal("zinc", "Zinc, a slightly blue white.", 0.66, 0.82, 0.85, 0.3f, 0.7f),
        metal("brass", "Brass (copper and zinc), yellow and softer than gold.", 0.89, 0.79, 0.43, 0.15f, 0.55f),
        metal("bronze", "Bronze (copper and tin), a brown orange.", 0.71, 0.43, 0.26, 0.25f, 0.65f),
        metal("cobalt", "Cobalt, a slightly blue grey.", 0.66, 0.65, 0.63, 0.2f, 0.6f),
        metal("tungsten", "Tungsten, a dark grey metal.", 0.50, 0.49, 0.48, 0.3f, 0.7f),
        metal("lead", "Lead, soft and dull.", 0.63, 0.63, 0.66, 0.45f, 0.8f),

        solid("oak", "wood", "Oak, planed or oiled.", 140, 100, 62, 190, 145, 100, 0.5f, 0.8f, 1.5f),
        solid("pine", "wood", "Pale softwood such as pine.", 185, 145, 95, 228, 188, 140, 0.5f, 0.8f, 1.5f),
        solid("walnut", "wood", "Dark hardwood such as walnut.", 72, 48, 32, 115, 80, 56, 0.4f, 0.7f, 1.5f),
        solid("birch", "wood", "Very pale wood such as birch or maple.", 195, 170, 132, 232, 208, 172, 0.45f, 0.75f,
              1.5f),
        solid("bark", "wood", "Tree bark.", 62, 48, 36, 115, 92, 72, 0.85f, 1.0f, 1.5f),
        solid("granite", "stone", "Granite, speckled grey or pink.", 100, 95, 92, 175, 160, 155, 0.4f, 0.85f, 1.5f),
        solid("marble", "stone", "Polished white marble.", 195, 192, 188, 235, 232, 226, 0.08f, 0.35f, 1.55f),
        solid("limestone", "stone", "Limestone.", 165, 155, 130, 210, 200, 175, 0.6f, 0.9f, 1.5f),
        solid("sandstone", "stone", "Sandstone.", 155, 125, 88, 205, 175, 135, 0.7f, 0.95f, 1.5f),
        solid("slate", "stone", "Slate, a cool dark grey.", 62, 68, 74, 108, 112, 118, 0.4f, 0.7f, 1.5f),
        solid("basalt", "stone", "Basalt, a very dark volcanic rock.", 50, 50, 50, 92, 90, 90, 0.6f, 0.9f, 1.5f),
        solid("red_brick", "brick", "Fired red clay brick.", 130, 66, 50, 185, 105, 85, 0.7f, 0.95f, 1.5f),
        solid("terracotta", "brick", "Unglazed terracotta.", 165, 92, 62, 212, 135, 102, 0.65f, 0.9f, 1.5f),
        solid("concrete", "concrete", "Plain concrete.", 125, 122, 118, 185, 182, 176, 0.7f, 0.95f, 1.5f),
        solid("plaster", "concrete", "White plaster or stucco.", 200, 196, 188, 238, 236, 230, 0.8f, 1.0f, 1.5f),
        solid("dry_soil", "soil", "Dry earth.", 115, 90, 62, 170, 140, 108, 0.85f, 1.0f, 1.5f),
        solid("wet_soil", "soil", "Wet earth: darker and shinier than dry.", 52, 40, 28, 92, 72, 52, 0.35f, 0.7f,
              1.45f),
        solid("clay", "soil", "Raw clay.", 145, 105, 75, 195, 150, 118, 0.6f, 0.9f, 1.5f),
        solid("sand", "sand", "Dry beach or desert sand.", 180, 152, 110, 230, 205, 160, 0.8f, 1.0f, 1.5f),
        solid("gravel", "sand", "Loose grey gravel.", 100, 95, 88, 165, 158, 148, 0.8f, 1.0f, 1.5f),
        solid("fresh_snow", "snow", "New snow, the brightest natural surface.", 232, 236, 240, 244, 246, 248, 0.4f,
              0.8f, 1.31f),
        solid("old_snow", "snow", "Settled, dirty or melting snow.", 190, 196, 202, 228, 232, 236, 0.5f, 0.9f, 1.31f),
        clear(solid("ice", "ice", "Clear ice. The base colour is the tint of what passes through.", 205, 228, 236, 240,
                    246, 250, 0.05f, 0.3f, 1.31f),
              0.8f),
        clear(solid("water", "water", "Clean water. The base colour is the tint of what passes through.", 210, 232, 236,
                    244, 248, 250, 0.0f, 0.12f, 1.333f),
              1.0f),
        clear(solid("window_glass", "glass", "Clear window glass.", 232, 238, 238, 244, 247, 247, 0.0f, 0.08f, 1.52f),
              1.0f),
        clear(solid("frosted_glass", "glass", "Frosted or sandblasted glass.", 225, 230, 232, 242, 245, 246, 0.3f, 0.6f,
                    1.52f),
              1.0f),
        clear(solid("diamond", "gem", "Diamond: its high ior gives the fire.", 236, 238, 240, 245, 246, 248, 0.0f,
                    0.05f, 2.42f),
              1.0f),
        solid("white_plastic", "plastic", "White moulded plastic.", 210, 210, 208, 236, 236, 234, 0.2f, 0.6f, 1.5f),
        solid("black_plastic", "plastic", "Black moulded plastic.", 36, 36, 36, 64, 64, 66, 0.2f, 0.6f, 1.5f),
        solid("red_plastic", "plastic", "Red moulded plastic; take the hue you want at this lightness.", 160, 28, 28,
              215, 62, 55, 0.2f, 0.6f, 1.5f),
        solid("black_rubber", "rubber", "Tyre rubber.", 34, 34, 34, 62, 62, 62, 0.7f, 0.95f, 1.52f),
        solid("grey_rubber", "rubber", "Grey or coloured rubber.", 80, 80, 80, 135, 135, 135, 0.6f, 0.9f, 1.52f),
        solid("cotton", "fabric", "White or undyed cotton.", 200, 198, 190, 236, 234, 228, 0.85f, 1.0f, 1.5f),
        solid("denim", "fabric", "Blue denim.", 45, 68, 100, 92, 118, 158, 0.8f, 1.0f, 1.5f),
        solid("wool", "fabric", "Undyed wool.", 140, 128, 112, 200, 188, 170, 0.9f, 1.0f, 1.5f),
        solid("leather", "leather", "Brown leather.", 72, 42, 26, 130, 82, 55, 0.4f, 0.7f, 1.5f),
        solid("light_skin", "skin", "Light human skin.", 205, 155, 128, 242, 200, 172, 0.35f, 0.65f, 1.4f),
        solid("medium_skin", "skin", "Medium human skin.", 160, 110, 80, 208, 155, 122, 0.35f, 0.65f, 1.4f),
        solid("dark_skin", "skin", "Dark human skin.", 78, 52, 38, 138, 96, 74, 0.35f, 0.65f, 1.4f),
        solid("paper", "paper", "White paper.", 220, 218, 210, 241, 240, 235, 0.8f, 1.0f, 1.5f),
        solid("cardboard", "paper", "Brown cardboard.", 145, 115, 75, 192, 162, 120, 0.8f, 1.0f, 1.5f),
        solid("white_paint", "paint", "White wall paint.", 215, 215, 212, 240, 240, 237, 0.3f, 0.85f, 1.5f),
        solid("black_paint", "paint", "Black paint.", 36, 36, 36, 60, 60, 60, 0.3f, 0.85f, 1.5f),
        solid("fresh_asphalt", "asphalt", "New asphalt.", 40, 40, 42, 68, 68, 70, 0.8f, 1.0f, 1.5f),
        solid("worn_asphalt", "asphalt", "Old, sun bleached asphalt.", 80, 80, 80, 125, 124, 120, 0.7f, 0.95f, 1.5f),
        solid("leaf", "foliage", "A broad leaf.", 55, 85, 30, 115, 150, 75, 0.4f, 0.7f, 1.45f),
        solid("grass", "foliage", "Grass.", 72, 105, 35, 140, 172, 82, 0.6f, 0.9f, 1.45f),
        solid("charcoal", "carbon", "Charcoal, about the darkest everyday surface.", 40, 40, 40, 62, 62, 62, 0.85f,
              1.0f, 1.5f),
        solid("porcelain", "ceramic", "Glazed white porcelain.", 215, 216, 214, 242, 242, 240, 0.05f, 0.2f, 1.5f),
        solid("wax", "wax", "Candle wax.", 215, 198, 165, 244, 232, 208, 0.3f, 0.55f, 1.45f),
        solid("bone", "bone", "Dry bone or ivory.", 200, 188, 155, 238, 228, 202, 0.4f, 0.7f, 1.54f),
    };
}

LightPreset lamp(const char* name, const char* kind, const char* doc, float temperature, float intensity) {
    return {name, kind, doc, temperature, intensity};
}

std::vector<LightPreset> make_lights() {
    // Intensities are relative to noon_sun = 1, the default Light.intensity, and compressed: the real ratios span five orders of
    // magnitude, these keep the order and stay usable without exposure.
    return {
        lamp("candle", "flame", "A candle flame: a small point light.", 1850, 0.25f),
        lamp("campfire", "flame", "A wood fire or hearth: a point light, flicker it from a script.", 1900, 0.9f),
        lamp("torch", "flame", "A burning torch.", 2000, 0.6f),
        lamp("incandescent_bulb", "bulb", "A household tungsten bulb.", 2700, 0.7f),
        lamp("halogen_bulb", "bulb", "A halogen lamp, a little whiter and brighter.", 3000, 0.9f),
        lamp("warm_led", "bulb", "A warm white LED.", 2700, 0.8f),
        lamp("neutral_led", "bulb", "A neutral white LED.", 4000, 0.85f),
        lamp("cool_led", "bulb", "A cool white LED.", 5500, 0.9f),
        lamp("warm_tube", "tube", "A warm white fluorescent tube (use an area light with shape tube).", 3500, 0.7f),
        lamp("daylight_tube", "tube", "A daylight fluorescent tube.", 6500, 0.75f),
        lamp("sodium_street_lamp", "street", "An orange street lamp (a line spectrum, approximated).", 2000, 0.9f),
        lamp("sunrise_sun", "sun", "The sun at the horizon: low, red and weak (a directional light).", 2200, 0.35f),
        lamp("golden_hour_sun", "sun", "The sun a few degrees up, long warm shadows.", 3500, 0.65f),
        lamp("morning_sun", "sun", "The sun mid morning or mid afternoon.", 4800, 0.85f),
        lamp("noon_sun", "sun", "The sun high in a clear sky: the reference, intensity 1.", 5600, 1.0f),
        lamp("overcast_sky", "sky", "A cloudy day: soft, slightly blue (a weak directional or the ambient light).",
             6800, 0.35f),
        lamp("clear_blue_sky", "sky", "The blue of the open sky, what fills a shadow.", 12000, 0.2f),
        lamp("open_shade", "sky", "Daylight in the shade.", 8000, 0.25f),
        lamp("full_moon", "moon", "Moonlight: far weaker in reality, kept visible here.", 4100, 0.08f),
        lamp("computer_screen", "screen", "A monitor lighting a face (use an area light).", 6500, 0.25f),
        lamp("phone_screen", "screen", "A phone screen.", 7000, 0.1f),
        lamp("television", "screen", "A television in a dark room.", 8000, 0.3f),
    };
}

template <class T>
Result<const T*> find_named(const std::vector<T>& table, std::string_view name, const char* what) {
    std::vector<std::string> names;
    for (const T& p : table) {
        if (p.name == name) return &p;
        names.push_back(p.name);
    }
    std::string list;
    for (const std::string& n : names) list += (list.empty() ? "" : ", ") + n;
    return Error{std::string("unknown ") + what + " preset '" + std::string(name) + "'",
                 did_you_mean(name, names) + " The presets: " + list + "."};
}

}  // namespace

const std::vector<MaterialPreset>& material_presets() {
    static const std::vector<MaterialPreset> table = make_materials();
    return table;
}

const std::vector<LightPreset>& light_presets() {
    static const std::vector<LightPreset> table = make_lights();
    return table;
}

Result<const MaterialPreset*> find_material_preset(std::string_view name) {
    return find_named(material_presets(), name, "material");
}

Result<const LightPreset*> find_light_preset(std::string_view name) {
    return find_named(light_presets(), name, "light");
}

float preset_srgb_to_linear(float srgb) { return float(to_linear(double(srgb))); }
float preset_linear_to_srgb(float linear) { return float(to_srgb(double(linear))); }

Vec3 preset_base_color(const MaterialPreset& p) {
    return {round3((double(p.baseColorMin.x) + p.baseColorMax.x) * 0.5),
            round3((double(p.baseColorMin.y) + p.baseColorMax.y) * 0.5),
            round3((double(p.baseColorMin.z) + p.baseColorMax.z) * 0.5)};
}

float preset_roughness(const MaterialPreset& p) { return round3((double(p.roughnessMin) + p.roughnessMax) * 0.5); }

Vec3 temperature_color(float kelvin) {
    const double t = std::isfinite(kelvin) ? std::clamp(double(kelvin), 1667.0, 25000.0) : 6500.0;
    const double u = 1000.0 / t;  // the cubics are in 10^3 / T
    const double x = t <= 4000.0 ? -0.2661239 * u * u * u - 0.2343589 * u * u + 0.8776956 * u + 0.179910
                                 : -3.0258469 * u * u * u + 2.1070379 * u * u + 0.2226347 * u + 0.240390;
    const double y = t <= 2222.0   ? -1.1063814 * x * x * x - 1.34811020 * x * x + 2.18555832 * x - 0.20219683
                     : t <= 4000.0 ? -0.9549476 * x * x * x - 1.37418593 * x * x + 2.09137015 * x - 0.16748867
                                   : 3.0817580 * x * x * x - 5.87338670 * x * x + 3.75112997 * x - 0.37001483;
    // xyY with Y = 1 -> XYZ -> linear sRGB (D65 primaries), then the largest channel to 1.
    const double cx = x / y, cz = (1.0 - x - y) / y;
    double r = 3.2406 * cx - 1.5372 - 0.4986 * cz;
    double g = -0.9689 * cx + 1.8758 + 0.0415 * cz;
    double b = 0.0557 * cx - 0.2040 + 1.0570 * cz;
    r = std::max(r, 0.0);
    g = std::max(g, 0.0);
    b = std::max(b, 0.0);
    const double top = std::max({r, g, b});
    return {round3(to_srgb(r / top)), round3(to_srgb(g / top)), round3(to_srgb(b / top))};
}

Vec3 light_preset_color(const LightPreset& preset) { return temperature_color(preset.temperature); }

}  // namespace fa
