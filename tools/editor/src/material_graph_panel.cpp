// The Graph panel around its canvas: the document and its bars, the questions it asks and what it does once a frame.
#include <algorithm>

#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/menus.h"
#include "material_graph_internal.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::Text;
using toolui::Ui;
using toolui::operator""_k;

namespace {

constexpr double kPollSeconds = 0.33;  // how often the open file is looked at while the panel is being used
constexpr double kPictureWait = 0.02;  // between looks at a picture that is being made

toolui::Layout bar() {
    toolui::Layout l;
    l.direction = toolui::Direction::Row;
    l.gap = toolui::Space::X4;
    l.paddingX = toolui::Space::X8;
    l.paddingY = toolui::Space::X4;
    l.align = toolui::Align::Center;
    l.wrap = true;
    l.shrink = 0.0f;
    return l;
}

toolui::ButtonProps button_of(Text name, bool enabled = true, Text reason = {}) {
    toolui::ButtonProps p;
    p.name = std::move(name);
    p.enabled = enabled;
    p.reason = std::move(reason);
    return p;
}

void note(Ui& ui, std::string_view key, const Text& text, bool wrap = false) {
    toolui::LabelProps p;
    p.text = text;
    p.dim = true;
    p.wrap = wrap;
    p.layout.minWidth = 0.0f;
    toolui::label(ui, key, p);
}

}  // namespace

MaterialGraphPanel::MaterialGraphPanel(PictureStore& pictures, bool threaded)
    : store_(pictures), thumbs_(pictures, threaded), canvas_(std::make_unique<Canvas>()), currentPicture_(pictures),
      savedPicture_(pictures) {}

MaterialGraphPanel::~MaterialGraphPanel() = default;

std::string MaterialGraphPanel::node(const std::string& name) const {
    for (const auto& [n, id] : nodes_)
        if (n == name) return id;
    return {};
}

bool MaterialGraphPanel::focused(const Ui& ui) const { return !root_.empty() && ui.focus().starts_with(root_); }

void MaterialGraphPanel::reset_document_state() {
    selection_.clear();
    seenSelected_.clear();
    selectedLink_.reset();
    refused_ = {};
    view_.openError = {};
    view_.pendingOpen.clear();
    view_.fitNext = true;
    menu_.kind = Popup::None;
    question_ = {};
    wanted_.clear();
    movedNodes_.clear();
    movedGroups_.clear();
    moving_ = false;
    editing_.clear();
    seenRevision_ = 0;
    ++serial_;
    thumbs_.clear();
    currentPicture_.drop();
    savedPicture_.drop();
    savedGiven_ = false;
    previewSeen_ = {};
    entry_ = {};
    renaming_ = {};
    message_ = {};
}

void MaterialGraphPanel::forget_project() {
    reset_document_state();
    shownPath_.clear();
    documents_.clear();
    filesLooked_ = false;
    polledAt_ = -1;
    model_ = nullptr;
    canvas_ = std::make_unique<Canvas>();
    models_.clear();
    modelsListed_ = false;
    view_.model.clear();
    code_.reset();
    codeShown_.clear();
}

void MaterialGraphPanel::document_changed() {
    moving_ = false;
    editing_.clear();
    menu_.kind = Popup::None;
    selectedLink_.reset();
    seenRevision_ = 0;
    ++serial_;
}

void MaterialGraphPanel::give_up(const MaterialGraphHost& host) {
    finish_edit(host, false);
    if (moving_) {
        moving_ = false;
        movedNodes_.clear();
        movedGroups_.clear();
        seenRevision_ = 0;
    }
}

void MaterialGraphPanel::idle(const MaterialGraphHost& host) {
    give_up(host);
    wanted_.clear();
}

void MaterialGraphPanel::look_at_files(const MaterialGraphHost& host) {
    const std::uint64_t now = host.filesRevision ? host.filesRevision() : 0;
    if (filesLooked_ && host.filesRevision && now == filesSeen_) return;
    filesLooked_ = true;
    filesSeen_ = now;
    polledAt_ = -1;  // the open file too
    std::vector<std::string> documents = host.documents ? host.documents() : std::vector<std::string>{};
    if (documents == documents_) return;
    documents_ = std::move(documents);
    ++documentsRevision_;
}

// ---- Documents -------------------------------------------------------------------------------------------------------

