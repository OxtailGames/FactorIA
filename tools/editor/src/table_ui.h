// What the editor keeps for the Table panel: the open table (table_model.h), the widgets' state (table_panel.h), the work
// that reads and orders a big table aside, and the "Used by" scan. It lives inside the Editor; table_editor.cpp fills and
// uses it.
#pragma once

#include <atomic>
#include <cstdint>
#include <deque>
#include <map>
#include <memory>
#include <string>
#include <utility>
#include <vector>

#include "background_job.h"
#include "inspector_drawers.h"
#include "table_model.h"
#include "table_panel.h"

namespace fa::editor {

// The graph scan behind "Used by" (project.graph's `usedBy` of the open file), on its own thread so the panel never waits
// for it. The thread owns a share of the state; cancel() (another file, another project, the move-assignment that replaces
// a handle) sets the flag build_project_graph checks between files and lets go; only the destructor waits, up to
// kCloseWaitMs, so a thread does not outlive the statics it reads at exit (the same rules as DeleteScanHandle in
// project_browser_model.h).
struct TableUsedByScan {
    std::atomic<bool> cancel{false};
    std::atomic<bool> done{false};  // `ok` and `lines` are complete (written before this is set)
    bool ok = false;
    std::string path;
    std::vector<std::string>
        lines;  // one per reference: "scenes/main.scene.json /entities/0/components/Foo/table (data)"
};
class TableUsedByHandle {
public:
    TableUsedByHandle() = default;
    TableUsedByHandle(const TableUsedByHandle&) = delete;
    TableUsedByHandle& operator=(const TableUsedByHandle&) = delete;
    TableUsedByHandle(TableUsedByHandle&& o) noexcept : state_(std::move(o.state_)) {}
    TableUsedByHandle& operator=(TableUsedByHandle&& o) noexcept {
        if (this != &o) {
            cancel();
            state_ = std::move(o.state_);
        }
        return *this;
    }
    ~TableUsedByHandle();
    static constexpr int kCloseWaitMs = 300;
    void start(const std::string& projectDir, const std::string& path);  // cancels a scan in flight
    bool running() const { return state_ && !state_->done.load(); }
    bool ready() const { return state_ && state_->done.load(); }
    std::shared_ptr<TableUsedByScan> state() const { return state_; }
    void cancel();
    // Cancels a scan in flight and waits (up to kCloseWaitMs, and only while its thread is still running) until it has
    // stopped reading files. A table edit calls it first: on Windows a file another thread has open cannot be replaced, so
    // the write would fail while the scan ran. False when the thread was still reading after the wait.
    bool stop();

private:
    std::shared_ptr<TableUsedByScan> state_;
};

// One reading of a table file: the model with its marks, computed values and shown rows.
struct TableRead {
    std::string path;
    std::shared_ptr<TableModel> model;
    std::string error;  // why the file could not be read or parsed ("" when it was)
};

// A data.set of a big table that is written on a thread (Editor::table_edit, aside_writes.cpp).
struct TableWrite {
    std::uint64_t step = 0;  // its pending step of Undo
    std::string path;        // project path of the table
    std::deque<Json> calls;  // data.set arguments still to run (a big paste is several)
    Json undo;               // data.restore arguments of the first call that ran: the file before the whole edit
};

struct TableUi {
    TableUi();  // table_editor.cpp, where the panel is a complete type
    ~TableUi();
    TableUi& operator=(TableUi&&) noexcept;

    std::string path;  // project path of the *.table.json ("" = none)
    std::shared_ptr<TableModel> model;
    std::shared_ptr<TableModel> previous;  // replaced, until the panel let go of it
    std::uint64_t generation = 1;          // another number for another `model`
    std::unique_ptr<TablePanel> panel;

    bool reload = true;         // look at the file again (it was opened, edited or undone)
    bool notifyUnread = false;  // opened by hand: a toast when the file turns out not to read
    double checkedAt = -100.0;  // Editor::time_ of the last look at the file on disk
    std::uint64_t seen = 0;
    std::string loadError;

    // A big table is read and ordered aside; what is on screen stays until it arrives.
    BackgroundJob<TableRead> loading;
    BackgroundJob<std::vector<int>> viewing;
    std::uint64_t viewGeneration = 0;  // what `viewing` orders, for what
    std::vector<TableSortKey> viewSort;
    TableFilter viewFilter;

    // The tables of the project, for the File list: copied when the Files panel's listing is another.
    std::vector<std::string> files;
    std::uint64_t filesRevision = 0;  // ProjectBrowser::revision they were copied at, plus one; 0: never
    AssetChoices assets;              // the files an asset cell takes
    std::map<std::string, std::pair<double, std::vector<std::string>>>
        rowIds;  // table name -> (when read, its row ids)

    TableUsedByHandle usedBy;
    std::vector<std::string> usedByLines;
    std::uint64_t usedByRevision = 1;
    bool usedByOk = false;
    bool usedByAsked = false;
    double usedByHoldUntil = 0;  // Editor::time_ before which no scan starts: a burst of edits never waits for one

    int pendingWrites = 0;  // edits on their way to disk: the file is read again after the last one
};

}  // namespace fa::editor
