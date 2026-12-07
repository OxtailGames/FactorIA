#include "fa/render/screen.h"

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

// A number from 0 to 1 (NaN and infinities cannot come out of JSON, but a script can hand them over: they fail the range test).
Result<float> read_unit(const Json& v, const std::string& ptr, const char* what) {
    if (!v.is_number())
        return make_error(ptr + ": expected a number from 0 to 1, got " + describe_json_value(v),
                          std::string("The ") + what + ", 0 (none) to 1 (full).");
    const double d = v.get<double>();
    if (!(d >= 0.0 && d <= 1.0))
        return make_error(ptr + ": " + describe_json_value(v) + " is not a number from 0 to 1",
                          std::string("The ") + what + " goes from 0 (none) to 1 (full).");
    return float(d);
}

// The keys of `j` must all be in `keys`; a misspelt one gets a "did you mean".
Result<bool> check_keys(const Json& j, const std::string& at, const std::vector<std::string>& keys,
                        const char* what) {
    for (auto e = j.begin(); e != j.end(); ++e)
        if (std::find(keys.begin(), keys.end(), e.key()) == keys.end())
            return make_error(at + "/" + e.key() + ": '" + e.key() + "' is not " + what, did_you_mean(e.key(), keys));
    return true;
}

Result<bool> expect_object(const Json& j, const std::string& at, const char* example) {
    if (j.is_object()) return true;
    return make_error(at + ": expected an object like " + example + ", got " + describe_json_value(j),
                      "Every key is optional: the ones you leave out keep their value.");
}

// Reads `key` (when present) of the object `j` into `out` as a number from 0 to 1.
Result<bool> read_unit_key(const Json& j, const std::string& at, const char* key, const char* what, float& out) {
    if (auto it = j.find(key); it != j.end()) {
        auto r = read_unit(*it, at + "/" + key, what);
        if (!r.ok()) return r.error();
        out = r.value();
    }
    return true;
}

Result<bool> parse_crt(const Json& j, const std::string& at, CrtSettings& s) {
    if (auto r = expect_object(j, at, "{\"scanlines\": 0.5, \"mask\": \"aperture\", \"curvature\": 0.1}"); !r.ok())
        return r.error();
    if (auto r = check_keys(j, at, {"scanlines", "mask", "maskStrength", "curvature", "bloom", "persistence", "vignette"},
                            "a CRT setting");
        !r.ok())
        return r.error();
    if (auto it = j.find("mask"); it != j.end()) {
        auto r = read_name(*it, at + "/mask", kCrtMaskNames);
        if (!r.ok()) return r.error();
        s.mask = CrtMask(r.value());
    }
    struct Key {
        const char* name;
        const char* what;
        float* field;
    };
    for (const Key& k : {Key{"scanlines", "darkness of the gap between two scanlines", &s.scanlines},
                         Key{"maskStrength", "strength of the phosphor mask", &s.maskStrength},
                         Key{"curvature", "bulge of the tube", &s.curvature},
                         Key{"bloom", "glow of bright pixels", &s.bloom},
                         Key{"persistence", "share of the last frame's light that stays (phosphor afterglow)",
                             &s.persistence},
                         Key{"vignette", "darkening of the corners", &s.vignette}})
        if (auto r = read_unit_key(j, at, k.name, k.what, *k.field); !r.ok()) return r.error();
    return true;
}

Result<bool> parse_lcd(const Json& j, const std::string& at, LcdSettings& s) {
    if (auto r = expect_object(j, at, "{\"gridStrength\": 0.35, \"ghosting\": 0.2, \"tint\": [0.7, 0.8, 0.6]}"); !r.ok())
        return r.error();
    if (auto r = check_keys(j, at, {"gridStrength", "ghosting", "tint"}, "an LCD setting"); !r.ok()) return r.error();
    if (auto r = read_unit_key(j, at, "gridStrength", "darkness of the gaps between the pixels", s.gridStrength);
        !r.ok())
        return r.error();
    if (auto r = read_unit_key(j, at, "ghosting", "share of the last frame's picture that stays", s.ghosting); !r.ok())
        return r.error();
    if (auto it = j.find("tint"); it != j.end()) {
        const std::string p = at + "/tint";
        if (!it->is_array() || it->size() != 3)
            return make_error(p + ": expected three numbers [red, green, blue], got " + describe_json_value(*it),
                              "The colour of the backlight, each channel from 0 to 1: [1, 1, 1] is white, [0.6, 0.75, "
                              "0.45] a green-grey handheld.");
        std::array<float, 3> t = s.tint;
        for (std::size_t i = 0; i < 3; ++i) {
            auto r = read_unit((*it)[i], p + "/" + std::to_string(i), "channel of the backlight colour");
            if (!r.ok()) return r.error();
            t[i] = r.value();
        }
        s.tint = t;
    }
    return true;
}

