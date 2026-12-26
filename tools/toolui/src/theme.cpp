// The built-in themes, their readability rules and the JSON form (fa/toolui/theme.h).
#include "fa/toolui/theme.h"

#include <algorithm>
#include <cmath>
#include <utility>

#include "fa/core/strings.h"

namespace fa::toolui {

namespace {

constexpr std::array<std::string_view, kColorRoles> kRoleNames = {
    "surface", "sunken",  "raised",  "hover",    "pressed",      "line",       "lineStrong",
    "text",    "textDim", "textOff", "selected", "selectedLine", "onSelected", "play",
    "onPlay",  "danger",  "ok",      "focus",    "shadow",       "checkerA",   "checkerB"};
static_assert(!kRoleNames.back().empty(), "one name per colour role");

constexpr std::array<std::string_view, kSyntaxColors> kSyntaxNames = {"keyword", "string",   "number",     "comment",
                                                                      "type",    "function", "punctuation"};
constexpr std::array<std::string_view, 5> kFontKeys = {"small", "body", "strong", "title", "display"};
constexpr std::array<std::string_view, 7> kSpaceKeys = {"x2", "x4", "x6", "x8", "x12", "x16", "x24"};
constexpr std::array<std::string_view, 4> kRadiusKeys = {"none", "small", "medium", "large"};
constexpr std::array<std::string_view, 7> kSizeKeys = {"control", "box", "switch", "bar", "grip", "name", "field"};

struct Rgb {
    std::uint32_t rgb;
    float a = 1.0f;
};

Theme built_in(const char* name, bool dark, const std::array<Rgb, kColorRoles>& colors,
               const std::array<std::uint32_t, kSyntaxColors>& syntax) {
    Theme t;
    t.name = name;
    t.dark = dark;
    for (std::size_t i = 0; i < kColorRoles; ++i) t.colors[i] = Color::hex(colors[i].rgb, colors[i].a);
    for (std::size_t i = 0; i < kSyntaxColors; ++i) t.syntax[i] = Color::hex(syntax[i], 1.0f);
    return t;
}

float linear(float c) { return c <= 0.04045f ? c / 12.92f : std::pow((c + 0.055f) / 1.055f, 2.4f); }
float luminance(const Color& c) { return 0.2126f * linear(c.r) + 0.7152f * linear(c.g) + 0.0722f * linear(c.b); }
// `top` as it looks on the opaque colour `under`.
Color over(const Color& top, const Color& under) {
    const float a = std::clamp(top.a, 0.0f, 1.0f);
    return {top.r * a + under.r * (1 - a), top.g * a + under.g * (1 - a), top.b * a + under.b * (1 - a), 1.0f};
}

std::string one_decimal(float v) {
    const int tenths = int(std::floor(v * 10.0f));  // never rounds a failing ratio up to the one it needs
    return std::to_string(tenths / 10) + "." + std::to_string(tenths % 10);
}

int hex_digit(char c) {
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    if (c >= 'A' && c <= 'F') return c - 'A' + 10;
    return -1;
}

bool parse_color(const std::string& text, Color& out) {
    if ((text.size() != 7 && text.size() != 9) || text[0] != '#') return false;
    float channel[4] = {0, 0, 0, 1};
    for (std::size_t i = 0; i < (text.size() - 1) / 2; ++i) {
        const int hi = hex_digit(text[1 + i * 2]);
        const int lo = hex_digit(text[2 + i * 2]);
        if (hi < 0 || lo < 0) return false;
        channel[i] = float(hi * 16 + lo) / 255.0f;
    }
    out = {channel[0], channel[1], channel[2], channel[3]};
    return true;
}

std::string color_text(const Color& c) {
    const std::uint32_t packed = c.to_rgba8();
    const int count = (packed >> 24) == 255 ? 3 : 4;
    std::string out = "#";
    for (int i = 0; i < count; ++i) {
        const std::uint32_t v = (packed >> (8 * i)) & 0xFFu;
        out += "0123456789abcdef"[v >> 4];
        out += "0123456789abcdef"[v & 15u];
    }
    return out;
}

// A key that came from the file, short enough to repeat in an error, with "/" and "~" as a JSON pointer writes them.
std::string pointer_token(const std::string& key) {
    std::string out;
    for (const char c : key) {
        if (out.size() >= 64) return out + "...";
        if (c == '~')
            out += "~0";
        else if (c == '/')
            out += "~1";
        else
            out += c;
    }
    return out;
}

template <class Names>
Error unknown_key(const std::string& pointer, const std::string& key, const Names& names) {
    std::vector<std::string> all;
    for (const auto& n : names) all.emplace_back(n);
    const std::string hint = did_you_mean(key.size() <= 64 ? std::string_view(key) : std::string_view(), all, 32);
    return make_error(pointer + "/" + pointer_token(key) + ": unknown key", hint);
}

Result<float> number_in(const Json& v, const std::string& pointer, float lo, float hi) {
    const std::string range = one_decimal(lo) + " to " + one_decimal(hi);
    if (!v.is_number()) return make_error(pointer + ": expected a number", "write a number from " + range);
    const double d = v.get<double>();
    if (!(d >= double(lo) && d <= double(hi)))
        return make_error(pointer + ": out of range", "write a number from " + range);
    return float(d);
}

template <std::size_t N>
Result<void> read_scale(const Json& v, const std::string& pointer, const std::array<std::string_view, N>& keys,
                        std::array<float, N>& out, float lo, float hi) {
    if (!v.is_object())
        return make_error(pointer + ": expected an object", "write {\"" + std::string(keys[1]) + "\": 12}");
    for (const auto& [key, value] : v.items()) {
        const auto found = std::find(keys.begin(), keys.end(), std::string_view(key));
        if (found == keys.end()) return unknown_key(pointer, key, keys);
        auto number = number_in(value, pointer + "/" + key, lo, hi);
        if (!number) return number.error();
        out[std::size_t(found - keys.begin())] = number.value();
    }
    return {};
}

}  // namespace

std::string_view role_name(ColorRole role) {
    return std::size_t(role) < kColorRoles ? kRoleNames[std::size_t(role)] : std::string_view();
}

std::optional<ColorRole> role_from_name(std::string_view name) {
    for (std::size_t i = 0; i < kColorRoles; ++i)
        if (kRoleNames[i] == name) return ColorRole(i);
    return std::nullopt;
}

Theme Theme::graphite() {
    // In the order of ColorRole.
    return built_in("graphite", true,
                    {{{0x1d1e20},         // surface
                      {0x161719},         // sunken
                      {0x27292c},         // raised
                      {0x2f3135},         // hover
                      {0x383b40},         // pressed
                      {0x34363a},         // line
                      {0x4a4d52},         // lineStrong
                      {0xe4e5e7},         // text
                      {0x9ea1a7},         // textDim
                      {0x66696e},         // textOff
                      {0xe5a53b},         // selected
                      {0xe5a53b},         // selectedLine
                      {0x17130a},         // onSelected
                      {0xe4e5e7},         // play
                      {0x17181a},         // onPlay
                      {0xf07c71},         // danger
                      {0x74c483},         // ok
                      {0xcfd3d9},         // focus
                      {0x000000, 0.45f},  // shadow
                      {0x2a2b2e},         // checkerA
                      {0x222326}}},       // checkerB
                    // In the order of the syntax colours.
                    {0xc49bd8, 0x8fc39a, 0xd99a8f, 0x8a8e96, 0x7fc1c9, 0x8fb4e8, 0xb4b7bd});
}

Theme Theme::light() {
    return built_in("light", false,
                    {{{0xf4f4f5},         // surface
                      {0xffffff},         // sunken
                      {0xffffff},         // raised
                      {0xe8e9eb},         // hover
                      {0xdcdee1},         // pressed
                      {0xd8dadd},         // line
                      {0xb9bcc1},         // lineStrong
                      {0x1b1c1f},         // text
                      {0x585c64},         // textDim
                      {0x989ca3},         // textOff
                      {0xf2b84b},         // selected
                      {0x8f5a00},         // selectedLine
                      {0x1b1c1f},         // onSelected
                      {0x1b1c1f},         // play
                      {0xf4f4f5},         // onPlay
                      {0xa81f18},         // danger
                      {0x1f6b2c},         // ok
                      {0x3a3d43},         // focus
                      {0x000000, 0.18f},  // shadow
                      {0xffffff},         // checkerA
                      {0xe2e3e6}}},       // checkerB
                    {0x7a2f9e, 0x1f6b2c, 0x9c3d2c, 0x61666f, 0x0f6570, 0x2456a6, 0x4a4d55});
}

int px(float logical, float scale) {
    if (!(logical > 0.0f) || !(scale > 0.0f)) return 0;
    const float v = std::floor(std::min(logical * scale, 1.0e6f) + 0.5f);
    return std::max(1, int(v));
}

float contrast_ratio(const Color& a, const Color& b) {
    const float x = luminance(a);
    const float y = luminance(b);
    return (std::max(x, y) + 0.05f) / (std::min(x, y) + 0.05f);
}

std::vector<std::string> theme_problems(const Theme& theme) {
    std::vector<std::string> out;
    const auto need = [&](ColorRole ink, ColorRole ground, float ratio) {
        const Color under = over(theme.color(ground), theme.color(ColorRole::Surface));
        const float have = contrast_ratio(over(theme.color(ink), under), under);
        if (have < ratio)
            out.push_back(std::string(role_name(ink)) + " on " + std::string(role_name(ground)) + " has contrast " +
                          one_decimal(have) + ":1 and needs " + one_decimal(ratio) + ":1");
    };
    using enum ColorRole;
    for (const ColorRole ground : {Surface, Sunken, Raised, Hover, Pressed}) {
        need(Text, ground, 4.5f);
        need(TextDim, ground, 3.0f);
    }
    for (const ColorRole ground : {Surface, Sunken, Raised}) {
        need(Danger, ground, 4.5f);
        need(Ok, ground, 4.5f);
        need(Focus, ground, 3.0f);
        need(SelectedLine, ground, 3.0f);
    }
    need(OnSelected, Selected, 4.5f);
    need(OnPlay, Play, 4.5f);
    // Code is read on the well of its field.
    const Color well = over(theme.color(Sunken), theme.color(Surface));
    for (std::size_t i = 0; i < kSyntaxColors; ++i) {
        const float have = contrast_ratio(over(theme.syntax[i], well), well);
        if (have < 3.0f)
            out.push_back("syntax " + std::string(kSyntaxNames[i]) + " on sunken has contrast " + one_decimal(have) +
                          ":1 and needs 3.0:1");
    }
    return out;
}

Result<Theme> theme_from_json(const Json& json) {
    if (!json.is_object())
        return make_error("the theme is not an object", "write {\"base\": \"dark\", \"colors\": {}}");
    constexpr std::array<std::string_view, 12> kKeys = {"base",      "name",       "colors",   "syntax",
                                                        "fonts",     "spaces",     "sizes",    "radii",
                                                        "lineWidth", "focusWidth", "iconSize", "shadowBlur"};
    for (const auto& [key, value] : json.items())
        if (std::find(kKeys.begin(), kKeys.end(), std::string_view(key)) == kKeys.end())
            return unknown_key("", key, kKeys);

    Theme theme = Theme::graphite();
    if (const auto it = json.find("base"); it != json.end()) {
        if (!it->is_string() ||
            (it->get_ref<const std::string&>() != "dark" && it->get_ref<const std::string&>() != "light"))
            return make_error("/base: not a base theme", "write \"dark\" or \"light\"");
        if (it->get_ref<const std::string&>() == "light") theme = Theme::light();
    }
    if (const auto it = json.find("name"); it != json.end()) {
        if (!it->is_string() || it->get_ref<const std::string&>().size() > 200)
            return make_error("/name: expected a text of at most 200 bytes", "write a short name");
        theme.name = it->get<std::string>();
    }
    if (const auto it = json.find("colors"); it != json.end()) {
        if (!it->is_object()) return make_error("/colors: expected an object", "write {\"surface\": \"#1d1e20\"}");
        for (const auto& [key, value] : it->items()) {
            const auto role = role_from_name(key);
            if (!role) return unknown_key("/colors", key, kRoleNames);
            if (!value.is_string() ||
                !parse_color(value.get_ref<const std::string&>(), theme.colors[std::size_t(*role)]))
                return make_error("/colors/" + key + ": not a colour", "write \"#rrggbb\" or \"#rrggbbaa\"");
        }
    }
    if (const auto it = json.find("syntax"); it != json.end()) {
        if (!it->is_object()) return make_error("/syntax: expected an object", "write {\"keyword\": \"#c49bd8\"}");
        for (const auto& [key, value] : it->items()) {
            const auto found = std::find(kSyntaxNames.begin(), kSyntaxNames.end(), std::string_view(key));
            if (found == kSyntaxNames.end()) return unknown_key("/syntax", key, kSyntaxNames);
            if (!value.is_string() || !parse_color(value.get_ref<const std::string&>(),
                                                   theme.syntax[std::size_t(found - kSyntaxNames.begin())]))
                return make_error("/syntax/" + key + ": not a colour", "write \"#rrggbb\" or \"#rrggbbaa\"");
        }
    }
    if (const auto it = json.find("fonts"); it != json.end()) {
        if (auto r = read_scale(*it, "/fonts", kFontKeys, theme.fonts, 6, 96); !r) return r.error();
    }
    if (const auto it = json.find("spaces"); it != json.end()) {
        if (auto r = read_scale(*it, "/spaces", kSpaceKeys, theme.spaces, 0, 128); !r) return r.error();
    }
    if (const auto it = json.find("radii"); it != json.end()) {
        if (auto r = read_scale(*it, "/radii", kRadiusKeys, theme.radii, 0, 64); !r) return r.error();
    }
    if (const auto it = json.find("sizes"); it != json.end()) {
        if (auto r = read_scale(*it, "/sizes", kSizeKeys, theme.sizes, 1, 2000); !r) return r.error();
    }
    const auto number = [&](const char* key, float lo, float hi, float& out) -> Result<void> {
        const auto it = json.find(key);
        if (it == json.end()) return {};
        auto v = number_in(*it, std::string("/") + key, lo, hi);
        if (!v) return v.error();
        out = v.value();
        return {};
    };
    if (auto r = number("lineWidth", 0.5f, 4, theme.lineWidth); !r) return r.error();
    if (auto r = number("focusWidth", 1, 8, theme.focusWidth); !r) return r.error();
    if (auto r = number("iconSize", 8, 64, theme.iconSize); !r) return r.error();
    if (auto r = number("shadowBlur", 0, 64, theme.shadowBlur); !r) return r.error();
    return theme;
}

Json theme_to_json(const Theme& theme) {
    Json out = Json::object();
    out["base"] = theme.dark ? "dark" : "light";
    out["name"] = theme.name;
    Json colors = Json::object();
    for (std::size_t i = 0; i < kColorRoles; ++i) colors[std::string(kRoleNames[i])] = color_text(theme.colors[i]);
    out["colors"] = std::move(colors);
    Json syntax = Json::object();
    for (std::size_t i = 0; i < kSyntaxColors; ++i) syntax[std::string(kSyntaxNames[i])] = color_text(theme.syntax[i]);
    out["syntax"] = std::move(syntax);
    const auto scale = [](const auto& keys, const auto& values) {
        Json o = Json::object();
        for (std::size_t i = 0; i < keys.size(); ++i) o[std::string(keys[i])] = values[i];
        return o;
    };
    out["fonts"] = scale(kFontKeys, theme.fonts);
    out["spaces"] = scale(kSpaceKeys, theme.spaces);
    out["radii"] = scale(kRadiusKeys, theme.radii);
    out["sizes"] = scale(kSizeKeys, theme.sizes);
    out["lineWidth"] = theme.lineWidth;
    out["focusWidth"] = theme.focusWidth;
    out["iconSize"] = theme.iconSize;
    out["shadowBlur"] = theme.shadowBlur;
    return out;
}

void ThemeState::changed(bool wasDark) {
    if (wasDark != dark()) ++generation_;
}

void ThemeState::set_follow_system(bool follow) {
    const bool was = dark();
    followSystem_ = follow;
    changed(was);
}

void ThemeState::set_system_dark(bool on) {
    const bool was = dark();
    systemDark_ = on;
    changed(was);
}

void ThemeState::set_dark(bool on) {
    const bool was = dark();
    chosenDark_ = on;
    changed(was);
}

Result<void> ThemeState::load_json(std::string_view text, std::string_view source) {
    constexpr std::size_t kMaxBytes = 64 * 1024;
    if (text.size() > kMaxBytes)
        return make_error(std::string(source) + ": the theme is larger than 64 KB", "keep only what differs");
    auto json = parse_json(text, source);
    if (!json) return json.error();
    auto theme = theme_from_json(json.value());
    if (!theme) return make_error(std::string(source) + ": " + theme.error().message, theme.error().hint);
    Theme& slot = theme.value().dark ? dark_ : light_;
    const bool shown = theme.value().dark == dark();
    slot = std::move(theme).value();
    if (shown) ++generation_;
    return {};
}

void ThemeState::reset() {
    dark_ = Theme::graphite();
    light_ = Theme::light();
    ++generation_;
}

}  // namespace fa::toolui