bool MaterialGraphPanel::open(const MaterialGraphHost& host, const std::string& rel, bool startGraph, bool discard) {
    if (!host.model) return false;
    GraphModel& m = *host.model;
    if (m.is_open() && m.path() == rel) return true;
    if (m.is_open() && m.dirty() && !discard) {
        question_ = {};
        question_.kind = MaterialGraphQuestion::Kind::Discard;
        question_.rel = rel;
        question_.start = startGraph;
        return false;
    }
    give_up(host);
    if (!m.open(rel, startGraph)) {
        question_ = {};
        view_.openError = m.error();
        view_.pendingOpen = rel;
        if (host.notify)
            host.notify(toolui::Text("editor.material_graph.say.cannotOpenInTheGraph"_k,
                                     Json{{"rel", rel}, {"error", m.error()}}),
                        1);
        return false;
    }
    reset_document_state();
    shownPath_ = m.path();
    return true;
}

void MaterialGraphPanel::create(const MaterialGraphHost& host, const std::string& kind, bool discard) {
    if (!host.model) return;
    GraphModel& m = *host.model;
    if (m.is_open() && m.dirty() && !discard) {
        question_ = {};
        question_.kind = MaterialGraphQuestion::Kind::Discard;
        question_.create = true;
        question_.newKind = kind;
        question_.rel = m.new_material_name(kind);
        return;
    }
    question_ = {};
    give_up(host);
    const std::string rel = m.new_material_name(kind);
    if (rel.empty()) {
        if (host.notify) host.notify("editor.material_graph.say.cannotNameANewGraph"_k, 1);
        return;
    }
    const GraphEditOutcome made = m.create(rel, kind);
    if (!made.ok) {
        if (host.notify) host.notify(made.error, 1);
        return;
    }
    reset_document_state();
    shownPath_ = m.path();
    filesLooked_ = false;
    if (host.filesChanged) host.filesChanged();
}

bool MaterialGraphPanel::can_save(const MaterialGraphHost& host) const {
    return host.model && host.model->is_open() && (host.model->dirty() || host.model->snippet_state() != "in_sync");
}

void MaterialGraphPanel::save(const MaterialGraphHost& host, bool force, bool overwriteExternal) {
    question_ = {};
    if (!host.model || !host.model->is_open()) return;
    GraphModel& m = *host.model;
    finish_edit(host, true);
    const GraphSaveOutcome saved = m.save(force, overwriteExternal);
    if (saved.externalChange) {
        question_.kind = MaterialGraphQuestion::Kind::ChangedOnDisk;
        question_.force = force;
        return;
    }
    if (saved.needsForce) {
        question_.kind = MaterialGraphQuestion::Kind::Snippet;
        question_.overwriteExternal = overwriteExternal;
        return;
    }
    if (!saved.ok) {
        if (host.notify)
            host.notify(toolui::Text("editor.material_graph.say.cannotSaveTheGraph"_k, Json{{"error", saved.error}}),
                        1);
        return;
    }
    if (host.filesChanged) host.filesChanged();
    if (host.notify)
        host.notify(toolui::Text(saved.written ? toolui::TextKey("editor.materialGraph.say.saved"_k)
                                               : toolui::TextKey("editor.materialGraph.say.savedUnchanged"_k),
                                 Json{{"path", m.path()}}),
                    0);
}

void MaterialGraphPanel::close(const MaterialGraphHost& host) {
    give_up(host);
    if (host.model) host.model->close();
    reset_document_state();
    shownPath_.clear();
}

// ---- Once a frame ----------------------------------------------------------------------------------------------------

bool MaterialGraphPanel::update(Ui& ui, const MaterialGraphHost& host) {
    if (!host.model) return false;
    GraphModel& m = *host.model;
    bool changed = false;
    const std::uint64_t listed = documentsRevision_;
    look_at_files(host);
    changed = changed || listed != documentsRevision_;
    if (m.path() != shownPath_) return true;
    if (!m.is_open()) return changed;
    if (!m.gesture_open() && !dragging() &&
        (polledAt_ < 0 || !host.filesRevision || ui.now() - polledAt_ >= kPollSeconds)) {
        // With no list of changes to go by the file is looked at every time; else when one arrived, and now and then
        // while something else keeps the frames coming.
        polledAt_ = ui.now();
        if (m.poll_external()) changed = true;
    }
    if (view_.pictures) {
        thumbs_.set_document(m.project_dir(), m.path(), &m.material_json(), m.content_revision(),
                             host.picturesRevision ? host.picturesRevision() : 0);
        if (thumbs_.update(wanted_)) changed = true;
    }
    if (update_preview(host)) changed = true;
    if (m.revision() != seenRevision_) changed = true;
    return changed;
}

