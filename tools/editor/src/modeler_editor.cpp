// The Editor's side of the Model panel (modeler_panel.cpp): the textures its pictures go through, the files it
// offers, what it asks of the editor (ModelPanelHost), the commands that run aside (tree.create, model.variants and
// model.compare_reference in a child factoria; model.check and model.bake on a thread) and the entries of the Undo
// stack.
#include <algorithm>
#include <format>
#include <fstream>
#include <iterator>
#include <set>

#include "background_job.h"
#include "editor_internal.h"
#include "fa/core/image.h"
#include "fa/core/strings.h"
#include "inspector_model.h"
#include "model_paint_tool.h"
#include "modeler_before_after.h"
#include "modeler_jobs.h"
#include "inspector_drawers.h"
#include "modeler_panel.h"
#include "painter_pictures.h"

namespace fa::editor {

using toolui::operator""_k;

namespace stdfs = std::filesystem;

namespace {

// Safety nets far above a normal run.
constexpr double kTreeTimeoutSeconds = 1800;      // a bake and, with an impostor, twelve views
constexpr double kVariantsTimeoutSeconds = 1800;  // 24 previews take seconds
constexpr double kCompareTimeoutSeconds = 300;    // a few seconds

struct DifferencePicture {
    std::shared_ptr<const Image> image;
    std::string error;  // why there is no picture
};

// The temporary picture model.compare_reference wrote, read and removed.
DifferencePicture read_difference(const Json& image, const ImportLimits& limits) {
    DifferencePicture out;
    if (!image.is_object() || !image.contains("path") || !image["path"].is_string()) {
        out.error = "The command returned no difference picture; the numbers are shown without it.";
        return out;
    }
    // UTF-8 text: the child wrote it with path_to_utf8
    const stdfs::path file = fs::path_from_utf8(image["path"].get<std::string>());
    std::vector<std::uint8_t> bytes;
    {
        std::ifstream in(file, std::ios::binary);
        bytes.assign(std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>());
    }
    if (image.value("temporary", false)) {
        std::error_code ec;
        stdfs::remove(file, ec);
    }
    auto decoded = decode_image(bytes.data(), bytes.size(), limits, "the difference picture");
    if (!decoded.ok() || decoded->empty()) {
        out.error = "Cannot read the difference picture (" +
                    (decoded.ok() ? std::string("it is empty") : decoded.error().message) +
                    "); the numbers are shown without it.";
        return out;
    }
    out.image = std::make_shared<const Image>(std::move(*decoded));
    return out;
}

std::string failure(const ChildCommandOutcome& done) {
    return done.error + (done.hint.empty() ? std::string() : " " + done.hint);
}

}  // namespace

struct ModelerDock {
    PainterPictures pictures;  // before the panel: it lets go of its textures when it is destroyed
    std::unique_ptr<ModelPanel> panel;
    std::unique_ptr<ModelPanel> brush;  // the brush's controls in the Inspector (the Model paint section)
    std::string projectDir;
    bool front = false;
    // what the panel offers, of revision `listedOf` of the Files panel's list
    ModelFileLists files;
    std::uint64_t listedOf = ~std::uint64_t{0};
    // model.check or model.bake on its thread, and the document it was started for
    FileCommandJob command;
    std::string commandName, commandDoc;
    std::uint64_t commandRev = 0;
    BackgroundJob<DifferencePicture> difference;

