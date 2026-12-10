// ui.lint: the generic "AI look" of game menus (default font, one text size, a stack of identical buttons, low contrast,
// uneven spacing, colours outside the palette), measured on the laid-out scenes against the `## UI` section of DESIGN.md.
// Scenes are loaded into a temporary World like project.validate does (no engine instance), laid out at the project's design
// size with the approximate text measure the engine uses without a renderer.
#include "fa/tooling/ui_lint.h"

#include <algorithm>
#include <cctype>
#include <cstdint>
#include <cstdio>
#include <cmath>
#include <cstdlib>
#include <filesystem>
#include <map>
#include <set>
#include <sstream>
#include <tuple>

#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/runtime/project.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/ui_rect.h"
#include "fa/scene/world.h"
#include "fa/tooling/colour_contrast.h"
#include "fa/ui/ui.h"
#include "util.h"

namespace fa {

namespace stdfs = std::filesystem;

namespace {

constexpr double kDefaultContrast = 4.5;

std::string strip(std::string_view s) {
    std::size_t a = 0, b = s.size();
    while (a < b && std::isspace(static_cast<unsigned char>(s[a]))) ++a;
    while (b > a && std::isspace(static_cast<unsigned char>(s[b - 1]))) --b;
    return std::string(s.substr(a, b - a));
}

// "12", "12.5", "12px": the number, or nothing.
bool parse_number(std::string_view text, double& out) {
    std::string s = strip(text);
    if (s.size() > 2 && s.compare(s.size() - 2, 2, "px") == 0) s = strip(s.substr(0, s.size() - 2));
    if (s.empty()) return false;
    char* end = nullptr;
    out = std::strtod(s.c_str(), &end);
    return end && *end == '\0' && std::isfinite(out);
}

std::vector<std::string> split_list(std::string_view text) {
    std::vector<std::string> out;
    std::string cur;
    for (char c : text) {
        if (c == ',') {
            out.push_back(strip(cur));
            cur.clear();
        } else {
            cur += c;
        }
    }
    out.push_back(strip(cur));
    out.erase(std::remove_if(out.begin(), out.end(), [](const std::string& s) { return s.empty(); }), out.end());
    return out;
}

std::string unquote(std::string s) {
    s = strip(s);
    while (s.size() >= 2 && ((s.front() == '`' && s.back() == '`') || (s.front() == '"' && s.back() == '"') ||
                             (s.front() == '\'' && s.back() == '\'')))
        s = strip(s.substr(1, s.size() - 2));
    return s;
}

bool parse_hex_colour(std::string_view text, int& r, int& g, int& b) {
    std::string s = strip(text);
    if (s.size() != 7 || s[0] != '#') return false;
    for (std::size_t i = 1; i < 7; ++i)
        if (!std::isxdigit(static_cast<unsigned char>(s[i]))) return false;
    r = int(std::strtol(s.substr(1, 2).c_str(), nullptr, 16));
    g = int(std::strtol(s.substr(3, 2).c_str(), nullptr, 16));
    b = int(std::strtol(s.substr(5, 2).c_str(), nullptr, 16));
    return true;
}

std::string hex_of(int r, int g, int b) {
    char buf[8];
    std::snprintf(buf, sizeof buf, "#%02x%02x%02x", r, g, b);
    return buf;
}

// A number for a message: at most one decimal, no trailing zero.
std::string num(double v) {
    std::ostringstream o;
    o.setf(std::ios::fixed);
    o.precision(1);
    o << std::round(v * 10.0) / 10.0;
    std::string s = o.str();
    if (s.size() > 2 && s.compare(s.size() - 2, 2, ".0") == 0) s.resize(s.size() - 2);
    return s == "-0" ? "0" : s;
}

// A ratio with two decimals (4.46 must not read as 4.5).
std::string two(double v) {
    char buf[32];
    std::snprintf(buf, sizeof buf, "%.2f", v);
    return buf;
}

std::string join(const std::vector<std::string>& v, const char* sep = ", ") {
    std::string out;
    for (const std::string& s : v) out += (out.empty() ? "" : sep) + s;
    return out;
}

}  // namespace

const std::vector<std::string>& ui_design_keys() {
    static const std::vector<std::string> keys = {"heading font",    "body font", "type scale",      "spacing unit",
                                                  "button variants", "palette",   "minimum contrast"};
    return keys;
}

UiDesignParse parse_ui_design(std::string_view markdown) {
    UiDesignParse out;
    std::vector<std::string> lines;
    {
        if (markdown.substr(0, 3) == "\xEF\xBB\xBF") markdown.remove_prefix(3);  // a UTF-8 byte order mark
        std::string cur;
        for (char c : markdown) {
            if (c == '\n') {
                lines.push_back(cur);
                cur.clear();
            } else if (c != '\r') {
                cur += c;
            }
        }
        lines.push_back(cur);
    }
    bool inSection = false, inComment = false;
    std::set<std::string> seen;
    auto issue = [&](int line, std::string message, std::string hint) {
        out.issues.push_back({line, std::move(message), std::move(hint)});
    };
    for (std::size_t i = 0; i < lines.size(); ++i) {
        const int lineNo = int(i) + 1;
        std::string line = strip(lines[i]);
        if (inComment) {
            const std::size_t end = line.find("-->");
            if (end == std::string::npos) continue;
            inComment = false;
            line = strip(line.substr(end + 3));
        }
        // Comments may sit before text on a line; text after `-->` still counts.
        while (true) {
            const std::size_t open = line.find("<!--");
            if (open == std::string::npos) break;
            const std::size_t close = line.find("-->", open + 4);
            if (close == std::string::npos) {
                line = strip(line.substr(0, open));
                inComment = true;
                break;
            }
            line = strip(line.substr(0, open) + " " + line.substr(close + 3));
        }
        if (!line.empty() && line[0] == '#') {
            const std::size_t firstText = line.find_first_not_of('#');
            std::string h = firstText == std::string::npos ? std::string() : to_lower(strip(line.substr(firstText)));
            const bool isSection = line.rfind("## ", 0) == 0 && h == "ui";
            if (isSection) {
                inSection = true;
                out.design.present = true;
            } else if (firstText == std::string::npos || firstText < 3) {
                inSection = false;  // a `#` or `##` heading ends the section; a `### sub` heading inside it does not
            }
            continue;
        }
        if (!inSection || line.empty()) continue;
        if (line.rfind("- ", 0) == 0 || line.rfind("* ", 0) == 0) line = strip(line.substr(2));
        const std::size_t colon = line.find(':');
        if (colon == std::string::npos) {
            issue(lineNo, "Expected `key: value` under `## UI`, got '" + line + "'.",
                  "Write one setting per line, e.g. `spacing unit: 8`. Keys: " + join(ui_design_keys()) + ".");
            continue;
        }
        std::string key = to_lower(strip(line.substr(0, colon)));
        for (char& c : key)
            if (c == '-' || c == '_') c = ' ';
        const std::string value = strip(line.substr(colon + 1));
        const auto& keys = ui_design_keys();
        if (std::find(keys.begin(), keys.end(), key) == keys.end()) {
            issue(lineNo, "Unknown key '" + key + "' under `## UI`.",
                  did_you_mean(key, keys) + " Keys: " + join(keys) + ".");
            continue;
        }
        if (!seen.insert(key).second) {
            issue(lineNo, "The key '" + key + "' is written twice under `## UI`.", "Keep one line for it.");
            continue;
        }
        if (value.empty()) {
            issue(lineNo, "'" + key + "' has no value.", "Write `" + key + ": <value>` or delete the line.");
            continue;
        }
        if (key == "heading font" || key == "body font") {
            const std::string font = unquote(value);
            const std::string lower = to_lower(font);
            if (!ends_with(lower, ".ttf") && !ends_with(lower, ".otf"))
                issue(lineNo, "'" + key + "' must be the project path of a .ttf or .otf file, got '" + font + "'.",
                      "Example: `" + key + ": assets/fonts/Heading.ttf`.");
            else
                (key == "heading font" ? out.design.headingFont : out.design.bodyFont) = font;
        } else if (key == "type scale") {
            std::vector<float> sizes;
            bool bad = false;
            for (const std::string& part : split_list(value)) {
                double v = 0;
                if (!parse_number(part, v) || v <= 0 || v > 512) {
                    issue(lineNo, "'type scale' has '" + part + "', which is not a size in px (1 to 512).",
                          "Example: `type scale: 14, 18, 24, 40`.");
                    bad = true;
                    break;
                }
                sizes.push_back(float(v));
            }
            if (!bad) {
                std::sort(sizes.begin(), sizes.end());
                sizes.erase(std::unique(sizes.begin(), sizes.end()), sizes.end());
                out.design.typeScale = sizes;
            }
        } else if (key == "spacing unit") {
            double v = 0;
            if (!parse_number(value, v) || v <= 0 || v > 128)
                issue(lineNo, "'spacing unit' must be a size in px above 0 and up to 128, got '" + value + "'.",
                      "Example: `spacing unit: 8`.");
            else
                out.design.spacingUnit = float(v);
        } else if (key == "button variants") {
            for (const std::string& v : split_list(value)) out.design.buttonVariants.push_back(to_lower(v));
        } else if (key == "palette") {
            for (const std::string& entry : split_list(value)) {
                const std::size_t eq = entry.find('=');
                UiDesignColour c;
                if (eq == std::string::npos || !parse_hex_colour(entry.substr(eq + 1), c.r, c.g, c.b) ||
                    strip(entry.substr(0, eq)).empty()) {
                    issue(lineNo, "'palette' entry '" + entry + "' is not `name=#rrggbb`.",
                          "Example: `palette: ink=#101820, paper=#f4efe6, accent=#e4572e`.");
                    continue;
                }
                c.name = strip(entry.substr(0, eq));
                out.design.palette.push_back(c);
            }
        } else if (key == "minimum contrast") {
            double v = 0;
            std::string s = value;
            if (s.size() > 2 && s.compare(s.size() - 2, 2, ":1") == 0) s.resize(s.size() - 2);
            if (!parse_number(s, v) || v < 1 || v > 21)
                issue(lineNo, "'minimum contrast' must be a WCAG ratio from 1 to 21, got '" + value + "'.",
                      "Example: `minimum contrast: 4.5` (4.5 is the WCAG AA level for body text).");
            else
                out.design.minContrast = v;
        }
    }
    return out;
}

namespace {

struct Finding {
    std::string scene, entity, path, rule, severity, measured, expected, fix;
    float rect[4] = {0, 0, 0, 0};
};

struct Rc {
    float x = 0, y = 0, w = 0, h = 0;
    bool valid = false;
};

// "Menu/Options/Back": the names of the entity and its ancestors (the id when an entity has no name).
std::string path_of(const World& w, Entity e) {
    std::vector<std::string> parts;
    for (Entity cur = e; cur != kNullEntity && w.alive(cur); cur = w.parent(cur)) {
        const EntityInfo& info = w.info(cur);
        parts.push_back(!info.name.empty() ? info.name : info.id);
    }
    std::reverse(parts.begin(), parts.end());
    return join(parts, "/");
}

int to8(float c) { return std::clamp(int(std::lround(c * 255.0f)), 0, 255); }

// A label-carrying widget or screen Text, with the style the rules look at.
struct Item {
    Entity e;
    std::string kind;  // "Text", "Button", "Toggle", "Slider"
    float fontSize = 0;
    std::string font;
    bool bold = false;
    Color fg;
};

struct SceneLint {
    const UiDesign& design;
    const std::string& scene;
    World& world;
    Vec2 designSize;
    std::map<std::uint64_t, Rc> rects;  // Entity::bits() -> laid-out rectangle
    std::vector<Finding> findings;
    Color clear{0.0f, 0.0f, 0.0f, 1.0f};