// ---- The build -------------------------------------------------------------------------------------------------------

void MaterialGraphPanel::declare(Ui& ui, const MaterialGraphHost& host) {
    host_ = &host;
    nodes_.clear();
    wanted_.clear();
    editingSeen_ = false;
    model_ = host.model;

    toolui::NodeDesc root;
    root.role = toolui::Role::Group;
    root.name = "editor.graph.title"_k;
    root.layout.grow = 1.0f;
    root.layout.minHeight = 0.0f;
    root.layout.minWidth = 0.0f;
    root.input.shortcutScope = true;
    root.input.keepsKeyboard = true;  // a press on a node, a field or a button leaves the keys on the canvas
    root_ = ui.child_id("graph");
    ui.open("graph", root);
    if (!host.model) {
        note(ui, "none", "editor.graph.no_project"_k);
        ui.close();
        host_ = nullptr;
        return;
    }
    GraphModel& m = *host.model;
    // Opened, closed or replaced by someone else: what was kept of the other one goes.
    if (m.path() != shownPath_) {
        reset_document_state();
        shownPath_ = m.path();
    }
    look_at_files(host);
    ui.edit_target(m.path() + "#" + std::to_string(serial_));
    if (m.is_open() && view_.fitNext) {
        view_.fitNext = false;
        const GraphModel::View& saved = m.saved_view();
        view_.canvas = {};
        if (saved.known && saved.zoom > 0.0f) {
            const double zoom = std::clamp(static_cast<double>(saved.zoom), kGraphMinZoom, kGraphMaxZoom);
            view_.canvas.zoomX = view_.canvas.zoomY = zoom;
            view_.canvas.x = -saved.panX / zoom;
            view_.canvas.y = -saved.panY / zoom;
        } else {
            view_.canvas.request = toolui::CanvasRequest::Fit;
        }
    }

    toolbar(ui, host);
    if (m.is_open()) actions(ui, host);
    banners(ui, host);
    if (m.is_open()) {
        toolui::Layout body;
        body.grow = 1.0f;
        body.minHeight = 0.0f;
        body.minWidth = 0.0f;
        body.align = toolui::Align::Stretch;
        ui.row("body", body);
        canvas(ui, host);
        if (view_.side) side(ui, host);
        ui.close();
        status(ui, host);
        popups(ui, host);
    } else {
        toolui::Layout empty;
        empty.grow = 1.0f;
        empty.paddingX = empty.paddingY = toolui::Space::X16;
        empty.minHeight = 0.0f;
        ui.column("empty", empty);
        track("gr:hint", ui.child_id("hint"));
        note(ui, "hint", "editor.graph.nothing_open"_k, true);
        ui.close();
    }
    questions(ui, host);
    // The field a value was being dragged in went away.
    if (!editing_.empty() && !editingSeen_) finish_edit(host, true);
    ui.close();
    host_ = nullptr;

    // A picture in sight is still to come: look again shortly, and stop asking when it is there.
    if (view_.pictures && m.is_open()) {
        bool waiting = thumbs_.busy();
        for (std::size_t i = 0; !waiting && i < wanted_.size(); ++i) {
            const GraphThumbs::Picture p = thumbs_.picture(wanted_[i]);
            waiting = !p.view && p.why.empty();
        }
        if (waiting) ui.wake_in(kPictureWait);
    }
    if (m.is_open()) {
        const double wait = preview_wait(host);
        if (wait >= 0.0) ui.wake_in(wait);
    }
}

