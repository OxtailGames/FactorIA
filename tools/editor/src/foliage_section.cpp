#include "foliage_section.h"

#include <algorithm>
#include <charconv>
#include <cmath>
#include <format>

namespace fa::editor {

using toolui::Text;
using toolui::literal_text;
using toolui::operator""_k;

void FoliageSection::declare(toolui::Ui& ui, const FoliageHost& host) {
    FoliageUi& t = *host.state;
    toolui::SectionProps head;
    head.name = "editor.foliage.title"_k;
    head.open = open_;
    tool_mark(ui, host.named, "fol:section", "tool");
    const toolui::SectionResult section = toolui::section_begin(ui, "tool", head);
    if (section.changed) {
        open_ = section.open;
        ui.invalidate();
    }
    if (section.open) {
        if (host.playing) {
            tool_mark(ui, host.named, "fol:playing", "playing");
            panel_note(ui, "playing", "editor.foliage.playing"_k);
        } else {
            tool_mark(ui, host.named, "fol:foliage", "foliage");
            toolui::LabelProps foliage;
            foliage.text = Text("editor.foliage.foliage"_k, Json{{"name", host.name}});
            foliage.tooltip = "editor.foliage.foliageTip"_k;
            toolui::label(ui, "foliage", foliage);
            if (!host.hasGround) {
                tool_mark(ui, host.named, "fol:noground", "no-ground");
                panel_note(ui, "no-ground", "editor.foliage.noGround"_k, true);
            } else {
                brush_clamp(t.brush, host.maxRadius);
                ui.row("modes", panel_wrapping_row());
                const auto mode = [&](const char* key, const char* name, FoliageMode m, const Text& label,
                                      const Text& tip) {
                    tool_mark(ui, host.named, name, key);
                    const bool on = t.mode == m;
                    if (tool_toggle(ui, key, label, on, tip)) host.setMode(on ? FoliageMode::Off : m);
                };
                mode("add", "fol:mode:add", FoliageMode::Add, "editor.foliage.add"_k, "editor.foliage.addTip"_k);
                mode("remove", "fol:mode:remove", FoliageMode::Remove, "editor.foliage.remove"_k,
                     "editor.foliage.removeTip"_k);
                ui.close();
                if (t.mode == FoliageMode::Off) {
                    panel_note(ui, "off", "editor.foliage.offHint"_k);
                } else {
                    tool_mark(ui, host.named, "fol:armed", "armed");
                    panel_note(ui, "armed", "editor.foliage.armed"_k, false, true, false);
                    declare_brush(ui, host);
                }
                declare_whole(ui, host);
            }
            if (!t.error.empty()) {
                tool_mark(ui, host.named, "fol:error", "error");
                panel_note(ui, "error", literal_text(t.error), true);
            }
        }
    }
    toolui::section_end(ui, section);
}

void FoliageSection::declare_brush(toolui::Ui& ui, const FoliageHost& host) {
    FoliageUi& t = *host.state;
    tool_row(ui, "radius-row", "editor.foliage.radius"_k);
    tool_mark(ui, host.named, "fol:radius", "radius");
    tool_number(ui, "radius", "editor.foliage.radius"_k, t.brush.radius, kBrushMinRadius, host.maxRadius, 2,
                "editor.foliage.radiusTip"_k);
    ui.close();
    if (t.mode == FoliageMode::Add) {
        tool_mark(ui, host.named, "fol:ruledensity", "rule-density");
        tool_check(ui, "rule-density", "editor.foliage.ruleDensity"_k, t.ruleDensity,
                   "editor.foliage.ruleDensityTip"_k);
        // One stamp must fit the command's work budget (foliage.paint visits (2 r sqrt(density) + 2)^2 grid cells a
        // stamp): the slider stops where a stamp of this radius stops fitting, and says so.
        const float sliderMax = static_cast<float>(std::clamp(foliage_max_density(t.brush.radius), 0.01, 20.0));
        // The number shown is what this radius allows; t.density keeps the user's choice until they touch it, so
        // widening the brush and narrowing it again gives back the density they had set.
        float shown = std::min(t.density, sliderMax);
        tool_row(ui, "density-row", "editor.foliage.density"_k);
        tool_mark(ui, host.named, "fol:density", "density");
        if (tool_number(ui, "density", "editor.foliage.density"_k, shown, 0.01f, sliderMax, 2,
                        "editor.foliage.densityTip"_k, !t.ruleDensity))
            t.density = shown;
        ui.close();
        if (sliderMax < 20.0f) {
            tool_mark(ui, host.named, "fol:densitylimit", "density-limit");
            panel_note(ui, "density-limit",
                       Text("editor.foliage.densityLimit"_k, Json{{"radius", std::format("{:.0f}", t.brush.radius)},
                                                                   {"density", std::format("{:.2f}", sliderMax)}}));
        }
        if (t.ruleDensity && host.ruleDensity > foliage_max_density(t.brush.radius)) {
            tool_mark(ui, host.named, "fol:ruledensitylimit", "rule-limit");
            panel_note(ui, "rule-limit",
                       Text("editor.foliage.ruleTooDense"_k,
                            Json{{"density", std::format("{:.2f}", host.ruleDensity)},
                                 {"radius", std::format("{:.0f}", t.brush.radius)},
                                 {"max", std::format("{:.0f}", foliage_max_radius(host.ruleDensity))}}),
                       true);
        }
    }
    // The mesh the brush is limited to (add: only that mesh is planted; remove: only that mesh is erased).
    const Json& meshes = host.foliage->meshes;
    const int count = static_cast<int>(std::min<std::size_t>(meshes.size(), kMeshes));
    if (t.mesh >= count) t.mesh = -1;
    if (meshes_.empty() || meshesRevision_ != host.revision || meshesOf_ != host.id) {
        meshesRevision_ = host.revision;
        meshesOf_ = host.id;
        meshes_.clear();
        meshes_.push_back({"all", "editor.foliage.everyMesh"_k});
        for (int i = 0; i < count; ++i) {
            const Json& mesh = meshes[static_cast<std::size_t>(i)];
            if (!mesh.is_string() || mesh.get_ref<const std::string&>().empty()) continue;
            meshes_.push_back({std::to_string(i), literal_text(mesh.get<std::string>())});
        }
    }
    tool_row(ui, "mesh-row", "editor.foliage.mesh"_k);
    tool_mark(ui, host.named, "fol:mesh", "mesh");
    toolui::DropDownProps mesh;
    mesh.name = "editor.foliage.mesh"_k;
    mesh.options = meshes_;
    mesh.value = t.mesh < 0 ? std::string("all") : std::to_string(t.mesh);
    mesh.tooltip = "editor.foliage.meshTip"_k;
    mesh.layout = tool_field_layout();
    const toolui::DropDownResult picked = toolui::drop_down(ui, "mesh", mesh);
    if (picked.changed) {
        int index = -1;
        std::from_chars(picked.value.data(), picked.value.data() + picked.value.size(), index);
        t.mesh = picked.value == "all" ? -1 : index;
        ui.invalidate();
    }
    ui.close();
}

void FoliageSection::declare_whole(toolui::Ui& ui, const FoliageHost& host) {
    FoliageUi& t = *host.state;
    panel_note(ui, "whole", "editor.foliage.whole"_k);
    ui.row("whole-row", panel_wrapping_row());
    tool_mark(ui, host.named, "fol:scatter", "scatter");
    if (tool_button(ui, "scatter", "editor.foliage.scatter"_k,
                    host.hasRule ? "editor.foliage.scatterTip"_k : "editor.foliage.scatterNeedsRule"_k, host.hasRule)) {
        t.clearArmed = false;
        host.scatter();
    }
    tool_mark(ui, host.named, "fol:clear", "clear");
    toolui::ButtonProps clear;
    clear.name = t.clearArmed ? "editor.foliage.clearAgain"_k : "editor.foliage.clear"_k;
    clear.tooltip = "editor.foliage.clearTip"_k;
    if (toolui::button(ui, "clear", clear).clicked) {
        // A destroyed instance field is one undo step, but the history is 64 steps: ask first.
        if (!t.clearArmed) {
            t.clearArmed = true;
            ui.invalidate();
        } else {
            t.clearArmed = false;
            host.clear();
        }
    }
    ui.close();
    tool_mark(ui, host.named, "fol:file", "file");
    if (host.foliage->instances.empty())
        panel_note(ui, "file", "editor.foliage.noFile"_k);
    else
        panel_note(ui, "file", Text("editor.foliage.file"_k, Json{{"path", host.foliage->instances}}));
    if (t.instances >= 0 && t.instancesOf == host.id) {
        tool_mark(ui, host.named, "fol:status", "status");
        panel_note(ui, "status", Text("editor.foliage.instances"_k, Json{{"count", t.instances}}));
    }
    panel_note(ui, "cost", "editor.foliage.cost"_k);
}

}  // namespace fa::editor
