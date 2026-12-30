// The Vector panel: its tool bar, tools, action rows and status. The canvas is vector_panel_canvas.cpp; the layers and
// the inspector are vector_panel_side.cpp.
#include "vector_panel.h"

#include <algorithm>
#include <cmath>
#include <cstdio>

#include "fa/toolui/widgets/menus.h"
#include "image_panel_parts.h"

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

namespace {

constexpr std::size_t kMaxGuides = 64;  // the Snap popup lists them all
constexpr float kToolsWidth = 112.0f;

toolui::Layout column_of(float width = 0.0f) {
    toolui::Layout l;
    l.gap = toolui::Space::X2;
    l.paddingX = toolui::Space::X4;
    l.paddingY = toolui::Space::X4;
    l.minHeight = 0.0f;
    l.shrink = 0.0f;
    if (width > 0.0f) l.width = width;
    return l;
}

toolui::DropOption option_of(std::string key, Text name) {
    toolui::DropOption o;
    o.key = std::move(key);
    o.name = std::move(name);
    return o;
}

void dim_label(Ui& ui, std::string_view key, const Text& text) {
    toolui::LabelProps p;
    p.text = text;
    p.dim = true;
    toolui::label(ui, key, p);
}

toolui::NumberFieldResult field(Ui& ui, std::string_view key, Text name, double value, double min, double max,
                                int decimals, float width = 90.0f, Text tip = {}, std::string unit = {}) {
    toolui::NumberFieldProps p;
    p.name = std::move(name);
    p.value = value;
    p.min = min;
    p.max = max;
    p.step = decimals == 0 ? 1.0 : 0.0;
    p.decimals = decimals;
    p.unit = std::move(unit);
    p.tooltip = std::move(tip);
    p.layout = sized(width);
    return toolui::number_field(ui, key, p);
}

// A label and its number field in a row of a popup.
double row_field(Ui& ui, std::vector<std::pair<std::string, std::string>>& nodes, std::string_view key,
                 std::string test, Text name, double value, double min, double max, int decimals, Text tip = {}) {
    ui.row(std::string(key) + "-row", row_of());
    dim_label(ui, "label", name);
    if (!test.empty()) nodes.emplace_back(std::move(test), ui.child_id(key));
    const toolui::NumberFieldResult r = field(ui, key, name, value, min, max, decimals, 90.0f, std::move(tip));
    ui.close();
    return r.changed ? r.value : value;
}

// The selected nodes when they are all of one shape, else empty.
std::vector<VectorNodeRef> nodes_of_one_shape(const VectorModel& m) {
    const std::vector<VectorNodeRef>& sel = m.selected_nodes();
    for (const VectorNodeRef& n : sel)
        if (n.shape != sel[0].shape) return {};
    return sel;
}

}  // namespace

std::string VectorPanel::node(const std::string& name) const {
    for (const auto& [n, id] : nodes_)
        if (n == name) return id;
    return {};
}

bool VectorPanel::focused(const Ui& ui) const { return !root_.empty() && ui.focus().starts_with(root_); }

void VectorPanel::declare(Ui& ui, const VectorHost& host) {
    nodes_.clear();
    if (!host.model) return;
    VectorModel& m = *host.model;
    model_ = &m;
    host_ = &host;
    pictures_[0].collect();
    pictures_[1].collect();
    root_ = ui.child_id("vector");

    toolui::NodeDesc root;
    root.role = toolui::Role::Group;
    root.name = "editor.vector.title"_k;
    root.layout.grow = 1.0f;
    root.layout.minHeight = 0.0f;
    root.layout.minWidth = 0.0f;
    root.input.shortcutScope = true;
    root.input.keepsKeyboard = true;
    ui.open("vector", root);
    toolbar(ui, host);
    if (!m.is_open() || !m.valid()) {
        cancel_gesture(m);
        toolui::Layout column = column_of();
        column.grow = 1.0f;
        column.shrink = 1.0f;
        column.gap = toolui::Space::X6;
        ui.scroll("closed", column);
        if (!m.is_open()) {
            note(ui, "empty", "editor.vector.empty"_k);
            note(ui, "layer", "editor.vector.emptyLayer"_k);
            if (!view_.openError.empty()) note(ui, "error", view_.openError, false);
        } else {
            note(ui, "invalid", "editor.vector.invalid"_k, false);
            note(ui, "error", m.error(), false);
            note(ui, "fix", "editor.vector.invalidFix"_k);
        }
        ui.close();
        canvasId_.clear();
        schedule_picture(ui, host);
    } else {
        if (!host.editable) {
            ui.row("playing", row_of(true));
            note(ui, "text", "editor.vector.playing"_k);
            ui.close();
        }
        actions(ui, host);
        if (view_.tool == VectorTool::Node) node_actions(ui, host);
        toolui::Layout body;
        body.direction = toolui::Direction::Row;
        body.grow = 1.0f;
        body.minHeight = 0.0f;
        ui.row("body", body);
        tools(ui, host);
        toolui::Layout middle;
        middle.grow = 1.0f;
        middle.minWidth = 0.0f;
        middle.minHeight = 0.0f;
        ui.column("middle", middle);
        canvas(ui, host);
        status(ui, host);
        ui.close();
        side(ui, host);
        ui.close();
    }
    ui.close();
    if (wantsCanvas_ && !canvasId_.empty()) {
        wantsCanvas_ = false;
        ui.set_focus(canvasId_);
        ui.invalidate();
    }
    host_ = nullptr;
}

