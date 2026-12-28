// Post-processing in the Inspector: the section of an entity with a Camera or a PostProcess, and of the level's row. It
// shows the stack a camera draws, in the order its effects run. Every effect shows whether it runs, what this renderer
// draws of it (the render.supports table: unsupported, with the reason), and its fields with the source of each value
// (the camera's own PostProcess, or a volume). Nothing here edits the world directly: an edit is a postprocess.set call
// and a preset button a postprocess.apply_preset call, both through Editor::edit_command (the path of the Console and the
// AI, one undo step each), on the camera's own PostProcess or on the volume chosen as the edit target. The A/B checkbox
// turns the stack off in the renderer (Renderer::set_post_bypass) and changes no data. The stack shown is
// `postprocess.get {resolved: true}`: the same one the renderer draws, computed on the CPU (render::post_stack_report
// called directly: a command call at every build would reach the console and the MCP history through the command
// interceptor).
#include <algorithm>
#include <cmath>
#include <format>
#include <functional>
#include <utility>

#include "edit_host.h"
#include "editor_internal.h"
#include "fa/core/reflect.h"
#include "fa/core/strings.h"
#include "fa/render/post_custom.h"
#include "fa/render/post_report.h"
#include "fa/render/renderer.h"
#include "fa/runtime/postprocess_presets.h"
#include "fa/scene/camera_query.h"
#include "fa/scene/postprocess.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/menus.h"
#include "inspector_drawers.h"
#include "inspector_model.h"
#include "postfx_custom.h"
#include "tool_parts.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::Text;
using toolui::operator""_k;

namespace {

constexpr const char* kPassDrag = "postfxPass";

// What the renderer says about one effect: supported, or why not (one sentence naming the backend or the GPU).
struct EffectSupport {
    bool known = false;
    bool supported = true;
    std::string status;
};

EffectSupport support_of(const Json& table, const std::string& effect) {
    EffectSupport s;
    if (!table.is_object() || !table.contains("features")) return s;
    for (const Json& f : table["features"]) {
        if (!f.is_object() || f.value("name", std::string()) != effect) continue;
        s.known = true;
        s.supported = f.value("supported", false);
        s.status = f.value("status", std::string());
        break;
    }
    return s;
}

const Json* effect_entry(const Json& report, const std::string& effect) {
    if (!report.is_object() || !report.contains("resolved")) return nullptr;
    const Json& r = report["resolved"];
    if (!r.is_object() || !r.contains("effects")) return nullptr;
    for (const Json& e : r["effects"])
        if (e.value("name", std::string()) == effect) return &e;
    return nullptr;
}

// A line of text in one of the theme's colours.
void say(toolui::Ui& ui, std::string_view key, const Text& text, toolui::ColorRole ink, const Text& tooltip = {}) {
    toolui::NodeDesc desc;
    desc.kind = "label";
    desc.role = toolui::Role::Text;
    desc.text = text;
    desc.tooltip = tooltip;
    desc.input.hover = !tooltip.empty();
    desc.look.tabular = true;
    desc.decor.ink = ink;
    desc.layout.shrink = 1.0f;
    ui.leaf(key, desc);
}

// The name of a fold that is a row of its own: a chevron and the name, taking what the row leaves.
toolui::Response fold_name(toolui::Ui& ui, std::string_view key, const std::string& name, bool open, bool draggable,
                           bool dim, const Text& tooltip) {
    const std::string id = ui.child_id(key);
    const toolui::Response response = ui.response(id);
    toolui::NodeDesc row;
    row.kind = "row";
    row.role = toolui::Role::Toggle;
    row.name = literal_text(name);
    row.value = open;
    row.tooltip = tooltip;
    row.input.click = row.input.focus = row.input.hover = true;
    row.input.drag = draggable;
    row.decor.skin = toolui::Skin::Row;
    row.decor.ring = true;
    row.layout.direction = toolui::Direction::Row;
    row.layout.height = ui.theme().size(toolui::Size::Control);
    row.layout.gap = toolui::Space::X6;
    row.layout.align = toolui::Align::Center;
    row.layout.grow = 1.0f;
    row.layout.minWidth = 96.0f;
    ui.open(key, row);
    toolui::NodeDesc chevron;
    chevron.kind = "icon";
    chevron.layout.width = chevron.layout.height = ui.theme().iconSize;
    chevron.layout.shrink = 0.0f;
    chevron.decor.icon = open ? toolui::Icon::ChevronDown : toolui::Icon::ChevronRight;
    chevron.decor.ink = toolui::ColorRole::TextDim;
    ui.leaf("icon", chevron);
    say(ui, "text", literal_text(name), dim ? toolui::ColorRole::TextDim : toolui::ColorRole::Text);
    ui.close();
    if (response.clicked()) ui.set_focus(id);
    return response;
}

void flip(std::set<std::string>& set, const std::string& key) {
    if (!set.erase(key)) set.insert(key);
}

}  // namespace

