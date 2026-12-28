// The inspector of the 3D view (bone, springs, shape, key, clip, events, sync markers, generate, retarget) and the two
// pictures of the clip (filmstrip and weights), shown where the model is.
#include <algorithm>
#include <array>
#include <cmath>
#include <format>

#include "anim3d_view_parts.h"
#include "editor_internal.h"
#include "fa/scene/anim3d_gen.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/menus.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::operator""_k;

namespace {

using anim3d::mark;
using anim3d::note;
using anim3d::stack;
using anim3d::wrap_row;
using toolui::ColorRole;
namespace menus = toolui::menus;

constexpr std::size_t kListedMarks = 200;  // events and markers with a button each; the lanes of the sheet show all

template <class Body>
void part(toolui::Ui& ui, Shell& shell, AnimNodes& nodes, const char* key, toolui::Text name, bool open, Body&& body) {
    toolui::SectionProps props;
    props.name = std::move(name);
    props.defaultOpen = open;
    const std::string id = ui.child_id(key);  // before the section opens its own scope
    const toolui::SectionResult section = toolui::section_begin(ui, key, props);
    nodes.emplace_back(std::string("a3:section:") + key, id + "/header");
    if (section.changed && section.open) shell.reveal(id);  // a form that just opened is brought into view
    if (section.open) body();
    toolui::section_end(ui, section);
}

bool press(toolui::Ui& ui, AnimNodes& nodes, std::string_view key, const std::string& name,
           const toolui::ButtonProps& props) {
    const auto result = toolui::button(ui, key, props);
    mark(nodes, ui, name, result.node);
    return result.clicked;
}

toolui::ButtonProps action(toolui::Text name, toolui::Text tooltip = {}) {
    toolui::ButtonProps props;
    props.name = std::move(name);
    props.tooltip = std::move(tooltip);
    return props;
}

toolui::TextFieldProps entry(toolui::Text name, std::string value, toolui::Text tooltip = {}) {
    toolui::TextFieldProps props;
    props.name = name;
    props.placeholder = std::move(name);  // the column has no labels: an empty field says what it is
    props.value = std::move(value);
    props.tooltip = std::move(tooltip);
    return props;
}

// The feel actions typed as JSON: null when empty, nothing when they are not an object or an array.
std::optional<Json> feel_of(const std::string& text) {
    if (trim(text).empty()) return Json();
    Json parsed = Json::parse(text, nullptr, false);
    if (parsed.is_discarded() || !(parsed.is_object() || parsed.is_array())) return std::nullopt;
    return parsed;
}

}  // namespace

// A number of the document: what is dragged or typed is held until the edit ends, and then given back to be written.
std::optional<double> Anim3DView::held_number(toolui::Ui& ui, const char* key, const std::string& of,
                                              toolui::NumberFieldProps props, const std::string& name) {
    const std::string slot = of + "|" + key;
    const double written = props.value;
    const auto held = held_.find(slot);
    if (held != held_.end()) props.value = held->second;
    const auto result = toolui::number_field(ui, key, props);
    mark(nodes_, ui, name, result.node);
    if (result.cancelled) {
        held_.erase(slot);
        return std::nullopt;
    }
    if (result.changed) held_[slot] = result.value;
    if (!result.committed) return std::nullopt;
    held_.erase(slot);
    if (result.value == written) return std::nullopt;
    return result.value;
}

void Anim3DView::declare_inspector(toolui::Ui& ui, float width, float height) {
    toolui::ScrollAreaProps area;
    area.name = "editor.anim3d.inspector"_k;
    area.layout = anim3d::sized(width);
    area.layout.height = height;
    area.layout.gap = toolui::Space::X4;
    toolui::scroll_area_begin(ui, "inspector", area);
    if (model().clip()) {
        section_bone(ui);
        section_springs(ui);
        section_shape(ui);
        section_key(ui);
        section_clip(ui);
        section_events(ui);
        section_markers(ui);
        section_generate(ui);
        section_retarget(ui);
    }
    toolui::scroll_area_end(ui);
}

void Anim3DView::section_bone(toolui::Ui& ui) {
    part(ui, *ed_.shell_, nodes_, "bone", "editor.anim3d.bone"_k, true, [&] {
        Anim3DModel& m = model();
        Anim3DUi& u = ed_.anim3d_;
        const std::shared_ptr<const Anim3DClip> clip = m.clip();
        const Anim3DRigModel* rig = m.rig();
        const int node = rig ? m.node_of(u.bone) : -1;
        if (!clip || u.bone.empty() || (node < 0 && rig)) {
            note(ui, "none", "editor.anim3d.noBone"_k, ColorRole::TextDim);
            return;
        }
        note(ui, "name", literal_text(u.bone));
        note(ui, "keys", {"editor.anim3d.keyCount"_k, Json{{"count", m.key_count(u.bone)}}}, ColorRole::TextDim);
        if (!rig || node < 0) return;
        const Pose pose = m.keyed(u.live ? u.livePose : m.pose_at(u.playhead));  // what a key holds
        const auto v = rotation_key_value(*clip, pose_delta_rotation(rig->rig, pose, node));
        const auto n = static_cast<std::size_t>(node);
        const Vec3 t = pose.translation[n] - rig->rig.rest.translation[n];
        const std::string turn = clip->quat ? std::format("{:.3f} {:.3f} {:.3f} {:.3f}", v[0], v[1], v[2], v[3])
                                            : std::format("{:.1f} {:.1f} {:.1f} deg", v[0], v[1], v[2]);
        note(ui, "rotation", {"editor.anim3d.rotationValue"_k, Json{{"value", turn}}});
        note(ui, "position",
             {"editor.anim3d.positionValue"_k, Json{{"value", std::format("{:+.3f} {:+.3f} {:+.3f}", t.x, t.y, t.z)}}});
    });
}

