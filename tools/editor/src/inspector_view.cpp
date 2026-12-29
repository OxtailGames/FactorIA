#include "inspector_view.h"

#include "editor_strings.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <utility>

#include "fa/scene/world.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/feedback.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"

namespace fa::editor {
namespace {

using toolui::operator""_k;
using toolui::literal_text;

constexpr std::string_view kDash = "\xE2\x80\x94";
const toolui::TextLook kNote{.font = toolui::FontStep::Small, .wrap = true};

toolui::Layout grow() {
    toolui::Layout l;
    l.grow = 1.0f;
    l.minWidth = 0.0f;
    return l;
}

toolui::Layout row_of(toolui::Space gap) {
    toolui::Layout l;
    l.direction = toolui::Direction::Row;
    l.gap = gap;
    l.align = toolui::Align::Center;
    return l;
}

// What a light row holds, read when somebody asks: what its widget would show.
Json light_value(const InspectorViewState& view, std::size_t which) {
    if (!view.model || which >= view.light.size()) return {};
    const InspectorViewState::Light& light = view.light[which];
    if (light.block >= view.model->blocks().size()) return {};
    InspectorBlock& of = view.model->blocks()[light.block];
    // The model may have been made anew since the build: then the row is no longer there to be asked about.
    if (light.row >= of.rows.size() || of.rows[light.row].field != light.field) return {};
    const InspectorRow& now = view.model->read(*view.world, of, of.rows[light.row]);
    return now.mix.mixed ? Json() : now.value;
}

struct Pass {
    toolui::Ui& ui;
    InspectorModel& model;
    const World& world;
    const InspectorDrawers& drawers;
    InspectorViewHost& host;
    InspectorViewState& view;
    const InspectorViewContext& context;
    std::string needle;     // the search, folded
    float nextY = 0.0f;     // where the next row is likely to be, for one that was never laid out
    float scrolled = 0.0f;  // the rows' scroll offset of this build

    bool multi() const { return model.ids().size() > 1; }
    bool found(const std::string& text) const {
        return needle.empty() || toolui::fold_for_search(text).find(needle) != std::string::npos;
    }

    void error_of(const std::string& path) {
        if (const std::string* why = host.error(path)) {
            ui.text("error", literal_text(*why), kNote);
            host.named("insp:error:" + path, ui.child_id("error"), true);
        }
    }

    // The name, whether it is active and the tags, above the components. Several entities: how many, and which one the
    // fields show.
    // The level itself is selected (its row of the Hierarchy): its name over its sections.
    void level_header() {
        ui.row("level", row_of(toolui::Space::X8));
        toolui::NodeDesc icon;
        icon.kind = "icon";
        icon.decor.icon = toolui::Icon::Scene;
        icon.layout.width = icon.layout.height = 16.0f;
        icon.layout.shrink = 0.0f;
        ui.leaf("icon", icon);
        host.named("insp:title", ui.child_id("name"), true);
        ui.text("name", literal_text(context.level), toolui::TextLook{.font = toolui::FontStep::Strong, .bold = true});
        ui.close();
        ui.text("note", "editor.sceneRow.headerNote"_k, kNote);
    }

