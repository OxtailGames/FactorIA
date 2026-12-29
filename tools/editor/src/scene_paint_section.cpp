#include "scene_paint_section.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::operator""_k;

void ScenePaintSection::declare(toolui::Ui& ui, const ScenePaintHost& host) {
    toolui::SectionProps head;
    head.name = "editor.scenepaint.title"_k;
    head.open = open_;
    tool_mark(ui, host.named, "scenepaint:section", "tool");
    const toolui::SectionResult section = toolui::section_begin(ui, "tool", head);
    if (section.changed) {
        open_ = section.open;
        ui.invalidate();
    }
    if (section.open) {
        if (host.playing) {
            tool_mark(ui, host.named, "scenepaint:playing", "playing");
            panel_note(ui, "playing", "editor.scenepaint.playing"_k);
        } else {
            tool_mark(ui, host.named, "scenepaint:target", "target");
            panel_note(ui, "target", literal_text(host.name), false, true, false);
            if (host.document.empty()) {
                tool_mark(ui, host.named, "scenepaint:why", "why");
                panel_note(ui, "why", literal_text(host.why), true);
            } else {
                panel_note(ui, "document", literal_text(host.document));
            }
            for (const ScenePaintNote& note : host.notes) panel_note(ui, note.key, note.text, note.warning);
            tool_mark(ui, host.named, "scenepaint:paint", "paint");
            const bool toggled = tool_toggle(ui, "paint", "editor.scenepaint.arm"_k, host.armed,
                                             "editor.scenepaint.armTip"_k);
            if (host.armed && !host.document.empty()) host.controls(ui);
            // Asked last: nothing of this build reads the tool after it changes.
            if (toggled) host.setArmed(!host.armed);
        }
    }
    toolui::section_end(ui, section);
}

}  // namespace fa::editor