void Anim3DView::section_springs(toolui::Ui& ui) {
    part(ui, *ed_.shell_, nodes_, "springs", "editor.anim3d.springsSection"_k, true, [&] {
        Anim3DModel& m = model();
        Anim3DUi& u = ed_.anim3d_;
        const std::vector<std::string> chains = m.chain_names();
        const std::string picked = m.rig() ? m.chain_of(m.node_of(u.bone)) : std::string();
        if (chains.empty())
            note(ui, "chains", "editor.anim3d.noChains"_k);
        else if (!picked.empty())
            note(ui, "chains",
                 {"editor.anim3d.chainOf"_k, Json{{"name", picked}, {"count", m.chain_bone_count(picked)}}});
        else
            note(ui, "chains", {"editor.anim3d.chains"_k, Json{{"count", chains.size()}}}, ColorRole::TextDim);
        const Entity owner = ed_.anim3d_spring_entity();
        const SpringBones* component = owner != kNullEntity ? ed_.world().get<SpringBones>(owner) : nullptr;
        if (component) {
            const SpringBones values = *component;  // a copy: an edit below changes the component
            const std::string id = ed_.world().id_of(owner);
            note(ui, "owner", {"editor.anim3d.springBonesOf"_k, Json{{"name", ed_.world().info(owner).name}}},
                 ColorRole::TextDim);
            ui.edit_target(id);
            const auto write = [&](const char* field, const Json& value) {
                std::string error;
                const CommandResult r = ed_.edit_command(std::string("a3:spring:") + field, "scene.set_component",
                                                         field_edit_args(id, "SpringBones", field, value), &error);
                if (!r.ok) u.status = "SpringBones: " + error;
                ui.invalidate();
            };
            const auto share = [&](const char* field, toolui::Text name, toolui::Text tip, float value) {
                toolui::SliderProps props;
                props.name = std::move(name);
                props.tooltip = std::move(tip);
                props.value = static_cast<double>(value);
                props.step = 0.005;
                props.decimals = 2;
                const auto result = toolui::slider(ui, field, props);
                mark(nodes_, ui, std::string("a3:spring:") + field, result.node);
                if (result.changed) write(field, Json(result.value));
            };
            share("stiffness", "editor.anim3d.stiffness"_k, "editor.anim3d.stiffnessTip"_k, values.stiffness);
            share("damping", "editor.anim3d.damping"_k, "editor.anim3d.dampingTip"_k, values.damping);
            toolui::VectorFieldProps gravity;
            gravity.name = "editor.anim3d.gravity"_k;
            gravity.tooltip = "editor.anim3d.gravityTip"_k;
            gravity.values = {static_cast<double>(values.gravity.x), static_cast<double>(values.gravity.y),
                              static_cast<double>(values.gravity.z), 0.0};
            gravity.step = 0.05;
            gravity.decimals = 2;
            const auto pulled = toolui::vector_field(ui, "gravity", gravity);
            mark(nodes_, ui, "a3:spring:gravity", pulled.node);
            if (pulled.changed) write("gravity", Json::array({pulled.values[0], pulled.values[1], pulled.values[2]}));
            ui.edit_target("");
        } else {
            note(ui, "noSpring", "editor.anim3d.noSpringBones"_k, ColorRole::TextDim);
        }
        toolui::ButtonProps add = action("editor.anim3d.addChain"_k, "editor.anim3d.addChainTip"_k);
        add.style = toolui::ButtonStyle::Toggle;
        add.on = u.addChainOpen;
        if (press(ui, nodes_, "addchain", "a3:addchain", add)) {
            u.addChainOpen = !u.addChainOpen;
            if (u.chainFrom.empty()) u.chainFrom = u.bone;
            ui.invalidate();
        }
        if (u.addChainOpen) section_add_chain(ui);
    });
}

void Anim3DView::section_add_chain(toolui::Ui& ui) {
    Anim3DModel& m = model();
    Anim3DUi& u = ed_.anim3d_;
    const std::string document = doc();
    if (document.empty()) {
        note(ui, "nodoc", {"editor.anim3d.noDocChain"_k, Json{{"rig", m.rig_path()}}});
        return;
    }
    const auto text = [&](const char* key, const std::string& name, toolui::Text label, toolui::Text tip,
                          std::string& value) {
        const auto result = toolui::text_field(ui, key, entry(std::move(label), value, std::move(tip)));
        mark(nodes_, ui, name, result.node);
        if (result.changed) value = result.value;
    };
    text("chainpart", "a3:chainpart", "editor.anim3d.chainPart"_k, "editor.anim3d.chainPartTip"_k, u.chainPart);
    text("chainfrom", "a3:chainfrom", "editor.anim3d.chainFrom"_k, "editor.anim3d.chainFromTip"_k, u.chainFrom);
    toolui::NumberFieldProps bones;
    bones.name = "editor.anim3d.chainBones"_k;
    bones.value = u.chainSegments;
    bones.min = 1.0;
    bones.max = 16.0;
    bones.step = 1.0;
    bones.decimals = 0;
    const auto counted = toolui::number_field(ui, "chainsegs", bones);
    mark(nodes_, ui, "a3:chainsegs", counted.node);
    if (counted.changed || counted.committed)
        u.chainSegments = static_cast<int>(std::lround(std::clamp(counted.value, 1.0, 16.0)));
    text("chainname", "a3:chainname", "editor.anim3d.chainName"_k, "editor.anim3d.chainNameTip"_k, u.chainName);
    toolui::ButtonProps add = action("editor.anim3d.chainAddButton"_k);
    add.enabled = !u.chainPart.empty();
    add.reason = "editor.anim3d.chainPartTip"_k;
    if (press(ui, nodes_, "chainadd", "a3:chainadd", add)) {
        Json args = Json::object({{"path", document}, {"part", u.chainPart}, {"segments", u.chainSegments}});
        if (!u.chainFrom.empty()) args["from"] = u.chainFrom;
        if (!u.chainName.empty()) args["name"] = u.chainName;
        const std::string clipPath = m.path();
        const CommandResult r = ed_.engine_->commands().call("rig.add_chain", args);
        // The panel moved on while the command ran: its result is not for this clip.
        if (m.is_open() && m.path() == clipPath) {
            if (!r.ok) {
                u.chainError = "rig.add_chain: " + command_error_text(r.error);
            } else {
                u.chainError.clear();
                u.addChainOpen = false;
                m.set_rig(m.rig_path());  // reads the rig again, with the new bones
                u.springs = true;
                ed_.project_files_changed();
            }
        }
        ui.invalidate();
    }
    if (!u.chainError.empty()) note(ui, "chainerror", literal_text(u.chainError), ColorRole::Danger);
}

