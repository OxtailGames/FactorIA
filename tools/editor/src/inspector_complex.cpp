// The drawers of the Inspector for what holds many values: JSON boxes, lists, maps, curves, gradients and the params of
// a material. Lists and maps declare only the rows on screen once they are long.
#include <algorithm>
#include <cmath>
#include <format>
#include <limits>

#include "fa/core/math.h"
#include "fa/scene/curve.h"
#include "fa/toolui/drag.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/curves.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/lists.h"
#include "fa/toolui/widgets/pickers.h"
#include "fa/toolui/widgets/text.h"
#include "inspector_drawers.h"

namespace fa::editor {
namespace {

using toolui::operator""_k;
using toolui::literal_text;

constexpr std::size_t kPlainRows = 24;  // a list or map up to so long is rows of the panel, a longer one scrolls
constexpr std::size_t kShownRows = 8;   // rows the box of a long one shows
// A long array is read by parts of so many elements: those a row on the screen is in, and no others.
constexpr std::size_t kChunk = 32;
constexpr std::string_view kDash = "\xE2\x80\x94";

toolui::Layout grow() {
    toolui::Layout l;
    l.grow = 1.0f;
    l.minWidth = 0.0f;
    return l;
}

toolui::Layout row_of(toolui::Space gap) {
    toolui::Layout l = grow();
    l.direction = toolui::Direction::Row;
    l.gap = gap;
    return l;
}

const toolui::TextLook kNote{.font = toolui::FontStep::Small, .wrap = true};

// ---- One value of a list or a map -----------------------------------------------------------------------------------

struct Edit {
    std::optional<Json> value;
    bool done = false;
};

struct ElementDraft {
    std::string text, error;
};

// A vector as one row of numbers: its value while it is dragged or typed, and whether that is over.
Edit draw_vector(toolui::Ui& ui, std::string_view key, const std::string& name, const Json& v,
                 std::optional<double> min, std::optional<double> max, bool enabled, const std::string& reason) {
    Edit out;
    toolui::VectorFieldProps p;
    p.name = literal_text(name);
    p.count = int(v.size());
    for (std::size_t i = 0; i < v.size(); ++i) p.values[i] = v[i].get<double>();
    if (min) p.min = *min;
    if (max) p.max = *max;
    p.enabled = enabled;
    p.reason = literal_text(reason);
    p.layout = grow();
    const auto r = toolui::vector_field(ui, key, p);
    if (r.changed || r.cancelled) {
        Json list = Json::array();
        for (std::size_t i = 0; i < v.size(); ++i) list.push_back(inspector_number(r.values[i], false));
        out.value = std::move(list);
    }
    out.done = r.committed || r.cancelled;
    return out;
}

bool short_number_list(const Json& v) {
    return v.is_array() && v.size() >= 2 && v.size() <= 4 &&
           std::all_of(v.begin(), v.end(), [](const Json& n) { return n.is_number(); });
}

Edit draw_element(toolui::Ui& ui, std::string_view key, const std::string& name, const Json& v, bool whole,
                  bool enabled, const std::string& reason) {
    Edit out;
    if (v.is_boolean()) {
        toolui::CheckboxProps p;
        p.name = literal_text(name);
        p.hideName = true;
        p.value = v.get<bool>() ? toolui::CheckState::On : toolui::CheckState::Off;
        p.enabled = enabled;
        p.reason = literal_text(reason);
        const auto r = toolui::checkbox(ui, key, p);
        if (r.changed) out = {Json(r.checked), true};
    } else if (v.is_number()) {
        toolui::NumberFieldProps p;
        p.name = literal_text(name);
        p.value = v.get<double>();
        p.decimals = whole ? 0 : -1;
        p.step = whole ? 1.0 : 0.01;
        p.enabled = enabled;
        p.reason = literal_text(reason);
        p.layout = grow();
        const auto r = toolui::number_field(ui, key, p);
        // A number that was written whole stays whole while it is given whole numbers; it takes decimals all the same.
        const bool stays = v.is_number_integer() && r.value == std::floor(r.value) && std::fabs(r.value) < 2147483647.0;
        if (r.changed || r.cancelled) out.value = inspector_number(r.value, whole || stays);
        out.done = r.committed || r.cancelled;
    } else if (v.is_string()) {
        const std::string now = v.get<std::string>();
        toolui::TextFieldProps p;
        p.name = literal_text(name);
        p.value = now;
        p.enabled = enabled;
        p.reason = literal_text(reason);
        p.layout = grow();
        const auto r = toolui::text_field(ui, key, p);
        if (r.committed && r.value != now) out = {Json(r.value), true};
    } else if (short_number_list(v)) {
        out = draw_vector(ui, key, name, v, std::nullopt, std::nullopt, enabled, reason);
    } else {  // nested: its JSON in a line
        ElementDraft& draft = target_state<ElementDraft>(ui, ui.child_id(key));
        const std::string now = v.dump();
        toolui::TextFieldProps p;
        p.name = literal_text(name);
        p.value = draft.error.empty() ? now : draft.text;
        if (!draft.error.empty()) p.error = literal_text(draft.error);
        p.tooltip = "editor.inspector.jsonTip"_k;
        p.enabled = enabled;
        p.reason = literal_text(reason);
        p.layout = grow();
        const auto r = toolui::text_field(ui, key, p);
        if (r.committed && r.value != now) {
            if (auto parsed = parse_json_box(r.value)) {
                draft = {};
                out = {std::move(*parsed), true};
            } else {
                draft = {r.value, parsed.error().message};
            }
        } else if (r.cancelled) {
            draft = {};
        }
    }
    return out;
}

// A new value of a kind a field documents (FieldInfo::element) or the user picked.
Json value_of_kind(std::string_view kind) {
    if (kind == "bool") return false;
    if (kind == "integer") return 0;
    if (kind == "number") return 0.0;
    if (kind == "string") return "";
    if (kind == "color") return "#ffffff";
    if (kind == "vec2") return Json::array({0, 0});
    if (kind == "vec3") return Json::array({0, 0, 0});
    if (kind == "list") return Json::array();
    return Json::object();
}

// What the values of a list or map that says nothing about them are like: the last one; "number" while it is empty.
std::string kind_like(const Json& held) {
    if (held.empty()) return "number";
    const Json* last = held.is_object() ? &std::prev(held.end()).value() : &held.back();
    if (last->is_boolean()) return "bool";
    if (last->is_string()) return "string";
    if (last->is_array()) return "list";
    if (last->is_object()) return "object";
    return "number";
}

// The box that asks what the next value of a map or an empty list of free values is.
void kind_box(toolui::Ui& ui, std::string& kind, const Json& held, bool enabled, const std::string& reason) {
    static const std::vector<toolui::DropOption> kKinds{{.key = "number", .name = "editor.inspector.kindNumber"_k},
                                                        {.key = "string", .name = "editor.inspector.kindText"_k},
                                                        {.key = "bool", .name = "editor.inspector.kindBool"_k},
                                                        {.key = "list", .name = "editor.inspector.kindList"_k},
                                                        {.key = "object", .name = "editor.inspector.kindObject"_k}};
    toolui::DropDownProps p;
    p.name = "editor.inspector.kind"_k;
    p.tooltip = "editor.inspector.kind"_k;
    p.options = kKinds;
    p.value = kind.empty() ? kind_like(held) : kind;
    p.enabled = enabled;
    p.reason = literal_text(reason);
    const auto r = toolui::drop_down(ui, "kind", p);
    if (r.changed) kind = r.value;
}

// What a new element of a list is, when the field does not say: like the last one.
Json new_element(const Json& list) {
    const Json& last = list.back();
    if (last.is_number()) return last.is_number_float() ? Json(0.0) : Json(0);
    if (last.is_string()) return "";
    if (last.is_boolean()) return false;
    return last;
}

// The keys of the rows of a long list are their positions, of a long map its keys.
class Rows : public toolui::ListModel {
public:
    std::size_t length = 0;
    const std::vector<std::string>* keys = nullptr;  // null: a list
    std::uint64_t changes = 1;

