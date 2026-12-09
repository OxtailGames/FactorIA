#include "fa/tooling/style_guide.h"

#include <algorithm>
#include <cmath>
#include <format>

#include "fa/core/asset_manifest.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "util.h"

namespace fa {

namespace {

// Names a person (or an AI) writes for where the light comes from, with the angle TOWARDS the light: counter-clockwise
// from +x, so "right" is 0, "top" 90, "left" 180 and "bottom" 270 (the y axis of the picture points down, the angle does not).
const std::vector<std::pair<std::string, double>> kLightNames = {
    {"right", 0},  {"upper-right", 45}, {"top", 90},     {"upper-left", 135},
    {"left", 180}, {"lower-left", 225}, {"bottom", 270}, {"lower-right", 315},
};
const std::vector<std::pair<std::string, double>> kLightAliases = {
    {"top-right", 45}, {"top-left", 135}, {"bottom-left", 225}, {"bottom-right", 315}, {"up", 90}, {"down", 270},
};

std::string normalize_light_name(std::string s) {
    s = to_lower(std::string(trim(s)));
    for (char& c : s)
        if (c == ' ' || c == '_') c = '-';
    return s;
}

double wrap_degrees(double d) {
    d = std::fmod(d, 360.0);
    return d < 0 ? d + 360.0 : d;
}

std::string num(double v) {
    std::string s = std::format("{:.4g}", v);
    return s;
}

struct Parser {
    StyleParse out;

    void problem(const std::string& pointer, std::string message, std::string hint) {
        out.problems.push_back({pointer, std::move(message), std::move(hint)});
    }

    void unknown_keys(const Json& obj, const std::string& base, const std::vector<std::string>& known) {
        for (auto it = obj.begin(); it != obj.end(); ++it) {
            if (std::find(known.begin(), known.end(), it.key()) != known.end()) continue;
            std::string hint = did_you_mean(it.key(), known);
            if (hint.empty()) hint = "Remove it.";
            problem(base + "/" + escape_json_token(it.key()), "Unknown key '" + it.key() + "'.", std::move(hint));
        }
    }

    static std::string escape_json_token(const std::string& key) { return tooling_detail::escape_token(key); }

    // `v` as a number in [lo, hi], or a problem and false.
    bool number(const Json& v, const std::string& pointer, double lo, double hi, const char* what,
                const std::string& example, double& out_) {
        if (!v.is_number()) {
            problem(pointer, std::format("{} must be a number, got {}.", what, describe_json_value(v)),
                    "Write it as " + example + ".");
            return false;
        }
        const double x = v.get<double>();
        if (!(x >= lo && x <= hi)) {
            problem(pointer, std::format("{} is {}, outside {} to {}.", what, num(x), num(lo), num(hi)),
                    "Write it as " + example + ".");
            return false;
        }
        out_ = x;
        return true;
    }