const Json& postfx_strings() {
    static const Json table = Json::parse(R"json({"editor": {"postfx": {
        "about": "The post-processing a camera draws: every effect in the order it runs, looks, and your own passes",
        "camera": "Camera",
        "cameraTip": "The camera whose stack is shown: the one the game draws first (the active primary camera with the lowest depth), or any other Camera of the scene.",
        "mainCamera": "Main camera",
        "mainCameraId": "Main camera ({id})",
        "ab": "Stack off (A/B)",
        "abTip": "Draws the game without any post-processing (no PostProcess component) to compare it with the stack on. It changes no data and is not saved; it ends when this section is folded or not shown. While it is on, every capture of the game (game.screenshot, render.inspect, the captures an AI asks for) shows the picture without the stack too.",
        "edit": "Edit",
        "editTip": "Where the switches, fields and presets below write: the PostProcess of the camera (added when it has none), or one of the volumes of the scene (an entity with a PostProcess and no Camera: create one with postprocess.set).",
        "own": "The camera's own",
        "volume": "Volume {id}",
        "looks": "Looks",
        "keep": "Keep other effects",
        "keepTip": "Off: a look replaces every effect of the edit target with exactly its own. On: it only sets the effects it names.",
        "noTarget": "There is no camera to edit: add a Camera to the scene, or choose a volume as the edit target.",
        "runs": {"one": "{count} effect runs{on}", "other": "{count} effects run{on}"},
        "layer": "{from}: strength {strength} (weight {weight}){priority}",
        "nothing": "No PostProcess reaches this camera: pick a look or switch an effect on.",
        "on": "{effect} on",
        "switchOwn": "Switch {effect} on or off in the edit target (the camera's own PostProcess).",
        "switchVolume": "Switch {effect} on or off in the edit target (volume {id}).",
        "blocked": "{effect} is not drawn here: {why}\nIts fields are stored and saved with the scene.",
        "blockedField": "This renderer does not draw the effect.",
        "running": "running",
        "runningTip": "The stack the camera draws runs this effect.",
        "notRunning": "on here, not running",
        "notRunningTip": "The edit target switches it on, but the camera's stack does not run it: the target is a volume the camera is not inside, or a layer too weak to switch it.",
        "off": "off",
        "unsupported": "unsupported",
        "custom": "Custom passes ({count})",
        "customTip": "Your own full-screen passes: kind \"post\" materials drawn between the built-in effects (PostProcess.customPasses; docs/shaders/SHADERS_POST.md). Every change below is one postprocess.set call and one undo step.",
        "others": {"one": "{count} more pass comes from another layer (see the resolved stack).", "other": "{count} more passes come from other layers (see the resolved stack)."},
        "add": "Add a post material...",
        "addName": "Add a pass",
        "addTip": "Adds a pass at the end of the list, at the default position (before the tonemap). The material must have \"kind\": \"post\" (docs/shaders/SHADERS_POST.md).",
        "addFull": "A stack holds at most 8 custom passes: remove one first.",
        "noMaterials": "No materials in the project (docs/shaders/SHADERS_POST.md).",
        "noPasses": "No custom passes on this edit target.",
        "passOn": "Draw {name}",
        "passOnTip": "Draws this pass (off: it stays in the list and draws nothing).",
        "passTip": "Drag onto another pass to move it there.",
        "skipped": "skipped",
        "skippedTip": "The renderer skipped this pass: the material is missing, is not a \"post\" material or cannot be drawn here. The log says why.",
        "buildError": "Build error: {error}",
        "up": "Up",
        "upTip": "Moves the pass earlier: passes at the same position run in list order, each reading the picture the one before wrote.",
        "upFirst": "It is the first pass already.",
        "down": "Down",
        "downTip": "Moves the pass later.",
        "downLast": "It is the last pass already.",
        "remove": "Remove",
        "removeTip": "Removes the pass from the list (Edit > Undo brings it back). The material file is not touched.",
        "position": "Position",
        "positionTip": "Where in the frame the pass runs: before or after a built-in effect. Up to \"before:tonemap\" the pass reads scene-linear colour (the positions before the exposure, the lens effects and the tonemap are the same place, after the bloom); from \"after:tonemap\" on it reads the display-referred, sRGB-encoded picture between two screen effects (the colour grading, vignette, sharpen, outline, posterize, film grain), and the final pass is drawn in two pieces there.",
        "material": "Material",
        "materialTip": "The kind \"post\" material this pass draws. Changing it drops the params set below."
    }}})json");
    return table;
}

bool Editor::postfx_fits(Entity e) {
    return engine_ && !e.is_null() && world().alive(e) && (world().has<Camera>(e) || world().has<PostProcess>(e));
}

