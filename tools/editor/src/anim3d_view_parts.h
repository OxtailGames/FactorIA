#pragma once
// What the .cpp files of the 3D view (anim3d_view*.cpp) and the editor's side of it (anim3d_editor.cpp) share.
#include <array>
#include <cstdint>
#include <filesystem>
#include <string>
#include <string_view>
#include <vector>

#include "anim3d_ui.h"
#include "anim3d_view.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/scene/anim_clip.h"
#include "fa/toolui/menu_model.h"
#include "fa/toolui/tree.h"
#include "inspector_model.h"  // command_error_text
#include "ui_backend.h"

namespace fa::editor::anim3d {
using toolui::operator""_k;

// The colours of the chains of a rig (hair, a tail, a cape) among the theme's syntax inks, in the list and the picture.
inline constexpr std::array<std::size_t, 4> kChainInk{2, 4, 5, 6};

// Shows `img` in `slot`; the texture it replaces is destroyed a few frames later. False without a graphics device.
inline bool put_texture(Anim3DUi::Texture& slot, std::vector<Anim3DUi::Dead>& graveyard, const Image& img,
                        std::uint64_t frame) {
    Anim3DUi::Texture t;
    if (img.empty() || !ui::make_texture(img.width, img.height, img.rgba.data(), t.image, t.view)) return false;
    if (slot.image || slot.view) graveyard.push_back({slot.image, slot.view, frame});
    t.w = img.width;
    t.h = img.height;
    t.key = slot.key;
    slot = t;
    return true;
}

inline void mark(AnimNodes& nodes, const toolui::Ui& ui, const std::string& name, toolui::NodeIndex node) {
    if (node != toolui::kNoNode) nodes.emplace_back(name, ui.node(node).id);
}

inline toolui::Layout wrap_row() {
    toolui::Layout row;
    row.direction = toolui::Direction::Row;
    row.wrap = true;
    row.align = toolui::Align::Center;
    row.gap = toolui::Space::X6;
    row.shrink = 0.0f;
    return row;
}

inline toolui::Layout stack(toolui::Space gap = toolui::Space::X4) {
    toolui::Layout column;
    column.gap = gap;
    column.shrink = 0.0f;
    return column;
}

inline toolui::Layout sized(float width) {
    toolui::Layout layout;
    layout.width = width;
    layout.shrink = 0.0f;
    return layout;
}

// A line of text in an ink of the theme: a label has the text's colour or the dim one only.
inline toolui::NodeIndex note(toolui::Ui& ui, std::string_view key, const toolui::Text& text,
                              toolui::ColorRole ink = toolui::ColorRole::Text, bool wrap = true) {
    toolui::NodeDesc line;
    line.role = toolui::Role::Text;
    line.text = text;
    line.look.wrap = wrap;
    line.decor.ink = ink;
    return ui.leaf(key, line);
}

// "assets/models/hero.rig.glb" -> "hero"
inline std::string stem_of(const std::string& path) {
    std::string name = fs::path_to_utf8(fs::path_from_utf8(path).filename());
    for (const std::string_view ext : {".rig.glb", ".rig.json", ".anim.json", ".glb"})
        if (ends_with(name, ext)) return name.substr(0, name.size() - ext.size());
    const std::size_t dot = name.find('.');
    return dot == std::string::npos ? name : name.substr(0, dot);
}

// The rig document that bakes `rig` (hero.rig.glb <- hero.rig.json), "" when none is there.
inline std::string rig_document_of(const std::string& projectDir, const std::string& rig) {
    if (rig.empty()) return {};
    std::string doc;
    if (ends_with(rig, ".rig.json"))
        doc = rig;
    else if (ends_with(rig, ".rig.glb"))
        doc = rig.substr(0, rig.size() - 8) + ".rig.json";
    if (doc.empty()) return {};
    std::error_code ec;
    return std::filesystem::exists(fs::path_from_utf8(projectDir) / fs::path_from_utf8(doc), ec) ? doc : std::string();
}

// Said when the last marker a clip had of its own is gone and its foot contacts take over again.
inline void note_derived_markers(const Anim3DModel& model, Anim3DUi& u) {
    if (model.markers_derived() && !model.markers().empty())
        u.status = toolui::Text("editor.anim3d_view_parts.say.noMarkersOfItsOwn"_k);
}

inline Anim3DEdit edit_of(const std::string& command, const CommandResult& result) {
    Anim3DEdit edit;
    if (!result.ok) {
        edit.ok = false;
        edit.error = command + ": " + command_error_text(result.error);
        return edit;
    }
    edit.result = result.result;
    if (result.result.is_object() && result.result.contains("undo")) edit.undo = result.result["undo"];
    return edit;
}

// What an event is called on its marker: its name, else the feel actions it runs.
inline std::string event_label(const ClipEvent& event) {
    if (!event.name.empty()) return event.name;
    std::string out;
    for (const Json& action : event.feel) {
        if (!out.empty()) out += "+";
        out += action.is_object() ? action.value("action", std::string("feel")) : std::string("feel");
    }
    return out.empty() ? std::string("(empty)") : out;
}

}  // namespace fa::editor::anim3d