bool VectorPanel::update(Ui& ui, const VectorHost& host) {
    static_cast<void>(ui);
    if (!host.model) return false;
    VectorModel& m = *host.model;
    model_ = &m;
    bool changed = take_picture();
    if (!m.is_open()) return changed;
    // the files on disk: the drawing may have been written by the Console, an AI or the Image panel
    const std::uint64_t files = host.filesRevision ? host.filesRevision() : 0;
    const bool look = !host.filesRevision || !filesLooked_ || files != filesSeen_;
    if (look && !drag_busy() && !m.previewing() && !m.pen().active) {
        filesSeen_ = files;
        filesLooked_ = true;
        if (m.poll_external()) {
            m.set_status(toolui::Text("editor.vector_model.say.readAgain"_k));
            changed = true;
        }
    }
    return changed;
}

void VectorPanel::idle(const VectorHost& host) {
    if (!host.model) return;
    cancel_gesture(*host.model);
    forget_edit(host.model);
}

void VectorPanel::opened(VectorModel& model, bool ok) {
    reset_drag();
    newOpen_.clear();
    snapOpen_.clear();
    actionOpen_.clear();
    paintOpen_.clear();
    forget_edit(nullptr);
    inspected_.clear();
    inspectedPath_.clear();
    layerSelection_.clear();
    layerSelectionSeen_ = 0;
    openGroups_ = {};
    hoverRef_.clear();
    hot_.clear();
    svgCopy_.reset();
    renderer_.reset();
    uploading_ = {};
    pictures_[0].clear();
    pictures_[1].clear();
    asked_ = false;
    viewChangedAt_ = -1;
    seenRevision_ = seenSelection_ = 0;
    filesLooked_ = false;
    view_.fitNext = true;
    view_.fittedSize = {};
    view_.openError = ok ? Text() : model.error();
    model_ = &model;
    changed();
}

void VectorPanel::forget_project() {
    if (model_) opened(*model_, true);
    model_ = nullptr;
    reset_shapes();
    view_ = VectorViewState{};
    nodes_.clear();
    canvasId_.clear();
    root_.clear();
}

// ------------------------------------------------------------------------------------------------------------ tool bar
void VectorPanel::toolbar(Ui& ui, const VectorHost& host) {
    VectorModel& m = *host.model;
    ui.row("toolbar", row_of(true));
    const std::string area = ui.child_id("");
    {
        const std::vector<std::string> docs = host.documents ? host.documents() : std::vector<std::string>{};
        std::vector<toolui::DropOption> items;
        items.reserve(docs.size() + 1);
        if (!m.is_open()) items.push_back(option_of("", "editor.vector.bar.openNone"_k));
        for (const std::string& d : docs) items.push_back(option_of(d, literal_text(d)));
        // what is open and is no *.svg of the list: a layer of an image document, a file written a moment ago
        if (m.is_open() && (m.is_layer() || std::find(docs.begin(), docs.end(), m.path()) == docs.end())) {
            std::erase_if(items, [&](const toolui::DropOption& o) { return o.key == m.path(); });
            items.push_back(option_of(m.path(), literal_text(m.title())));
        }
        toolui::DropDownProps open;
        open.name = "editor.vector.bar.open"_k;
        open.options = items;
        open.value = m.is_open() ? m.path() : std::string();
        open.tooltip = docs.empty() ? Text("editor.vector.bar.openNoFiles"_k) : Text("editor.vector.bar.openTip"_k);
        open.layout = sized(220.0f);
        open.layout.shrink = 1.0f;
        track("vec:open", area + "open");
        const toolui::DropDownResult r = toolui::drop_down(ui, "open", open);
        if (r.value != open.value && !r.value.empty() && host.open) {
            host.open(r.value);
            ui.invalidate();
        }
    }
    if (push(ui, nodes_, "new", "vec:new",
             button_of("editor.vector.bar.new"_k, "editor.vector.bar.newTip"_k, host.editable,
                       "editor.vector.playingShort"_k))) {
        newOpen_ = newOpen_.empty() ? area + "new" : std::string();
        ui.invalidate();
    }
    new_drawing(ui, host, area + "new");
    if (m.is_open()) {
        const bool can = host.editable && m.valid();
        const Text why = host.editable ? Text("editor.vector.invalidShort"_k) : Text("editor.vector.playingShort"_k);
        const Text save = m.is_layer() ? Text("editor.vector.bar.saveBake"_k) : Text("editor.vector.bar.save"_k);
        if (push(ui, nodes_, "save", "vec:save", button_of(save, "editor.vector.bar.saveTip"_k, can, why)) && host.save)
            host.save();
        if (push(ui, nodes_, "reload", "vec:reload",
                 button_of("editor.vector.bar.reload"_k, "editor.vector.bar.reloadTip"_k))) {
            cancel_gesture(m);
            m.reload();
            changed();
            ui.invalidate();
        }
        if (m.is_layer() &&
            push(ui, nodes_, "to-image", "vec:to_image",
                 button_of("editor.vector.bar.toImage"_k, "editor.vector.bar.toImageTip"_k)) &&
            host.openImage)
            host.openImage(m.path(), m.layer());
    }
    if (m.is_open() && m.valid()) {
        if (push(ui, nodes_, "fit", "vec:fit", button_of("editor.vector.bar.fit"_k, "editor.vector.bar.fitTip"_k))) {
            view_.canvas.request = toolui::CanvasRequest::Fit;
            view_.fitNext = true;
            view_.fittedSize = {};
            wantsCanvas_ = true;
            changed();
            ui.invalidate();
        }
        if (push(ui, nodes_, "actual", "vec:zoom100",
                 button_of("editor.vector.bar.actual"_k, "editor.vector.bar.actualTip"_k))) {
            zoom_to(1.0);
            wantsCanvas_ = true;
            ui.invalidate();
        }
        track("vec:zoom", area + "zoom");
        const toolui::NumberFieldResult z =
            field(ui, "zoom", "editor.vector.bar.zoom"_k, std::round(view_.canvas.zoomX * 100.0),
                  kVectorMinZoom * 100.0, kVectorMaxZoom * 100.0, 0, 76.0f, "editor.vector.bar.zoomTip"_k, "%");
        if (z.changed) {
            zoom_to(z.value / 100.0);
            ui.invalidate();
        }
        const auto option = [&](std::string_view key, const char* test, Text name, Text tip, bool& value) {
            track(test, area + std::string(key));
            const bool now = tick(ui, key, std::move(name), std::move(tip), value);
            if (now != value) {
                value = now;
                changed();
                ui.invalidate();
            }
        };
        option("checker", "vec:checker", "editor.vector.bar.checker"_k, "editor.vector.bar.checkerTip"_k,
               view_.checker);
        option("grid", "vec:snap:grid", "editor.vector.snap.grid"_k, "editor.vector.snap.gridTip"_k, m.snapping.grid);
        option("points", "vec:snap:points", "editor.vector.snap.points"_k, "editor.vector.snap.pointsTip"_k,
               m.snapping.points);
        option("guides", "vec:snap:guides", "editor.vector.snap.guides"_k, "editor.vector.snap.guidesTip"_k,
               m.snapping.guides);
        if (push(ui, nodes_, "snap", "vec:snap",
                 button_of("editor.vector.snap.snap"_k, "editor.vector.snap.snapTip"_k))) {
            snapOpen_ = snapOpen_.empty() ? area + "snap" : std::string();
            ui.invalidate();
        }
        snap_popup(ui, host, area + "snap");
    }
    ui.close();
}

