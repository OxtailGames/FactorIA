// The side of the Vector panel: the layers (the elements as a tree) and the inspector of the selection.
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <unordered_map>

#include "fa/toolui/widgets/menus.h"
#include "image_panel_parts.h"
#include "vector_panel.h"

namespace fa::editor {

using image_parts::button_of;
using image_parts::note;
using image_parts::push;
using image_parts::row_of;
using image_parts::sized;
using image_parts::tick;
using toolui::literal_text;
using toolui::Text;
using toolui::Ui;
using toolui::operator""_k;

// --------------------------------------------------------------------------------------------- the elements as a tree
struct VectorPanel::Layers final : toolui::TreeModel {
    struct Entry {
        int item = -1;
        std::string parent;
        std::vector<std::string> children;  // the one on top first

        bool operator==(const Entry&) const = default;
    };
    struct Hash {
        using is_transparent = void;
        std::size_t operator()(std::string_view s) const { return std::hash<std::string_view>{}(s); }
    };
    std::unordered_map<std::string, Entry, Hash, std::equal_to<>> entries;  // by key; "" is the drawing
    std::vector<std::string> keys;                                          // of each item of the scene
    const VectorModel* model = nullptr;
    std::uint64_t made = 1, seen = 0;

    void read(const VectorModel& m) {
        if (model == &m && seen == m.revision()) return;
        model = &m;
        seen = m.revision();
        const std::vector<VecItem>& items = m.scene().items;
        const auto before = std::move(entries);
        entries.clear();
        entries.reserve(items.size() + 1);
        keys.assign(items.size(), std::string());
        entries[""];
        // parents come before their children, and siblings in drawing order
        for (const VecItem& it : items) {
            std::string k = it.ref;
            for (int n = 2; k.empty() || entries.contains(k); ++n) k = it.ref + "\x1f" + std::to_string(n);
            keys[static_cast<std::size_t>(it.index)] = k;
            Entry& e = entries[k];
            e.item = it.index;
            if (it.parent >= 0) e.parent = keys[static_cast<std::size_t>(it.parent)];
            entries[e.parent].children.push_back(std::move(k));
        }
        for (auto& [key, e] : entries) std::reverse(e.children.begin(), e.children.end());
        if (before != entries) ++made;
    }
    const Entry* at(std::string_view key) const {
        const auto found = entries.find(key);
        return found == entries.end() ? nullptr : &found->second;
    }
    // Null for the drawing itself and for a key that is gone.
    const VecItem* item(std::string_view key) const {
        const Entry* e = at(key);
        if (!e || e->item < 0 || !model || static_cast<std::size_t>(e->item) >= model->scene().items.size())
            return nullptr;
        return &model->scene().items[static_cast<std::size_t>(e->item)];
    }

