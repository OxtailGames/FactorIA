#include "bone_section.h"

#include <algorithm>
#include <cmath>

#include "fa/toolui/widgets/menus.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::Text;
using toolui::operator""_k;

namespace {

// A box that offers the bones. Picks give the new key; the rows of the open list are named `name`:<bone's name>.
std::string bone_drop_down(toolui::Ui& ui, const ToolNamed& named, std::string_view name, std::string_view key,
                           const Text& label, const Text& tip, const std::vector<BoneChoice>& bones,
                           const std::string& value) {
    std::vector<toolui::DropOption> options;
    options.reserve(bones.size());
    for (const BoneChoice& bone : bones) options.push_back({bone.key, literal_text(bone.name)});
    toolui::DropDownProps props;
    props.name = label;
    props.options = options;
    props.value = value;
    props.tooltip = tip;
    props.layout = tool_field_layout();
    tool_mark(ui, named, name, key);
    const std::string node = named ? ui.child_id(key) : std::string();
    const toolui::DropDownResult r = toolui::drop_down(ui, key, props);
    if (r.open && named)
        for (const BoneChoice& bone : bones) {
            const std::size_t slash = bone.name.find_last_of('/');
            named(std::string(name) + ":" + bone.name.substr(slash == std::string::npos ? 0 : slash + 1),
                  node + ".list/rows/o:" + bone.key);
        }
    return r.changed ? r.value : value;
}

}  // namespace

void BoneSection::declare(toolui::Ui& ui, const BoneHost& host) {
    BoneUi& b = *host.state;
    bool& folded = host.rig ? open_ : spriteOpen_;
    toolui::SectionProps head;
    head.name = "editor.bone.title"_k;
    head.open = folded;
    tool_mark(ui, host.named, "bone:section", "tool");
    const toolui::SectionResult section = toolui::section_begin(ui, "tool", head);
    if (section.changed) {
        folded = section.open;
        ui.invalidate();
    }
    if (section.open) {
        if (host.playing) {
            tool_mark(ui, host.named, "bone:playing", "playing");
            panel_note(ui, "playing", "editor.bone.playing"_k);
        } else {
            if (!host.flat) {
                tool_mark(ui, host.named, "bone:notflat", "notflat");
                panel_note(ui, "notflat", "editor.bone.notFlat"_k);
            } else {
                ui.row("modes", panel_wrapping_row());
                const auto mode = [&](const char* key, const char* name, BoneTool tool, const Text& label,
                                      const Text& tip) {
                    tool_mark(ui, host.named, name, key);
                    const bool on = b.tool == tool;
                    if (tool_toggle(ui, key, label, on, tip)) host.setTool(on ? BoneTool::Off : tool);
                };
                mode("chain", "bone:tool:chain", BoneTool::Chain, "editor.bone.chain"_k, "editor.bone.chainTip"_k);
                mode("weights", "bone:tool:weights", BoneTool::Weights, "editor.bone.weights"_k,
                     "editor.bone.weightsTip"_k);
                mode("ik", "bone:tool:ik", BoneTool::Ik, "editor.bone.ik"_k, "editor.bone.ikTip"_k);
                ui.close();
                if (b.tool == BoneTool::Off) {
                    panel_note(ui, "off", "editor.bone.offHint"_k);
                } else {
                    tool_mark(ui, host.named, "bone:armed", "armed");
                    panel_note(ui, "armed", "editor.bone.armed"_k, false, true, false);
                }
                if (b.tool == BoneTool::Chain) declare_chain(ui, host);
                if (b.tool == BoneTool::Weights) declare_weights(ui, host);
                if (b.tool == BoneTool::Ik) declare_chains(ui, host);
                declare_bind(ui, host);
            }
            tool_mark(ui, host.named, "bone:rig:open", "autorig");
            if (tool_button(ui, "autorig", "editor.bone.autorig"_k, "editor.bone.autorigTip"_k)) host.autorig();
            if (!b.error.empty()) {
                tool_mark(ui, host.named, "bone:error", "error");
                panel_note(ui, "error", literal_text(b.error), true);
            }
        }
    }
    toolui::section_end(ui, section);
}