void Anim3DView::section_shape(toolui::Ui& ui) {
    if (model().shape_names().empty()) return;
    part(ui, *ed_.shell_, nodes_, "shape", "editor.anim3d.shape"_k, true, [&] {
        Anim3DModel& m = model();
        Anim3DUi& u = ed_.anim3d_;
        const std::vector<Anim3DShapeRow> shapes = m.shapes(u.playhead);
        const Anim3DShapeRow* picked = nullptr;
        for (const Anim3DShapeRow& s : shapes)
            if (s.target == u.shape) picked = &s;
        const std::string mesh = m.shape_node();
        if (!picked) {
            note(ui, "none", "editor.anim3d.noShape"_k, ColorRole::TextDim);
        } else {
            note(ui, "value",
                 {"editor.anim3d.shapeAt"_k, Json{{"name", picked->target},
                                                  {"value", std::format("{:.3f}", picked->value)},
                                                  {"time", std::format("{:.2f}", u.playhead)}}});
            if (mesh.empty())
                note(ui, "mesh", {"editor.anim3d.noMeshNode"_k, Json{{"count", picked->keys}}}, ColorRole::TextDim);
            else
                note(ui, "mesh", {"editor.anim3d.shapeKeys"_k, Json{{"node", mesh}, {"count", picked->keys}}},
                     ColorRole::TextDim);
        }
        toolui::ButtonProps key = action("editor.anim3d.keyShape"_k, "editor.anim3d.keyShapeTip"_k);
        key.enabled = picked && !mesh.empty();
        key.reason = mesh.empty() ? "editor.anim3d.keyShapeNoNode"_k : "editor.anim3d.keyShapeNoShape"_k;
        if (press(ui, nodes_, "keyshape", "a3:keyshape", key)) {
            const double t = ed_.anim3d_snap(u.playhead);
            const Anim3DEdit edit = m.key_sampled(mesh, kChannelWeights, t, u.shape);
            ed_.anim3d_commit(edit);
            if (edit.ok) u.selection = {Key3D{mesh, kChannelWeights, key3d_ms(t), u.shape}};
            selection_changed();
            ui.invalidate();
        }
    });
}