void MaterialGraphPanel::toolbar(Ui& ui, const MaterialGraphHost& host) {
    GraphModel& m = *host.model;
    ui.row("toolbar", bar());
    {
        std::vector<toolui::DropOption> options;
        options.reserve(documents_.size());
        for (const std::string& rel : documents_) {
            toolui::DropOption o;
            o.key = rel;
            o.name = literal_text(rel);
            options.push_back(std::move(o));
        }
        toolui::DropDownProps p;
        p.name = "editor.graph.material"_k;
        p.options = options;
        p.value = m.path();
        p.enabled = !documents_.empty();
        p.reason = "editor.graph.no_materials"_k;
        p.layout.width = 280.0f;
        track("gr:open", ui.child_id("open"));
        const std::string rows = ui.child_id("open.list") + "/rows/";
        for (const std::string& rel : documents_)
            track("gr:file:" + rel, rows + toolui::menus::escaped_key("o:" + rel));
        const toolui::DropDownResult r = toolui::drop_down(ui, "open", p);
        if (r.changed && !r.value.empty() && r.value != m.path()) open(host, r.value, false, false);
    }
    {
        std::vector<toolui::DropOption> kinds(4);
        kinds[0].key = "mesh";
        kinds[0].name = "editor.graph.kind_mesh"_k;
        kinds[0].tooltip = "editor.graph.kind_mesh_tip"_k;
        kinds[1].key = "sprite";
        kinds[1].name = "editor.graph.kind_sprite"_k;
        kinds[1].tooltip = "editor.graph.kind_sprite_tip"_k;
        kinds[2].key = "post";
        kinds[2].name = "editor.graph.kind_post"_k;
        kinds[2].tooltip = "editor.graph.kind_post_tip"_k;
        kinds[3].key = "light";
        kinds[3].name = "editor.graph.kind_light"_k;
        kinds[3].tooltip = "editor.graph.kind_light_tip"_k;
        toolui::DropDownProps p;
        p.name = "editor.graph.new_kind"_k;
        p.options = kinds;
        p.value = view_.newKind;
        p.layout.width = 90.0f;
        track("gr:newkind", ui.child_id("newkind"));
        const std::string rows = ui.child_id("newkind.list") + "/rows/";
        for (const toolui::DropOption& k : kinds)
            track("gr:newkind:" + k.key, rows + toolui::menus::escaped_key("o:" + k.key));
        const toolui::DropDownResult r = toolui::drop_down(ui, "newkind", p);
        if (r.changed) view_.newKind = r.value;
    }
    {
        toolui::ButtonProps p = button_of("editor.graph.new"_k);
        p.tooltip = "editor.graph.new_tip"_k;
        track("gr:new", ui.child_id("new"));
        if (toolui::button(ui, "new", p).clicked) create(host, view_.newKind, false);
    }
    const bool is = m.is_open();
    const Text none = "editor.graph.needs_material"_k;
    {
        toolui::ButtonProps p = button_of("editor.graph.add_node"_k, is, none);
        p.tooltip = "editor.graph.add_node_tip"_k;
        track("gr:add", ui.child_id("add"));
        if (toolui::button(ui, "add", p).clicked) {
            const Rect r = ui.last_rect(canvasId_);
            open_palette(ui, {r.x + r.w * 0.5f, r.y + r.h * 0.25f, 1.0f, 1.0f}, view_centre(), std::nullopt);
        }
    }
    {
        toolui::ButtonProps p =
            button_of("editor.graph.save"_k, can_save(host), is ? Text("editor.graph.nothing_to_save"_k) : none);
        p.tooltip = "editor.graph.save_tip"_k;
        if (const auto s = toolui::parse_shortcut("Mod+S")) p.shortcut = *s;
        track("gr:save", ui.child_id("save"));
        if (toolui::button(ui, "save", p).clicked) save(host, false);
    }
    {
        toolui::ButtonProps p = button_of("editor.graph.fit"_k, is, none);
        p.tooltip = "editor.graph.fit_tip"_k;
        track("gr:fit", ui.child_id("fit"));
        if (toolui::button(ui, "fit", p).clicked) {
            view_.canvas.request = toolui::CanvasRequest::Fit;
            ui.invalidate();
        }
    }
    {
        toolui::ButtonProps p = button_of("editor.graph.pictures"_k, is, none);
        p.style = toolui::ButtonStyle::Toggle;
        p.on = view_.pictures;
        p.tooltip = "editor.graph.pictures_tip"_k;
        track("gr:pictures", ui.child_id("pictures"));
        if (toolui::button(ui, "pictures", p).clicked) {
            view_.pictures = !view_.pictures;
            if (!view_.pictures) thumbs_.clear();
            seenRevision_ = 0;
            ui.invalidate();
        }
    }
    {
        toolui::ButtonProps p = button_of("editor.graph.side_button"_k, is, none);
        p.style = toolui::ButtonStyle::Toggle;
        p.on = view_.side;
        p.tooltip = "editor.graph.side_button_tip"_k;
        track("gr:side", ui.child_id("side"));
        if (toolui::button(ui, "side", p).clicked) {
            view_.side = !view_.side;
            ui.invalidate();
            ui.wake_in(0.0);
        }
    }
    ui.close();
}