void VectorPanel::new_drawing(Ui& ui, const VectorHost& host, const std::string& anchor) {
    if (newOpen_.empty()) return;
    toolui::PopoverProps p;
    p.name = "editor.vector.bar.newTitle"_k;
    p.anchor = anchor;
    const toolui::PopoverResult r = toolui::popover(ui, "new-pop", p, [&] {
        note(ui, "title", "editor.vector.bar.newTitle"_k, false);
        toolui::TextFieldProps name;
        name.name = "editor.vector.bar.newName"_k;
        name.value = view_.newDocName;
        name.layout = sized(200.0f);
        name.reportsEdits = false;
        track("vec:new:name", ui.child_id("name"));
        const toolui::TextFieldResult typed = toolui::text_field(ui, "name", name);
        view_.newDocName = typed.value;
        view_.newDocSize = static_cast<int>(std::clamp(
            row_field(ui, nodes_, "size", "vec:new:size", "editor.vector.bar.newSize"_k, view_.newDocSize, 1, 8192, 0),
            1.0, 8192.0));
        // Over a file that is there it is another button, which an agent does not press, and Enter does not do it.
        const bool taken = !view_.newDocName.empty() && host.exists && host.exists(view_.newDocName);
        note(ui, "path",
             Text(taken ? "editor.vector.bar.taken"_k : "editor.vector.bar.newPath"_k,
                  Json{{"name", view_.newDocName}, {"size", view_.newDocSize}}));
        const bool create = push(ui, nodes_, taken ? "replace" : "create", taken ? "vec:new:replace" : "vec:new:create",
                                 button_of(taken ? "editor.vector.bar.replace"_k : "editor.vector.bar.create"_k, {},
                                           host.editable && !view_.newDocName.empty(), "editor.vector.playingShort"_k));
        if ((create || (typed.submitted && !taken)) && host.editable && !view_.newDocName.empty() && host.create) {
            host.create(view_.newDocName, view_.newDocSize);
            newOpen_.clear();
            ui.invalidate();
        }
    });
    if (r.closed) newOpen_.clear();
}