    void header() {
        const InspectorHeader& h = model.header(world);
        ui.column("head", [] {
            toolui::Layout l;
            l.gap = toolui::Space::X4;
            return l;
        }());
        if (multi()) {
            ui.text("count", literal_text(multi_selection_title(model.ids().size())),
                    toolui::TextLook{.font = toolui::FontStep::Strong, .bold = true});
            host.named("insp:title", ui.child_id("count"), true);
            ui.text("primary", toolui::Text("editor.inspector.say.primary"_k, Json{{"id", tree_label(h.name, h.id)}}), kNote);
        }
        const auto edit = [&](const char* field, Json value, bool done) {
            InspectorChange change;
            change.value = std::move(value);
            change.done = done;
            host.edit("EntityInfo", field, change);
        };
        ui.row("name", row_of(toolui::Space::X8));
        {
            host.named("insp:EntityInfo.active", ui.child_id("active"), true);
            toolui::CheckboxProps active;
            active.name = "editor.inspector.active"_k;
            active.hideName = true;
            active.value = h.mixedActive ? toolui::CheckState::Mixed
                           : h.active    ? toolui::CheckState::On
                                         : toolui::CheckState::Off;
            active.tooltip = "editor.inspector.activeTip"_k;
            const auto a = toolui::checkbox(ui, "active", active);
            if (a.changed) edit("active", a.checked, true);

            host.named("insp:EntityInfo.name", ui.child_id("text"), true);
            toolui::TextFieldProps name;
            name.name = "editor.inspector.name"_k;
            const std::string now = h.mixedName ? std::string() : h.name;
            name.value = now;
            name.placeholder = h.mixedName ? literal_text(std::string(kDash)) : toolui::Text("editor.inspector.name"_k);
            name.layout = grow();
            const auto n = toolui::text_field(ui, "text", name);
            if (n.committed && n.value != now) edit("name", n.value, true);
        }
        ui.close();
        std::string tags;
        if (!h.mixedTags)
            for (const std::string& t : h.tags) tags += (tags.empty() ? "" : ", ") + t;
        host.named("insp:EntityInfo.tags", ui.child_id("tags"), true);
        toolui::TextFieldProps field;
        field.name = "editor.inspector.tags"_k;
        field.value = tags;
        field.placeholder = h.mixedTags ? literal_text(std::string(kDash)) : toolui::Text("editor.inspector.tags"_k);
        field.tooltip = "editor.inspector.tagsTip"_k;
        const auto r = toolui::text_field(ui, "tags", field);
        if (r.committed && r.value != tags) {
            Json list = Json::array();
            std::size_t from = 0;
            while (from <= r.value.size()) {
                const std::size_t comma = std::min(r.value.find(',', from), r.value.size());
                std::string_view part = std::string_view(r.value).substr(from, comma - from);
                while (!part.empty() && part.front() == ' ') part.remove_prefix(1);
                while (!part.empty() && part.back() == ' ') part.remove_suffix(1);
                if (!part.empty()) list.push_back(std::string(part));
                from = comma + 1;
            }
            edit("tags", std::move(list), true);
        }
        if (!multi()) {
            ui.row("who", row_of(toolui::Space::X8));
            host.named("insp:EntityInfo.id", ui.child_id("id"), false);
            toolui::LabelProps id;
            id.text = literal_text(h.id);
            id.selectable = true;
            id.dim = true;
            id.font = toolui::FontStep::Small;
            id.tooltip = "editor.inspector.idTip"_k;
            toolui::label(ui, "id", id);
            if (!h.parent.empty()) {
                toolui::LabelProps parent;
                parent.text = toolui::Text("editor.inspector.say.childOf"_k, Json{{"parent", h.parent}});
                parent.link = true;
                parent.dim = true;
                parent.font = toolui::FontStep::Small;
                parent.layout = grow();
                if (toolui::label(ui, "parent", parent).clicked) host.show_entity(h.parent);
            }
            ui.close();
        }
        error_of("EntityInfo.name");
        error_of("EntityInfo.active");
        error_of("EntityInfo.tags");
        ui.close();
    }

    void sections(bool above, const InspectorSelection& selection) {
        for (const InspectorSection& s : drawers.sections()) {
            if ((s.order < 0) != above || !s.draw || (s.applies && !s.applies(selection))) continue;
            ui.column("section-" + s.id, [] {
                toolui::Layout l;
                l.gap = toolui::Space::X4;
                return l;
            }());
            s.draw(ui, host, selection);
            ui.close();
        }
    }

