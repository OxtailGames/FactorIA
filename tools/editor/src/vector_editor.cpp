// The Editor's side of the Vector panel: its model and textures, what the panel asks of the editor (VectorHost) and the
// entries of the Undo stack.
#include <algorithm>
#include <filesystem>
#include <set>
#include <system_error>

#include "editor_internal.h"
#include "fa/platform/app.h"
#include "painter_pictures.h"
#include "vector_panel.h"

namespace fa::editor {

using toolui::operator""_k;

struct VectorDock {
    PainterPictures pictures;  // before the panel: it lets go of its textures when it is destroyed
    std::unique_ptr<VectorPanel> panel;
    double filesAt = -100.0;  // files_due
    std::uint64_t filesSeen = 0, revision = 1;
    bool front = false;
    // the documents of the project, of revision `documentsOf` of the Files panel's list
    std::vector<std::string> documents;
    std::uint64_t documentsOf = ~std::uint64_t{0};
};

VectorModel& Editor::vector_ensure_model() {
    if (!vector_) {
        vector_ = std::make_unique<VectorModel>(projectDir_, [this](const std::string& name, const Json& args) {
            CommandResult r = engine_->commands().call(name, args);
            // a preview on text in memory (dryRun) writes nothing; the others change files the Project panel lists
            if (!args.is_object() || !args.value("dryRun", false)) after_command(name, args, r);
            return r;
        });
    }
    return *vector_;
}

VectorDock& Editor::vector_dock() {
    if (vectorDock_) return *vectorDock_;
    vectorDock_ = std::make_shared<VectorDock>();
    VectorDock& d = *vectorDock_;
    d.pictures.retire = [this](std::uint32_t texture, std::uint32_t view) {
        retiredTextures_.push_back({uiFrame_, texture, view});
    };
    d.panel = std::make_unique<VectorPanel>(d.pictures);
    return d;
}

VectorHost Editor::vector_host() {
    VectorHost h;
    h.model = &vector_ensure_model();
    h.editable = play_ == PlayState::Edit;
    h.documents = [this] {
        VectorDock& d = vector_dock();
        if (d.documentsOf != projBrowser_.revision) {
            d.documentsOf = projBrowser_.revision;
            d.documents.clear();
            for (const BrowserFile& f : projBrowser_.listing.files)
                if (f.path.ends_with(".svg")) d.documents.push_back(f.path);
            std::sort(d.documents.begin(), d.documents.end());
        }
        return d.documents;
    };
    h.open = [this](const std::string& rel) { open_vector_document(rel); };
    h.create = [this](const std::string& name, int size) { create_vector_document(name, size); };
    h.exists = [this](const std::string& name) {
        std::error_code ec;
        const std::string path = projectDir_ + "/assets/" + name + ".svg";
        return std::filesystem::exists(std::filesystem::path(std::u8string(path.begin(), path.end())), ec);
    };
    h.notify = [this](const toolui::Text& message, int level) { notify(message, level); };
    h.edited = [this](const VectorEditOutcome& out) { vector_edited(out); };
    h.save = [this] { vector_save(); };
    h.openImage = [this](const std::string& document, const std::string&) { open_image_document(document); };
    h.filesRevision = [this] {
        VectorDock& d = vector_dock();
        if (files_due(d.filesAt, d.filesSeen, 0.33)) ++d.revision;
        return d.revision;
    };
    h.dropper = color_dropper();
    return h;
}

void Editor::declare_vector_panel() {
    VectorDock& d = vector_dock();
    if (shell_->take_keys("vector")) d.panel->focus_canvas();
    d.front = true;
    d.panel->declare(shell_->ui(), vector_host());
}

// Once a frame: what arrived for the panel, and what it was doing when it stops being in front.
void Editor::update_vector_panel() {
    if (!vectorDock_ || !shell_) return;
    VectorDock& d = *vectorDock_;
    if (!shell_->shown("vector")) {
        if (std::exchange(d.front, false)) d.panel->idle(vector_host());
        return;
    }
    toolui::Ui& ui = shell_->ui();
    if (d.panel->update(ui, vector_host())) {
        ui.invalidate();
        wake_in(0.0, "vector");
    }
    if (d.panel->picture_pending()) wake_in(0.03, "vector picture");
}

void Editor::track_vector() {
    if (!at_recording() || !shell_ || !vectorDock_ || shell_->stage() || !shell_->shown("vector")) return;
    for (const auto& [name, node] : vectorDock_->panel->nodes())
        if (shell_->ui().find(node)) at_track_node(name, node);
}

VectorPanel* Editor::vector_panel() { return vectorDock_ ? vectorDock_->panel.get() : nullptr; }

bool Editor::vector_focused() {
    return vectorDock_ && shell_ && shell_->shown("vector") && vectorDock_->panel->focused(shell_->ui());
}

// Where a point of the drawing is on screen, in the autotest's units.
Vec2 Editor::vector_screen_pos(double x, double y) const {
    if (!shell_ || !vectorDock_) return {};
    const Vec2 p = vectorDock_->panel->drawing_to_window(shell_->ui(), x, y);
    return Vec2{p.x * shell_->ui().scale() / dpi_, p.y * shell_->ui().scale() / dpi_};
}

// ---------------------------------------------------------------------------------------------------------- documents
bool Editor::show_vector_document(bool ok, const std::string& what) {
    VectorModel& m = *vector_;
    vector_dock().panel->opened(m, ok);
    showVector_ = true;
    focus_window("Vector");
    if (!ok)
        notify(toolui::Text("editor.vector.say.cannotOpenInTheVector"_k, Json{{"what", what}, {"error", m.error()}}),
               2);
    return ok;
}

bool Editor::open_vector_document(const std::string& rel) {
    if (!engine_) return false;
    return show_vector_document(vector_ensure_model().open(rel), rel);
}

bool Editor::open_vector_layer(const std::string& documentRel, const std::string& layer) {
    if (!engine_) return false;
    return show_vector_document(vector_ensure_model().open_layer(documentRel, layer), "the svg layer");
}

// An empty drawing assets/<name>.svg, `size` units on a side.
bool Editor::create_vector_document(const std::string& name, int size) {
    if (!engine_ || name.empty() || play_ != PlayState::Edit) return false;
    const std::string path = "assets/" + name + ".svg";
    const std::string side = std::to_string(size);
    const std::string text = "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " + side + " " + side +
                             "\" width=\"" + side + "\" height=\"" + side + "\">\n</svg>\n";
    const Json args = Json::object({{"path", path}, {"content", text}});
    const CommandResult r = engine_->commands().call("fs.write", args);
    after_command("fs.write", args, r);
    if (!r.ok) {
        notify(toolui::Text("editor.vector.say.fsWrite"_k, Json{{"error", command_error_text(r.error)}}), 2);
        return false;
    }
    return open_vector_document(path);
}

void Editor::vector_close_document() {
    if (vectorDock_ && vector_) vectorDock_->panel->idle(vector_host());
    if (vector_) vector_->close();
}

// The panel, its pictures and its document: at shutdown, when the project closes, between autotest sections.
void Editor::vector_release_textures() {
    vectorDock_.reset();
    vector_.reset();
}

void Editor::vector_save() {
    if (!vector_ || !vector_->is_open()) return;
    if (play_ != PlayState::Edit) {
        notify("editor.vector.say.stopTheGameBeforeSaving"_k, 1);
        return;
    }
    const VectorEditOutcome out = vector_->save();
    if (!out.ok)
        notify(toolui::literal_text(out.error), 2);
    else
        project_files_changed();
}

void Editor::vector_edited(const VectorEditOutcome& out) {
    if (!out.ok) {
        notify(toolui::literal_text(out.error), 1);
        return;
    }
    if (out.step <= 0 || !vector_) return;
    undo_.push_back(Json::object({{"$vector", Json::object({{"step", out.step}})}}));
    redo_.clear();
    lastEditKey_.clear();
    vector_collect_steps();
}

void Editor::vector_collect_steps() {
    if (!vector_) return;
    std::set<int> keep;
    for (const auto* stack : {&undo_, &redo_})
        for (const Json& e : *stack)
            if (e.is_object() && e.contains("$vector") && e["$vector"].is_object() && e["$vector"].value("step", 0) > 0)
                keep.insert(e["$vector"]["step"].get<int>());
    vector_->retain_steps(keep);
}

void Editor::vector_apply_undo(const Json& entry, bool forward) {
    const int id = entry["$vector"].value("step", 0);
    if (!vector_ || !vector_->step(id)) {
        notify("editor.vector.say.thatVectorEditIsNo"_k, 1);
        return;
    }
    const std::string doc = vector_->step_document(id);
    const std::string layer = vector_->step_layer(id);
    if (!doc.empty() && (doc != vector_->path() || layer != vector_->layer())) {
        if (layer.empty())
            open_vector_document(doc);
        else
            open_vector_layer(doc, layer);
    }
    if (!vector_->apply_step(id, forward)) {
        notify(toolui::Text("editor.vector.say.couldNotTheVectorEdit"_k,
                            Json{{"forward", std::string(forward ? "redo" : "undo")}, {"status", vector_->status()}}),
               2);
        return;
    }
    (forward ? undo_ : redo_).push_back(entry);
    project_files_changed();
}

}  // namespace fa::editor