    void parse_outline(const Json& v) {
        const std::string base = "/style/outline";
        const std::string example = R"({"color": "#1a1c2c", "width": 1})";
        if (!v.is_object()) {
            problem(base, "style.outline must be an object, got " + describe_json_value(v),
                    "Write it as " + example + ".");
            return;
        }
        unknown_keys(v, base, {"color", "width"});
        StyleOutline o;
        bool ok = true;
        if (!v.contains("color")) {
            problem(base, "style.outline needs a `color`.", "Write it as " + example + ".");
            ok = false;
        } else if (!v["color"].is_string()) {
            problem(base + "/color",
                    "style.outline.color must be a colour string, got " + describe_json_value(v["color"]),
                    "Write \"#rrggbb\" or a colour name.");
            ok = false;
        } else {
            o.colorText = v["color"].get<std::string>();
            if (!parse_color(o.colorText, o.color)) {
                problem(base + "/color", "style.outline.color '" + o.colorText + "' is not a colour.",
                        "Write \"#rrggbb\" or a colour name.");
                ok = false;
            }
        }
        if (v.contains("width")) {
            if (!number(v["width"], base + "/width", 0.5, 64, "style.outline.width",
                        R"({"color": "#000000", "width": 1})", o.width))
                ok = false;
        }
        if (ok) out.guide.outline = o;
    }

    void parse_light(const Json& v) {
        const std::string base = "/style/lightDirection";
        if (v.is_number()) {
            out.guide.lightDirection = wrap_degrees(v.get<double>());
            return;
        }
        if (v.is_string()) {
            const std::string name = normalize_light_name(v.get<std::string>());
            for (const auto* table : {&kLightNames, &kLightAliases})
                for (const auto& [n, deg] : *table)
                    if (n == name) {
                        out.guide.lightDirection = deg;
                        out.guide.lightDirectionName = name;
                        return;
                    }
            std::vector<std::string> names;
            for (const auto& [n, deg] : kLightNames) names.push_back(n);
            problem(base, "style.lightDirection '" + v.get<std::string>() + "' is not a direction.",
                    did_you_mean(name, names) + " Or write degrees (0 = right, 90 = top, 180 = left, 270 = bottom).");
            return;
        }
        problem(base,
                "style.lightDirection must be a name such as \"upper-left\" or degrees, got " + describe_json_value(v),
                "Write \"upper-left\" or 135 (degrees towards the light, counter-clockwise from the right).");
    }

    void parse_range(const Json& v, const char* key) {
        const std::string base = std::string("/style/") + key;
        const std::string example = std::string("{\"min\": 0.1, \"max\": 0.9}");
        if (!v.is_object()) {
            problem(base, std::string("style.") + key + " must be an object, got " + describe_json_value(v),
                    "Write it as " + example + ".");
            return;
        }
        unknown_keys(v, base, {"min", "max"});
        StyleRange r;
        bool ok = true;
        for (const char* end : {"min", "max"}) {
            if (!v.contains(end)) continue;
            double x = 0;
            if (!number(v[end], base + "/" + end, 0, 1, (std::string("style.") + key + "." + end).c_str(), example, x))
                ok = false;
            else
                (std::string(end) == "min" ? r.min : r.max) = x;
        }
        if (ok && !r.min && !r.max) {
            problem(base, std::string("style.") + key + " needs `min`, `max` or both.", "Write it as " + example + ".");
            ok = false;
        }
        if (ok && r.min && r.max && *r.min > *r.max) {
            problem(base, std::format("style.{}.min ({}) is above max ({}).", key, num(*r.min), num(*r.max)),
                    "Swap them, or write min below max.");
            ok = false;
        }
        if (ok) (std::string(key) == "value" ? out.guide.value : out.guide.saturation) = r;
    }

    void parse_audio(const Json& v) {
        const std::string base = "/style/audio";
        const std::string example = R"({"loudnessLufs": {"music": -18, "sfx": -14, "ui": -20}, "toleranceLu": 3})";
        if (!v.is_object()) {
            problem(base, "style.audio must be an object, got " + describe_json_value(v),
                    "Write it as " + example + ".");
            return;
        }
        unknown_keys(v, base, {"loudnessLufs", "toleranceLu"});
        StyleAudio a;
        bool ok = true;
        if (v.contains("loudnessLufs")) {
            const Json& l = v["loudnessLufs"];
            if (!l.is_object()) {
                problem(base + "/loudnessLufs",
                        "style.audio.loudnessLufs must be an object of bus name to LUFS, got " + describe_json_value(l),
                        "Write it as " + example + ".");
                ok = false;
            } else {
                for (auto it = l.begin(); it != l.end(); ++it) {
                    double lufs = 0;
                    const std::string pointer = base + "/loudnessLufs/" + escape_json_token(it.key());
                    if (it.key().empty()) {
                        problem(pointer, "A bus name is empty.",
                                "Name the mixer bus: sfx, music, ui, master or a bus of factoria.json audio.buses.");
                        ok = false;
                    } else if (number(it.value(), pointer, -70, 0, ("style.audio.loudnessLufs." + it.key()).c_str(),
                                      example, lufs)) {
                        a.loudnessLufs[it.key()] = lufs;
                    } else {
                        ok = false;
                    }
                }
            }
        }
        if (v.contains("toleranceLu") && !number(v["toleranceLu"], base + "/toleranceLu", 0.5, 24,
                                                 "style.audio.toleranceLu", example, a.toleranceLu))
            ok = false;
        if (ok) out.guide.audio = a;
    }

    // "assets/style/hero.png" (rules every dimension) or {"path": ..., "authority": ["palette"], "note": "..."}.
    void parse_reference(const Json& e, const std::string& pointer) {
        StyleGuide& g = out.guide;
        const std::string example =
            R"("assets/style/hero.png" or {"path": "assets/style/mood.mpg", "authority": ["motion", "camera"], "note": "the pacing"})";
        StyleReference ref;
        bool bad =
            false;  // a mistake in `authority`: the entry is left out (a half-read authority would rule too much)
        if (e.is_string()) {
            ref.path = fs::normalize(e.get<std::string>());
        } else if (!e.is_object()) {
            problem(pointer,
                    "A reference must be a path string or {path, authority, note}, got " + describe_json_value(e),
                    "Write " + example + ".");
            return;
        } else {
            unknown_keys(e, pointer, {"path", "authority", "note"});
            if (!e.contains("path") || !e["path"].is_string() || fs::normalize(e["path"].get<std::string>()).empty()) {
                problem(pointer + "/path", "A reference needs a `path` (a project-relative picture or .mpg video).",
                        "Write " + example + ".");
                return;
            }
            ref.path = fs::normalize(e["path"].get<std::string>());
            if (e.contains("note")) {
                if (e["note"].is_string())
                    ref.note = e["note"].get<std::string>();
                else
                    problem(pointer + "/note",
                            "A reference note must be a string, got " + describe_json_value(e["note"]),
                            "Write \"note\": \"take the colours, not the shapes\".");
            }
            if (e.contains("authority")) {
                const Json& au = e["authority"];
                const std::vector<std::string> known(kReferenceAuthorities.begin(), kReferenceAuthorities.end());
                if (!au.is_array()) {
                    bad = true;
                    problem(pointer + "/authority",
                            "`authority` must be a list of dimensions, got " + describe_json_value(au),
                            "Write \"authority\": [\"look\", \"palette\"]; valid: look, palette, ui, motion, camera. "
                            "Leave it "
                            "out to rule every dimension.");
                } else {
                    for (std::size_t k = 0; k < au.size(); ++k) {
                        const std::string at = pointer + "/authority/" + std::to_string(k);
                        if (!au[k].is_string()) {
                            bad = true;
                            problem(at, "An authority must be a string, got " + describe_json_value(au[k]),
                                    "Valid: look, palette, ui, motion, camera.");
                            continue;
                        }
                        const std::string name = au[k].get<std::string>();
                        if (std::find(known.begin(), known.end(), name) == known.end()) {
                            bad = true;
                            problem(at, "Unknown authority '" + name + "'.",
                                    did_you_mean(name, known) + " Valid: look, palette, ui, motion, camera.");
                        } else if (std::find(ref.authority.begin(), ref.authority.end(), name) == ref.authority.end())
                            ref.authority.push_back(name);
                    }
                }
            }
        }
        if (bad) return;
        if (ref.path.empty()) {
            problem(pointer, "A reference path is empty.", "Write " + example + ".");
            return;
        }
        for (const StyleReference& other : g.references)
            if (style_reference_key(other.path) == style_reference_key(ref.path)) {
                problem(pointer, "The reference '" + ref.path + "' is listed twice.",
                        "Keep one entry per path and give it every authority it has.");
                return;
            }
        g.references.push_back(std::move(ref));
    }

    void parse(const Json& style) {
        static const std::vector<std::string> known = {
            "prompt", "references", "palette", "outline", "lightDirection", "texelsPerUnit",     "pixelArt",
            "value",  "saturation", "audio",   "ignore",  "roles",          "maxColorsPerSprite"};
        if (!style.is_object()) {
            problem("/style", "style must be an object, got " + describe_json_value(style),
                    "See docs/ASSETS.md, \"House style\".");
            return;
        }
        unknown_keys(style, "/style", known);
        StyleGuide& g = out.guide;
        if (style.contains("prompt")) {
            if (style["prompt"].is_string())
                g.prompt = style["prompt"].get<std::string>();
            else
                problem("/style/prompt", "style.prompt must be a string, got " + describe_json_value(style["prompt"]),
                        "Write the text that is appended to every image prompt.");
        }
        if (style.contains("references")) {
            const Json& r = style["references"];
            if (!r.is_array()) {
                problem("/style/references",
                        "style.references must be a list of paths or {path, authority}, got " + describe_json_value(r),
                        "Write [\"assets/style/hero.png\"].");
            } else {
                for (std::size_t i = 0; i < r.size(); ++i)
                    parse_reference(r[i], "/style/references/" + std::to_string(i));
            }
        }
        if (style.contains("palette")) {
            auto palette = load_palette(style["palette"]);
            if (palette)
                g.palette = std::move(*palette);
            else
                problem("/style/palette", "style.palette: " + palette.error().message, palette.error().hint);
        }
        if (style.contains("outline")) parse_outline(style["outline"]);
        if (style.contains("lightDirection")) parse_light(style["lightDirection"]);
        if (style.contains("texelsPerUnit")) {
            double x = 0;
            if (number(style["texelsPerUnit"], "/style/texelsPerUnit", 0.01, 4096, "style.texelsPerUnit",
                       "16 (texture pixels per world unit)", x))
                g.texelsPerUnit = x;
        }
        if (style.contains("pixelArt")) {
            if (style["pixelArt"].is_boolean())
                g.pixelArt = style["pixelArt"].get<bool>();
            else
                problem("/style/pixelArt",
                        "style.pixelArt must be true or false, got " + describe_json_value(style["pixelArt"]),
                        "Write \"pixelArt\": true.");
        }
        if (style.contains("maxColorsPerSprite")) {
            double x = 0;
            if (number(style["maxColorsPerSprite"], "/style/maxColorsPerSprite", 2, 256, "style.maxColorsPerSprite",
                       "16 (at most 16 distinct colours per picture)", x)) {
                if (x != std::floor(x))
                    problem("/style/maxColorsPerSprite",
                            "style.maxColorsPerSprite must be a whole number of colours, got " +
                                describe_json_value(style["maxColorsPerSprite"]),
                            "Write 16 (at most 16 distinct colours per picture).");
                else
                    g.maxColorsPerSprite = int(x);
            }
        }
        if (style.contains("value")) parse_range(style["value"], "value");
        if (style.contains("saturation")) parse_range(style["saturation"], "saturation");
        if (style.contains("audio")) parse_audio(style["audio"]);
        if (style.contains("ignore")) {
            const Json& r = style["ignore"];
            if (!r.is_array()) {
                problem("/style/ignore", "style.ignore must be a list of paths, got " + describe_json_value(r),
                        "Write [\"assets/ui/\", \"assets/fx/spark.png\"] (a folder ends in a slash).");
            } else {
                for (std::size_t i = 0; i < r.size(); ++i)
                    parse_ignore_entry(r[i], "/style/ignore/" + std::to_string(i));
            }
        }
        if (style.contains("roles")) parse_roles(style["roles"]);
    }

    static std::string normalized_pattern(const std::string& text) {
        return fs::normalize(text) + (ends_with(text, "/") ? "/" : "");
    }

    // "assets/ui/" (every rule), or {"path": "assets/fx/spark.png", "rules": ["texelsPerUnit", "outline"]} (only those).
    void parse_ignore_entry(const Json& e, const std::string& pointer) {
        StyleGuide& g = out.guide;
        if (e.is_string()) {
            g.ignore.push_back(normalized_pattern(e.get<std::string>()));
            return;
        }
        const std::string example = R"("assets/ui/" or {"path": "assets/fx/spark.png", "rules": ["texelsPerUnit"]})";
        if (!e.is_object()) {
            problem(pointer, "An ignored path must be a string or {path, rules}, got " + describe_json_value(e),
                    "Write " + example + ".");
            return;
        }
        unknown_keys(e, pointer, {"path", "rules"});
        if (!e.contains("path") || !e["path"].is_string() || e["path"].get<std::string>().empty()) {
            problem(pointer + "/path",
                    "An ignore entry needs a `path` (a file, a folder ending in a slash, or a glob).",
                    "Write " + example + ".");
            return;
        }
        StyleIgnoreRule rule;
        rule.path = normalized_pattern(e["path"].get<std::string>());
        bool ok = true;
        if (e.contains("rules")) {
            const Json& rs = e["rules"];
            if (!rs.is_array()) {
                problem(pointer + "/rules", "`rules` must be a list of rule names, got " + describe_json_value(rs),
                        "Write \"rules\": [\"texelsPerUnit\"]; leave it out to skip every rule.");
                ok = false;
            } else {
                for (std::size_t i = 0; i < rs.size(); ++i) {
                    const std::string at = pointer + "/rules/" + std::to_string(i);
                    if (!rs[i].is_string()) {
                        problem(at, "A rule name must be a string, got " + describe_json_value(rs[i]),
                                "Write \"texelsPerUnit\".");
                        ok = false;
                    } else if (const std::string name = rs[i].get<std::string>();
                               std::find(style_rule_names().begin(), style_rule_names().end(), name) ==
                               style_rule_names().end()) {
                        problem(at, "Unknown style rule '" + name + "'.", did_you_mean(name, style_rule_names()));
                        ok = false;
                    } else {
                        rule.rules.push_back(name);
                    }
                }
            }
        }
        if (!ok) return;
        if (rule.rules.empty())
            g.ignore.push_back(rule.path);
        else
            g.ignoreRules.push_back(std::move(rule));
    }

    // "roles": {"assets/ui/**": "ui", "assets/fx/*.png": "effect"}
    void parse_roles(const Json& v) {
        if (!v.is_object()) {
            problem("/style/roles",
                    "style.roles must be an object of path pattern to role, got " + describe_json_value(v),
                    R"(Write {"assets/ui/**": "ui"}; roles: ui, icon, effect.)");
            return;
        }
        for (auto it = v.begin(); it != v.end(); ++it) {
            const std::string pointer = "/style/roles/" + escape_json_token(it.key());
            if (!it.value().is_string()) {
                problem(pointer, "A role must be a string, got " + describe_json_value(it.value()),
                        "Use ui, icon or effect.");
            } else if (const std::string role = it.value().get<std::string>();
                       std::find(style_roles().begin(), style_roles().end(), role) == style_roles().end()) {
                problem(pointer, "Unknown role '" + role + "'.", did_you_mean(role, style_roles()));
            } else {
                out.guide.roles.emplace_back(normalized_pattern(it.key()), role);
            }
        }
    }
};

}  // namespace

const std::vector<std::pair<std::string, double>>& light_direction_names() { return kLightNames; }

std::string light_direction_label(double degrees) {
    const double d = wrap_degrees(degrees);
    const auto* best = &kLightNames[0];
    double bestDiff = 1e9;
    for (const auto& n : kLightNames) {
        const double diff = std::min(std::fabs(d - n.second), 360.0 - std::fabs(d - n.second));
        if (diff < bestDiff) {
            bestDiff = diff;
            best = &n;
        }
    }
    return best->first;
}

std::string style_reference_key(const std::string& normalizedPath) {
#if defined(_WIN32) || defined(__APPLE__)
    return to_lower(normalizedPath);
#else
    return normalizedPath;
#endif
}

std::string reference_brief_dir(const std::string& path) {
    const auto slash = path.find_last_of('/');
    std::string name = slash == std::string::npos ? path : path.substr(slash + 1);
    if (const auto dot = name.find_last_of('.'); dot != std::string::npos && dot > 0) name.resize(dot);
    constexpr std::size_t kMaxStem = 40;  // the hash after it keeps two long names apart
    for (char& c : name) {
        const bool ok =
            (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '-' || c == '_';
        if (!ok) c = '_';
    }
    if (name.size() > kMaxStem) name.resize(kMaxStem);  // after the mapping: every character is one ASCII byte
    if (name.empty()) name = "reference";
    std::uint32_t h = 2166136261u;
    for (unsigned char c : path) {
        h ^= c;
        h *= 16777619u;
    }
    return ".factoria/references/" + name + "-" + std::format("{:08x}", h);
}

bool StyleReference::rules(std::string_view dimension) const {
    return authority.empty() || std::find(authority.begin(), authority.end(), dimension) != authority.end();
}

std::vector<const StyleReference*> references_for(const StyleGuide& guide, std::string_view dimension) {
    std::vector<const StyleReference*> out;
    for (const StyleReference& r : guide.references)
        if (r.rules(dimension)) out.push_back(&r);
    return out;
}

bool StyleGuide::has_art_rules() const {
    return outline || lightDirection || texelsPerUnit || pixelArt || value || saturation || palette ||
           maxColorsPerSprite;
}

bool style_path_matches(const std::string& pattern, const std::string& path) {
    if (pattern.empty()) return false;
    if (pattern.find_first_of("*?") != std::string::npos) return glob_match(pattern, path);
    return pattern.back() == '/' ? path.rfind(pattern, 0) == 0 : path == pattern;
}

bool StyleGuide::ignores(const std::string& path) const {
    for (const std::string& p : ignore)
        if (style_path_matches(p, path)) return true;
    return false;
}

const std::vector<std::string>& style_roles() {
    static const std::vector<std::string> roles = {"ui", "icon", "effect"};
    return roles;
}

const std::vector<std::string>& style_rule_names() {
    static const std::vector<std::string> names = {
        "outline",           "outline.color",    "outline.width", "value",
        "value.min",         "value.max",        "saturation",    "saturation.min",
        "saturation.max",    "lightDirection",   "texelsPerUnit", "pixelArt",
        "pixelArt.edges",    "pixelArt.colours", "palette",       "palette.offShare",
        "maxColorsPerSprite"};
    return names;
}

std::vector<std::string> style_role_skips(const std::string& role) {
    // A picture on the interface or an icon is not on a mesh and is shaded as its artist wishes; an effect lights itself.
    if (role == "ui" || role == "icon") return {"texelsPerUnit", "lightDirection"};
    if (role == "effect") return {"texelsPerUnit", "lightDirection", "outline", "value", "saturation"};
    return {};
}

bool style_rule_matches(const std::string& name, const std::string& rule) {
    return rule == name ||
           (rule.size() > name.size() && rule.compare(0, name.size(), name) == 0 && rule[name.size()] == '.');
}

StyleParse parse_style(const Json& style) {
    Parser p;
    p.parse(style);
    return std::move(p.out);
}

StyleParse load_style_guide() {
    const Json manifest = assets::manifest();
    if (!manifest.is_object() || !manifest.contains("style")) return {};
    return parse_style(manifest["style"]);
}

StyleParse load_style_guide(const std::string& projectDir) {
    tooling_detail::ProjectRootScope root(projectDir);
    return load_style_guide();
}

}  // namespace fa