    Rc rect_of(Entity e) const {
        const auto it = rects.find(e.bits());
        return it == rects.end() ? Rc{} : it->second;
    }

    void add(Entity e, const char* rule, const char* severity, std::string measured, std::string expected,
             std::string fix) {
        Finding f;
        f.scene = scene;
        f.entity = world.info(e).id;
        f.path = path_of(world, e);
        f.rule = rule;
        f.severity = severity;
        f.measured = std::move(measured);
        f.expected = std::move(expected);
        f.fix = std::move(fix);
        const Rc r = rect_of(e);
        f.rect[0] = r.x;
        f.rect[1] = r.y;
        f.rect[2] = r.w;
        f.rect[3] = r.h;
        findings.push_back(std::move(f));
    }

    // The nearest ancestor (or `e` itself when `self`) with a visible fill. Returns false when the background cannot be
    // known (a texture) ; `bg` is then untouched.
    bool background(Entity e, bool self, Color& bg) const {
        Color base = clear;
        for (Entity cur = self ? e : world.parent(e); cur != kNullEntity && world.alive(cur); cur = world.parent(cur)) {
            const UiBox* b = ui_box(world, cur);
            if (!b || b->color.a < 0.1f) continue;
            if (!b->texture.empty()) return false;
            const float a = std::clamp(b->color.a, 0.0f, 1.0f);
            bg = {b->color.r * a + base.r * (1 - a), b->color.g * a + base.g * (1 - a),
                  b->color.b * a + base.b * (1 - a), 1.0f};
            return true;
        }
        bg = base;
        return true;
    }