Result<bool> parse_composite(const Json& j, const std::string& at, CompositeSettings& s) {
    if (auto r = expect_object(j, at, "{\"standard\": \"ntsc\", \"artefacts\": 0.5}"); !r.ok()) return r.error();
    if (auto r = check_keys(j, at, {"standard", "artefacts"}, "a composite setting"); !r.ok()) return r.error();
    if (auto it = j.find("standard"); it != j.end()) {
        auto r = read_name(*it, at + "/standard", kCompositeStandardNames);
        if (!r.ok()) return r.error();
        s.standard = CompositeStandard(r.value());
    }
    return read_unit_key(j, at, "artefacts", "strength of the chroma bleed, dot crawl and colour fringing",
                         s.artefacts);
}

Result<bool> parse_vhs(const Json& j, const std::string& at, VhsSettings& s) {
    if (auto r = expect_object(j, at, "{\"tracking\": 0.3, \"noise\": 0.3, \"chromaShift\": 0.4, \"wobble\": 0.3}");
        !r.ok())
        return r.error();
    if (auto r = check_keys(j, at, {"tracking", "noise", "chromaShift", "wobble"}, "a VHS setting"); !r.ok())
        return r.error();
    struct Key {
        const char* name;
        const char* what;
        float* field;
    };
    for (const Key& k : {Key{"tracking", "strength of the tracking bands", &s.tracking},
                         Key{"noise", "strength of the tape noise", &s.noise},
                         Key{"chromaShift", "shift of the colour off the picture", &s.chromaShift},
                         Key{"wobble", "horizontal jitter of the lines", &s.wobble}})
        if (auto r = read_unit_key(j, at, k.name, k.what, *k.field); !r.ok()) return r.error();
    return true;
}

}  // namespace

Json screen_to_json(const ScreenSettings& s) {
    Json j = Json::object();
    j["mode"] = std::string(screen_mode_name(s.mode));
    Json crt = Json::object();
    crt["scanlines"] = s.crt.scanlines;
    crt["mask"] = std::string(crt_mask_name(s.crt.mask));
    crt["maskStrength"] = s.crt.maskStrength;
    crt["curvature"] = s.crt.curvature;
    crt["bloom"] = s.crt.bloom;
    crt["persistence"] = s.crt.persistence;
    crt["vignette"] = s.crt.vignette;
    j["crt"] = std::move(crt);
    Json lcd = Json::object();
    lcd["gridStrength"] = s.lcd.gridStrength;
    lcd["ghosting"] = s.lcd.ghosting;
    lcd["tint"] = Json::array({s.lcd.tint[0], s.lcd.tint[1], s.lcd.tint[2]});
    j["lcd"] = std::move(lcd);
    Json comp = Json::object();
    comp["standard"] = std::string(composite_standard_name(s.composite.standard));
    comp["artefacts"] = s.composite.artefacts;
    j["composite"] = std::move(comp);
    Json vhs = Json::object();
    vhs["tracking"] = s.vhs.tracking;
    vhs["noise"] = s.vhs.noise;
    vhs["chromaShift"] = s.vhs.chromaShift;
    vhs["wobble"] = s.vhs.wobble;
    j["vhs"] = std::move(vhs);
    return j;
}