void BoneSection::declare_chain(toolui::Ui& ui, const BoneHost& host) {
    BoneUi& b = *host.state;
    panel_note(ui, "hang",
               host.parentName.empty() ? Text("editor.bone.hangNothing"_k)
                                       : Text("editor.bone.hang"_k, Json{{"name", host.parentName}}));
    tool_row(ui, "prefix-row", "editor.bone.prefix"_k);
    tool_mark(ui, host.named, "bone:chain:prefix", "prefix");
    toolui::TextFieldProps prefix;
    prefix.name = "editor.bone.prefix"_k;
    prefix.value = b.chainPrefix;
    prefix.tooltip = "editor.bone.prefixTip"_k;
    prefix.maxLength = 64;
    prefix.reportsEdits = false;
    prefix.layout = tool_field_layout();
    const toolui::TextFieldResult typed = toolui::text_field(ui, "prefix", prefix);
    if (typed.changed) b.chainPrefix = typed.value;
    ui.close();
    tool_mark(ui, host.named, "bone:chain:count", "count");
    panel_note(ui, "count",
               Text("editor.bone.count"_k,
                    Json{{"points", b.chain.size()}, {"bones", b.chain.empty() ? 0 : b.chain.size() - 1}}));
    ui.row("chain-buttons", panel_wrapping_row());
    tool_mark(ui, host.named, "bone:chain:finish", "finish");
    if (tool_button(ui, "finish", "editor.bone.finish"_k, "editor.bone.finishTip"_k, b.chain.size() >= 2))
        host.finish();
    tool_mark(ui, host.named, "bone:chain:cancel", "cancel");
    if (tool_button(ui, "cancel", "editor.bone.cancel"_k, "editor.bone.cancelTip"_k, !b.chain.empty()))
        host.cancel();
    ui.close();
}

void BoneSection::declare_bind(toolui::Ui& ui, const BoneHost& host) {
    BoneUi& b = *host.state;
    panel_note(ui, "bind-title", "editor.bone.bindTitle"_k, false, true, false);
    panel_note(ui, "sprite",
               host.spriteName.empty() ? Text("editor.bone.spriteNone"_k)
                                       : Text("editor.bone.sprite"_k, Json{{"name", host.spriteName}}));
    tool_row(ui, "root-row", "editor.bone.root"_k);
    b.bindRoot = bone_drop_down(ui, host.named, "bone:bindroot", "root", "editor.bone.root"_k,
                                "editor.bone.rootTip"_k, host.bones, b.bindRoot);
    ui.close();
    tool_mark(ui, host.named, "bone:bindselected", "use");
    if (tool_button(ui, "use", "editor.bone.useSelected"_k, "editor.bone.useSelectedTip"_k, host.boneSelected))
        host.useSelected();
    const auto count = [&](const char* key, const char* name, const Text& label, int& value) {
        tool_row(ui, std::string(key) + "-row", label);
        tool_mark(ui, host.named, name, key);
        toolui::NumberFieldProps props;
        props.name = label;
        props.value = value;
        props.min = 1.0;
        props.max = 64.0;
        props.step = 1.0;
        props.decimals = 0;
        props.tooltip = "editor.bone.meshTip"_k;
        props.layout = tool_field_layout();
        const toolui::NumberFieldResult r = toolui::number_field(ui, key, props);
        if (r.changed) value = static_cast<int>(std::lround(std::clamp(r.value, 1.0, 64.0)));
        ui.close();
    };
    count("columns", "bone:mesh:columns", "editor.bone.columns"_k, b.meshColumns);
    count("rows", "bone:mesh:rows", "editor.bone.rows"_k, b.meshRows);
    tool_mark(ui, host.named, "bone:bind", "bind");
    if (tool_button(ui, "bind", "editor.bone.bind"_k, "editor.bone.bindTip"_k)) host.bind();
}