    // Whether the row is declared whole: on screen or close to it as far as can be told before the layout, or somebody
    // is in it. A light row that turns out to be on screen is seen by inspector_rows_moved().
    bool whole(InspectorBlock& block, const InspectorRow& row, const std::string& rowId) {
        // The params of an assigned material are rows of their own under the row, and a set may name one of them.
        const std::string material = material_field_of_params(row.field->name);
        for (InspectorRow& other : block.rows)
            if (!material.empty() && other.field->name == material) {
                const InspectorRow& now = model.read(world, block, other);
                if (now.mix.mixed || (now.value.is_string() && !now.value.get_ref<const std::string&>().empty()))
                    return true;
            }
        if (view.editPath == row.path || host.error(row.path)) return true;
        // A list, a map or a text of JSON keeps what is being done with it (a draft, a page): once whole, it stays.
        if (view.opened.contains(row.path)) return true;
        const std::string& focus = ui.focus();
        if (focus.starts_with(rowId) && (focus.size() == rowId.size() || focus[rowId.size()] == '/')) return true;
        const Rect body = ui.last_rect(view.bodyId);
        if (body.h <= 0.0f) return true;
        const float control = ui.theme().size(toolui::Size::Control) * ui.scale();
        const Rect at = ui.last_rect(rowId);
        const float top = at.h > 0.0f ? at.y - (scrolled - view.scroll) * ui.scale() : nextY;
        const float height = at.h > 0.0f ? at.h : control;
        nextY = top + height + ui.theme().space(toolui::Space::X4) * ui.scale();
        const float margin = std::max(body.h * 0.25f, control * 4.0f);
        return top < body.y + body.h + margin && top + height > body.y - margin;
    }

    // A row far from the screen: its name and its place, for the keyboard and whoever lists the panel. Its value is read
    // when somebody asks; its control comes when the row nears the screen or takes the keyboard.
    void light(const InspectorBlock& block, const InspectorRow& row, const std::string& rowId) {
        if (host.wants_names()) name_light(row, rowId);
        const float last = ui.last_rect(rowId).h;
        toolui::NodeDesc node;
        node.kind = "lightRow";
        node.role = toolui::Role::Group;
        node.name = literal_text(row.field->name);
        node.enabled = row.readOnly.empty();
        node.reason = literal_text(row.readOnly);
        node.input.focus = true;
        node.decor.ring = true;
        node.layout.direction = toolui::Direction::Row;
        node.layout.height = last > 0.0f ? last / ui.scale() : ui.theme().size(toolui::Size::Control);
        node.layout.shrink = 0.0f;
        // Two words captured: the function allocates nothing.
        node.valueOnRequest = [at = &view, which = view.light.size()] { return light_value(*at, which); };
        const toolui::NodeIndex index = ui.open(row.field->name, node);
        view.light.push_back(
            {index, std::uint32_t(&block - model.blocks().data()), std::uint32_t(&row - block.rows.data()), row.field});
        toolui::NodeDesc name;
        name.kind = "text";
        name.role = toolui::Role::Text;
        name.text = literal_text(row.field->name);
        name.decor.ink = toolui::ColorRole::TextDim;
        ui.leaf("name", name);
        ui.close();
    }

    // The names a whole row of this kind records, on the light one: a press or a set on any of them finds it, brings it
    // to the screen and lands on the control.
    void name_light(const InspectorRow& row, const std::string& rowId) {
        const std::string name = "insp:" + row.path;
        const bool usable = row.readOnly.empty();
        host.named("insp:label:" + row.path, rowId + "/name", true);
        host.named(name, rowId, usable);
        const FieldWidget widget = widget_for(*row.field);
        const bool vector = widget == FieldWidget::Vec2 || widget == FieldWidget::Vec3 || widget == FieldWidget::Vec4 ||
                            widget == FieldWidget::Rect;
        for (int i = 0; vector && i < widget_arity(widget); ++i)
            host.named(name + "." + std::to_string(i), rowId, usable);
        if (widget == FieldWidget::EntityCombo || widget == FieldWidget::AssetPicker)
            host.named(name + ":show", rowId, usable);
        if (widget == FieldWidget::AssetPicker) host.named(name + ":pick", rowId, usable);
        for (int bit = 0; widget == FieldWidget::LayerMask && bit < kLayerMaskToggles; ++bit)
            host.named(name + ".bit." + std::to_string(bit), rowId, usable);
    }

