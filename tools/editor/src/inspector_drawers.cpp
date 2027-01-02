// The registry of the Inspector's drawers and the drawers of one value: numbers, vectors, colours, choices, text, files
// and entities. The ones for what holds many values are in inspector_complex.cpp.
#include "inspector_drawers.h"

#include <algorithm>
#include <cmath>
#include <exception>
#include <format>
#include <limits>

#include "fa/core/math.h"
#include "fa/core/palette.h"
#include "fa/scene/world.h"
#include "fa/toolui/drag.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/pickers.h"

namespace fa::editor {
namespace {

using toolui::operator""_k;
using toolui::literal_text;

constexpr std::string_view kDash = "\xE2\x80\x94";  // the values of the selection differ

// The picker of an entity or of a file: whether its list was open in the last build, so that the list of every entity or
// file is only made while somebody looks at it.
struct ListPick {
    bool open = false;
};

toolui::Layout grow() {
    toolui::Layout l;
    l.grow = 1.0f;
    l.minWidth = 0.0f;
    return l;
}

toolui::Layout row_of(toolui::Space gap, bool wraps = false) {
    toolui::Layout l = grow();
    l.direction = toolui::Direction::Row;
    l.gap = gap;
    l.wrap = wraps;
    return l;
}

void name_widget(InspectorField& f, std::string_view nodeId, std::string_view suffix = {}) {
    f.host.named("insp:" + f.path + std::string(suffix), nodeId, f.enabled);
}

InspectorChange draw_bool(InspectorField& f) {
    InspectorChange out;
    name_widget(f, f.ui.child_id("v"));
    toolui::CheckboxProps p;
    p.name = literal_text(f.field.name);
    p.hideName = true;
    p.value = f.mix.mixed                                   ? toolui::CheckState::Mixed
              : f.value.is_boolean() && f.value.get<bool>() ? toolui::CheckState::On
                                                            : toolui::CheckState::Off;
    p.tooltip = literal_text(f.tip);
    p.enabled = f.enabled;
    p.reason = literal_text(f.reason);
    const auto r = toolui::checkbox(f.ui, "v", p);
    if (r.changed) {
        out.value = r.checked;
        out.done = true;
    }
    return out;
}

InspectorChange draw_number(InspectorField& f) {
    InspectorChange out;
    const bool whole = f.field.kind == FieldKind::Int;
    const double v = f.value.is_number() ? f.value.get<double>() : 0.0;
    name_widget(f, f.ui.child_id("v"));
    toolui::NumberFieldProps p;
    p.name = literal_text(f.field.name);
    p.value = v;
    p.mixed = f.mix.mixed;
    if (field_has_range(f.field)) {
        p.min = f.field.minValue;
        p.max = f.field.maxValue;
    } else if (whole) {
        p.min = std::numeric_limits<std::int32_t>::min();
        p.max = std::numeric_limits<std::int32_t>::max();
    }
    p.step = drag_speed_for(f.field, v);
    p.limitsTyped = false;  // a typed number beyond range() is refused by the command, which says why
    p.decimals = whole ? 0 : -1;
    if (f.field.doc.find("degrees") != std::string::npos) p.unit = "\xC2\xB0";
    p.tooltip = literal_text(f.tip);
    p.enabled = f.enabled;
    p.reason = literal_text(f.reason);
    p.layout = grow();
    const auto r = toolui::number_field(f.ui, "v", p);
    if (r.changed || r.cancelled) out.value = inspector_number(r.value, whole);
    out.done = r.committed || r.cancelled;
    return out;
}

InspectorChange draw_vector(InspectorField& f) {
    InspectorChange out;
    const int n = widget_arity(widget_for(f.field));
    const std::string id = f.ui.child_id("v");
    toolui::VectorFieldProps p;
    p.name = literal_text(f.field.name);
    p.count = n;
    for (int i = 0; i < n; ++i) {
        const std::size_t k = std::size_t(i);
        if (f.value.is_array() && k < f.value.size() && f.value[k].is_number()) p.values[k] = f.value[k].get<double>();
        if (f.mix.mixed && (k >= f.mix.parts.size() || f.mix.parts[k])) p.mixed |= std::uint8_t(1u << i);
    }
    if (field_has_range(f.field)) {
        p.min = f.field.minValue;
        p.max = f.field.maxValue;
    }
    p.limitsTyped = false;  // as draw_number
    p.step = drag_speed_for(
        f.field, std::max({std::fabs(p.values[0]), std::fabs(p.values[1]), n > 2 ? std::fabs(p.values[2]) : 0.0}));
    p.tooltip = literal_text(f.tip);
    p.enabled = f.enabled;
    p.reason = literal_text(f.reason);
    p.layout = grow();
    name_widget(f, id);
    static constexpr const char* kParts[4] = {"x", "y", "z", "w"};
    for (int i = 0; i < n; ++i) name_widget(f, id + "/" + kParts[i], "." + std::to_string(i));
    const auto r = toolui::vector_field(f.ui, "v", p);
    if (r.changed || r.cancelled || r.edited != 0) {
        Json list = Json::array();
        for (int i = 0; i < n; ++i) list.push_back(inspector_number(r.values[std::size_t(i)], false));
        out.value = std::move(list);
        out.parts = r.edited;
    }
    out.done = r.committed || r.cancelled;
    return out;
}

InspectorChange draw_color(InspectorField& f) {
    InspectorChange out;
    Color color{1, 1, 1, 1};
    if (Color read; json_to(f.value, read, nullptr)) color = read;  // an object when a channel is over 1
    if (f.mix.mixed) f.ui.text("mixed", literal_text(std::string(kDash)));
    name_widget(f, f.ui.child_id("v"));
    toolui::ColorFieldProps p;
    p.name = literal_text(f.field.name);
    p.value = color;
    p.hdr = f.field.doc.find("HDR") != std::string::npos || color.r > 1.0f || color.g > 1.0f || color.b > 1.0f;
    p.dropper = f.host.dropper();
    p.tooltip = literal_text(f.tip);
    p.enabled = f.enabled;
    p.reason = literal_text(f.reason);
    p.layout = grow();
    const auto r = toolui::color_field(f.ui, "v", p);
    if (r.changed || r.cancelled) out.value = to_json(r.value);
    out.done = r.committed || r.cancelled;
    return out;
}

InspectorChange draw_enum(InspectorField& f) {
    InspectorChange out;
    std::vector<toolui::DropOption> options;
    options.reserve(f.field.enumNames.size());
    for (const std::string& n : f.field.enumNames) options.push_back({.key = n, .name = literal_text(n)});
    name_widget(f, f.ui.child_id("v"));
    toolui::DropDownProps p;
    p.name = literal_text(f.field.name);
    p.options = options;
    if (f.value.is_string()) p.value = f.value.get<std::string>();
    p.mixed = f.mix.mixed;
    p.tooltip = literal_text(f.tip);
    p.enabled = f.enabled;
    p.reason = literal_text(f.reason);
    p.layout = grow();
    const auto r = toolui::drop_down(f.ui, "v", p);
    if (r.changed) {
        out.value = r.value;
        out.done = true;
    }
    return out;
}

// A mask of layers or of light channels: one toggle per bit 0..7 (on: it is in the mask) and the number under them, which also reaches the layers 8
// to 31 and takes -1 for every layer. With several entities selected a toggle sets or clears that one bit of each mask.
InspectorChange draw_layers(InspectorField& f) {
    InspectorChange out;
    const std::int32_t mask =
        f.value.is_number()
            ? std::int32_t(std::clamp(f.value.get<double>(), double(std::numeric_limits<std::int32_t>::min()),
                                      double(std::numeric_limits<std::int32_t>::max())))
            : 0;
    f.ui.column("layers", grow());
    f.ui.row("bits", row_of(toolui::Space::X2, true));
    for (int bit = 0; bit < kLayerMaskToggles; ++bit) {
        const std::string key = std::format("bit{}", bit);
        const bool on = layer_mask_has(mask, bit);
        name_widget(f, f.ui.child_id(key), ".bit." + std::to_string(bit));
        toolui::ButtonProps p;
        p.name = literal_text(std::to_string(bit));
        p.style = toolui::ButtonStyle::Toggle;
        p.on = on;
        p.tooltip = toolui::Text(f.field.name == "lightChannels" ? "editor.inspector_drawers.say.channel"_k
                                                                 : "editor.inspector_drawers.say.layer"_k,
                                 Json{{"bit", bit}, {"on", on ? "in the mask" : "not in the mask"}, {"tip", f.tip}});
        p.enabled = f.enabled;
        p.reason = literal_text(f.reason);
        if (toolui::button(f.ui, key, p).clicked) {
            out.value = f.mix.mixed || f.mix.parts.size() > 0 ? Json::object({{kLayerBitKey, bit}, {"on", !on}})
                                                              : Json(layer_mask_with(mask, bit, !on));
            out.done = true;
        }
    }
    f.ui.close();
    name_widget(f, f.ui.child_id("v"));
    toolui::NumberFieldProps p;
    p.name = literal_text(f.field.name);
    p.value = mask;
    p.mixed = f.mix.mixed;
    p.min = std::numeric_limits<std::int32_t>::min();
    p.max = std::numeric_limits<std::int32_t>::max();
    p.step = 1.0;
    p.decimals = 0;
    p.tooltip = literal_text(f.tip);
    p.enabled = f.enabled;
    p.reason = literal_text(f.reason);
    const auto r = toolui::number_field(f.ui, "v", p);
    if (r.changed || r.cancelled) out.value = inspector_number(r.value, true);
    out.done = out.done || r.committed || r.cancelled;
    f.ui.close();
    return out;
}

InspectorChange draw_text(InspectorField& f) {
    InspectorChange out;
    const std::string now = !f.mix.mixed && f.value.is_string() ? f.value.get<std::string>() : std::string();
    name_widget(f, f.ui.child_id("v"));
    toolui::TextFieldProps p;
    p.name = literal_text(f.field.name);
    p.value = now;
    if (f.mix.mixed) p.placeholder = literal_text(std::string(kDash));
    p.tooltip = literal_text(f.tip);
    p.enabled = f.enabled;
    p.reason = literal_text(f.reason);
    p.layout = grow();
    const auto r = toolui::text_field(f.ui, "v", p);
    if (r.committed && r.value != now) {
        out.value = r.value;
        out.done = true;
    }
    return out;
}

// A file of the project: the path as text (a procedural mesh or the name of a palette is typed there), the list of the
// files of its type, and a button that shows the file. A file dropped on the box is taken when it is of the type.
InspectorChange draw_asset(InspectorField& f) {
    InspectorChange out;
    const std::string& type = f.field.assetType;
    const std::string now = !f.mix.mixed && f.value.is_string() ? f.value.get<std::string>() : std::string();
    f.ui.column("asset", grow());
    f.ui.row("line", row_of(toolui::Space::X4));
    const std::string box = f.ui.child_id("v");
    name_widget(f, box);
    toolui::TextFieldProps text;
    text.name = literal_text(f.field.name);
    text.value = now;
    text.placeholder = f.mix.mixed ? literal_text(std::string(kDash)) : toolui::Text("editor.inspector.noFile"_k);
    text.tooltip = literal_text(f.tip);
    text.enabled = f.enabled;
    text.reason = literal_text(f.reason);
    text.layout = grow();
    const auto typed = toolui::text_field(f.ui, "v", text);
    if (typed.committed && typed.value != now) {
        out.value = typed.value;
        out.done = true;
    }
    if (const toolui::DropHover over = f.ui.drop_target(box); over.data && over.data->kind == "asset") {
        const std::string path = over.data->data.is_string() ? over.data->data.get<std::string>() : std::string();
        if (f.enabled && asset_file_matches(type, path)) {
            f.ui.drop_verdict(toolui::drop_accept());
            if (over.dropped) {
                out.value = path;
                out.done = true;
            }
        } else {
            f.ui.drop_verdict(toolui::drop_refuse(
                toolui::Text("editor.inspector_drawers.say.thisFieldTakesFiles"_k, Json{{"type", type}})));
        }
    }

    // The list. "(none)" has its own key: an empty value shows nothing chosen, so that the list stays narrow. The host
    // keeps the choices and hands them out as they are: what a build costs does not depend on how many files there are.
    const std::string pickId = f.ui.child_id("pick");
    name_widget(f, pickId, ":pick");
    ListPick& list = target_state<ListPick>(f.ui, pickId);
    const toolui::Response at = f.ui.response(pickId);
    // The files are listed once somebody is at the list: a closed field needs none of them.
    const bool looked = list.open || at.hovered || at.clicked() || at.setValue || !at.input.empty();
    toolui::DropDownProps pick;
    pick.name = "editor.inspector.pickFile"_k;
    std::uint64_t revision = 0;
    pick.options = f.host.asset_options(type, looked, revision);
    pick.revision = (revision << 1) | 1u;
    if (type == "palette")
        pick.tooltip =
            toolui::Text("editor.inspector_drawers.say.pickPalette"_k, Json{{"palette", std::string(kEmptyPaletteIs)}});
    else
        pick.tooltip =
            toolui::Text(looked && pick.options.size() <= 1 ? "editor.inspector_drawers.say.noFilesOfType"_k
                                                            : "editor.inspector_drawers.say.pickFileOfType"_k,
                         Json{{"type", type}});
    pick.enabled = f.enabled;
    pick.reason = literal_text(f.reason);
    pick.layout.width = f.ui.theme().size(toolui::Size::Control) * 2.0f;
    pick.layout.shrink = 0.0f;
    const auto picked = toolui::drop_down(f.ui, "pick", pick);
    if (picked.open != list.open) {
        list.open = picked.open;
        f.ui.invalidate();
    }
    if (picked.changed && !picked.value.empty()) {
        out.value = picked.value == kInspectorNoFile ? std::string() : picked.value;
        out.done = true;
    }
    if (!now.empty()) {
        toolui::ButtonProps show;
        show.name = "editor.inspector.showFile"_k;
        show.icon = toolui::Icon::Search;
        show.bare = true;
        show.tooltip = "editor.inspector.showFileTip"_k;
        name_widget(f, f.ui.child_id("show"), ":show");
        if (toolui::button(f.ui, "show", show).clicked) f.host.show_asset(now);
    }
    f.ui.close();
    if (!now.empty())
        if (const std::string note = f.host.asset_note(type, now); !note.empty()) {
            f.host.named(type == "material" ? std::string("insp:material:error") : "insp:note:" + f.path,
                         f.ui.child_id("note"), true);
            f.ui.text("note", literal_text(note), toolui::TextLook{.font = toolui::FontStep::Small, .wrap = true});
        }
    f.ui.close();
    return out;
}

// Another entity: the list of them (made only while it is open), a drop from the Hierarchy and a button that selects it.
InspectorChange draw_entity(InspectorField& f) {
    InspectorChange out;
    const std::string now = !f.mix.mixed && f.value.is_string() ? f.value.get<std::string>() : std::string();
    f.ui.row("entity", row_of(toolui::Space::X4));
    const std::string box = f.ui.child_id("v");
    name_widget(f, box);
    ListPick& state = target_state<ListPick>(f.ui, box);
    std::vector<toolui::DropOption> one;
    std::uint64_t revision = 0;
    toolui::DropDownProps p;
    p.name = literal_text(f.field.name);
    if (state.open) {
        p.options = f.host.entities(revision);
        p.revision = revision | (std::uint64_t(1) << 63);
    } else {
        if (!now.empty()) one.push_back({.key = now, .name = literal_text(f.host.entity_label(now))});
        p.options = one;
    }
    p.value = now;
    p.mixed = f.mix.mixed;
    p.allowNone = true;
    p.tooltip = literal_text(f.tip);
    p.enabled = f.enabled;
    p.reason = literal_text(f.reason);
    p.layout = grow();
    const auto r = toolui::drop_down(f.ui, "v", p);
    if (r.open != state.open) {
        state.open = r.open;
        f.ui.invalidate();
    }
    if (r.changed) {
        out.value = r.value.empty() ? Json(nullptr) : Json(r.value);
        out.done = true;
    }
    if (const toolui::DropHover over = f.ui.drop_target(box); over.data && over.data->kind == "entity") {
        if (f.enabled && over.data->data.is_string()) {
            f.ui.drop_verdict(toolui::drop_accept());
            if (over.dropped) {
                out.value = over.data->data;
                out.done = true;
            }
        }
    }
    if (!now.empty()) {
        toolui::ButtonProps show;
        show.name = "editor.inspector.showEntity"_k;
        show.icon = toolui::Icon::Search;
        show.bare = true;
        show.tooltip = "editor.inspector.showEntityTip"_k;
        name_widget(f, f.ui.child_id("show"), ":show");
        if (toolui::button(f.ui, "show", show).clicked) f.host.show_entity(now);
    }
    f.ui.close();
    return out;
}

}  // namespace

std::span<const toolui::DropOption> EntityChoices::read(World& world, double now, std::uint64_t& revision) {
    const bool other = !made_ || list_ != world.list_revision() || generation_ != world.scene_generation();
    if (other || (edits_ != world.revision() && (now - lookedAt_ >= 1.0 || now < lookedAt_))) {
        made_ = true;
        lookedAt_ = now;
        list_ = world.list_revision();
        generation_ = world.scene_generation();
        edits_ = world.revision();
        std::size_t n = 0;
        bool changed = other;
        world.each<EntityInfo>([&](Entity, EntityInfo& info) {
            const std::size_t i = n++;
            if (i < options_.size() && options_[i].key == info.id && names_[i] == info.name) return;
            changed = true;
            toolui::DropOption o{.key = info.id, .name = literal_text(tree_label(info.name, info.id))};
            if (i < options_.size()) {
                options_[i] = std::move(o);
                names_[i] = info.name;
            } else {
                options_.push_back(std::move(o));
                names_.push_back(info.name);
            }
        });
        if (n < options_.size()) {
            options_.erase(options_.begin() + std::ptrdiff_t(n), options_.end());
            names_.resize(n);
            changed = true;
        }
        if (changed) ++revision_;
    }
    revision = revision_;
    return options_;
}

toolui::DropOption inspector_no_file_option(const std::string& type) {
    return {.key = std::string(kInspectorNoFile),
            .name = type == "palette" ? toolui::Text("editor.inspector_drawers.say.emptyPalette"_k,
                                                     Json{{"palette", std::string(kEmptyPaletteIs)}})
                                      : literal_text(std::string(kInspectorNoFile))};
}

std::span<const toolui::DropOption> AssetChoices::read(const std::string& type, ProjectBrowser& browser, bool looked,
                                                       std::uint64_t& revision) {
    if (!browser.scanned || browser.stale) browser.wanted = true;
    revision = browser.revision;
    if (!looked) return {};
    Of& of = types_[type];
    if (of.listing != browser.revision || of.options.empty()) {  // once per type and list of the files
        of.listing = browser.revision;
        of.options.clear();
        of.options.push_back(inspector_no_file_option(type));
        const auto add = [&](const std::string& path) {
            of.options.push_back({.key = path, .name = literal_text(path)});
        };
        if (type == "palette")
            for (const std::string& name : builtin_palette_names()) add(name);
        for (const BrowserFile& file : browser.listing.files)
            if (asset_file_matches(type, file.path)) add(file.path);
        made_ += of.options.size();
    }
    return of.options;
}

Json inspector_number(double v, bool whole) {
    if (!std::isfinite(v)) return 0;
    if (whole)
        return std::int64_t(std::llround(std::clamp(v, double(std::numeric_limits<std::int32_t>::min()),
                                                    double(std::numeric_limits<std::int32_t>::max()))));
    // Four decimals: what a float holds of them, so that the scene file does not get the noise of its conversion.
    const double r = std::fabs(v) < 1e12 ? std::round(v * 10000.0) / 10000.0 : v;
    return r;
}

void InspectorDrawers::add(std::string what, InspectorDrawer drawer) {
    fields_.insert_or_assign(std::move(what), std::move(drawer));
}

bool InspectorDrawers::remove(const std::string& what) { return fields_.erase(what) > 0; }

const InspectorDrawer* InspectorDrawers::find(const TypeInfo& type, const FieldInfo& field) const {
    if (fields_.empty()) return nullptr;
    const auto at = [&](const std::string& name) -> const InspectorDrawer* {
        const auto it = fields_.find(name);
        return it == fields_.end() ? nullptr : &it->second;
    };
    if (const InspectorDrawer* d = at(type.name + "." + field.name)) return d;
    if (is_layer_mask_field(field))
        if (const InspectorDrawer* d = at("layers")) return d;
    if (field.kind == FieldKind::Asset)
        if (const InspectorDrawer* d = at("asset:" + field.assetType)) return d;
    return at(std::string("kind:") + field_kind_name(field.kind));
}

const InspectorDrawer* InspectorDrawers::find_script(const std::string& script, const std::string& property) const {
    const auto it = fields_.find("script:" + script + ":" + property);
    return it == fields_.end() ? nullptr : &it->second;
}

void InspectorDrawers::add_component(std::string component, InspectorComponentDrawer drawer) {
    components_.insert_or_assign(std::move(component), std::move(drawer));
}

bool InspectorDrawers::remove_component(const std::string& component) { return components_.erase(component) > 0; }

const InspectorComponentDrawer* InspectorDrawers::component(const std::string& component) const {
    const auto it = components_.find(component);
    return it == components_.end() ? nullptr : &it->second;
}

void InspectorDrawers::add_section(InspectorSection section) {
    remove_section(section.id);
    const auto at = std::upper_bound(sections_.begin(), sections_.end(), section.order,
                                     [](int order, const InspectorSection& s) { return order < s.order; });
    sections_.insert(at, std::move(section));
}

bool InspectorDrawers::remove_section(const std::string& id) {
    return std::erase_if(sections_, [&](const InspectorSection& s) { return s.id == id; }) > 0;
}

InspectorChange draw_default_field(InspectorField& field) {
    switch (widget_for(field.field)) {
        case FieldWidget::Checkbox: return draw_bool(field);
        case FieldWidget::DragInt:
        case FieldWidget::DragFloat: return draw_number(field);
        case FieldWidget::Vec2:
        case FieldWidget::Vec3:
        case FieldWidget::Vec4:
        case FieldWidget::Rect: return draw_vector(field);
        case FieldWidget::Color: return draw_color(field);
        case FieldWidget::EnumCombo: return draw_enum(field);
        case FieldWidget::LayerMask: return draw_layers(field);
        case FieldWidget::Text: return draw_text(field);
        case FieldWidget::AssetPicker: return draw_asset(field);
        case FieldWidget::EntityCombo: return draw_entity(field);
        case FieldWidget::JsonText: break;
    }
    if (is_array_kind(field.field.kind) || field.value.is_array() ||
        (field.value.is_object() && field.value.contains("$elements")))
        return draw_array_field(field);
    if (!material_field_of_params(field.field.name).empty()) return draw_material_params_field(field);
    if (field.value.is_object()) return draw_map_field(field);
    return draw_json_field(field);
}

InspectorChange draw_inspector_field(const InspectorDrawer* drawer, InspectorField& field) {
    const std::size_t depth = field.ui.depth(), scopes = field.ui.scope_depth();
    std::string failure;
    try {
        if (!drawer) return draw_default_field(field);
        if (*drawer) return (*drawer)(field);
        failure = "no drawer is there";
    } catch (const std::exception& e) {
        failure = e.what();
    }
    while (field.ui.depth() > depth) field.ui.close();
    while (field.ui.scope_depth() > scopes) field.ui.pop_scope();
    field.ui.column("plain", grow());
    field.ui.text("why",
                  toolui::Text("editor.inspector_drawers.say.theDrawerOfFailedThe"_k,
                               Json{{"path", field.path}, {"failure", failure}}),
                  toolui::TextLook{.font = toolui::FontStep::Small, .wrap = true});
    InspectorChange out = draw_json_field(field);
    field.ui.close();
    return out;
}

InspectorChange draw_inspector_field(const InspectorDrawers& drawers, InspectorField& field) {
    return draw_inspector_field(drawers.find(field.type, field.field), field);
}

}  // namespace fa::editor
