// Hierarchy panel: the entity tree (roots and children), selection shared with the viewport (Ctrl/Cmd+click toggles, Shift+click
// selects the rows between, selection.h), drag and drop to reparent (scene.set_parent; the whole selection moves when the dragged
// row is selected), a context menu (create child, duplicate, rename, active, delete) and a search box. Nothing here edits the
// world directly: every change is a command call through Editor::edit_command, the path the Console and the AI use, so undo and
// the scene file come with it; a command on several entities shares one edit key, so it is one undo step. The logic that can be
// tested without a window is in inspector_model.h and selection.h.
#include <algorithm>
#include <cfloat>
#include <set>

#include "editor_internal.h"
#include "fa/core/strings.h"
#include "fa/scene/bone_attachment.h"
#include "undo_inverse.h"

namespace fa::editor {

CommandResult Editor::edit_command(const std::string& key, const std::string& name, const Json& args,
                                   std::string* error, bool forceSnapshot, bool record) {
    CommandResult r;
    if (!engine_) {
        r.error = Json::object({{"message", "No project is open."}});
        if (error) *error = "No project is open.";
        return r;
    }
    lastEditRecorded_ = false;
    // Record mode (Animation panel): a change of an animatable field of a part of the animated entity becomes a key at the
    // playhead; the scene keeps its rest value.
    if (record && play_ == PlayState::Edit && name == "scene.set_component" && !command_runs_on_device(name, args) &&
        anim_recording() && anim_record_edit(key, args, r, error)) {
        lastEditRecorded_ = r.ok;
        return r;
    }
    const CommandInfo* ci = engine_->commands().info(name);
    const bool edits = play_ == PlayState::Edit && ci && !ci->readOnly && command_edits_scene(name, args);
    if (edits &&
        anim_.posed) {  // the undo step and the file must hold rest values, not the pose; the panel poses again
        anim_unpose();
        anim_.dirtyPose = true;
    }
    fx_preview_before_command(name);  // the command (a save, an edit) must read the Text's own revealElapsed
    if (edits && timeline_.posed) {   // the same for the Timeline panel's scrub preview
        timeline_unpose();
        timeline_.dirtyPose = true;
    }
    if (edits) tod_unpose();  // and the Time of day preview: the edit and its undo step read the authored values
    // A command with an inverse builder (undo_inverse.h) is one Command entry: the inverse is built from the scene as it
    // is now (rest values: the pose is off), and the entry is pushed once the call succeeded, so a refused call leaves
    // nothing behind and keeps the redo list.
    // An edit that comes right after a snapshot step with the same key (several commands of one Console line or one AI call)
    // joins that step, which already restores the scene from before them all: a Command entry would make it two steps. (The
    // other order, a snapshot after a Command entry, is two steps: docs/EDITOR.md, "Undo entries".)
    const bool joinsSnapshot = lastEditKind_ == UndoEntry::Kind::Snapshot && !undo_.empty() &&
                               undo_.back().kind == UndoEntry::Kind::Snapshot &&
                               edit_coalesces(key, lastEditKey_, time_, lastEditTime_);
    if (edits && !forceSnapshot && !joinsSnapshot) {
        if (std::optional<UndoPlan> plan = plan_undo(world(), name, args)) {
            r = engine_->commands().call(name, args);
            after_command(name, args, r);
            if (r.ok) {
                // plan->noop (set by the builder or by the finisher, which knows the result): the call left the scene as it was:
                // no step, nothing to save
                if (!plan->noop) {
                    const bool finished = finish_undo_plan(world(), name, *plan, r.result);
                    if (finished) {
                        if (!plan->noop)
                            push_command_entry(key, std::move(plan->forward), std::move(plan->inverse),
                                               CoalesceMode::Merge);
                    } else {  // the result is not what the builder expects: the edit is done and nothing can undo it
                        note_scene_edit();
                        redo_.clear();  // the edit happened: a redo list from before it no longer applies
                        lastEditKey_.clear();
                        notify("This edit cannot be undone: " + name +
                                   " made something Undo cannot restore (for example a prefab nested more than 64 "
                                   "levels). Save the scene before editing on, or reload it to revert.",
                               1);
                    }
                }
            } else if (error) {
                *error = command_error_text(r.error);
            }
            return r;
        }
    }
    // Every other command takes a whole-scene snapshot. begin_edit pushes it before the call. A refused call must not leave an
    // empty step (or lose the redo list), so what begin_edit changes is put back when the command fails.
    const bool snapshot = edits;
    UndoStack savedRedo;
    std::string savedKey;
    double savedTime = 0;
    UndoEntry::Kind savedKind = lastEditKind_;
    bool savedDirty = false, pushed = false;
    const std::uint64_t savedEdits = sceneEdits_;  // a call that changed nothing is no edit of an agent's run either
    const std::optional<bool> outerUnsaved = unsavedBeforeEdit_;
    const std::uint64_t swaps = sceneSwaps_;
    if (snapshot) {
        if (!unsavedBeforeEdit_) {
            unsavedBeforeEdit_ = has_unsaved_scene();
            begin_call_state();
        }
        savedRedo = std::move(redo_);
        redo_.clear();
        savedKey = lastEditKey_;
        savedTime = lastEditTime_;
        savedDirty = dirty_;
        pushed = begin_edit(key);
    }
    // What the simulation moves is not the user's work: a scene the game asks for in these frames, or an async load that was
    // already allowed, is judged by what was unsaved before them.
    simulating_ = snapshot && !outerUnsaved && (name == "game.step" || name == "game.input");
    simulatingAccepted_ = simulating_ && dropAccepted_ && snapshot_state() == dropAccepted_->second;
    r = engine_->commands().call(name, args);
    if (snapshot && !outerUnsaved) end_scripted_scene_change(r);
    if (simulatingAccepted_ && dropAccepted_) dropAccepted_->second = snapshot_state();
    if (!outerUnsaved) simulating_ = simulatingAccepted_ = false;
    unsavedBeforeEdit_ = outerUnsaved;
    after_command(name, args, r);
    if (!outerUnsaved) reload_imported_scene();
    // A refused call changes nothing, and a scene.load that waits (async, or the end of the frame) has not yet. A call that
    // replaced the scene keeps nothing of the old one's undo steps, and a script that changed the world before it failed
    // keeps its step.
    const bool partial =
        !r.ok && pushed && sceneSwaps_ == swaps && !undo_.empty() && snapshot_state() != undo_.back().data;
    if ((!r.ok || name == "scene.load") && snapshot && sceneSwaps_ == swaps && !partial) {
        if (pushed && !undo_.empty()) undo_.pop_back();
        redo_ = std::move(savedRedo);
        lastEditKey_ = savedKey;
        lastEditTime_ = savedTime;
        lastEditKind_ = savedKind;
        sceneEdits_ = savedEdits;
        dirty_ = savedDirty;
    } else if (r.ok && name == "script.eval" && pushed && sceneSwaps_ == swaps && !undo_.empty() &&
               undo_.back().kind == UndoEntry::Kind::Snapshot && snapshot_state() == undo_.back().data) {
        // A script that only read, or put back what it changed, leaves no step either. (One that saved leaves the scene
        // clean.)
        undo_.pop_back();
        redo_ = std::move(savedRedo);
        lastEditKey_ = savedKey;
        lastEditTime_ = savedTime;
        lastEditKind_ = savedKind;
        sceneEdits_ = savedEdits;
        dirty_ = dirty_ && savedDirty;
    }
    if (!outerUnsaved) {
        settle_clean_state();
        callStartState_.reset();
    }
    if (!r.ok && error) *error = command_error_text(r.error);
    return r;
}

void draw_play_banner(const Editor& ed) {
    if (ed.play_state() == PlayState::Edit) return;
    ImGui::PushStyleColor(ImGuiCol_Text, kStatusWarn);
    ImGui::TextWrapped("Game running: edits change the running game and are lost on Stop.");
    ImGui::PopStyleColor();
}

void Editor::hierarchy_spawn(const std::string& parentId, const std::string& name, const Json& components) {
    Json args = Json::object({{"name", name}});
    if (!components.empty()) args["components"] = components;
    if (!parentId.empty()) args["parent"] = parentId;
    std::string err;
    CommandResult r = edit_command("hier:spawn:" + std::to_string(uiFrame_), "scene.spawn", args, &err);
    if (!r.ok) {
        notify("Could not create the entity: " + err, 2);
        return;
    }
    select_id(r.result.value("id", std::string()));
}

// A ready soft body in one step, with no asset: a SoftBody2D of one preset and the Shape2D that fills its outline.
void Editor::hierarchy_soft_body_menu(const std::string& parentId) {
    struct Ready {
        const char *label, *preset, *shape, *color;
        bool filled;
        float radius;
    };
    static constexpr Ready kReady[] = {{"Jelly", "jelly", "box", "#59d98ce6", true, 32},
                                       {"Slime", "slime", "circle", "#8ccc40f2", true, 32},
                                       {"Balloon", "balloon", "circle", "#f25966ff", true, 36},
                                       {"Tyre", "tyre", "circle", "#292b33ff", false, 32}};
    const bool open = ImGui::BeginMenu("Create soft body");
    at_track("tree:ctx:softbody");
    if (!open) return;
    for (const Ready& ready : kReady) {
        if (ImGui::MenuItem(ready.label)) {
            Json body = Json::object({{"preset", ready.preset}, {"shape", ready.shape}});
            if (std::string_view(ready.shape) == "box")
                body["size"] = Json::array({96, 64});
            else
                body["radius"] = ready.radius;
            Json look = Json::object({{"color", ready.color}, {"filled", ready.filled}});
            if (!ready.filled) look["thickness"] = 12;
            hierarchy_spawn(parentId, ready.label, Json::object({{"SoftBody2D", body}, {"Shape2D", look}}));
        }
        at_track(std::string("tree:ctx:softbody:") + ready.preset);
    }
    ImGui::EndMenu();
}

// A panel standing in the world (docs/UI_WORLD.md): ordinary widgets on a WorldCanvas.
void Editor::create_world_panel(const std::string& parentId) {
    Json spec = Json::parse(
        R"({"name":"World panel","components":{"Transform":{"position":[0,1.4,0]},"WorldCanvas":{"size":[0.6,0.4]}},
            "children":[
            {"name":"Back","components":{"Panel":{"anchor":[0.5,0.5],"pivot":[0.5,0.5],"size":[600,400],"fit":false}}},
            {"name":"Title","components":{"Text":{"space":"screen","anchor":[0.5,0.22],"pivot":[0.5,0.5],
                "align":"center","text":"Title","fontSize":48,"layer":210}}},
            {"name":"Button","components":{"Button":{"anchor":[0.5,0.65],"pivot":[0.5,0.5],"size":[360,100],
                "text":"OK","fontSize":36}}}]})");
    // A 2D scene has no depth: without it the world's sprites are drawn over the panel.
    if (scene_is_2d()) spec["components"]["WorldCanvas"]["onTop"] = true;
    Json args = {{"entity", std::move(spec)}};  // only `entity` takes children
    if (!parentId.empty()) args["parent"] = parentId;
    std::string err;
    CommandResult r = edit_command("hier:spawn:" + std::to_string(uiFrame_), "scene.spawn", args, &err);
    if (!r.ok)
        notify("Could not create the entity: " + err, 2);
    else
        select_id(r.result.value("id", std::string()));
}