    std::size_t child_count(std::string_view key) const override {
        const Entry* e = at(key);
        return e ? e->children.size() : 0;
    }
    std::string child(std::string_view key, std::size_t i) const override {
        const Entry* e = at(key);
        return e && i < e->children.size() ? e->children[i] : std::string();
    }
    std::optional<std::string> parent(std::string_view key) const override {
        const Entry* e = at(key);
        if (!e || key.empty()) return std::nullopt;
        return e->parent;
    }
    std::string text(std::string_view key) const override {
        const VecItem* it = item(key);
        return !it ? std::string() : it->id.empty() ? "<" + it->tag + ">" : it->id;
    }
    std::string edit_text(std::string_view key) const override {
        const VecItem* it = item(key);
        return it ? it->id : std::string();
    }
    std::uint64_t revision() const override { return made; }
};

std::shared_ptr<VectorPanel::Layers> VectorPanel::make_layers() { return std::make_shared<Layers>(); }

namespace {

constexpr float kSwatch = 14.0f;
constexpr float kLabel = 78.0f;  // of the names of the inspector's rows

std::string number_text(double v, const char* format) {
    char out[32];
    std::snprintf(out, sizeof out, format, v);
    return out;
}

std::optional<toolui::HexColor> paint_of(const std::string& value) {
    if (!value.starts_with('#')) return std::nullopt;
    return toolui::color_from_hex(value);
}

void row_label(Ui& ui, const Text& text) {
    toolui::LabelProps p;
    p.text = text;
    p.dim = true;
    p.layout = sized(kLabel);
    p.layout.shrink = 0.0f;
    toolui::label(ui, "label", p);
}

toolui::ButtonProps eye_like(toolui::Icon icon, Text name, Text tip, bool enabled) {
    toolui::ButtonProps p = button_of(std::move(name), std::move(tip), enabled, "editor.vector.playingShort"_k);
    p.icon = icon;
    p.bare = true;
    return p;
}

// ---- the parameters of the shapes vector.shape draws
struct ShapeParam {
    const char* key;
    Text name, tip;
    double lo, hi, def;
    bool integer = false;
};

std::vector<ShapeParam> shape_params_of(const std::string& kind) {
    if (kind == "star")
        return {
            {"radius", "editor.vector.shape.radius"_k, "editor.vector.shape.radiusTipStar"_k, 0.1, 5000, 30},
            {"points", "editor.vector.shape.points"_k, "editor.vector.shape.pointsTip"_k, 3, 128, 5, true},
            {"innerRatio", "editor.vector.shape.innerRatio"_k, "editor.vector.shape.innerRatioTip"_k, 0.02, 0.98, 0.5},
            {"roundness", "editor.vector.shape.roundness"_k, "editor.vector.shape.roundnessTip"_k, 0, 1, 0},
            {"rotation", "editor.vector.shape.rotation"_k, "editor.vector.shape.rotationTipStar"_k, -360, 360, -90}};
    if (kind == "gear")
        return {{"radius", "editor.vector.shape.radius"_k, "editor.vector.shape.radiusTipGear"_k, 0.1, 5000, 30},
                {"teeth", "editor.vector.shape.teeth"_k, "editor.vector.shape.teethTip"_k, 3, 128, 8, true},
                {"depth", "editor.vector.shape.depth"_k, "editor.vector.shape.depthTip"_k, 0, 2000, 6},
                {"toothWidth", "editor.vector.shape.toothWidth"_k, "editor.vector.shape.toothWidthTip"_k, 0, 2000, 4},
                {"hole", "editor.vector.shape.hole"_k, "editor.vector.shape.holeTip"_k, 0, 5000, 9},
                {"rotation", "editor.vector.shape.rotation"_k, "editor.vector.shape.rotationTip"_k, -360, 360, 0}};
    if (kind == "polygon")
        return {
            {"radius", "editor.vector.shape.radius"_k, "editor.vector.shape.radiusTipPolygon"_k, 0.1, 5000, 30},
            {"sides", "editor.vector.shape.sides"_k, "editor.vector.shape.sidesTip"_k, 3, 128, 6, true},
            {"cornerRadius", "editor.vector.shape.cornerRadius"_k, "editor.vector.shape.cornerRadiusTip"_k, 0, 2000, 0},
            {"rotation", "editor.vector.shape.rotation"_k, "editor.vector.shape.rotationTip"_k, -360, 360, 0}};
    if (kind == "arrow")
        return {
            {"shaftWidth", "editor.vector.shape.shaftWidth"_k, "editor.vector.shape.shaftWidthTip"_k, 0.1, 2000, 6},
            {"headLength", "editor.vector.shape.headLength"_k, "editor.vector.shape.headLengthTip"_k, 0.1, 2000, 14},
            {"headWidth", "editor.vector.shape.headWidth"_k, "editor.vector.shape.headWidthTip"_k, 0.1, 2000, 16},
            {"curve", "editor.vector.shape.curve"_k, "editor.vector.shape.curveTip"_k, -0.5, 0.5, 0}};
    if (kind == "bubble")
        return {{"width", "editor.vector.shape.width"_k, "editor.vector.shape.widthTip"_k, 1, 5000, 50},
                {"height", "editor.vector.shape.height"_k, "editor.vector.shape.heightTip"_k, 1, 5000, 30},
                {"cornerRadius", "editor.vector.shape.cornerRadius"_k, "editor.vector.shape.cornerRadiusTipBox"_k, 0,
                 2000, 8},
                {"tailWidth", "editor.vector.shape.tailWidth"_k, "editor.vector.shape.tailWidthTip"_k, 0.1, 2000, 10},
                {"tailRoundness", "editor.vector.shape.tailRoundness"_k, "editor.vector.shape.tailRoundnessTip"_k, 0, 1,
                 0.5}};
    return {};
}

}  // namespace

void VectorPanel::side(Ui& ui, const VectorHost& host) {
    const float scale = std::max(0.1f, ui.scale());
    const float panel = ui.last_rect(root_).w / scale;
    toolui::Layout l;
    l.width = std::clamp(panel * 0.32f, 230.0f, 320.0f);
    l.shrink = 0.0f;
    l.minHeight = 0.0f;
    ui.column("side", l);
    layers(ui, host);
    toolui::separator(ui, "sep");
    toolui::Layout column;
    column.grow = 1.0f;
    column.minHeight = 0.0f;
    column.gap = toolui::Space::X2;
    column.paddingX = column.paddingY = toolui::Space::X4;
    ui.scroll("inspector", column);
    VectorModel& m = *host.model;
    // An edit that gives the shapes their ids renames them, and a preview may do so half way through a drag: only
    // somebody picking other shapes makes the fields those of something else.
    if (inspectedPath_ != m.path() || (inspectedPicks_ != m.picks() && inspected_ != m.selection())) {
        forget_edit(&m);
        ++inspectedCount_;
    }
    inspectedPath_ = m.path();
    inspectedPicks_ = m.picks();
    inspected_ = m.selection();
    ui.edit_target(std::format("{}#{}", m.path(), inspectedCount_));
    inspector(ui, host);
    ui.close();
    ui.close();
}

// ----------------------------------------------------------------------------------------------------------- layers
void VectorPanel::layers(Ui& ui, const VectorHost& host) {
    VectorModel& m = *host.model;
    Layers& t = *layers_;
    t.read(m);
    const VecScene& scene = m.scene();
    const bool editable = host.editable;
    ui.row("header", row_of());
    note(ui, "title", "editor.vector.side.layers"_k, false);
    note(ui, "count", Text("editor.vector.side.elements"_k, Json{{"n", scene.items.size()}}));
    ui.close();

    // the tree's selection is the model's
    if (layerSelectionSeen_ != m.selection_revision()) {
        layerSelectionSeen_ = m.selection_revision();
        layerSelection_.keys.clear();
        for (const std::string& ref : m.selection()) layerSelection_.keys.insert(ref);
        if (m.selection().empty())
            layerSelection_.clear();
        else if (!layerSelection_.contains(layerSelection_.cursor))
            layerSelection_.cursor = layerSelection_.anchor = m.selection().front();
    }

    std::function<void()> act;  // an edit reads the drawing again: it waits for the rows to be declared
    std::vector<std::pair<std::string, std::string>> shownRows;  // node id, key
    const std::string treeId = ui.child_id("tree");
    const float scale = std::max(0.1f, ui.scale());
    const float panelHeight = ui.last_rect(root_).h / scale;

    toolui::TreeProps tree;
    tree.name = "editor.vector.side.layers"_k;
    tree.model = &t;
    tree.selection = &layerSelection_;
    tree.open = &openGroups_;
    tree.startOpen = true;
    tree.renamable = editable;
    tree.typeToFind = true;
    tree.placeholder = "editor.vector.side.noLayers"_k;
    if (!renameNext_.empty()) tree.rename = std::exchange(renameNext_, {});
    tree.layout.height = panelHeight > 0.0f ? std::clamp(panelHeight * 0.4f, 120.0f, 400.0f) : 200.0f;
    tree.layout.shrink = 0.0f;
    tree.content = [&](Ui& u, const toolui::RowInfo& row) {
        const VecItem* it = t.item(row.key);
        if (!it) return;
        const std::string ref = it->ref, label = t.text(row.key), rowId = toolui::view_row_id(treeId, row.key);
        const bool hidden = it->hidden;
        shownRows.emplace_back(rowId, ref);
        track("vec:layer:" + label, rowId);
        if (it->isGroup) track("vec:layer:" + label + ":open", rowId + "/twist");
        if (push(u, nodes_, "eye", "vec:layer:" + label + ":visible",
                 eye_like(hidden ? toolui::Icon::EyeOff : toolui::Icon::Eye, "editor.vector.side.visible"_k,
                          "editor.vector.side.visibleTip"_k, editable)))
            act = [this, &host, &m, ref, hidden] {
                host.edited(m.set_hidden(ref, !hidden));
                changed();
            };
        // the fill, as a square
        auto swatch = std::make_shared<toolui::Canvas>();
        const float px = std::round(kSwatch * u.scale());
        swatch->width = swatch->height = px;
        if (const std::optional<toolui::HexColor> c = paint_of(it->fill))
            swatch->checkers.push_back({{0, 0, px, px}, px + 1.0f, c->color, c->color});
        else
            swatch->checkers.push_back({{0, 0, px, px},
                                        std::max(1.0f, std::round(4.0f * u.scale())),
                                        u.theme().color(toolui::ColorRole::CheckerA),
                                        u.theme().color(toolui::ColorRole::CheckerB)});
        toolui::NodeDesc thumb;
        thumb.kind = "canvas";
        thumb.role = toolui::Role::Image;
        thumb.name = Text("editor.vector.side.thumb"_k, Json{{"name", label}});
        thumb.layout = sized(kSwatch);
        thumb.layout.height = kSwatch;
        thumb.layout.shrink = 0.0f;
        thumb.layout.alignSelf = toolui::Align::Center;
        thumb.canvas = std::move(swatch);
        u.leaf("swatch", thumb);

        std::string shown = label;
        if (it->isGroup) shown += "  (" + std::to_string(it->children.size()) + ")";
        if (!it->shapeKind.empty()) shown += "  " + it->shapeKind;
        toolui::LabelProps p;
        p.text = literal_text(shown);
        p.dim = hidden || it->hiddenByAncestor || it->id.empty();
        p.layout.grow = 1.0f;
        p.layout.minWidth = 0.0f;
        toolui::label(u, "name", p);
    };
    tree.tail = [&](Ui& u, const toolui::RowInfo& row) {
        const VecItem* it = t.item(row.key);
        if (!it) return;
        const std::string ref = it->ref;
        const bool locked = it->locked;
        if (push(u, nodes_, "lock", "vec:layer:" + t.text(row.key) + ":lock",
                 eye_like(locked ? toolui::Icon::Lock : toolui::Icon::Unlock, "editor.vector.side.locked"_k,
                          "editor.vector.side.lockedTip"_k, editable)))
            act = [this, &host, &m, ref, locked] {
                host.edited(m.set_locked(ref, !locked));
                changed();
            };
    };
    if (editable) {
        tree.drag = [&](const std::vector<std::string>& keys) -> std::optional<toolui::DragData> {
            if (keys.empty()) return std::nullopt;
            const VecItem* it = t.item(keys.front());
            if (!it || it->locked) return std::nullopt;
            toolui::DragData data;
            data.kind = "vectorLayer";
            data.data = keys.front();
            data.label = t.text(keys.front());
            return data;
        };
        tree.accept = [&t](const toolui::DragData& data, const toolui::DropPlace& place) {
            if (data.kind != "vectorLayer" || !data.data.is_string()) return toolui::drop_refuse();
            const std::string source = data.data.get<std::string>();
            // into itself: the place is the dragged element or one of its children
            std::string at = place.key;
            for (std::size_t steps = 0; !at.empty() && steps <= t.entries.size(); ++steps) {
                if (at == source) return toolui::drop_refuse();
                const Layers::Entry* e = t.at(at);
                if (!e) break;
                at = e->parent;
            }
            return toolui::drop_accept();
        };
        tree.dropsInto = [&t](const std::string& key) {
            const VecItem* it = t.item(key);
            return it && it->isGroup;
        };
    }
    const toolui::ListResult result = toolui::tree(ui, "tree", tree);
    if (!result.renameField.empty()) track("vec:layer:rename", result.renameField);

    // the element under the pointer shows on the canvas
    std::string hovered;
    for (const auto& [rowId, ref] : shownRows)
        if (ui.hot().starts_with(rowId) && (ui.hot().size() == rowId.size() || ui.hot()[rowId.size()] == '/'))
            hovered = ref;
    if (hovered != hoverRef_) {
        hoverRef_ = hovered;
        changed();
        ui.invalidate();
    }

    // a press takes no keyboard in the editor's window unless it is asked for
    if (result.clicked || result.changed || result.activated) ui.set_focus(treeId);
    if (editable && !result.remove.empty())
        act = [this, &host, &m] {
            host.edited(m.delete_selection());
            changed();
        };
    const VecItem* cursor = t.item(layerSelection_.cursor);
    if (result.changed) {
        // one level at a time: the group of the row the keyboard is on
        const int parent = cursor ? cursor->parent : -1;
        const std::string context = parent >= 0 ? scene.items[static_cast<std::size_t>(parent)].ref : std::string();
        std::vector<std::pair<int, std::string>> picked;
        for (const std::string& key : layerSelection_.keys) {
            const VecItem* it = t.item(key);
            if (it && it->parent == parent) picked.emplace_back(it->index, it->ref);
        }
        std::sort(picked.begin(), picked.end());
        std::vector<std::string> refs;
        refs.reserve(picked.size());
        for (auto& [index, ref] : picked) refs.push_back(std::move(ref));
        if (context != m.context()) m.set_context(context);
        m.select(refs);
        ui.invalidate();
    }
    if (result.activated && editable && t.item(*result.activated)) {
        renameNext_ = *result.activated;
        ui.invalidate();
    }
    if (result.renamed) {
        const VecItem* it = t.item(result.renamed->key);
        if (it && !result.renamed->value.empty() && result.renamed->value != it->id) {
            const std::string ref = it->ref, value = result.renamed->value;
            act = [this, &host, &m, ref, value] {
                host.edited(m.rename(ref, value));
                changed();
            };
        }
    }
    if (result.dropped && result.dropped->data.data.is_string()) {
        const std::string source = result.dropped->data.data.get<std::string>();
        const toolui::DropPlace place = result.dropped->place;
        const VecItem* dragged = t.item(source);
        const VecItem* target = t.item(place.key);
        if (dragged) {
            std::vector<std::string> refs =
                m.is_selected(dragged->ref) ? m.selection() : std::vector<std::string>{dragged->ref};
            std::string parent = "root", before;
            if (!target) {  // under the last row: the bottom of the drawing
                const std::vector<int> roots = scene.roots();
                if (!roots.empty()) before = scene.items[static_cast<std::size_t>(roots.front())].ref;
            } else if (place.side == toolui::DropSide::Into && target->isGroup) {
                parent = target->ref;
            } else {
                if (target->parent >= 0) parent = scene.items[static_cast<std::size_t>(target->parent)].ref;
                if (place.side == toolui::DropSide::After) {
                    before = target->ref;  // below the row: drawn before it
                } else {
                    // above the row: drawn after it, so before the next sibling that is not moving
                    const std::vector<int> siblings =
                        target->parent >= 0 ? scene.items[static_cast<std::size_t>(target->parent)].children
                                            : scene.roots();
                    bool past = false;
                    for (int i : siblings) {
                        const std::string& ref = scene.items[static_cast<std::size_t>(i)].ref;
                        if (past && std::find(refs.begin(), refs.end(), ref) == refs.end()) {
                            before = ref;
                            break;
                        }
                        if (i == target->index) past = true;
                    }
                }
            }
            if (std::find(refs.begin(), refs.end(), before) == refs.end())
                act = [this, &host, &m, refs, parent, before] {
                    host.edited(m.regroup(refs, parent, before));
                    changed();
                };
        }
    }
    if (act) {
        act();
        ui.invalidate();
    }
}

// --------------------------------------------------------------------------------------------------------- inspector
void VectorPanel::forget_edit(VectorModel* model) {
    if (model && !previewing_.empty()) model->cancel_preview();
    previewing_.clear();
    editing_.clear();
    editedText_.clear();
    editedNumber_ = 0;
}

void VectorPanel::live(const VectorHost& host, const std::string& id, const toolui::WidgetResult& r, const Text& label,
                       const std::function<bool()>& preview, const std::function<VectorEditOutcome()>& apply) {
    VectorModel& m = *host.model;
    const bool small = m.scene().items.size() <= kVectorLiveItems && m.svg().size() <= kVectorLiveBytes;
    if (r.cancelled) {
        if (previewing_ == id) m.cancel_preview();
        previewing_.clear();
        editing_.clear();
    } else if (r.committed) {
        if (previewing_ == id && m.previewing())
            host.edited(m.commit_preview(label));
        else
            host.edited(apply());
        previewing_.clear();
        editing_.clear();
    } else if (r.changed) {
        editing_ = id;
        if (small && preview()) previewing_ = id;
    } else {
        return;
    }
    changed();
}

void VectorPanel::paint_row(Ui& ui, const VectorHost& host, const char* prop, const std::string& current) {
    VectorModel& m = *host.model;
    const bool fill = std::string_view(prop) == "fill";
    const std::string id = std::string("vec:insp:") + prop;
    const std::string shown = editing_ == id ? editedText_ : current;
    ui.row(prop, row_of());
    row_label(ui, fill ? Text("editor.vector.side.fill"_k) : Text("editor.vector.side.stroke"_k));
    toolui::ColorFieldProps p;
    p.name = fill ? Text("editor.vector.side.fill"_k) : Text("editor.vector.side.stroke"_k);
    if (const std::optional<toolui::HexColor> c = paint_of(shown)) p.value = c->color;
    p.alpha = false;
    p.dropper = host.dropper;
    p.enabled = host.editable;
    p.reason = "editor.vector.playingShort"_k;
    if (shown.starts_with("url(")) p.tooltip = "editor.vector.side.gradient"_k;
    for (const std::string& h : m.palette()) {
        if (p.palette.size() >= toolui::kMaxPaletteColors) break;
        if (const std::optional<toolui::HexColor> c = toolui::color_from_hex(h))
            p.palette.push_back({c->color, literal_text(h)});
    }
    track(id, ui.child_id("color"));
    const toolui::ColorFieldResult r = toolui::color_field(ui, "color", p);
    bool none = shown == "none";
    track(id + ":none", ui.child_id("none"));
    const bool nowNone = tick(ui, "none", "editor.vector.side.none"_k, "editor.vector.side.noneTip"_k, none);
    if (shown.empty()) note(ui, "value", "editor.vector.side.default"_k);
    ui.close();

    const Text label("editor.vector_model.say.changeWhat"_k,
                     Json{{"what", fill ? Text("editor.vector.side.fill"_k) : Text("editor.vector.side.stroke"_k)}});
    if (nowNone != none && host.editable) {
        host.edited(m.set_style(Json{{prop, nowNone ? "none" : fill ? "#6d9eeb" : "#101018"}}, label));
        changed();
        ui.invalidate();
        return;
    }
    const std::string hex = toolui::color_to_hex(r.value, false);
    if (r.changed) editedText_ = hex;
    const std::string value = r.changed ? hex : editedText_;
    live(
        host, id, r, label,
        [&] { return m.preview_edit("vector.set", Json{{"elements", m.selection()}, {prop, value}}); },
        [&] { return m.set_style(Json{{prop, value}}, label); });
}

void VectorPanel::inspector(Ui& ui, const VectorHost& host) {
    VectorModel& m = *host.model;
    const VecScene& scene = m.scene();
    const std::vector<int> sel = m.selected_items();
    const bool editable = host.editable;
    if (sel.empty()) {
        note(ui, "nothing", "editor.vector.side.nothing"_k);
        note(ui, "canvas",
             Text("editor.vector.side.canvasSize"_k, Json{{"w", number_text(scene.canvas.width(), "%.4g")},
                                                          {"h", number_text(scene.canvas.height(), "%.4g")}}),
             false);
        if (scene.declaredWidth > 0 && (std::abs(scene.declaredWidth - scene.canvas.width()) > 1e-6 ||
                                        std::abs(scene.declaredHeight - scene.canvas.height()) > 1e-6))
            note(ui, "declared",
                 Text("editor.vector.side.declaredSize"_k, Json{{"w", number_text(scene.declaredWidth, "%.4g")},
                                                                {"h", number_text(scene.declaredHeight, "%.4g")}}));
        if (scene.unnamed > 0) {
            note(ui, "unnamed", Text("editor.vector.side.unnamed"_k, Json{{"n", scene.unnamed}}));
            if (push(ui, nodes_, "assign", "vec:assign_ids",
                     button_of("editor.vector.side.assignIds"_k, "editor.vector.side.assignIdsTip"_k, editable,
                               "editor.vector.playingShort"_k))) {
                host.edited(m.edit(toolui::Text("editor.vector_model.say.stepNameElements"_k), "vector.assign_ids",
                                   Json::object()));
                changed();
                ui.invalidate();
            }
        }
        for (std::size_t i = 0; i < scene.warnings.size() && i < 20; ++i)
            note(ui, "warning" + std::to_string(i), literal_text(scene.warnings[i]));
        return;
    }
    const VecItem& first = scene.items[static_cast<std::size_t>(sel[0])];
    const std::string name = first.id.empty() ? "<" + first.tag + ">" : first.id;
    if (sel.size() > 1)
        note(ui, "title", Text("editor.vector.side.elements"_k, Json{{"n", sel.size()}}), false);
    else if (first.isGroup)
        note(ui, "title", Text("editor.vector.side.group"_k, Json{{"name", name}}), false);
    else
        note(ui, "title", Text("editor.vector.side.shape"_k, Json{{"name", name}, {"tag", first.tag}}), false);
    if (!first.problem.empty()) note(ui, "problem", literal_text(first.problem), false);
    if (sel.size() == 1 && !first.isGroup)
        note(ui, "facts",
             Text("editor.vector.side.facts"_k,
                  Json{{"nodes", first.nodeCount},
                       {"curves", first.curves
                                      ? std::string(ui.strings().resolve(Text("editor.vector.side.withCurves"_k)))
                                      : std::string()},
                       {"closed", ui.strings().resolve(first.closed ? Text("editor.vector.side.closed"_k)
                                                                    : Text("editor.vector.side.openPath"_k))}}));

    // position and size of the selection
    VecRect b;
    if (m.selection_bounds(b, false)) {
        const double v[4] = {b.x0, b.y0, b.width(), b.height()};
        static const char* const kKeys[] = {"X", "Y", "W", "H"};
        const Text names[] = {"editor.vector.side.x"_k, "editor.vector.side.y"_k, "editor.vector.side.w"_k,
                              "editor.vector.side.h"_k};
        for (int line = 0; line < 2; ++line) {
            ui.row(line == 0 ? "position" : "size", row_of());
            for (int i = line * 2; i < line * 2 + 2; ++i) {
                const std::string id = std::string("vec:insp:") + kKeys[i];
                toolui::LabelProps l;
                l.text = names[i];
                l.dim = true;
                toolui::label(ui, std::string(kKeys[i]) + "-label", l);
                toolui::NumberFieldProps p;
                p.name = names[i];
                p.value = editing_ == id ? editedNumber_ : v[i];
                if (i >= 2) p.min = 0.0;
                p.decimals = 2;
                p.enabled = editable;
                p.reason = "editor.vector.playingShort"_k;
                p.layout = sized(80.0f);
                p.layout.grow = 1.0f;
                track(id, ui.child_id(kKeys[i]));
                const toolui::NumberFieldResult r = toolui::number_field(ui, kKeys[i], p);
                if (r.cancelled) {
                    editing_.clear();
                } else if (r.committed) {
                    editing_.clear();
                    const double x = r.value;
                    if (i < 2 && std::abs(x - v[i]) > 1e-9) {
                        host.edited(m.move_selection(i == 0 ? x - v[0] : 0, i == 1 ? x - v[1] : 0));
                    } else if (i >= 2 && x > 1e-6 && v[i] > 1e-9 && std::abs(x - v[i]) > 1e-9) {
                        const double f = x / v[i];
                        host.edited(
                            m.edit_selection(toolui::Text("editor.vector_model.say.stepResize"_k), "vector.transform",
                                             Json{{"scale", i == 2 ? Json::array({f, 1.0}) : Json::array({1.0, f})},
                                                  {"about", Json::array({v[0], v[1]})}}));
                    }
                    changed();
                    ui.invalidate();
                } else if (r.changed) {
                    editing_ = id;
                    editedNumber_ = r.value;
                }
            }
            ui.close();
        }
    }
    ui.row("turn", row_of(true));
    const auto turn = [&](const char* key, const char* test, Text text, Text tip, const Text& label, Json args) {
        if (push(ui, nodes_, key, test,
                 button_of(std::move(text), std::move(tip), editable, "editor.vector.playingShort"_k))) {
            host.edited(m.edit_selection(label, "vector.transform", std::move(args)));
            changed();
            ui.invalidate();
        }
    };
    turn("flipH", "vec:insp:flipH", "editor.vector.side.flipH"_k, "editor.vector.side.flipHTip"_k,
         toolui::Text("editor.vector_model.say.stepFlip"_k), Json{{"flip", "horizontal"}});
    turn("flipV", "vec:insp:flipV", "editor.vector.side.flipV"_k, "editor.vector.side.flipVTip"_k,
         toolui::Text("editor.vector_model.say.stepFlip"_k), Json{{"flip", "vertical"}});
    turn("rot90", "vec:insp:rot90", "editor.vector.side.rotate90"_k, "editor.vector.side.rotate90Tip"_k,
         toolui::Text("editor.vector_model.say.stepRotate"_k), Json{{"rotate", 90}});
    ui.close();
    toolui::separator(ui, "paint");

    // the edits above read the drawing again: the rest is read from what is selected now
    const std::vector<int> now = m.selected_items();
    if (now.empty()) return;
    // only what the fields below show: the whole element carries its outline
    struct {
        std::string fill, stroke, fillRule, shapeKind;
        double strokeWidth = 0, opacity = 1;
    } item;
    {
        const VecItem& it = m.scene().items[static_cast<std::size_t>(now[0])];
        item = {it.fill, it.stroke, it.fillRule, it.shapeKind, it.strokeWidth, it.opacity};
    }
    paint_row(ui, host, "fill", item.fill);
    paint_row(ui, host, "stroke", item.stroke);

    const auto slider = [&](const char* prop, Text text, Text tip, double value, double lo, double hi) {
        const std::string id = std::string("vec:insp:") + prop;
        ui.row(prop, row_of());
        row_label(ui, text);
        toolui::SliderProps p;
        p.name = text;
        p.value = editing_ == id ? editedNumber_ : value;
        p.min = lo;
        p.max = hi;
        p.decimals = 2;
        p.tooltip = std::move(tip);
        p.enabled = editable;
        p.reason = "editor.vector.playingShort"_k;
        p.layout.grow = 1.0f;
        p.layout.minWidth = 0.0f;
        track(id, ui.child_id("value"));
        const toolui::NumberFieldResult r = toolui::slider(ui, "value", p);
        ui.close();
        if (r.changed) editedNumber_ = r.value;
        const double v = r.changed ? r.value : editedNumber_;
        const Text label("editor.vector_model.say.changeWhat"_k, Json{{"what", text}});
        live(
            host, id, r, label,
            [&] { return m.preview_edit("vector.set", Json{{"elements", m.selection()}, {prop, v}}); },
            [&] { return m.set_style(Json{{prop, v}}, label); });
    };
    slider("strokeWidth", "editor.vector.side.strokeWidth"_k, "editor.vector.side.strokeWidthTip"_k, item.strokeWidth,
           0.0, std::max(20.0, item.strokeWidth * 2));
    slider("opacity", "editor.vector.side.opacity"_k, "editor.vector.side.opacityTip"_k, item.opacity, 0.0, 1.0);

    ui.row("fillRule", row_of());
    row_label(ui, "editor.vector.side.fillRule"_k);
    std::vector<toolui::DropOption> rules(2);
    rules[0].key = "nonzero";
    rules[0].name = "editor.vector.side.nonzero"_k;
    rules[1].key = "evenodd";
    rules[1].name = "editor.vector.side.evenodd"_k;
    toolui::DropDownProps rule;
    rule.name = "editor.vector.side.fillRule"_k;
    rule.options = rules;
    rule.value = item.fillRule == "evenodd" ? "evenodd" : "nonzero";
    rule.tooltip = "editor.vector.side.fillRuleTip"_k;
    rule.enabled = editable;
    rule.reason = "editor.vector.playingShort"_k;
    rule.layout.grow = 1.0f;
    track("vec:insp:fillRule", ui.child_id("rule"));
    const std::string chosen = toolui::drop_down(ui, "rule", rule).value;
    ui.close();
    if (chosen != rule.value && editable) {
        host.edited(m.set_style(Json{{"fillRule", chosen}}, toolui::Text("editor.vector_model.say.stepFillRule"_k)));
        changed();
        ui.invalidate();
        return;
    }
    if (now.size() == 1 && !item.shapeKind.empty()) {
        toolui::separator(ui, "shape");
        shape_params(ui, host);
    }
}

// The parameters of a shape vector.shape drew (data-fa-shape / data-fa-args).
void VectorPanel::shape_params(Ui& ui, const VectorHost& host) {
    VectorModel& m = *host.model;
    const std::vector<int> sel = m.selected_items();
    if (sel.size() != 1) return;
    const VecItem& it = m.scene().items[static_cast<std::size_t>(sel[0])];
    const std::string ref = it.ref, kind = it.shapeKind, text = it.shapeArgs;
    note(ui, "kind", Text("editor.vector.shape.title"_k, Json{{"kind", kind}}), false);
    const std::vector<ShapeParam> params = shape_params_of(kind);
    if (params.empty()) {
        note(ui, "none", "editor.vector.shape.noParams"_k);
        return;
    }
    Json args = Json::object();
    if (!text.empty()) {
        Result<Json> parsed = parse_json(text, "data-fa-args");
        if (parsed.ok() && parsed->is_object()) args = *parsed;
    }
    for (const ShapeParam& param : params) {
        const std::string id = std::string("vec:shape:") + param.key;
        const auto found = args.find(param.key);
        const double value = found != args.end() && found->is_number() ? found->get<double>() : param.def;
        ui.row(param.key, row_of());
        row_label(ui, param.name);
        toolui::SliderProps p;
        p.name = param.name;
        p.value = editing_ == id ? editedNumber_ : value;
        p.min = param.lo;
        p.max = param.integer ? param.hi
                              : std::max(param.lo + 0.001, std::min(param.hi, std::max(param.def * 4, p.value * 2)));
        p.step = param.integer ? 1.0 : 0.0;
        p.decimals = param.integer ? 0 : 2;
        p.tooltip = param.tip;
        p.enabled = host.editable;
        p.reason = "editor.vector.playingShort"_k;
        p.layout.grow = 1.0f;
        p.layout.minWidth = 0.0f;
        track(id, ui.child_id("value"));
        const toolui::NumberFieldResult r = toolui::slider(ui, "value", p);
        ui.close();
        if (r.changed) editedNumber_ = r.value;
        Json next = args;
        next[param.key] = r.changed ? r.value : editedNumber_;
        live(
            host, id, r, Text("editor.vector_model.say.changeWhat"_k, Json{{"what", kind}}),
            [&] { return m.preview_shape_args(ref, kind, next); }, [&] { return m.set_shape_args(ref, kind, next); });
        if (r.committed) return;  // the drawing was read again: `args` are old
    }
}

}  // namespace fa::editor