void Anim3DView::section_key(toolui::Ui& ui) {
    part(ui, *ed_.shell_, nodes_, "key", "editor.anim3d.key"_k, true, [&] {
        Anim3DModel& m = model();
        Anim3DUi& u = ed_.anim3d_;
        const std::shared_ptr<const Anim3DClip> clip = m.clip();
        if (u.selection.empty()) {
            note(ui, "none", "editor.anim3d.noKey"_k, ColorRole::TextDim);
            return;
        }
        if (u.selection.size() > 1) {
            note(ui, "many",
                 {"editor.anim3d.manyKeys"_k, Json{{"count", u.selection.size()},
                                                   {"from", std::format("{:.2f}", earliest_time3d(u.selection))},
                                                   {"to", std::format("{:.2f}", latest_time3d(u.selection))}}});
            return;
        }
        const Key3D key = *u.selection.begin();
        const ClipKey* found = m.key_at(key);
        if (!found || !clip) return;
        const ClipKey value = *found;  // a copy: the command below reads the clip again
        const bool weights = key.channel == kChannelWeights;
        const bool quat = key.channel == 0 && clip->quat;
        const std::string at = std::format("{:.3f}", value.t);
        if (weights)
            note(ui, "what",
                 {"editor.anim3d.weightKey"_k,
                  Json{{"shape", key.target}, {"time", at}, {"interp", key3d_interp(value)}}});
        else
            note(ui, "what",
                 {"editor.anim3d.boneKey"_k, Json{{"bone", key.bone},
                                                  {"channel", channel3d_name(key.channel)},
                                                  {"time", at},
                                                  {"interp", key3d_interp(value)}}});
        const std::string of =
            clip->path + "#" + track3d_id(key.bone, key.channel, key.target) + "@" + std::to_string(key.ms);
        ui.edit_target(of);
        std::array<float, 4> written = value.value;
        bool commit = false;
        if (weights) {
            const std::string slot = of + "|keyvalue";
            const auto held = held_.find(slot);
            const double shown = held != held_.end() ? held->second : static_cast<double>(written[0]);
            u.keyVals = {static_cast<float>(shown), 0.0f, 0.0f, 0.0f};
            toolui::SliderProps props;
            props.name = "editor.anim3d.keyValue"_k;
            props.tooltip = "editor.anim3d.weightTip"_k;
            props.value = shown;
            props.min = std::min(0.0, shown);
            props.max = std::max(1.0, shown);
            props.decimals = 3;
            const auto result = toolui::slider(ui, "keyvalue", props);
            mark(nodes_, ui, "a3:keyvalue", result.node);
            if (result.cancelled) {
                held_.erase(slot);
            } else {
                if (result.changed) held_[slot] = result.value;
                if (result.committed) {
                    held_.erase(slot);
                    commit = result.value != static_cast<double>(written[0]);
                    written[0] = static_cast<float>(result.value);
                }
            }
            toolui::NumberFieldProps exact;  // past the slider's ends
            exact.name = "editor.anim3d.keyExact"_k;
            exact.value = static_cast<double>(value.value[0]);
            exact.step = 0.01;
            exact.decimals = 3;
            if (const auto typed = held_number(ui, "keyexact", of, exact, "a3:keyexact")) {
                commit = true;
                written[0] = static_cast<float>(*typed);
            }
        } else {
            if (heldKey_ != of) heldValue_.reset();
            toolui::VectorFieldProps props;
            props.name = "editor.anim3d.keyValue"_k;
            props.tooltip = key.channel == 0 && !quat ? "editor.anim3d.eulerTip"_k : "editor.anim3d.localTip"_k;
            props.count = quat ? 4 : 3;
            const std::array<float, 4> shown = heldValue_.value_or(written);
            u.keyVals = shown;
            for (std::size_t i = 0; i < 4; ++i) props.values[i] = static_cast<double>(shown[i]);
            props.step = quat ? 0.01 : key.channel == 0 ? 0.5 : 0.005;
            props.decimals = key.channel == 0 && !quat ? 1 : 3;
            const auto result = toolui::vector_field(ui, "keyvalue", props);
            mark(nodes_, ui, "a3:keyvalue", result.node);
            if (result.cancelled) {
                heldValue_.reset();
            } else {
                std::array<float, 4> next = shown;
                for (std::size_t i = 0; i < static_cast<std::size_t>(props.count); ++i)
                    if (result.edited & (1u << i)) next[i] = static_cast<float>(result.values[i]);
                if (result.changed) {
                    heldKey_ = of;
                    heldValue_ = next;
                }
                if (result.committed) {
                    commit = next != written;
                    written = next;
                    heldValue_.reset();
                }
            }
        }
        ui.edit_target("");
        if (commit) {
            // An empty interpolation keeps the key's own (put_key), for every channel.
            ed_.anim3d_commit(
                m.set_key(key.bone, key.channel, static_cast<double>(value.t), written, std::string(), key.target));
            ui.invalidate();
        }
    });
}

void Anim3DView::section_clip(toolui::Ui& ui) {
    part(ui, *ed_.shell_, nodes_, "clip", "editor.anim3d.clipSection"_k, false, [&] {
        Anim3DModel& m = model();
        const std::shared_ptr<const Anim3DClip> clip = m.clip();
        if (!clip) return;
        ui.edit_target(clip->path);
        toolui::NumberFieldProps duration;
        duration.name = "editor.anim3d.duration"_k;
        duration.value = static_cast<double>(clip->duration);
        duration.unit = "s";
        duration.decimals = 3;
        const auto lasted = held_number(ui, "duration", clip->path, duration, "a3:duration");
        if (lasted && *lasted > 0.0) {
            ed_.anim3d_commit(m.set_clip(Json::object({{"duration", *lasted}})));
            ui.invalidate();
        }
        toolui::CheckboxProps loop;
        loop.name = "editor.anim3d.clipLoop"_k;
        loop.value = clip->loop ? toolui::CheckState::On : toolui::CheckState::Off;
        const auto looped = toolui::checkbox(ui, "cliploop", loop);
        mark(nodes_, ui, "a3:cliploop", looped.node);
        if (looped.changed) {
            ed_.anim3d_commit(m.set_clip(Json::object({{"loop", looped.checked}})));
            ui.invalidate();
        }
        toolui::NumberFieldProps ground;
        ground.name = "editor.anim3d.groundSpeed"_k;
        ground.tooltip = "editor.anim3d.groundSpeedTip"_k;
        ground.value = static_cast<double>(clip->groundSpeed);
        ground.decimals = 3;
        const auto speed = held_number(ui, "groundspeed", clip->path, ground, "a3:groundspeed");
        if (speed && *speed >= 0.0) {
            ed_.anim3d_commit(m.set_clip(Json::object({{"groundSpeed", *speed}})));
            ui.invalidate();
        }
        ui.edit_target("");
        note(ui, "rig",
             {"editor.anim3d.rigOf"_k,
              Json{{"rig", clip->rig.empty() ? ui.strings().resolve("editor.anim3d.anyRig"_k) : clip->rig}}},
             ColorRole::TextDim);
        if (!clip->generated.is_null())
            note(ui, "generated", {"editor.anim3d.generated"_k, Json{{"json", clip->generated.dump()}}},
                 ColorRole::TextDim);
    });
}

