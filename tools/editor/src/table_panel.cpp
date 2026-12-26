// Table panel (View > Table; a double click on a *.table.json in the Project panel): a data table (docs/DATA_TABLES.md) as a grid with one
// typed editor per column, frozen id column and header, and a clipper so 20000 rows scroll like 20. Click a header to sort (Shift adds a
// key), type in the filter box, select rows with the id cell (Ctrl toggles, Shift extends) and cells with Alt+click, and change many cells
// at once with Bulk set. A problem found by data.check (or by reading a computed cell) is drawn on its cell with the message and the fix
// in a tooltip, and listed in the Problems tab; the Used by tab lists the files that refer to the table (the project graph).
//
// Nothing here writes the file itself: every edit is a data.* command run by Editor::table_edit (the path the Console and the AI use),
// whose `undo` (the arguments of data.restore) is a step of the editor's stack ({"$table": ...}). A refused edit shows the command's
// message and hint under the toolbar. The column menu calls data.add_column, data.set_column, data.rename_column, data.remove_column and
// data.move_column; an item is disabled, with a tooltip, in a build where the command is not registered.
//
// The model (table_model.h) holds the document, the marks, the sort, the filter and the selection and has no ImGui; this file is the
// drawing and the commands.
#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <format>
#include <thread>

#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/platform/app.h"
#include "fa/tooling/project_graph.h"
#include "imgui_internal.h"
#include "imgui_stdlib.h"
#include "inspector_model.h"
#include "project_browser_model.h"