void VectorPanel::snap_popup(Ui& ui, const VectorHost& host, const std::string& anchor) {
    if (snapOpen_.empty()) return;
    VectorModel& m = *host.model;
    toolui::PopoverProps p;
    p.name = "editor.vector.snap.snapTitle"_k;
    p.anchor = anchor;
    const toolui::PopoverResult r = toolui::popover(ui, "snap-pop", p, [&] {
        const double size = row_field(ui, nodes_, "size", "vec:snap:size", "editor.vector.snap.gridSize"_k,
                                      m.snapping.gridSize, 0.01, 1e6, 2, "editor.vector.snap.gridSizeTip"_k);
        if (size != m.snapping.gridSize) {
            m.snapping.gridSize = size;
            changed();
        }
        view_.newGuide = row_field(ui, nodes_, "guide", "vec:guide:pos", "editor.vector.snap.guideAt"_k, view_.newGuide,
                                   -1e7, 1e7, 2);
        ui.row("add", row_of());
        const bool room = m.guidesX.size() + m.guidesY.size() < kMaxGuides;
        const auto add = [&](std::string_view key, const char* test, Text name, std::vector<double>& list) {
            if (push(ui, nodes_, key, test, button_of(std::move(name), {}, room))) {
                list.push_back(view_.newGuide);
                changed();
                ui.invalidate();
            }
        };
        add("x", "vec:guide:x", "editor.vector.snap.vertical"_k, m.guidesX);
        add("y", "vec:guide:y", "editor.vector.snap.horizontal"_k, m.guidesY);
        ui.close();
        toolui::Layout list;
        list.gap = toolui::Space::X2;
        list.maxHeight = 200.0f;
        ui.scroll("list", list);
        const auto guides = [&](const char* axis, std::vector<double>& values) {
            for (std::size_t i = 0; i < values.size(); ++i) {
                ui.row(std::string(axis) + std::to_string(i), row_of());
                char value[32];
                std::snprintf(value, sizeof value, "%.2f", values[i]);
                dim_label(ui, "at",
                          axis[0] == 'x' ? Text("editor.vector.snap.guideX"_k, Json{{"value", value}})
                                         : Text("editor.vector.snap.guideY"_k, Json{{"value", value}}));
                const bool remove =
                    push(ui, nodes_, "remove", std::string("vec:guide:remove:") + axis + std::to_string(i),
                         button_of("editor.vector.snap.removeGuide"_k, "editor.vector.snap.removeGuideTip"_k));
                ui.close();
                if (remove) {
                    values.erase(values.begin() + static_cast<std::ptrdiff_t>(i));
                    changed();
                    ui.invalidate();
                    break;
                }
            }
        };
        guides("x", m.guidesX);
        guides("y", m.guidesY);
        ui.close();
    });
    if (r.closed) snapOpen_.clear();
}

// ------------------------------------------------------------------------------------------------------------ tools
void VectorPanel::tools(Ui& ui, const VectorHost& host) {
    VectorModel& m = *host.model;
    toolui::Layout l = column_of(kToolsWidth);
    ui.scroll("tools", l);
    const std::string area = ui.child_id("");
    struct Entry {
        VectorTool tool;
        Text name, tip;
        toolui::UiKey key;
    };
    const Entry entries[] = {
        {VectorTool::Select, "editor.vector.tool.select"_k, "editor.vector.tool.selectTip"_k, toolui::UiKey::V},
        {VectorTool::Node, "editor.vector.tool.node"_k, "editor.vector.tool.nodeTip"_k, toolui::UiKey::A},
        {VectorTool::Pen, "editor.vector.tool.pen"_k, "editor.vector.tool.penTip"_k, toolui::UiKey::P},
        {VectorTool::Rectangle, "editor.vector.tool.rectangle"_k, "editor.vector.tool.rectangleTip"_k,
         toolui::UiKey::R},
        {VectorTool::Ellipse, "editor.vector.tool.ellipse"_k, "editor.vector.tool.ellipseTip"_k, toolui::UiKey::O},
        {VectorTool::Line, "editor.vector.tool.line"_k, "editor.vector.tool.lineTip"_k, toolui::UiKey::L},
        {VectorTool::Shape, "editor.vector.tool.shape"_k, "editor.vector.tool.shapeTip"_k, toolui::UiKey::S},
    };
    for (const Entry& e : entries) {
        toolui::ButtonProps p = button_of(e.name, e.tip, host.editable, "editor.vector.playingShort"_k);
        p.style = toolui::ButtonStyle::Toggle;
        p.on = view_.tool == e.tool;
        p.shortcut = {e.key};
        const char* id = vector_tool_name(e.tool);
        if (push(ui, nodes_, id, std::string("vec:tool:") + id, p)) {
            pick_tool(m, e.tool);
            wantsCanvas_ = true;
            ui.invalidate();
        }
    }
    toolui::separator(ui, "sep");
    dim_label(ui, "new", "editor.vector.tool.newShapes"_k);
    const auto paint = [&](std::string_view key, const char* test, Text name, std::string& value) {
        toolui::ColorFieldProps p;
        p.name = std::move(name);
        if (const std::optional<toolui::HexColor> hex = toolui::color_from_hex(value)) p.value = hex->color;
        p.alpha = false;
        p.dropper = host.dropper;
        p.enabled = host.editable;
        p.reason = "editor.vector.playingShort"_k;
        for (const std::string& h : m.palette()) {
            if (p.palette.size() >= toolui::kMaxPaletteColors) break;
            if (const std::optional<toolui::HexColor> c = toolui::color_from_hex(h))
                p.palette.push_back({c->color, literal_text(h)});
        }
        track(test, area + std::string(key));
        const toolui::ColorFieldResult r = toolui::color_field(ui, key, p);
        if (r.changed) value = toolui::color_to_hex(r.value, false);
        return r.changed;
    };
    paint("newfill", "vec:newfill", "editor.vector.tool.fill"_k, m.style.fill);
    if (paint("newstroke", "vec:newstroke", "editor.vector.tool.stroke"_k, m.style.stroke)) m.style.useStroke = true;
    track("vec:newstroke:use", area + "usestroke");
    m.style.useStroke =
        tick(ui, "usestroke", "editor.vector.tool.useStroke"_k, "editor.vector.tool.useStrokeTip"_k, m.style.useStroke);
    dim_label(ui, "widthLabel", "editor.vector.tool.width"_k);
    track("vec:newstroke:width", area + "width");
    const toolui::NumberFieldResult w =
        field(ui, "width", "editor.vector.tool.width"_k, m.style.strokeWidth, 0.1, 200.0, 1, kToolsWidth - 16.0f);
    if (w.changed) m.style.strokeWidth = w.value;
    if (view_.tool == VectorTool::Shape) {
        std::vector<toolui::DropOption> kinds;
        for (const char* k : {"star", "gear", "polygon", "arrow", "bubble", "ribbon"})
            kinds.push_back(option_of(k, literal_text(k)));
        toolui::DropDownProps p;
        p.name = "editor.vector.tool.kind"_k;
        p.options = kinds;
        p.value = view_.shapeKind;
        p.layout = sized(kToolsWidth - 16.0f);
        track("vec:shapekind", area + "kind");
        view_.shapeKind = toolui::drop_down(ui, "kind", p).value;
    }
    ui.close();
}

