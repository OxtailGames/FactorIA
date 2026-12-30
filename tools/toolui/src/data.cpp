// The tree from data: the property tables of the kinds of the core, their validation and the build (docs/design/TOOLUI.md,
// "A tree from data").
#include "fa/scene/curve.h"
#include "fa/toolui/widgets/pickers.h"
#include "fa/toolui/widgets/plot.h"
#include "fa/toolui/data.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <optional>
#include <unordered_set>

#include "clip.h"
#include "widgets/pickers_shared.h"
#include "fa/core/strings.h"
#include "fa/toolui/menu_model.h"

namespace fa::toolui {

namespace {

constexpr double kMaxSize = 100000.0;           // logical units
constexpr std::size_t kMaxDataSamples = 20000;  // of a series of a plot
constexpr std::size_t kMaxLanguages = 32;

constexpr std::array<PropSpec, 15> kCommonProps{{
    {"width", PropType::Number, 0, kMaxSize, "", "", "Width in logical units; the content's when not given."},
    {"height", PropType::Number, 0, kMaxSize, "", "", "Height in logical units; the content's when not given."},
    {"minWidth", PropType::Number, 0, kMaxSize, "", "", "The smallest width; as small as the content allows."},
    {"minHeight", PropType::Number, 0, kMaxSize, "", "", "The smallest height; as small as the content allows."},
    {"maxWidth", PropType::Number, 0, kMaxSize, "", "", "The largest width."},
    {"maxHeight", PropType::Number, 0, kMaxSize, "", "", "The largest height."},
    {"grow", PropType::Number, 0, 1000, "", "0", "Its share of the free space along the row or column."},
    {"shrink", PropType::Number, 0, 1000, "", "1", "Its share of the missing space, weighted by its size."},
    {"alignSelf", PropType::Enum, 0, 0, "auto|start|center|end|stretch", "\"auto\"",
     "Where it stands across the row or column; auto is the parent's align."},
    {"enabled", PropType::Bool, 0, 0, "", "true", "false shows it off and what is inside it."},
    {"reason", PropType::Text, 0, 0, "", "", "Why it is off: what its tooltip says."},
    {"tooltip", PropType::Text, 0, 0, "", "", "What its tooltip says."},
    {"shown", PropType::Bool, 0, 0, "", "true", "false leaves it out of the layout."},
    {"selected", PropType::Bool, 0, 0, "", "false", "Marked as the chosen one."},
    {"target", PropType::String, 0, 0, "", "",
     "What it and its children edit (an entity, a file): another one cancels what was being done."},
}};

constexpr std::array<PropSpec, 7> kContainerProps{{
    {"gap", PropType::Space, 0, 0, "", "0", "Space between the children."},
    {"padding", PropType::Space, 0, 0, "", "0", "Space inside the edges."},
    {"paddingX", PropType::Space, 0, 0, "", "0", "Space inside the left and right edges."},
    {"paddingY", PropType::Space, 0, 0, "", "0", "Space inside the top and bottom edges."},
    {"align", PropType::Enum, 0, 0, "start|center|end|stretch", "\"stretch\"", "Where the children stand across."},
    {"justify", PropType::Enum, 0, 0, "start|center|end|spaceBetween", "\"start\"",
     "Where the children stand along, when none grows."},
    {"wrap", PropType::Bool, 0, 0, "", "false", "Children that do not fit go to another line."},
}};

constexpr std::array<PropSpec, 8> kTextProps{{
    {"text", PropType::Text, 0, 0, "", "", "What it says."},
    {"font", PropType::Enum, 0, 0, "small|body|strong|title|display", "\"body\"", "A step of the theme's font sizes."},
    {"bold", PropType::Bool, 0, 0, "", "false", "Bold."},
    {"tabular", PropType::Bool, 0, 0, "", "false", "Figures of equal width."},
    {"wrap", PropType::Bool, 0, 0, "", "false", "Several lines; else one line, cut with an ellipsis."},
    {"elide", PropType::Enum, 0, 0, "none|end|middle", "\"end\"", "What the ellipsis replaces when it does not fit."},
    {"maxLines", PropType::Integer, 0, 1000, "", "0", "With wrap, the most lines; 0 is every line."},
    {"textAlign", PropType::Enum, 0, 0, "start|center|end", "\"start\"", "Where the lines stand."},
}};

// A spacer takes free space unless told otherwise.
constexpr PropSpec kSpacerGrow{"grow", PropType::Number, 0, 1000, "", "1", "Its share of the free space."};

constexpr PropSpec kScrollAxis{
    "axis", PropType::Enum, 0, 0, "y|x|both", "\"y\"", "The direction the content may be longer than the area."};
constexpr PropSpec kDirection{
    "direction", PropType::Enum, 0, 0, "column|row", "\"column\"", "How the children follow one another."};

constexpr std::array<PropSpec, 5> kOverlayProps{{
    {"anchor", PropType::String, 0, 0, "", "",
     "The id of the node it stands next to, with or without the window's name; the parent when not given."},
    {"side", PropType::Enum, 0, 0, "below|above|right|left|center", "\"below\"",
     "Where it stands; it flips to the other side when there is more room there."},
    {"anchorAlign", PropType::Enum, 0, 0, "start|center|end", "\"start\"", "Where it stands along that side."},
    {"offset", PropType::Space, 0, 0, "", "0", "The distance to the anchor."},
    {"matchWidth", PropType::Bool, 0, 0, "", "false", "At least as wide as the anchor."},
}};

// The position of `value` in "a|b|c".
std::optional<int> choice_index(std::string_view choices, std::string_view value) {
    int index = 0;
    while (!choices.empty()) {
        const std::size_t bar = choices.find('|');
        if (choices.substr(0, bar) == value) return index;
        choices = bar == std::string_view::npos ? std::string_view() : choices.substr(bar + 1);
        ++index;
    }
    return std::nullopt;
}

std::vector<std::string> choice_list(std::string_view choices) { return split(choices, '|'); }

const Json* member(const Json& object, std::string_view key) {
    const auto it = object.find(std::string(key));
    return it == object.end() ? nullptr : &*it;
}

int choice(const Props& props, std::string_view key, std::string_view choices, int fallback) {
    const Json* value = member(props, key);
    return value ? choice_index(choices, value->get_ref<const std::string&>()).value_or(fallback) : fallback;
}

bool flag(const Props& props, std::string_view key, bool fallback) {
    const Json* value = member(props, key);
    return value ? value->get<bool>() : fallback;
}

float number(const Props& props, std::string_view key, float fallback) {
    const Json* value = member(props, key);
    return value ? float(value->get<double>()) : fallback;
}

std::optional<Space> space_of(double units) {
    constexpr std::array<double, 7> kSteps{2, 4, 6, 8, 12, 16, 24};
    for (std::size_t i = 0; i < kSteps.size(); ++i)
        if (units == kSteps[i]) return Space(i);
    return std::nullopt;
}

std::optional<Space> space(const Props& props, std::string_view key) {
    const Json* value = member(props, key);
    return value ? space_of(value->get<double>()) : std::nullopt;
}

Text text_of(const Json& value) {
    if (value.is_string()) return literal_text(value.get<std::string>());
    return Text::localized(value);
}

void apply_container(const Props& props, NodeDesc& desc) {
    Layout& layout = desc.layout;
    const std::optional<Space> all = space(props, "padding");
    layout.paddingX = member(props, "paddingX") ? space(props, "paddingX") : all;
    layout.paddingY = member(props, "paddingY") ? space(props, "paddingY") : all;
    layout.gap = space(props, "gap");
    constexpr std::array<Align, 4> kAligns{Align::Start, Align::Center, Align::End, Align::Stretch};
    layout.align = kAligns[std::size_t(choice(props, "align", "start|center|end|stretch", 3))];
    layout.justify = Justify(choice(props, "justify", "start|center|end|spaceBetween", 0));
    layout.wrap = flag(props, "wrap", false);
}

void apply_row(const Props& props, NodeDesc& desc) {
    apply_container(props, desc);
    desc.layout.direction = Direction::Row;
    if (!desc.name.empty()) desc.role = Role::Group;
}

void apply_column(const Props& props, NodeDesc& desc) {
    apply_container(props, desc);
    if (!desc.name.empty()) desc.role = Role::Group;
}

void apply_scroll(const Props& props, NodeDesc& desc) {
    apply_container(props, desc);
    constexpr std::array<ScrollAxis, 3> kAxes{ScrollAxis::Y, ScrollAxis::X, ScrollAxis::Both};
    desc.layout.scroll = kAxes[std::size_t(choice(props, "axis", "y|x|both", 0))];
    desc.layout.direction = Direction(choice(props, "direction", "column|row", 0));
}

void apply_overlay(const Props& props, NodeDesc& desc) {
    apply_container(props, desc);
    Overlay where;
    if (const Json* anchor = member(props, "anchor")) where.anchor = anchor->get<std::string>();
    constexpr std::array<Side, 5> kSides{Side::Below, Side::Above, Side::Right, Side::Left, Side::Center};
    where.side = kSides[std::size_t(choice(props, "side", "below|above|right|left|center", 0))];
    constexpr std::array<Align, 3> kAligns{Align::Start, Align::Center, Align::End};
    where.align = kAligns[std::size_t(choice(props, "anchorAlign", "start|center|end", 0))];
    where.offset = space(props, "offset");
    where.matchWidth = flag(props, "matchWidth", false);
    desc.overlay = std::move(where);
    desc.layout.direction = Direction(choice(props, "direction", "column|row", 0));
    if (!desc.name.empty()) desc.role = Role::Group;
}

void apply_text(const Props& props, NodeDesc& desc) {
    if (const Json* text = member(props, "text")) desc.text = text_of(*text);
    TextLook& look = desc.look;
    look.font = FontStep(choice(props, "font", "small|body|strong|title|display", int(FontStep::Body)));
    look.bold = flag(props, "bold", false);
    look.tabular = flag(props, "tabular", false);
    look.wrap = flag(props, "wrap", false);
    constexpr std::array<render::UiTextElide, 3> kElides{render::UiTextElide::None, render::UiTextElide::End,
                                                         render::UiTextElide::Middle};
    look.elide = kElides[std::size_t(choice(props, "elide", "none|end|middle", 1))];
    look.maxLines = int(number(props, "maxLines", 0.0f));
    constexpr std::array<render::UiTextAlign, 3> kAligns{render::UiTextAlign::Start, render::UiTextAlign::Center,
                                                         render::UiTextAlign::End};
    look.align = kAligns[std::size_t(choice(props, "textAlign", "start|center|end", 0))];
}

void apply_spacer(const Props& props, NodeDesc& desc) { desc.layout.grow = number(props, "grow", 1.0f); }

KindSpec kind(std::string name, Role role, bool container, std::vector<PropSpec> props, std::string doc,
              void (*apply)(const Props&, NodeDesc&)) {
    KindSpec out;
    out.name = std::move(name);
    out.role = role;
    out.container = container;
    out.props = std::move(props);
    out.doc = std::move(doc);
    out.apply = apply;
    return out;
}

std::vector<PropSpec> container_props(std::initializer_list<PropSpec> more) {
    std::vector<PropSpec> out(kContainerProps.begin(), kContainerProps.end());
    out.insert(out.end(), more.begin(), more.end());
    return out;
}

// What is wrong with a value for a property, and how to write it; empty when it is right.
struct Problem {
    std::string message, hint;
};

std::optional<Problem> check_text(const Json& value, const std::string& name) {
    const std::string hint = "Write \"a text\", or {\"en\": \"...\", \"es\": \"...\"}.";
    if (value.is_string()) {
        if (value.get_ref<const std::string&>().size() > kMaxTextBytes)
            return Problem{"'" + name + "' is longer than " + std::to_string(kMaxTextBytes) + " bytes",
                           "Show the text a part at a time."};
        return std::nullopt;
    }
    if (!value.is_object()) return Problem{"'" + name + "' must be a text, got " + value.type_name(), hint};
    if (value.size() > kMaxLanguages || !value.contains("en"))
        return Problem{
            "'" + name + "' needs an \"en\" text (and at most " + std::to_string(kMaxLanguages) + " languages)", hint};
    std::size_t bytes = 0;
    for (const auto& item : value.items()) {
        if (!item.value().is_string()) return Problem{"'" + name + "' has a language that is not a text", hint};
        bytes += item.value().get_ref<const std::string&>().size();
    }
    if (bytes > kMaxTextBytes)
        return Problem{"'" + name + "' is longer than " + std::to_string(kMaxTextBytes) + " bytes",
                       "Show the text a part at a time."};
    return std::nullopt;
}

constexpr std::size_t kMaxChoices = 256;   // side by side or one under the other
constexpr std::size_t kMaxOptions = 5000;  // of a drop-down, which is searched in, or the rows of a list

// `type`: Choices; Options, which may be many and stand in groups; Rows, which may be many or none.
std::optional<Problem> check_choices(const Json& value, const std::string& name, PropType type) {
    const std::string hint = "Write [\"low\", {\"id\": \"high\", \"name\": \"High\"}].";
    const std::size_t most = type == PropType::Choices ? kMaxChoices : kMaxOptions;
    const std::size_t fewest = type == PropType::Rows || type == PropType::Tabs ? 0 : 1;
    if (!value.is_array() || value.size() < fewest || value.size() > most)
        return Problem{"'" + name + "' must be a list of " + std::to_string(fewest) + " to " + std::to_string(most) +
                           (type == PropType::Rows ? " rows" : " options"),
                       hint};
    std::vector<std::string> keys{"id", "name", "icon"};
    if (type == PropType::Tabs) keys.insert(keys.end(), {"tooltip", "closable", "unsaved"});
    if (type != PropType::Rows && type != PropType::Tabs) keys.insert(keys.end(), {"tooltip", "enabled", "reason"});
    if (type == PropType::Options) keys.emplace_back("group");
    std::unordered_set<std::string_view> seen;  // views into `value`
    for (const Json& item : value) {
        const Json* id = item.is_string() ? &item : item.is_object() ? member(item, "id") : nullptr;
        if (!id || !id->is_string() || id->get_ref<const std::string&>().empty() ||
            id->get_ref<const std::string&>().size() > kMaxKeyBytes)
            return Problem{"'" + name + "' has an option without an \"id\" of 1 to " + std::to_string(kMaxKeyBytes) +
                               " bytes",
                           hint};
        const std::string& key = id->get_ref<const std::string&>();
        if (!seen.insert(key).second)
            return Problem{"'" + name + "' has two options with the id '" + clipped(key, 64) + "'",
                           "Give each option an id of its own."};
        if (!item.is_object()) continue;
        for (const auto& field : item.items()) {
            const std::string& k = field.key();
            if (std::find(keys.begin(), keys.end(), k) == keys.end())
                return Problem{"an option of '" + name + "' has no key '" + clipped(k, 64) + "'. " +
                                   did_you_mean(clipped(k, 64), keys),
                               hint};
            if (k == "name" || k == "reason" || k == "tooltip" || k == "group") {
                if (auto problem = check_text(field.value(), k)) return problem;
            } else if ((k == "enabled" || k == "closable" || k == "unsaved") && !field.value().is_boolean()) {
                return Problem{"'" + k + "' of an option of '" + name + "' must be true or false", hint};
            } else if (k == "icon") {
                const std::string written = field.value().is_string() ? field.value().get<std::string>() : "";
                if (!icon_from_name(written))
                    return Problem{"there is no icon '" + clipped(written, 64) + "'. " +
                                       did_you_mean(clipped(written, 64), icon_names()),
                                   "The icons are listed in docs/design/TOOLUI_DRAWING.md."};
            }
        }
    }
    return std::nullopt;
}

// The series of a plot in a tree from data.
std::optional<Problem> check_series(const Json& value, const std::string& name) {
    const std::string hint = "Write [{\"name\": \"CPU\", \"values\": [1.5, 2]}].";
    if (!value.is_array() || value.size() > kMaxPlotSeries)
        return Problem{"'" + name + "' must be a list of at most " + std::to_string(kMaxPlotSeries) + " series", hint};
    for (const Json& item : value) {
        const Json* values = item.is_object() ? member(item, "values") : nullptr;
        if (!values || !values->is_array() || values->size() > kMaxDataSamples)
            return Problem{"a series of '" + name + "' must have \"values\", a list of at most " +
                               std::to_string(kMaxDataSamples) + " numbers",
                           hint};
        for (const auto& field : item.items()) {
            if (field.key() == "name") {
                if (auto problem = check_text(field.value(), "name")) return problem;
            } else if (field.key() != "values") {
                return Problem{"a series of '" + name + "' has no key '" + clipped(field.key(), 64) + "'", hint};
            }
        }
        for (const Json& v : *values)
            if (!v.is_number()) return Problem{"a value of '" + name + "' is not a number", hint};
    }
    return std::nullopt;
}

constexpr std::size_t kMaxDataMenuItems = 2000;
constexpr int kMaxDataMenuDepth = 8;

// `items` counts those of every menu of the value.
std::optional<Problem> check_menu_items(const Json& value, const std::string& name, int depth, std::size_t& items) {
    const std::string hint = "Write [{\"id\": \"open\", \"label\": \"Open\", \"shortcut\": \"Mod+O\"}, \"-\"].";
    if (!value.is_array()) return Problem{"'" + name + "' must be a list of menu items", hint};
    if (depth > kMaxDataMenuDepth)
        return Problem{"'" + name + "' has submenus more than " + std::to_string(kMaxDataMenuDepth) + " deep", hint};
    static const std::vector<std::string> kKeys{"id",     "label",   "shortcut", "icon", "enabled",
                                                "reason", "checked", "tooltip",  "items"};
    std::vector<std::string> seen;
    for (const Json& item : value) {
        if (++items > kMaxDataMenuItems)
            return Problem{"'" + name + "' has more than " + std::to_string(kMaxDataMenuItems) + " items",
                           "A list that long belongs in a drop-down, which searches in it."};
        if (item.is_string() && item.get_ref<const std::string&>() == "-") continue;
        const Json* id = item.is_object() ? member(item, "id") : nullptr;
        if (!id || !id->is_string() || id->get_ref<const std::string&>().empty() ||
            id->get_ref<const std::string&>().size() > kMaxKeyBytes || !member(item, "label"))
            return Problem{"'" + name + "' has an item without a \"label\" or an \"id\" of 1 to " +
                               std::to_string(kMaxKeyBytes) + " bytes",
                           hint};
        const std::string& key = id->get_ref<const std::string&>();
        if (std::find(seen.begin(), seen.end(), key) != seen.end())
            return Problem{"'" + name + "' has two items with the id '" + clipped(key, 64) + "' in one menu",
                           "Give each item an id of its own."};
        seen.push_back(key);
        for (const auto& field : item.items()) {
            const std::string& k = field.key();
            if (std::find(kKeys.begin(), kKeys.end(), k) == kKeys.end())
                return Problem{"a menu item of '" + name + "' has no key '" + clipped(k, 64) + "'. " +
                                   did_you_mean(clipped(k, 64), kKeys),
                               hint};
            if (k == "label" || k == "reason" || k == "tooltip") {
                if (auto problem = check_text(field.value(), k)) return problem;
            } else if ((k == "enabled" || k == "checked") && !field.value().is_boolean()) {
                return Problem{"'" + k + "' of a menu item of '" + name + "' must be true or false", hint};
            } else if (k == "icon") {
                const std::string written = field.value().is_string() ? field.value().get<std::string>() : "";
                if (!icon_from_name(written))
                    return Problem{"there is no icon '" + clipped(written, 64) + "'. " +
                                       did_you_mean(clipped(written, 64), icon_names()),
                                   "The icons are listed in docs/design/TOOLUI_DRAWING.md."};
            } else if (k == "shortcut") {
                const std::string written = field.value().is_string() ? field.value().get<std::string>() : "";
                if (menus::menu_shortcut(written).empty())
                    return Problem{"'" + clipped(written, 64) + "' is not a shortcut",
                                   "Write keys joined with '+', such as \"Mod+O\" or \"F5\"."};
            } else if (k == "items") {
                if (auto problem = check_menu_items(field.value(), name, depth + 1, items)) return problem;
            }
        }
    }
    return std::nullopt;
}

std::string plain_number(double v) {
    std::string out = Json(v).dump();
    if (out.size() > 2 && out.compare(out.size() - 2, 2, ".0") == 0) out.resize(out.size() - 2);
    return out;
}

std::optional<Problem> check_value(const PropSpec& spec, const Json& value) {
    const std::string name(spec.name);
    const auto wrong_type = [&](const char* wanted) {
        return Problem{"'" + name + "' must be " + wanted + ", got " + value.type_name(), std::string(spec.doc)};
    };
    switch (spec.type) {
        case PropType::Bool:
            if (!value.is_boolean()) return wrong_type("true or false");
            break;
        case PropType::String:
            if (!value.is_string()) return wrong_type("a string");
            if (value.get_ref<const std::string&>().size() > kMaxIdBytes)
                return Problem{"'" + name + "' is longer than " + std::to_string(kMaxIdBytes) + " bytes",
                               std::string(spec.doc)};
            break;
        case PropType::Text: return check_text(value, name);
        case PropType::Enum: {
            if (!value.is_string()) return wrong_type("a string");
            const std::string& written = value.get_ref<const std::string&>();
            if (!choice_index(spec.choices, written))
                return Problem{"'" + name + "' cannot be '" + clipped(written, 64) + "'. " +
                                   did_you_mean(clipped(written, 64), choice_list(spec.choices)),
                               std::string(spec.doc)};
            break;
        }
        case PropType::Space: {
            if (!value.is_number()) return wrong_type("a number");
            const double v = value.get<double>();
            if (v != 0.0 && !space_of(v))
                return Problem{"'" + name + "' is " + plain_number(v) + ", which is not a step of the spacing",
                               "Use 0, 2, 4, 6, 8, 12, 16 or 24."};
            break;
        }
        case PropType::Choices:
        case PropType::Options:
        case PropType::Rows:
        case PropType::Tabs: return check_choices(value, name, spec.type);
        case PropType::MenuItems: {
            std::size_t items = 0;
            return check_menu_items(value, name, 1, items);
        }
        case PropType::Icon: {
            if (!value.is_string()) return wrong_type("the name of an icon");
            const std::string written = value.get<std::string>();
            if (!icon_from_name(written))
                return Problem{"there is no icon '" + clipped(written, 64) + "'. " +
                                   did_you_mean(clipped(written, 64), icon_names()),
                               "The icons are listed in docs/design/TOOLUI_DRAWING.md."};
            break;
        }
        case PropType::Shortcut: {
            if (!value.is_string()) return wrong_type("a string such as \"Mod+S\"");
            const Result<Shortcut> shortcut = parse_shortcut(value.get<std::string>());
            if (!shortcut.ok()) return Problem{shortcut.error().message, shortcut.error().hint};
            break;
        }
        case PropType::Numbers: {
            if (!value.is_array() || value.size() < 2 || value.size() > 4)
                return wrong_type("a list of 2 to 4 numbers");
            for (const Json& item : value) {
                if (item.is_null()) continue;
                if (!item.is_number()) return wrong_type("a list of 2 to 4 numbers");
                const double v = item.get<double>();
                if (!std::isfinite(v) || v < spec.min || v > spec.max)
                    return Problem{"a number of '" + name + "' is " + plain_number(v) + "; each must be from " +
                                       plain_number(spec.min) + " to " + plain_number(spec.max),
                                   std::string(spec.doc)};
            }
            break;
        }
        case PropType::Color: {
            if (Color read; !value.is_string() && widget::color_of(value, read)) break;  // as an edit reports it
            if (!value.is_string()) return wrong_type("a colour such as \"#FF8800\"");
            const std::string& written = value.get_ref<const std::string&>();
            if (!color_from_hex(written))
                return Problem{"'" + name + "' is '" + clipped(written, 64) + "', which is not a colour",
                               "Write it in hex: #RGB, #RGBA, #RRGGBB or #RRGGBBAA."};
            break;
        }
        case PropType::Gradient: {
            const Result<Gradient> gradient = Gradient::parse(value, name);
            if (!gradient.ok()) return Problem{gradient.error().message, gradient.error().hint};
            break;
        }
        case PropType::Series: return check_series(value, name);
        case PropType::Number:
        case PropType::Integer: {
            if (!value.is_number()) return wrong_type("a number");
            const double v = value.get<double>();
            if (!std::isfinite(v) || v < spec.min || v > spec.max)
                return Problem{"'" + name + "' is " + plain_number(v) + "; it must be from " + plain_number(spec.min) +
                                   " to " + plain_number(spec.max),
                               std::string(spec.doc)};
            if (spec.type == PropType::Integer && v != std::floor(v))
                return Problem{"'" + name + "' must be a whole number", std::string(spec.doc)};
            break;
        }
    }
    return std::nullopt;
}

std::string pointer_of(std::string_view key) {
    std::string out;
    for (const char c : key) {
        if (c == '~')
            out += "~0";
        else if (c == '/')
            out += "~1";
        else
            out += c;
    }
    return out;
}

// The long lists of a node that were checked in a tree with a revision, kept with what was wrong in them.
struct CheckedLists {
    struct One {
        std::string name;  // of the property
        const Json* value = nullptr;
        std::uint64_t revision = 0;
        std::optional<Problem> problem;
    };
    std::vector<One> lists;
};

// Where a node is in the tree. Its pointer is written out only for an error: a node is declared in every frame.
struct Where {
    const Where* up = nullptr;
    std::size_t child = 0;
    std::string pointer() const { return up ? up->pointer() + "/children/" + std::to_string(child) : std::string(); }
};

struct Builder {
    Ui& ui;
    const KindTable& kinds;
    std::uint64_t revision = 0;