    static double luminance(const Color& c) { return colour::relative_luminance(to8(c.r), to8(c.g), to8(c.b)); }

    std::string palette_names() const {
        std::vector<std::string> names;
        for (const UiDesignColour& c : design.palette) names.push_back(c.name + " " + hex_of(c.r, c.g, c.b));
        return join(names);
    }

    void check_palette(Entity e, const char* field, const Color& c) {
        if (design.palette.empty()) return;
        const int r = to8(c.r), g = to8(c.g), b = to8(c.b);
        const UiDesignColour* nearest = nullptr;
        long best = -1;
        for (const UiDesignColour& p : design.palette) {
            if (std::abs(p.r - r) <= 2 && std::abs(p.g - g) <= 2 && std::abs(p.b - b) <= 2) return;
            const long d = long(p.r - r) * (p.r - r) + long(p.g - g) * (p.g - g) + long(p.b - b) * (p.b - b);
            if (best < 0 || d < best) {
                best = d;
                nearest = &p;
            }
        }
        add(e, "palette", "warning", std::string(field) + " " + hex_of(r, g, b),
            "a colour of the palette: " + palette_names(),
            "Set " + std::string(field) + " to " + nearest->name + " " + hex_of(nearest->r, nearest->g, nearest->b) +
                " (the closest) or another palette colour, or add this colour to the palette in DESIGN.md if it "
                "belongs.");
    }