// ------------------------------------------------------------------------------------------------------------ actions
void VectorPanel::actions(Ui& ui, const VectorHost& host) {
    VectorModel& m = *host.model;
    const std::size_t count = m.selection().size();
    const bool can = host.editable && m.valid();
    toolui::Layout l;
    l.shrink = 0.0f;
    ui.column("actions", l);
    std::string area;
    // A button of a row: off with less than `min` shapes selected. True: pressed.
    const auto act = [&](const char* key, Text name, Text tip, std::size_t min, toolui::Shortcut shortcut = {}) {
        const Text why = !can       ? Text("editor.vector.playingShort"_k)
                         : min <= 1 ? Text("editor.vector.arrange.needSelection"_k)
                                    : Text("editor.vector.arrange.needShapes"_k, Json{{"n", min}});
        toolui::ButtonProps p = button_of(std::move(name), std::move(tip), can && count >= min, why);
        // under a gesture the keys are the canvas's
        if (!drag_busy()) p.shortcut = shortcut;
        const bool done = push(ui, nodes_, key, std::string("vec:act:") + key, p);
        if (done) wantsCanvas_ = true;
        return done;
    };
    const auto popup_button = [&](const char* key, Text name, Text tip, std::size_t min) {
        if (act(key, std::move(name), std::move(tip), min)) {
            actionOpen_ = actionOpen_ == key ? std::string() : std::string(key);
            wantsCanvas_ = false;
            ui.invalidate();
        }
    };
    const auto run = [&](const VectorEditOutcome& out) {
        host.edited(out);
        changed();
        ui.invalidate();
    };
    const auto row = [&](const char* key, Text name) {
        ui.row(key, row_of(true));
        area = ui.child_id("");
        dim_label(ui, "title", name);
    };
    // The popup of the button `key`; `body` returns true when it is done with it.
    const auto popup = [&](const char* key, Text title, const auto& body) {
        if (actionOpen_ != key) return;
        toolui::PopoverProps p;
        p.name = std::move(title);
        p.anchor = area + key;
        bool done = false;
        const toolui::PopoverResult r = toolui::popover(ui, std::string(key) + "-pop", p, [&] { done = body(); });
        if (r.closed || done || !can) actionOpen_.clear();
    };
    const auto apply = [&](const char* test, bool enabled = true) {
        return push(ui, nodes_, "apply", test, button_of("editor.vector.act.apply"_k, {}, enabled));
    };

    row("shapes", "editor.vector.act.shapes"_k);
    if (act("union", "editor.vector.act.union"_k, "editor.vector.act.unionTip"_k, 2)) run(m.boolean_op("union"));
    if (act("subtract", "editor.vector.act.subtract"_k, "editor.vector.act.subtractTip"_k, 2))
        run(m.boolean_op("subtract"));
    if (act("intersect", "editor.vector.act.intersect"_k, "editor.vector.act.intersectTip"_k, 2))
        run(m.boolean_op("intersect"));
    if (act("exclude", "editor.vector.act.exclude"_k, "editor.vector.act.excludeTip"_k, 2))
        run(m.boolean_op("exclude"));
    if (act("group", "editor.vector.act.group"_k, "editor.vector.act.groupTip"_k, 1, {toolui::UiKey::G, true}))
        run(m.group_selection());
    if (act("ungroup", "editor.vector.act.ungroup"_k, "editor.vector.act.ungroupTip"_k, 1,
            {toolui::UiKey::G, true, toolui::mods::kShift}))
        run(m.ungroup_selection());
    if (act("front", "editor.vector.act.front"_k, "editor.vector.act.frontTip"_k, 1))
        run(m.reorder(m.selection(), "front"));
    if (act("back", "editor.vector.act.back"_k, "editor.vector.act.backTip"_k, 1))
        run(m.reorder(m.selection(), "back"));
    ui.close();

    row("path", "editor.vector.act.path"_k);
    popup_button("offset", "editor.vector.act.offset"_k, "editor.vector.act.offsetTip"_k, 1);
    popup("offset", "editor.vector.act.offset"_k, [&] {
        view_.offsetDistance = row_field(ui, nodes_, "distance", "vec:offset:distance", "editor.vector.act.distance"_k,
                                         view_.offsetDistance, -1e6, 1e6, 2, "editor.vector.act.distanceTip"_k);
        static const char* const kJoins[] = {"round", "miter", "bevel", "square"};
        std::vector<toolui::DropOption> joins = {
            option_of("round", "editor.vector.act.round"_k), option_of("miter", "editor.vector.act.miter"_k),
            option_of("bevel", "editor.vector.act.bevel"_k), option_of("square", "editor.vector.act.square"_k)};
        toolui::DropDownProps join;
        join.name = "editor.vector.act.join"_k;
        join.options = joins;
        join.value = kJoins[std::clamp(view_.offsetJoin, 0, 3)];
        join.layout = sized(130.0f);
        track("vec:offset:join", ui.child_id("join"));
        const std::string chosen = toolui::drop_down(ui, "join", join).value;
        for (int i = 0; i < 4; ++i)
            if (chosen == kJoins[i]) view_.offsetJoin = i;
        view_.offsetCopy =
            tick(ui, "copy", "editor.vector.act.copy"_k, "editor.vector.act.copyTip"_k, view_.offsetCopy);
        if (!apply("vec:offset:apply", std::abs(view_.offsetDistance) > 1e-9)) return false;
        run(m.edit_selection(toolui::Text("editor.vector_model.say.stepOffset"_k), "vector.offset",
                             Json{{"distance", view_.offsetDistance},
                                  {"join", kJoins[std::clamp(view_.offsetJoin, 0, 3)]},
                                  {"copy", view_.offsetCopy}}));
        return true;
    });
    popup_button("simplify", "editor.vector.act.simplify"_k, "editor.vector.act.simplifyTip"_k, 1);
    popup("simplify", "editor.vector.act.simplify"_k, [&] {
        view_.simplifyTolerance =
            row_field(ui, nodes_, "tolerance", "vec:simplify:tolerance", "editor.vector.act.tolerance"_k,
                      view_.simplifyTolerance, 0.001, 1e6, 3, "editor.vector.act.toleranceTip"_k);
        if (!apply("vec:simplify:apply")) return false;
        run(m.edit_selection(toolui::Text("editor.vector_model.say.stepSimplify"_k), "vector.simplify",
                             Json{{"tolerance", view_.simplifyTolerance}}));
        return true;
    });
    popup_button("smooth", "editor.vector.act.smooth"_k, "editor.vector.act.smoothTip"_k, 1);
    popup("smooth", "editor.vector.act.smooth"_k, [&] {
        view_.smoothness = row_field(ui, nodes_, "smoothness", "vec:smooth:value", "editor.vector.act.smoothness"_k,
                                     view_.smoothness, 0.0, 1.0, 2);
        if (!apply("vec:smooth:apply")) return false;
        run(m.edit_selection(toolui::Text("editor.vector_model.say.stepSmooth"_k), "vector.smooth",
                             Json{{"smoothness", view_.smoothness}}));
        return true;
    });
    popup_button("mirror", "editor.vector.act.mirror"_k, "editor.vector.act.mirrorTip"_k, 1);
    popup("mirror", "editor.vector.act.mirror"_k, [&] {
        std::vector<toolui::DropOption> axes = {option_of("vertical", "editor.vector.act.axisVertical"_k),
                                                option_of("horizontal", "editor.vector.act.axisHorizontal"_k)};
        toolui::DropDownProps axis;
        axis.name = "editor.vector.act.axis"_k;
        axis.options = axes;
        axis.value = view_.mirrorAxis == 1 ? "horizontal" : "vertical";
        axis.layout = sized(130.0f);
        track("vec:mirror:axis", ui.child_id("axis"));
        view_.mirrorAxis = toolui::drop_down(ui, "axis", axis).value == "horizontal" ? 1 : 0;
        view_.mirrorWeld =
            tick(ui, "weld", "editor.vector.act.weld"_k, "editor.vector.act.weldTip"_k, view_.mirrorWeld);
        if (!apply("vec:mirror:apply")) return false;
        run(m.edit_selection(
            toolui::Text("editor.vector_model.say.stepMirror"_k), "vector.mirror",
            Json{{"axis", view_.mirrorAxis == 1 ? "horizontal" : "vertical"}, {"weld", view_.mirrorWeld}}));
        return true;
    });
    if (act("outline", "editor.vector.act.outline"_k, "editor.vector.act.outlineTip"_k, 1))
        run(m.edit_selection(toolui::Text("editor.vector_model.say.stepStrokeToPath"_k), "vector.stroke_to_path",
                             Json::object()));
    ui.close();

    row("arrange", "editor.vector.act.arrange"_k);
    popup_button("align", "editor.vector.arrange.align"_k, "editor.vector.arrange.alignTip"_k, 1);
    popup("align", "editor.vector.arrange.align"_k, [&] {
        struct Way {
            const char *value, *axis;
            Text label;
            Text name;
        };
        const Way ways[] = {
            {"left", "horizontal", toolui::Text("editor.vector_model.say.stepAlignLeft"_k),
             "editor.vector.arrange.left"_k},
            {"center", "horizontal", toolui::Text("editor.vector_model.say.stepAlignCentre"_k),
             "editor.vector.arrange.center"_k},
            {"right", "horizontal", toolui::Text("editor.vector_model.say.stepAlignRight"_k),
             "editor.vector.arrange.right"_k},
            {"top", "vertical", toolui::Text("editor.vector_model.say.stepAlignTop"_k), "editor.vector.arrange.top"_k},
            {"middle", "vertical", toolui::Text("editor.vector_model.say.stepAlignMiddle"_k),
             "editor.vector.arrange.middle"_k},
            {"bottom", "vertical", toolui::Text("editor.vector_model.say.stepAlignBottom"_k),
             "editor.vector.arrange.bottom"_k}};
        bool done = false;
        for (const Way& w : ways) {
            if (push(ui, nodes_, w.value, std::string("vec:align:") + w.value, button_of(w.name))) {
                run(m.edit_selection(w.label, "vector.align", Json{{w.axis, w.value}}));
                done = true;
            }
        }
        return done;
    });
    popup_button("distribute", "editor.vector.arrange.distribute"_k, "editor.vector.arrange.distributeTip"_k, 3);
    popup("distribute", "editor.vector.arrange.distribute"_k, [&] {
        const bool x = push(ui, nodes_, "horizontal", "vec:distribute:horizontal",
                            button_of("editor.vector.arrange.horizontally"_k));
        const bool y =
            push(ui, nodes_, "vertical", "vec:distribute:vertical", button_of("editor.vector.arrange.vertically"_k));
        if (x)
            run(m.edit_selection(toolui::Text("editor.vector_model.say.stepDistributeH"_k), "vector.distribute",
                                 Json{{"axis", "horizontal"}}));
        else if (y)
            run(m.edit_selection(toolui::Text("editor.vector_model.say.stepDistributeV"_k), "vector.distribute",
                                 Json{{"axis", "vertical"}}));
        return x || y;
    });
    dim_label(ui, "title2", "editor.vector.act.style"_k);
    if (act("style", "editor.vector.arrange.houseStyle"_k, "editor.vector.arrange.houseStyleTip"_k, 1))
        run(m.edit_selection(toolui::Text("editor.vector_model.say.stepHouseStyle"_k), "vector.style", Json::object()));
    if (act("palette", "editor.vector.arrange.toPalette"_k, "editor.vector.arrange.toPaletteTip"_k, 1))
        run(m.edit_selection(toolui::Text("editor.vector_model.say.stepSnapToPalette"_k), "vector.style",
                             Json{{"palette", true}, {"outline", false}}));
    popup_button("shade", "editor.vector.arrange.shade"_k, "editor.vector.arrange.shadeTip"_k, 1);
    popup("shade", "editor.vector.arrange.shade"_k, [&] {
        static const char* const kLights[] = {"",      "upper-left", "top",    "upper-right", "left",
                                              "right", "lower-left", "bottom", "lower-right"};
        std::vector<toolui::DropOption> lights;
        lights.push_back(option_of("project", "editor.vector.arrange.lightProject"_k));
        for (int i = 1; i < 9; ++i) lights.push_back(option_of(kLights[i], literal_text(kLights[i])));
        toolui::DropDownProps light;
        light.name = "editor.vector.arrange.light"_k;
        light.options = lights;
        light.value = view_.shadeLight > 0 && view_.shadeLight < 9 ? kLights[view_.shadeLight] : "project";
        light.layout = sized(150.0f);
        track("vec:shade:light", ui.child_id("light"));
        const std::string chosen = toolui::drop_down(ui, "light", light).value;
        view_.shadeLight = 0;
        for (int i = 1; i < 9; ++i)
            if (chosen == kLights[i]) view_.shadeLight = i;
        view_.shadeDepth = row_field(ui, nodes_, "depth", "vec:shade:depth", "editor.vector.arrange.depth"_k,
                                     view_.shadeDepth, 0.0, 1e6, 2, "editor.vector.arrange.depthTip"_k);
        if (!apply("vec:shade:apply")) return false;
        Json args = Json::object();
        if (view_.shadeLight > 0) args["light"] = kLights[view_.shadeLight];
        if (view_.shadeDepth > 0) args["depth"] = view_.shadeDepth;
        run(m.edit_selection(toolui::Text("editor.vector_model.say.stepShade"_k), "vector.shade", std::move(args)));
        return true;
    });
    ui.close();
    ui.close();
}