namespace fa::editor {

// ----------------------------------------------------------------------------------------------------------- used by --
void TableUsedByHandle::start(const std::string& projectDir, const std::string& path) {
    cancel();
    state_ = std::make_shared<TableUsedByScan>();
    state_->path = path;
    std::thread([state = state_, dir = projectDir, path] {
        const AppWakeOnExit wake("table");
        auto graph = build_project_graph(dir, &state->cancel);
        if (graph.ok()) {
            for (const GraphEdge& e : graph_used_by(*graph, path)) {
                std::string line = e.from;
                if (!e.pointer.empty()) line += " " + e.pointer;
                if (e.line > 0) line += ":" + std::to_string(e.line);
                line += " (" + e.kind + (e.weak ? ", weak" : "") + ")";
                state->lines.push_back(std::move(line));
            }
            state->ok = !state->cancel.load();
        }
        state->done.store(true, std::memory_order_release);
    }).detach();
}

void TableUsedByHandle::cancel() {
    if (state_) state_->cancel.store(true);
    state_.reset();
}

bool TableUsedByHandle::stop() {
    if (!state_) return true;
    state_->cancel.store(true);
    const auto deadline = std::chrono::steady_clock::now() + std::chrono::milliseconds(kCloseWaitMs);
    while (!state_->done.load(std::memory_order_acquire) && std::chrono::steady_clock::now() < deadline)
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
    const bool ended = state_->done.load(std::memory_order_acquire);
    state_.reset();  // a scan that outlasted the wait ends by itself: the thread holds its own share of the state
    return ended;
}

TableUsedByHandle::~TableUsedByHandle() { stop(); }

namespace {

const ImVec4 kErrorText(1.0f, 0.45f, 0.4f, 1.0f);
const ImU32 kErrorFrame = IM_COL32(235, 80, 70, 255);
const ImU32 kWarnFrame = IM_COL32(230, 170, 60, 255);
const ImU32 kErrorBg = IM_COL32(150, 40, 35, 90);
const ImU32 kWarnBg = IM_COL32(160, 110, 30, 80);
const ImU32 kCellBg = IM_COL32(70, 120, 200, 90);

std::string normal_path(std::string p) {
    std::replace(p.begin(), p.end(), '\\', '/');
    while (p.rfind("./", 0) == 0) p.erase(0, 2);
    return p;
}

float table_em() { return ImGui::GetFontSize(); }

// Where the last item of a toolbar line goes: next to the one before when it fits, else on a new line.
void tb_flow(float width) {
    const float right = ImGui::GetWindowPos().x + ImGui::GetWindowWidth() - ImGui::GetStyle().WindowPadding.x;
    if (ImGui::GetItemRectMax().x + ImGui::GetStyle().ItemSpacing.x + width <= right) ImGui::SameLine();
}
float tb_button(const char* label) { return ImGui::CalcTextSize(label).x + ImGui::GetStyle().FramePadding.x * 2.0f; }

float initial_width(const TableColumn& c) {
    const float em = table_em();
    switch (c.spec.type) {
        case TableColumnType::Id: return em * 9;
        case TableColumnType::Text: return em * 14;
        case TableColumnType::Int:
        case TableColumnType::Number: return em * 7;
        case TableColumnType::Bool: return em * 4.5f;
        case TableColumnType::Enum: return em * 9;
        case TableColumnType::Color: return em * 9;
        case TableColumnType::Asset: return em * 16;
        case TableColumnType::Row: return em * 11;
        case TableColumnType::List: return em * 12;
        case TableColumnType::Computed: return em * 9;
    }
    return em * 9;
}

// A line for one entry of an error's `data` list (a reference, a cell, a use): the fields that say where it is.
std::string describe_entry(const Json& e) {
    if (e.is_string()) return e.get<std::string>();
    if (!e.is_object()) return e.dump();
    std::string out;
    for (const char* key : {"file", "table", "row", "column", "pointer", "why"}) {
        const auto it = e.find(key);
        if (it == e.end() || it->is_null()) continue;
        if (!out.empty()) out += ' ';
        out += it->is_string() ? it->get<std::string>() : it->dump();
    }
    return out.empty() ? e.dump() : out;
}

bool ci_contains(const std::string& hay, const std::string& needle) {
    if (needle.empty()) return true;
    return to_lower(hay).find(to_lower(needle)) != std::string::npos;
}

void wrapped_tooltip(const std::vector<TableMark>& marks, const char* header = nullptr) {
    ImGui::BeginTooltip();
    ImGui::PushTextWrapPos(table_em() * 32);
    if (header) ImGui::TextUnformatted(header);
    for (const TableMark& mk : marks) {
        ImGui::TextColored(mk.error ? kErrorText : ImVec4(1.0f, 0.75f, 0.3f, 1.0f), "%s", mk.message.c_str());
        if (!mk.hint.empty()) ImGui::TextDisabled("%s", mk.hint.c_str());
    }
    ImGui::PopTextWrapPos();
    ImGui::EndTooltip();
}

}  // namespace

// ------------------------------------------------------------------------------------------------------- which file --
bool Editor::table_has_command(const char* name) const { return engine_ && engine_->commands().has(name); }

bool Editor::open_table_document(const std::string& rel) {
    if (!engine_) return false;
    table_switch(rel);
    table_reload(true);
    showTable_ = true;
    focus_window("Table");
    if (!table_.model.loaded()) {
        notify("Cannot open " + rel + " in the Table panel: " + table_.loadError, 2);
        return false;
    }
    return true;
}

void Editor::table_switch(const std::string& rel) {
    const bool side = table_.showSide;
    table_ = TableUi{};  // the model, the edit state, the popups and the Used by scan belong to the file
    table_.showSide = side;
    table_.path = normal_path(rel);
}

void Editor::table_reload(bool force) {
    TableUi& u = table_;
    u.reload = false;
    u.checkedAt = time_;
    if (u.path.empty()) {
        u.model = TableModel{};
        return;
    }
    const std::string fingerprint =
        std::to_string(fs::modified_time(u.path)) + ":" + std::to_string(fs::file_size(u.path));
    if (!force && !u.model.changed_on_disk(fingerprint)) return;  // the file is read again only when it changed on disk
    auto text = fs::read_text(u.path);
    if (!text.ok()) {
        u.model = TableModel{};
        u.model.set_fingerprint(fingerprint);
        u.loadError = text.error().to_string();
        ++u.version;
        return;
    }
    u.model.set_fingerprint(fingerprint);
    if (u.model.loaded() && u.model.same_text(*text))
        return;  // nothing changed: the selection, the marks and the values stay
    auto loaded = u.model.load_text(*text, u.path);
    u.model.set_fingerprint(fingerprint);
    u.loadError = loaded.ok() ? std::string() : loaded.error().to_string();
    u.readComputed.clear();
    ++u.version;
    u.rowIds.clear();       // the ids of the rows a `row` cell offers come from files that may have changed
    u.usedByAsked = false;  // the tab scans the project again the next time it is shown
}

// What data.check says about the file and the values of its computed columns, read once per version of the document.
void Editor::table_read_values() {
    TableUi& u = table_;
    u.valuesVersion = u.version;
    u.checkNote.clear();
    u.lazyComputed = false;
    ++u.marksStamp;
    if (!engine_ || !u.model.loaded()) return;
    const std::string table = u.model.doc().file.empty() ? u.model.doc().name : u.model.doc().file;
    if (table_has_command("data.check")) {
        const CommandResult r = engine_->commands().call("data.check", Json::object({{"table", table}}));
        if (r.ok)
            u.model.set_checks(r.result);
        else
            u.checkNote = "data.check: " + command_error_text(r.error);
    } else {
        u.checkNote = "data.check is not available in this build: problems are not marked.";
    }
    bool anyComputed = false;
    for (int c = 0; c < u.model.columns(); ++c) anyComputed = anyComputed || u.model.is_computed(c);
    if (!anyComputed || !table_has_command("data.query")) return;
    const CommandResult q = engine_->commands().call("data.query", Json::object({{"table", u.model.doc().name}}));
    if (q.ok && q.result.is_object() && q.result.contains("rows") && u.model.set_computed(q.result["rows"])) return;
    // One computed cell that fails makes the whole query fail: read the visible computed cells one by one instead, so the
    // good ones show their value and the bad one shows its error.
    u.lazyComputed = true;
}

const std::vector<std::string>& Editor::table_row_ids(const std::string& table) {
    auto& entry = table_.rowIds[table];
    if (entry.first <= 0.0 || time_ - entry.first > 2.0) {
        entry.first = std::max(time_, 0.001);
        entry.second.clear();
        if (engine_ && table_has_command("data.list")) {
            const CommandResult r = engine_->commands().call("data.list", Json::object({{"table", table}}));
            if (r.ok && r.result.is_object() && r.result.contains("ids") && r.result["ids"].is_array())
                for (const Json& id : r.result["ids"])
                    if (id.is_string()) entry.second.push_back(id.get<std::string>());
        }
    }
    return entry.second;
}

void Editor::table_start_used_by() {
    TableUi& u = table_;
    u.usedByAsked = true;
    u.usedByFor = u.path;
    u.usedByLines.clear();
    u.usedByOk = false;
    if (!projectDir_.empty() && !u.path.empty()) u.usedBy.start(projectDir_, u.path);
}

// ----------------------------------------------------------------------------------------------------------- edits --
bool Editor::table_edit(const std::string& key, const std::string& command, const Json& args, std::string* error) {
    TableUi& u = table_;
    auto fail = [&](const std::string& message) {
        u.error = message;
        if (error) *error = message;
        return false;
    };
    if (!engine_) return fail("No project is open.");
    if (play_ != PlayState::Edit) return fail("Stop the game to edit data tables.");
    if (!engine_->commands().has(command))
        return fail(command + " is not available in this build of the engine, so this edit cannot be made here.");
    if (!stop_used_by_scan())
        return fail("The Used by scan is still reading the project's files, so the edit was not written. Try it again "
                    "in a moment.");
    const CommandResult r = engine_->commands().call(command, args);
    u.forceCommand.clear();
    u.forceArgs = Json();
    u.errorData = Json();
    if (!r.ok) {
        const std::string text = command + ": " + command_error_text(r.error);
        if (r.error.is_object() && r.error.contains("data")) u.errorData = r.error["data"];
        // A removal that other rows refer to can be repeated with `force` (the references are then listed by data.check).
        // data.remove_column cannot be forced while a computed column of the same table reads the column: the table would be invalid.
        bool sameTableUse = false;
        if (u.errorData.is_object() && u.errorData.contains("uses") && u.errorData["uses"].is_array() &&
            u.model.loaded())
            for (const Json& use : u.errorData["uses"])
                if (use.is_object() && use.value("table", std::string()) == u.model.doc().name) sameTableUse = true;
        if ((command == "data.remove" || command == "data.remove_column") && u.errorData.is_object() && !sameTableUse &&
            (u.errorData.contains("references") || u.errorData.contains("uses")) && !args.contains("force")) {
            u.forceCommand = command;
            u.forceArgs = args;
            u.forceArgs["force"] = true;
        }
        return fail(text);
    }
    u.lastResult = r.result;
    if (r.result.is_object() && r.result.contains("undo") && r.result["undo"].contains("args")) {
        const Json& undoArgs = r.result["undo"]["args"];
        const bool coalesce = edit_coalesces(key, lastEditKey_, time_, lastEditTime_) && !undo_.empty() &&
                              undo_.back().is_special("$table");
        if (!coalesce) {
            undo_.push_back(Json::object({{"$table", undoArgs}}));
            redo_.clear();
        }
        lastEditKey_ = key;
        lastEditTime_ = time_;
        lastEditKind_ =
            UndoEntry::Kind::Special;  // a table entry: neither a snapshot nor a command edit merges into it
    }
    u.error.clear();
    table_reload(true);
    if (command == "data.export_csv") project_files_changed();  // a new file in the project
    return true;
}

// The Used by scan reads the project's files from its own thread; a write that replaces one of them while it is open fails on
// Windows. So an edit first ends the scan; the tab asks for a new one once the table is read again.
// False when the scan was still reading after the wait: the edit is refused then, never written under an open file. The tab scans
// again only 0.5 s after the last edit and never while edits are queued, so a burst of edits does not wait for a scan each time.
bool Editor::stop_used_by_scan() {
    TableUi& u = table_;
    u.usedByHoldUntil = time_ + 0.5;
    wake_in(0.5, "table");
    if (!u.usedBy.running()) return true;
    u.usedByAsked = false;
    return u.usedBy.stop();
}

void Editor::table_queue(const std::string& key, const std::string& command, const Json& args,
                         std::function<void()> onOk, const std::string& closePopup, bool closeList) {
    table_.pending.push_back(TablePending{key, command, args, std::move(onOk), closePopup, closeList, table_.path});
}

// One queued edit per frame, run after the frame drew everything that points into the document.
void Editor::table_run_pending() {
    TableUi& u = table_;
    if (!showTable_)
        u.pending.clear();  // the panel was closed (its X, the menu) in this frame: nothing queued runs when it reopens
    if (u.pending.empty()) return;
    TablePending p = std::move(u.pending.front());
    u.pending.erase(u.pending.begin());
    if (!table_edit(p.key, p.command, p.args)) {
        // The edits queued after it for the same table were made for the state the refused edit was meant to change: they are
        // dropped, and the message says how many. Another table's queued edits are not touched.
        const std::size_t before = u.pending.size();
        u.pending.erase(
            std::remove_if(u.pending.begin(), u.pending.end(), [&](const TablePending& q) { return q.path == p.path; }),
            u.pending.end());
        if (const std::size_t dropped = before - u.pending.size(); dropped > 0)
            u.error += std::format(" {} edit(s) not applied.", dropped);
        return;
    }
    if (!p.closePopup.empty()) u.closePopup = p.closePopup;
    if (p.closeList) u.listClose = true;
    if (p.onOk) p.onOk();
}

// A reload can shift the rows: the edit in progress and the open list belong to a row and a column by name, so they follow them to
// where they are now and are dropped only when the document no longer has that row or that column.
void Editor::table_validate_edit_state() {
    TableUi& u = table_;
    const TableModel& m = u.model;
    auto follow = [&](int& row, int& col, const std::string& rowId, const std::string& colName) {
        if (row < 0) return false;
        if (m.loaded()) {
            const int newRow = m.doc().row_index(rowId);
            const int newCol = m.doc().column_index(colName);
            if (newRow >= 0 && newCol >= 0) {
                row = newRow;
                col = newCol;
                return true;
            }
        }
        row = col = -1;
        return false;
    };
    if (u.editRow >= 0 && !follow(u.editRow, u.editColumn, u.editRowId, u.editColumnName)) u.colorPending = false;
    follow(u.listRow, u.listColumn, u.listRowId, u.listColumnName);
}

void Editor::table_apply_undo(const Json& entry, bool forward) {
    const Json& args = entry["$table"];
    if (!stop_used_by_scan()) {
        notify("Could not " + std::string(forward ? "redo" : "undo") +
                   " the table edit: the Used by scan is still reading the project's files. Try again in a moment.",
               2);
        return;
    }
    const CommandResult r = engine_->commands().call("data.restore", args);
    if (!r.ok) {
        notify("Could not " + std::string(forward ? "redo" : "undo") +
                   " the table edit: " + command_error_text(r.error),
               2);
        return;
    }
    if (r.result.is_object() && r.result.contains("undo") && r.result["undo"].contains("args")) {
        auto& other = forward ? undo_ : redo_;
        other.push_back(Json::object({{"$table", r.result["undo"]["args"]}}));
    }
    // Show the table the step changed when it is not the open one.
    if (args.is_object() && args.contains("files") && args["files"].is_array()) {
        std::string first;
        bool same = false;
        for (const Json& f : args["files"]) {
            const std::string p = f.is_object() ? normal_path(f.value("path", std::string())) : std::string();
            if (!ends_with(p, kTableSuffix)) continue;
            if (first.empty()) first = p;
            same = same || p == table_.path;
        }
        if (!same && !first.empty()) table_switch(first);
    }
    table_.error.clear();
    table_.forceCommand.clear();
    table_reload(true);
    project_files_changed();
}

// ------------------------------------------------------------------------------------------------------------ widgets --
Editor::TableWidgetOut Editor::table_value_widget(const TableValueSpec& spec, bool localized, Json& value,
                                                  const std::string& localKey, float width) {
    TableWidgetOut out;
    const ImGuiID wid = ImGui::GetID("##v");
    const bool escape = ImGui::GetActiveID() == wid && ImGui::IsKeyPressed(ImGuiKey_Escape, false);
    const float full = width > 0 ? width : std::max(ImGui::GetContentRegionAvail().x, table_em() * 3);
    const float spacing = ImGui::GetStyle().ItemInnerSpacing.x;
    switch (spec.type) {
        case TableColumnType::Int:
        case TableColumnType::Number: {
            const bool isInt = spec.type == TableColumnType::Int;
            double v = value.is_number() ? value.get<double>() : 0.0;
            const double lo = spec.min ? *spec.min : -1e15, hi = spec.max ? *spec.max : 1e15;
            double speed;
            if (spec.min && spec.max)
                speed = std::max((hi - lo) / 300.0, isInt ? 0.1 : 0.001);
            else
                speed = isInt ? 0.2 : std::max(0.01, std::fabs(v) * 0.01);
            ImGui::SetNextItemWidth(full);
            if (ImGui::DragScalar("##v", ImGuiDataType_Double, &v, float(speed), &lo, &hi, isInt ? "%.0f" : "%.6g",
                                  (spec.min || spec.max) ? ImGuiSliderFlags_AlwaysClamp : ImGuiSliderFlags_None)) {
                v = std::clamp(v, lo, hi);
                if (isInt)
                    value = static_cast<std::int64_t>(std::llround(v));
                else
                    value = v;
                out.changed = true;
            }
            out.committed = ImGui::IsItemDeactivatedAfterEdit();
            break;
        }
        case TableColumnType::Bool: {
            bool b = value.is_boolean() && value.get<bool>();
            if (ImGui::Checkbox("##v", &b)) {
                value = b;
                out.changed = out.committed = true;
            }
            break;
        }
        case TableColumnType::Enum: {
            const std::string cur = value.is_string() ? value.get<std::string>() : std::string();
            ImGui::SetNextItemWidth(full);
            if (ImGui::BeginCombo("##v", cur.c_str())) {
                for (const std::string& v : spec.values)
                    if (ImGui::Selectable(v.c_str(), v == cur)) {
                        value = v;
                        out.changed = out.committed = true;
                    }
                ImGui::EndCombo();
            }
            break;
        }
        case TableColumnType::Color: {
            const std::string cur = value.is_string() ? value.get<std::string>() : std::string("#ffffff");
            float rgba[4] = {1, 1, 1, 1};
            if (!table_color_to_rgba(cur, rgba)) rgba[0] = rgba[1] = rgba[2] = rgba[3] = 1.0f;
            if (ImGui::ColorEdit4("##v", rgba,
                                  ImGuiColorEditFlags_NoInputs | ImGuiColorEditFlags_AlphaBar |
                                      ImGuiColorEditFlags_AlphaPreviewHalf)) {
                value = table_rgba_to_color(rgba, cur.size() > 7 || rgba[3] < 1.0f);
                out.changed = true;
            }
            ImGui::SameLine(0, spacing);
            ImGui::TextUnformatted((value.is_string() ? value.get<std::string>() : cur).c_str());
            break;
        }
        case TableColumnType::Text:
        case TableColumnType::Id: {
            std::string s = value.is_string() ? value.get<std::string>() : std::string();
            const float marker = localized ? ImGui::CalcTextSize("L").x + spacing * 2 : 0.0f;
            ImGui::SetNextItemWidth(std::max(full - marker, table_em() * 2));
            if (ImGui::InputText("##v", &s)) {
                value = s;
                out.changed = true;
            }
            out.committed = ImGui::IsItemDeactivatedAfterEdit();
            if (localized) {
                ImGui::SameLine(0, spacing);
                ImGui::TextDisabled("L");
                ImGui::SetItemTooltip("Localized text: the locale file key is\n%s\nThe text here is the fallback.",
                                      localKey.c_str());
            }
            break;
        }
        case TableColumnType::Asset: {
            std::string s = value.is_string() ? value.get<std::string>() : std::string();
            ImGui::SetNextItemWidth(std::max(full - ImGui::GetFrameHeight() - spacing, table_em() * 3));
            if (ImGui::InputText("##v", &s)) {
                value = s;
                out.changed = true;
            }
            out.committed = ImGui::IsItemDeactivatedAfterEdit();
            if (ImGui::BeginDragDropTarget()) {
                const ImGuiPayload* live = ImGui::GetDragDropPayload();
                if (live && live->IsDataType(kAssetPayload) && live->Data) {
                    const std::string dropped(static_cast<const char*>(live->Data));
                    if (!asset_file_matches(spec.assetType, dropped)) {
                        ImGui::SetTooltip("This column takes %s files", spec.assetType.c_str());
                    } else if (ImGui::AcceptDragDropPayload(kAssetPayload)) {
                        value = dropped;
                        out.changed = out.committed = true;
                    }
                }
                ImGui::EndDragDropTarget();
            }
            ImGui::SameLine(0, spacing);
            if (ImGui::BeginCombo("##pick", "", ImGuiComboFlags_NoPreview)) {
                auto& cache = assetFiles_[spec.assetType];
                if (cache.first + 2.0 < time_ || cache.second.empty()) {
                    cache.first = time_;
                    cache.second = list_asset_choices(projectDir_, spec.assetType);
                }
                if (ImGui::Selectable("(none)", s.empty())) {
                    value = std::string();
                    out.changed = out.committed = true;
                }
                for (const std::string& file : cache.second)
                    if (ImGui::Selectable(file.c_str(), file == s)) {
                        value = file;
                        out.changed = out.committed = true;
                    }
                if (cache.second.empty()) ImGui::TextDisabled("No %s files in the project.", spec.assetType.c_str());
                ImGui::EndCombo();
            }
            break;
        }
        case TableColumnType::Row: {
            const std::string cur = value.is_string() ? value.get<std::string>() : std::string();
            ImGui::SetNextItemWidth(full);
            if (ImGui::BeginCombo("##v", cur.empty() ? "(none)" : cur.c_str())) {
                if (ImGui::IsWindowAppearing()) {
                    table_.rowSearch.clear();
                    ImGui::SetKeyboardFocusHere();
                }
                ImGui::SetNextItemWidth(table_em() * 12);
                ImGui::InputTextWithHint("##search", "search the ids", &table_.rowSearch);
                const std::vector<std::string>& ids = table_row_ids(spec.table);
                int shown = 0, matching = 0;
                for (const std::string& id : ids) {
                    if (!ci_contains(id, table_.rowSearch)) continue;
                    ++matching;
                    if (shown >= 200) continue;
                    ++shown;
                    if (ImGui::Selectable(id.c_str(), id == cur)) {
                        value = id;
                        out.changed = out.committed = true;
                    }
                    at_track("tbl:rowpick:" + id);
                }
                if (matching > shown) ImGui::TextDisabled("%d more: type to narrow the list", matching - shown);
                if (ids.empty()) ImGui::TextDisabled("Table '%s' has no rows (or is not found).", spec.table.c_str());
                ImGui::EndCombo();
            }
            break;
        }
        case TableColumnType::List:
        case TableColumnType::Computed: ImGui::TextDisabled("%s", table_value_text(value).c_str()); break;
    }
    if (escape) {
        out.reverted = true;
        out.changed = out.committed = false;
    }
    return out;
}

// ------------------------------------------------------------------------------------------------------------ cells --
void Editor::draw_table_cell(int row, int c) {
    TableUi& u = table_;
    TableModel& m = u.model;
    const TableDoc& doc = m.doc();
    const TableColumn& col = doc.columns[std::size_t(c)];
    const std::string& rowId = doc.rows[std::size_t(row)].id;
    const std::string track = "tbl:cell:" + rowId + ":" + col.name;
    ImGuiIO& io = ImGui::GetIO();
    ImGui::PushID(c);
    const ImVec2 p0 = ImGui::GetCursorScreenPos();
    const float cellW = std::max(ImGui::GetContentRegionAvail().x, 1.0f);
    const float h = ImGui::GetFrameHeight();
    const TableMark* mark = m.first_mark(row, c);
    if (m.cell_selected(row, c))
        ImGui::TableSetBgColor(ImGuiTableBgTarget_CellBg, kCellBg);
    else if (mark)
        ImGui::TableSetBgColor(ImGuiTableBgTarget_CellBg, mark->error ? kErrorBg : kWarnBg);

    if (c == 0) {
        const bool selected = m.is_selected(row);
        ImGui::SetNextItemWidth(cellW);
        if (ImGui::Selectable((rowId + "##v").c_str(), selected, ImGuiSelectableFlags_AllowDoubleClick, ImVec2(0, 0))) {
            m.select_row(row, (io.KeyCtrl || io.KeySuper) ? TablePick::Toggle
                              : io.KeyShift               ? TablePick::Range
                                                          : TablePick::Replace);
        }
        if (ImGui::IsItemHovered() && ImGui::IsMouseDoubleClicked(ImGuiMouseButton_Left)) {
            m.select_row(row, TablePick::Replace);
            u.renameTo = rowId;
            u.popupRequest = "rename";
        }
        at_track("tbl:id:" + rowId);
    } else if (m.is_computed(c)) {
        if (u.lazyComputed && !u.readComputed.count({row, c})) {
            u.readComputed.insert({row, c});
            const CommandResult r = engine_->commands().call(
                "data.get", Json::object({{"table", doc.name}, {"row", rowId}, {"column", col.name}}));
            if (r.ok && r.result.is_object() && r.result.contains("value")) {
                m.set_computed_cell(row, c, r.result["value"]);
            } else {
                m.add_cell_error(row, c, command_error_text(r.error), "Fix the expression of the column.");
                ++u.marksStamp;
                mark = m.first_mark(row, c);
            }
        }
        std::string text = m.cell_text(row, c);
        ImGui::SetNextItemWidth(cellW);
        ImGui::InputText("##v", &text, ImGuiInputTextFlags_ReadOnly);
        at_track(track);
        if (ImGui::IsItemHovered() && !mark)
            ImGui::SetTooltip("Computed: %s\nRead-only; change the expression with Edit column.", col.expr.c_str());
        if (ImGui::IsItemClicked(ImGuiMouseButton_Left)) m.select_cell(row, c, io.KeyShift);
    } else if (m.is_list(c)) {
        const std::string text = m.cell_text(row, c);
        const std::string label = (text.empty() ? std::string("(empty)") : text) + "##v";
        if (ImGui::Button(label.c_str(), ImVec2(cellW, 0))) {
            u.listRow = row;
            u.listColumn = c;
            u.listRowId = rowId;
            u.listColumnName = col.name;
            u.listClose = false;
            u.listValue = m.cell_value(row, c);
            if (!u.listValue.is_array()) u.listValue = Json::array();
            m.select_cell(row, c, false);
            ImGui::OpenPopup("##list");
        }
        at_track(track);
        const bool mine = u.listRow == row && u.listColumn == c;
        if (mine && ImGui::BeginPopup("##list")) {
            if (u.listClose) {  // the Apply of the last frame worked
                u.listClose = false;
                u.listRow = u.listColumn = -1;
                ImGui::CloseCurrentPopup();
                ImGui::EndPopup();
                ImGui::PopID();
                return;
            }
            ImGui::TextDisabled("%s of %s: %d", col.name.c_str(), table_column_type_name(col.item.type),
                                int(u.listValue.size()));
            int removeAt = -1;
            for (int i = 0; i < int(u.listValue.size()); ++i) {
                ImGui::PushID(i);
                Json element = u.listValue[std::size_t(i)];
                const TableWidgetOut o = table_value_widget(col.item, col.localized, element,
                                                            m.localization_key(row, c, i + 1), table_em() * 14);
                if (o.changed) u.listValue[std::size_t(i)] = element;
                ImGui::SameLine();
                if (ImGui::SmallButton("x")) removeAt = i;
                ImGui::SetItemTooltip("Remove this entry");
                ImGui::PopID();
            }
            if (removeAt >= 0) u.listValue.erase(u.listValue.begin() + removeAt);
            if (int(u.listValue.size()) >= kTableMaxListLength) ImGui::BeginDisabled();
            if (ImGui::Button("Add entry")) u.listValue.push_back(table_zero_value(col.item));
            if (int(u.listValue.size()) >= kTableMaxListLength) ImGui::EndDisabled();
            ImGui::SameLine();
            if (ImGui::Button("Apply"))
                table_queue(track, "data.set", m.set_args(row, c, u.listValue), {}, std::string(), true);
            at_track("tbl:list:apply");
            ImGui::SameLine();
            if (ImGui::Button("Cancel")) {
                u.listRow = u.listColumn = -1;
                ImGui::CloseCurrentPopup();
            }
            ImGui::EndPopup();
        } else if (mine && !ImGui::IsPopupOpen("##list")) {
            u.listRow = u.listColumn = -1;
        }
    } else {
        const bool editing = u.editRow == row && u.editColumn == c;
        const Json stored = m.cell_value(row, c);
        Json v = editing ? u.editValue : stored;
        const TableWidgetOut out =
            table_value_widget(col.spec, col.localized, v, col.localized ? m.localization_key(row, c) : std::string());
        at_track(track);
        if (ImGui::IsItemClicked(ImGuiMouseButton_Left)) m.select_cell(row, c, io.KeyShift);
        const bool isColor = col.spec.type == TableColumnType::Color;
        if (out.reverted) {
            u.editRow = u.editColumn = -1;
            u.colorPending = false;
        } else {
            if (out.changed) {
                u.editRow = row;
                u.editColumn = c;
                u.editRowId = rowId;
                u.editColumnName = col.name;
                u.editValue = v;
                if (isColor) u.colorPending = true;
            }
            bool commit = out.committed;
            // A colour changes while the picker is dragged: the edit is one step, made when the mouse is released.
            if (isColor && u.colorPending && u.editRow == row && u.editColumn == c &&
                !ImGui::IsMouseDown(ImGuiMouseButton_Left))
                commit = true;
            if (commit) {
                u.editRow = u.editColumn = -1;
                u.colorPending = false;
                if (v != stored) table_queue(track, "data.set", m.set_args(row, c, v));
            } else if (editing && !out.changed && ImGui::GetActiveID() == 0 && !isColor) {
                u.editRow = u.editColumn = -1;  // the widget lost the focus without a change
            }
        }
    }
    // Alt+click picks the cell; Alt+Shift+click extends the rectangle from the cell picked before.
    const ImVec2 p1(p0.x + cellW, p0.y + h);
    const bool overCell = ImGui::IsMouseHoveringRect(p0, p1) && ImGui::IsWindowHovered(ImGuiHoveredFlags_ChildWindows);
    if (overCell && io.KeyAlt && ImGui::IsMouseClicked(ImGuiMouseButton_Left)) m.select_cell(row, c, io.KeyShift);
    if (mark) {
        ImGui::GetWindowDrawList()->AddRect(p0, p1, mark->error ? kErrorFrame : kWarnFrame, 0.0f, 0, 1.5f);
        if (overCell && !ImGui::IsAnyItemActive() && !ImGui::IsPopupOpen("", ImGuiPopupFlags_AnyPopupId))
            wrapped_tooltip(m.marks(row, c));
    }
    ImGui::PopID();
}

// ------------------------------------------------------------------------------------------------------------- grid --
void Editor::draw_table_grid(float height) {
    TableUi& u = table_;
    TableModel& m = u.model;
    const int nc = m.columns();
    const ImGuiStyle& style = ImGui::GetStyle();
    const float rowH = ImGui::GetFrameHeight() + style.CellPadding.y * 2.0f;
    u.rowHeight = rowH;
    u.drawnRows = 0;
    const ImGuiTableFlags flags = ImGuiTableFlags_ScrollX | ImGuiTableFlags_ScrollY | ImGuiTableFlags_Resizable |
                                  ImGuiTableFlags_RowBg | ImGuiTableFlags_BordersOuter | ImGuiTableFlags_BordersInnerV |
                                  ImGuiTableFlags_NoSavedSettings;
    // Nothing to draw in the rows: say why, so an empty grid is not mistaken for a broken one.
    const bool noRows = m.rows() == 0, hidden = m.rows() > 0 && m.view().empty();
    if (noRows || hidden) {
        ImGui::TextDisabled(noRows ? "This table has no rows yet: Add row makes the first one."
                                   : "No row matches the filter: Reset view shows every row.");
        at_track(noRows ? "tbl:norows" : "tbl:nomatch");
        height = std::max(height - ImGui::GetTextLineHeightWithSpacing(), ImGui::GetFrameHeight() * 3.0f);
    }
    if (!ImGui::BeginTable(("##grid:" + u.path).c_str(), nc, flags, ImVec2(0, height))) return;
    if (ImGuiTable* t = ImGui::GetCurrentTable()) t->DisableDefaultContextMenu = true;  // the header menu is ours
    const TableDoc& doc = m.doc();
    ImGui::TableSetupScrollFreeze(1, 1);
    for (int c = 0; c < nc; ++c)
        ImGui::TableSetupColumn(doc.columns[std::size_t(c)].name.c_str(), ImGuiTableColumnFlags_WidthFixed,
                                initial_width(doc.columns[std::size_t(c)]));

    // Header: a click sorts (Shift adds a key), a right click opens the column menu.
    ImGui::TableNextRow(ImGuiTableRowFlags_Headers);
    for (int c = 0; c < nc; ++c) {
        if (!ImGui::TableSetColumnIndex(c)) continue;
        const TableColumn& col = doc.columns[std::size_t(c)];
        ImGui::PushID(c);
        std::string label = (m.is_computed(c) ? "= " : "") + col.name;
        const auto& keys = m.sort();
        for (std::size_t k = 0; k < keys.size(); ++k)
            if (keys[k].column == col.name)
                label += std::string(keys.size() > 1 ? " " + std::to_string(k + 1) : "") +
                         (keys[k].descending ? " v" : " ^");
        label += "###h" + col.name;
        ImGui::TableHeader(label.c_str());
        at_track("tbl:head:" + col.name);
        if (ImGui::IsItemClicked(ImGuiMouseButton_Left) && !m.is_list(c))
            m.toggle_sort(col.name, ImGui::GetIO().KeyShift);
        // On release, not on press: TableHeader opens its own (hidden) context popup at the release of the right button,
        // and a popup opened before that would be replaced by it.
        if (ImGui::IsItemHovered() && ImGui::IsMouseReleased(ImGuiMouseButton_Right)) {
            u.columnTarget = col.name;
            u.columnFilterText.clear();
            const auto f = m.filter().columns.find(col.name);
            if (f != m.filter().columns.end()) u.columnFilterText = f->second;
            ImGui::OpenPopup("##colmenu");
        }
        if (ImGui::IsItemHovered(ImGuiHoveredFlags_ForTooltip) && !ImGui::IsPopupOpen("##colmenu")) {
            ImGui::BeginTooltip();
            ImGui::PushTextWrapPos(table_em() * 30);
            ImGui::Text("%s: %s%s", col.name.c_str(), table_column_type_name(col.spec.type),
                        col.required ? ", required" : "");
            if (!col.doc.empty()) ImGui::TextUnformatted(col.doc.c_str());
            if (m.is_computed(c)) ImGui::TextDisabled("= %s", col.expr.c_str());
            ImGui::TextDisabled("Click: sort. Shift+click: add a sort key. Right click: column menu.");
            ImGui::PopTextWrapPos();
            ImGui::EndTooltip();
        }
        if (ImGui::BeginPopup("##colmenu")) {
            draw_table_column_menu(c);
            ImGui::EndPopup();
        }
        ImGui::PopID();
    }

    if (u.scrollToRow >= 0) {
        const int pos = m.view_position(u.scrollToRow);
        if (pos >= 0) ImGui::SetScrollY(std::max(0.0f, pos * rowH - (height - rowH * 2.0f) * 0.5f));
        u.scrollToRow = -1;
    }
    // A copy: a cell that reads a computed value late can change the model's marks, and with them the view it was built from.
    const std::vector<int> view = m.view();
    ImGuiListClipper clipper;
    clipper.Begin(int(view.size()), rowH);
    while (clipper.Step()) {
        u.drawnRows += clipper.DisplayEnd - clipper.DisplayStart;
        for (int i = clipper.DisplayStart; i < clipper.DisplayEnd; ++i) {
            const int row = view[std::size_t(i)];
            ImGui::TableNextRow(ImGuiTableRowFlags_None, rowH);
            if (m.is_selected(row))
                ImGui::TableSetBgColor(ImGuiTableBgTarget_RowBg0, ImGui::GetColorU32(ImGuiCol_Header, 0.45f));
            ImGui::PushID(row);
            for (int c = 0; c < nc; ++c) {
                if (!ImGui::TableSetColumnIndex(c)) continue;
                draw_table_cell(row, c);
            }
            ImGui::PopID();
        }
    }
    ImGui::EndTable();
}

void Editor::draw_table_column_menu(int c) {
    TableUi& u = table_;
    TableModel& m = u.model;
    const TableColumn& col = m.doc().columns[std::size_t(c)];
    ImGui::TextDisabled("%s", col.name.c_str());
    if (ImGui::MenuItem("Sort ascending")) m.set_sort({{col.name, false}});
    if (ImGui::MenuItem("Sort descending")) m.set_sort({{col.name, true}});
    if (ImGui::MenuItem("No sort", nullptr, false, !m.sort().empty())) m.set_sort({});
    ImGui::SetNextItemWidth(table_em() * 10);
    if (ImGui::InputTextWithHint("##colfilter", "show only this value", &u.columnFilterText)) {
        TableFilter f = m.filter();
        if (u.columnFilterText.empty())
            f.columns.erase(col.name);
        else
            f.columns[col.name] = u.columnFilterText;
        m.set_filter(f);
    }
    ImGui::SetItemTooltip(
        "Only the rows whose cell in this column shows this value: a text column contains it, an enum or a bool is "
        "the same text.");
    ImGui::Separator();
    struct Item {
        const char* label;
        const char* command;
        const char* request;  // "" = acts at once
        bool allowed;
    };
    const bool isId = c == 0;
    const Item items[] = {
        {"Add column...", "data.add_column", "addcol", true},
        {"Rename column...", "data.rename_column", "renamecol", true},
        {"Edit column...", "data.set_column", "editcol", !isId},
        {"Move left", "data.move_column", "left", c > 1},
        {"Move right", "data.move_column", "right", !isId && c + 1 < m.columns()},
        {"Remove column...", "data.remove_column", "removecol", !isId},
    };
    for (const Item& it : items) {
        const bool have = table_has_command(it.command);
        if (ImGui::MenuItem(it.label, nullptr, false, have && it.allowed)) {
            u.columnTarget = col.name;
            const std::string req = it.request;
            if (req == "left" || req == "right") {
                table_queue("tbl:movecol:" + std::to_string(uiFrame_), "data.move_column",
                            Json::object({{"table", m.doc().file.empty() ? m.doc().name : m.doc().file},
                                          {"column", col.name},
                                          {"to", req == "left" ? c - 1 : c + 1}}));
            } else {
                if (req == "addcol")
                    u.columnText = "{\"name\": \"newColumn\", \"type\": \"number\"}";
                else if (req == "editcol")
                    u.columnText = m.column_json(c).dump(2);
                else if (req == "renamecol")
                    u.renameTo = col.name;
                u.popupRequest = req;
            }
        }
        at_track(std::string("tbl:colmenu:") + it.request);
        if (!have && ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled | ImGuiHoveredFlags_ForTooltip))
            ImGui::SetTooltip("%s is not registered in this build of the engine.", it.command);
        else if (have && !it.allowed &&
                 ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled | ImGuiHoveredFlags_ForTooltip))
            ImGui::SetTooltip("Not for the id column, or no room to move that way.");
    }
}

