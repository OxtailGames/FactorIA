// The editor's side of the Table panel (table_panel.cpp, docs/editor/EDITOR_PANELS.md "Table panel"): which table is
// shown, its reading (aside when it is big), the data.* commands and undo entries of an edit, and the "Used by" scan.
// Nothing here writes the file itself: every edit is a data.* command, the path the Console and the AI use, whose `undo`
// (the arguments of data.restore) is a step of the editor's stack ({"$table": ...}).
#include <algorithm>
#include <chrono>
#include <thread>

#include "editor_internal.h"
#include "fa/authoring/table_check.h"
#include "fa/core/fs.h"
#include "fa/core/i18n.h"
#include "fa/core/strings.h"
#include "fa/platform/app.h"
#include "fa/tooling/project_graph.h"
#include "inspector_model.h"
#include "project_browser_model.h"
#include "table_panel.h"

namespace fa::editor {

using toolui::operator""_k;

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

// ----------------------------------------------------------------------------------------------------------- reading --

namespace {

// Tables of more bytes than this are read away from the main thread (check_table_project reads every table of the
// project for the `row` cells, so all of them count).
constexpr std::int64_t kReadAsideBytes = 128 * 1024;
constexpr std::int64_t kWriteAsideBytes = 32 * 1024;  // (Editor::table_write_aside)
// A table of more rows than this is sorted and filtered away from the main thread.
constexpr int kOrderAsideRows = 2000;

std::string normal_path(std::string p) {
    std::replace(p.begin(), p.end(), '\\', '/');
    while (p.starts_with("./")) p.erase(0, 2);
    return p;
}

std::string fingerprint_of(const std::string& path) {
    return std::to_string(fs::modified_time(path)) + ":" + std::to_string(fs::file_size(path));
}

// What data.check says about the file, as that command answers it.
Json check_table(const std::string& path, const std::optional<TableLocalization>& languages) {
    const TableProjectCheck r = check_table_project({path}, languages ? &*languages : nullptr);
    Json errors = Json::array(), warnings = Json::array();
    for (const TableProjectIssue& i : r.issues)
        (i.error ? errors : warnings)
            .push_back(Json::object({{"file", i.file},
                                     {"pointer", i.pointer},
                                     {"row", i.row},
                                     {"column", i.column},
                                     {"code", i.code},
                                     {"message", i.message},
                                     {"hint", i.hint}}));
    return Json::object({{"errors", std::move(errors)}, {"warnings", std::move(warnings)}});
}

// The values of the computed columns, cell by cell: one that fails shows its error and the others their value.
void compute_cells(TableModel& model, const std::atomic<bool>& cancel) {
    bool any = false;
    for (int c = 0; c < model.columns(); ++c) any = any || model.is_computed(c);
    if (!any) return;
    TableSet others;  // for `a.b` names: what another table holds
    for (const std::string& file : list_table_files()) {
        if (cancel.load()) return;
        if (TableFile read = read_table_file(file); read.doc) others.tables.push_back(std::move(read.doc));
    }
    const TableDoc& doc = model.doc();
    TableComputed values(std::size_t(model.columns()));
    struct Failed {
        int row, column;
        std::string message;
    };
    std::vector<Failed> failed;
    for (int c = 0; c < model.columns(); ++c) {
        if (!model.is_computed(c)) continue;
        std::vector<Json>& column = values[std::size_t(c)];
        column.resize(doc.rows.size());
        for (std::size_t r = 0; r < doc.rows.size(); ++r) {
            if (cancel.load()) return;
            auto value = table_cell(doc, doc.rows[r], doc.columns[std::size_t(c)].name, others);
            if (value.ok())
                column[r] = std::move(*value);
            else
                failed.push_back({int(r), c, value.error().message});
        }
    }
    model.adopt_computed(std::move(values));
    for (Failed& f : failed)
        model.add_cell_error(f.row, f.column, std::move(f.message), "Fix the expression of the column.");
}

// One reading of `path`: the document, its computed values, its marks and the rows shown with this sort and filter.
// Reads files only, so it runs on a worker too.
TableRead read_table(const std::string& path, const std::optional<TableLocalization>& languages,
                     const std::vector<TableSortKey>& sort, const TableFilter& filter,
                     const std::atomic<bool>& cancel) {
    TableRead out;
    out.path = path;
    out.model = std::make_shared<TableModel>();
    TableModel& model = *out.model;
    model.set_fingerprint(fingerprint_of(path));
    auto text = fs::read_text(path);
    if (!text.ok()) {
        out.error = text.error().to_string();
        return out;
    }
    const std::string fingerprint = model.fingerprint();
    const auto loaded = model.load_text(*text, path);
    model.set_fingerprint(fingerprint);
    if (!loaded.ok()) {
        out.error = loaded.error().to_string();
        return out;
    }
    compute_cells(model, cancel);
    if (cancel.load()) return out;
    model.set_checks(check_table(path, languages));
    model.set_sort(sort);
    model.set_filter(filter);
    (void)model.view();
    return out;
}

bool same_filter(const TableFilter& a, const TableFilter& b) {
    return a.text == b.text && a.columns == b.columns && a.problemsOnly == b.problemsOnly;
}

}  // namespace

TableUi::TableUi() : panel(std::make_unique<TablePanel>()) {}
TableUi::~TableUi() = default;
TableUi& TableUi::operator=(TableUi&&) noexcept = default;

// ------------------------------------------------------------------------------------------------------- which file --

bool Editor::open_table_document(const std::string& rel) {
    if (!engine_) return false;
    table_switch(rel);
    table_reload(true);
    showTable_ = true;
    open_panel("table");
    TableUi& u = table_;
    // with writes on their way to disk it is read after the last one
    if (u.loading.running() || u.loading.ready() || (!u.model && u.pendingWrites > 0)) {
        u.notifyUnread = true;
        return true;
    }
    if (u.model && u.model->loaded()) return true;
    notify(toolui::Text("editor.table.say.cannotOpenInTheTable"_k, Json{{"rel", rel}, {"loadError", u.loadError}}), 2);
    return false;
}

// The model, the popups and the Used by scan belong to the file.
void Editor::table_switch(const std::string& rel) {
    TableUi& u = table_;
    u.loading.cancel();
    u.viewing.cancel();
    u.usedBy.cancel();
    u.usedByAsked = false;
    u.usedByLines.clear();
    ++u.usedByRevision;
    u.path = normal_path(rel);
    u.model.reset();
    u.previous.reset();
    ++u.generation;
    u.loadError.clear();
    u.notifyUnread = false;
    u.rowIds.clear();
    u.reload = true;
    u.panel->opened();
    wake_in(0.0, "table");
}

void Editor::table_reload(bool force) {
    TableUi& u = table_;
    if (u.pendingWrites > 0) {  // read once the last write has ended
        u.reload = true;
        return;
    }
    u.reload = false;
    u.checkedAt = time_;
    if (u.path.empty() || !engine_) return;
    // The file is read again only when it changed on disk.
    if (!force && u.model && !u.model->changed_on_disk(fingerprint_of(u.path))) return;
    std::optional<TableLocalization> languages;
    if (const I18n* i18n = engine_->i18n(); i18n && i18n->enabled())
        languages = TableLocalization{i18n->default_language(), i18n->languages()};
    std::vector<TableSortKey> sort;
    TableFilter filter;
    if (u.model) sort = u.model->sort(), filter = u.model->filter();
    std::int64_t bytes = fs::file_size(u.path);
    for (const std::string& f : u.files) {
        if (bytes > kReadAsideBytes) break;
        if (f != u.path) bytes += std::max<std::int64_t>(fs::file_size(f), 0);
    }
    u.loading.cancel();  // a newer read takes its place
    u.viewing.cancel();
    if (bytes > kReadAsideBytes) {
        u.loading.start("table", [path = u.path, languages, sort, filter](const std::atomic<bool>& cancel) {
            return read_table(path, languages, sort, filter, cancel);
        });
        return;
    }
    const std::atomic<bool> never{false};
    table_take(read_table(u.path, languages, sort, filter, never));
}

void Editor::table_take(TableRead read) {
    TableUi& u = table_;
    if (read.path != u.path || !read.model) return;
    u.previous = std::move(u.model);
    u.model = std::move(read.model);
    ++u.generation;
    u.loadError = std::move(read.error);
    u.rowIds.clear();       // the ids a `row` cell offers come from files that may have changed
    u.usedByAsked = false;  // the tab scans the project again the next time it is shown
    TableModel& m = *u.model;
    if (m.loaded()) {
        m.set_deferred(m.rows() > kOrderAsideRows);
        // What changed while it was being read.
        if (u.previous && u.previous->loaded()) {
            if (u.previous->sort() != m.sort()) m.set_sort(u.previous->sort());
            if (!same_filter(u.previous->filter(), m.filter())) m.set_filter(u.previous->filter());
        }
    }
    if (u.notifyUnread && !u.loadError.empty())
        notify(toolui::Text("editor.table.say.cannotOpenInTheTable2"_k,
                            Json{{"path", u.path}, {"loadError", u.loadError}}),
               2);
    u.notifyUnread = false;
    wake_in(0.0, "table");
}

// The rows of a big table are put in order by a worker; what it answers is taken only if it is still what is asked.
void Editor::table_order() {
    TableUi& u = table_;
    if (u.viewing.ready()) {
        std::vector<int> rows = u.viewing.take();
        if (u.model && u.viewGeneration == u.generation && u.viewSort == u.model->sort() &&
            same_filter(u.viewFilter, u.model->filter()))
            u.model->adopt_view(std::move(rows));
        wake_in(0.0, "table");
    }
    if (!u.model || !u.model->loaded() || !u.model->deferred() || !u.model->view_stale() || u.viewing.running()) return;
    u.viewGeneration = u.generation;
    u.viewSort = u.model->sort();
    u.viewFilter = u.model->filter();
    u.viewing.start("table", [input = u.model->view_input()](const std::atomic<bool>& cancel) {
        return table_view(input, &cancel);
    });
}

const std::vector<std::string>& Editor::table_row_ids(const std::string& table) {
    auto& entry = table_.rowIds[table];
    if (entry.first <= 0.0 || time_ - entry.first > 2.0) {
        entry.first = std::max(time_, 0.001);
        entry.second.clear();
        if (engine_ && engine_->commands().has("data.list")) {
            const CommandResult r = engine_->commands().call("data.list", Json::object({{"table", table}}));
            if (r.ok && r.result.is_object() && r.result.contains("ids") && r.result["ids"].is_array())
                for (const Json& id : r.result["ids"])
                    if (id.is_string()) entry.second.push_back(id.get<std::string>());
        }
    }
    return entry.second;
}

void Editor::table_scan_used_by(bool again) {
    TableUi& u = table_;
    if (!again && u.usedByAsked) return;
    if (!again && time_ < u.usedByHoldUntil) {  // Refresh is an explicit request: it scans at once
        wake_in(u.usedByHoldUntil - time_, "table");
        return;
    }
    if (projectDir_.empty() || u.path.empty() || u.pendingWrites > 0) return;
    u.usedByAsked = true;
    u.usedByLines.clear();
    u.usedByOk = false;
    ++u.usedByRevision;
    u.usedBy.start(projectDir_, u.path);
}

// ----------------------------------------------------------------------------------------------------------- edits --

// A data.set reads every table of the project and writes one of them whole: from this size the person's edit runs on a
// thread.
bool Editor::table_write_aside(const std::string& command) const {
    if (command != "data.set") return false;
    if (!aside_.empty()) return true;  // one behind the other
    std::int64_t bytes = 0;
    for (const std::string& f : table_.files) bytes += std::max<std::int64_t>(fs::file_size(f), 0);
    if (std::find(table_.files.begin(), table_.files.end(), table_.path) == table_.files.end())
        bytes += std::max<std::int64_t>(fs::file_size(table_.path), 0);
    return bytes > kWriteAsideBytes;
}

// The next call of an edit that is written on a thread; its step of Undo gets the file once the last one has ended.
TableEditResult Editor::table_write(const std::shared_ptr<TableWrite>& write, bool first) {
    table_.loading.cancel();  // a read holds a file open, and Windows does not replace an open file
    table_.viewing.cancel();
    table_.usedByHoldUntil = time_ + 0.5;
    AsideCommand c{"data.set",
                   write->calls.front(),
                   [this, write](const CommandResult& r) { return table_written(write, r); },
                   {}};
    if (first) return run_aside(std::move(c));
    aside_.push_front(std::move(c));
    return {true, {}, {}};
}

TableEditResult Editor::table_written(const std::shared_ptr<TableWrite>& write, const CommandResult& r) {
    TableUi& u = table_;
    TableWrite& w = *write;
    TableEditResult out{true, {}, {}};
    if (r.ok) {
        if (w.undo.is_null() && r.result.is_object() && r.result.contains("undo") && r.result["undo"].contains("args"))
            w.undo = r.result["undo"]["args"];
        w.calls.pop_front();
        if (!w.calls.empty()) return table_write(write, false);
    } else {
        out.ok = false;
        out.error = "data.set: " + command_error_text(r.error);
        if (r.error.is_object() && r.error.contains("data")) out.data = r.error["data"];
        // All or none: what the calls before it wrote goes back.
        if (engine_ && !w.undo.is_null()) (void)engine_->commands().call("data.restore", w.undo);
        w.undo = nullptr;
    }
    settle_pending_step("$table", w.step, w.undo);
    if (engine_) engine_->invalidate_data_tables();
    if (!out.ok) {
        notify(toolui::Text("editor.table.say.wasNotChanged"_k, Json{{"path", w.path}, {"error", out.error}}), 2);
        if (w.path == u.path) u.panel->show_error(out.error, out.data);
    }
    if (--u.pendingWrites == 0) table_reload(true);
    wake_in(0.0, "table");
    return out;
}

TableEditResult Editor::table_edit(const std::string& key, const std::string& command, const Json& args) {
    TableEditResult out;
    auto fail = [&](std::string message) {
        out.ok = false;
        out.error = std::move(message);
        wake_in(0.0, "table");
        return out;
    };
    if (!engine_) return fail("No project is open.");
    if (play_ != PlayState::Edit) return fail("Stop the game to edit data tables.");
    if (!engine_->commands().has(command))
        return fail(command + " is not available in this build of the engine, so this edit cannot be made here.");
    if (!stop_used_by_scan())
        return fail("The Used by scan is still reading the project's files, so the edit was not written. Try it again "
                    "in a moment.");
    // data.set takes so many cells in one call: a bigger paste is several, and one step of Undo.
    std::vector<Json> calls;
    constexpr std::size_t kCells = std::size_t(TableModel::kMaxBulkCells);
    if (command == "data.set" && args.contains("cells") && args["cells"].size() > kCells) {
        const Json& cells = args["cells"];
        for (std::size_t from = 0; from < cells.size(); from += kCells) {
            Json part = Json::array();
            for (std::size_t i = from; i < std::min(cells.size(), from + kCells); ++i) part.push_back(cells[i]);
            calls.push_back(Json::object({{"table", args["table"]}, {"cells", std::move(part)}}));
        }
    }
    const bool aside = table_write_aside(command);
    // What was pressed before goes first. An agent's press runs here and then (FileCommandsHere) and gets its answer.
    if (!aside || FileCommandsHere::active()) (void)finish_aside_writes();
    if (aside) {
        auto write = std::make_shared<TableWrite>();
        write->path = table_.path;
        if (calls.empty()) write->calls.push_back(args);
        for (Json& call : calls) write->calls.push_back(std::move(call));
        write->step = push_pending_step("$table");
        ++table_.pendingWrites;
        const TableEditResult done = table_write(write, true);
        wake_in(0.0, "table");
        return done;
    }
    Json undoArgs;
    for (std::size_t i = 0; i < std::max<std::size_t>(calls.size(), 1); ++i) {
        const CommandResult r = engine_->commands().call(command, calls.empty() ? args : calls[i]);
        if (!r.ok) {
            const std::string text = command + ": " + command_error_text(r.error);
            if (r.error.is_object() && r.error.contains("data")) out.data = r.error["data"];
            // All or none: what the calls before it wrote goes back.
            if (!undoArgs.is_null()) {
                (void)engine_->commands().call("data.restore", undoArgs);
                table_reload(true);
            }
            return fail(text);
        }
        // The first call's undo holds the file as it was before the whole edit.
        if (undoArgs.is_null() && r.result.is_object() && r.result.contains("undo") &&
            r.result["undo"].contains("args"))
            undoArgs = r.result["undo"]["args"];
    }
    if (!undoArgs.is_null()) {
        const bool coalesce = edit_coalesces(key, lastEditKey_, time_, lastEditTime_) && !undo_.empty() &&
                              undo_.back().is_special("$table");
        if (!coalesce) {
            undo_.push_back(Json::object({{"$table", undoArgs}}));
            redo_.clear();
        }
        lastEditKey_ = key;
        lastEditTime_ = time_;
        lastEditKind_ = UndoEntry::Kind::Special;  // neither a snapshot nor a command edit merges into it
    }
    table_reload(true);
    if (command == "data.export_csv") project_files_changed();  // a new file in the project
    out.ok = true;
    wake_in(0.0, "table");
    return out;
}

// The Used by scan reads the project's files from its own thread; a write that replaces one of them while it is open
// fails on Windows. So an edit first ends the scan; the tab asks for a new one once the table is read again. False when
// the scan was still reading after the wait: the edit is refused then, never written under an open file. The tab scans
// again only 0.5 s after the last edit, so a burst of edits does not wait for a scan each time.
bool Editor::stop_used_by_scan() {
    TableUi& u = table_;
    u.usedByHoldUntil = time_ + 0.5;
    if (!u.usedBy.running()) return true;
    u.usedByAsked = false;
    wake_in(0.5, "table");
    return u.usedBy.stop();
}

void Editor::table_apply_undo(const Json& entry, bool forward) {
    const Json& args = entry["$table"];
    if (!stop_used_by_scan()) {
        notify(toolui::Text("editor.table.say.couldNotTheTableEdit"_k,
                            Json{{"forward", std::string(forward ? "redo" : "undo")}}),
               2);
        return;
    }
    const CommandResult r = engine_->commands().call("data.restore", args);
    if (!r.ok) {
        notify(toolui::Text(
                   "editor.table.say.couldNotTheTableEdit2"_k,
                   Json{{"forward", std::string(forward ? "redo" : "undo")}, {"error", command_error_text(r.error)}}),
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
    table_.panel->give_up();
    table_reload(true);
    project_files_changed();
}

// ------------------------------------------------------------------------------------------------------------ panel --

TableHost Editor::table_host() {
    TableUi& u = table_;
    TableHost host;
    host.model = u.model;
    host.generation = u.generation;
    host.path = u.path;
    host.hasProject = engine_ != nullptr;
    host.canEdit = play_ == PlayState::Edit;
    host.reading = u.loading.running() || u.loading.ready() || (!u.model && u.pendingWrites > 0);
    host.loadError = u.loadError;
    // Marks and computed values come with the model: nothing changes them in between.
    host.marksRevision = u.generation;
    host.files = &u.files;
    host.filesRevision = u.filesRevision;
    using Scan = TableHost::Scan;
    host.scan = !u.usedByAsked                           ? Scan::NotAsked
                : u.usedBy.running() || u.usedBy.ready() ? Scan::Running
                : u.usedByOk                             ? Scan::Done
                                                         : Scan::Failed;
    host.usedBy = &u.usedByLines;
    host.usedByRevision = u.usedByRevision;
    host.open = [this](const std::string& rel) { open_table_document(rel); };
    host.edit = [this](const std::string& key, const std::string& command, const Json& args) {
        return table_edit(key, command, args);
    };
    host.hasCommand = [this](const std::string& command) { return engine_ && engine_->commands().has(command); };
    host.assets = [this](const std::string& type, bool looked, std::uint64_t& revision) {
        return table_.assets.read(type, projBrowser_, looked, revision);
    };
    host.rowIds = [this](const std::string& table) -> const std::vector<std::string>& { return table_row_ids(table); };
    host.scanUsedBy = [this](bool again) { table_scan_used_by(again); };
    host.pickCsv = [this] {
        const std::string picked = pick_file("Pick a CSV file", projectDir_, "CSV", {"csv"});
        if (picked.empty()) return std::string();
        std::string p = normal_path(picked);
        const std::string root = normal_path(projectDir_) + "/";
        if (p.starts_with(root)) p.erase(0, root.size());
        return p;
    };
    host.dropper = color_dropper();
    return host;
}

void Editor::declare_table_panel() {
    TableUi& u = table_;
    toolui::Ui& ui = shell_->ui();
    if (engine_) {
        if (!projBrowser_.scanned || projBrowser_.stale) projBrowser_.wanted = true;
        if (u.filesRevision != projBrowser_.revision + 1) {
            u.filesRevision = projBrowser_.revision + 1;
            u.files.clear();
            for (const BrowserFile& f : projBrowser_.listing.files)
                if (to_lower(f.path).ends_with(kTableSuffix)) u.files.push_back(f.path);
            std::sort(u.files.begin(), u.files.end());
        }
    }
    if (shell_->take_keys("table") && !ui.focus().starts_with(ui.child_id(""))) u.panel->focus_grid();
    u.panel->declare(ui, table_host());
    table_order();  // a sort or a filter of this build
}

// Once a frame, whether or not the panel is in front.
void Editor::update_table_panel() {
    TableUi& u = table_;
    if (!showTable_ || !shell_ || !engine_) return;
    // A big table that was replaced is freed aside, once the panel holds the new one.
    if (u.previous && u.previous.use_count() == 1) {
        if (u.previous->rows() > kOrderAsideRows) std::thread([old = std::move(u.previous)] {}).detach();
        u.previous.reset();
    }
    if (u.loading.ready()) table_take(u.loading.take());
    if (u.usedBy.ready()) {
        const std::shared_ptr<TableUsedByScan> scan = u.usedBy.state();
        u.usedByLines = scan->lines;
        u.usedByOk = scan->ok;
        ++u.usedByRevision;
        u.usedBy.cancel();
        wake_in(0.0, "table");
    }
    if (!shell_->shown("table")) return;  // behind another tab: the file is not watched
    if (u.reload || (!u.loading.running() && files_due(u.checkedAt, u.seen, 0.5))) table_reload();
    table_order();
}

void Editor::track_table() {
    if (!at_recording() || !shell_ || !showTable_ || shell_->stage()) return;
    toolui::Ui& ui = shell_->ui();
    const TablePanel& panel = *table_.panel;
    for (const auto& [name, node] : panel.nodes())
        if (ui.find(node)) at_track_node(name, node);
    for (const auto& [prefix, list] : panel.lists()) {
        const toolui::Node* rows = ui.find(list + "/rows");
        if (!rows) continue;
        std::vector<std::pair<std::string, std::string>> found;
        for (toolui::NodeIndex i = rows->firstChild; i != toolui::kNoNode; i = ui.nodes()[i].nextSibling) {
            const std::string_view id = ui.nodes()[i].id;
            const std::size_t at = id.rfind("/o:");
            if (at != std::string_view::npos) found.emplace_back(prefix + std::string(id.substr(at + 3)), id);
        }
        for (const auto& [name, node] : found) at_track_node(name, node);
    }
    at_track_menu(panel.menu());

    // The cells and headers in sight: "tbl:cell:<row>:<column>", "tbl:id:<row>", "tbl:head:<column>".
    const TableModel* m = table_.model.get();
    if (!m || !m->loaded() || panel.grid_id().empty()) return;
    const std::string rows = panel.grid_id() + "/view/rows/", heads = panel.grid_id() + "/header/";
    const std::string scrolled = "~scroll/";
    const std::string idColumn = m->doc().columns[0].name;
    std::vector<std::pair<std::string, std::string>> cells;
    for (const toolui::Node& n : ui.nodes()) {
        const std::string_view id = n.id;
        if (id.starts_with(rows)) {
            std::string_view rest = id.substr(rows.size());
            const std::size_t slash = rest.find('/');
            if (slash == std::string_view::npos) continue;
            const std::string row(rest.substr(0, slash));
            std::string_view column = rest.substr(slash + 1);
            if (column.starts_with(scrolled)) column.remove_prefix(scrolled.size());
            if (column.empty() || column.find('/') != std::string_view::npos || m->column_index(column) < 0) continue;
            cells.emplace_back("tbl:cell:" + row + ":" + std::string(column), id);
            if (column == idColumn) cells.emplace_back("tbl:id:" + row, id);
        } else if (id.starts_with(heads)) {
            std::string_view column = id.substr(heads.size());
            if (column.starts_with(scrolled)) column.remove_prefix(scrolled.size());
            if (column.find('/') == std::string_view::npos && m->column_index(column) >= 0)
                cells.emplace_back("tbl:head:" + std::string(column), id);
        }
    }
    for (const auto& [name, node] : cells) at_track_node(name, node);
}

}  // namespace fa::editor