void Editor::hierarchy_world_panel_item(const std::string& parentId) {
    if (ImGui::MenuItem("Create world panel")) create_world_panel(parentId);
    ImGui::SetItemTooltip("Widgets on a rectangle of the world, that a mouse, a ray or a finger can press");
    at_track("tree:ctx:worldpanel");
}

// The interaction kit as entities that work as they are (docs/XR_INTERACTION.md).
void Editor::hierarchy_interaction_menu(const std::string& parentId) {
    if (!TypeRegistry::global().find("XRGrabbable")) return;  // a build or a project without XR
    struct Ready {
        const char *label, *key, *entity;
    };
    static constexpr Ready kReady[] = {
        {"XR player", "player",
         R"({"components":{"Transform":{},"XROrigin":{},"XRLocomotion":{},
             "CharacterController3D":{"radius":0.25,"height":1.7,"center":[0,0.85,0]}},"children":[
             {"name":"Head","components":{"Transform":{},"Camera":{"projection":"perspective"}}},
             {"name":"Right hand","components":{"Transform":{},"XRTracked":{"track":"rightHand"},"XRGrabber":{}}},
             {"name":"Left hand","components":{"Transform":{},"XRTracked":{"track":"leftHand"},"XRGrabber":{}}},
             {"name":"Right hand model","components":{"Transform":{},"XRHand":{"hand":"right"}}},
             {"name":"Left hand model","components":{"Transform":{},"XRHand":{"hand":"left"}}}]})"},
        {"Grabbable box", "box",
         R"({"components":{"Transform":{"position":[0,1,0],"scale":[0.2,0.2,0.2]},"MeshRenderer":{"mesh":"cube"},
             "Collider3D":{},"RigidBody3D":{"mass":1},"XRGrabbable":{}}})"},
        {"Socket", "socket", R"({"components":{"Transform":{"position":[0,1,0]},"XRSocket":{}}})"},
        {"Lever", "lever",
         R"({"components":{"Transform":{"position":[0,1,0]},"Collider3D":{"size":[0.06,0.4,0.06]},
             "RigidBody3D":{"mass":1},"XRMechanism":{"kind":"lever"},
             "Joint3D":{"type":"hinge","anchor":[0,-0.2,0],"axis":[1,0,0],"useLimits":true,"lowerLimit":-45,
                        "upperLimit":45}},
             "children":[{"name":"Look","components":{"Transform":{"scale":[0.06,0.4,0.06]},
                          "MeshRenderer":{"mesh":"cube"}}}]})"},
        {"Wheel", "wheel",
         R"({"components":{"Transform":{"position":[0,1,0]},"Collider3D":{"size":[0.4,0.4,0.05]},
             "RigidBody3D":{"mass":2},"XRMechanism":{"kind":"wheel"},
             "Joint3D":{"type":"hinge","axis":[0,0,1],"useLimits":true,"lowerLimit":-180,"upperLimit":180}},
             "children":[{"name":"Look","components":{"Transform":{"scale":[0.4,0.4,0.05]},
                          "MeshRenderer":{"mesh":"cube"}}}]})"},
        {"Drawer", "drawer",
         R"({"components":{"Transform":{"position":[0,1,0]},"Collider3D":{"size":[0.3,0.15,0.3]},
             "RigidBody3D":{"mass":2},"XRMechanism":{"kind":"slider"},
             "Joint3D":{"type":"slider","axis":[0,0,1],"useLimits":true,"lowerLimit":0,"upperLimit":0.3}},
             "children":[{"name":"Look","components":{"Transform":{"scale":[0.3,0.15,0.3]},
                          "MeshRenderer":{"mesh":"cube"}}}]})"},
        {"Door", "door",
         R"({"components":{"Transform":{"position":[0,1,0]},"Collider3D":{"size":[0.9,2,0.05]},
             "RigidBody3D":{"mass":10},"XRMechanism":{"kind":"door"},
             "Joint3D":{"type":"hinge","anchor":[-0.45,0,0],"axis":[0,1,0],"useLimits":true,"lowerLimit":0,
                        "upperLimit":110}},
             "children":[{"name":"Look","components":{"Transform":{"scale":[0.9,2,0.05]},
                          "MeshRenderer":{"mesh":"cube"}}}]})"},
        {"Push button", "button",
         R"({"components":{"Transform":{"position":[0,1,0]},"Collider3D":{"size":[0.1,0.04,0.1]},
             "RigidBody3D":{"mass":0.2},"XRMechanism":{"kind":"button"},
             "Joint3D":{"type":"slider","axis":[0,-1,0],"useLimits":true,"lowerLimit":0,"upperLimit":0.03}},
             "children":[{"name":"Look","components":{"Transform":{"scale":[0.1,0.04,0.1]},
                          "MeshRenderer":{"mesh":"cube"}}}]})"},
        {"Dial", "dial",
         R"({"components":{"Transform":{"position":[0,1,0]},"Collider3D":{"size":[0.1,0.1,0.04]},
             "RigidBody3D":{"mass":0.3},"XRMechanism":{"kind":"dial","steps":5},
             "Joint3D":{"type":"hinge","axis":[0,0,1],"useLimits":true,"lowerLimit":-135,"upperLimit":135}},
             "children":[{"name":"Look","components":{"Transform":{"scale":[0.1,0.1,0.04]},
                          "MeshRenderer":{"mesh":"cube"}}}]})"}};
    const bool open = ImGui::BeginMenu("Create interaction");
    at_track("tree:ctx:interaction");
    if (!open) return;
    for (const Ready& ready : kReady) {
        if (ImGui::MenuItem(ready.label)) {
            Json spec = Json::parse(ready.entity);
            spec["name"] = ready.label;
            Json args = {{"entity", std::move(spec)}};  // only `entity` takes children
            if (!parentId.empty()) args["parent"] = parentId;
            std::string err;
            CommandResult r = edit_command("hier:spawn:" + std::to_string(uiFrame_), "scene.spawn", args, &err);
            if (!r.ok)
                notify("Could not create the entity: " + err, 2);
            else
                select_id(r.result.value("id", std::string()));
        }
        at_track(std::string("tree:ctx:interaction:") + ready.key);
    }
    ImGui::EndMenu();
}