// --------------------------------------------------------------------------------------------------------- toolbar --
void Editor::draw_table_toolbar() {
    TableUi& u = table_;
    TableModel& m = u.model;
    const std::string table = m.loaded() ? (m.doc().file.empty() ? m.doc().name : m.doc().file) : u.path;
    const float em = table_em();

    ImGui::SetNextItemWidth(em * 22);
    if (ImGui::BeginCombo("##tbfile", u.path.empty() ? "Open a table..." : u.path.c_str())) {
        // Made only while the combo is open (it lowercases every file name of the project).
        std::vector<std::string> files;
        for (const BrowserFile& f : projBrowser_.listing.files)
            if (ends_with(to_lower(f.path), kTableSuffix)) files.push_back(f.path);
        std::sort(files.begin(), files.end());
        for (const std::string& f : files) {
            if (ImGui::Selectable(f.c_str(), normal_path(f) == u.path)) {
                table_switch(f);
                table_reload(true);
            }
            at_track("tbl:file:" + f);
        }
        if (files.empty()) ImGui::TextDisabled("No tables in the project yet (data.create makes one).");
        ImGui::EndCombo();
    }
    at_track("tbl:file");
    ImGui::SetItemTooltip(
        "The data tables (*.table.json) of the project. A double click on one in the Project panel opens it too.");
    if (!m.loaded()) return;
    const TableDoc& doc = m.doc();

    tb_flow(tb_button("Add row"));
    if (ImGui::Button("Add row")) {
        Json row = m.required_template();
        const std::string id = m.suggest_row_id("new_row");
        row[doc.columns[0].name] = id;
        const std::string after = m.primary_row() >= 0 && m.primary_row() < m.rows()
                                      ? doc.rows[std::size_t(m.primary_row())].id
                                      : std::string();
        table_queue("tbl:addrow:" + std::to_string(uiFrame_), "data.add", m.new_row_args(row, after), [this, id] {
            const int at = table_.model.doc().row_index(id);
            if (at >= 0) {
                table_.model.select_row(at, TablePick::Replace);
                table_.scrollToRow = at;
            }
            table_.note = "Added row '" + id + "'.";
        });
    }
    at_track("tbl:add");
    ImGui::SetItemTooltip(
        "data.add: a row with a new id after the selected row (or at the end), the required columns filled with "
        "plausible values. "
        "A column that needs a choice (an asset, a row of another table) may refuse: the message says which.");

    const std::vector<int> targets = m.target_rows();
    tb_flow(tb_button("Remove"));
    ImGui::BeginDisabled(targets.empty());
    if (ImGui::Button("Remove")) {
        auto args = m.remove_args(false);
        if (args.ok()) {
            const std::size_t n = targets.size();
            table_queue("tbl:remove:" + std::to_string(uiFrame_), "data.remove", *args,
                        [this, n] { table_.note = "Removed " + std::to_string(n) + " row(s)."; });
        } else {
            u.error = args.error().to_string();
        }
    }
    ImGui::EndDisabled();
    at_track("tbl:remove", !targets.empty());
    ImGui::SetItemTooltip(
        "data.remove for the selected rows. A row that another row refers to is not removed: the refusal lists the "
        "references and offers to remove anyway. Ctrl+Z brings the rows back.");

    tb_flow(tb_button("Rename"));
    ImGui::BeginDisabled(m.primary_row() < 0 || m.primary_row() >= m.rows());
    if (ImGui::Button("Rename")) {
        u.renameTo = doc.rows[std::size_t(m.primary_row())].id;
        u.popupRequest = "rename";
    }
    ImGui::EndDisabled();
    at_track("tbl:rename", m.primary_row() >= 0);
    ImGui::SetItemTooltip(
        "data.rename_row: changes the id of the selected row and every cell that refers to it, in every table.");

    tb_flow(tb_button("Bulk set"));
    ImGui::BeginDisabled(targets.empty());
    if (ImGui::Button("Bulk set")) {
        u.bulkSeen.clear();
        u.popupRequest = "bulk";
    }
    ImGui::EndDisabled();
    at_track("tbl:bulk", !targets.empty());
    ImGui::SetItemTooltip("Give one column the same value in every selected row (or selected cell): one data.set with "
                          "a batch, all or none.");

    tb_flow(tb_button("CSV"));
    if (ImGui::Button("CSV")) {
        if (u.csvPath.empty()) u.csvPath = u.path.substr(0, u.path.size() - std::string(kTableSuffix).size()) + ".csv";
        u.popupRequest = "csv";
    }
    at_track("tbl:csv");
    ImGui::SetItemTooltip("Import a spreadsheet's CSV (data.import_csv) or write this table as one (data.export_csv).");

    // The filter.
    tb_flow(em * 14);
    ImGui::SetNextItemWidth(em * 14);
    if (ImGui::InputTextWithHint("##tbfilter", "filter rows", &u.filterText)) {
        TableFilter f = m.filter();
        f.text = u.filterText;
        m.set_filter(f);
    }
    at_track("tbl:filter");
    ImGui::SetItemTooltip("Shows only the rows where the id or any cell contains this text (case ignored).");
    tb_flow(ImGui::GetFrameHeight() + em * 8);
    bool problemsOnly = m.filter().problemsOnly;
    if (ImGui::Checkbox("Problems only", &problemsOnly)) {
        TableFilter f = m.filter();
        f.problemsOnly = problemsOnly;
        m.set_filter(f);
    }
    at_track("tbl:problems");
    ImGui::SetItemTooltip("Shows only the rows that have a marked cell (an error or a warning from data.check).");
    if (!m.filter().empty() || !m.sort().empty()) {
        tb_flow(tb_button("Reset view"));
        if (ImGui::Button("Reset view")) {
            m.set_filter(TableFilter{});
            m.set_sort({});
            u.filterText.clear();
        }
        at_track("tbl:resetview");
        ImGui::SetItemTooltip("Clears the filters and the sort (the file is not changed).");
    }
    tb_flow(ImGui::GetFrameHeight() + em * 6);
    ImGui::Checkbox("Details", &u.showSide);
    ImGui::SetItemTooltip("The Problems and Used by tabs under the grid.");

    ImGui::TextDisabled("%s: %d rows, %d shown, %d selected, %d errors, %d warnings%s", doc.name.c_str(), m.rows(),
                        int(m.view().size()), int(m.selected_rows().size()), m.error_count(), m.warning_count(),
                        u.note.empty() ? "" : ("  |  " + u.note).c_str());
    ImGui::SetItemTooltip(
        "Click an id to select a row (Ctrl toggles, Shift extends). Alt+click a cell to pick it (Alt+Shift+click "
        "extends the "
        "rectangle). Escape puts back the value being typed. Ctrl+Z and Ctrl+Y undo and redo every edit.");
    (void)table;
}