    void run() {
        // The scene's primary camera clear colour is the base every translucent fill sits on.
        world.each<Camera>([&](Entity, Camera& cam) {
            if (cam.primary) clear = cam.clearColor;
        });

        std::vector<Item> items;
        std::map<std::uint64_t, std::vector<Entity>> childrenOf;  // parent bits -> widgets
        for (Entity e : world.entities()) {
            if (!world.active_in_hierarchy(e)) continue;
            if (const Text* t = world.get<Text>(e); t && t->space == RenderSpace::Screen)
                items.push_back({e, "Text", t->fontSize, t->font, t->bold, t->color});
            if (const Button* b = world.get<Button>(e))
                items.push_back({e, "Button", b->fontSize, b->font, b->bold, b->textColor});
            else if (const Toggle* b2 = world.get<Toggle>(e))
                items.push_back({e, "Toggle", b2->fontSize, b2->font, b2->bold, b2->textColor});
            else if (const Slider* s = world.get<Slider>(e))
                items.push_back({e, "Slider", s->fontSize, s->font, s->bold, s->textColor});
            if (ui_kind(world, e) != UiKind::None && world.parent(e) != kNullEntity)
                childrenOf[world.parent(e).bits()].push_back(e);
        }

        // Fonts.
        std::vector<std::string> fonts;
        if (!design.headingFont.empty()) fonts.push_back(fs::normalize(design.headingFont));
        if (!design.bodyFont.empty()) fonts.push_back(fs::normalize(design.bodyFont));
        for (const Item& it : items) {
            if (it.font.empty()) {
                add(it.e, "default-font", "warning", it.kind + " uses the engine's default font",
                    fonts.empty() ? "a font chosen for the game" : "the font of DESIGN.md: " + join(fonts),
                    fonts.empty() ? "Add a .ttf/.otf to assets/fonts/ and set `font` on every label (a heading and a "
                                    "body font), and "
                                    "write them in DESIGN.md under `## UI`."
                                  : "Set `font` to " + join(fonts, " or ") + ".");
            } else if (!fonts.empty() && std::find(fonts.begin(), fonts.end(), fs::normalize(it.font)) == fonts.end()) {
                const std::string norm = fs::normalize(it.font);
                bool caseOnly = false;
                for (const std::string& f : fonts) caseOnly = caseOnly || to_lower(f) == to_lower(norm);
                add(it.e, "font-not-in-design", "warning",
                    "font '" + it.font + "'" +
                        (caseOnly ? " differs only in capitalization from the design's font (a "
                                    "different file on Linux and macOS)"
                                  : ""),
                    "one of the fonts of DESIGN.md: " + join(fonts),
                    "Set `font` to " + join(fonts, " or ") + ", or add this font to DESIGN.md if it belongs.");
            }
        }

        // Type scale.
        if (!design.typeScale.empty()) {
            std::vector<std::string> sizes;
            for (float s : design.typeScale) sizes.push_back(num(s));
            for (const Item& it : items) {
                bool on = false;
                float nearest = design.typeScale.front();
                for (float s : design.typeScale) {
                    if (std::fabs(s - it.fontSize) <= 0.5f) on = true;
                    if (std::fabs(s - it.fontSize) < std::fabs(nearest - it.fontSize)) nearest = s;
                }
                if (!on)
                    add(it.e, "type-scale", "warning", num(it.fontSize) + " px",
                        "one of the type scale: " + join(sizes),
                        "Set `fontSize` to " + num(nearest) + " (the closest size of the scale).");
            }
        }

        // Hierarchy: texts of one size, or a title that is not larger or bolder than the body.
        bool flat = false;
        if (items.size() >= 3) {
            flat = std::all_of(items.begin(), items.end(), [&](const Item& i) {
                return std::fabs(i.fontSize - items.front().fontSize) < 0.01f && i.bold == items.front().bold;
            });
            if (flat)
                add(items.front().e, "no-hierarchy", "warning",
                    std::to_string(items.size()) + " texts, all " + num(items.front().fontSize) + " px" +
                        (items.front().bold ? " bold" : ""),
                    "a title larger (or bolder) than the body text",
                    "Make the title two steps larger on the type scale (or bold) and keep the body at one size.");
        }
        if (!flat) {
            for (const Item& t : items) {
                if (t.kind != "Text") continue;
                const std::string lower = to_lower(world.info(t.e).id + " " + world.info(t.e).name);
                if (lower.find("title") == std::string::npos && lower.find("heading") == std::string::npos &&
                    lower.find("header") == std::string::npos)
                    continue;
                float bodyMax = 0;
                bool bodyBold = false, any = false;
                for (const Item& o : items) {
                    if (o.e == t.e) continue;
                    any = true;
                    bodyMax = std::max(bodyMax, o.fontSize);
                    bodyBold = bodyBold || o.bold;
                }
                if (any && t.fontSize <= bodyMax && !(t.bold && !bodyBold))
                    add(t.e, "no-hierarchy", "warning",
                        "title " + num(t.fontSize) + " px, body up to " + num(bodyMax) + " px, " +
                            (t.bold ? "bold" : "not bold"),
                        "a title larger or bolder than the body text",
                        "Raise the title's fontSize above " + num(bodyMax) +
                            " px (a larger step of the type scale) or "
                            "set `bold`.");
            }
        }

        // Contrast.
        const double minContrast = design.minContrast > 0 ? design.minContrast : kDefaultContrast;
        for (const Item& it : items) {
            Color bg;
            if (!background(it.e, it.kind == "Button", bg)) continue;
            const double ratio = std::round(colour::contrast_ratio(luminance(it.fg), luminance(bg)) * 100.0) / 100.0;
            if (ratio + 1e-9 >= minContrast) continue;
            const bool lightBg = luminance(bg) > 0.18;
            add(it.e, "contrast", "warning",
                "contrast " + two(ratio) + ":1 (" + hex_of(to8(it.fg.r), to8(it.fg.g), to8(it.fg.b)) + " on " +
                    hex_of(to8(bg.r), to8(bg.g), to8(bg.b)) + ")",
                "at least " + two(minContrast) + ":1",
                std::string("Use a ") + (lightBg ? "darker" : "lighter") + " text colour (" +
                    (lightBg ? "#111111" : "#ffffff") + " passes on this background) or change the background.");
        }

        // A centred vertical stack of 3+ buttons that all look the same: nothing says which one matters.
        for (const auto& [parentBits, kids] : childrenOf) {
            std::vector<Entity> buttons;
            for (Entity k : kids)
                if (world.get<Button>(k) && rect_of(k).valid && rect_of(k).w > 0 && rect_of(k).h > 0)
                    buttons.push_back(k);
            if (buttons.size() < 3) continue;
            const Entity parent = Entity::from_bits(parentBits);
            const Rc pr = rect_of(parent);
            const float centreX = pr.valid ? pr.x + pr.w / 2 : designSize.x / 2;
            const Button* first = world.get<Button>(buttons.front());
            bool same = true, centred = true;
            for (Entity k : buttons) {
                const Button* b = world.get<Button>(k);
                const Rc r = rect_of(k);
                same =
                    same && std::fabs(b->size.x - first->size.x) < 0.5f &&
                    std::fabs(b->size.y - first->size.y) < 0.5f && std::fabs(b->fontSize - first->fontSize) < 0.01f &&
                    b->bold == first->bold && std::fabs(b->color.r - first->color.r) < 0.01f &&
                    std::fabs(b->color.g - first->color.g) < 0.01f && std::fabs(b->color.b - first->color.b) < 0.01f &&
                    std::fabs(b->textColor.r - first->textColor.r) < 0.01f &&
                    std::fabs(b->textColor.g - first->textColor.g) < 0.01f &&
                    std::fabs(b->textColor.b - first->textColor.b) < 0.01f;
                centred = centred && std::fabs(r.x + r.w / 2 - centreX) <= 2.0f;
            }
            if (!same || !centred) continue;
            std::sort(buttons.begin(), buttons.end(), [&](Entity a, Entity b) { return rect_of(a).y < rect_of(b).y; });
            bool stacked = true;
            for (std::size_t i = 1; i < buttons.size(); ++i)
                stacked =
                    stacked && rect_of(buttons[i]).y >= rect_of(buttons[i - 1]).y + rect_of(buttons[i - 1]).h - 0.5f;
            if (!stacked) continue;
            add(buttons.front(), "button-stack", "warning",
                std::to_string(buttons.size()) + " centred buttons stacked, same size " + num(first->size.x) + " x " +
                    num(first->size.y) + " and same style, none primary",
                "one primary action that looks different from the others",
                design.buttonVariants.empty()
                    ? "Make the main action stand out (an accent colour or a larger size) and give the rest a quieter "
                      "style; list the variants in DESIGN.md (`button variants: primary, secondary, quiet`)."
                    : "Style the main action as the '" + design.buttonVariants.front() + "' variant of DESIGN.md (" +
                          join(design.buttonVariants) + ") and the others as the quieter ones.");
        }

        // Spacing between siblings.
        for (const auto& [parentBits, kids] : childrenOf) {
            std::vector<Entity> sib;
            for (Entity k : kids) {
                const Rc r = rect_of(k);
                if (r.valid && r.w > 0 && r.h > 0) sib.push_back(k);
            }
            if (sib.size() < 2) continue;
            auto overlaps = [](float a0, float a1, float b0, float b1) { return a0 < b1 && b0 < a1; };
            bool column = true, row = true;
            const Rc f = rect_of(sib.front());
            for (Entity k : sib) {
                const Rc r = rect_of(k);
                column = column && overlaps(r.x, r.x + r.w, f.x, f.x + f.w);
                row = row && overlaps(r.y, r.y + r.h, f.y, f.y + f.h);
            }
            if (column == row) continue;  // neither a clear column nor a clear row (or one item on top of another)
            std::sort(sib.begin(), sib.end(), [&](Entity a, Entity b) {
                return column ? rect_of(a).y < rect_of(b).y : rect_of(a).x < rect_of(b).x;
            });
            std::vector<double> gaps;
            bool overlapping = false;
            for (std::size_t i = 1; i < sib.size(); ++i) {
                const Rc a = rect_of(sib[i - 1]), b = rect_of(sib[i]);
                const double gap = column ? double(b.y) - (a.y + a.h) : double(b.x) - (a.x + a.w);
                if (gap < -0.5) overlapping = true;
                gaps.push_back(gap);
            }
            if (overlapping) continue;
            std::vector<std::string> shown;
            for (double g : gaps) shown.push_back(num(g));
            const Entity parent = Entity::from_bits(parentBits);
            const double lo = *std::min_element(gaps.begin(), gaps.end());
            const double hi = *std::max_element(gaps.begin(), gaps.end());
            const Entity at = sib.front();
            if (gaps.size() >= 2 && hi - lo > 1.0) {
                add(parent, "uneven-spacing", "warning", "gaps of " + join(shown) + " px between siblings",
                    "equal gaps (within 1 px)",
                    "Use one `spacing` on the parent Panel with layout column/row instead of positioning each widget "
                    "by "
                    "hand.");
                continue;
            }
            if (design.spacingUnit > 0) {
                const double u = design.spacingUnit;
                bool off = false;
                for (double g : gaps) {
                    const double rem = std::fmod(std::fabs(g), u);
                    off = off || (rem > 1.0 && u - rem > 1.0);
                }
                if (off)
                    add(gaps.size() >= 2 ? parent : at, "spacing-unit", "info", "gaps of " + join(shown) + " px",
                        "multiples of " + num(u) + " px",
                        "Set the Panel `spacing` (and the padding) to a multiple of " + num(u) + " px.");
            }
        }

        // Palette.
        for (const Item& it : items) {
            if (it.kind == "Text") {
                check_palette(it.e, "color", it.fg);
            } else {
                check_palette(it.e, "textColor", it.fg);
            }
        }
        for (Entity e : world.entities()) {
            if (!world.active_in_hierarchy(e)) continue;
            const UiBox* b = ui_box(world, e);
            if (b && b->color.a >= 0.1f) check_palette(e, "color", b->color);
        }
    }
};

}  // namespace

Json ui_lint_project(const std::string& projectDir, const std::string& scene, const std::string& designFile) {
    const stdfs::path dir(projectDir);
    const std::string designName = designFile.empty() ? "DESIGN.md" : designFile;
    UiDesign design;
    std::vector<std::string> notes;
    const std::string howTo =
        "Write a `## UI` section in DESIGN.md (`factoria new` creates a commented one) with lines such as `heading "
        "font: "
        "assets/fonts/Heading.ttf`, `body font: assets/fonts/Body.ttf`, `type scale: 14, 18, 24, 40`, `spacing unit: "
        "8`, "
        "`button variants: primary, secondary, quiet`, `palette: ink=#101820, paper=#f4efe6, accent=#e4572e`, `minimum "
        "contrast: 4.5`.";
    bool designFound = false;
    {
        const auto text = tooling_detail::read_file(dir / fs::path_from_utf8(designName));
        if (!text) {
            if (!designFile.empty())
                throw CommandError("not_found", "Design file '" + designName + "' not found in the project.",
                                   "Pass a project-relative path, or leave `design` out to read DESIGN.md.");
            notes.push_back("No DESIGN.md: the rules that compare against it (font-not-in-design, type-scale, "
                            "spacing-unit, palette) did not run, and the others use the engine's defaults (contrast " +
                            num(kDefaultContrast) + ":1). " + howTo);
        } else {
            designFound = true;
            UiDesignParse parsed = parse_ui_design(*text);
            // A line that cannot be read does not stop the lint: it is a note, and the lines that read fine still count.
            for (const UiDesignIssue& i : parsed.issues)
                notes.push_back(designName + ":" + std::to_string(i.line) + ": " + i.message + " " + i.hint +
                                " The line was ignored.");
            design = parsed.design;
            if (!design.present)
                notes.push_back(designName +
                                " has no `## UI` section: the rules that compare against it did not run. " + howTo);
            else if (parsed.issues.empty() && design.headingFont.empty() && design.bodyFont.empty() &&
                     design.typeScale.empty() && design.spacingUnit <= 0 && design.buttonVariants.empty() &&
                     design.palette.empty() && design.minContrast <= 0)
                notes.push_back("The `## UI` section of " + designName +
                                " has no settings yet (the template keeps them in a comment): the rules that compare "
                                "against it did not run. " +
                                howTo);
        }
    }

    tooling_detail::ProjectRootScope root(dir);
    std::vector<std::string> scenes;
    {
        std::vector<std::string> all;
        for (const std::string& rel : project_scene_files())
            if (ends_with(to_lower(rel), ".scene.json")) all.push_back(rel);
        std::sort(all.begin(), all.end());
        if (!scene.empty()) {
            const std::string want = fs::normalize(scene);
            if (std::find(all.begin(), all.end(), want) == all.end())
                throw CommandError("not_found", "Scene '" + want + "' not found. " + did_you_mean(want, all),
                                   "Use project.info to list the scenes.");
            scenes.push_back(want);
        } else {
            scenes = all;
        }
    }
    Vec2 designSize{1280, 720};
    if (auto project = load_project(projectDir); project.ok())
        designSize = {float(project->width), float(project->height)};

    std::vector<Finding> findings;
    Json skipped = Json::array(), checked = Json::array();
    for (const std::string& rel : scenes) {
        World world;
        (void)load_scene_file(world, rel);  // its messages are project.validate's business
        bool hasUi = false;
        for (Entity e : world.entities()) {
            const Text* t = world.get<Text>(e);
            hasUi = hasUi || ui_kind(world, e) != UiKind::None || (t && t->space == RenderSpace::Screen);
        }
        if (!hasUi) {
            skipped.push_back(rel);
            continue;
        }
        UiSystem ui;
        ui.layout(world, designSize, {}, false);
        SceneLint lint{design, rel, world, designSize, {}, {}, {}};
        const Json state = ui.state(world, designSize, {});
        if (state.contains("widgets") && state["widgets"].is_array())
            for (const Json& w : state["widgets"]) {
                if (!w.contains("id") || !w["id"].is_string() || !w.contains("rect") || !w["rect"].is_array() ||
                    w["rect"].size() != 4)
                    continue;
                const Entity e = world.find_by_id(w["id"].get<std::string>());
                if (e == kNullEntity) continue;
                lint.rects[e.bits()] = {w["rect"][0].get<float>(), w["rect"][1].get<float>(), w["rect"][2].get<float>(),
                                        w["rect"][3].get<float>(), true};
            }
        lint.run();
        checked.push_back(rel);
        for (Finding& f : lint.findings) findings.push_back(std::move(f));
    }

    std::stable_sort(findings.begin(), findings.end(), [](const Finding& a, const Finding& b) {
        return std::tie(a.scene, a.path, a.rule, a.measured) < std::tie(b.scene, b.path, b.rule, b.measured);
    });
    int warnings = 0, infos = 0;
    std::map<std::string, int> byRule;
    Json list = Json::array();
    for (const Finding& f : findings) {
        (f.severity == "warning" ? warnings : infos)++;
        ++byRule[f.rule];
        auto r1 = [](float v) { return std::round(double(v) * 10.0) / 10.0; };
        list.push_back(
            Json::object({{"scene", f.scene},
                          {"entity", f.entity},
                          {"path", f.path},
                          {"rect", Json::array({r1(f.rect[0]), r1(f.rect[1]), r1(f.rect[2]), r1(f.rect[3])})},
                          {"rule", f.rule},
                          {"severity", f.severity},
                          {"measured", f.measured},
                          {"expected", f.expected},
                          {"fix", f.fix}}));
    }
    Json counts = Json::object();
    for (const auto& [rule, n] : byRule) counts[rule] = n;
    Json out = Json::object(
        {{"ok", true},
         {"design", Json::object({{"file", designName}, {"found", designFound}, {"hasUiSection", design.present}})},
         {"checked", checked},
         {"skipped", skipped},
         {"summary",
          Json::object({{"findings", findings.size()}, {"warnings", warnings}, {"info", infos}, {"byRule", counts}})},
         {"findings", list},
         {"notes", notes}});
    if (!notes.empty()) out["howToWriteDesign"] = howTo;
    return out;
}

void register_ui_lint_commands(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = "ui.lint";
    info.category = "ui";
    info.readOnly = true;
    info.summary = "Find the generic look in game menus: default font, one text size, identical buttons, low contrast, "
                   "uneven spacing, colours outside the palette.";
    info.description =
        "Loads each scene with UI, lays it out at the design size and checks its look against the `## UI` section of "
        "the "
        "project's DESIGN.md (fonts, type scale, spacing unit, button variants, palette, minimum contrast). Each "
        "finding "
        "has scene, entity, path, rect, rule, severity (warning/info), measured, expected and a concrete fix. Example: "
        "{\"scene\":\"scenes/menu.scene.json\"}" FA_COMMAND_DETAILS
        "Rules: `default-font` (a label with no `font`), `font-not-in-design`, `type-scale` (a fontSize off the "
        "scale), "
        "`no-hierarchy` (every label of the scene in one size and weight (at least 3 labels), or a title that is not "
        "larger or bolder than the body), "
        "`button-stack` (3+ centred, stacked buttons with the same size and style: no primary), `contrast` (WCAG ratio "
        "of the text against the nearest filled ancestor, the button's own fill for a Button, else the camera clear "
        "colour; a textured background is skipped), `uneven-spacing` (gaps between siblings more than 1 px apart), "
        "`spacing-unit` (gaps off a multiple of the spacing unit, info) and `palette` (a fill or text colour more than "
        "2/255 per channel from every palette colour). Without DESIGN.md (or with no `## UI` section) the rules that "
        "need it do not run, `notes` says so once and `howToWriteDesign` shows the section; the others use the engine "
        "defaults (contrast 4.5:1). A line of the section that cannot be read is skipped and listed in `notes` with "
        "its line number (the rest of the "
        "section still counts); a `### sub` heading keeps the section going. The layout "
        "is "
        "the one project.validate uses, with the approximate text measure of a run without a renderer, so a text that "
        "wraps differently in the player can shift a gap. Findings are sorted by scene, entity path and rule. Returns "
        "{ok, design: {file, found, hasUiSection}, checked[], skipped[] (scenes with no UI), summary: {findings, "
        "warnings, info, byRule}, findings[], notes[], howToWriteDesign?}.";
    info.inputSchema = Json::parse(R"({"type":"object","properties":{
        "scene":{"type":"string","description":"Project-relative path of one scene, e.g. scenes/menu.scene.json. Default: every scene that has UI."},
        "design":{"type":"string","description":"Project-relative path of the design file with the `## UI` section. Default: DESIGN.md."}}})");
    registry.add(info, [projectDir](const Json& a) {
        if (a.contains("scene") && !a["scene"].is_string())
            throw CommandError("invalid_argument", "/scene must be a string (a scene path).",
                               "Example: {\"scene\":\"scenes/menu.scene.json\"}");
        if (a.contains("design") && !a["design"].is_string())
            throw CommandError("invalid_argument", "/design must be a string (a file path).",
                               "Example: {\"design\":\"DESIGN.md\"}");
        return ui_lint_project(projectDir, a.value("scene", ""), a.value("design", ""));
    });
    declare_command_capabilities(registry, {{"ui.lint", capability_sets::reads()}});
}

}  // namespace fa