    // What the row of a field shows: what the world has, but for the field the user is editing. `keys` set: of a map,
    // only the keys it accepts (the others are a project's control's).
    void field(InspectorBlock& block, InspectorRow& row, const std::function<bool(std::string_view)>& keys = {}) {
        const FieldInfo& info = *row.field;
        const std::string rowId = ui.child_id(info.name);
        if (!whole(block, row, rowId)) {
            light(block, row, rowId);
            return;
        }
        const FieldWidget widget = widget_for(info);
        if (ui.focus() == rowId) {  // it was light: into its control, whatever that is made of
            const bool own = material_field_of_params(info.name).empty();
            ui.set_focus(own ? rowId + "/control" : ui.child_id("params-" + info.name));
        }
        // A list, a map or a text of JSON keeps what is being done with it (a draft, a page): once whole, it stays.
        // Only once somebody can have seen it: the first builds declare more than is on screen.
        if ((widget == FieldWidget::JsonText || view.asJson.contains(row.path)) &&
            ui.last_rect(rowId).overlaps(ui.last_rect(view.bodyId)))
            view.opened.insert(row.path);
        model.read(world, block, row);
        const std::string& type = block.type->name;
        const Json& value = view.editPath == row.path ? view.editValue : row.value;
        const toolui::Strings& words = ui.strings();
        std::string tip = row.tip;
        if (words.language() != "en") {
            tip = words.resolve(described(words, "field", type + "." + row.field->name, row.field->doc));
            if (field_has_range(*row.field)) {
                const auto number = [](float v) { return std::round(double(v) * 10000.0) / 10000.0; };
                tip += "\n" + words.resolve(toolui::Text("editor.inspector.rangeTip"_k,
                                                         Json{{"min", number(row.field->minValue)},
                                                              {"max", number(row.field->maxValue)}}));
            }
        }
        if (!row.readOnly.empty()) tip += "\n" + row.readOnly;
        if (row.overridden)
            tip += "\n" + words.resolve(
                              toolui::Text("editor.inspector.overriddenTip"_k, Json{{"value", row.prefabValue}}));
        host.named("insp:label:" + row.path, rowId + "/name", true);
        toolui::FormRowProps props;
        props.name = literal_text(info.name);
        props.changed = row.overridden;
        props.tooltip = literal_text(tip);
        // A list or a map kept as JSON can always be edited as its text: its menu says so.
        const bool container =
            info.kind == FieldKind::Json && (value.is_array() || value.is_object()) && !row.mix.mixed;
        const bool asText = container && view.asJson.contains(row.path);
        props.menu = row.overridden || container;
        const auto control = [&] {
            InspectorField f{ui,           host, row.path,  *block.type, info, value, row.mix, row.readOnly.empty(),
                             row.readOnly, tip,  row.readAt};
            f.keyShown = keys;
            f.sibling = [&](std::string_view name) -> const Json* {
                for (InspectorRow& other : block.rows)
                    if (other.field->name == name) return &model.read(world, block, other).value;
                return nullptr;
            };
            InspectorChange change = asText ? draw_json_field(f) : draw_inspector_field(drawers, f);
            if (change.value && !change.element && row.readOnly.empty()) {
                Json next = *change.value;
                if (change.parts != 0 && next.is_array() && value.is_array() && value.size() == next.size())
                    for (std::size_t i = 0; i < next.size(); ++i)
                        if ((change.parts & (1u << i)) == 0) next[i] = value[i];
                // A bit of a mask and one param of a material are not the whole value: the world's stands.
                if (!next.is_object()) {
                    view.editPath = row.path;
                    view.editValue = std::move(next);
                    view.editRebuilds = model.rebuilds();
                }
            }
            if ((change.value || change.done) && row.readOnly.empty()) host.edit(type, info.name, change);
            if (change.done && view.editPath == row.path) view.editPath.clear();
        };
        if (material_field_of_params(info.name).empty()) {
            toolui::form_row(ui, info.name, props, control);
        } else {
            // The params of a material are rows of their own: they take the whole width, under their field's name.
            toolui::form_row(ui, info.name, props, [] {});
            ui.column("params-" + info.name, grow());
            control();
            ui.close();
        }
        if (row.overridden || container) {
            toolui::ContextMenuProps menu;
            menu.target = rowId + "/name";
            menu.name = literal_text(row.path);
            if (container)
                menu.items.push_back(
                    item("json", asText ? "editor.inspector.editRows"_k : "editor.inspector.editJson"_k));
            if (row.overridden) {
                menu.items.push_back(item("revert", "editor.inspector.revertField"_k));
                menu.items.push_back(item("apply", "editor.inspector.applyField"_k, !context.playing,
                                          "editor.inspector.applyWhilePlaying"_k));
            }
            // "apply" is written whole: the rules of what only the person presses name it (agent_ui_person.cpp).
            for (toolui::menus::Item& i : menu.items)
                i.atName = i.key == "apply" ? std::string("insp:ctx:apply") : "insp:ctx:" + i.key;
            host.menu_declared(menu.items);
            const auto chosen = toolui::context_menu(ui, menu_key("menu-" + info.name), menu);
            if (chosen.chosen == "json") {
                if (!view.asJson.erase(row.path)) view.asJson.insert(row.path);
                ui.invalidate();
            } else if (!chosen.chosen.empty()) {
                host.field_action(type, info.name, chosen.chosen);
            }
        }
        error_of(row.path);
    }