    std::size_t count() const override { return length; }
    std::string key(std::size_t row) const override { return keys ? (*keys)[row] : std::to_string(row); }
    std::optional<std::size_t> index_of(std::string_view k) const override {
        if (keys) {
            const auto it = std::lower_bound(keys->begin(), keys->end(), k);
            if (it == keys->end() || *it != k) return std::nullopt;
            return std::size_t(it - keys->begin());
        }
        std::size_t row = 0;
        for (const char c : k) {
            if (c < '0' || c > '9' || row > length) return std::nullopt;
            row = row * 10 + std::size_t(c - '0');
        }
        return !k.empty() && row < length ? std::optional(row) : std::nullopt;
    }
    std::string text(std::size_t row) const override { return key(row); }
    std::uint64_t revision() const override { return changes; }
};

struct Collection {
    std::uint64_t readAt = ~std::uint64_t(0);
    Json full;                          // the list or map; empty for a list read by parts
    bool windowed = false;              // a long list: `parts` holds what was read of it
    bool filtered = false;              // `keys` are those InspectorField::keyShown accepts
    std::map<std::size_t, Json> parts;  // part number -> its elements
    std::vector<std::string> keys;      // of a map, sorted as the JSON object is
    Rows rows;
    toolui::Selection selection;
    std::string newKey, newKind;  // of what "Add" makes next; newKind "": as the values there are
};

Collection& collection_of(InspectorField& f, const std::string& id, bool map) {
    Collection& c = target_state<Collection>(f.ui, id);
    if (c.readAt != f.readAt || (map && (f.keyShown || c.filtered))) {
        c.readAt = f.readAt;
        c.filtered = map && f.keyShown != nullptr;
        const bool cut = f.value.is_object() && (map ? f.value.contains("$keys") : f.value.contains("$elements"));
        c.windowed = !map && cut;
        c.parts.clear();
        c.full = c.windowed ? Json::array() : cut ? f.host.full_value(f.type.name, f.field.name) : f.value;
        c.keys.clear();
        if (map && c.full.is_object())
            for (const auto& [k, v] : c.full.items())
                if (!f.keyShown || f.keyShown(k)) c.keys.push_back(k);
        c.rows.keys = map ? &c.keys : nullptr;
        c.rows.length = map                 ? c.keys.size()
                        : c.windowed        ? f.value["$elements"].get<std::size_t>()
                        : c.full.is_array() ? c.full.size()
                                            : 0;
        c.rows.changes = f.readAt;  // moves with the epoch of the model, over a reset state too
        if (c.filtered)             // and with which keys another drawer left
            for (const std::string& k : c.keys) c.rows.changes = c.rows.changes * 31 + std::hash<std::string>{}(k);
    }
    return c;
}

// Element `i` of a list, read with those around it the first time a row asks.
const Json& element_of(InspectorField& f, Collection& c, std::size_t i) {
    if (!c.windowed) return c.full[i];
    const auto [it, fresh] = c.parts.try_emplace(i / kChunk);
    if (fresh) it->second = f.host.range(f.type.name, f.field.name, (i / kChunk) * kChunk, kChunk).elements;
    static const Json kNone;
    return i % kChunk < it->second.size() ? std::as_const(it->second)[i % kChunk] : kNone;
}

// The rows themselves: plain ones while they are few, else a list that declares those on screen. `row(i)` declares what
// is in row i of the open node. Gives back a drop of one row on another.
template <class Row>
std::optional<toolui::Drop> draw_rows(InspectorField& f, Collection& c, const std::string& dragKind, Row&& row) {
    if (c.rows.length <= kPlainRows) {
        for (std::size_t i = 0; i < c.rows.length; ++i) {
            const std::string key = c.rows.key(i);
            f.ui.row("e" + key, row_of(toolui::Space::X4));
            row(i);
            f.ui.close();
        }
        return std::nullopt;
    }
    toolui::ListProps p;
    p.name = literal_text(f.field.name);
    p.model = &c.rows;
    p.selection = &c.selection;
    p.multiple = false;
    p.typeToFind = false;
    p.content = [&](toolui::Ui&, const toolui::RowInfo& info) {
        if (const auto i = c.rows.index_of(info.key)) row(*i);
    };
    if (!dragKind.empty() && f.enabled) {
        p.drag = [&](const std::vector<std::string>& keys) -> std::optional<toolui::DragData> {
            if (keys.size() != 1) return std::nullopt;
            return toolui::DragData{.kind = dragKind, .data = keys.front(), .label = keys.front()};
        };
        p.accept = [&](const toolui::DragData& data, const toolui::DropPlace&) {
            return data.kind == dragKind ? toolui::drop_accept() : toolui::drop_refuse();
        };
    }
    p.layout.height = float(kShownRows) * f.ui.theme().size(toolui::Size::Control);
    p.layout.shrink = 0.0f;
    return toolui::list(f.ui, "list", p).dropped;
}

bool row_button(toolui::Ui& ui, std::string_view key, const toolui::Text& name, toolui::Icon icon, bool enabled) {
    toolui::ButtonProps p;
    p.name = name;
    p.icon = icon;
    p.bare = true;
    p.tooltip = name;
    p.enabled = enabled;
    return toolui::button(ui, key, p).clicked;
}

// ---- Curves ---------------------------------------------------------------------------------------------------------

class CurveDraw : public toolui::CurveModel {
public:
    std::vector<toolui::CurveKeyPoint> keys;
    CurveInterp interp = CurveInterp::Linear;
    std::uint32_t nextId = 1;
    std::uint64_t changes = 1;
    std::uint64_t readAt = ~std::uint64_t(0);
    bool live = false;  // a gesture is under way: what the world says waits