void Anim3DView::section_events(toolui::Ui& ui) {
    part(ui, *ed_.shell_, nodes_, "events", "editor.anim3d.events"_k, true, [&] {
        Anim3DModel& m = model();
        Anim3DUi& u = ed_.anim3d_;
        const std::shared_ptr<const Anim3DClip> clip = m.clip();  // kept: an edit below reads the clip again
        if (!clip) return;
        const std::size_t count = clip->events.size();
        for (std::size_t i = 0; i < std::min(count, kListedMarks); ++i) {
            const std::string index = std::to_string(i);
            toolui::ButtonProps row = action(
                literal_text(std::format("{:.3f}  {}", clip->events[i].t, anim3d::event_label(clip->events[i]))));
            row.style = toolui::ButtonStyle::Toggle;
            row.on = static_cast<int>(i) == u.selectedEvent;
            if (press(ui, nodes_, "event" + index, "a3:event:" + index, row)) {
                u.selectedEvent = static_cast<int>(i);
                sheet_.changed();
                ui.invalidate();
            }
        }
        if (count > kListedMarks)
            note(ui, "more", {"editor.anim3d.moreMarks"_k, Json{{"count", count - kListedMarks}}}, ColorRole::TextDim);
        if (count == 0) note(ui, "none", "editor.anim3d.noEvents"_k, ColorRole::TextDim);
        const int selected = u.selectedEvent;
        if (selected >= 0 && selected < static_cast<int>(count)) {
            const ClipEvent& event = clip->events[static_cast<std::size_t>(selected)];
            const std::string of = clip->path + "#event" + std::to_string(selected);
            if (u.eventTextKey != of) {
                u.eventTextKey = of;
                u.eventDataError.clear();
                u.eventFeelError.clear();
            }
            ui.edit_target(of);
            const auto change = [&](const Json& changes) {
                const Anim3DEdit edit = m.set_event(selected, changes);
                ed_.anim3d_commit(edit);
                sheet_.changed();
                ui.invalidate();
                return edit;
            };
            const auto named = toolui::text_field(ui, "evname", entry("editor.anim3d.eventName"_k, event.name));
            mark(nodes_, ui, "a3:event:name", named.node);
            if (named.committed && !named.value.empty() && named.value != event.name)
                change(Json::object({{"name", named.value}}));
            toolui::NumberFieldProps time;
            time.name = "editor.anim3d.eventTime"_k;
            time.value = static_cast<double>(event.t);
            time.unit = "s";
            time.decimals = 3;
            if (const auto moved = held_number(ui, "evtime", of, time, "a3:event:time"))
                change(Json::object({{"t", std::clamp(*moved, 0.0, static_cast<double>(clip->duration))}}));
            const std::string data = event.data.is_object() && !event.data.empty() ? event.data.dump() : std::string();
            if (u.eventDataError.empty()) u.eventData = data;  // what the box shows
            toolui::TextFieldProps payload =
                entry("editor.anim3d.eventData"_k, u.eventDataError.empty() ? data : u.eventData,
                      "editor.anim3d.eventDataTip"_k);
            if (!u.eventDataError.empty()) payload.error = literal_text(u.eventDataError);
            const auto sent = toolui::text_field(ui, "evdata", payload);
            mark(nodes_, ui, "a3:event:data", sent.node);
            if (sent.cancelled) u.eventDataError.clear();
            if (sent.committed && sent.value != data) {
                Json parsed = trim(sent.value).empty() ? Json::object() : Json::parse(sent.value, nullptr, false);
                if (parsed.is_discarded() || !parsed.is_object()) {
                    u.eventData = sent.value;
                    u.eventDataError = ui.strings().resolve("editor.anim3d.eventDataError"_k);
                    ui.invalidate();
                } else {
                    u.eventDataError.clear();
                    change(Json::object({{"data", parsed}}));
                }
            }
            const std::string feel = event.feel.empty() ? std::string() : Json(event.feel).dump();
            if (u.eventFeelError.empty()) u.eventFeel = feel;
            toolui::TextFieldProps actions =
                entry("editor.anim3d.eventFeel"_k, u.eventFeelError.empty() ? feel : u.eventFeel,
                      "editor.anim3d.eventFeelTip"_k);
            if (!u.eventFeelError.empty()) actions.error = literal_text(u.eventFeelError);
            const auto felt = toolui::text_field(ui, "evfeel", actions);
            mark(nodes_, ui, "a3:event:feel", felt.node);
            if (felt.cancelled) u.eventFeelError.clear();
            if (felt.committed && felt.value != feel) {
                u.eventFeel = felt.value;
                if (const std::optional<Json> parsed = feel_of(felt.value)) {
                    u.eventFeelError.clear();
                    const Anim3DEdit edit = change(Json::object({{"feel", *parsed}}));  // null removes them
                    if (!edit.ok) u.eventFeelError = edit.error;
                } else {
                    u.eventFeelError = ui.strings().resolve("editor.anim3d.eventFeelError"_k);
                    ui.invalidate();
                }
            }
            ui.edit_target("");
            toolui::ButtonProps remove = action("editor.anim3d.removeEvent"_k);
            if (press(ui, nodes_, "evremove", "a3:event:remove", remove)) {
                ed_.anim3d_commit(m.remove_event(selected));
                u.selectedEvent = -1;
                sheet_.changed();
                ui.invalidate();
            }
        }
        const auto fresh = toolui::text_field(
            ui, "evnew", entry("editor.anim3d.newEventName"_k, u.eventName, "editor.anim3d.newEventNameTip"_k));
        mark(nodes_, ui, "a3:event:newname", fresh.node);
        if (fresh.changed) u.eventName = fresh.value;
        toolui::TextFieldProps with = entry("editor.anim3d.newFeel"_k, u.newEventFeel, "editor.anim3d.newFeelTip"_k);
        if (!u.newEventError.empty()) with.error = literal_text(u.newEventError);
        const auto typed = toolui::text_field(ui, "evnewfeel", with);
        mark(nodes_, ui, "a3:event:newfeel", typed.node);
        if (typed.changed) u.newEventFeel = typed.value;
        if (press(ui, nodes_, "evadd", "a3:event:add", action("editor.anim3d.addEvent"_k))) {
            const std::optional<Json> parsed = feel_of(u.newEventFeel);
            if (!parsed) {
                u.newEventError = ui.strings().resolve("editor.anim3d.eventFeelError"_k);
            } else if (u.eventName.empty() && parsed->is_null()) {
                u.newEventError = ui.strings().resolve("editor.anim3d.eventNeeds"_k);
            } else {
                u.newEventError.clear();
                const double t = ed_.anim3d_snap(u.playhead);
                const Anim3DEdit edit = m.add_event(t, u.eventName, Json::object(), *parsed);
                ed_.anim3d_commit(edit);
                if (!edit.ok) u.newEventError = edit.error;
                if (edit.ok && m.clip()) {
                    u.selectedEvent = -1;
                    const std::vector<ClipEvent>& events = m.clip()->events;
                    for (std::size_t i = 0; i < events.size(); ++i)
                        if (std::fabs(static_cast<double>(events[i].t) - t) < 0.0006 && events[i].name == u.eventName)
                            u.selectedEvent = static_cast<int>(i);
                }
                sheet_.changed();
            }
            ui.invalidate();
        }
    });
}