// Every frame: what ends with the section (the A/B switch), and when it must be built again.
void Editor::update_postfx_section() {
    if (!engine_) return;
    bool inSight = postFx_.sectionOpen && postFx_.shownFor && showInspector_ && shell_ && shell_->shown("inspector");
    if (inSight) {
        if (postFx_.shownFor->empty()) {
            inSight = level_selected();
        } else {
            inSight = selection_peek().size() == 1 && selection_peek().primary() == *postFx_.shownFor &&
                      postfx_fits(selected());
        }
    }
    if (!inSight) {
        if (postFx_.bypassSet) postfx_release();
        return;
    }
    // A switch of the renderer that was recreated (a lost device) is set again.
    if (postFx_.bypassSet && engine_->renderer() && !engine_->renderer()->post_bypass())
        engine_->renderer()->set_post_bypass(true);
    std::size_t shown = 0;
    const auto mix = [&shown](std::size_t value) { shown ^= value + 0x9E3779B9u + (shown << 6) + (shown >> 2); };
    mix(static_cast<std::size_t>(world().revision()));
    mix(static_cast<std::size_t>(world().scene_generation()));
    mix(static_cast<std::size_t>(sceneEdits_));
    mix(static_cast<std::size_t>(undo_depth()));
    mix(static_cast<std::size_t>(files_revision()));
    mix(static_cast<std::size_t>(play_));
    mix(std::hash<std::string>{}(postFx_.error));
    mix(std::hash<std::string>{}(postFx_.note));
    // While the game runs a script may change the stack with no edit: looked at twice a second.
    if (play_ == PlayState::Playing) {
        mix(static_cast<std::size_t>(std::floor(time_ * 2.0)));
        wake_in(0.5, "postfx");
    }
    if (shown != postFx_.shown) {
        postFx_.shown = shown;
        shell_->ui().invalidate();
        wake_in(0.0, "inspector");
    }
}

std::string Editor::postfx_target_id() {
    if (!postFx_.target.empty()) return postFx_.target;
    return postFx_.report.is_object() ? postFx_.report.value("id", std::string()) : std::string();
}

bool Editor::postfx_edit(const Json& fields, bool ownStep, int entry) {
    const std::string id = postfx_target_id();
    postFx_.error.clear();
    if (id.empty()) {
        postFx_.error = shell_ ? shell_->ui().strings().resolve("editor.postfx.noTarget"_k) : std::string();
        return false;
    }
    std::string key = "postfx:" + id + ":";
    for (auto it = fields.begin(); it != fields.end(); ++it) key += it.key() + ",";
    if (entry >= 0) key += "#" + std::to_string(entry) + ",";  // a drag on one custom pass never merges into another's
    if (ownStep) key += std::to_string(uiFrame_);
    std::string err;
    const CommandResult r = edit_command(key, "postprocess.set", Json::object({{"id", id}, {"fields", fields}}), &err);
    if (!r.ok) postFx_.error = err;
    return r.ok;
}

bool Editor::postfx_preset(const std::string& name) {
    const std::string id = postfx_target_id();
    postFx_.error.clear();
    postFx_.note.clear();
    if (id.empty()) {
        postFx_.error = shell_ ? shell_->ui().strings().resolve("editor.postfx.noTarget"_k) : std::string();
        return false;
    }
    std::string err;
    const CommandResult r =
        edit_command("postfx:preset:" + std::to_string(uiFrame_), "postprocess.apply_preset",
                     Json::object({{"id", id}, {"preset", name}, {"keep", postFx_.keepOthers}}), &err);
    if (!r.ok) {
        postFx_.error = err;
        return false;
    }
    if (r.result.is_object() && r.result.contains("note") && r.result["note"].is_string())
        postFx_.note = r.result["note"].get<std::string>();
    if (r.result.is_object() && r.result.contains("notDrawn") && r.result["notDrawn"].is_array() &&
        !r.result["notDrawn"].empty()) {
        postFx_.note += " Not drawn:";
        for (const Json& n : r.result["notDrawn"]) postFx_.note += " " + n.value("effect", std::string());
        postFx_.note += ".";
    }
    return true;
}

void Editor::postfx_release() {
    if (postFx_.bypassSet && engine_ && engine_->renderer()) engine_->renderer()->set_post_bypass(false);
    if (postFx_.bypassSet) scenePicture_.touch();  // the renderer's switch is not part of the world
    postFx_.bypassSet = false;
    postFx_.compare = false;
}


