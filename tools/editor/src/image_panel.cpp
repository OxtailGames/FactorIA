// The Image panel: what a build of it declares around the canvas (image_panel_canvas.cpp) and the side column
// (image_panel_side.cpp): the toolbar and its popups, the tools and their options, the light preview, the palette,
// the frames and the status line; and what it does once a frame.
#include <algorithm>
#include <cmath>
#include <format>
#include <utility>

#include "fa/tooling/image_doc.h"
#include "image_panel.h"
#include "image_panel_parts.h"

namespace fa::editor {

using namespace image_parts;
using toolui::literal_text;
using toolui::operator""_k;
using toolui::Layout;
using toolui::NodeDesc;
using toolui::Text;
using toolui::Ui;
using toolui::UiKey;

namespace {

constexpr float kToolsWidth = 96.0f;
constexpr float kSwatch = 22.0f;
constexpr float kFrameWidth = 34.0f, kFrameGap = 2.0f;
constexpr double kTick = 1.0 / 30.0;  // of the marching ants and of a lamp in orbit

const char* const kAnchors[9] = {"top-left", "top",         "top-right", "left",        "center",
                                 "right",    "bottom-left", "bottom",    "bottom-right"};

Text anchor_name(int i) {
    switch (i) {
        case 0: return "editor.image.anchor.topLeft"_k;
        case 1: return "editor.image.anchor.top"_k;
        case 2: return "editor.image.anchor.topRight"_k;
        case 3: return "editor.image.anchor.left"_k;
        case 4: return "editor.image.anchor.center"_k;
        case 5: return "editor.image.anchor.right"_k;
        case 6: return "editor.image.anchor.bottomLeft"_k;
        case 7: return "editor.image.anchor.bottom"_k;
        default: return "editor.image.anchor.bottomRight"_k;
    }
}

struct ToolText {
    ImageTool tool;
    const char* key;  // of its node, and after "img:tool:" of what an autotest calls it
    Text name, tip;
    toolui::Shortcut shortcut;
};

ToolText tool_text(ImageTool tool) {
    switch (tool) {
        case ImageTool::Move:
            return {tool, "move", "editor.image.tool.move"_k, "editor.image.tool.moveTip"_k, {UiKey::V}};
        case ImageTool::Brush:
            return {tool, "brush", "editor.image.tool.brush"_k, "editor.image.tool.brushTip"_k, {UiKey::B}};
        case ImageTool::Eraser:
            return {tool, "eraser", "editor.image.tool.eraser"_k, "editor.image.tool.eraserTip"_k, {UiKey::E}};
        case ImageTool::Fill:
            return {tool, "fill", "editor.image.tool.fill"_k, "editor.image.tool.fillTip"_k, {UiKey::G}};
        case ImageTool::Picker:
            return {tool, "picker", "editor.image.tool.picker"_k, "editor.image.tool.pickerTip"_k, {UiKey::I}};
        case ImageTool::SelectRect:
            return {tool, "rectangle", "editor.image.tool.rectangle"_k, "editor.image.tool.rectangleTip"_k, {UiKey::M}};
        case ImageTool::SelectEllipse:
            return {tool,
                    "ellipse",
                    "editor.image.tool.ellipse"_k,
                    "editor.image.tool.ellipseTip"_k,
                    {UiKey::M, false, toolui::mods::kShift}};
        case ImageTool::SelectLasso:
            return {tool, "lasso", "editor.image.tool.lasso"_k, "editor.image.tool.lassoTip"_k, {UiKey::L}};
        case ImageTool::SelectPolygon:
            return {tool,
                    "polygon",
                    "editor.image.tool.polygon"_k,
                    "editor.image.tool.polygonTip"_k,
                    {UiKey::L, false, toolui::mods::kShift}};
        case ImageTool::Wand:
            return {tool, "magic-wand", "editor.image.tool.wand"_k, "editor.image.tool.wandTip"_k, {UiKey::W}};
        case ImageTool::Transform: break;
    }
    return {tool, "transform", "editor.image.tool.transform"_k, "editor.image.tool.transformTip"_k, {UiKey::T}};
}

// Where palette colour `i` ends up when the colour at `from` moves to `to` (image.palette.move).
int moved_index(int i, int from, int to) {
    if (i == from) return to;
    if (from < to && i > from && i <= to) return i - 1;
    if (from > to && i >= to && i < from) return i + 1;
    return i;
}

Color palette_color(const PixelPalette& pal, int i) {
    if (i < 0 || i >= pal.size()) return Color{0, 0, 0, 1};
    const auto& rgb = pal.entries[static_cast<std::size_t>(i)].rgb;
    return Color{rgb[0] / 255.0f, rgb[1] / 255.0f, rgb[2] / 255.0f, 1.0f};
}

}  // namespace

// ---------------------------------------------------------------------------------------------------------- the panel --
std::string ImagePanel::node(const std::string& name) const {
    for (const auto& [key, id] : nodes_)
        if (key == name) return id;
    return {};
}

bool ImagePanel::focused(const Ui& ui) const {
    const std::string& f = ui.focus();
    return !root_.empty() && f.starts_with(root_);
}

void ImagePanel::declare(Ui& ui, const ImageHost& host) {
    nodes_.clear();
    if (!host.model) return;
    ImageModel& m = *host.model;
    root_ = ui.child_id("image");

    NodeDesc root;
    root.role = toolui::Role::Group;
    root.name = "editor.image.name"_k;
    root.layout.grow = 1.0f;
    root.layout.minHeight = 0.0f;
    root.layout.minWidth = 0.0f;
    root.input.shortcutScope = true;
    root.input.keepsKeyboard = true;
    ui.open("image", root);
    toolbar(ui, host);
    if (!m.is_open() || !m.valid()) {
        Layout column;
        column.grow = 1.0f;
        column.minHeight = 0.0f;
        column.gap = toolui::Space::X6;
        column.paddingX = column.paddingY = toolui::Space::X8;
        ui.scroll("closed", column);
        if (!m.is_open()) {
            note(ui, "empty", "editor.image.empty"_k);
            if (!view_.openError.empty()) note(ui, "error", literal_text(view_.openError), false);
        } else {
            note(ui, "invalid", "editor.image.invalid"_k, false);
            note(ui, "error", literal_text(m.error()), false);
            note(ui, "fix", "editor.image.invalidFix"_k);
        }
        art_check(ui, host);
        ui.close();
        canvasId_.clear();
    } else {
        if (!host.editable) {
            ui.row("playing", row_of(true));
            note(ui, "text", "editor.image.playingNotice"_k);
            ui.close();
        }
        Layout body;
        body.direction = toolui::Direction::Row;
        body.grow = 1.0f;
        body.minHeight = 0.0f;
        ui.row("body", body);
        tools(ui, host);
        Layout middle;
        middle.grow = 1.0f;
        middle.minWidth = 0.0f;
        middle.minHeight = 0.0f;
        ui.column("middle", middle);
        options(ui, host);
        light_row(ui, host);
        canvas(ui, host);
        if (!m.palette().empty()) palette(ui, host);
        frames(ui, host);
        status(ui, host);
        ui.close();
        side(ui, host);
        ui.close();
    }
    provider_dialog(ui, host);
    ui.close();
    if (wantsCanvas_ && !canvasId_.empty()) {
        wantsCanvas_ = false;
        ui.set_focus(canvasId_);
        ui.invalidate();
    }
    thumbs_.end_build();
    schedule(ui, host);
}

bool ImagePanel::update(Ui& ui, const ImageHost& host) {
    if (!host.model) return false;
    ImageModel& m = *host.model;
    const double now = ui.now();
    bool changed = false;
    if (m.is_open()) {
        const std::uint64_t files = host.filesRevision ? host.filesRevision() : 0;
        if (drag_ == Drag::None && (!host.filesRevision || !filesLooked_ || files != filesSeen_)) {
            filesSeen_ = files;
            filesLooked_ = true;
            if (m.poll_external()) {
                view_.selectedOp = -1;
                jsonDraft_.clear();
                m.set_status("The document changed on disk and was read again.");
                changed = true;
            }
        }
    }
    if (m.is_open() && m.valid()) {
        if (view_.playing) {
            const int count = m.frame_count();
            if (count < 2 || drag_ == Drag::Stroke || drag_ == Drag::Move || m.transforming()) {
                view_.playing = false;
                changed = true;
            } else {
                playClock_ += std::max(0.0, now - playAt_) * 1000.0;
                playAt_ = now;
                for (int step = 0; step < count && playClock_ >= m.frame_duration(m.frame()); ++step) {
                    playClock_ -= m.frame_duration(m.frame());
                    m.set_frame((m.frame() + 1) % count);
                    changed = true;
                }
                if (playClock_ >= m.frame_duration(m.frame())) playClock_ = 0;
            }
        }
        const bool ants = m.has_selection() && !m.selection_edges_truncated() && m.selection_edges().size() <= 3000;
        if (ants || (view_.lit && view_.litOrbit)) {
            if (now - antsAt_ >= kTick * 0.9 || now < antsAt_) {
                antsPhase_ = std::fmod(antsPhase_ + std::clamp(now - antsAt_, 0.0, 0.1) * 14.0, 12.0);
                antsAt_ = now;
                changed = true;
            }
        }
        // A build that already composed this frame leaves the budget of the next one to it.
        const bool more = std::exchange(fed_, false) ? feeding_ : feed_.update(m);
        if (more && !feed_.composing()) changed = true;
        if (!more && feeding_) changed = true;
        feeding_ = more;
        overlaysPending_ = upload_overlays(host);
        // a picture made on a thread of its own came: it is drawn now
        if (overlaysPending_ || std::exchange(overlaysFresh_, false)) changed = true;
    }
    if (host.provider) {
        if (host.provider->poll(m, host.editable)) changed = true;
        const int seconds = host.provider->busy() ? host.provider->seconds() : -1;
        if (seconds != providerSeconds_) {
            providerSeconds_ = seconds;
            changed = true;
        }
    }
    if (thumbs_.pump()) changed = true;
    schedule(ui, host);
    return changed;
}

// What the next frame is for. A build starts from no wake, so both the build and update() ask.
void ImagePanel::schedule(Ui& ui, const ImageHost& host) {
    ImageModel& m = *host.model;
    if (m.is_open() && m.valid()) {
        if (view_.playing) {
            const double left = m.frame_duration(m.frame()) - playClock_ - std::max(0.0, ui.now() - playAt_) * 1000.0;
            ui.wake_in(std::max(0.001, left / 1000.0));
        }
        const bool ants = m.has_selection() && !m.selection_edges_truncated() && m.selection_edges().size() <= 3000;
        if (ants || (view_.lit && view_.litOrbit)) ui.wake_in(kTick);
        if (feeding_ || overlaysPending_) ui.wake_in(0.008);
    }
    if (host.provider) {
        if (host.provider->busy()) ui.wake_in(0.25);
        if (host.provider->estimating()) ui.wake_in(0.1);
    }
    if (thumbs_.busy()) ui.wake_in(0.03);
}

void ImagePanel::idle(const ImageHost& host) {
    if (!host.model) return;
    cancel_gesture(*host.model);
    // A drag of a field half way goes back too.
    if (!previewing_.empty()) {
        host.model->cancel_preview();
        previewing_.clear();
    }
    jsonDraft_.clear();
    addMenu_.clear();
    providerOpen_ = false;
    view_.playing = false;
    mouseX_ = mouseY_ = -1;
}

void ImagePanel::opened(ImageModel& model, bool ok) {
    drag_ = Drag::None;
    points_.clear();
    polygonOpen_ = false;
    view_.selectedOp = -1;
    view_.playing = false;
    view_.tiled = ok && model.tile_mode();
    view_.fitNext = true;
    view_.openError = ok ? std::string() : model.error();
    view_.litLayer.clear();
    layerSelection_.clear();
    openGroups_ = {};
    jsonDraft_.clear();
    previewing_.clear();
    addMenu_.clear();
    providerOpen_ = false;
    thumbs_.clear();
    thumbDoc_.clear();
    light_.clear();
    terrain_.cancel();
    terrainRevision_ = 0;
    filesLooked_ = false;
    shownFrame_ = -1;
    if (ok && !model.paintable(model.selected_layer(), nullptr)) {
        for (const ImageLayerRow& r : model.layer_rows())
            if (model.paintable(r.path, nullptr)) {
                model.select_layer(r.path);
                break;
            }
    }
}

void ImagePanel::forget_project() {
    drag_ = Drag::None;
    points_.clear();
    polygonOpen_ = false;
    view_ = ImageViewState{};
    art_ = ArtCheckUi{};
    jsonDraft_.clear();
    layerSelection_.clear();
    openGroups_ = {};
    thumbs_.clear();
    thumbDoc_.clear();
    light_.clear();
    terrain_.cancel();
    terrainRevision_ = 0;
    newOpen_.clear();
    resizeOpen_.clear();
    paletteOpen_.clear();
    addMenu_.clear();
    previewing_.clear();
    providerOpen_ = false;
}

void ImagePanel::open_art_check(std::string path, const ImageHost& host) {
    art_.open = true;
    art_.path = std::move(path);
    art_.note.clear();
    art_.focusNext = true;
    if (host.command) art_check_run(art_, host.command);
}

void ImagePanel::pick_tool(ImageModel& model, ImageTool tool) {
    if (view_.tool == ImageTool::Transform && tool != ImageTool::Transform) model.cancel_transform();
    if (polygonOpen_) {
        points_.clear();
        polygonOpen_ = false;
    }
    view_.tool = tool;
    if (tool == ImageTool::Transform && !model.transforming()) model.begin_transform();
}

// ------------------------------------------------------------------------------------------------------------ toolbar --
void ImagePanel::toolbar(Ui& ui, const ImageHost& host) {
    ImageModel& m = *host.model;
    std::vector<std::string> docs = host.documents ? host.documents() : std::vector<std::string>{};
    if (docs != recentDocs_) {
        recentDocs_ = std::move(docs);
        ++docsRevision_;
    }
    ui.row("toolbar", row_of(true));
    const std::string area = ui.child_id("");
    {
        std::vector<toolui::DropOption> items;
        items.reserve(recentDocs_.size() + 1);
        if (!m.is_open()) items.push_back({"", "editor.image.open.none"_k});
        for (const std::string& d : recentDocs_) items.push_back({d, literal_text(d)});
        toolui::DropDownProps open;
        open.name = "editor.image.open.name"_k;
        open.options = items;
        open.revision = docsRevision_ * 2 + (m.is_open() ? 1 : 0);
        open.value = m.is_open() ? m.path() : std::string();
        open.tooltip = "editor.image.open.tip"_k;
        open.layout = sized(220.0f);
        open.layout.shrink = 1.0f;
        track("img:open", area + "open");
        const toolui::DropDownResult r = toolui::drop_down(ui, "open", open);
        if (r.value != open.value && !r.value.empty() && host.open) {
            host.open(r.value);
            ui.invalidate();
        }
    }
    if (push(ui, nodes_, "new", "img:new",
             button_of("editor.image.new.button"_k, "editor.image.new.tip"_k, host.editable, playing_reason()))) {
        newOpen_ = newOpen_.empty() ? area + "new" : std::string();
        ui.invalidate();
    }
    new_document(ui, host, area + "new");
    if (m.is_open()) {
        const bool can = host.editable && m.valid();
        if (push(ui, nodes_, "save", "img:save",
                 button_of("editor.image.save"_k, "editor.image.saveTip"_k, can,
                           host.editable ? Text("editor.image.invalidShort"_k) : playing_reason())) &&
            host.save) {
            host.save();
            ui.invalidate();
        }
        if (push(ui, nodes_, "reload", "img:reload", button_of("editor.image.reload"_k, "editor.image.reloadTip"_k))) {
            m.reload();
            view_.selectedOp = -1;
            jsonDraft_.clear();
            ui.invalidate();
        }
        if (m.valid()) {
            const ImageBakeStatus bake = m.bake_status();
            const bool fresh = bake.state == ImageBakeState::Fresh;
            toolui::LabelProps badge;
            badge.text = fresh ? Text("editor.image.baked"_k) : Text("editor.image.notBaked"_k);
            badge.dim = fresh;
            std::string why = fresh ? bake.reason : image_bake_state_name(bake.state);
            if (!fresh && !bake.reason.empty()) why += ": " + bake.reason;
            if (!why.empty()) badge.tooltip = literal_text(why);
            track("img:baked", area + "baked");
            toolui::label(ui, "baked", badge);
            if (push(ui, nodes_, "size", "img:resize",
                     button_of(literal_text(std::format("{}x{}", m.width(), m.height())), "editor.image.resize.tip"_k,
                               host.editable, playing_reason()))) {
                view_.resizeWidth = m.width();
                view_.resizeHeight = m.height();
                resizeOpen_ = resizeOpen_.empty() ? area + "size" : std::string();
                ui.invalidate();
            }
            resize_popup(ui, host, area + "size");
        }
        if (push(ui, nodes_, "fit", "img:fit", button_of("editor.image.view.fit"_k, "editor.image.view.fitTip"_k))) {
            view_.fitNext = true;
            ui.invalidate();
        }
        if (push(ui, nodes_, "actual", "img:zoom100",
                 button_of("editor.image.view.actual"_k, "editor.image.view.actualTip"_k))) {
            view_.fitNext = false;
            zoom_at(1.0f / view_.zoom, view_.canvasW * 0.5f, view_.canvasH * 0.5f);
            ui.invalidate();
        }
        track("img:zoom", area + "zoom");
        const double percent = std::round(static_cast<double>(view_.zoom) * 100.0);
        const toolui::NumberFieldResult z =
            number(ui, "zoom", "editor.image.view.zoom"_k, percent, 2.0, 6400.0, 72.0f, 0, "%");
        if (z.changed && z.value > 0) {
            zoom_at(static_cast<float>(z.value / 100.0) / view_.zoom, view_.canvasW * 0.5f, view_.canvasH * 0.5f);
            ui.invalidate();
        }
        if (toggle(ui, nodes_, "grid", "img:grid", "editor.image.view.grid"_k,
                   Text("editor.image.view.gridTip"_k, Json{{"n", view_.gridMajor}}), view_.showGrid)) {
            view_.showGrid = !view_.showGrid;
            ui.invalidate();
        }
        if (toggle(ui, nodes_, "tiled", "img:tiled", "editor.image.view.tiled"_k, "editor.image.view.tiledTip"_k,
                   view_.tiled)) {
            view_.tiled = !view_.tiled;
            view_.fitNext = true;
            ui.invalidate();
        }
        if (toggle(ui, nodes_, "checker", "img:checker", "editor.image.view.checker"_k,
                   "editor.image.view.checkerTip"_k, view_.checker)) {
            view_.checker = !view_.checker;
            ui.invalidate();
        }
    }
    ui.close();
}

void ImagePanel::new_document(Ui& ui, const ImageHost& host, const std::string& anchor) {
    if (newOpen_.empty()) return;
    toolui::PopoverProps props;
    props.name = "editor.image.new.title"_k;
    props.anchor = anchor;
    bool create = false;
    const toolui::PopoverResult result = toolui::popover(ui, "new-popup", props, [&] {
        const std::string area = ui.child_id("");
        note(ui, "title", "editor.image.new.title"_k, false);
        toolui::TextFieldProps name;
        name.name = "editor.image.new.path"_k;
        name.value = view_.newDocName;
        name.reportsEdits = false;
        name.layout = sized(240.0f);
        track("img:new:name", area + "name");
        const toolui::TextFieldResult typed = toolui::text_field(ui, "name", name);
        view_.newDocName = typed.value;
        track("img:new:size", area + "size");
        const toolui::NumberFieldResult size =
            number(ui, "size", "editor.image.new.size"_k, view_.newDocSize, 1, 4096, 120.0f, 0, "px");
        if (size.changed) view_.newDocSize = static_cast<int>(std::clamp(size.value, 1.0, 4096.0));
        note(ui, "what", Text("editor.image.new.what"_k, Json{{"name", view_.newDocName}, {"size", view_.newDocSize}}));
        if (push(ui, nodes_, "create", "img:new:create",
                 button_of("editor.image.new.create"_k, {}, host.editable && !view_.newDocName.empty(),
                           host.editable ? Text("editor.image.new.needName"_k) : playing_reason())) ||
            typed.submitted)
            create = true;
    });
    if (result.closed) {
        newOpen_.clear();
        ui.invalidate();
    }
    if (create && host.editable && !view_.newDocName.empty() && host.command) {
        const std::string path = "assets/" + view_.newDocName + ".image.json";
        const CommandResult r = host.command(
            "image.create",
            Json::object({{"path", path},
                          {"width", view_.newDocSize},
                          {"height", view_.newDocSize},
                          {"layers", Json::array({Json::object(
                                         {{"kind", "fill"}, {"name", "background"}, {"color", "#ffffff"}})})}}));
        if (r.ok) {
            newOpen_.clear();
            if (host.open) host.open(path);
        } else if (host.notify) {
            std::string why = r.error.is_object() ? r.error.value("message", std::string()) : r.error.dump();
            if (r.error.is_object() && r.error.contains("hint")) why += " " + r.error.value("hint", std::string());
            host.notify(toolui::Text("editor.image.say.imageCreate"_k, Json{{"why", why}}), 2);
        }
        ui.invalidate();
    }
}

void ImagePanel::resize_popup(Ui& ui, const ImageHost& host, const std::string& anchor) {
    if (resizeOpen_.empty()) return;
    ImageModel& m = *host.model;
    toolui::PopoverProps props;
    props.name = "editor.image.resize.title"_k;
    props.anchor = anchor;
    bool apply = false;
    const toolui::PopoverResult result = toolui::popover(ui, "resize-popup", props, [&] {
        const std::string area = ui.child_id("");
        note(ui, "title", "editor.image.resize.title"_k, false);
        track("img:resize:width", area + "width");
        const toolui::NumberFieldResult w =
            number(ui, "width", "editor.image.resize.width"_k, view_.resizeWidth, 1, 4096, 140.0f, 0, "px");
        if (w.changed) view_.resizeWidth = static_cast<int>(std::clamp(w.value, 1.0, 4096.0));
        track("img:resize:height", area + "height");
        const toolui::NumberFieldResult h =
            number(ui, "height", "editor.image.resize.height"_k, view_.resizeHeight, 1, 4096, 140.0f, 0, "px");
        if (h.changed) view_.resizeHeight = static_cast<int>(std::clamp(h.value, 1.0, 4096.0));
        std::vector<toolui::DropOption> anchors;
        for (int i = 0; i < 9; ++i) anchors.push_back({kAnchors[i], anchor_name(i)});
        toolui::DropDownProps at;
        at.name = "editor.image.resize.anchor"_k;
        at.options = anchors;
        at.value = kAnchors[std::clamp(view_.resizeAnchor, 0, 8)];
        at.tooltip = "editor.image.resize.anchorTip"_k;
        at.layout = sized(180.0f);
        track("img:resize:anchor", area + "anchor");
        const toolui::DropDownResult chosen = toolui::drop_down(ui, "anchor", at);
        for (int i = 0; i < 9; ++i)
            if (chosen.value == kAnchors[i]) view_.resizeAnchor = i;
        const bool same = view_.resizeWidth == m.width() && view_.resizeHeight == m.height();
        apply = push(ui, nodes_, "apply", "img:resize:apply",
                     button_of("editor.image.resize.apply"_k, {}, !same && host.editable,
                               same ? Text("editor.image.resize.same"_k) : playing_reason()));
    });
    if (result.closed) {
        resizeOpen_.clear();
        ui.invalidate();
    }
    if (apply && host.edited) {
        resizeOpen_.clear();
        host.edited(
            m.resize_canvas(view_.resizeWidth, view_.resizeHeight, kAnchors[std::clamp(view_.resizeAnchor, 0, 8)], ""));
        ui.invalidate();
    }
}

// -------------------------------------------------------------------------------------------------------------- tools --
void ImagePanel::tools(Ui& ui, const ImageHost& host) {
    ImageModel& m = *host.model;
    Layout column;
    column.width = kToolsWidth;
    column.minWidth = kToolsWidth;
    column.shrink = 0.0f;
    column.gap = toolui::Space::X2;
    column.paddingX = column.paddingY = toolui::Space::X2;
    ui.scroll("tools", column);
    for (const ImageTool t : image_tools()) {
        const ToolText text = tool_text(t);
        if (t == ImageTool::SelectRect) toolui::separator(ui, "separator");
        toolui::ButtonProps p = button_of(text.name, text.tip, host.editable, playing_reason());
        p.style = toolui::ButtonStyle::Toggle;
        p.on = view_.tool == t;
        p.shortcut = text.shortcut;
        if (push(ui, nodes_, text.key, std::string("img:tool:") + text.key, p)) {
            pick_tool(m, t);
            ui.invalidate();
        }
    }
    ui.close();
}

void ImagePanel::options(Ui& ui, const ImageHost& host) {
    ImageModel& m = *host.model;
    const bool editable = host.editable;
    const ImageLayer* selected = m.layer(m.selected_layer());
    const bool indexed = !m.palette().empty() && selected && selected->kind == ImageLayerKind::Indexed;
    ui.row("options", row_of(true));
    const std::string area = ui.child_id("");
    {
        toolui::LabelProps name;
        name.text = tool_text(view_.tool).name;
        name.bold = true;
        toolui::label(ui, "tool", name);
    }
    const auto colour = [&] {
        if (indexed) {
            note(ui, "palette-colour", Text("editor.image.paletteColour"_k, Json{{"n", view_.brush.paletteIndex}}));
        } else {
            toolui::ColorFieldProps p;
            p.name = "editor.image.colour"_k;
            p.value = view_.brush.color;
            p.enabled = editable;
            p.reason = playing_reason();
            p.dropper = host.dropper;
            p.reportsEdits = false;
            p.layout = sized(150.0f);
            track("img:color", area + "colour");
            const toolui::ColorFieldResult r = toolui::color_field(ui, "colour", p);
            if (r.changed || r.cancelled) view_.brush.color = r.value;
        }
        // The palette's own button has the shortcut when there is a palette.
        toolui::ButtonProps swap =
            button_of("editor.image.swap"_k, "editor.image.swapTip"_k, editable, playing_reason());
        if (m.palette().empty()) swap.shortcut = {UiKey::X};
        if (push(ui, nodes_, "swap", "img:swap", swap)) {
            std::swap(view_.brush.paletteIndex, view_.secondaryIndex);
            std::swap(view_.brush.color, view_.secondaryColor);
            ui.invalidate();
        }
    };
    const auto tolerance = [&] {
        track("img:tolerance", area + "tolerance");
        view_.wand.tolerance = static_cast<int>(
            std::lround(std::clamp(slid(ui, "tolerance", "editor.image.tolerance"_k, view_.wand.tolerance, 0, 255, 1,
                                        160.0f, editable, playing_reason()),
                                   0.0, 255.0)));
    };
    switch (view_.tool) {
        case ImageTool::Brush:
        case ImageTool::Eraser: {
            colour();
            track("img:brush:size", area + "size");
            view_.brush.size = slid(ui, "size", "editor.image.size"_k, view_.brush.size, 1, 256, 1, 150.0f, editable,
                                    playing_reason());
            const bool soft = editable && !indexed;
            const Text why = editable ? Text("editor.image.indexedHard"_k) : playing_reason();
            track("img:brush:hardness", area + "hardness");
            view_.brush.hardness =
                slid(ui, "hardness", "editor.image.hardness"_k, view_.brush.hardness, 0, 1, 0.01, 130.0f, soft, why);
            track("img:brush:opacity", area + "opacity");
            view_.brush.opacity =
                slid(ui, "opacity", "editor.image.opacity"_k, view_.brush.opacity, 0, 1, 0.01, 130.0f, soft, why);
            toolui::ButtonProps smaller =
                button_of("editor.image.smaller"_k, "editor.image.smallerTip"_k, editable, playing_reason());
            smaller.shortcut = {UiKey::LeftBracket};
            if (push(ui, nodes_, "smaller", "img:brush:smaller", smaller)) {
                view_.brush.size = std::max(1.0, std::floor(view_.brush.size * 0.8 - 0.5));
                ui.invalidate();
            }
            toolui::ButtonProps larger =
                button_of("editor.image.larger"_k, "editor.image.largerTip"_k, editable, playing_reason());
            larger.shortcut = {UiKey::RightBracket};
            if (push(ui, nodes_, "larger", "img:brush:larger", larger)) {
                view_.brush.size = std::min(256.0, std::ceil(view_.brush.size * 1.25 + 0.5));
                ui.invalidate();
            }
            break;
        }
        case ImageTool::Fill:
            colour();
            tolerance();
            break;
        case ImageTool::Wand:
            tolerance();
            track("img:contiguous", area + "contiguous");
            view_.wand.contiguous = tick(ui, "contiguous", "editor.image.contiguous"_k, "editor.image.contiguousTip"_k,
                                         view_.wand.contiguous);
            break;
        case ImageTool::Transform: {
            if (!m.transforming()) {
                if (push(ui, nodes_, "start", "img:tf:start",
                         button_of("editor.image.transform.start"_k, {}, editable, playing_reason()))) {
                    m.begin_transform();
                    ui.invalidate();
                }
                note(ui, "of",
                     m.has_selection() ? Text("editor.image.transform.ofSelection"_k)
                                       : Text("editor.image.transform.ofLayer"_k));
                break;
            }
            const ImageModel::TransformState t = m.transform();
            double sx = t.scaleX, sy = t.scaleY, rotate = t.rotate;
            bool flipH = t.flipH, flipV = t.flipV, changed = false;
            const auto value = [&](const char* key, const char* test, Text name, double& v, double min, double max,
                                   int decimals, const char* unit) {
                toolui::LabelProps l;
                l.text = name;
                l.dim = true;
                toolui::label(ui, std::string(key) + "-label", l);
                track(test, area + key);
                const toolui::NumberFieldResult r = number(ui, key, name, v, min, max, 80.0f, decimals, unit);
                if (r.changed) {
                    v = r.value;
                    changed = true;
                }
            };
            value("sx", "img:tf:sx", "editor.image.transform.scaleX"_k, sx, 0.01, 32, 2, "");
            value("sy", "img:tf:sy", "editor.image.transform.scaleY"_k, sy, 0.01, 32, 2, "");
            value("rotate", "img:tf:rotate", "editor.image.transform.rotate"_k, rotate, -3600, 3600, 1, "deg");
            const bool h = tick(ui, "flip-h", "editor.image.transform.flipH"_k, {}, flipH);
            const bool v = tick(ui, "flip-v", "editor.image.transform.flipV"_k, {}, flipV);
            changed = changed || h != flipH || v != flipV;
            flipH = h;
            flipV = v;
            const bool nearest = tick(ui, "nearest", "editor.image.transform.nearest"_k,
                                      "editor.image.transform.nearestTip"_k, t.nearest);
            if (nearest != t.nearest) {
                m.set_transform_nearest(nearest);
                ui.invalidate();
            }
            if (changed) {
                m.set_transform(sx, sy, rotate, flipH, flipV, t.dx, t.dy);
                ui.invalidate();
            }
            if (push(ui, nodes_, "apply", "img:tf:apply",
                     button_of("editor.image.transform.apply"_k, {}, editable, playing_reason())) &&
                host.edited) {
                host.edited(m.apply_transform());
                ui.invalidate();
            }
            if (push(ui, nodes_, "cancel", "img:tf:cancel", button_of("editor.image.transform.cancel"_k))) {
                m.cancel_transform();
                ui.invalidate();
            }
            break;
        }
        case ImageTool::Move:
            note(ui, "hint",
                 m.has_selection() ? Text("editor.image.moveSelection"_k) : Text("editor.image.moveLayer"_k));
            break;
        case ImageTool::Picker: note(ui, "hint", "editor.image.pickHint"_k); break;
        default: break;
    }
    if (image_tool_selects(view_.tool)) {
        static const char* const kOps[4] = {"replace", "add", "subtract", "intersect"};
        const std::vector<toolui::DropOption> ops = {{"replace", "editor.image.selection.replace"_k},
                                                     {"add", "editor.image.selection.add"_k},
                                                     {"subtract", "editor.image.selection.subtract"_k},
                                                     {"intersect", "editor.image.selection.intersect"_k}};
        toolui::DropDownProps mode;
        mode.name = "editor.image.selection.mode"_k;
        mode.options = ops;
        mode.value = kOps[std::clamp(static_cast<int>(view_.selectOp), 0, 3)];
        mode.tooltip = "editor.image.selection.modeTip"_k;
        mode.layout = sized(130.0f);
        track("img:sel:mode", area + "mode");
        const toolui::DropDownResult r = toolui::drop_down(ui, "mode", mode);
        for (int i = 0; i < 4; ++i)
            if (r.value == kOps[i]) view_.selectOp = static_cast<SelectOp>(i);
    }
    ui.close();

    ui.row("selection", row_of(true));
    const std::string row = ui.child_id("");
    const auto edit = [&](std::string_view key, const char* test, Text name, Text tip, toolui::Shortcut shortcut,
                          auto&& run) {
        toolui::ButtonProps p = button_of(std::move(name), std::move(tip), editable, playing_reason());
        p.shortcut = shortcut;
        if (push(ui, nodes_, key, test, p) && host.edited) {
            host.edited(run());
            ui.invalidate();
        }
    };
    edit("all", "img:sel:all", "editor.image.selection.all"_k, "editor.image.selection.allTip"_k, {UiKey::A, true},
         [&] { return m.select_all(); });
    edit("none", "img:sel:none", "editor.image.selection.none"_k, "editor.image.selection.noneTip"_k, {UiKey::D, true},
         [&] { return m.deselect(); });
    edit("invert", "img:sel:invert", "editor.image.selection.invert"_k, {}, {}, [&] { return m.selection_invert(); });
    track("img:sel:px", row + "px");
    const toolui::NumberFieldResult px =
        number(ui, "px", "editor.image.selection.pixels"_k, view_.selectionPx, 0.5, 64, 70.0f, 1, "px");
    if (px.changed) view_.selectionPx = static_cast<float>(std::clamp(px.value, 0.5, 64.0));
    edit("grow", "img:sel:grow", "editor.image.selection.grow"_k, {}, {},
         [&] { return m.selection_grow(view_.selectionPx); });
    edit("shrink", "img:sel:shrink", "editor.image.selection.shrink"_k, {}, {},
         [&] { return m.selection_shrink(view_.selectionPx); });
    edit("feather", "img:sel:feather", "editor.image.selection.feather"_k, {}, {},
         [&] { return m.selection_feather(view_.selectionPx); });
    track("img:sel:tint", row + "tint");
    const bool tint = tick(ui, "tint", "editor.image.selection.tint"_k, "editor.image.selection.tintTip"_k, view_.tint);
    if (tint != view_.tint) {
        view_.tint = tint;
        ui.invalidate();
    }
    ui.close();
}

// The light preview only looks at the picture: it works while the game runs too.
void ImagePanel::light_row(Ui& ui, const ImageHost& host) {
    ImageModel& m = *host.model;
    ui.row("light", row_of(true));
    const std::string area = ui.child_id("");
    track("img:light", area + "on");
    const bool lit = tick(ui, "on", "editor.image.light.on"_k, "editor.image.light.onTip"_k, view_.lit);
    if (lit != view_.lit) {
        view_.lit = lit;
        if (lit) {
            // The layer that most likely holds a normal map: the selected one if it is hidden, else the first hidden one.
            const ImageLayer* sel = m.layer(m.selected_layer());
            if (sel && !sel->visible && sel->kind != ImageLayerKind::Group) {
                view_.litLayer = m.selected_layer();
            } else if (!m.layer(view_.litLayer)) {
                std::string hidden;
                for (const ImageLayerRow& r : m.layer_rows())
                    if (!r.isGroup && !r.visible) {
                        hidden = r.path;
                        break;
                    }
                view_.litLayer = !hidden.empty() ? hidden : m.selected_layer();
            }
        }
        ui.invalidate();
    }
    if (view_.lit) {
        std::vector<toolui::DropOption> layers;
        for (const ImageLayerRow& r : m.layer_rows()) {
            if (r.isGroup) continue;
            const std::string name = std::string(static_cast<std::size_t>(r.depth) * 2, ' ') + r.name;
            layers.push_back(
                {r.path, r.visible ? literal_text(name) : Text("editor.image.light.hidden"_k, Json{{"name", name}})});
        }
        toolui::DropDownProps layer;
        layer.name = "editor.image.light.layer"_k;
        layer.options = layers;
        layer.value = view_.litLayer;
        layer.allowNone = false;
        layer.tooltip = "editor.image.light.layerTip"_k;
        layer.layout = sized(150.0f);
        track("img:light:layer", area + "layer");
        const toolui::DropDownResult r = toolui::drop_down(ui, "layer", layer);
        if (r.value != view_.litLayer && !r.value.empty()) {
            view_.litLayer = r.value;
            ui.invalidate();
        }
        track("img:light:orbit", area + "orbit");
        const bool orbit =
            tick(ui, "orbit", "editor.image.light.orbit"_k, "editor.image.light.orbitTip"_k, view_.litOrbit);
        if (orbit != view_.litOrbit) {
            view_.litOrbit = orbit;
            ui.invalidate();
        }
        track("img:light:height", area + "height");
        view_.litHeight =
            static_cast<float>(slid(ui, "height", "editor.image.light.height"_k, view_.litHeight, 4, 400, 1, 120.0f));
        track("img:light:strength", area + "strength");
        view_.litIntensity = static_cast<float>(
            slid(ui, "strength", "editor.image.light.strength"_k, view_.litIntensity, 0, 4, 0.1, 110.0f));
        track("img:light:flip", area + "flip");
        const bool flip =
            tick(ui, "flip", "editor.image.light.flip"_k, "editor.image.light.flipTip"_k, view_.litFlipGreen);
        if (flip != view_.litFlipGreen) {
            view_.litFlipGreen = flip;
            ui.invalidate();
        }
        if (!view_.litWhy.empty()) note(ui, "why", literal_text(view_.litWhy));
    }
    ui.close();
}

// ------------------------------------------------------------------------------------------------- palette and frames --
void ImagePanel::palette(Ui& ui, const ImageHost& host) {
    ImageModel& m = *host.model;
    const PixelPalette& pal = m.palette();
    const bool editable = host.editable;
    const int size = pal.size();
    view_.brush.paletteIndex = std::clamp(view_.brush.paletteIndex, 0, std::max(0, size - 1));
    view_.secondaryIndex = std::clamp(view_.secondaryIndex, 0, std::max(0, size - 1));
    ui.row("palette", row_of(true));
    const std::string area = ui.child_id("");
    note(ui, "label", "editor.image.palette.title"_k);

    const float scale = ui.scale();
    const float side = std::round(kSwatch * scale);
    const toolui::Theme& theme = ui.theme();
    for (int i = 0; i < size; ++i) {
        const std::string key = "swatch-" + std::to_string(i);
        const Color c = palette_color(pal, i);
        NodeDesc swatch;
        swatch.role = toolui::Role::Button;
        swatch.name = Text("editor.image.palette.swatch"_k, Json{{"n", i}, {"colour", pal.hex(i)}});
        swatch.tooltip = Text("editor.image.palette.swatchTip"_k, Json{{"n", i}, {"colour", pal.label(i)}});
        swatch.selected = view_.brush.paletteIndex == i;
        swatch.layout.width = swatch.layout.height = kSwatch;
        swatch.layout.minWidth = swatch.layout.minHeight = kSwatch;
        swatch.layout.shrink = 0.0f;
        swatch.input.click = true;
        swatch.input.focus = true;
        swatch.input.presses = true;
        swatch.input.secondary = true;
        swatch.decor.ring = true;
        auto picture = std::make_shared<toolui::Canvas>();
        picture->width = picture->height = side;
        picture->ops.push_back({toolui::CanvasOp::Kind::Box, c, 0.0f, 1.0f, {Vec2{0, 0}, Vec2{side, side}}});
        if (view_.secondaryIndex == i)
            picture->ops.push_back({toolui::CanvasOp::Kind::Border,
                                    theme.color(toolui::ColorRole::Text),
                                    0.0f,
                                    std::round(scale),
                                    {Vec2{3 * scale, 3 * scale}, Vec2{side - 6 * scale, side - 6 * scale}}});
        if (view_.brush.paletteIndex == i)
            picture->ops.push_back({toolui::CanvasOp::Kind::Border,
                                    theme.color(toolui::ColorRole::SelectedLine),
                                    0.0f,
                                    std::round(2 * scale),
                                    {Vec2{0, 0}, Vec2{side, side}}});
        swatch.canvas = std::move(picture);
        track("img:palette:" + std::to_string(i), area + key);
        const std::string id = ui.child_id(key);
        const toolui::Response r = ui.response(id);
        ui.leaf(key, swatch);
        bool second = false;
        for (const toolui::FieldInput& in : r.input)
            if (in.kind == toolui::FieldInput::Kind::Press && in.secondary) second = true;
        if (second) {
            view_.secondaryIndex = i;
            view_.secondaryColor = c;
            ui.invalidate();
        } else if (r.clicked()) {
            view_.brush.paletteIndex = i;
            view_.brush.color = c;
            ui.invalidate();
        }
    }

    const int primary = view_.brush.paletteIndex;
    const bool have = primary < size;
    const bool can = editable && m.valid();
    if (push(ui, nodes_, "add", "img:palette:add",
             button_of("editor.image.palette.add"_k, "editor.image.palette.addTip"_k, can, playing_reason()))) {
        view_.paletteName.clear();
        paletteOpen_ = paletteOpen_.empty() ? area + "add" : std::string();
        ui.invalidate();
    }
    if (push(ui, nodes_, "edit", "img:palette:edit",
             button_of("editor.image.palette.edit"_k, "editor.image.palette.editTip"_k, can && have,
                       playing_reason()))) {
        jsonDraft_["paletteEdit"] = pal.hex(primary);
        paletteOpen_ = paletteOpen_.empty() ? area + "edit" : std::string();
        ui.invalidate();
    }
    const auto move = [&](std::string_view key, const char* test, Text name, Text tip, int to, Text why) {
        const bool possible = can && to >= 0 && to < size;
        if (!push(ui, nodes_, key, test,
                  button_of(std::move(name), std::move(tip), possible, can ? std::move(why) : playing_reason())))
            return;
        const ImageEditOutcome out = m.move_palette_color(primary, to);
        if (host.edited) host.edited(out);
        if (out.ok) {
            view_.brush.paletteIndex = to;
            view_.secondaryIndex = moved_index(view_.secondaryIndex, primary, to);
        }
        ui.invalidate();
    };
    move("left", "img:palette:left", "editor.image.palette.left"_k, "editor.image.palette.leftTip"_k, primary - 1,
         "editor.image.palette.first"_k);
    move("right", "img:palette:right", "editor.image.palette.right"_k, "editor.image.palette.rightTip"_k, primary + 1,
         "editor.image.palette.last"_k);
    if (push(ui, nodes_, "remove", "img:palette:remove",
             button_of("editor.image.palette.remove"_k, "editor.image.palette.removeTip"_k, can && size > 1,
                       can ? Text("editor.image.palette.only"_k) : playing_reason()))) {
        const int replacement = view_.secondaryIndex != primary ? view_.secondaryIndex : -1;
        const ImageEditOutcome out = m.remove_palette_color(primary, replacement);
        if (host.edited) host.edited(out);
        if (out.ok) {
            const int second = view_.secondaryIndex;
            view_.secondaryIndex = second == primary ? 0 : (second > primary ? second - 1 : second);
            view_.brush.paletteIndex = std::clamp(primary, 0, std::max(0, m.palette().size() - 1));
            view_.brush.color = palette_color(m.palette(), view_.brush.paletteIndex);
        }
        ui.invalidate();
    }
    toolui::ButtonProps swap = button_of("editor.image.swap"_k, "editor.image.swapTip"_k, can, playing_reason());
    swap.shortcut = {UiKey::X};
    if (push(ui, nodes_, "swap", "img:palette:swap", swap)) {
        std::swap(view_.brush.paletteIndex, view_.secondaryIndex);
        std::swap(view_.brush.color, view_.secondaryColor);
        ui.invalidate();
    }

    if (!paletteOpen_.empty()) {
        const bool adding = paletteOpen_ == area + "add";
        toolui::PopoverProps props;
        props.name = adding ? Text("editor.image.palette.newTitle"_k)
                            : Text("editor.image.palette.editTitle"_k, Json{{"n", primary}});
        props.anchor = paletteOpen_;
        props.side = toolui::Side::Above;
        bool apply = false;
        const Text title = props.name;
        const toolui::PopoverResult result = toolui::popover(ui, "colour-popup", props, [&] {
            const std::string in = ui.child_id("");
            note(ui, "title", title, false);
            std::string& hex = adding ? view_.paletteHex : jsonDraft_["paletteEdit"];
            toolui::TextFieldProps colour;
            colour.name = "editor.image.colour"_k;
            colour.value = hex;
            colour.reportsEdits = false;
            colour.layout = sized(140.0f);
            track("img:palette:hex", in + "hex");
            const toolui::TextFieldResult typed = toolui::text_field(ui, "hex", colour);
            hex = typed.value;
            if (adding) {
                toolui::TextFieldProps name;
                name.name = "editor.image.palette.newName"_k;
                name.value = view_.paletteName;
                name.reportsEdits = false;
                name.layout = sized(140.0f);
                track("img:palette:name", in + "name");
                view_.paletteName = toolui::text_field(ui, "name", name).value;
            }
            const bool pressed =
                push(ui, nodes_, "apply", adding ? "img:palette:add:apply" : "img:palette:apply",
                     button_of(adding ? Text("editor.image.palette.add"_k) : Text("editor.image.palette.apply"_k), {},
                               can, playing_reason()));
            apply = pressed || typed.submitted;
        });
        if (result.closed) {
            paletteOpen_.clear();
            ui.invalidate();
        }
        if (apply && can) {
            const ImageEditOutcome out = adding ? m.add_palette_color(view_.paletteHex, view_.paletteName)
                                                : m.set_palette_color(primary, jsonDraft_["paletteEdit"]);
            if (host.edited) host.edited(out);
            if (out.ok) {
                if (adding) view_.brush.paletteIndex = m.palette().size() - 1;
                view_.brush.color = palette_color(m.palette(), view_.brush.paletteIndex);
                paletteOpen_.clear();
            }
            ui.invalidate();
        }
    }
    ui.close();
}

void ImagePanel::frames(Ui& ui, const ImageHost& host) {
    ImageModel& m = *host.model;
    const bool animated = m.animated();
    const int count = m.frame_count();
    if (!animated && count <= 1 && m.palette().empty()) return;
    const bool editable = host.editable;
    ui.row("frames", row_of(true));
    const std::string area = ui.child_id("");
    note(ui, "label", "editor.image.frames.title"_k);
    if (push(ui, nodes_, "play", "img:frame:play",
             button_of(view_.playing ? Text("editor.image.frames.stop"_k) : Text("editor.image.frames.play"_k),
                       "editor.image.frames.playTip"_k, count >= 2, "editor.image.frames.one"_k))) {
        view_.playing = !view_.playing;
        playClock_ = 0;
        playAt_ = ui.now();
        ui.wake_in(0.0);
        ui.invalidate();
    }
    const int frame = m.frame();
    if (animated || count > 1) {
        // Only the frames in sight are declared; the others are room.
        const std::string stripId = ui.child_id("strip");
        const float pitch = kFrameWidth + kFrameGap;
        const float width = ui.last_rect(stripId).w / ui.scale();
        float offset = ui.scroll_offset(stripId).x;
        if (frame != shownFrame_) {
            shownFrame_ = frame;
            const float at = static_cast<float>(frame) * pitch;
            if (width > 0 && (at < offset || at + kFrameWidth > offset + width)) {
                offset = std::max(0.0f, at - width * 0.5f);
                ui.set_scroll(stripId, {offset, 0.0f});
                ui.invalidate();
            }
        }
        NodeDesc strip;
        strip.role = toolui::Role::List;
        strip.name = "editor.image.frames.strip"_k;
        strip.value = frame;
        strip.layout.direction = toolui::Direction::Row;
        strip.layout.scroll = toolui::ScrollAxis::X;
        strip.layout.grow = 1.0f;
        strip.layout.minWidth = 2 * pitch;
        strip.layout.align = toolui::Align::Center;
        track("img:frame:strip", stripId);
        ui.open("strip", strip);
        const int visible = static_cast<int>(std::ceil(std::max(width, 4 * pitch) / pitch)) + 2;
        const int first = std::clamp(static_cast<int>(std::floor(offset / pitch)) - 1, 0, std::max(0, count - 1));
        const int last = std::min(count, first + visible);
        const auto room = [&](std::string_view key, int frames) {
            NodeDesc gap;
            gap.layout.width = gap.layout.minWidth = static_cast<float>(frames) * pitch;
            gap.layout.shrink = 0.0f;
            ui.leaf(key, gap);
        };
        if (first > 0) room("before", first);
        for (int f = first; f < last; ++f) {
            toolui::ButtonProps p =
                button_of(literal_text(std::to_string(f)),
                          Text("editor.image.frames.frameTip"_k, Json{{"n", f}, {"ms", m.frame_duration(f)}}));
            p.style = toolui::ButtonStyle::Toggle;
            p.on = f == frame;
            p.layout = sized(pitch);
            p.layout.shrink = 0.0f;
            if (push(ui, nodes_, "frame-" + std::to_string(f), "img:frame:" + std::to_string(f), p)) {
                view_.playing = false;
                m.set_frame(f);
                ui.invalidate();
            }
        }
        if (last < count) room("after", count - last);
        ui.close();
    }
    const auto change = [&](std::string_view key, const char* test, Text name, Text tip, bool possible, Text why,
                            auto&& run) {
        if (push(ui, nodes_, key, test,
                 button_of(std::move(name), std::move(tip), editable && possible,
                           editable ? std::move(why) : playing_reason()))) {
            view_.playing = false;
            if (host.edited) host.edited(run());
            ui.invalidate();
        }
    };
    change("add", "img:frame:add", "editor.image.frames.add"_k, "editor.image.frames.addTip"_k, true, {},
           [&] { return m.add_frame(false); });
    change("duplicate", "img:frame:duplicate", "editor.image.frames.duplicate"_k, "editor.image.frames.duplicateTip"_k,
           true, {}, [&] { return m.add_frame(true); });
    change("delete", "img:frame:delete", "editor.image.frames.delete"_k, "editor.image.frames.deleteTip"_k,
           count >= 2 && animated, "editor.image.frames.one"_k, [&] { return m.remove_frame(m.frame()); });
    change("earlier", "img:frame:left", "editor.image.frames.earlier"_k, "editor.image.frames.earlierTip"_k,
           animated && m.frame() > 0, "editor.image.frames.isFirst"_k,
           [&] { return m.move_frame(m.frame(), m.frame() - 1); });
    change("later", "img:frame:right", "editor.image.frames.later"_k, "editor.image.frames.laterTip"_k,
           animated && m.frame() + 1 < count, "editor.image.frames.isLast"_k,
           [&] { return m.move_frame(m.frame(), m.frame() + 1); });
    {
        toolui::NumberFieldProps ms;
        ms.name = "editor.image.frames.duration"_k;
        ms.value = m.frame_duration(m.frame());
        ms.min = 1;
        ms.max = 60000;
        ms.step = 1;
        ms.decimals = 0;
        ms.unit = "ms";
        ms.tooltip = "editor.image.frames.durationTip"_k;
        ms.enabled = editable && animated && count >= 2;
        ms.reason = editable ? Text("editor.image.frames.one"_k) : playing_reason();
        ms.reportsEdits = false;
        ms.layout = sized(80.0f);
        track("img:frame:duration", area + "ms");
        const toolui::NumberFieldResult r = toolui::number_field(ui, "ms", ms);
        if (r.committed && host.edited) {
            host.edited(m.set_frame_duration(m.frame(), static_cast<int>(std::clamp(r.value, 1.0, 60000.0))));
            ui.invalidate();
        }
        track("img:onion", area + "onion");
        const bool onion =
            tick(ui, "onion", "editor.image.frames.onion"_k, "editor.image.frames.onionTip"_k, m.onion());
        if (onion != m.onion()) {
            m.set_onion(onion);
            ui.invalidate();
        }
        if (m.onion()) {
            ImageModel::OnionSettings s = m.onion_settings();
            const auto frames_of = [&](const char* key, Text name, int& v) {
                toolui::LabelProps l;
                l.text = name;
                l.dim = true;
                toolui::label(ui, std::string(key) + "-label", l);
                track(std::string("img:onion:") + key, area + key);
                const toolui::NumberFieldResult r2 = number(ui, key, name, v, 0, 8, 48.0f, 0);
                if (r2.changed) v = static_cast<int>(std::clamp(r2.value, 0.0, 8.0));
            };
            frames_of("before", "editor.image.frames.before"_k, s.before);
            frames_of("after", "editor.image.frames.after"_k, s.after);
            track("img:onion:opacity", area + "onion-opacity");
            s.opacity = static_cast<float>(
                slid(ui, "onion-opacity", "editor.image.opacity"_k, s.opacity, 0.05, 1, 0.01, 110.0f));
            track("img:onion:wrap", area + "wrap");
            s.loop = tick(ui, "wrap", "editor.image.frames.wrap"_k, "editor.image.frames.wrapTip"_k, s.loop);
            const ImageModel::OnionSettings& was = m.onion_settings();
            if (s.before != was.before || s.after != was.after || s.opacity != was.opacity || s.loop != was.loop) {
                m.set_onion_settings(s);
                ui.invalidate();
            }
        }
    }
    ui.close();
}

void ImagePanel::status(Ui& ui, const ImageHost& host) {
    ImageModel& m = *host.model;
    ui.row("status", row_of());
    const auto part = [&](std::string_view key, const Text& text, bool shrinks = false) {
        toolui::LabelProps p;
        p.text = text;
        p.dim = true;
        p.font = toolui::FontStep::Small;
        p.layout.shrink = shrinks ? 1.0f : 0.0f;
        p.layout.minWidth = 0.0f;
        track("img:status:" + std::string(key), ui.child_id(key));
        toolui::label(ui, key, p);
    };
    if (!m.status().empty()) part("message", literal_text(m.status()), true);
    if (mouseX_ >= 0 && mouseY_ >= 0)
        part("pointer", Text("editor.image.status.pointer"_k,
                             Json{{"x", static_cast<int>(mouseX_)}, {"y", static_cast<int>(mouseY_)}}));
    if (m.has_selection()) {
        int x = 0, y = 0, w = 0, h = 0;
        if (m.selection_bounds(x, y, w, h))
            part("selection", Text("editor.image.status.selection"_k, Json{{"w", w}, {"h", h}, {"x", x}, {"y", y}}));
    }
    part("zoom", literal_text(std::format("{}%", std::lround(view_.zoom * 100.0f))));
    part("time", toolui::Text("editor.image.say.ms"_k,
                              Json{{"lastCompositeMs", std::format("{:.1f}", feed_.last_composite_ms())}}));
    ui.close();
}

}  // namespace fa::editor