void BoneSection::declare_weights(toolui::Ui& ui, const BoneHost& host) {
    BoneUi& b = *host.state;
    if (host.skinName.empty()) {
        tool_mark(ui, host.named, "bone:noskin", "noskin");
        panel_note(ui, "noskin", "editor.bone.noSkin"_k);
        return;
    }
    panel_note(ui, "skin",
               Text("editor.bone.skin"_k, Json{{"name", host.skinName}, {"bones", host.skinBones.size()}}));
    tool_row(ui, "bone-row", "editor.bone.bone"_k);
    const std::string picked =
        bone_drop_down(ui, host.named, "bone:weights:bone", "bone", "editor.bone.bone"_k, "editor.bone.boneTip"_k,
                       host.skinBones, std::to_string(b.boneIndex));
    for (const BoneChoice& bone : host.skinBones)
        if (bone.key == picked) b.boneIndex = std::stoi(bone.key);
    ui.close();
    tool_row(ui, "mode-row", "editor.bone.mode"_k);
    toolui::ChoiceProps mode;
    mode.name = "editor.bone.mode"_k;
    mode.choices.push_back({"add", "editor.bone.add"_k, {}, true, {}});
    mode.choices.push_back({"set", "editor.bone.set"_k, {}, true, {}});
    mode.choices.push_back({"smooth", "editor.bone.smooth"_k, {}, true, {}});
    static constexpr const char* kModes[] = {"add", "set", "smooth"};
    mode.value = kModes[std::clamp(b.mode, 0, 2)];
    mode.tooltip = "editor.bone.modeTip"_k;
    mode.reportsEdits = false;
    if (host.named) {
        const std::string node = ui.child_id("mode");
        for (const char* key : kModes) host.named(std::string("bone:mode:") + key, node + "/" + key);
    }
    const toolui::ChoiceResult chosen = toolui::segmented(ui, "mode", mode);
    if (chosen.changed) b.mode = chosen.value == "set" ? 1 : chosen.value == "smooth" ? 2 : 0;
    ui.close();
    tool_row(ui, "radius-row", "editor.bone.radius"_k);
    tool_mark(ui, host.named, "bone:radius", "radius");
    tool_slider(ui, "radius", "editor.bone.radius"_k, b.radius, 2.0f, 200.0f, 1.0, 0, "editor.bone.radiusTip"_k);
    ui.close();
    tool_row(ui, "strength-row", "editor.bone.strength"_k);
    tool_mark(ui, host.named, "bone:strength", "strength");
    tool_slider(ui, "strength", "editor.bone.strength"_k, b.strength, 0.0f, 1.0f, 0.01, 2,
                "editor.bone.strengthTip"_k);
    ui.close();
    tool_mark(ui, host.named, "bone:autoweights", "auto");
    if (tool_button(ui, "auto", "editor.bone.autoWeights"_k, "editor.bone.autoWeightsTip"_k)) host.autoWeights();
    panel_note(ui, "paint-hint", "editor.bone.paintHint"_k);
}

void BoneSection::declare_chains(toolui::Ui& ui, const BoneHost& host) {
    if (host.chains.empty()) {
        tool_mark(ui, host.named, "bone:noik", "noik");
        panel_note(ui, "noik", "editor.bone.noIk"_k);
        return;
    }
    for (std::size_t i = 0; i < host.chains.size() && i < kChains; ++i)
        panel_note(ui, "ik" + std::to_string(i), literal_text(host.chains[i]), false, false, false);
    if (host.chains.size() > kChains)
        panel_note(ui, "ik-more", Text("editor.bone.more"_k, Json{{"count", host.chains.size() - kChains}}));
    panel_note(ui, "ik-hint", "editor.bone.ikHint"_k);
}

}  // namespace fa::editor