// --------------------------------------------------------------------------------------------------------- popups --
void Editor::draw_table_popups() {
    TableUi& u = table_;
    TableModel& m = u.model;
    if (!m.loaded()) return;
    const TableDoc& doc = m.doc();
    const std::string table = doc.file.empty() ? doc.name : doc.file;
    const float em = table_em();
    if (!u.closePopup.empty()) {  // an edit asked for by that popup worked in the last frame
        if (ImGui::BeginPopup(u.closePopup.c_str())) {
            ImGui::CloseCurrentPopup();
            ImGui::EndPopup();
        }
        u.closePopup.clear();
    }
    if (!u.popupRequest.empty()) {
        const std::string& r = u.popupRequest;
        const char* name = r == "rename"      ? "Rename row"
                           : r == "bulk"      ? "Bulk set"
                           : r == "csv"       ? "CSV"
                           : r == "addcol"    ? "Add column"
                           : r == "editcol"   ? "Edit column"
                           : r == "renamecol" ? "Rename column"
                           : r == "removecol" ? "Remove column"
                                              : nullptr;
        if (name) ImGui::OpenPopup(name);
        u.popupRequest.clear();
    }

    if (ImGui::BeginPopup("Rename row")) {
        const int row = m.primary_row();
        if (row < 0 || row >= m.rows()) {
            ImGui::TextDisabled("Select a row first.");
        } else {
            const std::string from = doc.rows[std::size_t(row)].id;
            ImGui::Text("Rename '%s' (every cell that refers to it follows)", from.c_str());
            if (ImGui::IsWindowAppearing()) ImGui::SetKeyboardFocusHere();
            ImGui::SetNextItemWidth(em * 16);
            const bool enter = ImGui::InputText("##to", &u.renameTo, ImGuiInputTextFlags_EnterReturnsTrue);
            at_track("tbl:rename:to");
            if ((ImGui::Button("Rename") || enter) && u.renameTo != from) {
                const std::string to = u.renameTo;
                table_queue(
                    "tbl:rename:" + std::to_string(uiFrame_), "data.rename_row", m.rename_args(from, to),
                    [this, from, to] {
                        const int at = table_.model.doc().row_index(to);
                        if (at >= 0) table_.model.select_row(at, TablePick::Replace);
                        table_.note = "Renamed '" + from + "' to '" + to + "'.";
                    },
                    "Rename row");
            }
            at_track("tbl:rename:apply");
        }
        ImGui::EndPopup();
    }

    if (ImGui::BeginPopup("Bulk set")) {
        std::vector<std::string> names;
        for (int c = 1; c < m.columns(); ++c)
            if (!m.is_computed(c)) names.push_back(doc.columns[std::size_t(c)].name);
        if (u.bulkColumn.empty() || m.column_index(u.bulkColumn) < 0)
            u.bulkColumn = names.empty() ? std::string() : names.front();
        ImGui::TextDisabled("One value for one column of every target row");
        ImGui::SetNextItemWidth(em * 12);
        if (ImGui::BeginCombo("column", u.bulkColumn.c_str())) {
            for (const std::string& n : names)
                if (ImGui::Selectable(n.c_str(), n == u.bulkColumn)) u.bulkColumn = n;
            ImGui::EndCombo();
        }
        at_track("tbl:bulk:column");
        const int ci = m.column_index(u.bulkColumn);
        if (ci >= 0) {
            const TableColumn& col = doc.columns[std::size_t(ci)];
            if (u.bulkSeen != u.bulkColumn) {
                u.bulkSeen = u.bulkColumn;
                u.bulkValue = table_zero_value(col.spec);
                u.bulkText = u.bulkValue.dump();
                u.bulkClear = false;
            }
            ImGui::BeginDisabled(u.bulkClear);
            ImGui::PushID("bulkvalue");
            if (col.spec.type == TableColumnType::List) {
                ImGui::SetNextItemWidth(em * 16);
                ImGui::InputText("##v", &u.bulkText);
                ImGui::SetItemTooltip("The list as JSON, for example [\"a\", \"b\"]");
            } else {
                table_value_widget(col.spec, false, u.bulkValue, std::string(), em * 16);
            }
            ImGui::PopID();
            at_track("tbl:bulk:value");
            ImGui::EndDisabled();
            ImGui::SameLine();
            ImGui::Checkbox("clear", &u.bulkClear);
            ImGui::SetItemTooltip("data.set with null: the cell takes the column's default again.");
        }
        const bool haveCells = !m.selected_cells().empty();
        if (!haveCells) u.bulkCells = false;
        if (ImGui::RadioButton("selected rows", !u.bulkCells)) u.bulkCells = false;
        ImGui::SameLine();
        ImGui::BeginDisabled(!haveCells);
        if (ImGui::RadioButton("selected cells", u.bulkCells)) u.bulkCells = true;
        ImGui::EndDisabled();
        if (ci >= 0) {
            const int count = u.bulkCells ? int(m.selected_cells().size()) : int(m.target_rows().size());
            if (ImGui::Button(std::format("Apply to {}", count).c_str())) {
                Json value = u.bulkClear ? Json(nullptr) : u.bulkValue;
                bool ok = true;
                if (!u.bulkClear && doc.columns[std::size_t(ci)].spec.type == TableColumnType::List) {
                    auto parsed = parse_json(u.bulkText, "bulk value");
                    if (parsed.ok() && parsed->is_array()) {
                        value = *parsed;
                    } else {
                        ok = false;
                        u.error = "Bulk set: the list must be a JSON array, for example [\"a\", \"b\"].";
                    }
                }
                if (ok) {
                    auto args = u.bulkCells ? m.cells_set_args(value) : m.bulk_set_args(u.bulkColumn, value);
                    if (!args.ok()) {
                        u.error = "Bulk set: " + args.error().to_string();
                    } else {
                        table_queue(
                            "tbl:bulk:" + std::to_string(uiFrame_), "data.set", *args,
                            [this, count] { table_.note = "Set " + std::to_string(count) + " cell(s)."; }, "Bulk set");
                    }
                }
            }
            at_track("tbl:bulk:apply");
        }
        ImGui::EndPopup();
    }

    if (ImGui::BeginPopup("CSV")) {
        ImGui::TextDisabled("A spreadsheet's CSV file, a project path");
        ImGui::SetNextItemWidth(em * 22);
        ImGui::InputText("##csvpath", &u.csvPath);
        at_track("tbl:csv:path");
        ImGui::SameLine();
        if (ImGui::Button("Browse...")) {
            const std::string picked = pick_file("Pick a CSV file", projectDir_, "CSV", {"csv"});
            if (!picked.empty()) {
                std::string p = normal_path(picked);
                const std::string root = normal_path(projectDir_) + "/";
                if (p.rfind(root, 0) == 0) p.erase(0, root.size());
                u.csvPath = p;
            }
        }
        ImGui::RadioButton("replace the rows", &u.csvMode, 0);
        ImGui::SameLine();
        ImGui::RadioButton("merge by id", &u.csvMode, 1);
        ImGui::SetItemTooltip("Replace: the CSV's rows become the table's rows. Merge: update the rows whose id is in "
                              "the CSV, add the new ones, keep the others.");
        if (ImGui::Button("Import")) {
            const std::string file = u.csvPath;
            table_queue(
                "tbl:csv:import:" + std::to_string(uiFrame_), "data.import_csv",
                Json::object({{"table", table}, {"file", file}, {"mode", u.csvMode == 0 ? "replace" : "merge"}}),
                [this, file] { table_.note = "Imported " + file + "."; }, "CSV");
        }
        at_track("tbl:csv:import");
        ImGui::SameLine();
        if (ImGui::Button("Export")) {
            const std::string file = u.csvPath;
            table_queue(
                "tbl:csv:export:" + std::to_string(uiFrame_), "data.export_csv",
                Json::object({{"table", table}, {"file", file}}), [this, file] { table_.note = "Wrote " + file + "."; },
                "CSV");
        }
        at_track("tbl:csv:export");
        ImGui::SetItemTooltip(
            "Writes the file (an existing one is replaced; Ctrl+Z puts it back). Computed columns are left out.");
        ImGui::EndPopup();
    }

    if (ImGui::BeginPopup("Rename column")) {
        ImGui::Text("Rename column '%s' (rows, expressions and translations follow)", u.columnTarget.c_str());
        if (ImGui::IsWindowAppearing()) ImGui::SetKeyboardFocusHere();
        ImGui::SetNextItemWidth(em * 16);
        const bool enter = ImGui::InputText("##colto", &u.renameTo, ImGuiInputTextFlags_EnterReturnsTrue);
        if ((ImGui::Button("Rename") || enter) && u.renameTo != u.columnTarget) {
            table_queue("tbl:renamecol:" + std::to_string(uiFrame_), "data.rename_column",
                        Json::object({{"table", table}, {"column", u.columnTarget}, {"to", u.renameTo}}), {},
                        "Rename column");
        }
        at_track("tbl:renamecol:apply");
        ImGui::EndPopup();
    }

    const bool adding = ImGui::BeginPopup("Add column");
    const bool editing = !adding && ImGui::BeginPopup("Edit column");
    if (adding || editing) {
        ImGui::TextUnformatted(adding ? "New column, as it is written in the file"
                                      : "Settings of the column, as written in the file");
        ImGui::TextDisabled(adding ? "{name, type, min, max, values, assetType, table, of, expr, result, default, "
                                     "required, unique, localized, doc}"
                                   : "Change what you need; the name is changed with Rename column.");
        ImGui::InputTextMultiline("##coljson", &u.columnText, ImVec2(em * 34, em * 9));
        at_track("tbl:column:json");
        if (editing) {
            ImGui::Checkbox("convert the cells that convert without loss", &u.columnConvert);
            ImGui::SetItemTooltip(
                "data.set_column convert: a number to text, an int to a number, text to an enum when listed...");
        }
        if (ImGui::Button(adding ? "Add" : "Apply")) {
            auto parsed = parse_json(u.columnText, "column");
            if (!parsed.ok() || !parsed->is_object()) {
                u.error = std::string(adding ? "Add column" : "Edit column") + ": the text is not a JSON object" +
                          (parsed.ok() ? "." : ": " + parsed.error().to_string());
            } else if (adding) {
                Json args = Json::object({{"table", table}, {"column", *parsed}});
                if (u.columnTarget != "" && m.column_index(u.columnTarget) >= 0) args["after"] = u.columnTarget;
                table_queue("tbl:addcol:" + std::to_string(uiFrame_), "data.add_column", args, {}, "Add column");
            } else {
                const Json before = m.column_json(m.column_index(u.columnTarget));
                Json after = *parsed;
                after.erase("name");
                Json beforeSpec = before;
                if (beforeSpec.is_object()) beforeSpec.erase("name");
                const Json diff = table_column_edit_spec(beforeSpec, after);
                if (!diff.is_object() || diff.empty()) {
                    u.error = "Edit column: nothing changed.";
                } else {
                    table_queue("tbl:editcol:" + std::to_string(uiFrame_), "data.set_column",
                                Json::object({{"table", table},
                                              {"column", u.columnTarget},
                                              {"spec", diff},
                                              {"convert", u.columnConvert}}),
                                {}, "Edit column");
                }
            }
        }
        at_track("tbl:column:apply");
        ImGui::EndPopup();
    }

    if (ImGui::BeginPopup("Remove column")) {
        ImGui::Text("Remove column '%s' and its cell of every row?", u.columnTarget.c_str());
        ImGui::TextDisabled("Ctrl+Z puts it back. A computed column that reads it makes the command refuse.");
        if (ImGui::Button("Remove column")) {
            table_queue("tbl:removecol:" + std::to_string(uiFrame_), "data.remove_column",
                        Json::object({{"table", table}, {"column", u.columnTarget}}));
            ImGui::CloseCurrentPopup();
        }
        at_track("tbl:removecol:confirm");
        ImGui::SameLine();
        if (ImGui::Button("Cancel")) ImGui::CloseCurrentPopup();
        ImGui::EndPopup();
    }
}