    std::size_t curve_count() const override { return 1; }
    toolui::CurveInfo curve(std::size_t) const override { return {.key = "v", .name = "value", .modes = 0}; }
    std::uint64_t revision() const override { return changes; }
    std::uint64_t curve_revision(std::size_t) const override { return changes; }
    std::size_t key_count(std::size_t) const override { return keys.size(); }
    toolui::CurveKeyPoint key(std::size_t, std::size_t k) const override { return keys[k]; }
    void sample(std::size_t, std::span<const double> times, std::span<double> values) const override {
        const Curve c = as_curve();
        for (std::size_t i = 0; i < times.size() && i < values.size(); ++i)
            values[i] = double(c.eval_or(float(times[i]), 1.0f));
    }
    double min_time(std::size_t) const override { return 0.0; }
    double max_time(std::size_t) const override { return 1.0; }

    Curve as_curve() const {
        Curve c;
        c.interp = interp;
        for (const auto& k : keys) c.keys.push_back({float(k.t), float(k.value)});
        return c;
    }
    toolui::CurveSegment segment() const {
        return interp == CurveInterp::Step     ? toolui::CurveSegment::Step
               : interp == CurveInterp::Smooth ? toolui::CurveSegment::Smooth
                                               : toolui::CurveSegment::Linear;
    }
    void load(const Json& value) {
        Curve c;
        if (auto parsed = Curve::parse(value, "curve")) c = std::move(*parsed);
        interp = c.interp;
        keys.resize(c.keys.size());
        for (std::size_t i = 0; i < c.keys.size(); ++i) {
            if (keys[i].id == 0) keys[i].id = nextId++;
            keys[i].t = double(c.keys[i].t);
            keys[i].value = double(c.keys[i].value);
            keys[i].segment = segment();
        }
        ++changes;
    }
    void sort() {
        std::stable_sort(keys.begin(), keys.end(), [](const auto& a, const auto& b) { return a.t < b.t; });
        ++changes;
    }
    Json to_value() const {
        Json list = Json::array();
        for (const auto& k : keys)
            list.push_back(Json::array({inspector_number(k.t, false), inspector_number(k.value, false)}));
        if (interp == CurveInterp::Linear || list.empty()) return list;
        return Json::object({{"keys", list}, {"interp", interp == CurveInterp::Step ? "step" : "smooth"}});
    }
};

struct JsonDraft {
    std::uint64_t readAt = ~std::uint64_t(0);
    std::string shown, draft, error;
};

}  // namespace

InspectorChange draw_json_field(InspectorField& f) {
    InspectorChange out;
    const std::string id = f.ui.child_id("v");
    if (f.mix.mixed) {  // one box cannot show several values
        f.host.named("insp:" + f.path, id, f.enabled);
        f.ui.text("v", toolui::Text("editor.inspector_complex.say.differsSelectOneEntityTo"_k, Json{{"kDash", kDash}}),
                  kNote);
        return out;
    }
    // A very long list as one text would be read and written whole each time it moves: its rows edit it.
    if (const auto n = inspector_array_length(f.value); n && *n > kInspectorArrayEditMax) {
        f.host.named("insp:" + f.path, id, f.enabled);
        f.ui.text("v", toolui::Text("editor.inspector_complex.say.elementsTooLongToEdit"_k, Json{{"n", *n}}), kNote);
        return out;
    }
    JsonDraft& d = target_state<JsonDraft>(f.ui, id);
    if (d.readAt != f.readAt) {
        d.readAt = f.readAt;
        const bool cut = f.value.is_object() && (f.value.contains("$elements") || f.value.contains("$keys"));
        d.shown = (cut ? f.host.full_value(f.type.name, f.field.name) : f.value).dump();
    }
    f.ui.column("json", grow());
    toolui::TextAreaProps p;
    p.name = literal_text(f.field.name);
    p.value = d.error.empty() ? d.shown : d.draft;
    p.tooltip = literal_text(f.tip);
    p.enabled = f.enabled;
    p.reason = literal_text(f.reason);
    p.rows = 2;
    p.maxRows = 12;
    const std::string box = f.ui.child_id("v");
    f.host.named("insp:" + f.path, box, f.enabled);
    const auto r = toolui::text_area(f.ui, "v", p);
    if (r.committed && r.value != d.shown) {
        if (auto parsed = parse_json_box(r.value)) {
            d.error.clear();
            out.value = std::move(*parsed);
            out.done = true;
        } else {
            d.draft = r.value;
            d.error = parsed.error().message;
        }
    } else if (r.cancelled) {
        d.error.clear();
    }
    if (!d.error.empty()) {
        f.ui.text("error", toolui::Text("editor.inspector_complex.say.notApplied"_k, Json{{"error", d.error}}), kNote);
        toolui::ButtonProps revert;
        revert.name = "editor.inspector.revertText"_k;
        if (toolui::button(f.ui, "revert", revert).clicked) d.error.clear();
    }
    f.ui.close();
    return out;
}

InspectorChange draw_array_field(InspectorField& f) {
    InspectorChange out;
    if (f.mix.mixed) return draw_json_field(f);
    f.ui.column("array", grow());
    const std::string id = f.ui.child_id("add");
    Collection& c = collection_of(f, id, false);
    if (!c.windowed && !c.full.is_array()) {
        f.ui.close();
        return draw_json_field(f);
    }
    const std::size_t n = c.rows.length;
    const bool typed = is_array_kind(f.field.kind);
    const bool whole =
        f.field.kind == FieldKind::ArrayI32 || f.field.kind == FieldKind::ArrayU8 || f.field.element == "integer";
    const bool asksKind = !typed && f.field.element.empty() && n == 0;
    f.host.named("insp:" + f.path, f.ui.child_id("count"), f.enabled);
    f.ui.text("count", toolui::Text("editor.inspector_complex.say.element"_k, Json{{"count", n}}), kNote);
    std::optional<std::pair<std::size_t, Edit>> changed;
    std::optional<std::size_t> removed;
    std::optional<std::pair<std::size_t, std::size_t>> moved;  // from, to
    const std::string dragKind = "insp-array:" + f.path;
    const auto dropped = draw_rows(f, c, dragKind, [&](std::size_t i) {
        toolui::Layout index;
        index.width = f.ui.theme().size(toolui::Size::Control) * 2.0f;
        index.shrink = 0.0f;
        f.ui.text("i", literal_text(std::to_string(i)), toolui::TextLook{.tabular = true}, index);
        const std::string name = std::format("{} {}", f.field.name, i);
        f.host.named(std::format("insp:{}[{}]", f.path, i), f.ui.child_id("v"), f.enabled);
        Edit e = draw_element(f.ui, "v", name, element_of(f, c, i), whole, f.enabled, f.reason);
        if (e.value || e.done) changed.emplace(i, std::move(e));
        if (row_button(f.ui, "up", "editor.inspector.moveUp"_k, toolui::Icon::ChevronUp, f.enabled && i > 0))
            moved.emplace(i, i - 1);
        if (row_button(f.ui, "down", "editor.inspector.moveDown"_k, toolui::Icon::ChevronDown, f.enabled && i + 1 < n))
            moved.emplace(i, i + 1);
        if (row_button(f.ui, "remove", "editor.inspector.removeElement"_k, toolui::Icon::Close, f.enabled)) removed = i;
    });
    if (dropped && dropped->data.data.is_string())
        if (const auto from = c.rows.index_of(dropped->data.data.get<std::string>()))
            if (const auto at = c.rows.index_of(dropped->place.key)) {
                std::size_t to = *at + (dropped->place.side == toolui::DropSide::After ? 1 : 0);
                if (to > *from) --to;
                if (to != *from) moved.emplace(*from, to);
            }
    f.ui.row("adding", row_of(toolui::Space::X4));
    if (asksKind) {
        f.host.named("insp:" + f.path + ":kind", f.ui.child_id("kind"), f.enabled);
        kind_box(f.ui, c.newKind, c.full, f.enabled, f.reason);
    }
    toolui::ButtonProps add;
    add.name = "editor.inspector.addElement"_k;
    add.enabled = f.enabled;
    add.reason = literal_text(f.reason);
    f.host.named("insp:" + f.path + ":add", f.ui.child_id("add"), f.enabled);
    const bool added = toolui::button(f.ui, "add", add).clicked;
    f.ui.close();
    f.ui.close();

    if (changed) {
        if (changed->second.value && c.windowed) {  // that element alone is written
            out.value = *changed->second.value;
            out.element = changed->first;
        } else if (changed->second.value) {
            c.full[changed->first] = *changed->second.value;
            out.value = c.full;
        }
        out.done = changed->second.done;
    }
    // Taking one out, putting one in or moving one writes the list again: it is read whole for that, once.
    if (c.windowed && (added || removed || moved)) {
        c.full = f.host.full_value(f.type.name, f.field.name);
        if (!c.full.is_array() || c.full.size() != n) return out;
    }
    Json next;
    if (removed && *removed < n) {
        next = c.full;
        next.erase(*removed);
    } else if (moved && moved->first < n && moved->second < n) {
        next = c.full;
        Json taken = std::move(next[moved->first]);
        next.erase(moved->first);
        next.insert(next.begin() + std::ptrdiff_t(moved->second), std::move(taken));
    } else if (added) {
        next = c.full;
        next.push_back(typed                      ? Json(0)
                       : !f.field.element.empty() ? value_of_kind(f.field.element)
                       : asksKind                 ? value_of_kind(c.newKind.empty() ? kind_like(c.full) : c.newKind)
                                                  : new_element(c.full));
    }
    if (!next.is_null()) {
        out.value = std::move(next);
        out.element.reset();
        out.done = true;
    }
    if (c.windowed) c.full = Json::array();
    return out;
}

InspectorChange draw_map_field(InspectorField& f, const std::function<const InspectorDrawer*(const std::string&)>& of) {
    InspectorChange out;
    if (f.mix.mixed) return draw_json_field(f);
    f.ui.column("map", grow());
    const std::string id = f.ui.child_id("new");
    Collection& c = collection_of(f, id, true);
    if (!c.full.is_object()) {
        f.ui.close();
        return draw_json_field(f);
    }
    std::optional<std::pair<std::string, Edit>> changed;
    std::optional<std::string> removed;
    draw_rows(f, c, {}, [&](std::size_t i) {
        const std::string& k = c.keys[i];
        const Json& v = c.full[k];
        toolui::Layout name;
        name.width = f.ui.theme().size(toolui::Size::Name) * 0.6f;
        name.shrink = 1.0f;
        f.ui.text("k", literal_text(k), {}, name);
        const InspectorDrawer* custom = of ? of(k) : nullptr;
        Edit e;
        if (custom) {
            FieldInfo info;
            info.name = k;
            info.kind = FieldKind::Json;
            const FieldMix mix;
            InspectorField sub{f.ui, f.host,    f.path + "." + k, f.type, info,     v,
                               mix,  f.enabled, f.reason,         f.tip,  f.readAt, f.sibling};
            InspectorChange inner = draw_inspector_field(custom, sub);
            e = {std::move(inner.value), inner.done};
        } else {
            f.host.named("insp:" + f.path + "." + k, f.ui.child_id("v"), f.enabled);
            e = draw_element(f.ui, "v", k, v, f.field.element == "integer", f.enabled, f.reason);
        }
        if (e.value || e.done) changed.emplace(k, std::move(e));
        if (row_button(f.ui, "remove", "editor.inspector.removeKey"_k, toolui::Icon::Close, f.enabled)) removed = k;
    });
    bool added = false;
    if (!f.keyShown || f.keyShown("")) {  // not where the rows of one property are all there is
        f.ui.row("adding", row_of(toolui::Space::X4));
        toolui::TextFieldProps key;
        key.name = "editor.inspector.newKey"_k;
        key.value = c.newKey;
        key.placeholder = "editor.inspector.newKey"_k;
        key.enabled = f.enabled;
        key.reason = literal_text(f.reason);
        key.layout = grow();
        f.host.named("insp:" + f.path, f.ui.child_id("new"), f.enabled);
        const auto typed = toolui::text_field(f.ui, "new", key);
        if (typed.changed || typed.committed) c.newKey = typed.value;
        if (typed.cancelled) c.newKey.clear();
        const bool taken = c.full.contains(c.newKey);
        if (f.field.element.empty()) {
            f.host.named("insp:" + f.path + ":kind", f.ui.child_id("kind"), f.enabled);
            kind_box(f.ui, c.newKind, c.full, f.enabled, f.reason);
        }
        toolui::ButtonProps add;
        add.name = "editor.inspector.addElement"_k;
        add.enabled = f.enabled && !c.newKey.empty() && !taken;
        add.reason = !f.enabled ? literal_text(f.reason)
                     : taken    ? toolui::Text("editor.inspector.keyTaken"_k)
                                : toolui::Text("editor.inspector.keyEmpty"_k);
        f.host.named("insp:" + f.path + ":add", f.ui.child_id("add"), add.enabled);
        added = (toolui::button(f.ui, "add", add).clicked || typed.submitted) && add.enabled;
        f.ui.close();
    }
    f.ui.close();

    if (changed) {
        if (changed->second.value) {
            c.full[changed->first] = *changed->second.value;
            out.value = c.full;
        }
        out.done = changed->second.done;
    }
    if (removed || added) {
        Json next = c.full;
        if (removed) next.erase(*removed);
        if (added)
            next[c.newKey] = value_of_kind(!f.field.element.empty() ? std::string_view(f.field.element)
                                           : c.newKind.empty()      ? std::string_view(kind_like(c.full))
                                                                    : std::string_view(c.newKind));
        if (added) c.newKey.clear();
        out.value = std::move(next);
        out.done = true;
    }
    return out;
}

InspectorChange draw_curve_field(InspectorField& f) {
    InspectorChange out;
    if (f.mix.mixed) return draw_json_field(f);
    f.ui.column("curve", grow());
    const std::string id = f.ui.child_id("v");
    CurveDraw& c = target_state<CurveDraw>(f.ui, id);
    if (c.readAt == ~std::uint64_t(0)) c.changes = f.readAt << 20;  // never a revision of the entity before
    if (!c.live && c.readAt != f.readAt) {
        c.readAt = f.readAt;
        c.load(f.value);
    }
    f.host.named("insp:" + f.path, id, f.enabled);
    toolui::CurveEditorProps p;
    p.name = literal_text(f.field.name);
    p.model = &c;
    p.placeholder = "editor.inspector.noKeys"_k;
    p.tooltip = literal_text(f.tip);
    p.enabled = f.enabled;
    p.reason = literal_text(f.reason);
    p.layout.height = f.ui.theme().size(toolui::Size::Control) * 6.0f;
    p.layout.shrink = 0.0f;
    const auto r = toolui::curve_editor(f.ui, "v", p);
    bool changed = false;
    if (r.edit) {
        for (const toolui::CurveKeyState& s : r.edit->keys)
            for (auto& k : c.keys)
                if (k.id == s.key.id) {
                    k.t = std::clamp(s.key.t, 0.0, 1.0);
                    k.value = s.key.value;
                }
        c.sort();
        c.live = !(r.edit->ended || r.edit->cancelled);
        changed = true;
        out.done = !c.live;
    }
    if (r.add && c.keys.size() < std::size_t(kMaxCurveKeys)) {
        toolui::CurveKeyPoint k = r.add->key;
        k.id = c.nextId++;
        k.t = std::clamp(k.t, 0.0, 1.0);
        k.segment = c.segment();
        c.keys.push_back(k);
        c.sort();
        changed = out.done = true;
    }
    if (!r.remove.empty()) {
        std::erase_if(c.keys, [&](const toolui::CurveKeyPoint& k) {
            return std::any_of(r.remove.begin(), r.remove.end(),
                               [&](const toolui::CurveRemove& gone) { return gone.id == k.id; });
        });
        ++c.changes;
        changed = out.done = true;
    }
    static const std::vector<toolui::DropOption> kInterp{
        {.key = "linear", .name = toolui::Text("editor.inspector_complex.say.linear"_k)},
        {.key = "smooth", .name = toolui::Text("editor.inspector_complex.say.smooth"_k)},
        {.key = "step", .name = toolui::Text("editor.inspector_complex.say.step"_k)}};
    toolui::DropDownProps interp;
    interp.name = "editor.inspector.interpolation"_k;
    interp.options = kInterp;
    interp.value = c.interp == CurveInterp::Step ? "step" : c.interp == CurveInterp::Smooth ? "smooth" : "linear";
    interp.enabled = f.enabled && !c.keys.empty();
    interp.reason = !f.enabled ? literal_text(f.reason) : toolui::Text("editor.inspector.noKeys"_k);
    const auto chosen = toolui::drop_down(f.ui, "interp", interp);
    if (chosen.changed) {
        c.interp = chosen.value == "step"     ? CurveInterp::Step
                   : chosen.value == "smooth" ? CurveInterp::Smooth
                                              : CurveInterp::Linear;
        for (auto& k : c.keys) k.segment = c.segment();
        ++c.changes;
        changed = out.done = true;
    }
    f.ui.close();
    if (changed) out.value = c.to_value();
    return out;
}

InspectorChange draw_material_params_field(InspectorField& f) {
    InspectorChange out;
    const std::string materialField = material_field_of_params(f.field.name);
    const Json* material = f.sibling ? f.sibling(materialField) : nullptr;
    const std::string path = material && material->is_string() ? material->get<std::string>() : std::string();
    const bool cut = f.value.is_object() && f.value.contains("$keys");
    const Json overrides = cut ? f.host.full_value(f.type.name, f.field.name) : f.value;
    const bool overriding = overrides.is_object() && !overrides.empty();
    f.ui.column("material", grow());
    f.host.named("insp:" + f.path, f.ui.child_id("note"), f.enabled);
    if (path.empty()) {
        f.ui.text("note", "editor.inspector.noMaterial"_k, kNote);
        if (overriding) out = draw_json_field(f);
        f.ui.close();
        return out;
    }
    const Result<Json> info = f.host.material_info(path);
    Result<std::vector<MaterialParamSpec>> specs =
        info ? material_params_from_info(*info) : Result<std::vector<MaterialParamSpec>>(info.error());
    if (!specs) {
        f.ui.text("note",
                  toolui::Text("editor.inspector_complex.say.cannotReadTheMaterialS"_k,
                               Json{{"error", specs.error().message}}),
                  kNote);
        out = draw_json_field(f);
        f.ui.close();
        return out;
    }
    if (specs->empty()) f.ui.text("note", "editor.inspector.noParams"_k, kNote);
    const bool ofScene = f.type.name == "SceneSettings";
    const bool ofPass = f.type.name == "PostProcess";  // a custom pass of the post-processing section
    for (const MaterialParamSpec& s : *specs) {
        const bool set = material_param_overridden(s, overrides);
        const Json value = material_param_value(s, overrides);
        std::string tip = s.doc + (s.doc.empty() ? "" : "\n") + s.type;
        if (s.min && s.max) tip += std::format(" ({} to {})", *s.min, *s.max);
        tip += !set      ? "\nUsing the material's default."
               : ofPass  ? "\nSet on this pass (the material's default is overridden)."
               : ofScene ? "\nSet on this scene (the material's default is overridden)."
                         : "\nSet on this entity (the material's default is overridden).";
        const std::string key = "p." + s.name;
        const std::string rowId = f.ui.child_id(key);
        f.host.named("insp:" + material_param_key(f.type.name, "matparam", s.name), rowId + "/control/v", f.enabled);
        f.host.named("insp:" + material_param_key(f.type.name, "matreset", s.name), rowId + "/reset", f.enabled && set);
        toolui::FormRowProps row;
        row.name = literal_text(s.name);
        row.changed = set;
        row.resettable = set;
        row.tooltip = literal_text(tip);
        row.enabled = f.enabled;
        row.reason = literal_text(f.reason);
        const auto r = toolui::form_row(f.ui, key, row, [&] {
            const int arity = material_param_arity(s.type);
            Edit e;
            if (s.type == "color") {
                Color color{1, 1, 1, 1};
                if (Color read; json_to(value, read, nullptr)) color = read;
                toolui::ColorFieldProps p;
                p.name = literal_text(s.name);
                p.value = color;
                p.hdr = color.r > 1.0f || color.g > 1.0f || color.b > 1.0f;
                p.dropper = f.host.dropper();
                p.enabled = f.enabled;
                p.reason = literal_text(f.reason);
                p.layout = grow();
                const auto c = toolui::color_field(f.ui, "v", p);
                if (c.changed || c.cancelled) e.value = to_json(c.value);
                e.done = c.committed || c.cancelled;
            } else if (arity == 1) {
                toolui::NumberFieldProps p;
                p.name = literal_text(s.name);
                p.value = value.is_number() ? value.get<double>() : 0.0;
                if (s.min) p.min = *s.min;
                if (s.max) p.max = *s.max;
                p.step = s.min && s.max && *s.max > *s.min ? (*s.max - *s.min) / 200.0 : 0.01;
                p.enabled = f.enabled;
                p.reason = literal_text(f.reason);
                p.layout = grow();
                const auto c = toolui::number_field(f.ui, "v", p);
                if (c.changed || c.cancelled) e.value = inspector_number(c.value, false);
                e.done = c.committed || c.cancelled;
            } else if (arity > 1) {
                Json list = Json::array();
                for (int i = 0; i < arity; ++i) {
                    const std::size_t k = std::size_t(i);
                    list.push_back(value.is_array() && k < value.size() && value[k].is_number() ? value[k] : Json(0.0));
                }
                e = draw_vector(f.ui, "v", s.name, list, s.min, s.max, f.enabled, f.reason);
            } else {
                f.ui.text("v", toolui::Text("editor.inspector_complex.say.notEditableHere"_k, Json{{"type", s.type}}),
                          kNote);
            }
            if (e.value || e.done) {
                if (e.value) out.value = Json::object({{s.name, std::move(*e.value)}});
                out.done = e.done;
            }
        });
        if (r.reset) {
            out.value = Json::object({{s.name, nullptr}});
            out.done = true;
        }
    }
    if (overriding) {
        // A texture of the material is overridden under its name too: it has no row here, and it is declared.
        std::vector<std::string> textures;
        if (const auto it = info->find("textures"); it != info->end() && it->is_array())
            for (const Json& t : *it)
                if (t.is_object() && t.contains("name") && t["name"].is_string())
                    textures.push_back(t["name"].get<std::string>());
        std::string unknown;
        for (const auto& [k, v] : overrides.items())
            if (std::none_of(specs->begin(), specs->end(), [&](const MaterialParamSpec& s) { return s.name == k; }) &&
                std::find(textures.begin(), textures.end(), k) == textures.end())
                unknown += (unknown.empty() ? "" : ", ") + k;
        if (!unknown.empty())
            f.ui.text(
                "unknown",
                toolui::Text("editor.inspector_complex.say.overridesThisMaterialDoesNot"_k, Json{{"unknown", unknown}}),
                kNote);
    }
    f.ui.close();
    return out;
}

void add_builtin_drawers(InspectorDrawers& drawers) {
    for (const char* name : {"ParticleEmitter.colorGradient", "ParticleEmitter.trailGradient"})
        drawers.add(name, [](InspectorField& f) {
            InspectorChange out;
            if (f.mix.mixed) return draw_json_field(f);
            Gradient gradient;
            if (auto parsed = Gradient::parse(f.value, "gradient")) gradient = std::move(*parsed);
            f.host.named("insp:" + f.path, f.ui.child_id("v"), f.enabled);
            toolui::GradientEditorProps p;
            p.name = literal_text(f.field.name);
            p.value = std::move(gradient);
            p.dropper = f.host.dropper();
            p.tooltip = literal_text(f.tip);
            p.enabled = f.enabled;
            p.reason = literal_text(f.reason);
            p.layout = grow();
            const auto r = toolui::gradient_editor(f.ui, "v", p);
            if (r.changed || r.cancelled) {
                Json list = Json::array();
                for (const GradientKey& k : r.value.keys)
                    list.push_back(Json::array({inspector_number(double(k.t), false), to_json(k.color)}));
                out.value = std::move(list);
            }
            out.done = r.committed || r.cancelled;
            return out;
        });
    for (const char* name : {"ParticleEmitter.sizeCurve", "ParticleEmitter.speedCurve", "ParticleEmitter.alphaCurve",
                             "ParticleEmitter.trailWidthCurve"})
        drawers.add(name, draw_curve_field);
    drawers.add("Script.props", [&drawers](InspectorField& f) {
        const Json* path = f.sibling ? f.sibling("path") : nullptr;
        const std::string script = path && path->is_string() ? path->get<std::string>() : std::string();
        return draw_map_field(f, [&](const std::string& key) { return drawers.find_script(script, key); });
    });
}

}  // namespace fa::editor