    // A menu has no edit of its own to cancel: one left open over an entity is not the next one's.
    std::string menu_key(const std::string& key) const { return key + "~" + std::to_string(view.targets); }

    toolui::menus::Item item(std::string key, toolui::Text label, bool enabled = true, toolui::Text reason = {}) const {
        toolui::menus::Item out;
        out.key = std::move(key);
        out.label = ui.strings().resolve(label);
        out.enabled = enabled;
        if (!enabled) out.reason = ui.strings().resolve(reason);
        return out;
    }

    void component(InspectorBlock& block) {
        const std::string& type = block.type->name;
        const InspectorComponentDrawer* custom = drawers.component(type);
        const bool named = found(type);
        std::vector<InspectorRow*> rows;
        for (InspectorRow& row : block.rows)
            if (named || found(row.field->name) || found(row.field->doc)) rows.push_back(&row);
        if (!needle.empty() && !named && rows.empty()) return;
        const bool open = !needle.empty() || !view.closed.contains(type);

        ui.column("c-" + type, [] {
            toolui::Layout l;
            l.gap = toolui::Space::X4;
            return l;
        }());
        ui.row("title", row_of(toolui::Space::X4));
        {
            toolui::Text name = literal_text(type);
            if (block.added)
                name = toolui::Text("editor.inspector.headerAdded"_k, Json{{"name", type}});
            else if (block.overrides > 0)
                name = toolui::Text("editor.inspector.headerOverridden"_k,
                                    Json{{"name", type}, {"count", block.overrides}});
            host.named("insp:hdr:" + type, ui.child_id("header"), true);
            toolui::ButtonProps header;
            header.name = name;
            header.icon = open ? toolui::Icon::ChevronDown : toolui::Icon::ChevronRight;
            header.tooltip = described(ui.strings(), "component", type, block.type->doc);
            header.layout = grow();
            if (toolui::button(ui, "header", header).clicked) {
                if (!view.closed.erase(type)) view.closed.insert(type);
                ui.invalidate();
            }
            const std::string controlled = host.control_menu(block);
            const std::string more = menu_key("menu");
            host.named("insp:hdr:" + type + ":menu", ui.child_id(more), true);
            toolui::MenuButtonProps menu;
            menu.name = "editor.inspector.componentMenu"_k;
            menu.icon = toolui::Icon::More;
            menu.tooltip = "editor.inspector.componentMenu"_k;
            menu.items.push_back(item("reset", "editor.inspector.reset"_k));
            menu.items.push_back(item("copy", "editor.inspector.copy"_k));
            menu.items.push_back(
                item("paste", "editor.inspector.paste"_k, host.can_paste(type), "editor.inspector.pasteNothing"_k));
            menu.items.push_back(
                item("remove", "editor.inspector.remove"_k, block.removable, "editor.inspector.cannotRemove"_k));
            if (context.instance && (block.added || block.overrides > 0)) {
                menu.items.push_back(item("revert", block.added ? "editor.inspector.revertAdded"_k
                                                                : "editor.inspector.revertComponent"_k));
                menu.items.push_back(
                    item("apply", block.added ? "editor.inspector.applyAdded"_k : "editor.inspector.applyComponent"_k,
                         !context.playing, "editor.inspector.applyWhilePlaying"_k));
            }
            if (controlled == "plain")
                menu.items.push_back(item("plain", toolui::Text("editor.inspector.menu.showPlain"_k)));
            else if (controlled == "project")
                menu.items.push_back(item("project", toolui::Text("editor.inspector.menu.showProjectControl"_k)));
            // The button and the right click hold the same actions, under the same names; "apply" is written whole for
            // the rules of agent_ui_person.cpp.
            for (toolui::menus::Item& i : menu.items)
                i.atName = i.key == "apply" ? std::string("insp:hdrctx:apply") : "insp:hdrctx:" + i.key;
            std::vector<toolui::menus::Item> items = menu.items;
            const auto chosen = toolui::menu_button(ui, more, menu);
            if (!chosen.chosen.empty()) host.component_action(type, chosen.chosen);
            host.menu_declared(items);
            toolui::ContextMenuProps rightClick;
            rightClick.target = ui.child_id("header");
            rightClick.name = literal_text(type);
            rightClick.items = std::move(items);
            const auto right = toolui::context_menu(ui, menu_key("header-menu"), rightClick);
            if (!right.chosen.empty()) host.component_action(type, right.chosen);
            if (block.removable) {
                host.named("insp:hdr:" + type + ":x", ui.child_id("x"), true);
                toolui::ButtonProps x;
                x.name = "editor.inspector.remove"_k;
                x.icon = toolui::Icon::Close;
                x.bare = true;
                x.tooltip = "editor.inspector.removeTip"_k;
                if (toolui::button(ui, "x", x).clicked) host.component_action(type, "remove");
            }
        }
        ui.close();
        error_of(type);
        if (open) {
            if (const std::string note = host.component_note(type); !note.empty()) {
                ui.text("note", literal_text(note), kNote);
                host.named("insp:note:" + type, ui.child_id("note"), true);
            }
            InspectorComponent about{ui, host, *block.type, block.rows, model.ids(), true};
            const bool projects =
                needle.empty() &&
                host.project_rows(block, rows, [&](InspectorRow& row, const auto& keys) { field(block, row, keys); });
            if (!projects && custom && custom->body)
                custom->body(about);
            else if (!projects)
                for (InspectorRow* row : rows) field(block, *row);
            if (custom && custom->extra) custom->extra(about);
        }
        ui.close();
    }

