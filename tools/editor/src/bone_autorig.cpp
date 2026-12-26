// The "Auto-rig" section of the Bone tools window: rig2d.create builds a Bone2D prefab (bones, skinned parts, IK2D feet, spring
// chains) from a folder of part pictures named after the bones, or from a layered image document, by fitting one of the rig
// templates (rig2d.templates). The templates are read from that command, so a new one shows up without a change here. The prefab
// is one undo step: `$rig2d`, the arguments of rig2d.restore that rig2d.create returns as `undo`.
//
// rig2d.split (one flat picture cut at joints) is not offered: it needs the position of every joint in pixels, and the window has
// no tool to place them. It stays a command (docs/animation/ANIMATION_2D.md, "Bones and IK").
#include <algorithm>

#include "editor_internal.h"
#include "imgui_internal.h"

namespace fa::editor {

namespace {

const ImVec4 kBad(1, 0.45f, 0.4f, 1);

// "assets/hero" -> "hero", "assets/hero.image.json" -> "hero".
std::string stem_of_source(const std::string& source) {
    std::string s = source;
    while (!s.empty() && (s.back() == '/' || s.back() == '\\')) s.pop_back();
    const std::size_t slash = s.find_last_of("/\\");
    if (slash != std::string::npos) s = s.substr(slash + 1);
    return s.substr(0, s.find('.'));
}

}  // namespace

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
        note += " " + std::to_string(r.result["unmatched"].size()) + " part(s) matched no bone and were left out.";
    if (r.result.contains("warnings") && r.result["warnings"].is_array())
        for (const Json& w : r.result["warnings"])
            if (w.is_string()) note += "\n" + w.get<std::string>();
    b.rigNote = note;
    notify("Made the rig " + b.rigOut + ". " +
               (b.rigOverwrite ? "Undo puts the previous prefab back (or deletes the file when it was new)."
                               : "Undo deletes the file again."),
           0);
    return true;
}

void Editor::rig2d_apply_undo(const Json& entry, bool forward) {
    const Json& args = entry["$rig2d"];
    const CommandResult r = engine_->commands().call("rig2d.restore", args);
    if (!r.ok) {
        notify("Could not " + std::string(forward ? "redo" : "undo") + " the rig: " + command_error_text(r.error), 2);
        return;
    }
    after_command("rig2d.restore", args, r);
    if (r.result.is_object() && r.result.contains("undo") && r.result["undo"].contains("args"))
        (forward ? undo_ : redo_).push_back(Json::object({{"$rig2d", r.result["undo"]["args"]}}));
    project_files_changed();
}

void Editor::draw_bone_autorig() {
    BoneUi& b = bone_;
    ImGui::SeparatorText("Auto-rig");
    if (!engine_) return;
    if (!b.rigTemplates.is_array() || b.rigTemplates.empty()) {  // the templates are the command's own list, read once
        const CommandResult r = engine_->commands().call("rig2d.templates", Json::object());
        if (r.ok && r.result.is_object() && r.result.contains("templates")) b.rigTemplates = r.result["templates"];
    }
    ImGui::TextWrapped(
        "rig2d.create: a Bone2D prefab from a folder of part pictures named after the bones (head.png, upper arm "
        "L.png...) "
        "or from a layered image document, with skinned parts, IK2D feet and spring chains. For one flat picture, "
        "rig2d.split cuts it at the joints you give.");
    ImGui::SetNextItemWidth(-1);
    if (ImGui::InputTextWithHint("##bone_rigsource", "folder of part PNGs or a .image.json", &b.rigSource))
        b.rigOutEdited = false;
    at_track("bone:rig:source");
    ImGui::SetItemTooltip(
        "Project-relative: a folder of PNGs (each named after its bone) or an imported PSD's .image.json");
    if (!b.rigOutEdited) {
        const std::string stem = stem_of_source(b.rigSource);
        b.rigOut = stem.empty() ? std::string() : "prefabs/" + stem + ".prefab.json";
    }
    ImGui::SetNextItemWidth(-1);
    if (ImGui::InputTextWithHint("##bone_rigout", "prefab, e.g. prefabs/hero.prefab.json", &b.rigOut))
        b.rigOutEdited = true;
    at_track("bone:rig:out");
    ImGui::SetItemTooltip("Where the rig prefab is written (project-relative, ending in .prefab.json)");
    ImGui::SetNextItemWidth(200);
    if (ImGui::BeginCombo("template", b.rigTemplate.empty() ? "auto" : b.rigTemplate.c_str())) {
        if (ImGui::Selectable("auto", b.rigTemplate.empty())) b.rigTemplate.clear();
        at_track("bone:rig:template:auto");
        if (b.rigTemplates.is_array())
            for (const Json& t : b.rigTemplates) {
                const std::string id = t.value("id", std::string());
                if (ImGui::Selectable(id.c_str(), id == b.rigTemplate)) b.rigTemplate = id;
                at_track("bone:rig:template:" + id);
                if (ImGui::IsItemHovered()) ImGui::SetTooltip("%s", t.value("summary", std::string()).c_str());
            }
        ImGui::EndCombo();
    }
    at_track("bone:rig:template");
    ImGui::SetItemTooltip("auto: the template the part names fit best. Or pick one of rig2d.templates");
    ImGui::Checkbox("IK on the legs##bone_rigik", &b.rigIk);
    at_track("bone:rig:ik");
    ImGui::SameLine();
    ImGui::Checkbox("springs##bone_rigsprings", &b.rigSprings);
    at_track("bone:rig:springs");
    ImGui::SetItemTooltip("SpringBones2D on tails, ears and hair");
    ImGui::SameLine();
    ImGui::Checkbox("skin##bone_rigskin", &b.rigSkin);
    at_track("bone:rig:skin");
    ImGui::SetItemTooltip("A SpriteSkin on the parts that bend");
    ImGui::Checkbox("pixel art##bone_rigpixel", &b.rigPixelArt);
    at_track("bone:rig:pixelart");
    ImGui::SameLine();
    ImGui::Checkbox("replace the prefab if it exists##bone_rigreplace", &b.rigOverwrite);
    at_track("bone:rig:overwrite");
    const bool ready = !b.rigOut.empty() && b.rigSource != "assets/" && !b.rigSource.empty();
    ImGui::BeginDisabled(!ready);
    if (ImGui::Button("Make the rig")) (void)bone_autorig();
    at_track("bone:rig:create", ready);
    agent_replaces(b.rigOverwrite);
    ImGui::EndDisabled();
    if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
        ImGui::SetTooltip("rig2d.create: writes the prefab and records how it was made. Undo deletes it again (or puts "
                          "back the one it replaced).");
    if (!b.rigNote.empty()) {
        ImGui::PushTextWrapPos(0.0f);
        ImGui::TextDisabled("%s", b.rigNote.c_str());
        ImGui::PopTextWrapPos();
    }
    if (!b.rigError.empty()) {
        ImGui::PushTextWrapPos(0.0f);
        ImGui::TextColored(kBad, "%s", b.rigError.c_str());
        ImGui::PopTextWrapPos();
    }
}

}  // namespace fa::editor