void Editor::hierarchy_destroy_selection() {
    const std::vector<std::string> ids = selection_roots();  // a destroyed entity takes its children with it
    if (ids.empty()) return;
    const std::string key = "hier:destroy:" + std::to_string(uiFrame_);
    std::string failure;
    // One step for the whole selection: when any of them has no inverse (a top-level entity before other top-level ones),
    // all of them take the snapshot, which coalesces under the key.
    bool snapshot = false;
    for (const std::string& id : ids)
        if (!has_undo_plan(world(), "scene.destroy", Json::object({{"id", id}}))) snapshot = true;
    for (const std::string& id : ids) {
        std::string err;
        CommandResult r = edit_command(key, "scene.destroy", Json::object({{"id", id}}), &err, snapshot);
        if (!r.ok && failure.empty()) failure = err;
    }
    if (!failure.empty()) notify("Could not delete the entity: " + failure, 2);
    selection();  // the selected entities that were destroyed leave the set
}

void Editor::hierarchy_reparent(const std::string& dragged, const std::string& parentId) {
    std::vector<std::string> ids;
    if (selection_.contains(dragged) && selection_.size() > 1)
        ids = selection_roots();
    else
        ids.push_back(dragged);
    ids.erase(std::remove(ids.begin(), ids.end(), parentId), ids.end());  // an entity cannot become its own child
    const std::string key = "hier:parent:" + std::to_string(uiFrame_);
    const Json parent = parentId.empty() ? Json(nullptr) : Json(parentId);
    std::string failure, failedId;
    bool moved = false;
    for (const std::string& id : ids) {
        std::string err;
        CommandResult r = edit_command(key, "scene.set_parent", Json::object({{"id", id}, {"parent", parent}}), &err);
        if (r.ok) {
            moved = true;
        } else if (failure.empty()) {
            failure = err;
            failedId = id;
        }
    }
    if (!failure.empty())
        notify("Could not move '" + failedId +
                   (parentId.empty() ? "' to the top level: " : "' under '" + parentId + "': ") + failure,
               2);
    if (moved) hierRevealId_ = dragged;
}