void Anim3DView::section_markers(toolui::Ui& ui) {
    part(ui, *ed_.shell_, nodes_, "markers", "editor.anim3d.markers"_k, true, [&] {
        Anim3DModel& m = model();
        Anim3DUi& u = ed_.anim3d_;
        const std::shared_ptr<const Anim3DClip> clip = m.clip();
        if (!clip) return;
        const std::vector<AnimMarker> marks = m.markers();  // a copy: an edit below reloads the model
        if (m.markers_derived()) note(ui, "derived", "editor.anim3d.markersDerived"_k);
        for (std::size_t i = 0; i < std::min(marks.size(), kListedMarks); ++i) {
            const std::string index = std::to_string(i);
            toolui::ButtonProps row = action(literal_text(std::format("{:.3f}  {}", marks[i].time, marks[i].name)));
            row.style = toolui::ButtonStyle::Toggle;
            row.on = static_cast<int>(i) == u.selectedMarker;
            if (press(ui, nodes_, "marker" + index, "a3:marker:" + index, row)) {
                u.selectedMarker = static_cast<int>(i);
                u.selection.clear();  // Delete takes what was picked last: the marker, not the keys
                selection_changed();
                ui.invalidate();
            }
        }
        if (marks.size() > kListedMarks)
            note(ui, "more", {"editor.anim3d.moreMarks"_k, Json{{"count", marks.size() - kListedMarks}}},
                 ColorRole::TextDim);
        if (marks.empty()) note(ui, "none", "editor.anim3d.noMarkers"_k, ColorRole::TextDim);
        const auto write = [&](const std::vector<AnimMarker>& next) {
            const Anim3DEdit edit = m.set_markers(next);
            ed_.anim3d_commit(edit);
            sheet_.changed();
            ui.invalidate();
            return edit.ok;
        };
        const int selected = u.selectedMarker;
        if (selected >= 0 && selected < static_cast<int>(marks.size())) {
            const AnimMarker& marker = marks[static_cast<std::size_t>(selected)];
            const std::string of = clip->path + "#marker" + std::to_string(selected);
            const auto change = [&](const std::string& name, double t) {
                std::vector<AnimMarker> next = marks;
                next[static_cast<std::size_t>(selected)] = {static_cast<float>(t), name};
                if (write(next)) u.selectedMarker = marker_index(m.markers(), name, t);
            };
            ui.edit_target(of);
            const auto named = toolui::text_field(ui, "mkname", entry("editor.anim3d.markerName"_k, marker.name));
            mark(nodes_, ui, "a3:marker:name", named.node);
            if (named.committed && !named.value.empty() && named.value != marker.name)
                change(named.value, static_cast<double>(marker.time));
            toolui::NumberFieldProps time;
            time.name = "editor.anim3d.markerTime"_k;
            time.value = static_cast<double>(marker.time);
            time.unit = "s";
            time.decimals = 3;
            if (const auto moved = held_number(ui, "mktime", of, time, "a3:marker:time"))
                change(marker.name, std::clamp(*moved, 0.0, static_cast<double>(clip->duration)));
            ui.edit_target("");
            toolui::ButtonProps remove = action("editor.anim3d.removeMarker"_k);
            if (press(ui, nodes_, "mkremove", "a3:marker:remove", remove)) {
                std::vector<AnimMarker> next = marks;
                next.erase(next.begin() + selected);
                write(next);
                u.selectedMarker = -1;
                anim3d::note_derived_markers(m, u);
            }
        }
        const auto fresh = toolui::text_field(
            ui, "mknew", entry("editor.anim3d.newMarkerName"_k, u.markerName, "editor.anim3d.newMarkerTip"_k));
        mark(nodes_, ui, "a3:marker:newname", fresh.node);
        if (fresh.changed) u.markerName = fresh.value;
        toolui::ButtonProps add = action("editor.anim3d.addMarker"_k);
        add.enabled = !u.markerName.empty();
        add.reason = "editor.anim3d.newMarkerTip"_k;
        if (press(ui, nodes_, "mkadd", "a3:marker:add", add)) {
            const double t = ed_.anim3d_snap(u.playhead);
            std::vector<AnimMarker> next = marks;
            next.push_back({static_cast<float>(t), u.markerName});
            u.selectedMarker = write(next) ? marker_index(m.markers(), u.markerName, t) : -1;
            u.selection.clear();
            selection_changed();
        }
        toolui::ButtonProps detect = action("editor.anim3d.detect"_k, "editor.anim3d.detectTip"_k);
        detect.enabled = m.has_rig();
        detect.reason = "editor.anim3d.needRig"_k;
        if (press(ui, nodes_, "mkdetect", "a3:marker:detect", detect)) {
            const Anim3DEdit edit = m.detect_markers();
            ed_.anim3d_commit(edit);
            u.selectedMarker = -1;
            if (edit.ok && edit.result.value("confidence", std::string()) != "high") {
                std::string why;
                if (edit.result.contains("reasons"))
                    for (const Json& reason : edit.result["reasons"])
                        if (reason.is_string()) why += (why.empty() ? "" : "; ") + reason.get<std::string>();
                if (!why.empty()) u.status = "Sync markers: " + why + ".";
            }
            sheet_.changed();
            ui.invalidate();
        }
    });
}