// ------------------------------------------------------------------------------------------------------------- side --
void Editor::draw_table_side() {
    TableUi& u = table_;
    TableModel& m = u.model;
    if (u.usedBy.ready()) {
        const auto state = u.usedBy.state();
        if (state->path == u.path) {
            u.usedByLines = state->lines;
            u.usedByOk = state->ok;
            u.usedByFor = state->path;
        }
        u.usedBy = TableUsedByHandle{};
    }
    if (u.problemStamp != u.marksStamp + u.version * 1000003ull) {
        u.problemStamp = u.marksStamp + u.version * 1000003ull;
        u.problemCache = m.problems();
    }
    const std::string problemsLabel = std::format("Problems ({})###problems", u.problemCache.size());
    const std::string usedLabel =
        (u.usedByAsked && !u.usedBy.running() ? std::format("Used by ({})", u.usedByLines.size())
                                              : std::string("Used by")) +
        "###usedby";
    if (!ImGui::BeginTabBar("##tbside")) return;
    if (ImGui::BeginTabItem(problemsLabel.c_str())) {
        if (u.checkNote.size()) ImGui::TextColored(kErrorText, "%s", u.checkNote.c_str());
        if (u.problemCache.empty() && u.checkNote.empty())
            ImGui::TextDisabled("data.check found no problem in this table.");
        ImGui::BeginChild("##problems", ImVec2(0, 0), ImGuiChildFlags_None);
        ImGuiListClipper clip;
        clip.Begin(int(u.problemCache.size()));
        while (clip.Step())
            for (int i = clip.DisplayStart; i < clip.DisplayEnd; ++i) {
                const TableModel::Problem& p = u.problemCache[std::size_t(i)];
                std::string line;
                if (p.row >= 0 && p.row < m.rows()) line += "row '" + m.doc().rows[std::size_t(p.row)].id + "'";
                if (p.column >= 0 && p.column < m.columns())
                    line += (line.empty() ? "" : ", ") + std::string("column '") +
                            m.doc().columns[std::size_t(p.column)].name + "'";
                line += (line.empty() ? "" : ": ") + p.mark.message;
                if (!p.mark.hint.empty()) line += " " + p.mark.hint;
                ImGui::PushID(i);
                ImGui::PushStyleColor(ImGuiCol_Text, p.mark.error ? kErrorText : ImVec4(1.0f, 0.75f, 0.3f, 1.0f));
                if (ImGui::Selectable(line.c_str(), false) && p.row >= 0) {
                    m.select_row(p.row, TablePick::Replace);
                    if (p.column >= 0) m.select_cell(p.row, p.column, false);
                    u.scrollToRow = p.row;
                }
                ImGui::PopStyleColor();
                at_track("tbl:problem:" + std::to_string(i));
                if (p.row >= 0 && m.view_position(p.row) < 0)
                    ImGui::SetItemTooltip("This row is hidden by the filter.");
                ImGui::PopID();
            }
        ImGui::EndChild();
        ImGui::EndTabItem();
    }
    if (ImGui::BeginTabItem(usedLabel.c_str())) {
        if ((!u.usedByAsked || u.usedByFor != u.path) && u.pending.empty() && time_ >= u.usedByHoldUntil)
            table_start_used_by();
        if (ImGui::Button("Refresh")) table_start_used_by();
        at_track("tbl:usedby:refresh");
        ImGui::SetItemTooltip("Scans the project again (the same graph as project.graph {path}).");
        ImGui::SameLine();
        if (u.usedBy.running())
            ImGui::TextDisabled("Scanning the project...");
        else if (!u.usedByOk)
            ImGui::TextDisabled("The project could not be scanned.");
        else if (u.usedByLines.empty())
            ImGui::TextDisabled("No scene, script or table refers to this file.");
        ImGui::BeginChild("##usedby", ImVec2(0, 0), ImGuiChildFlags_None);
        for (const std::string& line : u.usedByLines) ImGui::TextUnformatted(line.c_str());
        ImGui::EndChild();
        ImGui::EndTabItem();
    }
    ImGui::EndTabBar();
}