void Editor::hier_click(const std::string& id) {
    const ImGuiIO& io = ImGui::GetIO();
    click_in_list(selection_, id, SelectMods{io.KeyCtrl, io.KeyShift}, hierAnchor_, hierRowsPrev_);
    // The tree made this change itself: the panel must not take it for the viewport's and reset the anchor to the primary
    // (a Shift click moves the primary to the clicked row, and the next Shift click still starts from the anchor).
    hierLastSelected_ = selection_.primary();
}

void Editor::draw_hierarchy_node(Entity e, const std::string& filter) {
    World& w = world();
    const std::string id = w.id_of(e);
    const EntityInfo& info = w.info(e);
    std::vector<Entity> kids = w.children(e);  // a copy: a command below may change the tree
    // The layers of a CharacterAppearance (EntityInfo::streamedProxy, made by the engine, never saved) are not listed.
    std::erase_if(kids, [&](Entity c) { return std::as_const(w).info(c).streamedProxy; });
    const bool filtered = !filter.empty();
    const bool leaf = filtered || kids.empty();
    const bool isSelected = selection_.contains(id);  // selection_peek(): no pruning while drawing
    const bool isPrimary = selection_.size() > 1 && id == selection_.primary();
    hierRows_.push_back(id);

    ImGuiTreeNodeFlags fl = ImGuiTreeNodeFlags_OpenOnArrow | ImGuiTreeNodeFlags_SpanAvailWidth;
    if (leaf) fl |= ImGuiTreeNodeFlags_Leaf;
    if (isSelected) fl |= ImGuiTreeNodeFlags_Selected;
    if (!filtered && !w.parent(e)) fl |= ImGuiTreeNodeFlags_DefaultOpen;
    if (!filtered && !hierRevealId_.empty() && id != hierRevealId_) {
        // The selected entity may be deep: open the chain of its parents so it is on screen.
        for (Entity p = w.parent(w.find_by_id(hierRevealId_)); !p.is_null(); p = w.parent(p))
            if (p == e) {
                ImGui::SetNextItemOpen(true, ImGuiCond_Always);
                break;
            }
    }

    ImGui::PushID(id.c_str());
    const bool dim = !info.active;
    if (dim) ImGui::PushStyleColor(ImGuiCol_Text, ImGui::GetStyleColorVec4(ImGuiCol_TextDisabled));
    // Of several selected rows the primary (the one the Inspector and the gizmo follow) is brighter and has a bar at its left.
    if (isPrimary) ImGui::PushStyleColor(ImGuiCol_Header, ImVec4(0.30f, 0.52f, 0.85f, 0.70f));
    const std::string label = tree_label(info.name, id) + "###node";
    const bool open = ImGui::TreeNodeEx(label.c_str(), fl);
    if (isPrimary) {
        ImGui::PopStyleColor();
        ImGui::GetWindowDrawList()->AddRectFilled(ImGui::GetItemRectMin(),
                                                  ImVec2(ImGui::GetItemRectMin().x + 3.0f, ImGui::GetItemRectMax().y),
                                                  IM_COL32(255, 205, 60, 255));
    }
    if (dim) ImGui::PopStyleColor();
    at_track("tree:" + id);
    if (id == hierRevealId_) {
        if (!ImGui::IsItemVisible()) ImGui::SetScrollHereY(0.3f);
        hierRevealId_.clear();
    }
    if (ImGui::IsItemClicked(ImGuiMouseButton_Left) && !ImGui::IsItemToggledOpen()) {
        const ImGuiIO& io = ImGui::GetIO();
        if (!io.KeyCtrl && !io.KeyShift && isSelected && selection_.size() > 1)
            hierClickPending_ =
                id;  // a drag from here moves all of them; a plain click selects this row on the release
        else
            hier_click(id);
    }
    if (hierClickPending_ == id && ImGui::IsMouseReleased(ImGuiMouseButton_Left)) {
        const ImVec2 dragged = ImGui::GetMouseDragDelta(ImGuiMouseButton_Left);
        if (ImGui::IsItemHovered() && dragged.x == 0.0f && dragged.y == 0.0f) {
            select_id(id);
            hierAnchor_ = id;
            hierLastSelected_ = selection_.primary();
        }
        hierClickPending_.clear();
    }
    if (ImGui::IsItemClicked(ImGuiMouseButton_Right) &&
        !isSelected) {  // on a selected row the menu acts on the whole selection
        select_id(id);
        hierAnchor_ = id;
        hierLastSelected_ = selection_.primary();
    }
    if (ImGui::IsItemHovered() && !info.name.empty()) ImGui::SetItemTooltip("id: %s", id.c_str());

    // Drag this entity onto another one to make it a child, onto the empty space under the tree to make it a root.
    if (ImGui::BeginDragDropSource(ImGuiDragDropFlags_None)) {
        ImGui::SetDragDropPayload("FA_ENTITY", id.c_str(), id.size() + 1);
        if (isSelected && selection_.size() > 1)
            ImGui::Text("%zu entities", selection_.size());
        else
            ImGui::Text("%s", tree_label(info.name, id).c_str());
        ImGui::EndDragDropSource();
    }
    if (ImGui::BeginDragDropTarget()) {
        if (const ImGuiPayload* p = ImGui::AcceptDragDropPayload("FA_ENTITY")) {
            hierarchy_reparent(std::string(static_cast<const char*>(p->Data)), id);
        }
        ImGui::EndDragDropTarget();
    }

    if (ImGui::BeginPopupContextItem("##ctx")) {
        if (ImGui::MenuItem("Create empty child")) hierarchy_spawn(id, "New Entity");
        at_track("tree:ctx:child");
        hierarchy_soft_body_menu(id);
        hierarchy_interaction_menu(id);
        hierarchy_world_panel_item(id);
        const std::string many = selection_.size() > 1 ? " (" + std::to_string(selection_.size()) + ")" : std::string();
        if (ImGui::MenuItem(("Duplicate" + many).c_str())) hierarchy_duplicate_selection();
        at_track("tree:ctx:duplicate");
        if (ImGui::MenuItem(("Copy" + many).c_str(), menu::shortcut_label("Ctrl+C", menu::kApple).c_str()))
            entity_copy();
        at_track("tree:ctx:copy");
        if (ImGui::MenuItem(("Cut" + many).c_str(), menu::shortcut_label("Ctrl+X", menu::kApple).c_str())) entity_cut();
        at_track("tree:ctx:cut");
        if (ImGui::MenuItem("Paste", menu::shortcut_label("Ctrl+V", menu::kApple).c_str(), false, clipboard_has_text()))
            entity_paste();
        at_track("tree:ctx:paste");
        if (ImGui::MenuItem("Rename...")) {
            hierRenameId_ = id;
            hierRenameText_ = info.name;
            hierRenameOpen_ = true;
        }
        at_track("tree:ctx:rename");
        if (ImGui::MenuItem("Active", nullptr, info.active)) {
            std::string err;
            CommandResult r = edit_command("hier:active:" + id, "scene.set_component",
                                           field_edit_args(id, "EntityInfo", "active", !info.active), &err);
            if (!r.ok) notify("Could not change Active: " + err, 2);
        }
        at_track("tree:ctx:active");
        if (ImGui::MenuItem("Attach to bone...")) {
            hierAttachId_ = id;
            hierAttachHost_.clear();
            hierAttachFilter_.clear();
            hierAttachOpen_ = true;
        }
        at_track("tree:ctx:attach");
        if (!w.parent(e).is_null() && ImGui::MenuItem("Move to the top level")) {
            std::string err;
            CommandResult r = edit_command("hier:parent:" + std::to_string(uiFrame_), "scene.set_parent",
                                           Json::object({{"id", id}, {"parent", nullptr}}), &err);
            if (!r.ok) notify("Could not move the entity: " + err, 2);
        }
        ImGui::Separator();
        if (ImGui::MenuItem(("Delete" + many).c_str(), "Del")) hierarchy_destroy_selection();
        at_track("tree:ctx:delete");
        ImGui::EndPopup();
    }

    if (open) {
        if (!leaf) {
            for (Entity c : kids)
                if (w.alive(c)) draw_hierarchy_node(c, filter);
        }
        ImGui::TreePop();
    }
    ImGui::PopID();
}

