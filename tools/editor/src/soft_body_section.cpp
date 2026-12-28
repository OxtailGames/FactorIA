#include "soft_body_section.h"

#include <algorithm>
#include <array>

namespace fa::editor {

using toolui::Text;
using toolui::operator""_k;

void SoftBodySection::declare(toolui::Ui& ui, const SoftBodyHost& host) {
    SoftBodyUi& u = *host.state;
    toolui::SectionProps head;
    head.name = "editor.softbody.title"_k;
    head.open = open_;
    tool_mark(ui, host.named, "sb:section", "tool");
    const toolui::SectionResult section = toolui::section_begin(ui, "tool", head);
    if (section.changed) {
        open_ = section.open;
        ui.invalidate();
    }
    if (section.open) {
        if (host.playing) {
            tool_mark(ui, host.named, "sb:playing", "playing");
            panel_note(ui, "playing", "editor.softbody.playing"_k);
        } else {
            bool editing = u.editing;
            tool_mark(ui, host.named, "sb:edit", "editing");
            if (tool_check(ui, "editing", "editor.softbody.editing"_k, editing, "editor.softbody.editingTip"_k))
                host.setEditing(editing);
            if (u.editing) {
                tool_mark(ui, host.named, "sb:armed", "armed");
                panel_note(ui, "armed", "editor.softbody.armed"_k, false, true, false);
            }
            static constexpr std::array<const char*, 4> kShapes = {"circle", "box", "capsule", "polygon"};
            tool_mark(ui, host.named, "sb:shape", "shape");
            panel_note(ui, "shape",
                       Text("editor.softbody.shape"_k,
                            Json{{"shape", kShapes[static_cast<std::size_t>(std::clamp(host.shape, 0, 3))]},
                                 {"points", host.points}}));
            panel_note(ui, "help", "editor.softbody.help"_k);
            if (host.shape != static_cast<int>(SoftBody2DShape::Polygon)) {
                tool_mark(ui, host.named, "sb:firstedit", "firstEdit");
                panel_note(ui, "firstEdit", "editor.softbody.firstEdit"_k);
            }

            ui.row("actions", panel_wrapping_row());
            const bool canDelete =
                u.selected >= 0 && host.points > static_cast<std::size_t>(kSoftBody2DMinPoints);
            tool_mark(ui, host.named, "sb:delete", "delete");
            const bool remove = tool_button(ui, "delete", "editor.softbody.delete"_k, "editor.softbody.deleteTip"_k,
                                            canDelete);
            bool trace = false;
            if (host.hasSprite) {
                tool_mark(ui, host.named, "sb:alpha", "alpha");
                trace = tool_button(ui, "alpha", "editor.softbody.alpha"_k, "editor.softbody.alphaTip"_k);
            }
            ui.close();
            // Asked last: nothing of this build reads the outline after it changes.
            if (remove) host.removePoint();
            if (trace) host.fromSprite();
        }
    }
    toolui::section_end(ui, section);
}

}  // namespace fa::editor