    // As check_value. A list may be long: in a tree with a revision it is gone through only when that changes.
    std::optional<Problem> check(const PropSpec& property, const Json& value, std::string_view key) {
        if (property.type != PropType::Choices && property.type != PropType::Options &&
            property.type != PropType::Rows && property.type != PropType::MenuItems &&
            property.type != PropType::Series)
            return check_value(property, value);
        CheckedLists::One* held = nullptr;
        if (revision != 0) {
            auto& lists = ui.state_while_declared<CheckedLists>(ui.child_id(key)).lists;
            for (CheckedLists::One& one : lists)
                if (one.name == property.name) held = &one;
            if (!held) held = &lists.emplace_back(CheckedLists::One{std::string(property.name), nullptr, 0, {}});
            if (held->value == &value && held->revision == revision) return held->problem;
        }
        ui.note_work(value.size());
        std::optional<Problem> problem = check_value(property, value);
        if (held) {
            held->value = &value;
            held->revision = revision;
            held->problem = problem;
        }
        return problem;
    }

    void build(const Json& node, const Where& where, std::size_t ordinal) {
        const auto byPlace = [ordinal] { return "#" + std::to_string(ordinal); };
        if (!node.is_object()) {
            ui.error(byPlace(), std::string("a node must be an object, got ") + node.type_name(),
                     "Write {\"kind\": \"text\", \"id\": \"title\", \"props\": {\"text\": \"Hello\"}}.",
                     where.pointer());
            return;
        }
        // The id first: the error of a node that has one stands under it.
        const Json* id = member(node, "id");
        const bool hasId = id && id->is_string() && !id->get_ref<const std::string&>().empty() &&
                           id->get_ref<const std::string&>().size() <= kMaxKeyBytes;
        const std::string placed = hasId ? std::string() : byPlace();
        const std::string_view key = hasId ? std::string_view(id->get_ref<const std::string&>()) : placed;
        const auto fail = [&](const std::string& message, const std::string& hint, const std::string& at) {
            ui.error(key, message, hint, where.pointer() + at);
        };
        if (!hasId)
            return fail("a node needs an \"id\": a text of 1 to " + std::to_string(kMaxKeyBytes) + " bytes",
                        "Give every node an id, unique among its siblings.", "/id");

        static const std::vector<std::string> kKeys{"kind", "id", "name", "props", "children"};
        for (const auto& item : node.items())
            if (std::find(kKeys.begin(), kKeys.end(), item.key()) == kKeys.end())
                return fail("a node has no key '" + clipped(item.key(), 64) + "'. " +
                                did_you_mean(clipped(item.key(), 64), kKeys),
                            "Properties go inside \"props\".", "/" + pointer_of(item.key()));

        const Json* kindName = member(node, "kind");
        if (!kindName || !kindName->is_string())
            return fail("a node needs a \"kind\"", did_you_mean("", kinds.names()), "/kind");
        const KindSpec* spec = kinds.find(kindName->get_ref<const std::string&>());
        if (!spec) {
            const std::string written = clipped(kindName->get_ref<const std::string&>(), 64);
            return fail("there is no kind of node '" + written + "'", did_you_mean(written, kinds.names()), "/kind");
        }

        NodeDesc desc;
        desc.kind = spec->name;
        desc.role = spec->role;
        if (const Json* name = member(node, "name")) {
            if (const auto problem = check_text(*name, "name")) return fail(problem->message, problem->hint, "/name");
            desc.name = text_of(*name);
        }

        const Json* props = member(node, "props");
        static const Json kNoProps = Json::object();
        if (props && !props->is_object())
            return fail(std::string("\"props\" must be an object, got ") + props->type_name(),
                        "Write \"props\": {\"gap\": 8}.", "/props");
        const Props& given = props ? *props : kNoProps;
        for (const auto& item : given.items()) {
            const PropSpec* property = find_prop(*spec, item.key());
            if (!property) {
                const std::string name = clipped(item.key(), 64);
                return fail("the kind '" + spec->name + "' has no property '" + name + "'. " +
                                did_you_mean(name, prop_names(*spec)),
                            "The properties of each kind are in docs/design/TOOLUI.md and TOOLUI_WIDGETS.md.",
                            "/props/" + pointer_of(item.key()));
            }
            if (const auto problem = check(*property, item.value(), key))
                return fail(problem->message, problem->hint, "/props/" + pointer_of(item.key()));
        }

        const Json* children = member(node, "children");
        if (children && !spec->container)
            return fail("the kind '" + spec->name + "' has no children", "Take \"children\" out.", "/children");
        if (children && !children->is_array())
            return fail(std::string("\"children\" must be a list, got ") + children->type_name(),
                        "Write \"children\": [ ... ].", "/children");

        common(*spec, given, desc);
        // What this node and those in it are of, for as long as they are declared.
        const Json* target = member(given, "target");
        const bool targets = target && target->is_string() && find_prop(*spec, "target");
        const std::string outer(targets ? ui.edit_target() : std::string_view());
        if (targets) ui.edit_target(target->get_ref<const std::string&>());
        declare(*spec, given, desc, key, children, where);
        if (targets) ui.edit_target(outer);
    }