// The HLOD proxies of a streamed world (EntityInfo::streamedProxy: "hlod i,j", made and destroyed by the streamer, never saved) are
// not listed: nothing a user could edit there would last.
void Editor::draw_hierarchy_panel() {
    if (!begin_panel("hierarchy", "Hierarchy")) {
        ImGui::End();
        return;
    }
    World& w = world();
    draw_play_banner(*this);
    if (selected_id() != hierLastSelected_) {  // the viewport (or a command) moved the selection: show it in the tree
        hierLastSelected_ = selected_id();
        hierRevealId_ = selected_id();
        hierAnchor_ = selected_id();
    }
    hierRows_.clear();

    ImGui::SetNextItemWidth(-ImGui::GetFrameHeight() - ImGui::GetStyle().ItemSpacing.x);
    ImGui::InputTextWithHint("##hierfilter", "Search name or id...", &hierFilter_);
    at_track("tree:filter");
    ImGui::SetItemTooltip("Show only entities whose name or id contains every word typed here");
    ImGui::SameLine();
    if (ImGui::Button("+", ImVec2(ImGui::GetFrameHeight(), 0))) hierarchy_spawn("", "New Entity");
    at_track("tree:add");
    ImGui::SetItemTooltip("Create an empty entity at the top level (scene.spawn)");

    ImGui::BeginChild("##tree", ImVec2(0, 0), ImGuiChildFlags_None);
    if (hierFilter_.empty()) {
        for (Entity r : w.roots())
            if (w.alive(r) && !w.info(r).streamedProxy) draw_hierarchy_node(r, hierFilter_);
    } else {
        for (Entity e : w.entities())
            if (w.alive(e) && !w.info(e).streamedProxy && tree_matches(hierFilter_, w.info(e).name, w.id_of(e)))
                draw_hierarchy_node(e, hierFilter_);
    }

    // The space under the tree: drop an entity here to move it to the top level; right-click to create one; click to deselect.
    ImGui::InvisibleButton("##tree_empty", ImVec2(-FLT_MIN, std::max(24.0f, ImGui::GetContentRegionAvail().y)));
    at_track("tree:empty");
    if (ImGui::IsItemClicked(ImGuiMouseButton_Left) && !ImGui::GetIO().KeyCtrl && !ImGui::GetIO().KeyShift)
        select_id("");
    if (ImGui::BeginDragDropTarget()) {
        if (const ImGuiPayload* p = ImGui::AcceptDragDropPayload("FA_ENTITY"))
            hierarchy_reparent(std::string(static_cast<const char*>(p->Data)), std::string());
        ImGui::EndDragDropTarget();
    }
    if (ImGui::BeginPopupContextItem("##ctx_empty")) {
        if (ImGui::MenuItem("Create empty entity")) hierarchy_spawn("", "New Entity");
        at_track("tree:ctx:new");
        if (ImGui::MenuItem("Create geometry cache")) {
            std::string err;
            const CommandResult r = edit_command(
                "hier:spawn:" + std::to_string(uiFrame_), "scene.spawn",
                Json::object(
                    {{"name", "Geometry Cache"},
                     {"components", Json::object({{"Transform", Json::object()}, {"GeometryCache", Json::object()}})}}),
                &err);
            if (!r.ok)
                notify("Could not create the entity: " + err, 2);
            else
                select_id(r.result.value("id", std::string()));
        }
        ImGui::SetItemTooltip("An entity with a GeometryCache: choose its .fageo in the Inspector");
        at_track("tree:ctx:geocache");
        hierarchy_soft_body_menu("");
        hierarchy_interaction_menu("");
        hierarchy_world_panel_item("");
        ImGui::EndPopup();
    }
    ImGui::EndChild();

    hierRowsPrev_.swap(hierRows_);  // the order a Shift click of the next frame selects over
    if (ImGui::IsMouseReleased(ImGuiMouseButton_Left)) hierClickPending_.clear();

    if (ImGui::IsWindowFocused(ImGuiFocusedFlags_RootAndChildWindows)) hierFocusFrame_ = uiFrame_;
    // Delete removes the selected entities while the tree has the focus (not while typing in a box).
    if (ImGui::IsWindowFocused(ImGuiFocusedFlags_RootAndChildWindows) && !ImGui::GetIO().WantTextInput &&
        ImGui::IsKeyPressed(ImGuiKey_Delete, false) && !selection_.empty())
        hierarchy_destroy_selection();

    if (hierRenameOpen_) {
        ImGui::OpenPopup("Rename entity");
        hierRenameOpen_ = false;
    }
    if (ImGui::BeginPopup("Rename entity")) {
        ImGui::TextDisabled("Name of '%s'", hierRenameId_.c_str());
        if (ImGui::IsWindowAppearing()) ImGui::SetKeyboardFocusHere();
        const bool enter = ImGui::InputText("##rename", &hierRenameText_,
                                            ImGuiInputTextFlags_EnterReturnsTrue | ImGuiInputTextFlags_AutoSelectAll);
        at_track("tree:rename:text");
        if (enter) {
            std::string err;
            CommandResult r = edit_command("hier:rename:" + hierRenameId_, "scene.set_component",
                                           field_edit_args(hierRenameId_, "EntityInfo", "name", hierRenameText_), &err);
            if (!r.ok) notify("Could not rename: " + err, 2);
            ImGui::CloseCurrentPopup();
        }
        ImGui::EndPopup();
    }
    draw_attach_popup();
    ImGui::End();
}

