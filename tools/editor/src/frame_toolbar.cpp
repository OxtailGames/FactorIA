#include "frame_toolbar.h"

#include <algorithm>
#include <array>

#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/menus.h"
#include "level_sections.h"
#include "tool_sections.h"

namespace fa::editor {

using toolui::operator""_k;

namespace {

enum Item : std::size_t { kSelect, kMove, kTurn, kSize, kPanels, kExport, kRun, kStop, kItems };

struct Look {
    toolui::TextKey name, tip;
    toolui::Icon icon;
    const char* key;
};

// What to give up, in order, while the row is too wide: first names, then places.
struct Step {
    Item item;
    bool toMore;
};
constexpr Step kSteps[] = {{kExport, false}, {kSize, false},  {kTurn, false}, {kMove, false}, {kSelect, false},
                           {kPanels, false}, {kExport, true}, {kSize, true},  {kTurn, true},  {kMove, true},
                           {kSelect, true},  {kStop, false},  {kRun, false}};

constexpr float kTitleRoom = 90.0f, kTimebarRoom = 200.0f;

struct Plan {
    std::array<bool, kItems> bare{}, inMore{};
    bool more = false;
};

Plan plan_row(toolui::Ui& ui, const ToolbarModel& model, const std::array<Look, kItems>& looks) {
    const toolui::Theme& theme = ui.theme();
    const float control = theme.size(toolui::Size::Control);
    std::array<float, kItems> named{};
    for (std::size_t i = 0; i < kItems; ++i)
        named[i] = 2.0f * theme.space(toolui::Space::X8) + theme.iconSize + theme.space(toolui::Space::X6) +
                   ui.text_width(ui.strings().resolve(looks[i].name), toolui::TextLook{}) + 1.0f;
    Plan plan;
    if (!ui.button_names())
        for (const std::size_t i : {kSelect, kMove, kTurn, kSize, kPanels, kExport}) plan.bare[i] = true;
    const auto width = [&] {
        float sum = 2.0f * theme.space(toolui::Space::X8) + kTitleRoom + (model.timebar ? kTimebarRoom : 0.0f) + 1.0f;
        int children = 3;  // the title, the middle, the line between the tools and the rest
        for (std::size_t i = 0; i < kItems; ++i) {
            if (plan.inMore[i] || (i == kStop && model.editing)) continue;
            sum += plan.bare[i] ? control : named[i];
            ++children;
        }
        if (plan.more) {
            sum += control;
            ++children;
        }
        return sum + theme.space(toolui::Space::X4) * float(children - 1);
    };
    for (const Step& step : kSteps) {
        if (width() <= model.width) break;
        if (step.toMore) {
            plan.inMore[step.item] = true;
            plan.more = true;
        } else {
            plan.bare[step.item] = true;
        }
    }
    return plan;
}

void declare_panels_list(toolui::Ui& ui, const ToolbarModel& model, ToolbarState& state, const std::string& anchor,
                         const toolui::PanelRegistry& panels, const toolui::DockLayout& layout, ToolbarResult& out) {
    if (state.entries.empty() || state.entriesSerial != panels.serial()) {  // a window of the project came
        state.entriesSerial = panels.serial();
        state.entries = toolui::dock_panel_entries(panels);
        toolui::SearchEntry make;  // the last of the project's group, which dock_panel_entries lists last
        make.key = "editor.newWindow";
        make.name = "editor.newWindow"_k;
        make.icon = toolui::Icon::Add;
        make.detail = "editor.newWindowTip"_k;
        make.section = "toolui.dock.group.own"_k;
        if (model.have) state.entries.push_back(std::move(make));
        for (const ToolSectionEntry& tool :
             tool_section_entries()) {  // sections of the Inspector, opened as panels are
            toolui::SearchEntry entry;
            entry.key = tool.id;
            entry.name = tool.name;
            entry.detail = tool.about;
            entry.icon = tool.icon;
            entry.section = "toolui.dock.group.selection"_k;
            state.entries.push_back(std::move(entry));
        }
        for (const LevelSectionEntry& level : level_section_entries()) {  // ...and those of the level itself
            toolui::SearchEntry entry;
            entry.key = level.id;
            entry.name = level.name;
            entry.detail = level.about;
            entry.icon = level.icon;
            entry.section = "toolui.dock.group.level"_k;
            state.entries.push_back(std::move(entry));
        }
    }
    for (toolui::SearchEntry& entry : state.entries) {
        entry.marked = layout.contains(entry.key);
        const toolui::PanelDef* def = panels.find(entry.key);
        entry.closable = entry.marked && def && !def->permanent;
    }
    toolui::PopoverProps props;
    props.name = "editor.panels"_k;
    props.anchor = anchor;
    props.align = toolui::Align::End;
    props.layout.width = 300.0f;
    const toolui::PopoverResult popover = toolui::popover_begin(ui, "panelsList", props);
    if (popover.node != toolui::kNoNode) {
        toolui::SearchBoxProps find;
        find.name = "editor.findPanel"_k;
        find.placeholder = "editor.findPanel"_k;
        find.entries = state.entries;
        find.revision = panels.serial();  // the marks are read from the entries
        find.inlineResults = true;
        const float row = std::max(1.0f, ui.theme().size(toolui::Size::Control));
        find.visibleRows = std::clamp(int((model.height - 170.0f) / row), 4, 18);
        const toolui::SearchBoxResult found = toolui::search_box(ui, "find", find);
        if (state.focusFind) {  // after popover_begin, which gave the keyboard to the panel itself
            ui.set_focus(ui.child_id("find"));
            state.focusFind = false;
        }
        if (!found.chosen.empty()) {
            out.open = found.chosen;
            state.panelsOpen = false;
        }
        if (!found.closed.empty()) out.close = found.closed;
        toolui::ButtonProps reset;
        reset.name = "editor.resetLayout"_k;
        reset.tooltip = "editor.resetLayoutTip"_k;
        if (toolui::button(ui, "reset", reset).clicked) {
            out.resetLayout = true;
            state.panelsOpen = false;
        }
    }
    toolui::popover_end(ui, popover);
    if (popover.closed) state.panelsOpen = false;
    if (!state.panelsOpen) ui.invalidate();  // the next build takes it away
}

}  // namespace

ToolbarResult declare_toolbar(toolui::Ui& ui, const ToolbarModel& model, ToolbarState& state,
                              const toolui::PanelRegistry& panels, const toolui::DockLayout& layout) {
    ToolbarResult out;
    const bool playing = model.playing;
    const std::array<Look, kItems> looks{{
        {"editor.select"_k, "editor.selectTip"_k, toolui::Icon::Select, "select"},
        {"editor.move"_k, "editor.moveTip"_k, toolui::Icon::Move, "move"},
        {"editor.turn"_k, "editor.turnTip"_k, toolui::Icon::Rotate, "rotate"},
        {"editor.size"_k, "editor.sizeTip"_k, toolui::Icon::Scale, "scale"},
        {"editor.panels"_k, "editor.panelsTip"_k, toolui::Icon::Menu, "panels"},
        {"editor.export"_k, "editor.exportTip"_k, toolui::Icon::Export, "export"},
        playing ? Look{"editor.pause"_k, "editor.pauseTip"_k, toolui::Icon::Pause, "pause"}
                : Look{"editor.play"_k, "editor.playTip"_k, toolui::Icon::Play, "play"},
        {"editor.stop"_k, "editor.stopTip"_k, toolui::Icon::Stop, "stop"},
    }};
    const Plan plan = plan_row(ui, model, looks);

    toolui::NodeDesc row;
    row.kind = "toolbar";
    row.layout.direction = toolui::Direction::Row;
    row.layout.height = 36.0f;
    row.layout.shrink = 0.0f;
    row.layout.gap = toolui::Space::X4;
    row.layout.paddingX = toolui::Space::X8;
    row.layout.align = toolui::Align::Center;
    ui.open("toolbar", row);

    toolui::LabelProps title;
    title.text = model.title;
    title.bold = true;
    title.layout.shrink = 1.0f;
    title.layout.minWidth = 0.0f;
    toolui::label(ui, "project", title);

    // The past of the running game: still ImGui's, in this place.
    toolui::NodeDesc middle;
    middle.layout.grow = 1.0f;
    middle.layout.height = 30.0f;
    if (model.timebar) {
        middle.kind = "panelArea";
        middle.name = toolui::Text("editor.panel.timeline"_k);
        middle.input.foreign = true;
    }
    ui.open("timebar", middle);
    ui.close();

    const auto button = [&](Item item, const auto& adjust) {
        toolui::ButtonProps props;
        props.name = looks[item].name;
        props.icon = looks[item].icon;
        props.tooltip = looks[item].tip;
        props.bare = plan.bare[item];
        props.layout.shrink = 0.0f;
        adjust(props);
        return toolui::button(ui, looks[item].key, props).clicked;
    };
    constexpr GizmoMode kModes[] = {GizmoMode::Select, GizmoMode::Move, GizmoMode::Rotate, GizmoMode::Scale};
    for (const Item item : {kSelect, kMove, kTurn, kSize}) {
        if (plan.inMore[item]) continue;
        const bool clicked = button(item, [&](toolui::ButtonProps& props) {
            props.style = toolui::ButtonStyle::Toggle;
            props.on = model.mode == kModes[item];
            props.enabled = model.have;
        });
        if (clicked) out.mode = kModes[item];
    }
    toolui::SeparatorProps split;
    split.vertical = true;
    split.layout.height = 20.0f;
    toolui::separator(ui, "split", split);

    const std::string panelsId = ui.child_id("panels");
    if (button(kPanels, [&](toolui::ButtonProps& props) {
            props.style = toolui::ButtonStyle::Toggle;
            props.on = state.panelsOpen;
        })) {
        state.panelsOpen = !state.panelsOpen;
        state.focusFind = state.panelsOpen;
        ui.invalidate();
    }
    if (!plan.inMore[kExport] && button(kExport, [&](toolui::ButtonProps& props) { props.enabled = model.have; }))
        out.exporting = true;

    if (plan.more) {
        toolui::MenuButtonProps more;
        more.name = "editor.more"_k;
        more.tooltip = "editor.moreTip"_k;
        for (const Item item : {kSelect, kMove, kTurn, kSize, kExport}) {
            if (!plan.inMore[item]) continue;
            toolui::menus::Item entry;
            entry.key = looks[item].key;
            entry.label = ui.strings().resolve(looks[item].name);
            entry.icon = looks[item].icon;
            entry.tooltip = ui.strings().resolve(looks[item].tip);
            entry.enabled = model.have;
            entry.checked = item <= kSize && model.mode == kModes[item];
            more.items.push_back(std::move(entry));
        }
        more.layout.shrink = 0.0f;
        const toolui::MenuResult chosen = toolui::menu_button(ui, "more", more);
        for (const Item item : {kSelect, kMove, kTurn, kSize})
            if (chosen.chosen == looks[item].key) out.mode = kModes[item];
        if (chosen.chosen == looks[kExport].key) out.exporting = true;
    }

    const bool run = button(kRun, [&](toolui::ButtonProps& props) {
        props.style = playing ? toolui::ButtonStyle::Plain : toolui::ButtonStyle::Primary;
        if (!playing) {
            props.enabled = model.have && model.canPlay;
            props.reason = model.playReason;
        }
    });
    if (run) (playing ? out.pause : out.play) = true;
    if (!model.editing && button(kStop, [](toolui::ButtonProps&) {})) out.stop = true;
    ui.close();

    if (state.panelsOpen) declare_panels_list(ui, model, state, panelsId, panels, layout, out);
    return out;
}

}  // namespace fa::editor