void Editor::declare_postfx_section(toolui::Ui& ui, InspectorHost& base, const InspectorDrawers& drawers,
                                    const std::string& entity) {
    const TypeInfo* type = TypeRegistry::global().of<PostProcess>();
    if (!engine_ || !type) return;
    World& w = world();

    // Another entity: its camera's stack, or the volume it is.
    if (!postFx_.shownFor || *postFx_.shownFor != entity) {
        postFx_.shownFor = entity;
        const Entity e = entity.empty() ? kNullEntity : w.find_by_id(entity);
        const bool volume = !e.is_null() && !w.has<Camera>(e);
        postFx_.camera = e.is_null() || volume ? std::string() : entity;
        postFx_.target = volume ? entity : std::string();
        postFx_.error.clear();
        postFx_.note.clear();
        postFx_.open.erase("custom");
    }

    const auto named = [&](std::string_view name, const std::string& node, bool enabled = true) {
        base.named(std::string(name), node, enabled);
    };
    toolui::SectionProps head;
    head.name = "editor.panel.postFx"_k;
    head.tooltip = "editor.postfx.about"_k;
    head.open = postFx_.sectionOpen;
    named("postfx:section", ui.child_id("fold") + "/header");
    const toolui::SectionResult section = toolui::section_begin(ui, "fold", head);
    if (section.changed) {
        postFx_.sectionOpen = section.open;
        ui.invalidate();
    }
    if (!section.open) {
        toolui::section_end(ui, section);
        return;
    }

    // The cameras and the volumes of the scene, as they are now.
    std::vector<std::string> cameras, volumes;
    w.each<Camera>([&](Entity e, Camera&) { cameras.push_back(w.id_of(e)); });
    w.each<PostProcess>([&](Entity e, PostProcess&) {
        if (!std::as_const(w).get<Camera>(e)) volumes.push_back(w.id_of(e));
    });
    if (!postFx_.camera.empty() && std::find(cameras.begin(), cameras.end(), postFx_.camera) == cameras.end())
        postFx_.camera.clear();  // the camera was deleted
    if (!postFx_.target.empty() && std::find(volumes.begin(), volumes.end(), postFx_.target) == volumes.end())
        postFx_.target.clear();  // the volume was deleted or lost its PostProcess
    // The chosen camera, or the main one (the renderer's own choice). No command call: nothing is logged.
    Entity cam = kNullEntity;
    if (!postFx_.camera.empty())
        cam = w.find_by_id(postFx_.camera);
    else if (const std::vector<Entity> cams = rendering_cameras(w); !cams.empty())
        cam = cams.front();
    const std::string cameraId = cam.is_null() ? std::string() : w.id_of(cam);
    postFx_.report = Json::object({{"id", cameraId}, {"resolved", render::post_stack_report(w, cam)}});
    if (postFx_.support.is_null() || time_ - postFx_.supportAt > 3.0) {
        const Renderer* r = engine_->renderer();
        postFx_.support = r ? r->supports_report() : Json::object();
        postFx_.supportAt = time_;
    }
    const Json& resolved = postFx_.report["resolved"];

    const std::string targetId = postfx_target_id();
    const Entity targetEntity = targetId.empty() ? kNullEntity : w.find(targetId);
    const bool targetHas = !targetEntity.is_null() && std::as_const(w).get<PostProcess>(targetEntity) != nullptr;
    const Json ownJson = targetHas ? component_to_json(w, targetEntity, *type, true, false) : Json::object();
    Json read = Json::array({postFx_.report, ownJson});
    if (read != postFx_.read) {
        postFx_.read = std::move(read);
        ++postFx_.readAt;
    }
    // A draft typed for one entity is never written to another.
    ui.edit_target("postfx:" + std::to_string(w.scene_generation()) + ":" + targetId);

    // ------------------------------------------------------------------------------------------------ controls
    const auto drop = [&](std::string_view key, const Text& name, const std::vector<toolui::DropOption>& options,
                          const std::string& value, const Text& tooltip, std::string_view agent) {
        tool_row(ui, std::string(key) + "-row", name);
        toolui::DropDownProps props;
        props.name = name;
        props.options = options;
        props.value = value;
        props.tooltip = tooltip;
        props.layout = tool_field_layout();
        named(agent, ui.child_id(key));
        const toolui::DropDownResult r = toolui::drop_down(ui, key, props);
        ui.close();
        return r;
    };
    {
        std::vector<toolui::DropOption> options;
        options.push_back({.key = "@main",
                           .name = cameraId.empty() || !postFx_.camera.empty()
                                       ? Text("editor.postfx.mainCamera"_k)
                                       : Text("editor.postfx.mainCameraId"_k, Json{{"id", cameraId}})});
        for (const std::string& c : cameras) options.push_back({.key = c, .name = literal_text(c)});
        const auto r = drop("camera", "editor.postfx.camera"_k, options,
                            postFx_.camera.empty() ? std::string("@main") : postFx_.camera,
                            "editor.postfx.cameraTip"_k, "postfx:camera");
        if (r.changed) {
            postFx_.camera = r.value == "@main" ? std::string() : r.value;
            ui.invalidate();
        }
    }
    bool compare = postFx_.compare;
    named("postfx:ab", ui.child_id("ab"));
    if (tool_check(ui, "ab", "editor.postfx.ab"_k, compare, "editor.postfx.abTip"_k)) {
        postFx_.compare = compare;
        if (Renderer* renderer = engine_->renderer()) {
            renderer->set_post_bypass(compare);
            postFx_.bypassSet = compare;
            scenePicture_.touch();
        }
        ui.invalidate();
    }
    {
        std::vector<toolui::DropOption> options;
        options.push_back({.key = "@own", .name = "editor.postfx.own"_k});
        for (const std::string& v : volumes)
            options.push_back({.key = v, .name = Text("editor.postfx.volume"_k, Json{{"id", v}})});
        const auto r = drop("edit", "editor.postfx.edit"_k, options,
                            postFx_.target.empty() ? std::string("@own") : postFx_.target, "editor.postfx.editTip"_k,
                            "postfx:target");
        if (r.changed) {
            postFx_.target = r.value == "@own" ? std::string() : r.value;
            ui.invalidate();
        }
    }

    // ------------------------------------------------------------------------------------------------ presets
    ui.row("looks-row", panel_wrapping_row());
    panel_label(ui, "editor.postfx.looks"_k, "label", 84.0f);
    named("postfx:keep", ui.child_id("keep"));
    tool_check(ui, "keep", "editor.postfx.keep"_k, postFx_.keepOthers, "editor.postfx.keepTip"_k);
    ui.close();
    ui.row("presets", panel_wrapping_row());
    for (const PostPreset& p : postprocess_presets()) {
        named("postfx:preset:" + p.name, ui.child_id(p.name));
        if (tool_button(ui, p.name, literal_text(p.name), literal_text(p.doc))) {
            postfx_preset(p.name);
            ui.invalidate();
        }
    }
    ui.close();
    if (!postFx_.error.empty()) {
        named("postfx:error", ui.child_id("error"));
        panel_note(ui, "error", literal_text(postFx_.error), true);
    }
    if (!postFx_.note.empty()) panel_note(ui, "note", literal_text(postFx_.note), false, true, false);

    // ------------------------------------------------------------------------------------------------ layers
    const std::string backend =
        postFx_.support.is_object() ? postFx_.support.value("backendLabel", std::string()) : std::string();
    panel_note(ui, "count",
               Text("editor.postfx.runs"_k, Json{{"count", resolved.value("count", 0)},
                                                 {"on", backend.empty() ? std::string() : " on " + backend}}),
               false, true, false);
    bool anyLayer = false;
    if (resolved.contains("layers") && resolved["layers"].is_array()) {
        int i = 0;
        for (const Json& l : resolved["layers"]) {
            anyLayer = true;
            const std::string from = l.value("from", std::string());
            const std::string priority =
                l.contains("priority") ? ", priority " + std::to_string(l.value("priority", 0)) : std::string();
            say(ui, "layer-" + std::to_string(i++),
                Text("editor.postfx.layer"_k,
                     Json{{"from", from},
                          {"strength", std::format("{:.2f}", l.value("strength", 0.0))},
                          {"weight", std::format("{:.2f}", l.value("weight", 0.0))},
                          {"priority", priority}}),
                from == "own" ? toolui::ColorRole::Ok : toolui::ColorRole::TextDim);
        }
    }
    if (resolved.value("count", 0) == 0 && !anyLayer) panel_note(ui, "nothing", "editor.postfx.nothing"_k);

    // ------------------------------------------------------------------------------------------------ effects
    DefaultObject defaults(*type);
    const auto own_value = [&](const FieldInfo& f) {
        if (ownJson.contains(f.name)) return ownJson[f.name];
        return field_to_json(f, defaults.get());
    };
    // Of every field drawn below: what it shows, which an edit of some numbers of a vector keeps.
    auto values = std::make_shared<Json>(Json::object());
    const auto apply = [this, values](const std::string& field, const InspectorChange& change) {
        if (change.value) {
            Json next = *change.value;
            if (change.parts != 0 && next.is_array() && values->contains(field) && values->at(field).is_array() &&
                values->at(field).size() == next.size())
                for (std::size_t i = 0; i < next.size(); ++i)
                    if ((change.parts & (1u << i)) == 0) next[i] = values->at(field)[i];
            postfx_edit(Json::object({{field, next}}));
        }
        if (change.done) lastEditKey_.clear();  // what comes next is another undo step
    };
    EditHost host(base, apply, [](const std::string& name) {
        constexpr std::string_view kPrefix = "insp:postfx.";
        return name.starts_with(kPrefix) ? "postfx:field:" + name.substr(kPrefix.size()) : name;
    });

    for (int e = 0; e < kPostEffectCount; ++e) {
        const std::string effect(kPostEffectOrder[std::size_t(e)]);
        const std::string enabledName = effect + "Enabled";
        const FieldInfo* enabledField = type->field(enabledName);
        if (!enabledField) continue;
        const Json* entry = effect_entry(postFx_.report, effect);
        // The view under a Water is on by default and drawn for a camera that no PostProcess reaches too (it has no
        // stack to run it).
        const bool noStack = !resolved.contains("layers") || resolved["layers"].empty();
        const bool running = (entry && entry->value("enabled", false)) || (effect == "underwater" && noStack);
        const Json ownEnabled = own_value(*enabledField);
        const bool ownOn = ownEnabled.is_boolean() && ownEnabled.get<bool>();
        const EffectSupport support = support_of(postFx_.support, effect);
        const bool blocked = support.known && !support.supported;  // unsupported on this GPU or backend
        const bool locked = blocked && !ownOn;
        const bool open = postFx_.open.contains(effect);

        // The switch writes <effect>Enabled of the edit target. An effect this renderer does not draw cannot be
        // switched on, but one that a look switched on can be switched off.
        ui.row("fx-" + effect, panel_wrapping_row());
        toolui::CheckboxProps on;
        on.name = Text("editor.postfx.on"_k, Json{{"effect", effect}});
        on.hideName = true;
        on.value = ownOn ? toolui::CheckState::On : toolui::CheckState::Off;
        on.enabled = !locked;
        const Text blockedWhy("editor.postfx.blocked"_k, Json{{"effect", effect}, {"why", support.status}});
        on.reason = blockedWhy;
        on.tooltip = postFx_.target.empty()
                         ? Text("editor.postfx.switchOwn"_k, Json{{"effect", effect}})
                         : Text("editor.postfx.switchVolume"_k, Json{{"effect", effect}, {"id", postFx_.target}});
        named("postfx:on:" + effect, ui.child_id("on"), !locked);
        if (const toolui::CheckResult r = toolui::checkbox(ui, "on", on); r.changed) {
            postfx_edit(Json::object({{enabledName, r.checked}}));
            lastEditKey_.clear();
            ui.invalidate();
        }
        named("postfx:open:" + effect, ui.child_id("name"));
        if (fold_name(ui, "name", effect, open, false, locked, {}).clicked()) {
            flip(postFx_.open, effect);
            ui.invalidate();
        }
        const bool unsupported = support.known && !support.supported;
        if (running)
            say(ui, "status", "editor.postfx.running"_k, toolui::ColorRole::Ok, "editor.postfx.runningTip"_k);
        else if (ownOn)
            say(ui, "status", "editor.postfx.notRunning"_k, toolui::ColorRole::Text, "editor.postfx.notRunningTip"_k);
        else
            say(ui, "status", "editor.postfx.off"_k, toolui::ColorRole::TextDim);
        if (unsupported)
            say(ui, "unsupported", "editor.postfx.unsupported"_k, toolui::ColorRole::Danger,
                literal_text(support.status));
        ui.close();
        if (!open) continue;

        ui.column("fields-" + effect, toolui::Layout{.shrink = 0.0f, .gap = toolui::Space::X4});
        const Json* fields = entry && entry->contains("fields") ? &(*entry)["fields"] : nullptr;
        for (const FieldInfo& f : type->fields) {
            if (post_field_effect(f.name) != e || f.name == enabledName) continue;
            // What the camera draws when the effect runs, else what the edit target holds (it is edited either way).
            Json shownValue = own_value(f);
            std::string from = running ? "default" : "not running";
            if (fields && fields->contains(f.name)) {
                const Json& cell = (*fields)[f.name];
                if (cell.contains("value")) shownValue = cell["value"];
                from = cell.value("from", std::string("default"));
            }
            (*values)[f.name] = shownValue;
            const std::string rowId = ui.child_id(f.name);
            named("postfx:label:" + f.name, rowId + "/name");
            toolui::FormRowProps row;
            row.name = literal_text(f.name);
            row.tooltip = literal_text(f.doc);
            toolui::form_row(ui, f.name, row, [&] {
                toolui::Layout line = panel_line();
                line.grow = 1.0f;
                line.minWidth = 0.0f;
                ui.row("value", line);
                const FieldMix mix{};
                InspectorField field{ui,     host, "postfx." + f.name, *type, f, (*values)[f.name], mix, !locked, "",
                                     f.doc, postFx_.readAt};
                if (locked) field.reason = ui.strings().resolve("editor.postfx.blockedField"_k);
                const InspectorChange change = draw_inspector_field(drawers, field);
                if ((change.value || change.done) && !locked) apply(f.name, change);
                say(ui, "from", literal_text(from),
                    from == "own" ? toolui::ColorRole::Ok : toolui::ColorRole::TextDim);
                ui.close();
            });
        }
        ui.close();
    }

    declare_postfx_custom(ui, base, targetHas && ownJson.contains("customPasses") ? ownJson["customPasses"]
                                                                                  : Json::array());
    toolui::section_end(ui, section);
}