void Editor::draw_attach_popup() {
    if (hierAttachOpen_) {
        ImGui::OpenPopup("Attach to bone");
        hierAttachOpen_ = false;
    }
    if (!ImGui::BeginPopup("Attach to bone")) return;
    World& w = engine_->world();
    const Entity e = w.find_by_id(hierAttachId_);
    if (e.is_null()) {
        ImGui::CloseCurrentPopup();
        ImGui::EndPopup();
        return;
    }
    // Who it can hang from: every entity with a glTF model that does not hang from the thing itself.
    std::vector<Entity> hosts;
    const auto offer = [&](Entity h) {
        for (Entity p = h; !p.is_null(); p = w.parent(p))
            if (p == e) return;
        if (!skinned_model_path(w, h).empty()) hosts.push_back(h);
    };
    w.each<Animator>([&](Entity h, Animator&) { offer(h); });
    w.each<MeshRenderer>([&](Entity h, MeshRenderer&) {
        if (!w.has<Animator>(h)) offer(h);
    });
    if (hosts.empty()) {
        ImGui::TextUnformatted("No entity has a glTF model with bones to hang it from.");
        at_track("tree:attach:none");
        ImGui::EndPopup();
        return;
    }
    Entity host = w.find_by_id(hierAttachHost_);
    if (std::find(hosts.begin(), hosts.end(), host) == hosts.end()) {
        host = hosts.front();  // the character it hangs under already, else the first one
        for (Entity p = w.parent(e); !p.is_null(); p = w.parent(p))
            if (std::find(hosts.begin(), hosts.end(), p) != hosts.end()) {
                host = p;
                break;
            }
        hierAttachHost_ = w.id_of(host);
    }
    const auto label = [&](Entity h) {
        const EntityInfo* info = w.get<EntityInfo>(h);
        return (info && !info->name.empty() ? info->name : w.id_of(h)) + "##" + w.id_of(h);
    };
    ImGui::SetNextItemWidth(240);
    if (ImGui::BeginCombo("Character", label(host).c_str())) {
        for (Entity h : hosts) {
            if (ImGui::Selectable(label(h).c_str(), h == host)) hierAttachHost_ = w.id_of(h);
            at_track("tree:attach:host:" + w.id_of(h));
        }
        ImGui::EndCombo();
    }
    at_track("tree:attach:host");
    ImGui::SetNextItemWidth(240);
    ImGui::InputTextWithHint("##filter", "Filter", &hierAttachFilter_);
    at_track("tree:attach:filter");
    std::string picked;
    if (ImGui::BeginChild("##places", ImVec2(300, 220), ImGuiChildFlags_Borders)) {
        const Result<AttachNames> names = model_attach_names(w, host);
        if (!names) {
            ImGui::TextWrapped("%s", names.error().message.c_str());
        } else {
            const std::string filter = to_lower(hierAttachFilter_);
            const auto group = [&](const char* title, const std::vector<std::string>& list) {
                bool titled = false;
                for (const std::string& n : list) {
                    if (to_lower(n).find(filter) == std::string::npos) continue;
                    if (!titled) ImGui::SeparatorText(title);
                    titled = true;
                    ImGui::PushID(title);
                    if (ImGui::Selectable(n.c_str())) picked = n;
                    ImGui::PopID();
                    at_track("tree:attach:bone:" + n);
                }
            };
            group("Sockets", names->sockets);
            group("Bones", names->bones);
            group("Rig roles", names->roles);
        }
    }
    ImGui::EndChild();
    if (!picked.empty()) {
        attach_to_bone(hierAttachId_, hierAttachHost_, picked);
        ImGui::CloseCurrentPopup();
    }
    ImGui::EndPopup();
}

