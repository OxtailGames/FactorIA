// The forms of the Animation panel's clips view (anim_clips_panel.cpp): "Generate a clip" (anim2d.generate), "Auto-rig"
// (rig2d.create) and "Motion matching" (anim3d.motion_debug). The commands they run are in anim_generate.cpp,
// bone_autorig.cpp and motion_debug.cpp.
//
// rig2d.split (one flat picture cut at joints) is not offered: it needs the position of every joint in pixels, and there
// is no tool to place them. It stays a command (docs/animation/ANIMATION_2D.md, "Bones and IK").
#include <algorithm>
#include <cmath>

#include "anim_clips_panel.h"

#include "editor_strings.h"
#include "editor_internal.h"
#include "fa/scene/animation.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/menus.h"
#include "motion_debug_model.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::operator""_k;

namespace {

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

// "assets/hero" -> "hero", "assets/hero.image.json" -> "hero".
std::string stem_of_source(std::string source) {
    while (!source.empty() && (source.back() == '/' || source.back() == '\\')) source.pop_back();
    return anim_stem_of(source);
}

void add_name(AnimNodes& nodes, const toolui::Ui& ui, const std::string& name, toolui::NodeIndex node) {
    if (node != toolui::kNoNode) nodes.emplace_back(name, ui.node(node).id);
}

void note(toolui::Ui& ui, std::string_view key, const toolui::Text& text, bool dim) {
    toolui::LabelProps label;
    label.text = text;
    label.wrap = true;
    label.dim = dim;
    label.selectable = !dim;
    toolui::label(ui, key, label);
}

bool check(toolui::Ui& ui, AnimNodes& nodes, std::string_view key, const std::string& at, const toolui::Text& name,
           const toolui::Text& tip, bool& value) {
    toolui::CheckboxProps props;
    props.name = name;
    props.tooltip = tip;
    props.value = value ? toolui::CheckState::On : toolui::CheckState::Off;
    const auto r = toolui::checkbox(ui, key, props);
    add_name(nodes, ui, at, r.node);
    if (r.changed) value = r.checked;
    return r.changed;
}

bool text_row(toolui::Ui& ui, AnimNodes& nodes, std::string_view key, const std::string& at, const toolui::Text& name,
              const toolui::Text& placeholder, const toolui::Text& tip, std::string& value) {
    toolui::TextFieldProps props;
    props.name = name;
    props.placeholder = placeholder;
    props.tooltip = tip;
    props.value = value;
    const auto r = toolui::text_field(ui, key, props);
    add_name(nodes, ui, at, r.node);
    if (r.value == value) return false;
    value = r.value;
    return true;
}

toolui::Layout form() {
    toolui::Layout layout;
    layout.gap = toolui::Space::X6;
    layout.shrink = 0.0f;
    return layout;
}

}  // namespace