    void partial() {
        if (model.partial().empty()) return;
        ui.column("partial");
        ui.text("title", "editor.inspector.partial"_k, kNote);
        for (const auto& [type, count] : model.partial()) {
            toolui::LabelProps p;
            p.text = toolui::Text("editor.inspector.say.of"_k, Json{{"name", type->name}, {"number", count}, {"ids", model.ids().size()}});
            p.dim = true;
            p.tooltip =
                toolui::Text("editor.inspector.say.onlySomeOfTheSelected"_k, Json{{"doc", type->doc}});
            toolui::label(ui, type->name, p);
        }
        ui.close();
    }

    // The search of components to add, with their categories and the ones added before.
    void add() {
        const std::uint64_t at = model.rebuilds() + 1;
        if (view.addableAt != at) {
            view.addableAt = at;
            view.addable.clear();
            std::vector<const TypeInfo*> types = TypeRegistry::global().all();
            std::stable_sort(types.begin(), types.end(), [](const TypeInfo* a, const TypeInfo* b) {
                return a->category != b->category ? a->category < b->category : a->name < b->name;
            });
            for (const TypeInfo* t : types) {
                if (t->name == "EntityInfo" || t->name == "Transform") continue;
                if (std::any_of(model.blocks().begin(), model.blocks().end(),
                                [&](const InspectorBlock& b) { return b.type == t; }))
                    continue;
                toolui::Text name = literal_text(t->name);
                for (const auto& [type, count] : model.partial())
                    if (type == t)
                        name = toolui::Text("editor.inspector.partialOf"_k,
                                            Json{{"name", t->name}, {"count", count}, {"total", model.ids().size()}});
                toolui::SearchEntry e;
                e.key = t->name;
                e.name = name;
                e.section = literal_text(t->category);
                e.detail = described(ui.strings(), "component", t->name, t->doc);
                view.addable.push_back(std::move(e));
            }
        }
        host.named("insp:add", ui.child_id("add"), true);
        toolui::SearchBoxProps p;
        p.name = "editor.inspector.addComponent"_k;
        p.placeholder = "editor.inspector.addComponent"_k;
        p.entries = view.addable;
        p.revision = view.addableAt;
        p.recent = &view.recent;
        p.tooltip = multi() ? "editor.inspector.addManyTip"_k : "editor.inspector.addTip"_k;
        p.reset = view.searchReset;
        if (host.wants_names()) {  // the rows of the results, as the search box names them
            const std::string rows = ui.child_id("add.results") + "/rows/o:";
            for (const toolui::SearchEntry& e : view.addable) host.named("insp:add:" + e.key, rows + e.key, true);
        }
        const auto r = toolui::search_box(ui, "add", p);
        if (!r.chosen.empty()) {
            ++view.searchReset;
            host.add_component(r.chosen);
        }
    }