void VectorPanel::node_actions(Ui& ui, const VectorHost& host) {
    VectorModel& m = *host.model;
    const std::vector<VectorNodeRef> sel = nodes_of_one_shape(m);
    const bool can = host.editable && m.valid();
    ui.row("nodes", row_of(true));
    dim_label(ui, "title", "editor.vector.arrange.nodes"_k);
    const auto act = [&](const char* key, Text name, Text tip, std::size_t min) {
        const Text why = !can       ? Text("editor.vector.playingShort"_k)
                         : min == 2 ? Text("editor.vector.arrange.needTwoNodes"_k)
                                    : Text("editor.vector.arrange.needNodes"_k);
        const bool enough = min == 2 ? sel.size() == 2 : sel.size() >= min;
        const bool done = push(ui, nodes_, key, std::string("vec:node:") + key,
                               button_of(std::move(name), std::move(tip), can && enough, why));
        if (done) wantsCanvas_ = true;
        return done;
    };
    const auto apply = [&](Json ops, const Text& label) {
        host.edited(m.node_ops(sel[0].shape, ops, label));
        changed();
        ui.invalidate();
    };
    const auto at = [](const VectorNodeRef& n, const char* op) {
        return Json{{"op", op}, {"subpath", n.subpath}, {"node", n.node}};
    };
    if (act("add", "editor.vector.arrange.addNode"_k, "editor.vector.arrange.addNodeTip"_k, 1)) {
        std::vector<VectorNodeRef> sorted = sel;
        std::sort(sorted.begin(), sorted.end(), [](const VectorNodeRef& a, const VectorNodeRef& b) {
            return a.subpath != b.subpath ? a.subpath > b.subpath : a.node > b.node;
        });
        Json ops = Json::array();
        for (const VectorNodeRef& n : sorted)
            ops.push_back(Json{{"op", "insert"}, {"subpath", n.subpath}, {"segment", n.node}, {"t", 0.5}});
        apply(std::move(ops), toolui::Text("editor.vector_model.say.stepAddNode"_k));
        m.select_nodes({});
    }
    if (act("delete", "editor.vector.arrange.deleteNode"_k, "editor.vector.arrange.deleteNodeTip"_k, 1)) {
        delete_nodes(m);
        changed();
        ui.invalidate();
    }
    const auto convert = [&](const char* key, Text name, Text tip, const Text& label) {
        if (!act(key, std::move(name), std::move(tip), 1)) return;
        Json ops = Json::array();
        for (const VectorNodeRef& n : sel) {
            Json op = at(n, "convert");
            op["to"] = key;
            ops.push_back(std::move(op));
        }
        apply(std::move(ops), label);
    };
    convert("corner", "editor.vector.arrange.corner"_k, "editor.vector.arrange.cornerTip"_k,
            toolui::Text("editor.vector_model.say.stepMakeCorner"_k));
    convert("smooth", "editor.vector.arrange.smoothNode"_k, "editor.vector.arrange.smoothNodeTip"_k,
            toolui::Text("editor.vector_model.say.stepMakeSmooth"_k));
    convert("symmetric", "editor.vector.arrange.symmetric"_k, "editor.vector.arrange.symmetricTip"_k,
            toolui::Text("editor.vector_model.say.stepMakeSymmetric"_k));
    if (act("break", "editor.vector.arrange.break"_k, "editor.vector.arrange.breakTip"_k, 1)) {
        apply(Json::array({at(sel[0], "break")}), toolui::Text("editor.vector_model.say.stepBreakPath"_k));
        m.select_nodes({});
    }
    if (act("join", "editor.vector.arrange.joinNodes"_k, "editor.vector.arrange.joinNodesTip"_k, 2)) {
        Json op = at(sel[0], "join");
        op["other"] = sel[1].subpath;
        op["otherNode"] = sel[1].node;
        apply(Json::array({std::move(op)}), toolui::Text("editor.vector_model.say.stepJoinNodes"_k));
        m.select_nodes({});
    }
    if (act("close", "editor.vector.arrange.close"_k, "editor.vector.arrange.closeTip"_k, 1))
        apply(Json::array({Json{{"op", "close"}, {"subpath", sel[0].subpath}}}),
              toolui::Text("editor.vector_model.say.stepClosePath"_k));
    if (act("reverse", "editor.vector.arrange.reverse"_k, "editor.vector.arrange.reverseTip"_k, 1))
        apply(Json::array({Json{{"op", "reverse"}, {"subpath", sel[0].subpath}}}),
              toolui::Text("editor.vector_model.say.stepReversePath"_k));
    ui.close();
}

