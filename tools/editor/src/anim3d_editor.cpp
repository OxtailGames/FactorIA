// What the editor does for the 3D mode of the Animation panel (anim3d_view.*, which draws it): the document
// (Anim3DModel), its undo steps, the pictures the commands draw and the things of the scene it reads and previews.
#include <algorithm>
#include <cmath>
#include <fstream>

#include "anim3d_view_parts.h"
#include "anim_graph_panel.h"
#include "editor_internal.h"
#include "fa/core/image.h"
#include "fa/scene/skeleton.h"

namespace fa::editor {

using toolui::operator""_k;

Anim3DModel& Editor::anim3d_ensure_model() {
    Anim3DUi& u = anim3d_;
    if (u.model && u.model->projectDir() != projectDir_) {  // another project was opened
        anim3d_release_textures();
        if (anim3dView_) anim3dView_->release();
        const bool mode = u.mode3d;
        u = Anim3DUi{};
        u.mode3d = mode;
    }
    if (!u.model) {
        u.model = std::make_unique<Anim3DModel>(projectDir_, [this](const std::string& name, const Json& args) {
            CommandResult r = engine_->commands().call(name, args);
            if (!args.is_object() || !args.value("dryRun", false)) after_command(name, args, r);
            return r;
        });
    }
    return *u.model;
}

void Editor::anim3d_release_textures() {
    Anim3DUi& u = anim3d_;
    for (Anim3DUi::Texture* t : {&u.picture, &u.film.tex, &u.weights.tex})
        if (t->image || t->view) ui::destroy_texture(t->image, t->view);
    for (const Anim3DUi::Dead& d : u.graveyard) ui::destroy_texture(d.image, d.view);
    u.picture = Anim3DUi::Texture{};
    u.film.tex = Anim3DUi::Texture{};
    u.weights.tex = Anim3DUi::Texture{};
    u.graveyard.clear();
}

bool Editor::open_anim3d_clip(const std::string& rel, const std::string& rig) {
    if (!engine_) return false;
    Anim3DModel& m = anim3d_ensure_model();
    Anim3DUi& u = anim3d_;
    const bool same = m.is_open() && m.path() == rel;
    if (!same) {
        u.selection.clear();
        u.selectedEvent = -1;
        u.selectedMarker = -1;
        u.bone.clear();
        u.playhead = 0;
    }
    u.playing = false;
    u.live = false;
    u.drag = Anim3DUi::Drag::None;
    u.fitNext = true;
    u.picture.key = ~0ULL;
    u.status = {};
    const bool ok = m.open(rel, rig);
    if (ok && !m.has_rig() && !u.lastRig.empty())
        m.set_rig(u.lastRig);  // a clip that names no rig is posed with the last one
    if (ok && m.has_rig()) u.lastRig = m.rig_path();
    u.openError = ok ? std::string() : m.error();
    u.mode3d = true;
    anim_graph_panel().shown = false;
    showAnimation_ = true;
    u.floatNext = true;
    focus_window("Animation");
    if (!ok)
        notify(toolui::Text("editor.anim3d.say.cannotOpenInTheAnimation"_k, Json{{"rel", rel}, {"error", m.error()}}),
               2);
    return ok;
}

void Editor::anim3d_commit(const Anim3DEdit& e) {
    Anim3DUi& u = anim3d_;
    if (!e.ok) {
        u.status = toolui::literal_text(e.error);
        notify(toolui::literal_text(e.error), 2);
        return;
    }
    ++u.commits;
    u.status = {};
    if (e.undo.is_object() && e.undo.contains("args")) {
        undo_.push_back(Json::object({{"$clip3d", e.undo["args"]}}));
        redo_.clear();
        lastEditKey_.clear();
    }
    project_files_changed();
}

void Editor::anim3d_apply_undo(const Json& entry, bool forward) {
    Anim3DUi& u = anim3d_;
    const Json& args = entry["$clip3d"];
    const CommandResult r = engine_->commands().call("anim3d.restore", args);
    if (!r.ok) {
        notify(toolui::Text(
                   "editor.anim3d.say.couldNotTheClipEdit"_k,
                   Json{{"forward", std::string(forward ? "redo" : "undo")}, {"error", command_error_text(r.error)}}),
               2);
        return;
    }
    after_command("anim3d.restore", args, r);
    if (r.result.is_object() && r.result.contains("undo") && r.result["undo"].contains("args"))
        (forward ? undo_ : redo_).push_back(Json::object({{"$clip3d", r.result["undo"]["args"]}}));
    project_files_changed();
    const std::string path = args.value("path", std::string());
    Anim3DModel& m = anim3d_ensure_model();
    u.live = false;
    u.drag = Anim3DUi::Drag::None;
    if (m.is_open() && m.path() == path) {
        if (!m.reload()) {  // the undo removed the clip (a generated one): nothing left to show
            m.close();
            u.selection.clear();
            u.status = toolui::Text("editor.anim3d_editor.say.theClipFileIsGone"_k);
        }
    } else if (!path.empty() && args.contains("clip") && !args["clip"].is_null()) {
        open_anim3d_clip(path);
    }
}

double Editor::anim3d_snap(double t) const {
    const Anim3DUi& u = anim3d_;
    const double dur = u.model && u.model->clip() ? static_cast<double>(u.model->clip()->duration) : 0.0;
    t = u.snap && u.fps > 0 ? std::round(t * u.fps) / u.fps : std::round(t * 1000.0) / 1000.0;
    return std::clamp(t, 0.0, std::max(dur, 0.0));
}

void Editor::anim3d_prepare_window() {
    Anim3DUi& u = anim3d_;
    if (!u.floatNext || !u.mode3d) return;
    u.floatNext = false;
    if (shell_) shell_->enlarge("animation", 520.0f);
}

Entity Editor::anim3d_morph_entity() {
    for (Entity e = selected(); !e.is_null() && world().alive(e); e = world().parent(e))
        if (world().has<MorphWeights>(e)) return e;
    return kNullEntity;
}

std::vector<std::string> Editor::anim3d_morph_names() {
    std::vector<std::string> out;
    const Entity e = anim3d_morph_entity();
    if (e.is_null()) return out;
    const MorphWeights* mw = world().get<MorphWeights>(e);
    if (mw && mw->names.is_array())
        for (const Json& n : mw->names)
            if (n.is_string()) out.push_back(n.get<std::string>());
    return out;
}

void Editor::anim3d_preview_shape(const std::string& target, float value) {
    const Entity e = anim3d_morph_entity();
    if (e.is_null() || play_ != PlayState::Edit) return;
    begin_edit("anim3d.shape:" + target);  // before the change; a drag of the same slider is one undo step
    if (MorphWeights* mw = world().get<MorphWeights>(e)) morph_set_weight(*mw, target, value);
    scenePicture_.touch();  // the weight is written past the scene's revision
}

Entity Editor::anim3d_spring_entity() {
    for (Entity e = selected(); !e.is_null() && world().alive(e); e = world().parent(e))
        if (world().has<SpringBones>(e)) return e;
    return kNullEntity;
}

void Editor::anim3d_load_sheet(Anim3DUi::Sheet& sheet, const std::string& what, const Json& result) {
    Anim3DUi& u = anim3d_;
    sheet.what = what;
    sheet.error.clear();
    sheet.note.clear();
    sheet.clip = u.model ? u.model->path() : std::string();
    sheet.revision = u.model ? u.model->revision() : 0;
    if (!result.is_object() || !result.contains("$image") || !result["$image"].is_object() ||
        !result["$image"].contains("path")) {
        sheet.error = "The command returned no picture.";
        return;
    }
    const std::filesystem::path file = fs::path_from_utf8(result["$image"]["path"].get<std::string>());
    const bool temporary = result["$image"].value("temporary", false);
    std::ifstream in(file, std::ios::binary);
    const std::vector<std::uint8_t> bytes((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    in.close();
    if (temporary) {
        std::error_code ec;
        std::filesystem::remove(file, ec);
    }
    auto img = decode_image(bytes.data(), bytes.size(), import_limits(), "the picture of the command");
    if (!img.ok()) {
        sheet.error = "Cannot read the picture: " + img.error().message;
        return;
    }
    if (!anim3d::put_texture(sheet.tex, u.graveyard, *img, uiFrame_)) {
        sheet.error = "Cannot show the picture (no graphics device).";
        return;
    }
    if (result.contains("quality")) sheet.note = result["quality"].dump();
    u.showSheets = true;
    u.sheetTab = what == "weights" ? 1 : 0;
}

void Editor::anim3d_show_filmstrip() {
    Anim3DUi& u = anim3d_;
    Anim3DModel& m = anim3d_ensure_model();
    if (!m.is_open() || m.rig_path().empty()) {
        u.status = toolui::Text("editor.anim3d_editor.say.theFilmstripNeedsTheRig"_k);
        return;
    }
    const std::string clipPath = m.path();
    const std::uint64_t revision = m.revision();
    Json args = Json::object(
        {{"path", clipPath}, {"rig", m.rig_path()}, {"frames", 6}, {"cell", 150}, {"yaws", Json::array({-70, 0, 90})}});
    if (u.springs) {  // the chains swung, with the values of the SpringBones in the scene (or the defaults)
        Json springs = Json::object({{"settle", 0.5}});
        const Entity owner = anim3d_spring_entity();
        if (const SpringBones* sb = owner.is_null() ? nullptr : world().get<SpringBones>(owner)) {
            springs["stiffness"] = sb->stiffness;
            springs["damping"] = sb->damping;
            springs["gravity"] = Json::array({sb->gravity.x, sb->gravity.y, sb->gravity.z});
            springs["chains"] = sb->chains;
            springs["colliders"] = sb->colliders;
        }
        args["springs"] = springs;
    }
    const CommandResult r = engine_->commands().call("anim3d.preview", args);
    // The command is synchronous: the clip on show is the one it drew (checked all the same, as a result that
    // outlives its clip would mislead).
    if (!m.is_open() || m.path() != clipPath || m.revision() != revision) return;
    if (!r.ok) {
        u.film.error = "anim3d.preview: " + command_error_text(r.error);
        u.film.what = "filmstrip";
        u.film.clip = clipPath;
        u.showSheets = true;
        u.sheetTab = 0;
        return;
    }
    anim3d_load_sheet(u.film, "filmstrip", r.result);
}

void Editor::anim3d_show_weights() {
    Anim3DUi& u = anim3d_;
    Anim3DModel& m = anim3d_ensure_model();
    const std::string doc = anim3d::rig_document_of(projectDir_, m.rig_path());
    if (doc.empty()) {
        u.status = toolui::Text("editor.anim3d_editor.say.theWeightsComeFromTheRig"_k);
        return;
    }
    const std::string clipPath = m.path();
    const std::uint64_t revision = m.revision();
    Json args = Json::object({{"path", doc}, {"views", 3}, {"cell", 200}});
    const bool oneBone = !u.bone.empty() && m.node_of(u.bone) >= 0;
    if (oneBone) args["bone"] = u.bone;
    const CommandResult r = engine_->commands().call("skin3d.preview", args);
    if (!m.is_open() || m.path() != clipPath || m.revision() != revision) return;
    if (!r.ok) {
        u.weights.error = "skin3d.preview: " + command_error_text(r.error);
        u.weights.what = "weights";
        u.weights.clip = clipPath;
        u.showSheets = true;
        u.sheetTab = 1;
        return;
    }
    anim3d_load_sheet(u.weights, "weights", r.result);
    u.weights.note = oneBone ? "weights of " + u.bone : "one colour per bone";
}

}  // namespace fa::editor