    void run() {
        const InspectorSelection selection{model.ids(), context.playing};
        ui.column("inspector", [] {
            toolui::Layout l = grow();
            l.gap = toolui::Space::X4;
            l.paddingX = l.paddingY = toolui::Space::X8;
            return l;
        }());
        if (context.playing) {
            host.named("insp:playing", ui.child_id("playing"), true);
            toolui::BadgeProps banner;
            banner.text = "editor.hierarchy.playBanner"_k;
            banner.tone = toolui::Tone::Warning;
            toolui::badge(ui, "playing", banner);
            ui.text("lost", "editor.hierarchy.playBannerTip"_k, kNote);
        }
        const bool any = !model.entities().empty();
        if (any) {
            host.named("insp:search", ui.child_id("search"), true);
            toolui::TextFieldProps search;
            search.name = "editor.inspector.search"_k;
            search.value = view.filter;
            search.placeholder = "editor.inspector.search"_k;
            search.tooltip = "editor.inspector.searchTip"_k;
            search.search = true;
            const auto s = toolui::text_field(ui, "search", search);
            if (s.changed || s.committed) view.filter = s.value;
            if (s.cancelled) view.filter.clear();
        }
        needle = any ? toolui::fold_for_search(view.filter) : std::string();
        toolui::Layout body = grow();
        body.gap = toolui::Space::X12;
        body.shrink = 1.0f;
        body.minHeight = 0.0f;
        view.bodyId = ui.child_id("body");
        ui.scroll("body", body);
        view.model = &model;
        view.world = &world;
        view.light.clear();
        view.lightBuild = ui.builds();
        scrolled = ui.scroll_offset(view.bodyId).y;
        nextY = ui.last_rect(view.bodyId).y - scrolled * ui.scale();
        model.begin_build();
        if (view.target != model.target()) {
            view.target = model.target();
            ++view.targets;
            view.asJson.clear();
            view.opened.clear();
            view.editPath.clear();
        }
        ui.edit_target(view.target);  // up to the close() of the body: the header, the components and the sections
        if (!any) {
            if (context.level.empty()) {
                ui.text("none", "editor.inspector.nothing"_k, toolui::TextLook{.wrap = true});
            } else {
                level_header();
            }
            sections(true, selection);
            sections(false, selection);
        } else {
            header();
            sections(true, selection);
            // An edit of a field that is no longer shown is over.
            if (!view.editPath.empty() && view.editRebuilds != model.rebuilds()) view.editPath.clear();
            for (InspectorBlock& block : model.blocks()) component(block);
            partial();
            add();
            sections(false, selection);
        }
        ui.close();
        ui.close();
        view.scroll = scrolled;
        if (model.pending()) ui.invalidate();  // the next build goes on comparing
    }
};

}  // namespace

bool inspector_rows_moved(const toolui::Ui& ui, const InspectorViewState& view) {
    if (view.lightBuild != ui.builds()) return false;  // of another panel's build: nothing of these nodes is left
    return std::any_of(view.light.begin(), view.light.end(),
                       [&](const InspectorViewState::Light& row) { return ui.node(row.node).visible(); });
}

void declare_inspector(toolui::Ui& ui, InspectorModel& model, const World& world, const InspectorDrawers& drawers,
                       InspectorViewHost& host, InspectorViewState& view, const InspectorViewContext& context) {
    Pass{ui, model, world, drawers, host, view, context, {}}.run();
}

}  // namespace fa::editor
