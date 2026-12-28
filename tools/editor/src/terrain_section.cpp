#include "terrain_section.h"

#include <algorithm>
#include <cmath>

namespace fa::editor {

using toolui::Text;
using toolui::literal_text;
using toolui::operator""_k;

std::string terrain_layer_name(const Json& layer, int index) {
    std::string name = "Layer " + std::to_string(index);
    if (layer.is_object() && layer.contains("albedo") && layer["albedo"].is_string()) {
        const std::string& path = layer["albedo"].get_ref<const std::string&>();
        if (!path.empty()) {
            const std::size_t slash = path.find_last_of('/');
            std::string stem = path.substr(slash == std::string::npos ? 0 : slash + 1);
            const std::size_t dot = stem.find('.');
            if (dot != std::string::npos && dot > 0) stem.resize(dot);
            name = std::move(stem);
        }
    }
    return name;
}

void TerrainSection::declare(toolui::Ui& ui, const TerrainHost& host) {
    TerrainUi& t = *host.state;
    toolui::SectionProps head;
    head.name = "editor.terrain.title"_k;
    head.open = open_;
    tool_mark(ui, host.named, "ter:section", "tool");
    const toolui::SectionResult section = toolui::section_begin(ui, "tool", head);
    if (section.changed) {
        open_ = section.open;
        ui.invalidate();
    }
    if (section.open) {
        if (host.playing) {
            tool_mark(ui, host.named, "ter:playing", "playing");
            panel_note(ui, "playing", "editor.terrain.playing"_k);
        } else if (host.problem) {
            tool_mark(ui, host.named, "ter:problem", "problem");
            panel_note(ui, "problem",
                       Text("editor.terrain.problem"_k, Json{{"name", host.name}, {"why", *host.problem}}), true);
        } else {
            brush_clamp(t.brush, host.maxRadius);
            tool_mark(ui, host.named, "ter:terrain", "terrain");
            toolui::LabelProps terrain;
            terrain.text = Text("editor.terrain.terrain"_k, Json{{"name", host.name}});
            terrain.tooltip = "editor.terrain.terrainTip"_k;
            toolui::label(ui, "terrain", terrain);
            ui.row("modes", panel_wrapping_row());
            const auto mode = [&](const char* key, const char* name, TerrainMode m, const Text& label, const Text& tip) {
                tool_mark(ui, host.named, name, key);
                const bool on = t.mode == m;
                if (tool_toggle(ui, key, label, on, tip)) host.setMode(on ? TerrainMode::Off : m);
            };
            mode("sculpt", "ter:mode:sculpt", TerrainMode::Sculpt, "editor.terrain.sculpt"_k,
                 "editor.terrain.sculptTip"_k);
            mode("paint", "ter:mode:paint", TerrainMode::Paint, "editor.terrain.paint"_k,
                 "editor.terrain.paintTip"_k);
            mode("holes", "ter:mode:holes", TerrainMode::Holes, "editor.terrain.holes"_k,
                 "editor.terrain.holesTip"_k);
            ui.close();
            if (t.mode == TerrainMode::Off) {
                panel_note(ui, "off", "editor.terrain.offHint"_k);
            } else {
                tool_mark(ui, host.named, "ter:armed", "armed");
                panel_note(ui, "armed", "editor.terrain.armed"_k, false, true, false);
            }
            if (t.mode == TerrainMode::Sculpt) declare_sculpt(ui, host);
            if (t.mode == TerrainMode::Paint) declare_layers(ui, host);
            if (t.mode == TerrainMode::Holes) {
                tool_row(ui, "holes-row", "editor.terrain.holes"_k);
                tool_mark(ui, host.named, "ter:holes", "holes");
                toolui::ChoiceProps holes;
                holes.name = "editor.terrain.holes"_k;
                holes.choices.push_back({"cut", "editor.terrain.cut"_k, {}, true, {}});
                holes.choices.push_back({"fill", "editor.terrain.fill"_k, {}, true, {}});
                holes.value = t.cut ? "cut" : "fill";
                holes.tooltip = "editor.terrain.holesModeTip"_k;
                holes.reportsEdits = false;
                const toolui::ChoiceResult r = toolui::segmented(ui, "holes", holes);
                if (host.named) {
                    host.named("ter:holes:cut", ui.child_id("holes") + "/cut");
                    host.named("ter:holes:fill", ui.child_id("holes") + "/fill");
                }
                if (r.changed) t.cut = r.value == "cut";
                ui.close();
            }
            if (t.mode != TerrainMode::Off) declare_brush(ui, host);
            tool_mark(ui, host.named, "ter:status", "status");
            panel_note(ui, "status",
                       Text(host.unsaved ? "editor.terrain.statusUnsaved"_k : "editor.terrain.status"_k,
                            Json{{"samples", host.samples}, {"count", host.undoSteps}}));
            if (!t.error.empty()) {
                tool_mark(ui, host.named, "ter:error", "error");
                panel_note(ui, "error", literal_text(t.error), true);
            }
        }
    }
    toolui::section_end(ui, section);
}

void TerrainSection::declare_sculpt(toolui::Ui& ui, const TerrainHost& host) {
    TerrainUi& t = *host.state;
    ui.row("sculpt-tools", panel_wrapping_row());
    const auto tool = [&](const char* key, const char* name, SculptTool which, const Text& label, const Text& tip) {
        tool_mark(ui, host.named, name, key);
        if (tool_toggle(ui, key, label, t.sculpt == which, tip)) {
            t.sculpt = which;
            ui.invalidate();
        }
    };
    tool("raise", "ter:sculpt:raise", SculptTool::Raise, "editor.terrain.raise"_k, "editor.terrain.raiseTip"_k);
    tool("lower", "ter:sculpt:lower", SculptTool::Lower, "editor.terrain.lower"_k, "editor.terrain.lowerTip"_k);
    tool("smooth", "ter:sculpt:smooth", SculptTool::Smooth, "editor.terrain.smooth"_k, "editor.terrain.smoothTip"_k);
    tool("flatten", "ter:sculpt:flatten", SculptTool::Flatten, "editor.terrain.flatten"_k,
         "editor.terrain.flattenTip"_k);
    ui.close();
    if (t.sculpt == SculptTool::Raise || t.sculpt == SculptTool::Lower) {
        tool_row(ui, "amount-row", "editor.terrain.amount"_k);
        tool_mark(ui, host.named, "ter:amount", "amount");
        tool_number(ui, "amount", "editor.terrain.amount"_k, t.amount, 0.001f, 100.0f, 3,
                    "editor.terrain.amountTip"_k);
        ui.close();
    }
    if (t.sculpt != SculptTool::Flatten) return;
    tool_mark(ui, host.named, "ter:flatten:auto", "auto");
    tool_check(ui, "auto", "editor.terrain.flattenAuto"_k, t.flattenAuto, "editor.terrain.flattenAutoTip"_k);
    tool_row(ui, "height-row", "editor.terrain.height"_k);
    tool_mark(ui, host.named, "ter:flatten:height", "height");
    tool_number(ui, "height", "editor.terrain.height"_k, t.flattenHeight, -100000.0f, 100000.0f, 3,
                "editor.terrain.heightTip"_k, !t.flattenAuto);
    ui.close();
    tool_mark(ui, host.named, "ter:flatten:pick", "pick");
    if (tool_toggle(ui, "pick", t.pickingHeight ? "editor.terrain.picking"_k : "editor.terrain.pick"_k,
                    t.pickingHeight, "editor.terrain.pickTip"_k))
        t.pickingHeight = !t.pickingHeight;
}

void TerrainSection::declare_layers(toolui::Ui& ui, const TerrainHost& host) {
    TerrainUi& t = *host.state;
    const Json* layers = host.layers;
    if (!layers || !layers->is_array() || layers->empty()) {
        tool_mark(ui, host.named, "ter:nolayers", "no-layers");
        panel_note(ui, "no-layers", "editor.terrain.noLayers"_k);
        return;
    }
    const int n = static_cast<int>(std::min<std::size_t>(layers->size(), kLayers));
    t.layer = std::clamp(t.layer, 0, n - 1);
    static constexpr const char* kRows[kLayers] = {"l0", "l1", "l2", "l3", "l4", "l5", "l6", "l7"};
    for (int i = 0; i < n; ++i) {
        const Json& layer = (*layers)[static_cast<std::size_t>(i)];
        ui.row(kRows[i], panel_line());
        std::optional<ToolThumbnail> thumbnail;
        if (host.thumbnail && layer.is_object() && layer.contains("albedo") && layer["albedo"].is_string() &&
            !layer["albedo"].get_ref<const std::string&>().empty())
            thumbnail = host.thumbnail(layer["albedo"].get_ref<const std::string&>());
        tool_swatch(ui, "swatch", thumbnail, 24.0f);
        if (host.named) host.named("ter:layer:" + std::to_string(i), ui.child_id("pick"));
        toolui::ButtonProps pick;
        pick.name = literal_text(terrain_layer_name(layer, i));
        pick.style = toolui::ButtonStyle::Toggle;
        pick.on = t.layer == i;
        pick.layout = panel_filling();
        if (toolui::button(ui, "pick", pick).clicked) {
            t.layer = i;
            ui.invalidate();
        }
        ui.close();
    }
}

void TerrainSection::declare_brush(toolui::Ui& ui, const TerrainHost& host) {
    TerrainUi& t = *host.state;
    tool_row(ui, "radius-row", "editor.terrain.radius"_k);
    tool_mark(ui, host.named, "ter:radius", "radius");
    tool_number(ui, "radius", "editor.terrain.radius"_k, t.brush.radius, kBrushMinRadius, host.maxRadius, 2,
                "editor.terrain.radiusTip"_k);
    ui.close();
    if (t.mode != TerrainMode::Holes) {
        tool_row(ui, "strength-row", "editor.terrain.strength"_k);
        tool_mark(ui, host.named, "ter:strength", "strength");
        tool_slider(ui, "strength", "editor.terrain.strength"_k, t.brush.strength, 0.0f, 1.0f, 0.0, 2,
                    "editor.terrain.strengthTip"_k);
        ui.close();
        tool_row(ui, "falloff-row", "editor.terrain.falloff"_k);
        tool_mark(ui, host.named, "ter:falloff", "falloff");
        tool_slider(ui, "falloff", "editor.terrain.falloff"_k, t.brush.falloff, 0.0f, 1.0f, 0.0, 2,
                    "editor.terrain.falloffTip"_k);
        ui.close();
    }
    brush_clamp(t.brush, host.maxRadius);
}

}  // namespace fa::editor
