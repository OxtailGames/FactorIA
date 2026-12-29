#include "project_extensions.h"

#include <algorithm>
#include <cstdlib>
#include <format>

#include "fa/core/js_capability_scan.h"
#include "fa/core/reflect.h"
#include "fa/core/strings.h"

namespace fa::editor {

namespace {

constexpr int kMaxDepth = 6;           // of a literal
constexpr std::size_t kMaxItems = 64;  // of a list or an object of one

void skip_space(const std::string& s, std::size_t& at) {
    while (at < s.size() && (s[at] == ' ' || s[at] == '\t' || s[at] == '\r' || s[at] == '\n')) ++at;
}

bool word_char(char c) {
    return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_' || c == '$';
}

std::optional<std::string> text_at(const std::string& code, std::size_t& at) {
    if (at >= code.size() || (code[at] != '"' && code[at] != '\'' && code[at] != '`')) return std::nullopt;
    const char quote = code[at];
    std::string out;
    for (std::size_t i = at + 1; i < code.size() && out.size() <= 512; ++i) {
        const char c = code[i];
        if (c == quote) {
            at = i + 1;
            return out;
        }
        if (c == '\n' || (quote == '`' && c == '$')) return std::nullopt;
        if (c == '\\' && i + 1 < code.size()) {
            const char e = code[++i];
            if (e == 'u' || e == 'x') return std::nullopt;
            out += e == 'n' ? '\n' : e == 't' ? '\t' : e;
        } else {
            out += c;
        }
    }
    return std::nullopt;
}

// The value written at `at` when it is a literal: texts, numbers, true, false, null, lists and objects of them.
std::optional<Json> literal_value(const std::string& code, std::size_t& at, int depth) {
    skip_space(code, at);
    if (at >= code.size() || depth > kMaxDepth) return std::nullopt;
    const char c = code[at];
    if (c == '"' || c == '\'' || c == '`') {
        const std::optional<std::string> text = text_at(code, at);
        return text ? std::optional<Json>(Json(*text)) : std::nullopt;
    }
    if (c == '[' || c == '{') {
        const bool object = c == '{';
        const char close = object ? '}' : ']';
        Json out = object ? Json::object() : Json::array();
        ++at;
        for (std::size_t n = 0; n <= kMaxItems; ++n) {
            skip_space(code, at);
            if (at >= code.size()) return std::nullopt;
            if (code[at] == close) {
                ++at;
                return out;
            }
            std::string key;
            if (object) {
                std::size_t end = at;
                while (end < code.size() && word_char(code[end])) ++end;
                if (end > at) {
                    key = code.substr(at, end - at);
                    at = end;
                } else if (const std::optional<std::string> quoted = text_at(code, at)) {
                    key = *quoted;
                } else {
                    return std::nullopt;
                }
                skip_space(code, at);
                if (at >= code.size() || code[at] != ':') return std::nullopt;
                ++at;
            }
            std::optional<Json> item = literal_value(code, at, depth + 1);
            if (!item) return std::nullopt;
            if (object)
                out[key] = std::move(*item);
            else
                out.push_back(std::move(*item));
            skip_space(code, at);
            if (at < code.size() && code[at] == ',')
                ++at;
            else if (at >= code.size() || code[at] != close)
                return std::nullopt;
        }
        return std::nullopt;
    }
    for (const auto& [word, value] :
         {std::pair<std::string_view, Json>{"true", true}, std::pair<std::string_view, Json>{"false", false},
          std::pair<std::string_view, Json>{"null", nullptr}}) {
        if (code.compare(at, word.size(), word) == 0 &&
            (at + word.size() >= code.size() || !word_char(code[at + word.size()]))) {
            at += word.size();
            return value;
        }
    }
    if (c == '-' || (c >= '0' && c <= '9')) {
        const char* from = code.c_str() + at;
        char* end = nullptr;
        const double number = std::strtod(from, &end);
        if (end == from || !(number >= -1e15 && number <= 1e15)) return std::nullopt;
        at += std::size_t(end - from);
        return Json(number);
    }
    return std::nullopt;
}

// The properties of the `export default {` of a file whose names are in `wanted`: {name: value}. `computed` gets the
// names of those written as something else than a literal. False: the file has no such object.
bool literal_properties(const std::string& source, std::span<const std::string_view> wanted, Json& out,
                        std::string& computed) {
    const MaskedJs js = mask_js_source(source);
    const std::size_t exported = js.bare.find("export default");
    if (exported == std::string::npos) return false;
    std::size_t at = js.bare.find_first_not_of(" \t\r\n", exported + std::string_view("export default").size());
    if (at == std::string::npos || js.bare[at] != '{') return false;
    int depth = 0;
    bool first = false;  // the next thing at depth 1 is a property's name
    for (; at < js.bare.size(); ++at) {
        const char c = js.bare[at];
        if (c == '{' || c == '[' || c == '(') {
            ++depth;
            first = depth == 1;
            continue;
        }
        if (c == '}' || c == ']' || c == ')') {
            if (--depth <= 0) break;
            continue;
        }
        if (depth != 1) continue;
        if (c == ',') {
            first = true;
            continue;
        }
        if (c == ' ' || c == '\t' || c == '\r' || c == '\n' || !first) continue;
        std::size_t end = at;
        std::string name;
        while (end < js.bare.size() && word_char(js.bare[end])) ++end;
        if (end > at) {
            name = js.bare.substr(at, end - at);
        } else if (c == '"' || c == '\'') {
            end = at;
            if (const std::optional<std::string> quoted = text_at(js.code, end)) name = *quoted;
        }
        // A method or `name(…) {}` has no comma after its body: what follows a closed brace starts a property too.
        std::size_t v = end;
        skip_space(js.code, v);
        first = false;
        if (std::find(wanted.begin(), wanted.end(), name) != wanted.end() && !out.contains(name)) {
            if (v < js.code.size() && js.code[v] == ':') {
                ++v;
                std::optional<Json> value = literal_value(js.code, v, 0);
                skip_space(js.code, v);
                if (value && v < js.code.size() && (js.code[v] == ',' || js.code[v] == '}'))
                    out[name] = std::move(*value);
                else
                    computed += (computed.empty() ? "" : ", ") + name;
            } else {
                computed += (computed.empty() ? "" : ", ") + name;
            }
        }
        if (end > at) at = end - 1;
    }
    return true;
}

std::string component_problem(const std::string& name) {
    const std::string near_ = TypeRegistry::global().suggest(name);
    return "no component is called \"" + name + "\"" +
           (near_.empty() ? std::string(": a component is written as in a scene file (\"Transform\")")
                          : ": did you mean \"" + near_ + "\"?");
}

// A list of texts, or one text.
bool texts(const Json& value, std::vector<std::string>& out) {
    if (value.is_string()) {
        out.push_back(value.get<std::string>());
        return true;
    }
    if (!value.is_array()) return false;
    for (const Json& item : value) {
        if (!item.is_string()) return false;
        out.push_back(item.get<std::string>());
    }
    return true;
}

std::string unknown(std::string_view what, const std::string& name, const std::vector<std::string>& known) {
    std::string out = std::format("{} \"{}\" is not known", what, name);
    if (const std::string near_ = did_you_mean(name, known); !near_.empty()) out += ": " + near_;
    return out;
}

void read_control(const Json& properties, ExtensionHead& head) {
    const auto of = properties.find("for");
    std::vector<std::string> names;
    if (of == properties.end() || !texts(*of, names) || names.empty()) {
        head.problem =
            "a control says what it draws: for: \"Health\", \"Health.max\", \"scripts/enemy.js\" or a list of them";
        return;
    }
    for (const std::string& name : names) {
        ControlTarget target = parse_control_target(name, head.problem);
        if (!head.problem.empty()) return;
        head.targets.push_back(std::move(target));
    }
    const auto fields = properties.find("fields");
    if (fields == properties.end()) return;
    head.fields.emplace();
    if (!texts(*fields, *head.fields)) {
        head.problem = "fields is a list of the names of fields: fields: [\"max\", \"current\"]";
        return;
    }
    for (const std::string& field : *head.fields) {
        bool found = false;
        std::vector<std::string> known;
        for (const ControlTarget& target : head.targets) {
            if (target.is_script()) {
                found = true;  // a script's properties are what its entities have
                continue;
            }
            const TypeInfo* type = TypeRegistry::global().find(target.component);
            if (!type) continue;
            if (type->field(field)) found = true;
            for (const FieldInfo& f : type->fields) known.push_back(f.name);
        }
        if (!found) {
            head.problem = unknown("fields: the field", field, known);
            return;
        }
    }
}

void read_when(const Json& when, ExtensionHead& head) {
    if (!when.is_object()) {
        head.problem = "when is data: when: { all: [\"Health\"], count: 1 }";
        return;
    }
    static const std::vector<std::string> kKeys{"all", "any", "script", "fileKinds", "path", "count", "playing"};
    static const std::vector<std::string> kKinds{
        "scene", "prefab",    "material",      "vfx",    "timeline", "daycycle", "weather", "visemes",
        "moods", "animgraph", "worldmap",      "biomes", "table",    "dialogue", "texture", "audio",
        "video", "hdri",      "geometryCache", "font",   "mesh",     "script",   "other"};
    ActionWhen& out = head.when;
    for (const auto& item : when.items()) {
        const std::string& key = item.key();
        const Json& value = item.value();
        if (key == "all" || key == "any") {
            std::vector<std::string>& names = key == "all" ? out.all : out.any;
            if (!texts(value, names)) head.problem = "when." + key + " is a list of components";
            for (const std::string& name : names)
                if (!TypeRegistry::global().find(name)) head.problem = "when." + key + ": " + component_problem(name);
        } else if (key == "script" && value.is_string()) {
            out.script = value.get<std::string>();
        } else if (key == "fileKinds") {
            if (!texts(value, out.fileKinds)) head.problem = "when.fileKinds is a list of kinds of file: [\"texture\"]";
            for (const std::string& kind : out.fileKinds)
                if (std::find(kKinds.begin(), kKinds.end(), kind) == kKinds.end())
                    head.problem = unknown("when.fileKinds: the kind", kind, kKinds);
        } else if (key == "path" && value.is_string()) {
            out.path = value.get<std::string>();
        } else if (key == "playing" && value.is_boolean()) {
            out.playing = value.get<bool>();
        } else if (key == "count" && value.is_number()) {
            out.countMin = out.countMax = int(std::clamp(value.get<double>(), 0.0, 1e6));
        } else if (key == "count" && value.is_object()) {
            for (const auto& bound : value.items()) {
                if ((bound.key() != "min" && bound.key() != "max") || !bound.value().is_number()) {
                    head.problem = "when.count is a number or { min: 2, max: 10 }";
                    continue;
                }
                (bound.key() == "min" ? out.countMin : out.countMax) =
                    int(std::clamp(bound.value().get<double>(), 0.0, 1e6));
            }
        } else {
            head.problem = std::find(kKeys.begin(), kKeys.end(), key) == kKeys.end()
                               ? unknown("when: the key", key, kKeys)
                               : "when." + key + " is not written as it must be (docs/EXTENDING_EDITOR.md)";
        }
        if (!head.problem.empty()) return;
    }
}

// `title` of an action or a scene file, when it has one.
bool read_title(const Json& properties, ExtensionHead& head) {
    const auto title = properties.find("title");
    if (title == properties.end()) return true;
    const bool plain = title->is_string() && title->get_ref<const std::string&>().size() <= 256;
    const bool byLanguage = title->is_object() && title->size() <= 32 && title->contains("en") &&
                            std::all_of(title->begin(), title->end(), [](const Json& t) { return t.is_string(); });
    if (!plain && !byLanguage) {
        head.problem = "title is a text or { en: \"…\", es: \"…\" }";
        return false;
    }
    head.title = *title;
    return true;
}

void read_brush(const Json& brush, ExtensionHead& head) {
    static const std::vector<std::string> kKeys{"radius", "strength", "falloff", "spacing", "on"};
    static const std::vector<std::string> kOn{"surface", "plane", "tiles"};
    if (!brush.is_object()) {
        head.problem = "brush is data: brush: { radius: 2, on: \"surface\" }";
        return;
    }
    SceneBrush out;
    for (const auto& item : brush.items()) {
        const std::string& key = item.key();
        const Json& value = item.value();
        if (key == "on") {
            std::vector<std::string> names;
            if (!texts(value, names) || names.empty()) {
                head.problem = "brush.on is \"surface\", \"plane\", \"tiles\" or a list of them";
                return;
            }
            for (const std::string& name : names) {
                if (std::find(kOn.begin(), kOn.end(), name) == kOn.end()) {
                    head.problem = unknown("brush.on: the place", name, kOn);
                    return;
                }
                (name == "surface" ? out.surface : name == "plane" ? out.plane : out.tiles) = true;
            }
            continue;
        }
        if (std::find(kKeys.begin(), kKeys.end(), key) == kKeys.end()) {
            head.problem = unknown("brush: the key", key, kKeys);
            return;
        }
        float& into = key == "radius"     ? out.radius
                      : key == "strength" ? out.strength
                      : key == "falloff"  ? out.falloff
                                          : out.spacing;
        const double low = key == "radius" ? 0.05 : key == "spacing" ? 0.05 : 0.0;
        const double high = key == "radius" ? 4096.0 : key == "spacing" ? 4.0 : 1.0;
        if (!value.is_number() || value.get<double>() < low || value.get<double>() > high) {
            head.problem = std::format("brush.{} is a number from {} to {}", key, low, high);
            return;
        }
        into = float(value.get<double>());
    }
    if (!out.surface && !out.plane && !out.tiles) out.surface = true;
    head.brush = out;
}

void read_scene(const Json& properties, ExtensionHead& head) {
    if (!read_title(properties, head)) return;
    if (const auto always = properties.find("always"); always != properties.end()) {
        if (!always->is_boolean()) {
            head.problem = "always is true or false";
            return;
        }
        head.always = always->get<bool>();
    }
    if (const auto brush = properties.find("brush"); brush != properties.end()) {
        read_brush(*brush, head);
        if (!head.problem.empty()) return;
    }
    const auto of = properties.find("for");
    std::vector<std::string> names;
    if (of == properties.end()) {
        if (!head.brush)
            head.problem =
                "a scene file says what it draws: for: \"Health\", \"scripts/enemy.js\" or a list of them; or it "
                "has a brush: {}";
        return;
    }
    if (!texts(*of, names) || names.empty()) {
        head.problem = "for is \"Health\", \"scripts/enemy.js\" or a list of them";
        return;
    }
    for (const std::string& name : names) {
        ControlTarget target = parse_control_target(name, head.problem);
        if (!head.problem.empty()) return;
        if (!target.field.empty() || !target.prop.empty()) {
            head.problem = "for: \"" + name + "\" names one field: a scene file is for a component or a script";
            return;
        }
        head.targets.push_back(std::move(target));
    }
}

void read_action(const Json& properties, ExtensionHead& head) {
    if (!read_title(properties, head)) return;
    static const std::vector<std::string> kWhere{"hierarchy", "files", "scene", "search"};
    const auto where = properties.find("where");
    if (where == properties.end() || !texts(*where, head.where) || head.where.empty()) {
        head.problem = "an action says where it is offered: where: [\"hierarchy\", \"files\", \"scene\", \"search\"]";
        return;
    }
    for (const std::string& place : head.where)
        if (std::find(kWhere.begin(), kWhere.end(), place) == kWhere.end()) {
            head.problem = unknown("where: the place", place, kWhere);
            return;
        }
    if (const auto when = properties.find("when"); when != properties.end()) read_when(*when, head);
}

}  // namespace

bool scan_literal_properties(const std::string& source, std::span<const std::string_view> wanted, Json& out,
                             std::string& computed) {
    return literal_properties(source, wanted, out, computed);
}

ControlTarget parse_control_target(std::string_view text, std::string& problem) {
    ControlTarget out;
    out.text = std::string(text);
    const std::size_t hash = text.find('#');
    const std::string_view head = text.substr(0, hash);
    if (head.ends_with(".js")) {
        out.script = std::string(head);
        if (hash != std::string_view::npos) out.prop = std::string(text.substr(hash + 1));
        if (out.script.starts_with("/") || out.script.find("..") != std::string::npos ||
            out.script.find('\\') != std::string::npos)
            problem = "for: \"" + out.text + "\" is not a path of the project: write \"scripts/enemy.js\"";
        else if (hash != std::string_view::npos && out.prop.empty())
            problem = "for: \"" + out.text + "\" names no property after #";
        return out;
    }
    const std::size_t dot = text.find('.');
    out.component = std::string(text.substr(0, dot));
    if (dot != std::string_view::npos) out.field = std::string(text.substr(dot + 1));
    const TypeInfo* type = TypeRegistry::global().find(out.component);
    if (!type) {
        problem = "for: " + component_problem(out.component);
    } else if (dot != std::string_view::npos && !type->field(out.field)) {
        std::vector<std::string> known;
        for (const FieldInfo& f : type->fields) known.push_back(f.name);
        problem = unknown("for: the field of " + out.component, out.field, known);
    }
    return out;
}

ExtensionHead scan_extension_head(const std::string& source, ExtensionKind kind) {
    ExtensionHead head;
    static constexpr std::string_view kControl[] = {"for", "fields"};
    static constexpr std::string_view kAction[] = {"title", "where", "when"};
    static constexpr std::string_view kScene[] = {"title", "for", "always", "brush"};
    Json properties = Json::object();
    std::string computed;
    const std::span<const std::string_view> wanted =
        kind == ExtensionKind::Control  ? std::span<const std::string_view>(kControl)
        : kind == ExtensionKind::Action ? std::span<const std::string_view>(kAction)
                                        : std::span<const std::string_view>(kScene);
    if (!literal_properties(source, wanted, properties, computed)) {
        head.problem =
            kind == ExtensionKind::Control  ? "write it as `export default { for: \"Health\", view(ctx) { … } }`"
            : kind == ExtensionKind::Action ? "write it as `export default { title: \"…\", where: [\"hierarchy\"], "
                                              "run(ctx) { … } }`"
                                            : "write it as `export default { for: \"Health\", draw(ctx) { … } }`";
    } else if (!computed.empty()) {
        head.problem = computed + " must be written as a literal value: the editor reads it without running the file";
    } else if (kind == ExtensionKind::Control) {
        read_control(properties, head);
    } else if (kind == ExtensionKind::Action) {
        read_action(properties, head);
    } else {
        read_scene(properties, head);
    }
    return head;
}

}  // namespace fa::editor