void AnimClipsPanel::declare_generate(toolui::Ui& ui) {
    AnimUi& u = ed_.anim_;
    toolui::SectionProps props;
    props.name = "editor.anim.generateSection"_k;
    props.open = generateOpen_;
    props.layout = form();
    const std::string id = ui.child_id("generate");
    const auto section = toolui::section_begin(ui, "generate", props);
    nodes_.emplace_back("anim:section:generate", id + "/header");
    if (section.changed) {
        generateOpen_ = section.open;
        ui.invalidate();
    }
    if (section.open && ed_.engine_) {
        if (!u.genKinds.is_array() || u.genKinds.empty()) {  // the kinds are the command's own list, read once
            const CommandResult r = ed_.engine_->commands().call("anim2d.generators", Json::object());
            if (r.ok && r.result.is_object() && r.result.contains("generators")) u.genKinds = r.result["generators"];
        }
        if (!u.genKinds.is_array() || u.genKinds.empty()) {
            note(ui, "none", "editor.anim.noKinds"_k, true);
        } else {
            note(ui, "intro", "editor.anim.generateIntro"_k, true);
            // The rig: the prefab the selected entity was made from, until the field is typed over.
            if (!u.genRigEdited)
                if (const std::string p = prefab_of(ed_.world(), ed_.anim_owner()); !p.empty()) u.genRig = p;
            const Json* kind = find_kind(u.genKinds, u.genKind);
            if (!kind) {
                u.genKind = u.genKinds[0].value("kind", std::string("idle"));
                kind = &u.genKinds[0];
                u.genParams = Json::object();
            }
            std::vector<toolui::DropOption> kinds;
            for (const Json& k : u.genKinds) {
                const std::string name = k.value("kind", std::string());
                toolui::DropOption option{name, literal_text(name)};
                option.tooltip = described(ui.strings(), "animation", name, k.value("doc", std::string()));
                kinds.push_back(std::move(option));
            }
            toolui::DropDownProps drop;
            drop.name = "editor.anim.kind"_k;
            drop.options = kinds;
            drop.value = u.genKind;
            drop.tooltip = described(ui.strings(), "animation", u.genKind, kind->value("doc", std::string()));
            const auto picked = toolui::drop_down(ui, "kind", drop);
            add_name(nodes_, ui, "anim:gen:kind", picked.node);
            if (picked.node != toolui::kNoNode) lists_.emplace_back("anim:gen:kind:", ui.node(picked.node).id);
            if (picked.changed && picked.value != u.genKind) {
                u.genKind = picked.value;
                u.genParams = Json::object();
                u.genOutEdited = false;
                kind = find_kind(u.genKinds, u.genKind);
                ui.invalidate();
            }
            if (text_row(ui, nodes_, "rig", "anim:gen:rig", "editor.anim.rig"_k, "editor.anim.rigHint"_k,
                         "editor.anim.rigTip"_k, u.genRig)) {
                u.genRigEdited = true;
                u.genOutEdited = false;
            }
            if (!u.genOutEdited)
                u.genOut = u.genRig.empty() ? std::string()
                                            : "anim/" + anim_stem_of(u.genRig) + "_" + u.genKind + ".anim.json";
            if (text_row(ui, nodes_, "out", "anim:gen:out", "editor.anim.out"_k, "editor.anim.outHint"_k,
                         "editor.anim.outTip"_k, u.genOut))
                u.genOutEdited = true;
            // The parameters of the kind, as its catalog entry describes them.
            if (kind && kind->contains("params") && (*kind)["params"].is_array()) {
                for (const Json& p : (*kind)["params"]) {
                    const std::string name = p.value("name", std::string());
                    const std::string type = p.value("type", std::string());
                    const toolui::Text tip = described(ui.strings(), "animationParam", u.genKind + "." + name,
                                                       p.value("doc", std::string()));
                    const std::string key = "param:" + menus::escaped_key(name);
                    const std::string at = "anim:gen:param:" + name;
                    const bool set = u.genParams.contains(name);
                    if (type == "number") {
                        const double low = p.value("min", 0.0), high = p.value("max", 1.0);
                        toolui::NumberFieldProps number;
                        number.name = literal_text(name);
                        number.tooltip = tip;
                        number.value = set && u.genParams[name].is_number() ? u.genParams[name].get<double>()
                                                                            : p.value("default", 0.0);
                        number.min = low;
                        number.max = high;
                        number.step = std::max(0.001, (high - low) * 0.002);
                        number.decimals = 3;
                        const auto r = toolui::number_field(ui, key, number);
                        add_name(nodes_, ui, at, r.node);
                        if (r.changed) u.genParams[name] = std::round(std::clamp(r.value, low, high) * 1000.0) / 1000.0;
                    } else if (type == "boolean") {
                        bool value = set && u.genParams[name].is_boolean() ? u.genParams[name].get<bool>()
                                                                           : p.value("default", false);
                        if (check(ui, nodes_, key, at, literal_text(name), tip, value)) u.genParams[name] = value;
                    } else if (type == "string" && p.contains("values") && p["values"].is_array()) {
                        std::vector<toolui::DropOption> values;
                        for (const Json& v : p["values"])
                            if (v.is_string())
                                values.push_back({v.get<std::string>(), literal_text(v.get<std::string>())});
                        toolui::DropDownProps choice;
                        choice.name = literal_text(name);
                        choice.tooltip = tip;
                        choice.options = values;
                        choice.value = set && u.genParams[name].is_string() ? u.genParams[name].get<std::string>()
                                                                            : p.value("default", std::string());
                        const auto r = toolui::drop_down(ui, key, choice);
                        add_name(nodes_, ui, at, r.node);
                        if (r.node != toolui::kNoNode) lists_.emplace_back(at + ":", ui.node(r.node).id);
                        if (r.changed) u.genParams[name] = r.value;
                    }
                }
            }
            check(ui, nodes_, "overwrite", "anim:gen:overwrite", "editor.anim.overwrite"_k,
                  "editor.anim.overwriteTip"_k, u.genOverwrite);
            const bool ready = !u.genRig.empty() && !u.genOut.empty();
            toolui::ButtonProps run;
            run.name = "editor.anim.generate"_k;
            run.tooltip = "editor.anim.generateTip"_k;
            run.enabled = ready;
            run.reason = "editor.anim.generateNeeds"_k;
            run.layout.alignSelf = toolui::Align::Start;
            // Another node while it would replace a file: what an agent may press is said by node.
            const auto r = toolui::button(ui, u.genOverwrite ? "generate-replace" : "generate", run);
            add_name(nodes_, ui, "anim:gen:generate", r.node);
            if (r.clicked) {
                (void)ed_.anim_generate_clip();
                ui.invalidate();
            }
            if (!u.genError.empty()) note(ui, "error", literal_text(u.genError), false);
        }
    }
    toolui::section_end(ui, section);
}