    void declare(const KindSpec& kindSpec, const Props& given, NodeDesc& desc, std::string_view key,
                 const Json* children, const Where& where) {
        const KindSpec* spec = &kindSpec;
        if (spec->declare) {
            const std::size_t count = children ? children->size() : 0;
            DataNode data{ui, key, desc.name, given, desc, count, {}, revision};
            data.child = [&](std::size_t i) { build((*children)[i], Where{&where, i}, i); };
            const bool before = ui.declaring_data();
            ui.set_declaring_data(true);
            spec->declare(data);
            ui.set_declaring_data(before);
            return;
        }
        if (spec->apply) spec->apply(given, desc);
        desc.fromData = true;

        if (!spec->container) {
            ui.leaf(key, desc);
            return;
        }
        if (ui.open(key, desc) != kNoNode && children) {
            for (std::size_t i = 0; i < children->size() && !ui.full(); ++i) build((*children)[i], Where{&where, i}, i);
        }
        ui.close();
    }

    static const PropSpec* find_prop(const KindSpec& spec, std::string_view name) {
        for (const PropSpec& p : spec.props)
            if (p.name == name) return &p;
        for (const PropSpec& p : KindTable::common_props())
            if (p.name == name) return &p;
        return nullptr;
    }

    static std::vector<std::string> prop_names(const KindSpec& spec) {
        std::vector<std::string> out;
        for (const PropSpec& p : spec.props) out.emplace_back(p.name);
        for (const PropSpec& p : KindTable::common_props())
            if (std::find(out.begin(), out.end(), p.name) == out.end()) out.emplace_back(p.name);
        return out;
    }