void Editor::declare_postfx_custom(toolui::Ui& ui, InspectorHost& base, const Json& list) {
    const Json& resolved = postFx_.report["resolved"];
    const std::size_t count = list.is_array() ? list.size() : 0;
    const auto named = [&](std::string_view name, const std::string& node, bool enabled = true) {
        base.named(std::string(name), node, enabled);
    };
    const auto set_passes = [this](Json passes) {
        postfx_edit(Json::object({{"customPasses", std::move(passes)}}), true);
        lastEditKey_.clear();
    };
    toolui::SectionProps head;
    head.name = Text("editor.postfx.custom"_k, Json{{"count", static_cast<int>(count)}});
    head.tooltip = "editor.postfx.customTip"_k;
    head.open = postFx_.open.contains("custom");
    named("postfx:custom", ui.child_id("custom") + "/header");
    const toolui::SectionResult section = toolui::section_begin(ui, "custom", head);
    if (section.changed) {
        flip(postFx_.open, "custom");
        ui.invalidate();
    }
    if (!section.open) {
        toolui::section_end(ui, section);
        return;
    }

    // Passes the camera draws that this target does not hold (a volume's, or the camera's own while a volume is the
    // target).
    int others = 0;
    if (resolved.contains("customPasses") && resolved["customPasses"].is_array())
        for (const Json& c : resolved["customPasses"])
            if (c.value("from", std::string()) != "own") ++others;
    if (others > 0) panel_note(ui, "others", Text("editor.postfx.others"_k, Json{{"count", others}}));
    if (resolved.contains("customPassProblems") && resolved["customPassProblems"].is_array()) {
        int i = 0;
        for (const Json& p : resolved["customPassProblems"])
            panel_note(ui, "problem-" + std::to_string(i++),
                       literal_text(p.is_string() ? p.get<std::string>() : std::string()), true);
    }

    // The renderer's report and the skipped passes, asked at most twice a second. A material is built a frame or two
    // after it is named: one more look after the passes changed, then none.
    if (assetReportAt_ + 0.5 < time_ || assetReport_.is_null()) {
        assetReportAt_ = time_;
        assetReport_ = engine_->renderer() ? engine_->renderer()->asset_report() : Json::object();
    }
    const std::vector<std::string> skipped = count > 0 && engine_->renderer()
                                                 ? engine_->renderer()->stats(false).materialFallbacks
                                                 : std::vector<std::string>();
    if (count > 0) {
        const std::size_t key = std::hash<std::string>{}(list.dump()) ^ static_cast<std::size_t>(files_revision());
        if (key != postFx_.noteKey) {
            postFx_.noteKey = key;
            ui.wake_in(0.6);
        }
    }
    const std::vector<std::string> positions = render::custom_post_position_names();

    // The materials of the project, with `value` among them even when its file is gone.
    const auto materials = [&base](bool looked, const std::string& value, std::uint64_t& revision) {
        const std::span<const toolui::DropOption> files = base.asset_options("material", looked, revision);
        std::vector<toolui::DropOption> options(files.begin(), files.end());
        const bool listed = std::any_of(options.begin(), options.end(),
                                        [&](const toolui::DropOption& o) { return o.key == value; });
        if (!value.empty() && !listed) options.insert(options.begin(), {.key = value, .name = literal_text(value)});
        revision = 0;  // the list is not the one the number was given for
        return options;
    };

    // Add: pick one of the project's materials.
    {
        const bool full = count >= std::size_t(render::kMaxCustomPostPasses);
        std::uint64_t revision = 0;
        std::vector<toolui::DropOption> options = materials(postFx_.addOpen, "", revision);
        const bool none = postFx_.addOpen && options.empty();
        options.insert(options.begin(), {.key = "@add", .name = "editor.postfx.add"_k});
        toolui::DropDownProps add;
        add.name = "editor.postfx.addName"_k;
        add.options = options;
        add.value = "@add";
        add.enabled = !full;
        add.reason = "editor.postfx.addFull"_k;
        add.tooltip = "editor.postfx.addTip"_k;
        named("postfx:custom:add", ui.child_id("add"), !full);
        const toolui::DropDownResult r = toolui::drop_down(ui, "add", add);
        if (r.open != postFx_.addOpen) {
            postFx_.addOpen = r.open;
            ui.invalidate();
        }
        if (r.changed && r.value != "@add" && !r.value.empty()) set_passes(custom_pass_add(list, r.value));
        if (none) panel_note(ui, "no-materials", "editor.postfx.noMaterials"_k);
    }
    if (count == 0) panel_note(ui, "no-passes", "editor.postfx.noPasses"_k);

    for (std::size_t i = 0; i < count; ++i) {
        const Json& entry = list[i];
        const std::string idx = std::to_string(i);
        const std::string material = entry.is_object() && entry.contains("material") && entry["material"].is_string()
                                         ? entry["material"].get<std::string>()
                                         : std::string();
        const bool enabled = !entry.is_object() || entry.value("enabled", true);
        const std::string position = entry.is_object() && entry.contains("position") && entry["position"].is_string()
                                         ? entry["position"].get<std::string>()
                                         : std::string(render::kCustomPostDefaultPosition);
        const std::string buildError = material.empty() ? std::string() : material_build_error(assetReport_, material);
        const bool isSkipped =
            enabled && !material.empty() && std::find(skipped.begin(), skipped.end(), material) != skipped.end();
        const std::string label = custom_pass_label(entry);
        const std::string key = "custom:" + idx;
        const bool open = postFx_.open.contains(key);

        const std::string card = ui.child_id("pass-" + idx);
        ui.column("pass-" + idx, toolui::Layout{.shrink = 0.0f, .gap = toolui::Space::X4});
        ui.row("head", panel_wrapping_row());
        toolui::CheckboxProps on;
        on.name = Text("editor.postfx.passOn"_k, Json{{"name", label}});
        on.hideName = true;
        on.value = enabled ? toolui::CheckState::On : toolui::CheckState::Off;
        on.tooltip = "editor.postfx.passOnTip"_k;
        named("postfx:custom:on:" + idx, ui.child_id("on"));
        if (const toolui::CheckResult r = toolui::checkbox(ui, "on", on); r.changed)
            set_passes(custom_pass_set(list, i, "enabled", r.checked));
        const std::string nameId = ui.child_id("name");
        named("postfx:custom:open:" + idx, nameId);
        const toolui::Response name = fold_name(ui, "name", label, open, true, !enabled, "editor.postfx.passTip"_k);
        if (name.clicked()) {
            flip(postFx_.open, key);
            ui.invalidate();
        }
        if (name.dragStarted)
            ui.start_drag(nameId, {.kind = kPassDrag, .data = static_cast<int>(i), .label = label, .icon = {}});
        if (!enabled)
            say(ui, "status", "editor.postfx.off"_k, toolui::ColorRole::TextDim);
        else if (isSkipped || !buildError.empty())
            say(ui, "status", "editor.postfx.skipped"_k, toolui::ColorRole::Danger,
                buildError.empty() ? Text("editor.postfx.skippedTip"_k)
                                   : Text("editor.postfx.buildError"_k, Json{{"error", buildError}}));
        else
            say(ui, "status", literal_text(position), toolui::ColorRole::Ok);
        ui.close();

        ui.row("actions", panel_wrapping_row());
        const auto action = [&](std::string_view what, const Text& caption, const Text& tooltip, bool allowed,
                                const Text& reason) {
            toolui::ButtonProps props;
            props.name = caption;
            props.tooltip = tooltip;
            props.enabled = allowed;
            props.reason = reason;
            named("postfx:custom:" + std::string(what) + ":" + idx, ui.child_id(what), allowed);
            return toolui::button(ui, what, props).clicked && allowed;
        };
        if (action("up", "editor.postfx.up"_k, "editor.postfx.upTip"_k, i > 0, "editor.postfx.upFirst"_k))
            set_passes(custom_pass_move(list, i, -1));
        if (action("down", "editor.postfx.down"_k, "editor.postfx.downTip"_k, i + 1 < count,
                   "editor.postfx.downLast"_k))
            set_passes(custom_pass_move(list, i, 1));
        if (action("remove", "editor.postfx.remove"_k, "editor.postfx.removeTip"_k, true, {}))
            set_passes(custom_pass_remove(list, i));
        ui.close();

        if (open) {
            ui.column("body", toolui::Layout{.shrink = 0.0f, .gap = toolui::Space::X4, .paddingX = toolui::Space::X8});
            std::vector<toolui::DropOption> places;
            for (const std::string& p : positions) places.push_back({.key = p, .name = literal_text(p)});
            tool_row(ui, "position-row", "editor.postfx.position"_k);
            toolui::DropDownProps where;
            where.name = "editor.postfx.position"_k;
            where.options = places;
            where.value = position;
            where.tooltip = "editor.postfx.positionTip"_k;
            where.layout = tool_field_layout();
            named("postfx:custom:position:" + idx, ui.child_id("position"));
            if (const toolui::DropDownResult r = toolui::drop_down(ui, "position", where); r.changed)
                set_passes(custom_pass_set(list, i, "position", r.value));
            ui.close();

            std::uint64_t revision = 0;
            const bool looked = postFx_.materialOpen.contains(i);
            const std::vector<toolui::DropOption> files = materials(looked, material, revision);
            tool_row(ui, "material-row", "editor.postfx.material"_k);
            toolui::DropDownProps pick;
            pick.name = "editor.postfx.material"_k;
            pick.options = files;
            pick.value = material;
            pick.tooltip = "editor.postfx.materialTip"_k;
            pick.layout = tool_field_layout();
            named("postfx:custom:material:" + idx, ui.child_id("material"));
            const toolui::DropDownResult r = toolui::drop_down(ui, "material", pick);
            ui.close();
            if (r.open != looked) {
                if (r.open)
                    postFx_.materialOpen.insert(i);
                else
                    postFx_.materialOpen.erase(i);
                ui.invalidate();
            }
            if (r.changed && !r.value.empty()) set_passes(custom_pass_set(list, i, "material", r.value));
            if (!buildError.empty())
                panel_note(ui, "build", Text("editor.postfx.buildError"_k, Json{{"error", buildError}}), true);

            // The params of the material, typed by material.info; an edit overrides the value in this entry only.
            if (!material.empty()) {
                const Json overrides =
                    entry.is_object() && entry.contains("materialParams") && entry["materialParams"].is_object()
                        ? entry["materialParams"]
                        : Json::object();
                static const FieldInfo kParams = [] {
                    FieldInfo info;
                    info.name = "materialParams";
                    info.kind = FieldKind::Json;
                    return info;
                }();
                const Json materialValue = material;
                EditHost params(
                    base, [](const std::string&, const InspectorChange&) {},
                    [&idx](const std::string& node) {
                        constexpr std::string_view kSet = "insp:PostProcess:matparam:";
                        constexpr std::string_view kReset = "insp:PostProcess:matreset:";
                        if (node.starts_with(kSet))
                            return "postfx:custom:param:" + idx + ":" + node.substr(kSet.size());
                        if (node.starts_with(kReset))
                            return "postfx:custom:reset:" + idx + ":" + node.substr(kReset.size());
                        return "postfx:custom:params:" + idx;
                    });
                const FieldMix mix{};
                const TypeInfo& type = *TypeRegistry::global().of<PostProcess>();
                InspectorField field{ui,   params,  "postfx.pass." + idx, type, kParams, overrides, mix, true,
                                     "",   "",      postFx_.readAt};
                field.sibling = [&materialValue](std::string_view sibling) -> const Json* {
                    return sibling == "material" ? &materialValue : nullptr;
                };
                const InspectorChange change = draw_material_params_field(field);
                if (change.value && change.value->is_object()) {
                    Json passes = list;
                    for (const auto& [param, value] : change.value->items())
                        passes = custom_pass_set_param(passes, i, param, value);
                    postfx_edit(Json::object({{"customPasses", std::move(passes)}}), false, static_cast<int>(i));
                }
                if (change.done) lastEditKey_.clear();
            }
            ui.close();
        }
        ui.close();

        const toolui::DropHover over = ui.drop_target(card);
        if (over.data && over.data->kind == kPassDrag && over.data->data.is_number_integer()) {
            const int from = over.data->data.get<int>();
            ui.drop_verdict(toolui::drop_accept());
            if (over.dropped && from != static_cast<int>(i))
                set_passes(custom_pass_move(list, static_cast<std::size_t>(from), static_cast<int>(i) - from));
        }
    }
    toolui::section_end(ui, section);
}

}  // namespace fa::editor
