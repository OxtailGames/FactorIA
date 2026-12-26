// The "Generate a clip" section of the Animation panel (2D clips): anim2d.generate writes a clip made from the proportions of a rig
// prefab (rig2d.create, Bone tools > Auto-rig), the section lists the clip kinds and their parameters from anim2d.generators (so a
// new kind shows up without a change here), and the new clip is listed in the Animator of the selected entity and opened. The
// clip file is one undo step (`$clip`, the arguments of anim.restore that anim2d.generate returns as `undo`).
#include <algorithm>
#include <cmath>

#include "editor_internal.h"
#include "fa/scene/animation.h"
#include "imgui_internal.h"

namespace fa::editor {

namespace {

constexpr const char* kClipSuffix = ".anim.json";
const ImVec4 kBad(1, 0.45f, 0.4f, 1);

// "prefabs/hero.prefab.json" -> "hero".
std::string stem_of(const std::string& path) {
    const std::size_t slash = path.find_last_of("/\\");
    const std::string name = slash == std::string::npos ? path : path.substr(slash + 1);
    return name.substr(0, name.find('.'));
}

// The prefab an entity, or the nearest parent, was made from ("" when none).
std::string prefab_of(World& w, Entity e) {
    for (; !e.is_null() && w.alive(e); e = w.parent(e))
        if (!w.info(e).prefab.empty()) return w.info(e).prefab;
    return {};
}

const Json* find_kind(const Json& kinds, const std::string& id) {
    if (!kinds.is_array()) return nullptr;
    for (const Json& k : kinds)
        if (k.is_object() && k.value("kind", std::string()) == id) return &k;
    return nullptr;
}

}  // namespace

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
    if (a && a->clips.is_object() && a->clips.contains(key) && a->clips[key] != u.genOut) key = stem_of(u.genOut);
    for (int n = 2; a && a->clips.is_object() && a->clips.contains(key) && a->clips[key] != u.genOut; ++n)
        key = stem_of(u.genOut) + std::to_string(n);
    if (!a || !a->clips.is_object() || !a->clips.contains(key) || a->clips[key] != u.genOut) {
        const CommandResult r =
            edit_command("anim:generate-ref:" + std::to_string(uiFrame_), "scene.set_component",
                         field_edit_args(u.ownerId, "Animator", "clips", Json::object({{key, u.genOut}}), true), &err);
        if (!r.ok) return fail("The clip file was written but the Animator could not take it: " + err);
    }
    anim_select_clip(key);
    u.genError.clear();
    ++u.generated;
    notify("Made " + u.genOut + " (" + u.genKind + ") and opened it.", 0);
    return true;
}

