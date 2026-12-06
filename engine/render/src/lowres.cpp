#include "fa/render/lowres.h"

#include <algorithm>
#include <cmath>
#include <cstddef>
#include <string>
#include <vector>

#include "fa/core/strings.h"

namespace fa::render {

namespace {

template <std::size_t N>
std::vector<std::string> names_of(const std::array<std::string_view, N>& a) {
    std::vector<std::string> out;
    for (const std::string_view n : a) out.emplace_back(n);
    return out;
}

std::string quoted_list(const std::vector<std::string>& names) {
    std::string out;
    for (const std::string& n : names) out += (out.empty() ? "\"" : ", \"") + n + "\"";
    return out;
}

// A name from `names`: the index, or an error with the place, the valid values and a "did you mean".
template <std::size_t N>
Result<int> read_name(const Json& v, const std::string& ptr, const std::array<std::string_view, N>& table) {
    const std::vector<std::string> names = names_of(table);
    if (!v.is_string())
        return make_error(ptr + ": expected a name, got " + describe_json_value(v),
                          "Use one of " + quoted_list(names) + ".");
    const std::string s = v.get<std::string>();
    const auto f = std::find(names.begin(), names.end(), s);
    if (f == names.end())
        return make_error(ptr + ": " + describe_json_value(v) + " is not valid; use one of " + quoted_list(names),
                          did_you_mean(s, names));
    return int(f - names.begin());
}

Result<int> read_size(const Json& v, const std::string& ptr, const char* what) {
    const std::string range = std::to_string(kLowResMinSize) + " to " + std::to_string(kLowResMaxSize);
    if (!v.is_number())
        return make_error(ptr + ": expected a whole number of pixels, got " + describe_json_value(v),
                          std::string("The ") + what + " of the low-resolution picture, from " + range +
                              " (320x240 is a classic).");
    const double d = v.get<double>();
    if (!(d == std::floor(d)) || d < double(kLowResMinSize) || d > double(kLowResMaxSize))
        return make_error(ptr + ": " + describe_json_value(v) + " is not a " + what + " from " + range,
                          std::string("Use a whole number of pixels from ") + range +
                              "; for a resolution close to the window's use window.renderScale instead.");
    return int(d);
}

}  // namespace

Json low_res_to_json(const LowResSettings& s) {
    Json j = Json::object();
    j["enabled"] = s.enabled;
    j["width"] = s.width;
    j["height"] = s.height;
    j["scaling"] = std::string(low_res_scaling_name(s.scaling));
    j["filter"] = std::string(low_res_filter_name(s.filter));
    j["pixelAspect"] = s.pixelAspect;
    j["hud"] = std::string(low_res_hud_name(s.hud));
    return j;
}

Result<LowResSettings> parse_low_res_settings(const Json& j, std::string_view where, const LowResSettings& base) {
    if (!j.is_object())
        return make_error(
            std::string(where) +
                ": expected an object like {\"enabled\": true, \"width\": 320, \"height\": 240}, got " +
                describe_json_value(j),
            "Every key is optional: enabled (true or false), width and height (pixels), scaling (integer, fit, "
            "stretch), filter "
            "(nearest, sharpBilinear, linear), pixelAspect (0 or a width/height ratio) and hud (low, native).");
    static const std::vector<std::string> keys = {"enabled", "width",       "height", "scaling",
                                                  "filter",  "pixelAspect", "hud"};
    for (auto e = j.begin(); e != j.end(); ++e)
        if (std::find(keys.begin(), keys.end(), e.key()) == keys.end())
            return make_error(std::string(where) + "/" + e.key() + ": '" + e.key() +
                                  "' is not a low-resolution setting",
                              did_you_mean(e.key(), keys));
    LowResSettings s = base;
    const std::string at(where);
    if (auto it = j.find("enabled"); it != j.end()) {
        if (!it->is_boolean())
            return make_error(at + "/enabled: expected true or false, got " + describe_json_value(*it),
                              "true draws the game at width x height and scales it to the window; false (the default) "
                              "draws it as usual.");
        s.enabled = it->get<bool>();
    }
    if (auto it = j.find("width"); it != j.end()) {
        auto r = read_size(*it, at + "/width", "width");
        if (!r.ok()) return r.error();
        s.width = r.value();
    }
    if (auto it = j.find("height"); it != j.end()) {
        auto r = read_size(*it, at + "/height", "height");
        if (!r.ok()) return r.error();
        s.height = r.value();
    }
    if (auto it = j.find("scaling"); it != j.end()) {
        auto r = read_name(*it, at + "/scaling", kLowResScalingNames);
        if (!r.ok()) return r.error();
        s.scaling = LowResScaling(r.value());
    }
    if (auto it = j.find("filter"); it != j.end()) {
        auto r = read_name(*it, at + "/filter", kLowResFilterNames);
        if (!r.ok()) return r.error();
        s.filter = LowResFilter(r.value());
    }
    if (auto it = j.find("hud"); it != j.end()) {
        auto r = read_name(*it, at + "/hud", kLowResHudNames);
        if (!r.ok()) return r.error();
        s.hud = LowResHud(r.value());
    }
    if (auto it = j.find("pixelAspect"); it != j.end()) {
        if (!it->is_number())
            return make_error(at + "/pixelAspect: expected a number, got " + describe_json_value(*it),
                              "0 (the default) is a square pixel; 1.1428 (8/7) shows 256x224 as almost 4:3.");
        const double d = it->get<double>();
        if (!(d == 0.0 || (d >= double(kLowResMinPixelAspect) && d <= double(kLowResMaxPixelAspect))))
            return make_error(at + "/pixelAspect: " + describe_json_value(*it) + " is not 0 or a ratio from 0.25 to 4",
                              "0 (the default) is a square pixel; the ratio is the width of a pixel over its height: "
                              "1.1428 (8/7) shows "
                              "256x224 as almost 4:3, 0.5 a pixel twice as tall as wide.");
        s.pixelAspect = float(d);
    }
    return s;
}

LowResSize low_res_size(const LowResSettings& s, int targetW, int targetH, bool expand) {
    LowResSize out{s.width, s.height};
    if (expand && targetW > 0 && targetH > 0) {
        const double aspect = double(targetW) / double(targetH) / double(low_res_pixel_aspect(s));
        out.w = int(std::clamp(std::lround(double(s.height) * aspect), 1L, long(kLowResMaxSize)));
    }
    return out;
}

float low_res_prescale(float scale) {
    if (!(scale >= 1.0f)) return 1.0f;
    return std::max(1.0f, std::floor(scale + 0.01f));
}

LowResPlacement low_res_placement(LowResScaling scaling, int srcW, int srcH, float pixelAspect, int outW, int outH) {
    LowResPlacement p;
    if (srcW <= 0 || srcH <= 0 || outW <= 0 || outH <= 0) return p;
    const double pa = pixelAspect > 0.0f ? double(pixelAspect) : 1.0;
    // The picture's width on the screen is srcW * pa pixel-heights; s is how many output pixels one picture row covers.
    const double fit = std::min(double(outW) / (double(srcW) * pa), double(outH) / double(srcH));
    double s = fit;
    if (scaling == LowResScaling::Integer && fit >= 1.0) s = std::floor(fit + 1e-6);
    double w = double(srcW) * pa * s, h = double(srcH) * s;
    if (scaling == LowResScaling::Stretch) {
        w = double(outW);
        h = double(outH);
    }
    p.w = std::clamp(int(std::lround(w)), 1, outW);
    p.h = std::clamp(int(std::lround(h)), 1, outH);
    p.x = (outW - p.w) / 2;
    p.y = (outH - p.h) / 2;
    p.scaleX = float(p.w) / float(srcW);
    p.scaleY = float(p.h) / float(srcH);
    return p;
}

}  // namespace fa::render
