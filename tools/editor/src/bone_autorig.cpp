// What "Auto-rig" of the Animation panel does (its form is in anim_forms.cpp): rig2d.create builds a Bone2D prefab (bones, skinned parts, IK2D feet, spring
// chains) from a folder of part pictures named after the bones, or from a layered image document, by fitting one of the rig
// templates (rig2d.templates). The templates are read from that command, so a new one shows up without a change here. The prefab
// is one undo step: `$rig2d`, the arguments of rig2d.restore that rig2d.create returns as `undo`.
#include "editor_internal.h"

namespace fa::editor {

using toolui::operator""_k;

bool Editor::bone_autorig(std::string* error) {
    BoneUi& b = bone_;
    auto fail = [&](const std::string& m) {
        b.rigError = m;
        if (error) *error = m;
        return false;
    };
    if (!engine_) return fail("No project is open.");
    if (play_ != PlayState::Edit) return fail("Stop the game first: the rig is a project file.");
    if (b.rigSource.empty() || b.rigSource == "assets/")
        return fail("Name the folder with the part pictures (assets/hero/head.png, torso.png...) or a layered image "
                    "document (assets/hero.image.json).");
    if (b.rigOut.empty()) return fail("Name the prefab to write: prefabs/<name>.prefab.json.");
    Json args = Json::object({{"image", b.rigSource},
                              {"out", b.rigOut},
                              {"ik", b.rigIk},
                              {"springs", b.rigSprings},
                              {"skin", b.rigSkin},
                              {"pixelArt", b.rigPixelArt},
                              {"overwrite", b.rigOverwrite}});
    if (!b.rigTemplate.empty()) args["template"] = b.rigTemplate;
    const CommandResult r = engine_->commands().call("rig2d.create", args);
    if (!r.ok) return fail("rig2d.create: " + command_error_text(r.error));
    after_command("rig2d.create", args, r);
    if (r.result.is_object() && r.result.contains("undo") && r.result["undo"].contains("args")) {
        undo_.push_back(Json::object({{"$rig2d", r.result["undo"]["args"]}}));
        redo_.clear();
        lastEditKey_.clear();
        lastEditKind_ = UndoEntry::Kind::Special;
    }
    project_files_changed();
    b.rigError.clear();
    ++b.rigsMade;
    const std::string used = r.result.value("template", std::string());
    std::string note = "Wrote " + b.rigOut + ": " + std::to_string(r.result.value("bones", Json::array()).size()) +
                       " bones" + (used.empty() ? "" : ", template " + used) + ".";
    if (r.result.contains("unmatched") && r.result["unmatched"].is_array() && !r.result["unmatched"].empty())
        note += " Parts that matched no bone and were left out: " + std::to_string(r.result["unmatched"].size()) + ".";
    if (r.result.contains("warnings") && r.result["warnings"].is_array())
        for (const Json& w : r.result["warnings"])
            if (w.is_string()) note += "\n" + w.get<std::string>();
    b.rigNote = note;
    notify(toolui::Text(b.rigOverwrite ? toolui::TextKey("editor.bone.say.madeRigOver"_k)
                                       : toolui::TextKey("editor.bone.say.madeRig"_k),
                        Json{{"rig", b.rigOut}}),
           0);
    return true;
}

void Editor::rig2d_apply_undo(const Json& entry, bool forward) {
    const Json& args = entry["$rig2d"];
    const CommandResult r = engine_->commands().call("rig2d.restore", args);
    if (!r.ok) {
        notify(toolui::Text(
                   "editor.bone_autorig.say.couldNotTheRig"_k,
                   Json{{"forward", std::string(forward ? "redo" : "undo")}, {"error", command_error_text(r.error)}}),
               2);
        return;
    }
    after_command("rig2d.restore", args, r);
    if (r.result.is_object() && r.result.contains("undo") && r.result["undo"].contains("args"))
        (forward ? undo_ : redo_).push_back(Json::object({{"$rig2d", r.result["undo"]["args"]}}));
    project_files_changed();
}

}  // namespace fa::editor