Result<ScreenSettings> parse_screen_settings(const Json& j, std::string_view where, const ScreenSettings& base) {
    const std::string at(where);
    if (!j.is_object())
        return make_error(at + ": expected an object like {\"mode\": \"crt\", \"crt\": {\"scanlines\": 0.5}}, got " +
                              describe_json_value(j),
                          "mode is one of \"none\" (the default), \"crt\", \"lcd\", \"composite\", \"vhs\"; each mode "
                          "has its own object of 0 to 1 settings (crt, lcd, composite, vhs). Every key is optional.");
    if (auto r = check_keys(j, at, {"mode", "crt", "lcd", "composite", "vhs"}, "a screen setting"); !r.ok())
        return r.error();
    ScreenSettings s = base;
    if (auto it = j.find("mode"); it != j.end()) {
        auto r = read_name(*it, at + "/mode", kScreenModeNames);
        if (!r.ok()) return r.error();
        s.mode = ScreenMode(r.value());
    }
    if (auto it = j.find("crt"); it != j.end())
        if (auto r = parse_crt(*it, at + "/crt", s.crt); !r.ok()) return r.error();
    if (auto it = j.find("lcd"); it != j.end())
        if (auto r = parse_lcd(*it, at + "/lcd", s.lcd); !r.ok()) return r.error();
    if (auto it = j.find("composite"); it != j.end())
        if (auto r = parse_composite(*it, at + "/composite", s.composite); !r.ok()) return r.error();
    if (auto it = j.find("vhs"); it != j.end())
        if (auto r = parse_vhs(*it, at + "/vhs", s.vhs); !r.ok()) return r.error();
    return s;
}

std::string_view screen_feature_name(ScreenMode mode) {
    switch (mode) {
        case ScreenMode::Crt: return "screen.crt";
        case ScreenMode::Lcd: return "screen.lcd";
        case ScreenMode::Composite: return "screen.composite";
        case ScreenMode::Vhs: return "screen.vhs";
        case ScreenMode::None: break;
    }
    return {};
}

float screen_persistence(const ScreenSettings& s) {
    float p = 0.0f;
    if (s.mode == ScreenMode::Crt)
        p = s.crt.persistence;
    else if (s.mode == ScreenMode::Lcd)
        p = s.lcd.ghosting;
    return std::clamp(p, 0.0f, kScreenMaxPersistence);
}

int screen_scale(int srcRows, int placedRows, int outW, int outH) {
    if (srcRows <= 0 || placedRows <= 0 || outW <= 0 || outH <= 0) return 1;
    // Output rows per source row, rounded up, against the room a scanline wants; whole numbers only (a fractional factor would blur the pattern).
    const long perRow = std::max(1L, long(placedRows) / long(srcRows));
    long k = (long(kScreenMinRowPixels) + perRow - 1) / perRow;
    k = std::clamp(k, 1L, long(kScreenMaxScale));
    const long side = std::max(outW, outH);
    k = std::min(k, std::max(1L, long(kScreenMaxSide) / side));
    return int(std::max(1L, k));
}

ScreenLayout screen_layout(ScreenMode mode, const LowResSettings* low, bool placed, int srcW, int srcH, int designW,
                           int designH) {
    ScreenLayout L;
    designW = std::max(1, designW);
    designH = std::max(1, designH);
    L.outW = designW;
    L.outH = designH;
    const bool lowRes = low && low->enabled && srcW > 0 && srcH > 0;
    LowResPlacement place;
    if (lowRes) place = low_res_placement(low->scaling, srcW, srcH, low->pixelAspect, designW, designH);
    if (!lowRes || place.w <= 0 || place.h <= 0) {
        // The pattern follows the output pixels: a scanline is two rows, an LCD pixel three, a signal sample two across.
        float cx = 1.0f, cy = 1.0f;
        if (mode == ScreenMode::Crt) cx = cy = 2.0f;
        if (mode == ScreenMode::Lcd) cx = cy = 3.0f;
        if (mode == ScreenMode::Composite || mode == ScreenMode::Vhs) cx = 2.0f;
        L.grid = {std::max(1.0f, float(designW) / cx), std::max(1.0f, float(designH) / cy)};
        L.cellPx = cx;
        return L;
    }
    L.scale = screen_scale(srcH, place.h, designW, designH);
    L.outW = designW * L.scale;
    L.outH = designH * L.scale;
    if (placed) {
        // The whole design-size image is the picture; its rows and cells are those of the low-resolution picture inside it.
        const float cw = float(srcW) / float(place.w), ch = float(srcH) / float(place.h);
        L.grid = {float(designW) * cw, float(designH) * ch};
        L.origin = {float(place.x) * cw, float(place.y) * ch};
        L.cellPx = float(place.w * L.scale) / float(srcW);
        return L;
    }
    L.rect = {float(place.x) / float(designW), float(place.y) / float(designH), float(place.w) / float(designW),
              float(place.h) / float(designH)};
    L.grid = {float(srcW), float(srcH)};
    L.cellPx = float(place.w * L.scale) / float(srcW);
    L.snap = true;
    return L;
}

}  // namespace fa::render
