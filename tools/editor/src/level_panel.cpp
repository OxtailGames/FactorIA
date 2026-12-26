// The Level panel (View > Level): a level document (*.level.json, docs/modeling/MODELING_LEVELS.md) as a list of brushes, a list of
// groups, the material slots and the edits that act on the selection (hollow, mirror, array, clip). The panel never writes the file:
// every edit is a level.* command (Editor::level_run), so an AI can make the same edit, and each edit is ONE entry of the editor's
// undo stack, {"$level": the `restore` the command returned}, run as level.restore. The viewport tool (M113.2b) sends its edits
// through the same Editor::level_run, so the file, the live LevelGeometry and Undo stay one path.
#include <algorithm>
#include <cfloat>
#include <cmath>
#include <cstdio>
#include <cstring>

#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "imgui_internal.h"
#include "level_model.h"

namespace fa::editor {

namespace {

constexpr double kLevelPollSeconds = 0.3;               // how often the open file is looked at
constexpr std::int64_t kLevelRereadBytes = 256 * 1024;  // a file up to this size is read and compared at every look

std::string normal_path(std::string p) { return level_normal_path(std::move(p)); }

std::string colour_hex(const LevelColor& c) {
    char buf[16];
    if (c.a == 255)
        std::snprintf(buf, sizeof buf, "#%02x%02x%02x", c.r, c.g, c.b);
    else
        std::snprintf(buf, sizeof buf, "#%02x%02x%02x%02x", c.r, c.g, c.b, c.a);
    return buf;
}

ImVec4 colour_vec(const LevelColor& c) {
    return ImVec4(float(c.r) / 255, float(c.g) / 255, float(c.b) / 255, float(c.a) / 255);
}

// True when the group, or one of its parents, is hidden.
bool group_hidden(const LevelDoc& doc, const std::string& id) {
    std::string at = id;
    for (std::size_t guard = 0; !at.empty() && guard <= doc.groups.size(); ++guard) {
        const int g = level_group_index(doc, at);
        if (g < 0) return false;
        if (!doc.groups[std::size_t(g)].visible) return true;
        at = doc.groups[std::size_t(g)].parent;
    }
    return false;
}

// An id that no brush or group of the document has: base, base2, base3...
std::string unique_id(const LevelDoc& doc, const std::string& base) {
    for (int n = 1; n < 100000; ++n) {
        const std::string id = n == 1 ? base : base + std::to_string(n);
        if (level_brush_index(doc, id) < 0 && level_group_index(doc, id) < 0) return id;
    }
    return base + "x";
}

// A label that is a valid slot or group id: letters, digits and _ - . (what the user typed, the rest dropped), at most 48 characters.
std::string id_from_text(const std::string& text) {
    std::string out;
    for (const char c : text) {
        const bool ok = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_' ||
                        c == '-' || c == '.';
        if (ok)
            out += c;
        else if (c == ' ')
            out += '_';
    }
    if (out.size() > 48) out.resize(48);
    return out;
}

bool contains_id(const std::vector<std::string>& v, const std::string& id) {
    return std::find(v.begin(), v.end(), id) != v.end();
}

Json strings_json(const std::vector<std::string>& v) {
    Json a = Json::array();
    for (const std::string& s : v) a.push_back(s);
    return a;
}

// A text field that shows `value` and returns true when the user finished editing it (Enter or leaving the field).
bool text_field(const char* id, const std::string& value, float width, std::string& edited, const char* hint = "") {
    char buf[256];
    std::snprintf(buf, sizeof buf, "%s", value.c_str());
    ImGui::SetNextItemWidth(width);
    ImGui::InputTextWithHint(id, hint, buf, sizeof buf);
    if (!ImGui::IsItemDeactivatedAfterEdit()) return false;
    edited = buf;
    return edited != value;
}

// A number field that shows `value`; true when the user finished editing it, `edited` gets the new value.
bool float_field(const char* id, float value, float width, float& edited) {
    float v = value;
    ImGui::SetNextItemWidth(width);
    ImGui::InputFloat(id, &v, 0.0f, 0.0f, "%.4g");
    if (!ImGui::IsItemDeactivatedAfterEdit()) return false;
    edited = v;
    return v != value;
}

}  // namespace

// ----------------------------------------------------------------------------------------------------------- the file --
bool Editor::open_level_document(const std::string& rel) {
    if (!engine_) return false;
    LevelUi& u = level_;
    u.openPath = normal_path(rel);
    u.path = u.openPath;
    u.noUndoNote.clear();
    u.status.clear();
    u.selected.clear();
    u.selectedGroup.clear();
    level_reload(true);
    showLevel_ = true;
    focus_window("Level");
    if (!u.doc) {
        notify("Cannot open " + rel + " in the Level panel: " + u.error, 2);
        return false;
    }
    return true;
}

// Reads the open document again when its file changed (a different time or size) or when `force` says a command just wrote it.
void Editor::level_reload(bool force) {
    LevelUi& u = level_;
    u.lastPollAt = time_;
    if (u.openPath.empty()) {
        u.doc.reset();
        return;
    }
    const std::int64_t mtime = fs::modified_time(u.openPath), size = fs::file_size(u.openPath);
    // A small file is read and compared every time: its time and size can stay the same after an edit (a same-size change within
    // the file system's time step, ~15 ms on Windows). A big one is read when its time or size changes.
    const bool small = size >= 0 && size <= kLevelRereadBytes;
    if (!force && u.doc && !small && mtime == u.stampTime && size == u.stampSize) return;
    u.stampTime = mtime;
    u.stampSize = size;
    auto loaded = load_level_doc(u.openPath);
    if (!loaded.ok()) {
        const std::string why = loaded.error().to_string();
        if (u.doc || u.error != why) ++u.docVersion;
        u.doc.reset();
        u.error = why;
        return;
    }
    u.error.clear();
    if (u.doc && *u.doc == *loaded) return;  // nothing changed
    u.doc = std::make_shared<const LevelDoc>(std::move(*loaded));
    ++u.docVersion;
    // what is selected has to exist still
    auto gone = [&](const std::string& id) { return level_brush_index(*u.doc, id) < 0; };
    u.selected.erase(std::remove_if(u.selected.begin(), u.selected.end(), gone), u.selected.end());
    if (!u.selectedGroup.empty() && level_group_index(*u.doc, u.selectedGroup) < 0) u.selectedGroup.clear();
    if (u.doc->materials.empty()) return;
    bool slot = false;
    for (const LevelMaterial& m : u.doc->materials) slot = slot || m.name == u.selectedSlot;
    if (!slot) u.selectedSlot = u.doc->materials.front().name;
}

// Runs one level.* command and, when it changed the file, pushes its undo entry (one step per command).
bool Editor::level_run(const char* command, const Json& args) {
    LevelUi& u = level_;
    if (!engine_) return false;
    const CommandResult r = engine_->commands().call(command, args);
    if (!r.ok) {
        notify(std::string(command) + ": " + command_error_text(r.error), 2);
        u.lastResult = Json(nullptr);
        level_reload(true);
        return false;
    }
    after_command(command, args, r);
    u.lastResult = r.result;
    u.noUndoNote = level_no_undo_note(r.result);
    if (auto entry = level_undo_entry(r.result)) {
        undo_.push_back(*entry);
        redo_.clear();
        lastEditKey_.clear();
    } else if (!u.noUndoNote.empty()) {
        redo_.clear();  // the file changed in a way the redo steps do not know
        notify(u.noUndoNote, 1);
    }
    level_reload(true);
    project_files_changed();
    return true;
}

// level_run for an edit that WRITES a document made from `basis` (a whole-document level.restore, or level.set_brush with the
// brush's every field): when the file no longer holds `basis` (the Console, an AI or another program wrote it meanwhile) the edit
// would put the old numbers back over those changes, so nothing is written, the user is told and the panel reads the file again.
// The file is compared just before the write, which narrows the window a write by someone else can fall in to the time of the
// command; it does not close it (the editor holds no lock the other writers take).
bool Editor::level_run_from(const char* command, const Json& args, const LevelDoc& basis) {
    LevelUi& u = level_;
    const std::string path = args.is_object() ? args.value("path", std::string()) : std::string();
    auto now = path.empty() ? Result<LevelDoc>(Error{"no path", ""}) : load_level_doc(path);
    if (!now.ok() || !(now.value() == basis)) {
        u.toolStatus =
            "The level file changed while you were editing (the Console, an AI or another program): the edit was not "
            "written. Press Reload in the Level panel and do it again.";
        notify(u.toolStatus, 1);
        level_reload(true);
        return false;
    }
    return level_run(command, args);
}

void Editor::level_apply_undo(const Json& entry, bool forward) {
    LevelUi& u = level_;
    const Json args = level_undo_args(entry);
    const std::string command = level_undo_command(entry);
    if (args.is_null() || command.empty() || !engine_) {
        notify("That level edit is no longer usable.", 1);
        return;
    }
    const CommandResult r = engine_->commands().call(command, args);
    if (!r.ok) {
        notify("Could not " + std::string(forward ? "redo" : "undo") +
                   " the level edit: " + command_error_text(r.error),
               2);
        return;
    }
    after_command(command, args, r);
    if (auto back = level_undo_entry(r.result))
        (forward ? undo_ : redo_).push_back(*back);
    else
        notify(std::string("This step cannot be ") + (forward ? "undone" : "redone") + " again.", 1);
    const std::string doc = args.value("path", std::string());
    if (!doc.empty() && doc != u.openPath) {
        u.openPath = doc;
        u.path = doc;
    }
    level_reload(true);
    project_files_changed();
}

// ---------------------------------------------------------------------------------------------------------- the panel --
void Editor::draw_level_panel() {
    LevelUi& u = level_;
    first_floating_window(ImVec2(180, 80), ImVec2(560, 560));
    const bool open = ImGui::Begin("Level", &showLevel_);
    if (!open || !showLevel_) {
        u.focused = false;
        ImGui::End();
        return;
    }
    u.focused = ImGui::IsWindowFocused(ImGuiFocusedFlags_RootAndChildWindows);
    u.drawnFrame = uiFrame_;
    const bool editable = play_ == PlayState::Edit;
    const ImVec4 warn(1.0f, 0.8f, 0.4f, 1), bad(1.0f, 0.55f, 0.45f, 1);

    // ---- open
    char pathBuf[512];
    std::snprintf(pathBuf, sizeof pathBuf, "%s", u.path.c_str());
    ImGui::SetNextItemWidth(std::max(80.0f, ImGui::GetContentRegionAvail().x - 150));
    if (ImGui::InputTextWithHint("##levpath", "assets/levels/hall.level.json", pathBuf, sizeof pathBuf))
        u.path = pathBuf;
    ImGui::SameLine();
    if (ImGui::Button("Open") && !u.path.empty()) open_level_document(u.path);
    if (ImGui::IsItemHovered()) ImGui::SetTooltip("Open the *.level.json at this project path in the panel.");
    ImGui::SameLine();
    if (ImGui::Button("Reload") && !u.openPath.empty()) level_reload(true);
    if (ImGui::IsItemHovered())
        ImGui::SetTooltip("Read the file again (it is also read when its time or size changes).");
    // The LevelGeometry that is selected in the scene gives its document.
    const LevelGeometry* selectedGeometry = nullptr;
    {
        const Entity sel = selected();
        if (!sel.is_null()) selectedGeometry = world().get<LevelGeometry>(sel);
    }
    const bool canTake = selectedGeometry && !selectedGeometry->document.empty();
    ImGui::BeginDisabled(!canTake);
    fit_same_line("From selected entity");
    if (ImGui::Button("From selected entity") && canTake) open_level_document(selectedGeometry->document);
    ImGui::EndDisabled();
    if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
        ImGui::SetTooltip("Open the document of the LevelGeometry entity selected in the Hierarchy.");
    ImGui::BeginDisabled(!editable || u.path.empty());
    fit_same_line("New");
    if (ImGui::Button("New") && !u.path.empty()) {
        const std::string p = normal_path(u.path);
        if (level_run("level.create", Json::object({{"path", p}}))) open_level_document(p);
    }
    ImGui::EndDisabled();
    if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
        ImGui::SetTooltip(
            "level.create: make an empty level document at the path (an existing file is never overwritten).");
    // The file may change behind our back (the Console, an AI): look at it a few times a second, also when it did not load (a
    // fixed file then opens by itself).
    if (!u.openPath.empty() && files_due(u.lastPollAt, u.seen, kLevelPollSeconds)) level_reload(false);
    if (!u.doc) {
        ImGui::TextDisabled("Type the path of a *.level.json, or double click one in the Project panel. New makes an "
                            "empty one.");
        if (!u.error.empty()) {
            ImGui::TextColored(bad, "%s", u.error.c_str());
            ImGui::TextDisabled("Fix the file: the panel reads it again by itself, or press Reload.");
        }
        ImGui::End();
        return;
    }
    const std::shared_ptr<const LevelDoc> held =
        u.doc;  // a command below replaces u.doc: this one stays valid for the frame
    const LevelDoc& doc = *held;
    const std::string path = u.openPath;
    if (!editable) ImGui::TextColored(warn, "The game is running: stop it to edit the level.");
    if (!u.noUndoNote.empty()) ImGui::TextColored(warn, "%s", u.noUndoNote.c_str());

    ImGui::Text("%s", path.c_str());
    ImGui::TextDisabled("%d brushes, %d groups, %d material slots, cells of %g m", int(doc.brushes.size()),
                        int(doc.groups.size()), int(doc.materials.size()), double(doc.cellSize));
    ImGui::BeginDisabled(!editable);
    if (ImGui::Button("Add to scene")) {
        Json comps = Json::object({{"LevelGeometry", Json::object({{"document", path}})}});
        std::string err;
        CommandResult r = edit_command("level:spawn:" + std::to_string(uiFrame_), "scene.spawn",
                                       Json::object({{"name", "Level"}, {"components", comps}}), &err);
        if (!r.ok)
            notify("Could not add the level to the scene: " + err, 2);
        else
            select_id(r.result.value("id", std::string()));
    }
    ImGui::EndDisabled();
    if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
        ImGui::SetTooltip(
            "scene.spawn an entity with a LevelGeometry that shows this document (one Undo step of the scene).");
    ImGui::Separator();

    ImGui::BeginChild("##levbody", ImVec2(0, 0), ImGuiChildFlags_None, ImGuiWindowFlags_HorizontalScrollbar);
    ImGui::BeginDisabled(!editable);

    // ---- grid and guides
    if (ImGui::CollapsingHeader("Viewport tool", ImGuiTreeNodeFlags_DefaultOpen)) {
        for (int i = 0; i < kLevelToolModeCount; ++i) {
            const LevelToolMode mode = LevelToolMode(i);
            const char* label = level_tool_mode_name(mode);
            ImGui::PushID(i);
            fit_same_line(label);
            const bool on = u.toolMode == mode;
            if (on) ImGui::PushStyleColor(ImGuiCol_Button, ImGui::GetStyleColorVec4(ImGuiCol_ButtonActive));
            if (ImGui::Button(label)) {
                u.toolMode = on ? LevelToolMode::Off : mode;
                u.toolStatus.clear();
            }
            if (on) ImGui::PopStyleColor();
            if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
                ImGui::SetTooltip("%s%s", i == 0 ? "" : (std::string("Key ") + std::to_string(i % 10) + ": ").c_str(),
                                  level_tool_mode_hint(mode));
            ImGui::PopID();
        }
        ImGui::Checkbox("Snap to the grid", &u.snap);
        if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
            ImGui::SetTooltip(
                "Drawn corners, dragged faces, corners and moves land on the grid size of the document (Grid and "
                "guides). Ctrl held in the viewport does the opposite while you hold it.");
        ImGui::TextWrapped("%s", level_tool_mode_hint(u.toolMode));
        if (!u.toolStatus.empty()) ImGui::TextColored(warn, "%s", u.toolStatus.c_str());
    }
    if (u.forceGuidesOpen) ImGui::SetNextItemOpen(true, ImGuiCond_Always);
    if (ImGui::CollapsingHeader("Grid and guides")) {
        float v = 0;
        if (float_field("Grid size (m)##levgrid", doc.gridSize, 100, v)) {
            LevelDoc copy = doc;
            copy.gridSize = std::clamp(v, 0.001f, 100.0f);
            level_run_from("level.restore", level_replace_args(path, copy), doc);
        }
        if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
            ImGui::SetTooltip("The step the viewport tool snaps to, 0.001 to 100 m. Saved in the document.");
        draw_level_guides_section(doc, path);
    }
    if (ImGui::CollapsingHeader("Check", ImGuiTreeNodeFlags_DefaultOpen)) draw_level_check_section();

    // ---- brushes
    if (ImGui::CollapsingHeader("Brushes", ImGuiTreeNodeFlags_DefaultOpen)) {
        const std::vector<std::string> kinds = level_kind_names(), modes = level_mode_names();
        auto combo = [](const char* id, const std::vector<std::string>& names, int& at, float width) {
            ImGui::SetNextItemWidth(width);
            if (ImGui::BeginCombo(id, names[std::size_t(at)].c_str())) {
                for (int i = 0; i < int(names.size()); ++i)
                    if (ImGui::Selectable(names[std::size_t(i)].c_str(), i == at)) at = i;
                ImGui::EndCombo();
            }
        };
        combo("##levkind", kinds, u.addKind, 100);
        ImGui::SameLine();
        combo("##levmode", modes, u.addMode, 90);
        ImGui::SameLine();
        if (ImGui::Button("Add brush")) {
            LevelBrush b = level_default_brush(LevelBrushKind(u.addKind), LevelBrushMode(u.addMode), doc.gridSize);
            b.id = unique_id(doc, level_kind_name(b.kind));
            if (level_run("level.add_brush", level_brush_args(path, b))) u.selected = {b.id};
        }
        if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
            ImGui::SetTooltip("level.add_brush: a brush of this kind, about 2 m big, resting on the ground at the "
                              "origin. Undo takes it away again.");
        ImGui::SameLine();
        ImGui::BeginDisabled(u.selected.empty());
        if (ImGui::Button("Delete")) {
            if (level_run("level.remove_brush", Json::object({{"path", path}, {"ids", strings_json(u.selected)}})))
                u.selected.clear();
        }
        ImGui::EndDisabled();
        if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
            ImGui::SetTooltip("level.remove_brush on the selected brushes. Undo (Ctrl+Z) brings them back.");

        const float rowH = ImGui::GetTextLineHeightWithSpacing();
        const float listH = std::min(220.0f, rowH * float(std::max<std::size_t>(doc.brushes.size(), 2) + 2));
        if (ImGui::BeginTable("##levbrushes", 6,
                              ImGuiTableFlags_ScrollY | ImGuiTableFlags_RowBg | ImGuiTableFlags_Borders |
                                  ImGuiTableFlags_Resizable | ImGuiTableFlags_SizingStretchProp,
                              ImVec2(0, listH))) {
            ImGui::TableSetupScrollFreeze(0, 1);
            ImGui::TableSetupColumn("Name", ImGuiTableColumnFlags_WidthStretch, 2.0f);
            ImGui::TableSetupColumn("Kind", ImGuiTableColumnFlags_WidthStretch, 1.0f);
            ImGui::TableSetupColumn("Op", ImGuiTableColumnFlags_WidthStretch, 1.0f);
            ImGui::TableSetupColumn("Group", ImGuiTableColumnFlags_WidthStretch, 1.2f);
            ImGui::TableSetupColumn("Lock", ImGuiTableColumnFlags_WidthFixed, 40.0f);
            ImGui::TableSetupColumn("Hid", ImGuiTableColumnFlags_WidthFixed, 34.0f);
            ImGui::TableHeadersRow();
            ImGuiListClipper clip;
            clip.Begin(int(doc.brushes.size()));
            while (clip.Step()) {
                for (int i = clip.DisplayStart; i < clip.DisplayEnd; ++i) {
                    const LevelBrush& b = doc.brushes[std::size_t(i)];
                    ImGui::PushID(i);
                    ImGui::TableNextRow();
                    ImGui::TableNextColumn();
                    const bool picked = contains_id(u.selected, b.id);
                    const std::string label = b.name.empty() ? b.id : b.name + " (" + b.id + ")";
                    if (ImGui::Selectable(label.c_str(), picked, ImGuiSelectableFlags_SpanAllColumns)) {
                        if (ImGui::GetIO().KeyCtrl) {
                            if (picked)
                                u.selected.erase(std::find(u.selected.begin(), u.selected.end(), b.id));
                            else
                                u.selected.push_back(b.id);
                        } else {
                            u.selected.clear();
                            for (const std::size_t k :
                                 level_select_for_click(doc, std::size_t(i), ImGui::GetIO().KeyAlt))
                                u.selected.push_back(doc.brushes[k].id);
                        }
                    }
                    if (ImGui::IsItemHovered())
                        ImGui::SetTooltip(
                            "Click selects the brush and its group; Alt+click only the brush; Ctrl+click adds or "
                            "removes one.");
                    ImGui::TableNextColumn();
                    ImGui::TextUnformatted(level_kind_name(b.kind));
                    ImGui::TableNextColumn();
                    ImGui::TextUnformatted(level_mode_name(b.mode));
                    ImGui::TableNextColumn();
                    ImGui::TextUnformatted(b.group.empty() ? "-" : b.group.c_str());
                    ImGui::TableNextColumn();
                    bool locked = b.locked;
                    if (ImGui::Checkbox("##lock", &locked))
                        level_run("level.set_brush", Json::object({{"path", path}, {"id", b.id}, {"locked", locked}}));
                    if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
                        ImGui::SetTooltip("Locked: the viewport tool does not pick or edit the brush.");
                    ImGui::TableNextColumn();
                    ImGui::TextUnformatted(!b.group.empty() && group_hidden(doc, b.group) ? "yes" : "");
                    ImGui::PopID();
                }
            }
            ImGui::EndTable();
        }
        if (doc.brushes.empty()) ImGui::TextDisabled("No brushes yet: Add brush, or draw one with the viewport tool.");
        ImGui::TextDisabled("%d selected", int(u.selected.size()));
    }

    // ---- groups
    if (ImGui::CollapsingHeader("Groups")) {
        for (std::size_t gi = 0; gi < doc.groups.size(); ++gi) {
            const LevelGroup& g = doc.groups[gi];
            ImGui::PushID(int(gi));
            if (ImGui::RadioButton("##pick", u.selectedGroup == g.id)) u.selectedGroup = g.id;
            ImGui::SameLine();
            std::string name;
            if (text_field("##gname", g.name.empty() ? g.id : g.name, 140, name))
                level_run("level.group", Json::object({{"path", path}, {"group", g.id}, {"name", name}}));
            if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
                ImGui::SetTooltip("Group %s: rename it here.", g.id.c_str());
            ImGui::SameLine();
            bool visible = g.visible, locked = g.locked;
            if (ImGui::Checkbox("Visible", &visible))
                level_run("level.group", Json::object({{"path", path}, {"group", g.id}, {"visible", visible}}));
            if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
                ImGui::SetTooltip(
                    "Hidden: the Level tool draws no outline for the group's brushes and never picks them. The level "
                    "itself "
                    "(the LevelGeometry in the viewport, the game, its collision) still has every one of them.");
            ImGui::SameLine();
            if (ImGui::Checkbox("Locked", &locked))
                level_run("level.group", Json::object({{"path", path}, {"group", g.id}, {"locked", locked}}));
            if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
                ImGui::SetTooltip("Locked: the viewport tool does not edit the group's brushes.");
            ImGui::PopID();
        }
        if (doc.groups.empty()) ImGui::TextDisabled("No groups.");
        ImGui::SetNextItemWidth(140);
        char nameBuf[64];
        std::snprintf(nameBuf, sizeof nameBuf, "%s", u.newGroupName.c_str());
        if (ImGui::InputTextWithHint("##newgroup", "group name", nameBuf, sizeof nameBuf)) u.newGroupName = nameBuf;
        ImGui::SameLine();
        ImGui::BeginDisabled(u.selected.empty());
        if (ImGui::Button("Group selection")) {
            std::string id = id_from_text(u.newGroupName);
            if (id.empty()) id = "group";
            id = unique_id(doc, id);
            Json args = Json::object({{"path", path}, {"group", id}, {"ids", strings_json(u.selected)}});
            if (!u.newGroupName.empty()) args["name"] = u.newGroupName;
            if (level_run("level.group", args)) {
                u.selectedGroup = id;
                u.newGroupName.clear();
            }
        }
        ImGui::EndDisabled();
        if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
            ImGui::SetTooltip("level.group: put the selected brushes in a new group with this name.");
        ImGui::BeginDisabled(u.selectedGroup.empty());
        fit_same_line("Ungroup");
        if (ImGui::Button("Ungroup")) {
            if (level_run("level.group", Json::object({{"path", path}, {"group", u.selectedGroup}, {"ungroup", true}})))
                u.selectedGroup.clear();
        }
        ImGui::EndDisabled();
        if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
            ImGui::SetTooltip("Dissolve the group chosen with the round button: its brushes move to its parent.");
    }

    // ---- materials
    if (ImGui::CollapsingHeader("Materials")) {
        if (ImGui::BeginTable("##levmats", 5,
                              ImGuiTableFlags_RowBg | ImGuiTableFlags_Borders | ImGuiTableFlags_SizingStretchProp,
                              ImVec2(0, 0))) {
            ImGui::TableSetupColumn("Slot", ImGuiTableColumnFlags_WidthStretch, 1.2f);
            ImGui::TableSetupColumn("Colour", ImGuiTableColumnFlags_WidthStretch, 1.4f);
            ImGui::TableSetupColumn("Texture", ImGuiTableColumnFlags_WidthStretch, 2.0f);
            ImGui::TableSetupColumn("Material", ImGuiTableColumnFlags_WidthStretch, 2.0f);
            ImGui::TableSetupColumn("m/tile", ImGuiTableColumnFlags_WidthStretch, 1.0f);
            ImGui::TableHeadersRow();
            for (std::size_t mi = 0; mi < doc.materials.size(); ++mi) {
                const LevelMaterial& m = doc.materials[mi];
                ImGui::PushID(int(mi));
                ImGui::TableNextRow();
                ImGui::TableNextColumn();
                if (ImGui::Selectable(m.name.c_str(), u.selectedSlot == m.name)) u.selectedSlot = m.name;
                if (ImGui::IsItemHovered()) ImGui::SetTooltip("Click to choose this slot for \"Assign to selection\".");
                auto set_slot = [&](const char* field, Json value) {
                    level_run("level.set_materials",
                              Json::object({{"path", path},
                                            {"materials", Json::object({{m.name, Json::object({{field, value}})}})}}));
                };
                ImGui::TableNextColumn();
                ImGui::ColorButton("##sw", colour_vec(m.color), ImGuiColorEditFlags_AlphaPreview, ImVec2(14, 14));
                ImGui::SameLine();
                std::string edited;
                if (text_field("##col", colour_hex(m.color), -FLT_MIN, edited, "#rrggbb")) set_slot("color", edited);
                if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
                    ImGui::SetTooltip("The colour as #rrggbb or #rrggbbaa.");
                ImGui::TableNextColumn();
                if (text_field("##tex", m.texture, -FLT_MIN, edited, "image path"))
                    set_slot("texture", edited.empty() ? Json(nullptr) : Json(edited));
                if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
                    ImGui::SetTooltip("Project path of the base colour image; empty = none.");
                ImGui::TableNextColumn();
                if (text_field("##mat", m.material, -FLT_MIN, edited, "*.material.json"))
                    set_slot("material", edited.empty() ? Json(nullptr) : Json(edited));
                if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
                    ImGui::SetTooltip(
                        "Project path of a *.material.json that replaces colour and texture; empty = none.");
                ImGui::TableNextColumn();
                float v = 0;
                if (float_field("##mpt", m.metresPerTile, -FLT_MIN, v))
                    set_slot("metresPerTile", Json(double(std::clamp(v, 0.01f, 1000.0f))));
                if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
                    ImGui::SetTooltip("Metres of surface per repeat of the texture, 0.01 to 1000.");
                ImGui::PopID();
            }
            ImGui::EndTable();
        }
        ImGui::BeginDisabled(u.selected.empty());
        if (ImGui::Button("Assign to selection"))
            level_run("level.set_material",
                      Json::object({{"path", path}, {"ids", strings_json(u.selected)}, {"slot", u.selectedSlot}}));
        ImGui::EndDisabled();
        if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
            ImGui::SetTooltip("level.set_material: the selected brushes take the chosen slot on every face.");
        ImGui::SameLine();
        ImGui::TextDisabled("slot %s", u.selectedSlot.c_str());
        char slotBuf[64];
        std::snprintf(slotBuf, sizeof slotBuf, "%s", u.newSlotName.c_str());
        ImGui::SetNextItemWidth(140);
        if (ImGui::InputTextWithHint("##newslot", "new slot name", slotBuf, sizeof slotBuf)) u.newSlotName = slotBuf;
        ImGui::SameLine();
        if (ImGui::Button("Add slot")) {
            const std::string name = id_from_text(u.newSlotName);
            if (!name.empty() &&
                level_run("level.set_materials",
                          Json::object({{"path", path}, {"materials", Json::object({{name, Json::object()}})}}))) {
                u.selectedSlot = name;
                u.newSlotName.clear();
            }
        }
        if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
            ImGui::SetTooltip("level.set_materials: a new slot with the default colour.");
        ImGui::BeginDisabled(u.selectedSlot == "default");
        fit_same_line("Remove slot");
        if (ImGui::Button("Remove slot"))
            level_run("level.set_materials",
                      Json::object({{"path", path},
                                    {"materials", Json::object({{u.selectedSlot, Json(nullptr)}})},
                                    {"replaceWith", "default"}}));
        ImGui::EndDisabled();
        if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
            ImGui::SetTooltip(
                "Remove the chosen slot; the faces that used it fall back to \"default\". Undo brings it back.");
    }

    // ---- edits on the selection
    if (ImGui::CollapsingHeader("Edit the selection", ImGuiTreeNodeFlags_DefaultOpen)) {
        const bool one = u.selected.size() == 1;
        const std::string first = u.selected.empty() ? std::string() : u.selected.front();
        const Json ids = strings_json(u.selected);

        ImGui::SetNextItemWidth(80);
        ImGui::InputFloat("##holl", &u.hollowThickness, 0.0f, 0.0f, "%.3g");
        u.hollowThickness = std::clamp(u.hollowThickness, 0.001f, 1000.0f);
        ImGui::SameLine();
        ImGui::Checkbox("Open top", &u.hollowOpenTop);
        ImGui::SameLine();
        ImGui::BeginDisabled(!one);
        if (ImGui::Button("Hollow")) {
            Json args = Json::object({{"path", path}, {"id", first}, {"thickness", double(u.hollowThickness)}});
            if (u.hollowOpenTop) args["open"] = Json::array({"+y"});
            level_run("level.hollow", args);
        }
        ImGui::EndDisabled();
        if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
            ImGui::SetTooltip(
                "level.hollow: make the selected box or cylinder a room with walls of this thickness (m). "
                "Needs one selected brush.");

        const char* axes[] = {"x", "y", "z"};
        ImGui::SetNextItemWidth(50);
        if (ImGui::BeginCombo("##maxis", axes[u.mirrorAxis])) {
            for (int i = 0; i < 3; ++i)
                if (ImGui::Selectable(axes[i], i == u.mirrorAxis)) u.mirrorAxis = i;
            ImGui::EndCombo();
        }
        ImGui::SameLine();
        ImGui::SetNextItemWidth(80);
        ImGui::InputFloat("##mat", &u.mirrorAt, 0.0f, 0.0f, "%.4g");
        ImGui::SameLine();
        ImGui::Checkbox("Keep original", &u.mirrorKeep);
        ImGui::SameLine();
        ImGui::BeginDisabled(u.selected.empty());
        if (ImGui::Button("Mirror"))
            level_run("level.mirror", Json::object({{"path", path},
                                                    {"ids", ids},
                                                    {"axis", axes[u.mirrorAxis]},
                                                    {"at", double(u.mirrorAt)},
                                                    {"keepOriginal", u.mirrorKeep}}));
        ImGui::EndDisabled();
        if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
            ImGui::SetTooltip("level.mirror: mirror the selection across the plane axis = at (metres).");

        ImGui::SetNextItemWidth(60);
        ImGui::InputInt("##acount", &u.arrayCount, 0, 0);
        u.arrayCount = std::clamp(u.arrayCount, 1, kLevelMaxArrayCount);
        ImGui::SameLine();
        ImGui::SetNextItemWidth(150);
        ImGui::InputFloat3("##astep", u.arrayStep, "%.4g");
        ImGui::SameLine();
        ImGui::BeginDisabled(u.selected.empty());
        if (ImGui::Button("Array"))
            level_run("level.array",
                      Json::object({{"path", path},
                                    {"ids", ids},
                                    {"count", u.arrayCount},
                                    {"translate", Json::array({double(u.arrayStep[0]), double(u.arrayStep[1]),
                                                               double(u.arrayStep[2])})}}));
        ImGui::EndDisabled();
        if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
            ImGui::SetTooltip("level.array: add this many copies of the selection, each one step further (metres).");

        ImGui::SetNextItemWidth(150);
        ImGui::InputFloat3("##cnormal", u.clipNormal, "%.3g");
        ImGui::SameLine();
        ImGui::SetNextItemWidth(70);
        ImGui::InputFloat("##coff", &u.clipOffset, 0.0f, 0.0f, "%.4g");
        ImGui::SameLine();
        const char* keeps[] = {"below", "above", "both"};
        ImGui::SetNextItemWidth(80);
        if (ImGui::BeginCombo("##ckeep", keeps[u.clipKeep])) {
            for (int i = 0; i < 3; ++i)
                if (ImGui::Selectable(keeps[i], i == u.clipKeep)) u.clipKeep = i;
            ImGui::EndCombo();
        }
        ImGui::SameLine();
        ImGui::BeginDisabled(!one);
        if (ImGui::Button("Clip")) {
            const float len = std::sqrt(u.clipNormal[0] * u.clipNormal[0] + u.clipNormal[1] * u.clipNormal[1] +
                                        u.clipNormal[2] * u.clipNormal[2]);
            if (len < 1.0e-4f) {
                notify("level.clip: the normal is zero. Give the direction the plane faces, e.g. 0 1 0.", 2);
            } else {
                level_run(
                    "level.clip",
                    Json::object({{"path", path},
                                  {"id", first},
                                  {"normal", Json::array({double(u.clipNormal[0] / len), double(u.clipNormal[1] / len),
                                                          double(u.clipNormal[2] / len)})},
                                  {"offset", double(u.clipOffset)},
                                  {"keep", keeps[u.clipKeep]}}));
            }
        }
        ImGui::EndDisabled();
        if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
            ImGui::SetTooltip(
                "level.clip: cut the selected brush with the plane dot(normal, p) = offset (level space) and "
                "keep the part below it, above it or both.");
        if (u.selected.empty()) ImGui::TextDisabled("Select brushes in the list to use these.");
    }

    ImGui::EndDisabled();
    ImGui::EndChild();
    ImGui::End();
}

}  // namespace fa::editor