void Editor::attach_to_bone(const std::string& id, const std::string& hostId, const std::string& bone) {
    World& w = engine_->world();
    const Entity e = w.find_by_id(id), host = w.find_by_id(hostId);
    if (e.is_null() || host.is_null()) return;
    const std::string key = "hier:attach:" + std::to_string(uiFrame_);  // one key: one undo step
    bool under = false;
    Entity nearest = kNullEntity;  // the nearest ancestor with an Animator once it hangs under the character
    for (Entity p = w.parent(e); !p.is_null(); p = w.parent(p)) under = under || p == host;
    for (Entity p = under ? w.parent(e) : host; !p.is_null() && nearest.is_null(); p = w.parent(p))
        if (w.has<Animator>(p)) nearest = p;
    Json fields = Json::object({{"bone", bone}, {"target", nearest == host ? "" : hostId}, {"enabled", true}});
    std::string err;
    CommandResult r;
    r.ok = true;
    if (!under) r = edit_command(key, "scene.set_parent", Json::object({{"id", id}, {"parent", hostId}}), &err);
    // A new attachment keeps the size the thing had: its Transform stops placing it from here on. Read after the move, which
    // rewrites the scale to be the one under the character.
    if (const Transform* t = w.get<Transform>(e); r.ok && t && !w.has<BoneAttachment>(e))
        fields["scale"] = Json::array({t->scale.x, t->scale.y, t->scale.z});
    if (r.ok)
        r = edit_command(key, "scene.set_component",
                         Json::object({{"id", id}, {"component", "BoneAttachment"}, {"fields", fields}}), &err);
    if (!r.ok) notify("Could not attach it: " + err, 2);
}

}  // namespace fa::editor
