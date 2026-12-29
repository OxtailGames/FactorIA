// The Editor's side of the Graph panel: its model, preview and textures, what the panel asks of the editor
// (MaterialGraphHost), the entries of the Undo stack and "Try on scene camera" of a post material.
#include <algorithm>
#include <set>

#include "editor_internal.h"
#include "fa/core/strings.h"
#include "fa/scene/camera_query.h"
#include "fa/scene/postprocess.h"
#include "graph_preview.h"
#include "material_graph_panel.h"
#include "painter_pictures.h"
#include "postfx_custom.h"

namespace fa::editor {

using toolui::operator""_k;

struct GraphDock {
    PainterPictures pictures;  // before the panel: it lets go of its textures when it is destroyed
    std::unique_ptr<GraphPreview> preview;
    std::unique_ptr<MaterialGraphPanel> panel;
    std::string projectDir;   // the project the model, the preview and the lists belong to
    double filesAt = -100.0;  // files_due
    std::uint64_t filesSeen = 0, revision = 1;
    bool front = false;
    // the materials and the models of the project, of revision `listedOf` of the Files panel's list
    std::vector<std::string> materials, models;
    std::uint64_t listedOf = ~std::uint64_t{0};

    void list(const ProjectBrowser& browser) {
        if (listedOf == browser.revision) return;
        listedOf = browser.revision;
        materials.clear();
        models.clear();
        for (const BrowserFile& f : browser.listing.files) {
            const std::string low = to_lower(f.path);
            if (low.ends_with(".material.json")) materials.push_back(f.path);
            if (low.ends_with(".gltf") || low.ends_with(".glb")) models.push_back(f.path);
        }
        std::sort(materials.begin(), materials.end());
        std::sort(models.begin(), models.end());
    }
};

GraphDock& Editor::graph_dock() {
    if (graphDock_ && graphDock_->projectDir != projectDir_) graph_release_textures();  // another project
    if (graphDock_) return *graphDock_;
    graphDock_ = std::make_shared<GraphDock>();
    GraphDock& d = *graphDock_;
    d.projectDir = projectDir_;
    d.pictures.retire = [this](std::uint32_t texture, std::uint32_t view) {
        retiredTextures_.push_back({uiFrame_, texture, view});
    };
    d.preview = std::make_unique<GraphPreview>(projectDir_);
    d.panel = std::make_unique<MaterialGraphPanel>(d.pictures);
    return d;
}

GraphModel& Editor::graph_ensure_model() {
    graph_dock();  // (drops the model of another project)
    if (!graph_) {
        graph_ = std::make_unique<GraphModel>(projectDir_, [this](const std::string& name, const Json& args) {
            CommandResult r = engine_->commands().call(name, args);
            // a preview on text in memory (dryRun) writes nothing; the others change files the Project panel lists
            if (!args.is_object() || !args.value("dryRun", false)) after_command(name, args, r);
            return r;
        });
    }
    return *graph_;
}

MaterialGraphHost Editor::graph_host() {
    MaterialGraphHost h;
    if (!engine_) return h;
    h.model = &graph_ensure_model();
    h.preview = graph_dock().preview.get();
    h.documents = [this] {
        GraphDock& d = graph_dock();
        d.list(projBrowser_);
        return d.materials;
    };
    h.models = [this] {
        GraphDock& d = graph_dock();
        d.list(projBrowser_);
        return d.models;
    };
    h.notify = [this](const toolui::Text& message, int level) { notify(message, level); };
    h.edited = [this](const GraphEditOutcome& out) { graph_edited(out); };
    h.filesChanged = [this] { project_files_changed(); };
    h.filesRevision = [this] {
        GraphDock& d = graph_dock();
        if (files_due(d.filesAt, d.filesSeen, 0.33)) ++d.revision;
        return d.revision + projBrowser_.revision;  // the file on disk, and the list of files
    };
    h.picturesRevision = [this] { return files_revision() + projBrowser_.revision; };
    h.dropper = color_dropper();
    h.renderer = engine_->renderer();
    h.tryOnCamera = [this](const std::string& material) { graph_try_on_camera(material); };
    return h;
}

void Editor::declare_graph_panel() {
    GraphDock& d = graph_dock();
    if (shell_->take_keys("graph")) d.panel->focus_canvas();
    d.front = true;
    d.panel->declare(shell_->ui(), graph_host());
}

// Once a frame, outside the UI build (a capture of the preview commits the GPU frame): what arrived for the panel, and
// what it was doing when it stops being in front.
void Editor::update_graph_panel() {
    if (!graphDock_ || !shell_) return;
    GraphDock& d = *graphDock_;
    if (!shell_->shown("graph")) {
        if (std::exchange(d.front, false)) d.panel->idle(graph_host());
        return;
    }
    // the list of materials and models is read with the Files panel closed too
    if (!projBrowser_.scanned || projBrowser_.stale) projBrowser_.wanted = true;
    toolui::Ui& ui = shell_->ui();
    if (d.panel->update(ui, graph_host())) {
        ui.invalidate();
        wake_in(0.0, "graph");
    }
}

void Editor::track_graph() {
    if (!at_recording() || !shell_ || !graphDock_ || shell_->stage() || !shell_->shown("graph")) return;
    for (const auto& [name, node] : graphDock_->panel->nodes())
        if (shell_->ui().find(node)) at_track_node(name, node);
}

MaterialGraphPanel* Editor::graph_panel() { return graphDock_ ? graphDock_->panel.get() : nullptr; }

GraphPreview* Editor::graph_preview() { return graphDock_ ? graphDock_->preview.get() : nullptr; }

bool Editor::graph_focused() {
    return graphDock_ && shell_ && shell_->shown("graph") && graphDock_->panel->focused(shell_->ui());
}

bool Editor::graph_preview_busy() const {
    return graphDock_ && shell_ && shell_->shown("graph") && graph_ && graph_->is_open() && graphDock_->preview->busy();
}

// Where a socket of a node (no port: the middle of its title) is on screen, in the autotest's units.
Vec2 Editor::graph_node_screen(const std::string& node, const std::string& port, bool output) const {
    if (!shell_ || !graphDock_) return {};
    const std::optional<Vec2> p = graphDock_->panel->graph_to_window(shell_->ui(), node, port, output);
    if (!p) return {};
    return Vec2{p->x * shell_->ui().scale() / dpi_, p->y * shell_->ui().scale() / dpi_};
}

// ---------------------------------------------------------------------------------------------------------- documents
bool Editor::open_graph_document(const std::string& rel, bool startGraph, bool discard) {
    if (!engine_) return false;
    const MaterialGraphHost host = graph_host();
    showGraph_ = true;
    focus_window("Graph");
    return graph_dock().panel->open(host, rel, startGraph, discard);
}

void Editor::graph_close_document() {
    if (graphDock_ && graph_) graphDock_->panel->close(graph_host());
    if (graphDock_) graphDock_->preview->clear();
    if (graph_) graph_->close();
}

// The panel, its preview, its pictures and its document: at shutdown, when the project closes, between autotest
// sections. The preview waits at most two seconds for a compile in flight.
void Editor::graph_release_textures() {
    graphDock_.reset();
    graph_.reset();
}

void Editor::graph_save() {
    if (!graphDock_ || !graph_ || !graph_->is_open()) return;
    graphDock_->panel->save(graph_host(), false);
}

// ---------------------------------------------------------------------------------------------------------------- undo
void Editor::graph_edited(const GraphEditOutcome& out) {
    if (!out.ok) {
        notify(toolui::literal_text(out.error), 1);
        return;
    }
    if (out.step <= 0 || !graph_) return;
    undo_.push_back(Json::object({{"$graph", Json::object({{"step", out.step}})}}));
    redo_.clear();
    lastEditKey_.clear();
    graph_collect_steps();
}

void Editor::graph_collect_steps() {
    if (!graph_) return;
    std::set<int> keep;
    for (const auto* stack : {&undo_, &redo_})
        for (const Json& e : *stack)
            if (e.is_object() && e.contains("$graph") && e["$graph"].is_object() && e["$graph"].value("step", 0) > 0)
                keep.insert(e["$graph"]["step"].get<int>());
    graph_->retain_steps(keep);
}

void Editor::graph_apply_undo(const Json& entry, bool forward) {
    const int id = entry["$graph"].value("step", 0);
    if (!graph_ || !graph_->step(id)) {
        notify("editor.material_graph.say.thatGraphEditIsNo"_k, 1);
        return;
    }
    const std::string doc = graph_->step_document(id);
    if (!doc.empty() && doc != graph_->path()) open_graph_document(doc, false, true);
    MaterialGraphPanel& panel = *graph_dock().panel;
    panel.idle(graph_host());  // a gesture half way is given up before the document changes under it
    if (!graph_->apply_step(id, forward)) {
        notify(toolui::Text("editor.material_graph.say.couldNotTheGraphEdit"_k,
                            Json{{"forward", std::string(forward ? "redo" : "undo")}, {"status", graph_->status()}}),
               2);
        return;
    }
    (forward ? undo_ : redo_).push_back(entry);
    panel.document_changed();
    showGraph_ = true;
}

// ---------------------------------------------------------------------------------------------------- try on a camera
bool Editor::graph_try_on_camera(const std::string& material) {
    World& w = world();
    const std::vector<Entity> cameras = rendering_cameras(w);
    if (cameras.empty()) {
        notify("editor.material_graph.say.theSceneHasNoActive"_k, 1);
        return false;
    }
    const Entity camera = cameras.front();
    Json list = Json::array();
    const PostProcess* own = w.get<PostProcess>(camera);
    if (own && own->customPasses.is_array()) list = own->customPasses;
    for (const Json& e : list)
        if (e.is_object() && e.value("material", std::string()) == material) {
            notify(toolui::Text("editor.material_graph.say.theCameraAlreadyRuns"_k,
                                Json{{"camera", w.id_of(camera)}, {"material", material}}),
                   0);
            return false;
        }
    std::string err;
    const CommandResult r =
        edit_command("graph:try:" + std::to_string(uiFrame_), "postprocess.set",
                     Json::object({{"id", w.id_of(camera)},
                                   {"fields", Json::object({{"customPasses", custom_pass_add(list, material)}})}}),
                     &err);
    if (!r.ok) {
        notify(toolui::Text("editor.material_graph.say.cannotAddToTheCamera"_k,
                            Json{{"material", material}, {"err", err}}),
               1);
        return false;
    }
    std::string msg =
        "Added " + material + " to the PostProcess of camera '" + w.id_of(camera) + "' (Edit > Undo takes it off).";
    const PostProcess* now = w.get<PostProcess>(camera);
    const bool off = now && !now->enabled;
    // Not drawn while the component is off: nothing changes in the Scene view until it is on.
    if (off)
        msg =
            "Added " + material + " to the PostProcess of camera '" + w.id_of(camera) +
            "', but that PostProcess is disabled, so nothing shows yet: turn on its Enabled checkbox in the Inspector.";
    // In Play the world is the running copy: the change is lost when Play stops.
    if (play_state() != PlayState::Edit) msg += " The game is running: the change is lost when you stop it.";
    notify(toolui::literal_text(msg), off ? 1 : 0);
    return true;
}

}  // namespace fa::editor