void Editor::draw_anim_generate() {
    AnimUi& u = anim_;
    const bool open = ImGui::CollapsingHeader("Generate a clip");
    at_track("anim:section:generate");
    if (ImGui::IsItemToggledOpen()) ImGui::SetScrollHereY(0.0f);  // a form that just opened is brought into view
    if (!open || !engine_) return;
    if (!u.genKinds.is_array() || u.genKinds.empty()) {  // the kinds are the command's own list, read once
        const CommandResult r = engine_->commands().call("anim2d.generators", Json::object());
        if (r.ok && r.result.is_object() && r.result.contains("generators")) u.genKinds = r.result["generators"];
    }
    if (!u.genKinds.is_array() || u.genKinds.empty()) {
        ImGui::TextDisabled("anim2d.generators lists no kind in this build.");
        return;
    }
    ImGui::TextWrapped(
        "anim2d.generate: a clip made from the proportions of a rig prefab (Bone tools > Auto-rig makes one), the feet "
        "planted by IK2D. Undo removes the clip from the Animator (when Generate listed it there), then deletes the "
        "file.");
    // The rig: the prefab the selected entity was made from, until the field is typed over.
    if (!u.genRigEdited)
        if (const std::string p = prefab_of(world(), anim_owner()); !p.empty()) u.genRig = p;
    const Json* kind = find_kind(u.genKinds, u.genKind);
    if (!kind) {
        u.genKind = u.genKinds[0].value("kind", std::string("idle"));
        kind = &u.genKinds[0];
        u.genParams = Json::object();
    }
    ImGui::SetNextItemWidth(-1);
    if (ImGui::BeginCombo("##anim_genkind", u.genKind.c_str())) {
        for (const Json& k : u.genKinds) {
            const std::string id = k.value("kind", std::string());
            if (ImGui::Selectable(id.c_str(), id == u.genKind) && id != u.genKind) {
                u.genKind = id;
                u.genParams = Json::object();
                u.genOutEdited = false;
            }
            at_track("anim:gen:kind:" + id);
            if (ImGui::IsItemHovered()) ImGui::SetTooltip("%s", k.value("doc", std::string()).c_str());
        }
        ImGui::EndCombo();
    }
    at_track("anim:gen:kind");
    ImGui::SetItemTooltip("%s", kind->value("doc", std::string()).c_str());
    ImGui::SetNextItemWidth(-1);
    if (ImGui::InputTextWithHint("##anim_genrig", "rig prefab, e.g. prefabs/hero.prefab.json", &u.genRig)) {
        u.genRigEdited = true;
        u.genOutEdited = false;
    }
    at_track("anim:gen:rig");
    ImGui::SetItemTooltip("The prefab rig2d.create wrote. Left alone it follows the prefab of the selected entity");
    if (!u.genOutEdited)
        u.genOut = u.genRig.empty() ? std::string() : "anim/" + stem_of(u.genRig) + "_" + u.genKind + kClipSuffix;
    ImGui::SetNextItemWidth(-1);
    if (ImGui::InputTextWithHint("##anim_genout", "clip file, e.g. anim/hero_idle.anim.json", &u.genOut))
        u.genOutEdited = true;
    at_track("anim:gen:out");
    ImGui::SetItemTooltip("Where the clip is written (project-relative, ending in .anim.json)");
    // The parameters of the kind, as its catalog entry describes them.
    if (kind->contains("params") && (*kind)["params"].is_array()) {
        for (const Json& p : (*kind)["params"]) {
            const std::string name = p.value("name", std::string());
            const std::string type = p.value("type", std::string());
            const std::string label = name + "##anim_genp_" + name;
            ImGui::SetNextItemWidth(200);
            if (type == "number") {
                const float lo = p.value("min", 0.0f), hi = p.value("max", 1.0f);
                float v = u.genParams.contains(name) ? u.genParams[name].get<float>() : p.value("default", 0.0f);
                if (ImGui::DragFloat(label.c_str(), &v, std::max(0.001f, (hi - lo) * 0.002f), lo, hi, "%.3f"))
                    u.genParams[name] = std::round(std::clamp(v, lo, hi) * 1000.0f) / 1000.0f;
            } else if (type == "boolean") {
                bool v = u.genParams.contains(name) ? u.genParams[name].get<bool>() : p.value("default", false);
                if (ImGui::Checkbox(label.c_str(), &v)) u.genParams[name] = v;
            } else if (type == "string" && p.contains("values") && p["values"].is_array()) {
                const std::string cur = u.genParams.contains(name) ? u.genParams[name].get<std::string>()
                                                                   : p.value("default", std::string());
                if (ImGui::BeginCombo(label.c_str(), cur.c_str())) {
                    for (const Json& v : p["values"])
                        if (v.is_string() && ImGui::Selectable(v.get<std::string>().c_str(), v == cur))
                            u.genParams[name] = v;
                    ImGui::EndCombo();
                }
            }
            at_track("anim:gen:param:" + name);
            ImGui::SetItemTooltip("%s", p.value("doc", std::string()).c_str());
        }
    }
    ImGui::Checkbox("replace the file if it exists##anim_genreplace", &u.genOverwrite);
    at_track("anim:gen:overwrite");
    const bool ready = !u.genRig.empty() && !u.genOut.empty();
    ImGui::BeginDisabled(!ready);
    if (ImGui::Button("Generate")) (void)anim_generate_clip();
    at_track("anim:gen:generate", ready);
    agent_replaces(u.genOverwrite);
    ImGui::EndDisabled();
    if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
        ImGui::SetTooltip("anim2d.generate: writes the clip, lists it in this Animator's clips and opens it. Undo "
                          "takes the clip out of the "
                          "Animator, and a second Undo deletes the file.");
    if (!u.genError.empty()) {
        ImGui::PushTextWrapPos(0.0f);
        ImGui::TextColored(kBad, "%s", u.genError.c_str());
        ImGui::PopTextWrapPos();
    }
}

}  // namespace fa::editor
