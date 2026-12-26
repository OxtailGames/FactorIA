// The Voxel panel (View > Voxel): a voxel document (*.voxel.json, docs/modeling/MODELING_VOXELS.md) as its info, a palette editor, a
// list of layers and of frames, and a slice view (one Y layer of the selected layer and frame) to paint on. The panel never writes the
// file: every edit is a voxel.* command (Editor::voxel_run), so an AI can make the same edit, and each edit is ONE entry of the
// editor's undo stack, {"$voxel": the `restore` the command returned}, run as its own command (voxel.restore, or voxel.set_layer with the old values). A drag on the slice collects its cells
// (VoxelStroke) and is sent as ONE voxel.set when the button is released.
#include <algorithm>
#include <cstdio>
#include <cstring>

#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "imgui_internal.h"

namespace fa::editor {

namespace {

constexpr double kVoxelPollSeconds = 0.3;  // how often the open file is looked at for a change made outside the panel
constexpr double kVoxelBakeTimeoutSeconds = 900;  // a safety net far above a bake: the command's own caps decide

std::string normal_path(std::string p) {
    std::replace(p.begin(), p.end(), '\\', '/');
    while (p.rfind("./", 0) == 0) p.erase(0, 2);
    return p;
}

ImU32 colour_u32(VoxelColor c, float dim = 1.0f) { return IM_COL32(c.r, c.g, c.b, int(float(c.a) * dim)); }

ImVec4 colour_vec(VoxelColor c) {
    return ImVec4(float(c.r) / 255, float(c.g) / 255, float(c.b) / 255, float(c.a) / 255);
}

VoxelColor colour_of(const std::array<float, 4>& v) {
    auto byte = [](float f) { return std::uint8_t(std::clamp(int(f * 255.0f + 0.5f), 0, 255)); };
    return {byte(v[0]), byte(v[1]), byte(v[2]), byte(v[3])};
}

}  // namespace

// ----------------------------------------------------------------------------------------------------------- the file --
bool Editor::open_voxel_document(const std::string& rel) {
    if (!engine_) return false;
    VoxelUi& u = voxel_;
    u.stroke.cancel();
    u.tool.cancel();
    u.strokeButton = -1;
    u.openPath = normal_path(rel);
    u.path = u.openPath;
    u.paletteEditing = u.durationEditing = false;
    u.renameLayer = -1;
    u.noUndoNote.clear();
    u.status.clear();
    voxel_reload(true);
    showVoxel_ = true;
    focus_window("Voxel");
    if (!u.doc) {
        notify("Cannot open " + rel + " in the Voxel panel: " + u.error, 2);
        return false;
    }
    u.sel = VoxelSelection{};
    u.sel.sliceY = u.doc->size.y / 2;
    u.sel.clamp(*u.doc);
    return true;
}

// The result of the child factoria that baked a document: the Project panel lists the new files, the panel says what happened. A result
// of another project (opened meanwhile) is dropped.
void Editor::poll_voxel_bake() {
    std::optional<ChildCommandOutcome> done = voxelBakeJob_.take_result();
    if (!done) return;
    VoxelUi& u = voxel_;
    const bool mine = voxelBakeProject_ == projectDir_;
    const std::string doc = voxelBakePath_;
    if (!mine) return;
    if (done->cancelled) {
        u.status = "Bake cancelled: a file it had not finished may be left half written.";
        project_files_changed();
        return;
    }
    if (!done->ok) {
        u.status = "Bake failed: " + done->error + (done->hint.empty() ? std::string() : " " + done->hint);
        notify(u.status, 2);
        project_files_changed();  // a failed bake may have written some of its files
        return;
    }
    u.status = "Baked " + (done->value.contains("output") && done->value["output"].is_string()
                               ? done->value["output"].get<std::string>()
                               : doc);
    CommandResult r;
    r.ok = true;
    r.result = done->value;
    after_command("voxel.bake", voxel_bake_args(doc), r);
    project_files_changed();
}

void Editor::voxel_reload(bool force) {
    VoxelUi& u = voxel_;
    u.lastPollAt = time_;
    if (u.openPath.empty()) {
        u.doc.reset();
        return;
    }
    if (force) clear_voxel_doc_cache();  // a file written by a command a moment ago has the same size and a close time
    auto loaded = load_voxel_doc(u.openPath);
    if (!loaded.ok()) {
        u.doc.reset();
        u.error = loaded.error().to_string();
        ++u.docVersion;
        return;
    }
    u.error.clear();
    if (u.doc == *loaded) return;             // the cache gave the same document
    if (u.doc && **loaded == *u.doc) return;  // nothing changed
    u.doc = *loaded;
    ++u.docVersion;
    u.renameLayer = -1;  // the layers may have other names now
    u.sel.clamp(*u.doc);
}

// Runs one voxel.* command and, when it changed the file, pushes its undo entry.
bool Editor::voxel_run(const char* command, const Json& args) {
    VoxelUi& u = voxel_;
    if (!engine_) return false;
    const CommandResult r = engine_->commands().call(command, args);
    if (!r.ok) {
        notify(std::string(command) + ": " + command_error_text(r.error), 2);
        u.lastResult = Json(nullptr);
        voxel_reload(true);
        return false;
    }
    after_command(command, args, r);
    u.lastResult = r.result;
    u.noUndoNote = voxel_no_undo_note(r.result);
    if (auto entry = voxel_undo_entry(r.result)) {
        undo_.push_back(*entry);
        redo_.clear();
        lastEditKey_.clear();
    } else if (!u.noUndoNote.empty()) {
        redo_.clear();  // the file changed in a way the redo steps do not know
        notify(u.noUndoNote, 1);
    }
    voxel_reload(true);
    project_files_changed();
    return true;
}

void Editor::voxel_apply_undo(const Json& entry, bool forward) {
    VoxelUi& u = voxel_;
    const Json args = voxel_undo_args(entry);
    const std::string command = voxel_undo_command(entry);
    if (args.is_null() || command.empty() || !engine_) {
        notify("That voxel edit is no longer usable.", 1);
        return;
    }
    const CommandResult r = engine_->commands().call(command, args);
    if (!r.ok) {
        notify("Could not " + std::string(forward ? "redo" : "undo") +
                   " the voxel edit: " + command_error_text(r.error),
               2);
        return;
    }
    after_command(command, args, r);
    if (auto back = voxel_undo_entry(r.result))
        (forward ? undo_ : redo_).push_back(*back);
    else
        notify(std::string("This step cannot be ") + (forward ? "undone" : "redone") + " again.", 1);
    const std::string doc = args.value("path", std::string());
    if (!doc.empty() && doc != u.openPath) {
        u.openPath = doc;
        u.path = doc;
    }
    u.stroke.cancel();
    u.tool.cancel();
    u.strokeButton = -1;
    u.paletteEditing = u.durationEditing = false;
    u.renameLayer = -1;
    voxel_reload(true);
    project_files_changed();
}

// ---------------------------------------------------------------------------------------------------------- the panel --
void Editor::draw_voxel_panel() {
    VoxelUi& u = voxel_;
    first_floating_window(ImVec2(180, 80), ImVec2(900, 640));
    const bool open = ImGui::Begin("Voxel", &showVoxel_);
    if (!open || !showVoxel_) {
        u.focused = false;
        u.stroke.cancel();  // a stroke never outlives the window it was drawn in
        u.tool.cancel();
        u.strokeButton = -1;
        ImGui::End();
        return;
    }
    u.focused = ImGui::IsWindowFocused(ImGuiFocusedFlags_RootAndChildWindows);
    u.drawnFrame = uiFrame_;
    const bool editable = play_ == PlayState::Edit;

    // ---- open
    char pathBuf[512];
    std::snprintf(pathBuf, sizeof pathBuf, "%s", u.path.c_str());
    ImGui::SetNextItemWidth(ImGui::GetContentRegionAvail().x - 150);
    if (ImGui::InputTextWithHint("##voxpath", "assets/voxels/tree.voxel.json", pathBuf, sizeof pathBuf))
        u.path = pathBuf;
    ImGui::SameLine();
    if (ImGui::Button("Open") && !u.path.empty()) open_voxel_document(u.path);
    ImGui::SameLine();
    if (ImGui::Button("Reload") && !u.openPath.empty()) voxel_reload(true);
    if (!u.doc) {
        ImGui::TextDisabled(
            "Type the path of a *.voxel.json, or double click one in the Project panel. voxel.create makes a new one.");
        if (!u.error.empty()) ImGui::TextColored(ImVec4(1.0f, 0.55f, 0.45f, 1), "%s", u.error.c_str());
        ImGui::End();
        return;
    }
    // The file may change behind our back (the Console, an AI): look a few times a second, never in the middle of a stroke.
    if (!u.stroke.active() && files_due(u.lastPollAt, u.seen, kVoxelPollSeconds)) voxel_reload(false);
    if (!u.doc) {
        ImGui::TextColored(ImVec4(1.0f, 0.55f, 0.45f, 1), "%s", u.error.c_str());
        ImGui::End();
        return;
    }
    const std::shared_ptr<const VoxelDoc> held =
        u.doc;  // a command below replaces u.doc: this one stays valid for the frame
    const std::uint64_t heldVersion = u.docVersion;  // the version of `held`: a command below bumps u.docVersion
    const VoxelDoc& doc = *held;
    const std::string path = u.openPath;
    u.sel.clamp(doc);
    if (!editable) ImGui::TextColored(ImVec4(1.0f, 0.8f, 0.4f, 1), "The game is running: stop it to edit the voxels.");
    if (!u.noUndoNote.empty()) ImGui::TextColored(ImVec4(1.0f, 0.8f, 0.4f, 1), "%s", u.noUndoNote.c_str());

    // ---- info and bake
    ImGui::Text("%s", path.c_str());
    ImGui::TextDisabled("size %d x %d x %d cells, voxelSize %g, pivot (%g, %g, %g), %d layers, %d frames", doc.size.x,
                        doc.size.y, doc.size.z, double(doc.voxelSize), double(doc.pivot.x), double(doc.pivot.y),
                        double(doc.pivot.z), int(doc.layers.size()), int(doc.frames.size()));
    // The bake runs in a child `factoria` on a worker thread (child_command_job.h), so the window keeps drawing: it can take seconds
    // for a big document. It reads the file when it starts: an edit made while it runs may not be in the model (bake again).
    const bool baking = voxelBakeJob_.running();
    ImGui::BeginDisabled(!editable || baking);
    if (ImGui::Button("Bake")) {
        voxelBakePath_ = path;
        voxelBakeProject_ = projectDir_;
        if (voxelBakeJob_.start(fs::path_from_utf8(projectDir_), "voxel.bake", voxel_bake_args(path),
                                kVoxelBakeTimeoutSeconds))
            u.status = "Baking...";
        else
            u.status = "Another bake is still running.";
    }
    ImGui::EndDisabled();
    if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
        ImGui::SetTooltip("voxel.bake: the document becomes a .glb model with a palette picture, LODs and a collider "
                          "hint (it runs in the "
                          "background)");
    if (baking) {
        ImGui::SameLine();
        if (ImGui::Button("Cancel bake")) voxelBakeJob_.cancel();
        if (ImGui::IsItemHovered())
            ImGui::SetTooltip("Stops the bake; a file it had not finished may be left half written.");
    }
    if (!u.status.empty()) {
        ImGui::SameLine();
        ImGui::TextDisabled("%s", u.status.c_str());
    }
    ImGui::Separator();

    ImGui::BeginDisabled(!editable);
    // ---- palette
    if (ImGui::CollapsingHeader("Palette", ImGuiTreeNodeFlags_DefaultOpen)) {
        const int count = voxel_palette_count(doc);
        for (int i = 1; i <= std::min(255, count); ++i) {
            ImGui::PushID(i);
            const bool picked = u.sel.color == i;
            if (ImGui::ColorButton("##sw", colour_vec(doc.palette[std::size_t(i)]),
                                   ImGuiColorEditFlags_AlphaPreviewHalf | ImGuiColorEditFlags_NoTooltip,
                                   ImVec2(22, 22))) {
                u.sel.color = i;
                u.paletteEditing = false;
            }
            if (picked) {
                const ImVec2 a = ImGui::GetItemRectMin(), b = ImGui::GetItemRectMax();
                ImGui::GetWindowDrawList()->AddRect(a, b, IM_COL32(255, 255, 255, 255), 0, 0, 2.0f);
            }
            if (ImGui::IsItemHovered())
                ImGui::SetTooltip("Index %d (%s)", i, voxel_hex(doc.palette[std::size_t(i)]).c_str());
            ImGui::PopID();
            if (i % 16 != 0 && i < count) ImGui::SameLine();
        }
        if (count < 255) {
            if (count % 16 != 0) ImGui::SameLine();
            if (ImGui::Button("+ Colour")) {
                u.sel.color = count + 1;
                u.paletteEditing = false;
                voxel_run("voxel.set_palette",
                          voxel_palette_color_args(path, count + 1, VoxelColor{128, 128, 128, 255}));
            }
            if (ImGui::IsItemHovered()) ImGui::SetTooltip("Adds a grey entry at the end of the palette and picks it");
        }
        const int idx = u.sel.color;
        if (!u.paletteEditing) {
            const VoxelColor c = doc.palette[std::size_t(idx)];
            u.editColor = {float(c.r) / 255, float(c.g) / 255, float(c.b) / 255, float(c.a) / 255};
            u.editMaterial = doc.materials[std::size_t(idx)];
        }
        ImGui::Text("Index %d", idx);
        if (ImGui::ColorEdit4("Colour", u.editColor.data(), ImGuiColorEditFlags_AlphaPreviewHalf))
            u.paletteEditing = true;
        if (u.paletteEditing && ImGui::IsItemDeactivatedAfterEdit()) {
            u.paletteEditing = false;
            voxel_run("voxel.set_palette", voxel_palette_color_args(path, idx, colour_of(u.editColor)));
        }
        auto slider = [&](const char* label, float& v, const char* tip) {
            if (ImGui::SliderFloat(label, &v, 0.0f, 1.0f, "%.2f")) u.paletteEditing = true;
            if (ImGui::IsItemHovered()) ImGui::SetTooltip("%s", tip);
            if (u.paletteEditing && ImGui::IsItemDeactivatedAfterEdit()) {
                u.paletteEditing = false;
                voxel_run("voxel.set_palette", voxel_palette_material_args(path, idx, u.editMaterial));
            }
        };
        slider("Roughness", u.editMaterial.roughness, "0 = a mirror, 1 = fully rough");
        slider("Metalness", u.editMaterial.metalness, "0 to 1");
        slider("Emissive", u.editMaterial.emissive, "How much of the colour the cell gives out as light");
        slider("Transparent", u.editMaterial.transparency,
               "0 = opaque, 1 = invisible (the colour's alpha is separate)");
        // The colour picker's popup can close without the widget reporting a release: nothing is held any more, so commit what changed.
        if (u.paletteEditing && ImGui::GetActiveID() == 0 && !ImGui::IsMouseDown(0)) {
            u.paletteEditing = false;
            if (!(colour_of(u.editColor) == doc.palette[std::size_t(idx)]))
                voxel_run("voxel.set_palette", voxel_palette_color_args(path, idx, colour_of(u.editColor)));
            if (!(u.editMaterial == doc.materials[std::size_t(idx)]))
                voxel_run("voxel.set_palette", voxel_palette_material_args(path, idx, u.editMaterial));
        }
    }

    // ---- layers
    if (ImGui::CollapsingHeader("Layers", ImGuiTreeNodeFlags_DefaultOpen)) {
        for (int l = 0; l < int(doc.layers.size()); ++l) {
            ImGui::PushID(l);
            bool visible = doc.layers[std::size_t(l)].visible;
            if (ImGui::Checkbox("##vis", &visible)) {
                voxel_run("voxel.set_layer", voxel_set_layer_args(path, l, "", visible ? 1 : 0));
            }
            if (ImGui::IsItemHovered()) ImGui::SetTooltip("Visible: a hidden layer is not drawn, baked or shown in 3D");
            ImGui::SameLine();
            if (ImGui::Selectable(doc.layers[std::size_t(l)].name.c_str(), u.sel.layer == l)) {
                // a rename that was typed but not confirmed is committed before the selection moves to another layer
                if (u.renameLayer == u.sel.layer && !u.renameBuf.empty() &&
                    u.renameBuf != doc.layers[std::size_t(u.sel.layer)].name)
                    voxel_run("voxel.set_layer", voxel_set_layer_args(path, u.sel.layer, u.renameBuf, -1));
                u.sel.layer = l;
                u.renameLayer = -1;
            }
            ImGui::PopID();
        }
        if (ImGui::SmallButton("+ Layer")) voxel_run("voxel.add_layer", voxel_add_layer_args(path, ""));
        ImGui::SameLine();
        if (ImGui::SmallButton("Remove") && doc.layers.size() > 1)
            voxel_run("voxel.remove_layer", voxel_remove_layer_args(path, u.sel.layer));
        if (ImGui::IsItemHovered())
            ImGui::SetTooltip("Removes the selected layer from every frame (undo brings it back)");
        if (u.renameLayer != u.sel.layer) {
            u.renameLayer = u.sel.layer;
            u.renameBuf = doc.layers[std::size_t(u.sel.layer)].name;
        }
        char name[128];
        std::snprintf(name, sizeof name, "%s", u.renameBuf.c_str());
        if (ImGui::InputText("Name", name, sizeof name)) u.renameBuf = name;
        if (ImGui::IsItemDeactivatedAfterEdit() && !u.renameBuf.empty() &&
            u.renameBuf != doc.layers[std::size_t(u.sel.layer)].name) {
            voxel_run("voxel.set_layer", voxel_set_layer_args(path, u.sel.layer, u.renameBuf, -1));
            u.renameLayer = -1;
        }
        ImGui::TextDisabled("A layer cannot be locked: the document has no such field.");
    }

    // ---- frames
    if (ImGui::CollapsingHeader("Frames", ImGuiTreeNodeFlags_DefaultOpen)) {
        for (int f = 0; f < int(doc.frames.size()); ++f) {
            char label[64];
            std::snprintf(label, sizeof label, "Frame %d  (%.3g s)", f, double(doc.frames[std::size_t(f)].duration));
            if (ImGui::Selectable(label, u.sel.frame == f)) {
                u.sel.frame = f;
                u.durationEditing = false;
            }
        }
        if (ImGui::SmallButton("+ Frame"))
            voxel_run("voxel.add_frame", voxel_add_frame_args(path, -1, doc.frames[std::size_t(u.sel.frame)].duration));
        ImGui::SameLine();
        if (ImGui::SmallButton("Duplicate"))
            voxel_run("voxel.add_frame",
                      voxel_add_frame_args(path, u.sel.frame, doc.frames[std::size_t(u.sel.frame)].duration));
        ImGui::SameLine();
        if (ImGui::SmallButton("Remove##frame") && doc.frames.size() > 1)
            voxel_run("voxel.remove_frame", voxel_remove_frame_args(path, u.sel.frame));
        if (!u.durationEditing) u.editDuration = doc.frames[std::size_t(u.sel.frame)].duration;
        if (ImGui::DragFloat("Duration (s)", &u.editDuration, 0.005f, 0.001f, 3600.0f, "%.3f"))
            u.durationEditing = true;
        if (u.durationEditing && ImGui::IsItemDeactivatedAfterEdit()) {
            u.durationEditing = false;
            voxel_run("voxel.set_frame",
                      voxel_set_frame_args(path, u.sel.frame, std::clamp(u.editDuration, 0.001f, 3600.0f)));
        }
    }

    // ---- the viewport tool
    if (ImGui::CollapsingHeader("Viewport tool", ImGuiTreeNodeFlags_DefaultOpen)) {
        ImGui::Checkbox("Show the model in the viewport", &u.showPreview);
        if (ImGui::IsItemHovered())
            ImGui::SetTooltip(
                "Draws the visible layers of the shown frame over the scene, at the world origin (pivot and voxel size "
                "applied). Not part of the scene: nothing is saved.");
        static const VoxelToolMode modes[] = {VoxelToolMode::Off,   VoxelToolMode::Add, VoxelToolMode::Remove,
                                              VoxelToolMode::Paint, VoxelToolMode::Box, VoxelToolMode::Extrude};
        // each tip is one literal: neighbouring literals in an array are what -Wstring-concatenation reports
        // clang-format off
        static const char* tips[] = {
            "The viewport selects entities as usual.",
            "Click or drag: puts the selected palette entry on the face under the mouse (or on the ground, y = 0). Shift removes. Key 1.",
            "Click or drag: removes the voxel under the mouse. Shift adds. Key 2.",
            "Click or drag: recolours the voxels under the mouse with the selected palette entry (never adds one). Key 3.",
            "Press on one corner, release on the other: fills the box between the two cells (voxel.box). Shift carves it. Key 4.",
            "Click a face: pushes it out one layer (voxel.extrude_face). Shift pushes it in. Key 5."};
        // clang-format on
        for (int i = 0; i < 6; ++i) {
            if (i > 0) ImGui::SameLine();
            if (ImGui::RadioButton(voxel_tool_mode_name(modes[i]), u.toolMode == modes[i])) {
                u.tool.cancel();
                u.toolMode = modes[i];
                u.toolStatus.clear();
            }
            if (ImGui::IsItemHovered()) ImGui::SetTooltip("%s", tips[i]);
        }
        if (u.toolMode != VoxelToolMode::Off) {
            ImGui::TextDisabled(
                "Edits go to layer \"%s\", frame %d, with palette index %d. Shift = the opposite, Alt+click picks the "
                "colour, [ and ] change the index, Esc takes a stroke back.",
                doc.layers[std::size_t(u.sel.layer)].name.c_str(), u.sel.frame, u.sel.color);
            if (!editable) ImGui::TextDisabled("The tool is read-only while the game runs.");
            if (voxelBakeJob_.running())
                ImGui::TextColored(ImVec4(1.0f, 0.8f, 0.4f, 1),
                                   "A bake is running and reads this document: the tool waits for it.");
            if (!doc.layers.empty() && !doc.layers[std::size_t(u.sel.layer)].visible)
                ImGui::TextColored(ImVec4(1.0f, 0.8f, 0.4f, 1),
                                   "The selected layer is hidden: show it or select another layer to edit.");
            if (!u.toolStatus.empty()) ImGui::TextColored(ImVec4(1.0f, 0.8f, 0.4f, 1), "%s", u.toolStatus.c_str());
        }
    }
    ImGui::EndDisabled();

    // ---- the slice
    if (!ImGui::CollapsingHeader("Slice", ImGuiTreeNodeFlags_DefaultOpen)) {
        ImGui::End();
        return;
    }
    ImGui::SetNextItemWidth(220);
    ImGui::SliderInt("Y", &u.sel.sliceY, 0, std::max(0, doc.size.y - 1));
    const bool draggingY = ImGui::IsItemActive();
    ImGui::SameLine();
    ImGui::SetNextItemWidth(120);
    ImGui::SliderFloat("Zoom", &u.cellPx, 2.0f, 40.0f, "%.0f px");
    ImGui::TextDisabled("Left drag paints index %d, right drag erases. A stroke is one undo step.", u.sel.color);
    u.sel.clamp(doc);

    const std::size_t ghostCells = std::size_t(doc.size.x) * std::size_t(doc.size.z);
    if (draggingY && voxel_ghost_cost(doc, u.sel.layer) > kVoxelGhostDragCost) {
        // A big slice over many layers: no ghost while the thumb is held, it is built when the slider is let go (the key below
        // is left stale on purpose).
        if (u.ghost.size() != ghostCells || u.ghostVersion != ~std::uint64_t{0}) u.ghost.assign(ghostCells, 0);
        u.ghostVersion = ~std::uint64_t{0};
    } else if (u.ghostVersion != heldVersion || u.ghostFrame != u.sel.frame || u.ghostLayer != u.sel.layer ||
               u.ghostY != u.sel.sliceY) {
        u.ghost = voxel_ghost_slice(doc, u.sel.frame, u.sel.layer, u.sel.sliceY);
        u.ghostVersion = heldVersion;
        u.ghostFrame = u.sel.frame;
        u.ghostLayer = u.sel.layer;
        u.ghostY = u.sel.sliceY;
    }
    const VoxelGrid& grid = doc.grid(std::size_t(u.sel.frame), std::size_t(u.sel.layer));
    ImGui::BeginChild("##voxslice", ImVec2(0, 0), ImGuiChildFlags_Borders,
                      ImGuiWindowFlags_HorizontalScrollbar | ImGuiWindowFlags_NoMove);
    const ImVec2 origin = ImGui::GetCursorScreenPos();
    const float side = u.cellPx;
    ImGui::InvisibleButton("##voxcells", ImVec2(float(doc.size.x) * side, float(doc.size.z) * side),
                           ImGuiButtonFlags_MouseButtonLeft | ImGuiButtonFlags_MouseButtonRight);
    const bool hovered = ImGui::IsItemHovered();
    ImDrawList* dl = ImGui::GetWindowDrawList();
    const VoxelSliceGeom geom{origin.x, origin.y, side, doc.size.x, doc.size.z};
    const ImVec2 clipMin = dl->GetClipRectMin(), clipMax = dl->GetClipRectMax();
    const int x0 = std::clamp(int((clipMin.x - origin.x) / side), 0, doc.size.x),
              x1 = std::clamp(int((clipMax.x - origin.x) / side) + 1, 0, doc.size.x),
              z0 = std::clamp(int((clipMin.y - origin.y) / side), 0, doc.size.z),
              z1 = std::clamp(int((clipMax.y - origin.y) / side) + 1, 0, doc.size.z);
    dl->AddRectFilled(origin, ImVec2(origin.x + float(doc.size.x) * side, origin.y + float(doc.size.z) * side),
                      IM_COL32(28, 28, 32, 255));
    for (int z = z0; z < z1; ++z)
        for (int x = x0; x < x1; ++x) {
            const int pending = u.stroke.preview_at(x, z);
            int v = pending >= 0 ? pending : int(grid.get(x, u.sel.sliceY, z));
            float dim = 1.0f;
            if (v == 0) {
                v = int(u.ghost[std::size_t(x) + std::size_t(doc.size.x) * std::size_t(z)]);
                dim = 0.35f;
            }
            if (v == 0) continue;
            float px, py;
            voxel_slice_cell_min(geom, x, z, px, py);
            dl->AddRectFilled(ImVec2(px, py), ImVec2(px + side, py + side),
                              colour_u32(doc.palette[std::size_t(v)], dim));
        }
    if (side >= 8.0f) {
        const ImU32 line = IM_COL32(255, 255, 255, 24);
        for (int x = x0; x <= x1; ++x)
            dl->AddLine(ImVec2(origin.x + float(x) * side, origin.y + float(z0) * side),
                        ImVec2(origin.x + float(x) * side, origin.y + float(z1) * side), line);
        for (int z = z0; z <= z1; ++z)
            dl->AddLine(ImVec2(origin.x + float(x0) * side, origin.y + float(z) * side),
                        ImVec2(origin.x + float(x1) * side, origin.y + float(z) * side), line);
    }
    const ImVec2 mouse = ImGui::GetMousePos();
    const auto hit = voxel_slice_hit(geom, mouse.x, mouse.y);
    u.hasHover = hovered && hit.has_value();
    if (u.hasHover) {
        u.hover = *hit;
        float px, py;
        voxel_slice_cell_min(geom, hit->x, hit->z, px, py);
        dl->AddRect(ImVec2(px, py), ImVec2(px + side, py + side), IM_COL32(255, 255, 255, 200));
        ImGui::SetTooltip("x %d  y %d  z %d  (index %d)", hit->x, u.sel.sliceY, hit->z,
                          int(grid.get(hit->x, u.sel.sliceY, hit->z)));
    }
    // ---- the stroke: collected while a button is down, sent as one command at the release
    if (editable) {
        if (!u.stroke.active() && hovered && hit) {
            for (int b = 0; b < 2; ++b)
                if (ImGui::IsMouseClicked(b == 0 ? ImGuiMouseButton_Left : ImGuiMouseButton_Right)) {
                    u.strokeButton = b;
                    u.stroke.begin(u.sel.layer, u.sel.frame, u.sel.sliceY,
                                   b == 0 ? std::uint8_t(u.sel.color) : std::uint8_t(0), *hit, doc.size.x, doc.size.z);
                    break;
                }
        } else if (u.stroke.active()) {
            const int button = u.strokeButton == 0 ? ImGuiMouseButton_Left : ImGuiMouseButton_Right;
            if (ImGui::IsKeyPressed(ImGuiKey_Escape)) {
                u.stroke.cancel();
                u.strokeButton = -1;
            } else if (ImGui::IsMouseDown(button)) {
                if (hit) u.stroke.add(*hit);
            } else {
                const Json args = u.stroke.finish(path);
                u.strokeButton = -1;
                if (!args.is_null()) voxel_run("voxel.set", args);
            }
        }
    } else if (u.stroke.active()) {
        u.stroke.cancel();
        u.strokeButton = -1;
    }
    ImGui::EndChild();
    ImGui::End();
}

}  // namespace fa::editor