void MaterialGraphPanel::actions(Ui& ui, const MaterialGraphHost& host) {
    GraphModel& m = *host.model;
    const bool nodes = !m.selection().empty();
    const Text none = "editor.graph.needs_nodes"_k;
    ui.row("actions", bar());
    const auto act = [&](const char* key, const Text& name, const char* keys, const Text& tip, bool enabled) {
        toolui::ButtonProps p = button_of(name, enabled, none);
        p.tooltip = tip;
        if (keys)
            if (const auto s = toolui::parse_shortcut(keys)) p.shortcut = *s;
        track(std::string("gr:") + key, ui.child_id(key));
        return toolui::button(ui, key, p).clicked;
    };
    if (act("duplicate", "editor.graph.duplicate"_k, "Mod+D", "editor.graph.duplicate_tip"_k, nodes))
        duplicate_selection(host);
    if (act("copy", "editor.graph.copy"_k, "Mod+C", "editor.graph.copy_tip"_k, nodes)) copy_selection(ui, host, false);
    if (act("cut", "editor.graph.cut"_k, "Mod+X", "editor.graph.cut_tip"_k, nodes)) copy_selection(ui, host, true);
    if (act("paste", "editor.graph.paste"_k, "Mod+V", "editor.graph.paste_tip"_k, true)) paste(ui, host, std::nullopt);
    if (act("group", "editor.graph.group"_k, "Mod+G", "editor.graph.group_tip"_k, nodes)) group_selection(host);
    if (act("comment", "editor.graph.comment"_k, nullptr, "editor.graph.comment_tip"_k, m.selection().size() == 1)) {
        const std::string id = *m.selection().begin();
        const Rect r = ui.last_rect(canvasId_);
        if (const auto at = graph_to_window(ui, id, "", false))
            open_text({at->x * ui.scale(), at->y * ui.scale(), 1.0f, 1.0f}, id, m.node_comment(id));
        else
            open_text({r.x + r.w * 0.5f, r.y + r.h * 0.25f, 1.0f, 1.0f}, id, m.node_comment(id));
        ui.invalidate();
    }
    ui.close();
}

void MaterialGraphPanel::banners(Ui& ui, const MaterialGraphHost& host) {
    GraphModel& m = *host.model;
    if (m.is_open() && m.external_conflict()) {
        ui.row("changed", bar());
        note(ui, "text", "editor.graph.changed_banner"_k);
        toolui::ButtonProps p = button_of("editor.graph.reload"_k);
        p.tooltip = "editor.graph.reload_tip"_k;
        p.style = toolui::ButtonStyle::Danger;
        track("gr:reload", ui.child_id("reload"));
        if (toolui::button(ui, "reload", p).clicked) {
            if (m.reload()) {
                document_changed();
                view_.fitNext = false;
            } else if (host.notify) {
                host.notify(toolui::Text("editor.material_graph.say.cannotReadAgain"_k,
                                         Json{{"path", m.path()}, {"error", m.error()}}),
                            1);
            }
        }
        ui.close();
    }
    if (view_.openError.empty()) return;
    ui.row("failed", bar());
    track("gr:error", ui.child_id("text"));
    note(ui, "text", view_.openError, true);
    toolui::ButtonProps start = button_of("editor.graph.start"_k);
    start.tooltip = "editor.graph.start_tip"_k;
    track("gr:start", ui.child_id("start"));
    if (toolui::button(ui, "start", start).clicked) {
        const std::string rel = view_.pendingOpen;
        open(host, rel, true, false);
        ui.invalidate();
    }
    track("gr:dismiss", ui.child_id("dismiss"));
    if (toolui::button(ui, "dismiss", button_of("editor.graph.dismiss"_k)).clicked) {
        view_.openError = {};
        view_.pendingOpen.clear();
        ui.invalidate();
    }
    ui.close();
}

void MaterialGraphPanel::status(Ui& ui, const MaterialGraphHost& host) {
    GraphModel& m = *host.model;
    ui.row("status", bar());
    note(ui, "count", Text("editor.graph.counts"_k, Json{{"nodes", m.node_count()}, {"links", m.link_count()}}));
    if (m.dirty()) note(ui, "unsaved", "editor.graph.unsaved"_k);
    const std::string& state = m.snippet_state();
    toolui::LabelProps p;
    p.dim = true;
    p.text = state == "hand_edited" || state == "unmanaged" ? Text("editor.graph.snippet_hand"_k)
             : state == "unreadable"                        ? Text("editor.graph.snippet_unreadable"_k)
             : state == "in_sync"                           ? Text("editor.graph.snippet_in_sync"_k)
             : state == "draft" ? Text("editor.graph.snippet_draft"_k)
                                : Text("editor.graph.snippet_other"_k, Json{{"state", state}});
    p.tooltip = state == "hand_edited" || state == "unmanaged" ? Text("editor.graph.snippet_hand_tip"_k)
                : state == "unreadable"                        ? literal_text(m.snippet_error())
                : state == "in_sync"                           ? Text("editor.graph.snippet_in_sync_tip"_k)
                                                               : Text{};
    track("gr:snippet", ui.child_id("snippet"));
    toolui::label(ui, "snippet", p);
    const toolui::Text& said = !refused_.empty() ? refused_ : m.status();
    if (!said.empty()) {
        track("gr:message", ui.child_id("message"));
        note(ui, "message", said);
    } else if (m.node_count() <= 1) {
        note(ui, "help", "editor.graph.help"_k);
    }
    ui.close();
}