    // The properties every kind has. One that the kind redefines is the kind's own: only its `apply` reads it.
    // Only what is written is looked at: a node is declared in every frame that draws it, and most say none of these.
    static void common(const KindSpec& spec, const Props& given, NodeDesc& desc) {
        Layout& layout = desc.layout;
        layout.width = layout.height = layout.minWidth = layout.minHeight = kAuto;
        layout.maxWidth = layout.maxHeight = kAuto;
        layout.grow = 0.0f;
        layout.shrink = 1.0f;
        layout.alignSelf = Align::Auto;
        desc.enabled = desc.shown = true;
        desc.selected = false;
        for (const auto& item : given.items()) {
            const std::string_view name = item.key();
            if (std::any_of(spec.props.begin(), spec.props.end(), [&](const PropSpec& p) { return p.name == name; }))
                continue;
            if (name == "width")
                layout.width = number(given, name, kAuto);
            else if (name == "height")
                layout.height = number(given, name, kAuto);
            else if (name == "minWidth")
                layout.minWidth = number(given, name, kAuto);
            else if (name == "minHeight")
                layout.minHeight = number(given, name, kAuto);
            else if (name == "maxWidth")
                layout.maxWidth = number(given, name, kAuto);
            else if (name == "maxHeight")
                layout.maxHeight = number(given, name, kAuto);
            else if (name == "grow")
                layout.grow = number(given, name, 0.0f);
            else if (name == "shrink")
                layout.shrink = number(given, name, 1.0f);
            else if (name == "alignSelf") {
                constexpr std::array<Align, 5> kAligns{Align::Auto, Align::Start, Align::Center, Align::End,
                                                       Align::Stretch};
                layout.alignSelf = kAligns[std::size_t(choice(given, name, "auto|start|center|end|stretch", 0))];
            } else if (name == "enabled")
                desc.enabled = flag(given, name, true);
            else if (name == "reason")
                desc.reason = text_of(item.value());
            else if (name == "tooltip")
                desc.tooltip = text_of(item.value());
            else if (name == "shown")
                desc.shown = flag(given, name, true);
            else if (name == "selected")
                desc.selected = flag(given, name, false);
        }
    }
};

}  // namespace

std::string_view prop_type_name(PropType type) {
    constexpr std::array<std::string_view, 18> kNames{
        "bool", "number", "integer",  "string",    "text",    "enum", "space", "choices",  "options",
        "rows", "icon",   "shortcut", "menuItems", "numbers", "tabs", "color", "gradient", "series"};
    return kNames[std::size_t(type)];
}

std::span<const PropSpec> KindTable::common_props() { return kCommonProps; }

const KindTable& KindTable::core() {
    static const KindTable kCore = [] {
        KindTable out;
        out.add(kind("row", Role::None, true, container_props({}), "Children side by side.", apply_row));
        out.add(kind("column", Role::None, true, container_props({}), "Children one under the other.", apply_column));
        out.add(kind("scroll", Role::ScrollArea, true, container_props({kScrollAxis, kDirection}),
                     "A column (or row) that scrolls when its content is longer than itself.", apply_scroll));
        {
            std::vector<PropSpec> props = container_props({kDirection});
            props.insert(props.end(), kOverlayProps.begin(), kOverlayProps.end());
            out.add(kind("overlay", Role::None, true, std::move(props),
                         "Drawn above everything, next to a node; it flips and slides to stay in the window.",
                         apply_overlay));
        }
        out.add(kind("text", Role::Text, false, {kTextProps.begin(), kTextProps.end()}, "A text.", apply_text));
        out.add(kind("spacer", Role::None, false, {kSpacerGrow}, "Takes free space.", apply_spacer));
        return out;
    }();
    return kCore;
}

void KindTable::add(KindSpec spec) {
    for (KindSpec& have : kinds_) {
        if (have.name == spec.name) {
            have = std::move(spec);
            return;
        }
    }
    kinds_.push_back(std::move(spec));
}

const KindSpec* KindTable::find(std::string_view name) const {
    for (const KindSpec& spec : kinds_)
        if (spec.name == name) return &spec;
    return nullptr;
}

std::vector<std::string> KindTable::names() const {
    std::vector<std::string> out;
    for (const KindSpec& spec : kinds_) out.push_back(spec.name);
    return out;
}

Json KindTable::describe() const {
    Json out = Json::array();
    const auto prop = [](const PropSpec& p) {
        Json entry = {{"name", p.name}, {"type", prop_type_name(p.type)}, {"doc", p.doc}};
        if (p.type == PropType::Number || p.type == PropType::Integer) {
            entry["min"] = p.min;
            entry["max"] = p.max;
        }
        if (p.type == PropType::Enum) entry["choices"] = choice_list(p.choices);
        if (!p.fallback.empty()) entry["default"] = parse_json_lenient(p.fallback);
        return entry;
    };
    for (const KindSpec& spec : kinds_) {
        Json props = Json::array();
        for (const PropSpec& p : spec.props) props.push_back(prop(p));
        // A kind that has its own version of a common property says it once.
        for (const PropSpec& p : common_props())
            if (std::none_of(spec.props.begin(), spec.props.end(),
                             [&](const PropSpec& own) { return own.name == p.name; }))
                props.push_back(prop(p));
        out.push_back({{"kind", spec.name},
                       {"role", node_role_name(spec.role)},
                       {"container", spec.container},
                       {"doc", spec.doc},
                       {"props", std::move(props)}});
    }
    return out;
}

bool DataNode::changed(DataSeen& seen, std::string_view prop) const {
    static const Json kNone;
    const Json* found = member(props, prop);
    const Json& value = found ? *found : kNone;
    const std::uint64_t texts = ui.strings().generation();
    bool same = seen.made && seen.texts == texts && seen.revision == revision;
    if (same && revision != 0) {
        same = seen.value == &value;
    } else if (same) {
        ui.note_work(value.size());
        same = seen.copy == value;
    }
    if (same) return false;
    seen.made = true;
    seen.texts = texts;
    seen.revision = revision;
    seen.value = &value;
    seen.copy = revision != 0 ? Json() : value;
    return true;
}

void build_from_data(Ui& ui, const Json& tree, const KindTable& kinds, std::uint64_t revision) {
    Builder builder{ui, kinds, revision};
    builder.build(tree, Where{}, 0);
}

}  // namespace fa::toolui
