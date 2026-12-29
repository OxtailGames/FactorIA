// What "Generate a clip" of the Animation panel does (its form is in anim_forms.cpp): anim2d.generate writes a clip made
// from the proportions of a rig prefab, and the new clip is listed in the Animator of the selected entity and opened.
// The clip file is one undo step (`$clip`, the arguments of anim.restore that anim2d.generate returns as `undo`).
#include "editor_internal.h"
#include "fa/scene/animation.h"

namespace fa::editor {

using toolui::operator""_k;

// "prefabs/hero.prefab.json" -> "hero".
std::string anim_stem_of(const std::string& path) {
    const std::size_t slash = path.find_last_of("/\\");
    const std::string name = slash == std::string::npos ? path : path.substr(slash + 1);
    return name.substr(0, name.find('.'));
}

bool Editor::anim_generate_clip(std::string* error) {
    AnimUi& u = anim_;
    auto fail = [&](const std::string& m) {
        u.genError = m;
        if (error) *error = m;
        return false;
    };
    if (!engine_) return fail("No project is open.");
    const Entity owner = anim_owner();
    if (owner.is_null())
        return fail(
            "Select an entity with an Animator first. rig2d.create adds none: instantiate the rig prefab in the scene "
            "and add an Animator component to its root.");
    if (u.genRig.empty())
        return fail("Name the rig prefab: the one Bone tools > Auto-rig wrote (prefabs/<name>.prefab.json).");
    if (u.genOut.empty()) return fail("Name the clip file: anim/<name>.anim.json.");
    Json args = Json::object({{"rig", u.genRig}, {"kind", u.genKind}, {"out", u.genOut}});
    if (!u.genParams.empty()) args["params"] = u.genParams;
    if (u.genOverwrite) args["overwrite"] = true;
    // The same path as every clip edit: one `$clip` undo step whose undo puts the file back as it was (or deletes it).
    std::string err;
    if (!anim_edit("anim:generate:" + std::to_string(uiFrame_), {{"anim2d.generate", args}}, &err)) {
        anim_.error.clear();  // shown in the section, not at the foot of the panel
        return fail(err);
    }
    project_files_changed();
    // The Animator lists the clip so the panel can open it: under the kind's name, or the file's when that is taken by another file.
    const Animator* a = world().get<Animator>(owner);
    std::string key = u.genKind;
    if (a && a->clips.is_object() && a->clips.contains(key) && a->clips[key] != u.genOut) key = anim_stem_of(u.genOut);
    for (int n = 2; a && a->clips.is_object() && a->clips.contains(key) && a->clips[key] != u.genOut; ++n)
        key = anim_stem_of(u.genOut) + std::to_string(n);
    if (!a || !a->clips.is_object() || !a->clips.contains(key) || a->clips[key] != u.genOut) {
        const CommandResult r =
            edit_command("anim:generate-ref:" + std::to_string(uiFrame_), "scene.set_component",
                         field_edit_args(u.ownerId, "Animator", "clips", Json::object({{key, u.genOut}}), true), &err);
        if (!r.ok) return fail("The clip file was written but the Animator could not take it: " + err);
    }
    anim_select_clip(key);
    u.genError.clear();
    ++u.generated;
    notify(
        toolui::Text("editor.anim_generate.say.madeAndOpenedIt"_k, Json{{"genOut", u.genOut}, {"genKind", u.genKind}}),
        0);
    return true;
}

}  // namespace fa::editor