void MaterialGraphPanel::questions(Ui& ui, const MaterialGraphHost& host) {
    if (question_.kind == MaterialGraphQuestion::Kind::None || !host.model) return;
    GraphModel& m = *host.model;
    const MaterialGraphQuestion asked = question_;
    const auto answer = [](std::string key, Text name) {
        toolui::DialogButton b;
        b.key = std::move(key);
        b.name = std::move(name);
        return b;
    };
    toolui::DialogProps props;
    props.layout.width = 440.0f;
    std::vector<std::pair<const char*, const char*>> names;  // the autotest's name and the button
    const char* key = "";
    if (asked.kind == MaterialGraphQuestion::Kind::ChangedOnDisk) {
        key = "changed-on-disk";
        props.title = "editor.graph.changed_title"_k;
        props.message = Text("editor.graph.changed_text"_k, Json{{"path", m.path()}});
        toolui::DialogButton overwrite = answer("overwrite", "editor.graph.overwrite"_k);
        overwrite.danger = true;
        toolui::DialogButton reload = answer("reload", "editor.graph.reload"_k);
        reload.danger = true;
        toolui::DialogButton cancel = answer("cancel", "editor.graph.cancel"_k);
        cancel.cancel = true;
        props.buttons = {overwrite, reload, cancel};
        names = {
            {"gr:conflict:overwrite", "overwrite"}, {"gr:conflict:reload", "reload"}, {"gr:conflict:cancel", "cancel"}};
    } else if (asked.kind == MaterialGraphQuestion::Kind::Snippet) {
        key = "snippet";
        props.title = "editor.graph.force_title"_k;
        props.message = "editor.graph.force_text"_k;
        toolui::DialogButton overwrite = answer("overwrite", "editor.graph.overwrite"_k);
        overwrite.danger = true;
        toolui::DialogButton cancel = answer("cancel", "editor.graph.cancel"_k);
        cancel.cancel = true;
        props.buttons = {overwrite, cancel};
        names = {{"gr:force", "overwrite"}, {"gr:force:cancel", "cancel"}};
    } else {
        key = "discard";
        props.title = "editor.graph.discard_title"_k;
        props.message = Text("editor.graph.discard_text"_k, Json{{"path", m.path()}, {"next", asked.rel}});
        toolui::DialogButton discard = answer("discard", "editor.graph.discard"_k);
        discard.danger = true;
        toolui::DialogButton keep = answer("keep", "editor.graph.keep"_k);
        keep.cancel = true;
        props.buttons = {discard, keep};
        names = {{"gr:discard", "discard"}, {"gr:discard:keep", "keep"}};
    }
    const std::string id = ui.child_id(key);
    for (const auto& [name, button] : names) track(name, id + "/buttons/" + button);
    const toolui::DialogResult result = toolui::dialog(ui, key, props, [](toolui::DialogResult&) {});
    if (result.chosen.empty()) return;
    question_ = {};
    ui.invalidate();
    wantsCanvas_ = true;
    if (result.chosen == "cancel" || result.chosen == "keep") return;
    if (asked.kind == MaterialGraphQuestion::Kind::ChangedOnDisk) {
        if (result.chosen == "overwrite") {
            save(host, asked.force, true);
        } else if (m.reload()) {
            document_changed();
        } else if (host.notify) {
            host.notify(toolui::Text("editor.material_graph.say.cannotReadAgain"_k,
                                     Json{{"path", m.path()}, {"error", m.error()}}),
                        1);
        }
    } else if (asked.kind == MaterialGraphQuestion::Kind::Snippet) {
        save(host, true, asked.overwriteExternal);
    } else if (asked.create) {
        create(host, asked.newKind, true);
    } else {
        open(host, asked.rel, asked.start, true);
    }
}

}  // namespace fa::editor
