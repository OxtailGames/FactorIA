// The Editor's side of the Image panel: its model and textures, what the panel asks of the editor (ImageHost), the
// entries of the Undo stack and the art check.
#include <mutex>
#include <set>

#include "editor_internal.h"
#include "fa/platform/app.h"
#include "image_panel.h"
#include "ui_backend.h"

namespace fa::editor {

namespace {

// The panel's textures, in the painter that draws the editor. A frame may still name one that goes: it is retired.
class PainterPictures final : public PictureStore {
public:
    std::function<void(std::uint32_t image, std::uint32_t view)> retire;

    std::uint64_t make(int width, int height) override {
        render::UiPainter* painter = ui::painter();
        if (!painter) return 0;
        const render::UiTexture texture = painter->make_updatable_texture(width, height);
        if (!texture.valid()) return 0;
        textures_[++last_] = texture;
        return last_;
    }
    void update(std::uint64_t texture, int x, int y, int width, int height, const std::uint8_t* rgba,
                int bytesPerRow) override {
        render::UiPainter* painter = ui::painter();
        const auto it = textures_.find(texture);
        if (painter && it != textures_.end())
            painter->update_texture(it->second, x, y, width, height, rgba, bytesPerRow);
    }
    void destroy(std::uint64_t texture) override {
        const auto it = textures_.find(texture);
        if (it == textures_.end()) return;
        if (retire) retire(it->second.image, it->second.view);
        textures_.erase(it);
    }
    std::uint32_t view(std::uint64_t texture) const override {
        const auto it = textures_.find(texture);
        return it == textures_.end() ? 0 : it->second.view;
    }

private:
    std::map<std::uint64_t, render::UiTexture> textures_;
    std::uint64_t last_ = 0;
};

}  // namespace

struct ImageDock {
    PainterPictures pictures;  // before the panel: it lets go of its textures when it is destroyed
    std::unique_ptr<ImagePanel> panel;
    std::unique_ptr<ImageProvider> provider;
    double filesAt = -100.0, providerAt = -100.0;  // files_due
    std::uint64_t filesSeen = 0, providerSeen = 0, revision = 1;
    bool front = false;
};

ImageModel& Editor::image_ensure_model() {
    if (!image_) {
        image_ = std::make_unique<ImageModel>(projectDir_, [this](const std::string& name, const Json& args) {
            CommandResult r = engine_->commands().call(name, args);
            after_command(name, args, r);  // the Project panel looks at the folder again when a file was written
            return r;
        });
    }
    return *image_;
}

ImageDock& Editor::image_dock() {
    if (imageDock_) return *imageDock_;
    imageDock_ = std::make_shared<ImageDock>();
    ImageDock& d = *imageDock_;
    d.pictures.retire = [this](std::uint32_t texture, std::uint32_t view) {
        retiredTextures_.push_back({uiFrame_, texture, view});
    };
    d.panel = std::make_unique<ImagePanel>(d.pictures);

    ImageProviderHooks hooks;
    hooks.projectDir = [this] { return projectDir_; };
    hooks.projectConfig = [this](bool fresh) { return ai_project_config(fresh); };
    hooks.editorConfig = [this] {
        const std::lock_guard<std::mutex> lock(aiMu_);
        return aiConfig_.providers.empty() ? ai::default_config() : aiConfig_;
    };
    // ai.json is outside the project: a change there shows with the next frame, which the focus coming back draws.
    hooks.due = [this] { return imageDock_ && files_due(imageDock_->providerAt, imageDock_->providerSeen, 0.5); };
    hooks.now = [this] { return time_; };
    hooks.notify = [this](const std::string& message, int level) { notify(message, level); };
    hooks.edited = [this](const ImageEditOutcome& out) { image_edited(out); };
    hooks.filesChanged = [this] { project_files_changed(); };
    d.provider = std::make_unique<ImageProvider>(std::move(hooks));
    return d;
}

ImageHost Editor::image_host() {
    ImageHost h;
    h.model = &image_ensure_model();
    h.editable = play_ == PlayState::Edit;
    h.documents = [this] {
        std::vector<std::string> out;
        for (const BrowserFile& f : projBrowser_.listing.files)
            if (f.path.ends_with(".image.json")) out.push_back(f.path);
        std::sort(out.begin(), out.end());
        return out;
    };
    h.open = [this](const std::string& rel) { return open_image_document(rel); };
    h.command = [this](const std::string& name, const Json& args) {
        CommandResult r = engine_->commands().call(name, args);
        after_command(name, args, r);
        return r;
    };
    h.notify = [this](const std::string& message, int level) { notify(message, level); };
    h.edited = [this](const ImageEditOutcome& out) { image_edited(out); };
    h.filesChanged = [this] { project_files_changed(); };
    h.save = [this] { image_save(); };
    h.editVector = [this](const std::string& document, const std::string& layer) {
        open_vector_layer(document, layer);
    };
    h.help = [this](const std::string& command, const std::string& field) {
        const CommandInfo* info = engine_->commands().info(command);
        if (!info || !info->inputSchema.is_object()) return std::string();
        const auto properties = info->inputSchema.find("properties");
        if (properties == info->inputSchema.end() || !properties->is_object()) return std::string();
        const auto found = properties->find(field);
        if (found == properties->end() || !found->is_object()) return std::string();
        const auto text = found->find("description");
        return text != found->end() && text->is_string() ? text->get<std::string>() : std::string();
    };
    h.filesRevision = [this] {
        ImageDock& d = image_dock();
        if (files_due(d.filesAt, d.filesSeen, 0.33)) ++d.revision;
        return d.revision;
    };
    h.provider = image_dock().provider.get();
    h.dropper = color_dropper();
    return h;
}

void Editor::declare_image_panel() {
    ImageDock& d = image_dock();
    if (shell_->take_keys("image")) d.panel->focus_canvas();
    d.front = true;
    d.panel->declare(shell_->ui(), image_host());
}

// Once a frame: what arrived for the panel, and what it was doing when it stops being in front.
void Editor::update_image_panel() {
    if (!imageDock_ || !shell_) return;
    ImageDock& d = *imageDock_;
    if (!shell_->shown("image")) {
        if (std::exchange(d.front, false)) d.panel->idle(image_host());
        return;
    }
    toolui::Ui& ui = shell_->ui();
    if (d.panel->update(ui, image_host())) {
        ui.invalidate();
        wake_in(0.0, "image");
    }
    if (d.panel->previews_pending()) wake_in(0.03, "image pictures");
}

void Editor::track_image() {
    if (!at_recording() || !shell_ || !imageDock_ || shell_->stage() || !shell_->shown("image")) return;
    for (const auto& [name, node] : imageDock_->panel->nodes())
        if (shell_->ui().find(node)) at_track_node(name, node);
}

ImagePanel* Editor::image_panel() { return imageDock_ ? imageDock_->panel.get() : nullptr; }

ImageViewState& Editor::image_view() { return image_dock().panel->view(); }
ArtCheckUi& Editor::image_art() { return image_dock().panel->art(); }
ImageProvider& Editor::image_provider() { return *image_dock().provider; }
void Editor::image_provider_recheck() { image_dock().providerAt = -100.0; }

bool Editor::image_focused() const {
    return showImage_ && shell_ && imageDock_ && imageDock_->panel->focused(shell_->ui());
}

// Where a pixel of the picture is on screen, in the autotest's units.
Vec2 Editor::image_screen_pos(float x, float y) const {
    if (!shell_ || !imageDock_) return {};
    const Vec2 p = imageDock_->panel->image_to_window(shell_->ui(), x, y);
    return Vec2{p.x * shell_->ui().scale() / dpi_, p.y * shell_->ui().scale() / dpi_};
}

bool Editor::open_image_document(const std::string& rel) {
    if (!engine_) return false;
    ImageModel& m = image_ensure_model();
    const bool ok = m.open(rel);
    image_dock().panel->opened(m, ok);
    showImage_ = true;
    focus_window("Image");
    wake_in(0.0, "image");
    if (!ok) notify("Cannot open " + rel + " in the Image panel: " + m.error(), 2);
    return ok;
}

// The project is closing, or the painter: the textures go with the panel.
void Editor::image_release_textures() { imageDock_.reset(); }

void Editor::image_save() {
    if (!image_ || !image_->is_open()) return;
    if (play_ != PlayState::Edit) {
        notify("Stop the game before saving the image.", 1);
        return;
    }
    const ImageEditOutcome out = image_->save();
    if (!out.ok)
        notify(out.error, 2);
    else
        project_files_changed();
}

// The undo entry of an edit, and what the rest of the editor must know about it.
void Editor::image_edited(const ImageEditOutcome& out) {
    if (!out.ok) {
        notify(out.error, 1);
        return;
    }
    if (out.step <= 0 || !image_) return;
    undo_.push_back(Json::object({{"$image", Json::object({{"step", out.step}})}}));
    redo_.clear();
    lastEditKey_.clear();
    image_collect_steps();
}

void Editor::image_collect_steps() {
    if (!image_) return;
    std::set<int> keep;
    for (const auto* stack : {&undo_, &redo_})
        for (const Json& e : *stack)
            if (e.is_object() && e.contains("$image") && e["$image"].is_object() && e["$image"].value("step", 0) > 0)
                keep.insert(e["$image"]["step"].get<int>());
    image_->retain_steps(keep);
}

void Editor::image_apply_undo(const Json& entry, bool forward) {
    const int id = entry["$image"].value("step", 0);
    if (!image_ || !image_->step(id)) {
        notify("That image edit is no longer remembered.", 1);
        return;
    }
    const std::string doc = image_->step_document(id);
    if (!doc.empty() && doc != image_->path()) open_image_document(doc);
    if (!image_->apply_step(id, forward)) {
        notify("Could not " + std::string(forward ? "redo" : "undo") + " the image edit: " + image_->error(), 2);
        return;
    }
    (forward ? undo_ : redo_).push_back(entry);
    project_files_changed();
    if (shell_) shell_->ui().invalidate();
    wake_in(0.0, "image");
}

// The art check is a part of the Image panel: the panel comes to the front with it.
void Editor::open_art_check(const std::string& picture) {
    if (!engine_) return;
    showImage_ = true;
    focus_window("Image");
    image_dock().panel->open_art_check(picture, image_host());
    wake_in(0.0, "image");
}

}  // namespace fa::editor