void Anim3DView::section_generate(toolui::Ui& ui) {
    part(ui, *ed_.shell_, nodes_, "generate", "editor.anim3d.generate"_k, false, [&] {
        Anim3DModel& m = model();
        Anim3DUi& u = ed_.anim3d_;
        const std::shared_ptr<const Anim3DClip> clip = m.clip();
        const std::string rigPath = m.rig_path();
        if (rigPath.empty() || !clip) {
            note(ui, "needrig", "editor.anim3d.needRigGenerate"_k, ColorRole::TextDim);
            return;
        }
        std::vector<toolui::DropOption> options;
        for (const std::string& kind : anim3d_generator_kinds())
            options.push_back({menus::escaped_key(kind), literal_text(kind)});
        toolui::DropDownProps kinds;
        kinds.name = "editor.anim3d.kind"_k;
        kinds.options = options;
        kinds.value = menus::escaped_key(u.kind);
        const auto picked = toolui::drop_down(ui, "kind", kinds);
        mark(nodes_, ui, "a3:kind", picked.node);
        if (picked.node != toolui::kNoNode) lists_.emplace_back("a3:kind:", ui.node(picked.node).id);
        if (picked.changed) {
            for (const std::string& kind : anim3d_generator_kinds())
                if (menus::escaped_key(kind) == picked.value) u.kind = kind;
            u.generateOutEdited = false;
            ui.invalidate();
        }
        if (!u.generateOutEdited) u.generateOut = "anim/" + anim3d::stem_of(rigPath) + "_" + u.kind + ".anim.json";
        const auto out = toolui::text_field(ui, "genout", entry("editor.anim3d.output"_k, u.generateOut));
        mark(nodes_, ui, "a3:genout", out.node);
        if (out.changed) {
            u.generateOut = out.value;
            u.generateOutEdited = true;
        }
        Json params = Json::object();
        bool good = true;
        if (!trim(u.generateParams).empty()) {
            const Json parsed = Json::parse(u.generateParams, nullptr, false);
            if (parsed.is_discarded() || !parsed.is_object())
                good = false;
            else
                params = parsed;
        }
        toolui::TextFieldProps given = entry("editor.anim3d.params"_k, u.generateParams, "editor.anim3d.paramsTip"_k);
        if (!good) given.error = "editor.anim3d.paramsError"_k;
        const auto typed = toolui::text_field(ui, "genparams", given);
        mark(nodes_, ui, "a3:genparams", typed.node);
        if (typed.changed) {
            u.generateParams = typed.value;
            ui.invalidate();
        }
        toolui::CheckboxProps replace;
        replace.name = "editor.anim3d.replace"_k;
        replace.value = u.replaceOutput ? toolui::CheckState::On : toolui::CheckState::Off;
        const auto replaced = toolui::checkbox(ui, "genreplace", replace);
        mark(nodes_, ui, "a3:genreplace", replaced.node);
        if (replaced.changed) {
            u.replaceOutput = replaced.checked;
            ui.invalidate();
        }
        toolui::ButtonProps make = action("editor.anim3d.generateButton"_k, "editor.anim3d.generateTip"_k);
        make.enabled = good && !u.generateOut.empty();
        make.reason = good ? "editor.anim3d.needOutput"_k : "editor.anim3d.paramsError"_k;
        // Writing over a file is the person's alone: that button has its own id (agent_ui_person.cpp).
        if (press(ui, nodes_, u.replaceOutput ? "generate-replace" : "generate", "a3:generate", make)) {
            const std::string file = u.generateOut;
            const Anim3DEdit edit = m.generate(u.kind, params, file, u.replaceOutput);
            ed_.anim3d_commit(edit);
            if (edit.ok) ed_.open_anim3d_clip(file, rigPath);
            ui.invalidate();
        }
    });
}