void AnimClipsPanel::declare_autorig(toolui::Ui& ui) {
    BoneUi& b = ed_.bone_;
    toolui::SectionProps props;
    props.name = "editor.anim.rigSection"_k;
    props.open = rigOpen_;
    props.layout = form();
    const std::string id = ui.child_id("autorig");
    const auto section = toolui::section_begin(ui, "autorig", props);
    nodes_.emplace_back("bone:rig:section", id + "/header");
    if (revealRig_) {
        revealRig_ = false;
        ed_.shell_->reveal(id);
    }
    if (section.changed) {
        rigOpen_ = section.open;
        ui.invalidate();
    }
    if (section.open && ed_.engine_) {
        if (!b.rigTemplates.is_array() || b.rigTemplates.empty()) {  // the templates are the command's own list
            const CommandResult r = ed_.engine_->commands().call("rig2d.templates", Json::object());
            if (r.ok && r.result.is_object() && r.result.contains("templates")) b.rigTemplates = r.result["templates"];
        }
        note(ui, "intro", "editor.anim.rigIntro"_k, true);
        if (text_row(ui, nodes_, "source", "bone:rig:source", "editor.anim.source"_k, "editor.anim.sourceHint"_k,
                     "editor.anim.sourceTip"_k, b.rigSource))
            b.rigOutEdited = false;
        if (!b.rigOutEdited) {
            const std::string stem = stem_of_source(b.rigSource);
            b.rigOut = stem.empty() ? std::string() : "prefabs/" + stem + ".prefab.json";
        }
        if (text_row(ui, nodes_, "out", "bone:rig:out", "editor.anim.prefab"_k, "editor.anim.prefabHint"_k,
                     "editor.anim.prefabTip"_k, b.rigOut))
            b.rigOutEdited = true;
        std::vector<toolui::DropOption> templates;
        templates.push_back({"auto", "editor.anim.templateAuto"_k});
        if (b.rigTemplates.is_array())
            for (const Json& t : b.rigTemplates) {
                const std::string name = t.value("id", std::string());
                toolui::DropOption option{name, literal_text(name)};
                option.tooltip = literal_text(t.value("summary", std::string()));
                templates.push_back(std::move(option));
            }
        toolui::DropDownProps drop;
        drop.name = "editor.anim.template"_k;
        drop.tooltip = "editor.anim.templateTip"_k;
        drop.options = templates;
        drop.value = b.rigTemplate.empty() ? std::string("auto") : b.rigTemplate;
        const auto picked = toolui::drop_down(ui, "template", drop);
        add_name(nodes_, ui, "bone:rig:template", picked.node);
        if (picked.node != toolui::kNoNode) lists_.emplace_back("bone:rig:template:", ui.node(picked.node).id);
        if (picked.changed) b.rigTemplate = picked.value == "auto" ? std::string() : picked.value;
        check(ui, nodes_, "ik", "bone:rig:ik", "editor.anim.ik"_k, "editor.anim.ik"_k, b.rigIk);
        check(ui, nodes_, "springs", "bone:rig:springs", "editor.anim.springs"_k, "editor.anim.springsTip"_k,
              b.rigSprings);
        check(ui, nodes_, "skin", "bone:rig:skin", "editor.anim.skin"_k, "editor.anim.skinTip"_k, b.rigSkin);
        check(ui, nodes_, "pixelart", "bone:rig:pixelart", "editor.anim.pixelArt"_k, "editor.anim.pixelArt"_k,
              b.rigPixelArt);
        check(ui, nodes_, "overwrite", "bone:rig:overwrite", "editor.anim.overwritePrefab"_k,
              "editor.anim.overwriteTip"_k, b.rigOverwrite);
        const bool ready = !b.rigOut.empty() && b.rigSource != "assets/" && !b.rigSource.empty();
        toolui::ButtonProps run;
        run.name = "editor.anim.makeRig"_k;
        run.tooltip = "editor.anim.makeRigTip"_k;
        run.enabled = ready;
        run.reason = "editor.anim.makeRigNeeds"_k;
        run.layout.alignSelf = toolui::Align::Start;
        const auto r = toolui::button(ui, b.rigOverwrite ? "create-replace" : "create", run);
        add_name(nodes_, ui, "bone:rig:create", r.node);
        if (r.clicked) {
            (void)ed_.bone_autorig();
            ui.invalidate();
        }
        if (!b.rigNote.empty()) note(ui, "note", literal_text(b.rigNote), true);
        if (!b.rigError.empty()) note(ui, "error", literal_text(b.rigError), false);
    }
    toolui::section_end(ui, section);
}