    void list(const ProjectBrowser& browser) {
        if (listedOf == browser.revision) return;
        listedOf = browser.revision;
        ++files.revision;
        files.documents.clear();
        files.pictures.clear();
        files.models.clear();
        for (const BrowserFile& f : browser.listing.files) {
            if (asset_file_matches("texture", f.path)) files.pictures.push_back(f.path);
            if (!f.path.starts_with("assets/")) continue;
            const std::string low = to_lower(f.path);
            const bool document = low.ends_with(".model.json");
            if (document) files.documents.push_back(f.path);
            if (document || low.ends_with(".gltf") || low.ends_with(".glb")) files.models.push_back(f.path);
        }
        std::sort(files.documents.begin(), files.documents.end());
        std::sort(files.pictures.begin(), files.pictures.end());
        std::sort(files.models.begin(), files.models.end());
    }
};

// ---------------------------------------------------------------------------------------------------------- the panel --
ModelerModel& Editor::modeler_ensure_model() {
    if (!modeler_.model) {
        modeler_.model = std::make_unique<ModelerModel>(projectDir_, [this](const std::string& name, const Json& args) {
            CommandResult r = engine_->commands().call(name, args);
            if (!args.is_object() || !args.value("dryRun", false)) after_command(name, args, r);
            return r;
        });
        if (autotest_) {
            // the autotest evaluates inline: what it waits for is state, not a worker thread
            modeler_.model->set_async(false);
            modeler_.model->set_debounce_ticks(1);
        }
    }
    return *modeler_.model;
}

ModelerCompare& Editor::modeler_ensure_pair() {
    if (!modeler_.pair) {
        modeler_.pair = std::make_unique<ModelerCompare>(projectDir_);
        if (autotest_) modeler_.pair->set_async(false);
    }
    return *modeler_.pair;
}

ModelerDock& Editor::modeler_dock() {
    if (modelerDock_ && modelerDock_->projectDir != projectDir_) modeler_release();  // another project
    if (modelerDock_) return *modelerDock_;
    modelerDock_ = std::make_shared<ModelerDock>();
    ModelerDock& d = *modelerDock_;
    d.projectDir = projectDir_;
    d.pictures.retire = [this](std::uint32_t texture, std::uint32_t view) {
        retiredTextures_.push_back({uiFrame_, texture, view});
    };
    d.panel = std::make_unique<ModelPanel>(modeler_, d.pictures);
    if (autotest_) d.panel->set_threaded(false);
    return d;
}

ModelPanelHost Editor::modeler_host() {
    ModelPanelHost h;
    h.model = &modeler_ensure_model();
    h.paint = [this]() -> ModelPaintTool& { return model_paint_tool(); };
    h.pair = [this]() -> ModelerCompare& { return modeler_ensure_pair(); };
    h.files = [this]() -> const ModelFileLists& {
        ModelerDock& d = modeler_dock();
        d.list(projBrowser_);
        return d.files;
    };
    h.notify = [this](const toolui::Text& message, int level) { notify(message, level); };
    h.edited = [this](const ModelerEditOutcome& out) { modeler_edited(out); };
    h.painted = [this](const ModelPaintOutcome& out) { model_paint_outcome(out); };
    h.open = [this](const std::string& rel) { open_model_document(rel); };
    h.save = [this] { modeler_save(); };
    h.check = [this] { modeler_check(); };
    h.commandBusy = [this] { return modeler_command_busy(); };
    h.baking = [this] { return modeler_baking(); };
    modeler_.hashPanes = autotest_;
    h.tick = [this] { modeler_tick(); };
    h.editing = [this] { return play_ == PlayState::Edit; };
    h.startTree = [this] { modeler_start_tree(); };
    h.cancelTree = [this] { modelerTreeJob_.cancel(); };
    h.startVariants = [this](const std::vector<std::string>& vary) { modeler_start_variants(vary); };
    h.cancelVariants = [this] { modelerVariantsJob_.cancel(); };
    h.startCompare = [this] { modeler_start_compare(); };
    h.cancelCompare = [this] {
        modelerCompareJob_.cancel();
        if (modelerDock_ && modelerDock_->difference.valid()) {  // only its picture was left to read
            modeler_cancel_compare();
            modeler_.compareMessage = "Cancelled: nothing was measured.";
            ++modeler_.compareCount;
        }
    };
    h.treeSeconds = [this] { return modelerTreeJob_.elapsed_seconds(); };
    h.variantsSeconds = [this] { return modelerVariantsJob_.elapsed_seconds(); };
    h.compareSeconds = [this] { return modelerCompareJob_.elapsed_seconds(); };
    h.dropper = color_dropper();
    return h;
}

// Once a frame while the panel is in front: what arrived from the workers, and the file on disk.
void Editor::modeler_tick() {
    ModelerUi& u = modeler_;
    if (!u.model) return;
    ModelerModel& m = *u.model;
    if (m.is_open()) m.tick();
    model_paint_tick(m);
    if (u.pair) u.pair->tick();
    if (m.is_open() && !m.has_live() && !u.dragging && files_due(u.lastPoll, u.seen, 0.33) && m.poll_external())
        m.set_status("The file changed on disk and was read again.");
}

void Editor::declare_modeler_panel() {
    if (!engine_) return;
    ModelerDock& d = modeler_dock();
    if (shell_->take_keys("modeler")) d.panel->focus_canvas();
    d.front = true;
    d.panel->declare(shell_->ui(), modeler_host());
}

void Editor::declare_scene_brush(toolui::Ui& ui, const std::string& document, InspectorHost& inspector) {
    ModelerDock& d = modeler_dock();
    if (!d.brush) d.brush = std::make_unique<ModelPanel>(modeler_, d.pictures, false);  // no picture of its own
    if (!projBrowser_.scanned || projBrowser_.stale) projBrowser_.wanted = true;        // (the stencil's list)
    ModelPanelHost h;
    h.paint = [this]() -> ModelPaintTool& { return model_paint_tool(); };
    h.files = [this]() -> const ModelFileLists& {
        ModelerDock& dock = modeler_dock();
        dock.list(projBrowser_);
        return dock.files;
    };
    h.painted = [this](const ModelPaintOutcome& out) { model_paint_outcome(out); };
    h.editing = [this] { return play_ == PlayState::Edit; };
    h.baking = [this] { return modeler_baking(); };
    h.dropper = color_dropper();
    d.brush->declare_paint(ui, h, document);
    for (const auto& [name, node] : d.brush->nodes()) inspector.named(name, node, true);
}

void Editor::update_modeler_panel() {
    if (!modelerDock_ || !shell_) return;
    ModelerDock& d = *modelerDock_;
    ModelerUi& u = modeler_;
    // Closed: the two models of a comparison are forgotten (their meshes can be large) and a load in flight is dropped.
    if (!showModeler_ && u.pair && u.pair->state() != ModelerCompare::State::Empty) u.pair->close();
    if (!shell_->shown("modeler")) {
        if (std::exchange(d.front, false)) d.panel->idle(modeler_host());
        // A stroke already let go is still written while another tab is in front.
        if (u.model && u.paint && (u.paint->pending() || u.paint->writing())) {
            model_paint_tick(*u.model);
            wake_in(0.03, "model paint");
        }
        return;
    }
    if (!projBrowser_.scanned || projBrowser_.stale) projBrowser_.wanted = true;
    toolui::Ui& ui = shell_->ui();
    if (d.panel->update(ui, modeler_host())) {
        ui.invalidate();
        wake_in(0.0, "model");
    }
}

void Editor::track_modeler() {
    if (!at_recording() || !shell_ || !modelerDock_ || shell_->stage() || !shell_->shown("modeler")) return;
    for (const auto& [name, node] : modelerDock_->panel->nodes())
        if (shell_->ui().find(node)) at_track_node(name, node);
}

bool Editor::modeler_drawing() const { return modelerDock_ && modelerDock_->panel->drawing(); }

Vec2 Editor::modeler_screen_pos(float fx, float fy) const {
    const Rect& r = modeler_.viewRect;
    return Vec2{(r.x + fx * r.w) / dpi_, (r.y + fy * r.h) / dpi_};
}

// ----------------------------------------------------------------------------------------------------------- document --
bool Editor::open_model_document(const std::string& rel) {
    if (!engine_) return false;
    ModelerModel& m = modeler_ensure_model();
    ModelerUi& u = modeler_;
    u.selected.clear();
    u.highlight.clear();
    u.check = Json();
    u.checkError.clear();
    u.checkRev = ~0ULL;
    u.showPair = false;
    const bool ok = m.open(rel);
    u.openError = ok ? std::string() : m.error();
    if (modelerDock_) modelerDock_->panel->document_changed(modeler_host());
    showModeler_ = true;
    focus_window("Model");
    if (!ok)
        notify(toolui::Text("editor.modeler.say.cannotOpenInTheModel"_k, Json{{"rel", rel}, {"error", m.error()}}), 2);
    return ok;
}

void Editor::modeler_close_document() {
    if (modeler_.model) modeler_.model->close();
    modeler_.selected.clear();
    modeler_.highlight.clear();
}

// The project is closing: nothing of it stays. A check or a bake in flight is waited for, so it is never half done.
void Editor::modeler_release() {
    modeler_cancel_variants();  // the child factoria of a Variants run is killed
    modeler_cancel_tree();      // ...and the one of a New tree run
    modeler_cancel_compare();   // ...and the one of a comparison with a reference
    modelerDock_.reset();       // (its textures go to retiredTextures_)
    ModelerUi& u = modeler_;
    u.compareChoice.clear();  // the picks are the old project's pictures
    u.pair.reset();           // (its load is waited for here)
    u.pickBefore.clear();     // the two paths named files of the old project
    u.pickAfter.clear();
    u.showPair = false;
    u.hasPicture = false;
    u.paint.reset();  // (the paint tool's worker is joined here)
    u.painting = false;
    u.outline = {};
    u.model.reset();  // (its evaluation worker is joined here)
}

// --------------------------------------------------------------------------------------------------------- check, save --
bool Editor::modeler_command_busy() const {
    return (modelerDock_ && modelerDock_->command.running()) || (modeler_.paint && modeler_.paint->writing());
}

bool Editor::modeler_baking() const {
    return modelerDock_ && modelerDock_->command.running() && modelerDock_->commandName == "model.bake";
}

void Editor::modeler_run_command(const std::string& name, const Json& args) {
    ModelerDock& d = modeler_dock();
    d.commandName = name;
    d.commandDoc = modeler_.model->path();
    d.commandRev = modeler_.model->doc_revision();
    // Files are read through the VFS: off the UI thread only while the VFS is already on this project.
    const bool inline_ = autotest_ || fs::project_root() != fs::path_from_utf8(projectDir_);
    d.command.start(projectDir_, name, args, inline_);
    wake_in(0.0, "model command");
}

void Editor::modeler_poll_command() {
    if (!modelerDock_ || !modelerDock_->command.running()) return;
    ModelerDock& d = *modelerDock_;
    const std::optional<FileCommandDone> done = d.command.take();
    if (!done) return;
    after_command(done->name, done->args, done->result);
    ModelerModel* m = modeler_.model.get();
    const bool same = m && m->is_open() && m->path() == d.commandDoc;
    if (done->name == "model.check") {
        if (same) {
            modeler_.check = m->checked(done->result);
            modeler_.checkError = m->check_error();
            modeler_.checkRev = d.commandRev;
        }
    } else {
        if (done->result.ok) project_files_changed();
        if (same) {
            const ModelerEditOutcome out = m->saved(done->result);
            if (!out.ok)
                notify(toolui::literal_text(out.error), 2);
            else if (m->doc_revision() != d.commandRev)
                notify("editor.modeler.say.theModelChangedWhileIt"_k, 1);
        } else if (!done->result.ok) {
            notify(toolui::Text("editor.modeler.say.saveOfFailed"_k,
                                Json{{"commandDoc", d.commandDoc},
                                     {"value", done->result.error.value("message", std::string())}}),
                   2);
        }
    }
    if (shell_) shell_->ui().invalidate();
}

void Editor::modeler_check() {
    if (!modeler_.model || modeler_command_busy()) return;
    const std::optional<Json> args = modeler_.model->check_args();
    if (args)
        modeler_run_command("model.check", *args);
    else
        modeler_.checkError = modeler_.model->check_error();
}

void Editor::modeler_save() {
    ModelerUi& u = modeler_;
    if (!u.model || !u.model->is_open() || !u.model->valid()) return;
    if (play_ != PlayState::Edit) {
        notify("editor.modeler.say.stopTheGameBeforeBaking"_k, 1);
        return;
    }
    if (modeler_command_busy()) {
        notify("editor.modeler.say.theModelIsStillBeing"_k, 1);
        return;
    }
    u.model->set_overwrite_on_save(u.overwriteBaked);
    if (const std::optional<Json> args = u.model->save_args())
        modeler_run_command("model.bake", *args);
    else
        notify(toolui::literal_text(u.model->status()), 2);
}

// --------------------------------------------------------------------------------------------------------------- undo --
void Editor::modeler_edited(const ModelerEditOutcome& out) {
    ModelerUi& u = modeler_;
    if (!out.ok) {
        notify(toolui::literal_text(out.error), 1);
        return;
    }
    if (out.step <= 0 || !u.model) return;
    undo_.push_back(Json::object({{"$modeler", Json::object({{"step", out.step}})}}));
    redo_.clear();
    lastEditKey_.clear();
    modeler_collect_steps();
}

void Editor::modeler_collect_steps() {
    if (!modeler_.model) return;
    std::set<int> keep;
    for (const auto* stack : {&undo_, &redo_})
        for (const Json& e : *stack)
            if (e.is_object() && e.contains("$modeler") && e["$modeler"].is_object() &&
                e["$modeler"].value("step", 0) > 0)
                keep.insert(e["$modeler"]["step"].get<int>());
    modeler_.model->retain_steps(keep);
}

void Editor::modeler_apply_undo(const Json& entry, bool forward) {
    ModelerUi& u = modeler_;
    const int id = entry["$modeler"].value("step", 0);
    if (!u.model || !u.model->step(id)) {
        notify("editor.modeler.say.thatModelEditIsNo"_k, 1);
        return;
    }
    const std::string doc = u.model->step_document(id);
    if (!doc.empty() && doc != u.model->path()) open_model_document(doc);
    if (!u.model->apply_step(id, forward)) {
        notify(toolui::Text("editor.modeler.say.couldNotTheModelEdit"_k,
                            Json{{"forward", std::string(forward ? "redo" : "undo")}, {"status", u.model->status()}}),
               2);
        return;
    }
    // The node picked may not exist any more.
    if (!u.selected.empty() && !u.model->node(u.selected)) u.selected.clear();
    if (modelerDock_) modelerDock_->panel->document_changed(modeler_host());
    (forward ? undo_ : redo_).push_back(entry);
    project_files_changed();
}

// ----------------------------------------------------------------------------------------------------------- New tree --
void Editor::modeler_start_tree() {
    ModelerUi& u = modeler_;
    if (!engine_ || u.treeRunning || play_ != PlayState::Edit) return;
    ModelerTreeRequest req;
    const std::vector<std::string>& presets = modeler_tree_presets();
    req.preset = presets[static_cast<std::size_t>(std::clamp(u.treePreset, 0, static_cast<int>(presets.size()) - 1))];
    req.seed = u.treeSeed;
    req.height = static_cast<double>(u.treeHeight);
    req.impostor = u.treeImpostor;
    u.treeDoc = modeler_free_tree_path(projectDir_, req.preset);
    u.treeProject = projectDir_;
    u.treeOpenAtStart = u.model && u.model->is_open() ? u.model->path() : std::string();
    u.treeBad = false;
    u.treeMessage.clear();
    if (modelerTreeJob_.start(fs::path_from_utf8(projectDir_), "tree.create", modeler_tree_args(u.treeDoc, req),
                              kTreeTimeoutSeconds))
        u.treeRunning = true;
    else {
        u.treeBad = true;
        u.treeMessage = "tree.create could not start: another command of this panel is still running.";
    }
}

void Editor::modeler_cancel_tree() {
    modelerTreeJob_.cancel();
    modelerTreeJob_.wait();
    (void)modelerTreeJob_.take_result();
    modeler_.treeRunning = false;
    modeler_.treeMessage.clear();
}

void Editor::modeler_poll_tree() {
    ModelerUi& u = modeler_;
    if (!u.treeRunning) return;
    std::optional<ChildCommandOutcome> done = modelerTreeJob_.take_result();
    if (!done) return;
    u.treeRunning = false;
    ++u.treeCount;
    project_files_changed();  // the document, textures and baked files are new (a cancelled run may have written some)
    if (done->cancelled) {
        u.treeBad = false;
        u.treeMessage = "Cancelled: tree.create may have written some files of " + u.treeDoc + ".";
        return;
    }
    if (!done->ok) {
        u.treeBad = true;
        u.treeMessage = "Could not make the tree: " + failure(*done);
        return;
    }
    // The result belongs to the project it ran for: nothing here opens a document of another one.
    const std::string doc =
        done->value.is_object() && done->value.contains("document") && done->value["document"].is_string()
            ? done->value["document"].get<std::string>()
            : u.treeDoc;
    if (u.treeProject != projectDir_) return;
    u.treeBad = false;
    u.treeMessage = "Made " + doc + " (seed " +
                    std::to_string(done->value.is_object() ? done->value.value("seed", 0) : 0) +
                    "): its knobs are the sliders on the right. Save bakes it again after you change them.";
    if (done->value.is_object() && done->value.contains("warnings") && done->value["warnings"].is_array() &&
        !done->value["warnings"].empty() && done->value["warnings"][0].is_string())
        u.treeMessage += " " + done->value["warnings"][0].get<std::string>();
    // The run takes seconds: the new document takes the panel only if the panel is still where Create was pressed
    // (shown, with the same document open); otherwise it must not steal the focus or replace what is being edited.
    const std::string openNow = u.model && u.model->is_open() ? u.model->path() : std::string();
    if (!showModeler_ || openNow != u.treeOpenAtStart) {
        u.treeMessage = "Made " + doc + ": open it from the Model panel's list.";
        notify(toolui::literal_text(u.treeMessage), 0);
        return;
    }
    if (!open_model_document(doc)) {
        u.treeBad = true;
        u.treeMessage = "The tree was made (" + doc + ") but the panel could not open it: " + u.openError;
    }
}

// ----------------------------------------------------------------------------------------------------------- variants --
void Editor::modeler_start_variants(const std::vector<std::string>& vary) {
    ModelerUi& u = modeler_;
    if (!engine_ || !u.model || modelerVariantsJob_.running() || u.variantsStage != 0) return;
    const ModelerModel& m = *u.model;
    if (!m.is_open() || !m.valid()) return;
    const Json args = m.variants_args(u.variantsCount, static_cast<std::uint64_t>(std::max(u.variantsSeed, 0)), vary,
                                      u.variantsOverwrite);
    u.variantsDoc = m.path();
    u.variantsLabel = std::format("Variants of {} (seed {})", m.title(), u.variantsSeed);
    u.variantsBad = false;
    u.variantsMessage = std::format("Drawing {} variants of {}... they open in the AI Assistant when they are done.",
                                    u.variantsCount, m.title());
    u.variantsStage = 1;
    modelerVariantsJob_.start(fs::path_from_utf8(projectDir_), "model.variants", args, kVariantsTimeoutSeconds);
}

void Editor::modeler_cancel_variants() {
    modelerVariantsJob_.cancel();
    modelerVariantsJob_.wait();
    (void)modelerVariantsJob_.take_result();
    modeler_.variantsStage = 0;
    modeler_.variantsMessage.clear();
}

void Editor::modeler_poll_variants() {
    ModelerUi& u = modeler_;
    if (u.variantsStage == 0) return;
    std::optional<ChildCommandOutcome> done = modelerVariantsJob_.take_result();
    if (!done) return;
    const auto fail_with = [&](const std::string& what) {
        u.variantsStage = 0;
        u.variantsBad = true;
        u.variantsMessage = what;
    };
    if (done->cancelled) {
        u.variantsMessage = u.variantsStage == 1
                                ? "Cancelled: no sheet was made (model.variants may have written some documents)."
                                : "Cancelled: the variant documents are written, but no sheet was made.";
        u.variantsStage = 0;
        u.variantsBad = false;
        project_files_changed();
        return;
    }
    if (!done->ok) {
        fail_with((u.variantsStage == 1 ? "Could not draw the variants: " : "Could not make the sheet: ") +
                  failure(*done));
        return;
    }
    if (u.variantsStage == 1) {
        project_files_changed();  // the variant documents and their previews are new files
        const Json items = done->value.contains("reviewSheet") && done->value["reviewSheet"].is_object()
                               ? done->value["reviewSheet"].value("items", Json::array())
                               : Json::array();
        if (!items.is_array() || items.empty()) {
            std::string why = "No variant could be drawn.";
            if (done->value.contains("warnings") && done->value["warnings"].is_array() &&
                !done->value["warnings"].empty() && done->value["warnings"][0].is_string())
                why += " " + done->value["warnings"][0].get<std::string>();
            fail_with(why);
            return;
        }
        u.variantsMessage = std::format("Made {} variant documents. Making the sheet...", items.size());
        u.variantsStage = 2;
        if (!modelerVariantsJob_.start(fs::path_from_utf8(projectDir_), "review.sheet",
                                       Json::object({{"label", u.variantsLabel}, {"items", items}}),
                                       kVariantsTimeoutSeconds))
            fail_with("The variant documents are written, but the sheet could not start (another command was still "
                      "running).");
        return;
    }
    // stage 2: the sheet exists
    u.variantsStage = 0;
    const auto s = done->value.find("sheet");
    const std::string id = s != done->value.end() && s->is_string() ? s->get<std::string>() : std::string();
    u.variantsBad = false;
    u.variantsMessage =
        id.empty() ? "The sheet was made."
                   : "Made " + id +
                         ": pick the variant you like in the AI Assistant (1-9 or the arrows, then Enter). The "
                         "pick bakes it and, unless you keep the other files, moves the other variant documents to "
                         "the review drop folder.";
    project_files_changed();
    if (!id.empty()) open_review(id);
}

// ------------------------------------------------------------------------------------------------ compare a reference --
void Editor::modeler_start_compare() {
    ModelerUi& u = modeler_;
    if (!engine_ || !u.model || u.compareRunning || modelerCompareJob_.running()) return;
    const ModelerModel& m = *u.model;
    if (!m.is_open() || !m.valid()) return;
    const ModelerUi::CompareChoice& choice = u.compareChoice[m.path()];
    if (choice.image.empty()) return;
    u.compareDoc = m.path();
    u.compareImage = choice.image;
    u.compareView = kModelCompareViews[std::clamp(choice.view, 0, kModelCompareViewCount - 1)];
    u.compareRev = m.doc_revision();
    u.compareResult = Json();
    u.compareBad = false;
    u.compareMessage = "Comparing " + u.compareDoc + " with " + u.compareImage + "...";
    u.compareRunning = true;
    const Json args = Json::object({{"path", u.compareDoc}, {"image", u.compareImage}, {"view", u.compareView}});
    if (!modelerCompareJob_.start(fs::path_from_utf8(projectDir_), "model.compare_reference", args,
                                  kCompareTimeoutSeconds)) {
        u.compareRunning = false;
        u.compareBad = true;
        u.compareMessage = "The comparison could not start (another command was still running).";
        ++u.compareCount;
    }
}

void Editor::modeler_cancel_compare() {
    modelerCompareJob_.cancel();
    modelerCompareJob_.wait();
    (void)modelerCompareJob_.take_result();
    if (modelerDock_) modelerDock_->difference.cancel();
    ModelerUi& u = modeler_;
    u.compareRunning = false;
    u.compareMessage.clear();
    u.compareResult = Json();
}

void Editor::modeler_poll_compare() {
    ModelerUi& u = modeler_;
    if (!u.compareRunning) return;
    ModelerDock& d = modeler_dock();
    if (d.difference.valid()) {  // the numbers are here: the picture was being read
        if (!d.difference.ready()) return;
        const DifferencePicture picture = d.difference.take();
        u.compareRunning = false;
        ++u.compareCount;
        u.compareBad = !picture.error.empty();
        u.compareMessage = picture.error;
        u.compareDiff = picture.image;
        ++u.compareDiffSerial;
        return;
    }
    std::optional<ChildCommandOutcome> done = modelerCompareJob_.take_result();
    if (!done) return;
    if (done->cancelled || !done->ok) {
        // A killed child may have left its temporary picture in .factoria/screenshots: the outcome carries no name,
        // and prune_screenshots removes it when a project opens (screenshot_files.h).
        u.compareRunning = false;
        ++u.compareCount;
        u.compareBad = !done->cancelled;
        u.compareMessage =
            done->cancelled ? "Cancelled: nothing was measured." : "Could not compare: " + failure(*done);
        return;
    }
    u.compareResult = done->value;
    const Json image = done->value.contains("$image") ? done->value["$image"] : Json();
    u.compareResult.erase("$image");
    u.compareDiff.reset();  // the old picture never shows beside the new numbers
    ++u.compareDiffSerial;
    d.difference.start("model compare", [image, limits = import_limits()](const std::atomic<bool>&) {
        return read_difference(image, limits);
    });
}

}  // namespace fa::editor