// ------------------------------------------------------------------------------------------------------------ panel --
void Editor::draw_table_panel() {
    if (ImGuiWindow* anim = ImGui::FindWindowByName("Animation"); anim && anim->DockId != 0)
        ImGui::SetNextWindowDockID(anim->DockId, ImGuiCond_FirstUseEver);
    else if (ImGuiWindow* console = ImGui::FindWindowByName("Console"); console && console->DockId != 0)
        ImGui::SetNextWindowDockID(console->DockId, ImGuiCond_FirstUseEver);
    ImGui::SetNextWindowSize(ImVec2(table_em() * 70, table_em() * 32), ImGuiCond_FirstUseEver);
    // An edit queued in an earlier frame must not run in a later one that the panel was not drawn or could not edit: the state it
    // was asked for is gone.
    if (!ImGui::Begin("Table", &showTable_)) {
        table_.pending.clear();
        ImGui::End();
        return;
    }
    TableUi& u = table_;
    if (!engine_) {
        u.pending.clear();
        ImGui::TextDisabled("Open a project to edit its data tables.");
        ImGui::End();
        return;
    }
    if (play_ != PlayState::Edit) {
        u.pending.clear();
        ImGui::TextDisabled(
            "The game is running. Stop it to edit data tables (the running game reads them as they were loaded).");
        ImGui::End();
        return;
    }
    if (!u.path.empty() && (u.reload || files_due(u.checkedAt, u.seen, 0.5))) table_reload(false);
    if (u.model.loaded() && u.valuesVersion != u.version) table_read_values();
    table_validate_edit_state();
    // Ctrl+A selects every shown row while the panel has the keyboard and no text is being typed.
    if (u.model.loaded() && ImGui::IsWindowFocused(ImGuiFocusedFlags_ChildWindows) && !ImGui::GetIO().WantTextInput &&
        (ImGui::GetIO().KeyCtrl || ImGui::GetIO().KeySuper) && ImGui::IsKeyPressed(ImGuiKey_A, false))
        u.model.select_all_visible();

    draw_table_toolbar();
    if (!u.error.empty()) {
        ImGui::PushStyleColor(ImGuiCol_Text, kErrorText);
        ImGui::TextWrapped("%s", u.error.c_str());
        ImGui::PopStyleColor();
        at_track("tbl:error");
        // What the refusal lists (the cells that still point at the rows, the columns that read the one to remove).
        for (const char* key : {"references", "uses", "cells", "issues"}) {
            if (!u.errorData.is_object() || !u.errorData.contains(key) || !u.errorData[key].is_array()) continue;
            int shown = 0;
            for (const Json& e : u.errorData[key]) {
                if (shown++ >= 6) break;
                ImGui::TextDisabled("  %s", describe_entry(e).c_str());
            }
            if (int(u.errorData[key].size()) > 6)
                ImGui::TextDisabled("  and %d more", int(u.errorData[key].size()) - 6);
        }
        if (!u.forceCommand.empty()) {
            if (ImGui::Button("Do it anyway")) {
                const std::string cmd = u.forceCommand;
                const Json args = u.forceArgs;
                table_queue("tbl:force:" + std::to_string(uiFrame_), cmd, args);
            }
            at_track("tbl:force");
            ImGui::SetItemTooltip("Repeats the command with force: true. What still points at the removed part is then "
                                  "listed by data.check. Ctrl+Z undoes it.");
            ImGui::SameLine();
        }
        if (ImGui::Button("Dismiss")) {
            u.error.clear();
            u.errorData = Json();
            u.forceCommand.clear();
        }
        at_track("tbl:error:dismiss");
    }
    if (u.model.loaded()) {
        const ImGuiStyle& style = ImGui::GetStyle();
        const float side =
            u.showSide ? ImGui::GetTextLineHeightWithSpacing() * 7.0f + ImGui::GetFrameHeightWithSpacing() : 0.0f;
        const float avail = ImGui::GetContentRegionAvail().y;
        float sideH = std::min(side, avail * 0.45f);
        const float gridH =
            std::max(avail - sideH - (sideH > 0 ? style.ItemSpacing.y : 0.0f), ImGui::GetFrameHeight() * 4.0f);
        draw_table_grid(gridH);
        if (u.showSide && sideH > 0) {
            ImGui::BeginChild("##tbside", ImVec2(0, 0), ImGuiChildFlags_None);
            draw_table_side();
            ImGui::EndChild();
        }
        draw_table_popups();
    } else if (!u.path.empty()) {
        ImGui::TextColored(kErrorText, "%s",
                           u.loadError.empty() ? "The table could not be read." : u.loadError.c_str());
        for (const TableIssue& issue : u.model.load_issues()) ImGui::TextWrapped("%s", table_issue_text(issue).c_str());
        ImGui::TextDisabled(
            "Fix the file in a text editor or with the data.* commands; the panel reads it again by itself.");
    } else {
        ImGui::TextWrapped("Pick a table above, or double click a *.table.json in the Project panel.");
    }
    table_run_pending();
    ImGui::End();
}

}  // namespace fa::editor