void AnimClipsPanel::declare_motion(toolui::Ui& ui, AnimNodes& nodes) {
    if (!ed_.refresh_motion_debug(ed_.selected())) {
        ed_.motionDebugOpen_ = false;
        return;
    }
    // Born closed while editing: Play opens it and Stop closes it, once per change (a press in between is the user's).
    const bool playing = ed_.play_ != PlayState::Edit;
    if (playing != ed_.motionDebugWasPlaying_) motionOpen_ = playing;
    ed_.motionDebugWasPlaying_ = playing;
    toolui::SectionProps props;
    props.name = "editor.anim.motion"_k;
    props.open = motionOpen_;
    props.layout = form();
    const std::string id = ui.child_id("motion");
    const auto section = toolui::section_begin(ui, "motion", props);
    nodes.emplace_back("md:header", id + "/header");
    if (section.changed) {
        motionOpen_ = section.open;
        ui.invalidate();
    }
    ed_.motionDebugOpen_ = section.open;
    if (section.open) {
        const std::vector<std::string> lines = motion_debug_lines(ed_.motionDebug_);
        for (std::size_t i = 0; i < lines.size(); ++i) {
            toolui::LabelProps line;
            line.text = literal_text(lines[i]);
            line.wrap = i > 0;
            const auto r = toolui::label(ui, "line" + std::to_string(i), line);
            if (i == 0) add_name(nodes, ui, "md:title", r.node);
        }
        if (ed_.play_ == PlayState::Edit) note(ui, "edit", "editor.anim.motionEdit"_k, true);
        check(ui, nodes, "show", "md:show", "editor.anim.motionShow"_k, "editor.anim.motionShowTip"_k,
              ed_.showMotionDebug_);
        const std::vector<std::string> jumps = motion_debug_jump_lines(ed_.motionDebug_);
        if (!jumps.empty()) {
            toolui::SectionProps last;
            last.name = "editor.anim.jumps"_k;
            last.defaultOpen = false;
            last.layout = form();
            toolui::section(ui, "jumps", last, [&] {
                for (std::size_t i = 0; i < jumps.size(); ++i) {
                    toolui::LabelProps line;
                    line.text = literal_text(jumps[i]);
                    toolui::label(ui, "jump" + std::to_string(i), line);
                }
            });
        }
    }
    toolui::section_end(ui, section);
}

}  // namespace fa::editor