// ------------------------------------------------------------------------------------------------------------ status
void VectorPanel::status(Ui& ui, const VectorHost& host) {
    VectorModel& m = *host.model;
    ui.row("status", row_of(true));
    const auto number = [](double v, const char* format) {
        char out[32];
        std::snprintf(out, sizeof out, format, v);
        return std::string(out);
    };
    if (!m.status().empty()) {
        toolui::LabelProps p;
        p.text = m.status();
        p.layout.shrink = 1.0f;
        p.layout.minWidth = 0.0f;
        toolui::label(ui, "message", p);
    }
    if (hovered_)
        dim_label(ui, "pointer",
                  Text("editor.vector.status.pointer"_k,
                       Json{{"x", number(pointer_.x, "%.1f")}, {"y", number(pointer_.y, "%.1f")}}));
    VecRect box;
    if (!m.selection().empty() && m.selection_bounds(box, false))
        dim_label(ui, "selected",
                  Text("editor.vector.status.selected"_k, Json{{"n", m.selection().size()},
                                                               {"w", number(box.width(), "%.1f")},
                                                               {"h", number(box.height(), "%.1f")}}));
    dim_label(ui, "zoom", Text("editor.vector.status.zoom"_k, Json{{"n", number(view_.canvas.zoomX * 100.0, "%.0f")}}));
    dim_label(ui, "times",
              Text("editor.vector.status.times"_k,
                   Json{{"read", number(m.last_scene_ms(), "%.1f")}, {"draw", number(rasterMs_, "%.1f")}}));
    ui.close();
}

}  // namespace fa::editor
