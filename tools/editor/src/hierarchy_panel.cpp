// Hierarchy panel: the entity tree (roots and children) on the toolkit's virtual tree, its selection shared with the
// viewport (Ctrl/Cmd+click toggles, Shift+click selects the rows between), drag and drop to reparent (scene.set_parent;
// the whole selection moves when the dragged row is selected), a context menu (create child, duplicate, rename, active,
// delete) and a search box. Nothing here edits the world directly: every change is a command call through
// Editor::edit_command, the path the Console and the AI use, so undo and the scene file come with it; a command on
// several entities shares one edit key, so it is one undo step. What the tree and the search read of the World is in
// hierarchy_model.h.
#include <algorithm>
#include <iterator>
#include <utility>

#include "editor_internal.h"
#include "project_windows.h"
#include "fa/core/strings.h"
#include "fa/scene/bone_attachment.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/feedback.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/lists.h"
#include "fa/toolui/widgets/menus.h"
#include "hierarchy_model.h"
#include "level_sections.h"
#include "undo_inverse.h"

namespace fa::editor {

namespace menus = toolui::menus;
using toolui::operator""_k;

// What the toolkit's Hierarchy remembers between builds.
struct HierarchyPanel {
    HierarchyTree tree;
    HierarchySearch search;
    toolui::Selection view;  // the rows selected: the editor's selection, as the tree and the list take it
    toolui::OpenKeys open;
    std::uint64_t seenSelection = ~std::uint64_t(0);  // Selection::revision() the view shows
    std::string shownPrimary;                         // the entity the tree last scrolled to
    std::string filter;
    std::optional<std::string> rename;  // the name field of this row opens at the next build
    std::vector<menus::Item> menu;      // the context menu while it is open, else empty
    toolui::Overlay menuAt;
    bool menuKeyboard = false;
    std::string treeId;  // the node that holds the keyboard: the tree, or the list of what was found
    std::string renameFieldId, filterId, addId, levelId;
    // (entity id, its label's node) declared by the last build: every row while an autotest or an agent records, else
    // the cursor's (the keyboard's menu opens under it).
    std::vector<std::pair<std::string, std::string>> rows;
    std::vector<std::pair<std::string, std::string>> dialogNodes;  // (autotest's name, node) of the dialog
    // "Attach to bone...": the thing and the character it is offered.
    std::string attachId, attachHost, attachFilter;
    bool attaching = false;
    // Who the thing can hang from, worked out again when the entities or the thing change (and when the dialog opens).
    std::vector<Entity> hosts;
    std::vector<toolui::DropOption> hostOptions;
    std::string hostsFor;
    std::uint64_t hostsGeneration = 0, hostsList = 0, hostsRevision = 0;
    double readAt = 0.0;  // when the rows were last read from the world (the toolkit's clock)
};

namespace {

constexpr const char* kEntityDrag = "entity";

// A ready soft body in one step, with no asset: a SoftBody2D of one preset and the Shape2D that fills its outline.
// A menu item said in the person's language, found by its English too.
menus::Item menu_item(const toolui::Strings& words, const char* at, const toolui::Text& label,
                      std::function<void()> run) {
    menus::Item item = menus::action(words.resolve(label), std::move(run));
    if (words.language() != "en") item.searchAlso = words.resolve_english(label);
    item.key = item.atName = at;
    return item;
}

menus::Item menu_submenu(const toolui::Strings& words, toolui::TextKey label, std::vector<menus::Item> items) {
    menus::Item item = menus::submenu(words.resolve(label), std::move(items));
    if (words.language() != "en") item.searchAlso = words.resolve_english(label);
    return item;
}

struct SoftReady {
    const char* label;    // the name of the entity it makes
    toolui::TextKey say;  // what the menu shows
    const char *preset, *shape, *color;
    bool filled;
    float radius;
};
constexpr SoftReady kSoftReady[] = {
    {"Jelly", "editor.hierarchy.say.softJelly"_k, "jelly", "box", "#59d98ce6", true, 32},
    {"Slime", "editor.hierarchy.say.softSlime"_k, "slime", "circle", "#8ccc40f2", true, 32},
    {"Balloon", "editor.hierarchy.say.softBalloon"_k, "balloon", "circle", "#f25966ff", true, 36},
    {"Tyre", "editor.hierarchy.say.softTyre"_k, "tyre", "circle", "#292b33ff", false, 32}};

// The interaction kit as entities that work as they are (docs/XR_INTERACTION.md).
struct Interaction {
    const char* label;    // the name of the entity it makes
    toolui::TextKey say;  // what the menu shows
    const char *key, *entity;
};
constexpr Interaction kInteractions[] = {
    {"XR player", "editor.hierarchy.say.kitPlayer"_k, "player",
     R"({"components":{"Transform":{},"XROrigin":{},"XRLocomotion":{},
         "CharacterController3D":{"radius":0.25,"height":1.7,"center":[0,0.85,0]}},"children":[
         {"name":"Head","components":{"Transform":{},"Camera":{"projection":"perspective"}}},
         {"name":"Right hand","components":{"Transform":{},"XRTracked":{"track":"rightHand"},"XRGrabber":{}}},
         {"name":"Left hand","components":{"Transform":{},"XRTracked":{"track":"leftHand"},"XRGrabber":{}}},
         {"name":"Right hand model","components":{"Transform":{},"XRHand":{"hand":"right"}}},
         {"name":"Left hand model","components":{"Transform":{},"XRHand":{"hand":"left"}}}]})"},
    {"Grabbable box", "editor.hierarchy.say.kitBox"_k, "box",
     R"({"components":{"Transform":{"position":[0,1,0],"scale":[0.2,0.2,0.2]},"MeshRenderer":{"mesh":"cube"},
         "Collider3D":{},"RigidBody3D":{"mass":1},"XRGrabbable":{}}})"},
    {"Socket", "editor.hierarchy.say.kitSocket"_k, "socket",
     R"({"components":{"Transform":{"position":[0,1,0]},"XRSocket":{}}})"},
    {"Lever", "editor.hierarchy.say.kitLever"_k, "lever",
     R"({"components":{"Transform":{"position":[0,1,0]},"Collider3D":{"size":[0.06,0.4,0.06]},
         "RigidBody3D":{"mass":1},"XRMechanism":{"kind":"lever"},
         "Joint3D":{"type":"hinge","anchor":[0,-0.2,0],"axis":[1,0,0],"useLimits":true,"lowerLimit":-45,
                    "upperLimit":45}},
         "children":[{"name":"Look","components":{"Transform":{"scale":[0.06,0.4,0.06]},
                      "MeshRenderer":{"mesh":"cube"}}}]})"},
    {"Wheel", "editor.hierarchy.say.kitWheel"_k, "wheel",
     R"({"components":{"Transform":{"position":[0,1,0]},"Collider3D":{"size":[0.4,0.4,0.05]},
         "RigidBody3D":{"mass":2},"XRMechanism":{"kind":"wheel"},
         "Joint3D":{"type":"hinge","axis":[0,0,1],"useLimits":true,"lowerLimit":-180,"upperLimit":180}},
         "children":[{"name":"Look","components":{"Transform":{"scale":[0.4,0.4,0.05]},
                      "MeshRenderer":{"mesh":"cube"}}}]})"},
    {"Drawer", "editor.hierarchy.say.kitDrawer"_k, "drawer",
     R"({"components":{"Transform":{"position":[0,1,0]},"Collider3D":{"size":[0.3,0.15,0.3]},
         "RigidBody3D":{"mass":2},"XRMechanism":{"kind":"slider"},
         "Joint3D":{"type":"slider","axis":[0,0,1],"useLimits":true,"lowerLimit":0,"upperLimit":0.3}},
         "children":[{"name":"Look","components":{"Transform":{"scale":[0.3,0.15,0.3]},
                      "MeshRenderer":{"mesh":"cube"}}}]})"},
    {"Door", "editor.hierarchy.say.kitDoor"_k, "door",
     R"({"components":{"Transform":{"position":[0,1,0]},"Collider3D":{"size":[0.9,2,0.05]},
         "RigidBody3D":{"mass":10},"XRMechanism":{"kind":"door"},
         "Joint3D":{"type":"hinge","anchor":[-0.45,0,0],"axis":[0,1,0],"useLimits":true,"lowerLimit":0,
                    "upperLimit":110}},
         "children":[{"name":"Look","components":{"Transform":{"scale":[0.9,2,0.05]},
                      "MeshRenderer":{"mesh":"cube"}}}]})"},
    {"Push button", "editor.hierarchy.say.kitButton"_k, "button",
     R"({"components":{"Transform":{"position":[0,1,0]},"Collider3D":{"size":[0.1,0.04,0.1]},
         "RigidBody3D":{"mass":0.2},"XRMechanism":{"kind":"button"},
         "Joint3D":{"type":"slider","axis":[0,-1,0],"useLimits":true,"lowerLimit":0,"upperLimit":0.03}},
         "children":[{"name":"Look","components":{"Transform":{"scale":[0.1,0.04,0.1]},
                      "MeshRenderer":{"mesh":"cube"}}}]})"},
    {"Dial", "editor.hierarchy.say.kitDial"_k, "dial",
     R"({"components":{"Transform":{"position":[0,1,0]},"Collider3D":{"size":[0.1,0.1,0.04]},
         "RigidBody3D":{"mass":0.3},"XRMechanism":{"kind":"dial","steps":5},
         "Joint3D":{"type":"hinge","axis":[0,0,1],"useLimits":true,"lowerLimit":-135,"upperLimit":135}},
         "children":[{"name":"Look","components":{"Transform":{"scale":[0.1,0.1,0.04]},
                      "MeshRenderer":{"mesh":"cube"}}}]})"}};

}  // namespace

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
    fx_preview_before_command(name);         // the command (a save, an edit) must read the Text's own revealElapsed
    if (edits && timeline_.preview.posed) {  // the same for the Timeline panel's scrub preview
        timeline_unpose();
        timeline_.preview.dirty = true;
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
    // A drag over many entities writes them in one call a frame. After the first write only that call changes: what Undo
    // gives back is in the entry already, and reading it again would cost as much as the write.
    if (edits && !forceSnapshot && name == "scene.set_components" && !command_runs_on_device(name, args) &&
        lastEditKind_ == UndoEntry::Kind::Command && edit_coalesces(key, lastEditKey_, time_, lastEditTime_)) {
        if (std::optional<UndoCommand> forward = set_components_forward(world(), args);
            forward && undo_.newest_is_only(forward->target)) {
            r = engine_->commands().call(name, args);
            after_command(name, args, r);
            if (r.ok) {
                lastEditTime_ = time_;
                note_scene_edit();
                note_cells_edit();
                undo_.replace_newest(std::move(*forward));
            } else if (error) {
                *error = command_error_text(r.error);
            }
            return r;
        }
    }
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
                        notify(toolui::Text("editor.hierarchy.say.thisEditCannotBeUndone"_k, Json{{"name", name}}), 1);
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
    } else if (r.ok && (name == "script.eval" || name.starts_with("window_test.")) && pushed && sceneSwaps_ == swaps &&
               !undo_.empty() && undo_.back().kind == UndoEntry::Kind::Snapshot &&
               snapshot_state() == undo_.back().data) {
        // A script that only read, or put back what it changed, leaves no step either. (One that saved leaves the scene
        // clean.) The same for a window in a test: most of what is pressed in one changes nothing here.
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

void Editor::hierarchy_spawn(const std::string& parentId, const std::string& name, const Json& components) {
    Json args = Json::object({{"name", name}});
    if (!components.empty()) args["components"] = components;
    if (!parentId.empty()) args["parent"] = parentId;
    std::string err;
    CommandResult r = edit_command("hier:spawn:" + std::to_string(uiFrame_), "scene.spawn", args, &err);
    if (!r.ok) {
        notify(toolui::Text("editor.hierarchy.say.couldNotCreateTheEntity"_k, Json{{"err", err}}), 2);
        return;
    }
    select_id(r.result.value("id", std::string()));
}

void Editor::hierarchy_create_items(const std::string& parentId, std::vector<menus::Item>& out) {
    std::vector<menus::Item> soft;
    for (const SoftReady& ready : kSoftReady) {
        menus::Item item = menu_item(menu_words(), "", ready.say, [this, parentId, &ready] {
            Json body = Json::object({{"preset", ready.preset}, {"shape", ready.shape}});
            if (std::string_view(ready.shape) == "box")
                body["size"] = Json::array({96, 64});
            else
                body["radius"] = ready.radius;
            Json look = Json::object({{"color", ready.color}, {"filled", ready.filled}});
            if (!ready.filled) look["thickness"] = 12;
            hierarchy_spawn(parentId, ready.label, Json::object({{"SoftBody2D", body}, {"Shape2D", look}}));
        });
        item.key = ready.preset;
        item.atName = std::string("tree:ctx:softbody:") + ready.preset;
        soft.push_back(std::move(item));
    }
    menus::Item softMenu = menu_submenu(menu_words(), "editor.hierarchy.say.createSoftBody"_k, std::move(soft));
    softMenu.key = softMenu.atName = "tree:ctx:softbody";
    out.push_back(std::move(softMenu));
    if (TypeRegistry::global().find("XRGrabbable")) {  // not in a build or a project without XR
        std::vector<menus::Item> kit;
        for (const Interaction& ready : kInteractions) {
            menus::Item item = menu_item(menu_words(), "", ready.say, [this, parentId, &ready] {
                Json spec = Json::parse(ready.entity);
                spec["name"] = ready.label;
                Json args = {{"entity", std::move(spec)}};  // only `entity` takes children
                if (!parentId.empty()) args["parent"] = parentId;
                std::string err;
                CommandResult r = edit_command("hier:spawn:" + std::to_string(uiFrame_), "scene.spawn", args, &err);
                if (!r.ok)
                    notify(toolui::Text("editor.hierarchy.say.couldNotCreateTheEntity"_k, Json{{"err", err}}), 2);
                else
                    select_id(r.result.value("id", std::string()));
            });
            item.key = ready.key;
            item.atName = std::string("tree:ctx:interaction:") + ready.key;
            kit.push_back(std::move(item));
        }
        menus::Item kitMenu = menu_submenu(menu_words(), "editor.hierarchy.say.createInteraction"_k, std::move(kit));
        kitMenu.key = kitMenu.atName = "tree:ctx:interaction";
        out.push_back(std::move(kitMenu));
    }
    menus::Item panel = menu_item(menu_words(), "tree:ctx:worldpanel", "editor.hierarchy.say.createWorldPanel"_k,
                                  [this, parentId] { create_world_panel(parentId); });
    panel.key.clear();
    panel.tooltip = menu_words().resolve("editor.hierarchy.say.worldPanelTip"_k);
    out.push_back(std::move(panel));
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
        notify(toolui::Text("editor.hierarchy.say.couldNotCreateTheEntity"_k, Json{{"err", err}}), 2);
    else
        select_id(r.result.value("id", std::string()));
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
    if (!failure.empty())
        notify(toolui::Text("editor.hierarchy.say.couldNotDeleteTheEntity"_k, Json{{"failure", failure}}), 2);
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
        notify(toolui::Text(parentId.empty() ? toolui::TextKey("editor.hierarchy.say.couldNotMoveTop"_k)
                                             : toolui::TextKey("editor.hierarchy.say.couldNotMoveUnder"_k),
                            Json{{"id", failedId}, {"parent", parentId}, {"error", failure}}),
               2);
    if (moved) hierRevealId_ = dragged;
}

// ------------------------------------------------------------------------------------------------------------ the panel

bool Editor::hierarchy_shows(const std::string& id) const {
    return hierarchy_ && hierarchy_->tree.parent(id).has_value();
}

std::string Editor::hierarchy_search_text() const { return hierarchy_ ? hierarchy_->filter : std::string(); }

namespace {}  // namespace

void Editor::declare_hierarchy_panel() {
    toolui::Ui& ui = shell_->ui();
    if (!hierarchy_) hierarchy_ = std::make_shared<HierarchyPanel>();
    HierarchyPanel& h = *hierarchy_;
    h.rows.clear();
    h.renameFieldId.clear();
    if (!engine_) return;
    selection();  // Edit: what no longer exists leaves it
    World& w = world();
    const std::string area = ui.child_id("");  // "<the panel's body>/"
    h.treeId = ui.child_id(h.filter.empty() ? "tree" : "found");

    if (play_ != PlayState::Edit) {
        ui.column(
            "playing",
            toolui::Layout{.gap = toolui::Space::X2, .paddingX = toolui::Space::X4, .paddingY = toolui::Space::X4});
        toolui::BadgeProps banner;
        banner.text = "editor.hierarchy.playBanner"_k;
        banner.tone = toolui::Tone::Warning;
        toolui::badge(ui, "play", banner);
        ui.text("lost", "editor.hierarchy.playBannerTip"_k, toolui::TextLook{.wrap = true});
        ui.close();
    }

    ui.row("top", toolui::Layout{.gap = toolui::Space::X4,
                                 .paddingX = toolui::Space::X4,
                                 .paddingY = toolui::Space::X4,
                                 .align = toolui::Align::Center});
    toolui::TextFieldProps search;
    search.name = "editor.hierarchy.search"_k;
    search.value = h.filter;
    search.placeholder = "editor.hierarchy.searchHint"_k;
    search.search = true;
    search.reportsEdits = false;
    search.tooltip = "editor.hierarchy.searchTip"_k;
    search.layout.grow = 1.0f;
    search.layout.minWidth = 0.0f;
    h.filterId = ui.child_id("filter");
    const toolui::TextFieldResult typed = toolui::text_field(ui, "filter", search);
    if (typed.changed || typed.value != h.filter) {
        h.filter = typed.value;
        ui.invalidate();
    }
    toolui::ButtonProps add;
    add.name = "editor.hierarchy.add"_k;
    add.icon = toolui::Icon::Add;
    add.bare = true;
    add.tooltip = "editor.hierarchy.addTip"_k;
    h.addId = ui.child_id("add");
    if (toolui::button(ui, "add", add).clicked) hierarchy_spawn("", "New Entity");
    ui.close();

    declare_hierarchy_level();

    // The editor's selection moved elsewhere (the viewport, a command): the tree shows it.
    if (h.seenSelection != selection_.revision()) {
        h.seenSelection = selection_.revision();
        hierarchy_show_selection(selection_, h.view);
        if (selection_.primary() != h.shownPrimary && !selection_.primary().empty())
            hierRevealId_ = selection_.primary();
        h.shownPrimary = selection_.primary();
    }

    // A running game can change its entities every frame: they are read again 10 times a second at most.
    const bool hold = play_ == PlayState::Playing && hierRevealId_.empty() && ui.now() - h.readAt < 0.1;
    if (!hold) h.readAt = ui.now();
    h.tree.look(&w, h.open, hold);
    h.search.query(h.filter);
    if (h.search.step(w, HierarchySearch::kPerStep, hold)) ui.invalidate();

    const std::string primary = selection_.size() > 1 ? selection_.primary() : std::string();
    const auto content = [&](toolui::Ui& u, const toolui::RowInfo& row) {
        const Entity e = w.find_by_id(row.key);
        const EntityInfo* info = e.is_null() ? nullptr : &std::as_const(w).info(e);
        toolui::LabelProps label;
        label.text = toolui::literal_text(row.text);
        label.dim = info && !info->active;
        label.bold = row.key == primary;  // of several, the one the Inspector and the gizmo follow
        label.layout.grow = 1.0f;
        label.layout.minWidth = 0.0f;
        if (row.cursor || at_recording()) h.rows.emplace_back(row.key, u.child_id("label"));
        toolui::label(u, "label", label);
    };
    const auto drag = [&](const std::vector<std::string>& keys) -> std::optional<toolui::DragData> {
        if (keys.empty()) return std::nullopt;
        toolui::DragData data;
        data.kind = kEntityDrag;
        data.data = keys.front();
        const Entity e = w.find_by_id(keys.front());
        data.label = keys.size() > 1 ? std::to_string(keys.size()) + " entities"
                     : e.is_null()   ? keys.front()
                                     : hierarchy_label(w, e);
        return data;
    };
    const auto accept = [](const toolui::DragData& data, const toolui::DropPlace&) {
        return data.kind == kEntityDrag ? toolui::drop_accept() : toolui::drop_refuse();
    };

    toolui::ListResult r;
    bool toLevel = false;  // Up from the first row, or Home: the keyboard and the selection go to the level's
    if (h.filter.empty()) {
        toolui::TreeProps tree;
        tree.name = "editor.hierarchy.entities"_k;
        tree.model = &h.tree;
        tree.selection = &h.view;
        tree.open = &h.open;
        tree.renamable = true;
        tree.typeToFind = !vpHovered_;  // over the viewport the letters are the gizmo's (W, E, R)
        tree.rename = std::exchange(h.rename, std::nullopt);
        tree.placeholder = "editor.hierarchy.empty"_k;
        tree.content = content;
        tree.drag = drag;
        tree.accept = accept;
        tree.dropBetween = false;
        tree.above = [&] { toLevel = true; };
        tree.layout.grow = 1.0f;
        if (!hierRevealId_.empty()) ui.reveal(h.treeId, std::exchange(hierRevealId_, {}));
        r = toolui::tree(ui, "tree", tree);
    } else {
        toolui::ListProps list;
        list.name = "editor.hierarchy.found"_k;
        list.model = &h.search;
        list.selection = &h.view;
        list.renamable = true;
        list.typeToFind = !vpHovered_;
        list.rename = std::exchange(h.rename, std::nullopt);
        list.placeholder = "editor.hierarchy.noMatch"_k;
        list.content = content;
        list.drag = drag;
        list.accept = accept;
        list.dropBetween = false;
        list.dropInto = true;
        list.above = [&] { toLevel = true; };
        list.layout.grow = 1.0f;
        // What the words leave out is not waited for: while something is, a running game is read at every build.
        if (!hierRevealId_.empty()) {
            if (h.search.index_of(hierRevealId_))
                ui.reveal(h.treeId, std::exchange(hierRevealId_, {}));
            else if (h.search.done())
                hierRevealId_.clear();
        }
        r = toolui::list(ui, "found", list);
    }
    h.renameFieldId = r.renameField;

    // The space under the rows: drop an entity here to move it to the top level, right-click to create one, click to
    // deselect.
    toolui::NodeDesc strip;
    strip.role = toolui::Role::Group;
    strip.name = "editor.hierarchy.emptySpace"_k;
    strip.tooltip = "editor.hierarchy.emptySpaceTip"_k;
    strip.layout.height = 24.0f;
    strip.layout.shrink = 0.0f;
    strip.input.click = true;
    strip.input.context = true;
    const std::string stripId = ui.child_id("empty");
    ui.leaf("empty", strip);
    const toolui::Response under = ui.response(stripId);
    bool emptyMenu = under.context;
    const std::uint8_t adding =
        toolui::mods::kShift | (ui.input_settings().mac ? toolui::mods::kSuper : toolui::mods::kCtrl);
    bool pressed = false;
    if (under.clicked()) {
        pressed = true;
        if ((under.modifiers & adding) == 0) {
            select_id("");
            levelAt_.reset();
        }
    }
    std::optional<std::pair<std::string, std::string>> move;  // (dragged, new parent)
    if (const toolui::DropHover over = ui.drop_target(stripId); over.data && over.data->kind == kEntityDrag) {
        ui.drop_verdict(toolui::drop_accept());
        if (over.dropped && over.data->data.is_string()) move.emplace(over.data->data.get<std::string>(), "");
    }

    if (r.changed) {
        hierarchy_take_selection(h.view, selection_, [&](std::vector<std::string>& added) {
            if (h.filter.empty())
                hierarchy_sort_as_shown(w, added);
            else
                h.search.sort_as_shown(added);
        });
        h.seenSelection = selection_.revision();
        h.shownPrimary = selection_.primary();
    }
    if (r.dropped && r.dropped->data.data.is_string())
        move.emplace(r.dropped->data.data.get<std::string>(), r.dropped->place.key);
    if (r.renamed) {
        std::string err;
        const CommandResult done =
            edit_command("hier:rename:" + r.renamed->key, "scene.set_component",
                         field_edit_args(r.renamed->key, "EntityInfo", "name", r.renamed->value), &err);
        if (!done.ok) notify(toolui::Text("editor.hierarchy.say.couldNotRename"_k, Json{{"err", err}}), 2);
    }

    // A press gives the keyboard to the rows: the editor's frame does not do that by itself. Before the menu is declared,
    // which gives the keyboard back to where it was when it opened. A tab picked in the dock gives it to the panel too,
    // unless it is already in it (a menu that closes over a name being typed).
    if (r.context || emptyMenu) pressed = true;
    const bool picked = shell_->take_keys("hierarchy") && !ui.focus().starts_with(area);
    if (pressed || r.clicked || r.changed || r.activated || picked) ui.set_focus(h.treeId);
    if (toLevel) {
        select_level();
        ui.set_focus(h.levelId);
    }

    // The menu of a row, or of the empty space.
    if (r.context || emptyMenu) {
        const std::string row = r.context ? *r.context : std::string();
        h.menu.clear();
        h.menuKeyboard = false;
        h.menuAt = {};
        const std::optional<Vec2> pointer = ui.pointer();
        if (row.empty()) {
            h.menu.push_back(menu_item(menu_words(), "tree:ctx:new", "editor.hierarchy.say.createEmptyEntity"_k,
                                       [this] { hierarchy_spawn("", "New Entity"); }));
            menus::Item cache =
                menu_item(menu_words(), "tree:ctx:geocache", "editor.hierarchy.say.createGeometryCache"_k, [this] {
                    hierarchy_spawn("", "Geometry Cache",
                                    Json::object({{"Transform", Json::object()}, {"GeometryCache", Json::object()}}));
                });
            cache.tooltip = menu_words().resolve("editor.hierarchy.say.geometryCacheTip"_k);
            h.menu.push_back(std::move(cache));
            hierarchy_create_items("", h.menu);
        } else {
            h.menu = entity_menu_items(row);
        }
        // At the pointer, unless the keyboard asked for it and the pointer is elsewhere: then under its row.
        std::string label;
        for (const auto& [id, node] : h.rows)
            if (id == row) label = node;
        const Rect at = ui.last_rect(label.empty() ? stripId : label);
        const bool onIt =
            pointer && ui.last_rect(row.empty() ? area.substr(0, area.size() - 1) : label).contains(*pointer);
        if (onIt) {
            h.menuAt.rect = Rect{pointer->x, pointer->y, 1.0f, 1.0f};
        } else {
            h.menuAt.rect = at;
            h.menuKeyboard = true;
        }
        ui.invalidate();
    }
    if (!h.menu.empty()) {
        toolui::PopupMenuProps popup;
        popup.name = "editor.hierarchy.menu"_k;
        popup.items = h.menu;
        popup.where = h.menuAt;
        popup.keyboard = h.menuKeyboard;
        if (toolui::popup_menu(ui, "menu", popup).closed) {
            h.menu.clear();
            ui.invalidate();
        }
    }

    if (move) hierarchy_reparent(move->first, move->second);
    if (!r.remove.empty()) hierarchy_destroy_selection();

    const std::string& focus = ui.focus();
    if (focus.compare(0, area.size(), area) == 0) {
        hierFocusFrame_ = uiFrame_;
    }
}

// The level's own row, over the entities: the scene itself, which is none of them (no drag, no rename, no menu, not in
// a selection of several, counted by no list). Selected, the Inspector shows its sections (level_sections.cpp).
void Editor::declare_hierarchy_level() {
    toolui::Ui& ui = shell_->ui();
    HierarchyPanel& h = *hierarchy_;
    const LevelRowResult row = level_row(ui, level_name(), has_unsaved_scene(), level_selected());
    h.levelId = row.node;
    if (row.pressed) select_level();
    if (!row.down) return;
    const std::string first = !h.filter.empty()        ? (h.search.count() ? h.search.key(0) : std::string())
                              : h.tree.child_count("") ? h.tree.child("", 0)
                                                       : std::string();
    if (first.empty()) return;
    select_id(first);
    ui.set_focus(h.treeId);
}

// The menu of a row (the selection has it): what it does is done to the whole selection, or to the row.
std::vector<menus::Item> Editor::entity_menu_items(const std::string& id) {
    std::vector<menus::Item> out;
    World& w = world();
    const Entity e = w.find_by_id(id);
    if (e.is_null()) return out;
    // "Copy", or "Copy (3)" for what a selection of several does.
    const std::size_t count = selection_.size();
    const auto many = [count](toolui::TextKey one, toolui::TextKey several) {
        return count > 1 ? toolui::Text(several, Json{{"selected", count}}) : toolui::Text(one);
    };
    out.push_back(menu_item(menu_words(), "tree:ctx:child", "editor.hierarchy.say.createEmptyChild"_k,
                            [this, id] { hierarchy_spawn(id, "New Entity"); }));
    hierarchy_create_items(id, out);
    out.push_back(menu_item(menu_words(), "tree:ctx:duplicate",
                            many("editor.hierarchy.say.duplicate"_k, "editor.hierarchy.say.duplicateMany"_k),
                            [this] { hierarchy_duplicate_selection(); }));
    out.push_back(menu_item(menu_words(), "tree:ctx:copy",
                            many("editor.hierarchy.say.copy"_k, "editor.hierarchy.say.copyMany"_k),
                            [this] { entity_copy(); }));
    out.back().shortcut = "Mod+C";
    out.push_back(menu_item(menu_words(), "tree:ctx:cut",
                            many("editor.hierarchy.say.cut"_k, "editor.hierarchy.say.cutMany"_k),
                            [this] { entity_cut(); }));
    out.back().shortcut = "Mod+X";
    out.push_back(
        menu_item(menu_words(), "tree:ctx:paste", "editor.hierarchy.say.paste"_k, [this] { entity_paste(); }));
    out.back().shortcut = "Mod+V";
    out.back().enabled = clipboard_has_text();
    out.back().reason = menu_words().resolve("editor.hierarchy.say.clipboardHoldsNoText"_k);
    out.push_back(menu_item(menu_words(), "tree:ctx:rename", "editor.hierarchy.say.rename"_k, [this, id] {
        hierarchy_->rename = id;
        shell_->ui().invalidate();
    }));
    out.back().shortcut = "F2";
    const bool active = std::as_const(w).info(e).active;
    out.push_back(menu_item(menu_words(), "tree:ctx:active", "editor.hierarchy.say.active"_k, [this, id, active] {
        std::string err;
        const CommandResult r = edit_command("hier:active:" + id, "scene.set_component",
                                             field_edit_args(id, "EntityInfo", "active", !active), &err);
        if (!r.ok) notify(toolui::Text("editor.hierarchy.say.couldNotChangeActive"_k, Json{{"err", err}}), 2);
    }));
    out.back().checked = active;
    out.push_back(menu_item(menu_words(), "tree:ctx:attach", "editor.hierarchy.say.attachToBone"_k, [this, id] {
        hierarchy_->attachId = id;
        hierarchy_->attachHost.clear();
        hierarchy_->attachFilter.clear();
        hierarchy_->attaching = true;
        hierarchy_->hostsFor.clear();
        shell_->ui().invalidate();
    }));
    if (!w.parent(e).is_null()) {
        out.push_back(
            menu_item(menu_words(), "tree:ctx:unparent", "editor.hierarchy.say.moveToTheTopLevel"_k, [this, id] {
                std::string err;
                const CommandResult r = edit_command("hier:parent:" + std::to_string(uiFrame_), "scene.set_parent",
                                                     Json::object({{"id", id}, {"parent", nullptr}}), &err);
                if (!r.ok) notify(toolui::Text("editor.hierarchy.say.couldNotMoveTheEntity"_k, Json{{"err", err}}), 2);
            }));
    }
    out.push_back(menus::separator());
    out.push_back(menu_item(menu_words(), "tree:ctx:delete",
                            many("editor.hierarchy.say.delete"_k, "editor.hierarchy.say.deleteMany"_k),
                            [this] { hierarchy_destroy_selection(); }));
    out.back().shortcut = "Delete";
    if (projectWindows_) {  // the project's own (tools/actions)
        std::vector<menus::Item> own = projectWindows_->action_items("hierarchy", {selection_.ids(), {}});
        if (!own.empty()) out.push_back(menus::separator());
        std::move(own.begin(), own.end(), std::back_inserter(out));
    }
    return out;
}

// "Attach to bone...": a character and one of its bones, roles or sockets.
void Editor::declare_hierarchy_dialog() {
    if (!hierarchy_ || !shell_) return;
    HierarchyPanel& h = *hierarchy_;
    if (!h.menu.empty() && !shell_->shown("hierarchy")) h.menu.clear();
    if (!h.attaching || !engine_) return;
    toolui::Ui& ui = shell_->ui();
    World& w = world();
    const Entity e = w.find_by_id(h.attachId);
    if (e.is_null()) {
        h.attaching = false;
        return;
    }
    // Who it can hang from: every entity with a glTF model that does not hang from the thing itself.
    std::vector<Entity>& hosts = h.hosts;
    if (h.hostsFor != h.attachId || h.hostsGeneration != w.scene_generation() || h.hostsList != w.list_revision()) {
        h.hostsFor = h.attachId;
        h.hostsGeneration = w.scene_generation();
        h.hostsList = w.list_revision();
        ++h.hostsRevision;
        hosts.clear();
        const auto offer = [&](Entity host) {
            for (Entity p = host; !p.is_null(); p = w.parent(p))
                if (p == e) return;
            if (!skinned_model_path(w, host).empty()) hosts.push_back(host);
        };
        w.each<Animator>([&](Entity host, Animator&) { offer(host); });
        w.each<MeshRenderer>([&](Entity host, MeshRenderer&) {
            if (!w.has<Animator>(host)) offer(host);
        });
        h.hostOptions.clear();
        for (const Entity each : hosts) {
            const std::string& name = std::as_const(w).info(each).name;
            h.hostOptions.push_back(
                {.key = w.id_of(each), .name = toolui::literal_text(name.empty() ? w.id_of(each) : name)});
        }
    }

    toolui::DialogProps props;
    props.title = "editor.hierarchy.attachTitle"_k;
    props.buttons = {{.key = "cancel", .name = "editor.hierarchy.cancel"_k, .cancel = true}};
    props.layout.width = 340.0f;
    toolui::DialogResult dialog = toolui::dialog_begin(ui, "editor/attach", props);
    std::string picked;
    std::vector<std::pair<std::string, std::string>> tracked;  // (autotest's name, node)
    if (hosts.empty()) {
        tracked.emplace_back("tree:attach:none", ui.child_id("none"));
        ui.text("none", "editor.hierarchy.attachNone"_k, toolui::TextLook{.wrap = true});
    } else {
        Entity host = w.find_by_id(h.attachHost);
        if (std::find(hosts.begin(), hosts.end(), host) == hosts.end()) {
            host = hosts.front();  // the character it hangs under already, else the first one
            for (Entity p = w.parent(e); !p.is_null(); p = w.parent(p))
                if (std::find(hosts.begin(), hosts.end(), p) != hosts.end()) {
                    host = p;
                    break;
                }
            h.attachHost = w.id_of(host);
        }
        toolui::DropDownProps character;
        character.name = "editor.hierarchy.character"_k;
        character.options = h.hostOptions;
        character.revision = h.hostsRevision;
        character.value = h.attachHost;
        tracked.emplace_back("tree:attach:host", ui.child_id("host"));
        if (at_recording()) {  // its options while the list is open: the rows of drop_down's popup
            const std::string rows = ui.child_id("host.list") + "/rows/o:";
            for (const toolui::DropOption& option : h.hostOptions)
                tracked.emplace_back("tree:attach:host:" + option.key, rows + option.key);
        }
        const toolui::DropDownResult chosen = toolui::drop_down(ui, "host", character);
        if (chosen.changed) h.attachHost = chosen.value;

        toolui::TextFieldProps filter;
        filter.name = "editor.hierarchy.attachFilter"_k;
        filter.value = h.attachFilter;
        filter.placeholder = "editor.hierarchy.attachFilter"_k;
        filter.search = true;
        filter.reportsEdits = false;
        tracked.emplace_back("tree:attach:filter", ui.child_id("filter"));
        const toolui::TextFieldResult typed = toolui::text_field(ui, "filter", filter);
        h.attachFilter = typed.value;

        ui.scroll("places", toolui::Layout{.height = 220.0f, .shrink = 1.0f});
        const Result<AttachNames> names = model_attach_names(w, w.find_by_id(h.attachHost));
        if (!names) {
            ui.text("error", toolui::literal_text(names.error().message), toolui::TextLook{.wrap = true});
        } else {
            const std::string wanted = to_lower(h.attachFilter);
            const auto group = [&](std::string_view key, const toolui::Text& title,
                                   const std::vector<std::string>& list) {
                bool titled = false;
                for (const std::string& name : list) {
                    if (to_lower(name).find(wanted) == std::string::npos) continue;
                    if (!titled) ui.text(std::string(key) + ":title", title, toolui::TextLook{.bold = true});
                    titled = true;
                    toolui::ButtonProps place;
                    place.name = toolui::literal_text(name);
                    const std::string node = std::string(key) + ":" + name;
                    tracked.emplace_back("tree:attach:bone:" + name, ui.child_id(node));
                    if (toolui::button(ui, node, place).clicked) picked = name;
                }
            };
            group("socket", "editor.hierarchy.sockets"_k, names->sockets);
            group("bone", "editor.hierarchy.bones"_k, names->bones);
            group("role", "editor.hierarchy.roles"_k, names->roles);
        }
        ui.close();
    }
    toolui::dialog_end(ui, props, dialog);
    h.dialogNodes = std::move(tracked);
    if (!picked.empty()) attach_to_bone(h.attachId, h.attachHost, picked);
    if (!picked.empty() || !dialog.chosen.empty()) {
        h.attaching = false;
        ui.invalidate();
    }
}

void Editor::track_hierarchy() {
    if (!at_recording() || !shell_ || !hierarchy_ || shell_->stage()) return;
    const HierarchyPanel& h = *hierarchy_;
    toolui::Ui& ui = shell_->ui();
    const auto of = [&](const char* name, const std::string& node) {
        if (ui.find(node)) at_track_node(name, node);
    };
    // The rows on screen, under the names the autotest and the agents have always used.
    for (const auto& [id, node] : h.rows)
        if (const toolui::Node* label = ui.find(node); label && label->parent != toolui::kNoNode)
            at_track_node("tree:" + id, std::string(ui.node(label->parent).id));
    if (h.attaching)
        for (const auto& [name, node] : h.dialogNodes) of(name.c_str(), node);
    const std::string area = h.treeId.substr(0, h.treeId.rfind('/') + 1);
    of("tree:filter", h.filterId);
    of("tree:add", h.addId);
    of("tree:empty", area + "empty");
    of("tree:level", h.levelId);
    of("tree:rename:text", h.renameFieldId);
    at_track_menu(h.menu);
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
    if (!r.ok) notify(toolui::Text("editor.hierarchy.say.couldNotAttachIt"_k, Json{{"err", err}}), 2);
}

}  // namespace fa::editor