void Anim3DView::section_retarget(toolui::Ui& ui) {
    part(ui, *ed_.shell_, nodes_, "retarget", "editor.anim3d.retarget"_k, false, [&] {
        Anim3DModel& m = model();
        Anim3DUi& u = ed_.anim3d_;
        const std::shared_ptr<const Anim3DClip> clip = m.clip();
        const std::string rigPath = m.rig_path();
        if (rigPath.empty() || !clip) {
            note(ui, "needrig", "editor.anim3d.needRigRetarget"_k, ColorRole::TextDim);
            return;
        }
        std::vector<toolui::DropOption> options;
        for (const std::string& rig : u.rigList)
            if (rig != rigPath) options.push_back({menus::escaped_key(rig), literal_text(rig)});
        toolui::DropDownProps to;
        to.name = "editor.anim3d.targetRig"_k;
        to.options = options;
        to.value = u.retargetTo.empty() ? std::string() : menus::escaped_key(u.retargetTo);
        to.allowNone = true;
        const auto picked = toolui::drop_down(ui, "retargetto", to);
        mark(nodes_, ui, "a3:retargetto", picked.node);
        if (picked.node != toolui::kNoNode) lists_.emplace_back("a3:retargetrig:", ui.node(picked.node).id);
        if (picked.changed) {
            for (const std::string& rig : u.rigList)
                if (menus::escaped_key(rig) == picked.value) u.retargetTo = rig;
            u.retargetOutEdited = false;
            ui.invalidate();
        }
        if (!u.retargetOutEdited)
            u.retargetOut = "anim/" + anim3d::stem_of(clip->path) + "_" + anim3d::stem_of(u.retargetTo) + ".anim.json";
        const auto out = toolui::text_field(ui, "retout", entry("editor.anim3d.output"_k, u.retargetOut));
        mark(nodes_, ui, "a3:retout", out.node);
        if (out.changed) {
            u.retargetOut = out.value;
            u.retargetOutEdited = true;
        }
        toolui::CheckboxProps rest;
        rest.name = "editor.anim3d.matchRest"_k;
        rest.tooltip = "editor.anim3d.matchRestTip"_k;
        rest.value = u.retargetMatchRest ? toolui::CheckState::On : toolui::CheckState::Off;
        const auto matched = toolui::checkbox(ui, "retrest", rest);
        mark(nodes_, ui, "a3:retrest", matched.node);
        if (matched.changed) u.retargetMatchRest = matched.checked;
        toolui::ButtonProps make = action("editor.anim3d.retargetButton"_k, "editor.anim3d.retargetTip"_k);
        make.enabled = !u.retargetTo.empty() && !u.retargetOut.empty();
        make.reason = u.retargetTo.empty() ? "editor.anim3d.needTarget"_k : "editor.anim3d.needOutput"_k;
        if (press(ui, nodes_, u.replaceOutput ? "retarget-replace" : "retarget", "a3:retarget", make)) {
            const std::string file = u.retargetOut, target = u.retargetTo;
            const Anim3DEdit edit = m.retarget(target, file, u.replaceOutput, u.retargetMatchRest);
            ed_.anim3d_commit(edit);
            if (edit.ok) ed_.open_anim3d_clip(file, target);
            ui.invalidate();
        }
    });
}

void Anim3DView::declare_sheets(toolui::Ui& ui) {
    Anim3DModel& m = model();
    Anim3DUi& u = ed_.anim3d_;
    ui.row("sheettabs", wrap_row());
    const auto tab = [&](const char* key, const char* name, toolui::Text text, int index) {
        toolui::ButtonProps props = action(std::move(text));
        props.style = toolui::ButtonStyle::Toggle;
        props.on = u.sheetTab == index;
        if (press(ui, nodes_, key, name, props)) {
            u.sheetTab = index;
            ui.invalidate();
        }
    };
    tab("filmstrip", "a3:sheet:tab:filmstrip", "editor.anim3d.filmstripTab"_k, 0);
    tab("weights", "a3:sheet:tab:weights", "editor.anim3d.weightsTab"_k, 1);
    if (press(ui, nodes_, "close", "a3:sheet:close", action("editor.anim3d.closeSheets"_k))) {
        u.showSheets = false;
        ui.invalidate();
    }
    ui.close();
    const bool film = u.sheetTab == 0;
    const Anim3DUi::Sheet& sheet = film ? u.film : u.weights;
    if (sheet.what.empty()) {
        const std::string button = ui.strings().resolve(film ? "editor.anim3d.filmstrip"_k : "editor.anim3d.weights"_k);
        note(ui, "nothing", {"editor.anim3d.nothingDrawn"_k, Json{{"button", button}}}, ColorRole::TextDim);
        return;
    }
    if (!sheet.clip.empty() && sheet.clip != m.path())
        note(ui, "other", {"editor.anim3d.otherClip"_k, Json{{"clip", sheet.clip}}}, ColorRole::Danger);
    else if (film && sheet.revision != m.revision())
        note(ui, "stale", "editor.anim3d.stale"_k, ColorRole::Danger);
    if (!sheet.note.empty()) note(ui, "note", literal_text(sheet.note), ColorRole::TextDim);
    if (!sheet.error.empty()) note(ui, "error", literal_text(sheet.error), ColorRole::Danger);
    if (!sheet.tex.view || sheet.tex.w <= 0 || sheet.tex.h <= 0) return;
    const std::string id = ui.child_id("picture");
    const Rect last = ui.last_rect(id);
    const float scale = std::max(ui.scale(), 0.01f);
    toolui::NodeDesc desc;
    desc.kind = "animSheet";
    desc.role = toolui::Role::Image;
    desc.name = film ? "editor.anim3d.filmstripTab"_k : "editor.anim3d.weightsTab"_k;
    desc.layout.grow = 1.0f;
    desc.layout.minWidth = 0.0f;
    desc.layout.minHeight = 0.0f;
    auto picture = std::make_shared<toolui::Canvas>();
    picture->width = last.w;
    picture->height = last.h;
    if (last.w > 0.0f && last.h > 0.0f) {
        const float width = static_cast<float>(sheet.tex.w), height = static_cast<float>(sheet.tex.h);
        // Never larger than the picture itself.
        const float k = std::min({scale, last.w / width, last.h / height});
        toolui::CanvasImage image;
        image.rect = Rect{(last.w - width * k) * 0.5f, 0.0f, width * k, height * k};
        image.view = sheet.tex.view;
        picture->images.push_back(image);
    } else {
        ui.invalidate();
    }
    desc.canvas = std::move(picture);
    ui.leaf("picture", desc);
    nodes_.emplace_back(film ? "a3:sheet:filmstrip" : "a3:sheet:weights", id);
}

}  // namespace fa::editor
