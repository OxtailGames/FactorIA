// The state of the Table panel (table_panel.cpp, docs/editor/EDITOR_PANELS.md "Table panel"): the open table (table_model.h), the cell
// being edited, the popups and the "Used by" scan. Every edit is a data.* command run by Editor::table_edit(); this struct only
// remembers what the panel needs from one frame to the next. It lives inside the Editor.
#pragma once

#include <atomic>
#include <cstdint>
#include <functional>
#include <map>
#include <memory>
#include <set>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/json.h"
#include "table_model.h"

namespace fa::editor {

// The graph scan behind "Used by" (project.graph's `usedBy` of the open file), on its own thread so the panel never waits for it. The
// thread owns a share of the state; cancel() (another file, another project, the move-assignment that replaces a handle) sets the flag
// build_project_graph checks between files and lets go; only the destructor waits, up to kCloseWaitMs, so a thread does not outlive
// the statics it reads at exit (the same rules as DeleteScanHandle in project_browser_model.h).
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
    // Cancels a scan in flight and waits (up to kCloseWaitMs, and only while its thread is still running) until it has stopped
    // reading files. A table edit calls it first: on Windows a file another thread has open cannot be replaced, so the write
    // would fail while the scan ran. False when the thread was still reading after the wait.
    bool stop();

private:
    std::shared_ptr<TableUsedByScan> state_;
};

// An edit the drawing code asks for. Cells, the column menu, the toolbar and the popups never run a command while they draw: a command reads
// the file again, which replaces the document the rest of the frame still points into. draw_table_panel runs one per frame after
// everything is drawn.
struct TablePending {
    std::string key;      // the undo coalescing key
    std::string command;  // data.set, data.add, ...
    Json args;
    std::function<void()> onOk;  // what to do once the command worked (select the new row, a note, ...)
    std::string closePopup;      // a popup (named at panel level) to close once it worked
    bool closeList = false;      // the list cell's popup
    std::string path;  // the table that was open when the edit was queued: a refusal drops only this table's edits
};

struct TableUi {
    // ---- what the panel shows
    std::string path;  // project path of the *.table.json ("" = none)
    TableModel model;
    bool reload = true;         // read the file again (after an edit, an undo, a file change)
    double checkedAt = -100.0;  // Editor time of the last look at the file on disk
    std::uint64_t seen = 0;
    std::uint64_t version = 0;  // counts the documents read: a new one needs its check and its computed values again
    std::uint64_t valuesVersion = ~std::uint64_t(0);  // the version data.check and data.query were last read for
    std::string loadError;                            // why the file could not be read or parsed ("" when it was)
    std::string checkNote;                            // what data.check or data.query could not do
    std::uint64_t marksStamp = 0;  // counts changes of the marks (data.check, a computed cell read late)
    std::vector<TableModel::Problem>
        problemCache;  // problems() as of problemStamp (the Problems list is not rebuilt per frame)
    std::uint64_t problemStamp = ~std::uint64_t(0);
    bool lazyComputed = false;                   // data.query failed: computed cells are read one by one (data.get)
    std::set<std::pair<int, int>> readComputed;  // the computed cells data.get already answered (row, column)
    // ---- the last refused edit, shown under the toolbar: its message and hint, never silent
    std::string error;
    Json errorData;  // the error's `data`: references, uses, cells, issues
    std::string
        forceCommand;  // a refusal that "Do it anyway" repeats with force: true (data.remove, data.remove_column)
    Json forceArgs;
    std::string note;  // what the last edit did ("Added row 'x'"), shown next to the counts
    Json lastResult;   // the result of the last command table_edit ran
    // ---- the cell being edited (a drag, a text box): committed when it loses the focus
    int editRow = -1, editColumn = -1;
    std::string editRowId,
        editColumnName;  // the row and column the indices above were set for (a reload can shift them)
    Json editValue;
    bool colorPending = false;  // a colour changed and the mouse is still down
    // ---- toolbar and popups
    std::string filterText;
    std::string renameTo;
    std::string newRowId;
    std::string bulkColumn;
    Json bulkValue;
    std::string bulkText;  // a list column's value as JSON text
    bool bulkClear = false;
    bool bulkCells = false;  // apply to the selected cells instead of the selected rows
    std::string csvPath;
    int csvMode = 0;               // 0 = replace, 1 = merge
    std::string columnText;        // the Add / Edit column forms: the column as JSON, as it is written in the file
    std::string columnTarget;      // the column the header menu was opened on
    std::string columnFilterText;  // the header menu's "value" filter of that column
    bool columnConvert = true;     // Edit column: convert the cells that convert without loss
    std::string bulkSeen;          // the column the bulk value was last set up for
    std::string
        popupRequest;  // a popup to open at panel level next frame ("rename", "bulk", "csv", "addcol", "editcol", "renamecol", "removecol")
    std::string rowSearch;
    std::vector<TablePending> pending;  // edits asked for while drawing, run one per frame after the drawing
    std::string closePopup;             // a panel-level popup to close at the start of the next frame
    bool listClose = false;             // the list cell's popup closes at its next frame
    // ---- list cell popup
    int listRow = -1, listColumn = -1;
    std::string listRowId, listColumnName;
    Json listValue;
    // ---- layout and view
    bool showSide = true;  // the Problems / Used by strip under the grid
    int scrollToRow = -1;  // a document row to bring into view
    int sideTab = 0;       // 0 Problems, 1 Used by
    float rowHeight = 0;   // the last frame's row height (the autotest scrolls by it)
    int drawnRows =
        0;  // rows the clipper drew in the last frame (the autotest checks that 20000 rows are not all drawn)
    // ---- caches
    std::map<std::string, std::pair<double, std::vector<std::string>>>
        rowIds;  // table name -> (when read, its row ids)
    // ---- Used by
    TableUsedByHandle usedBy;
    std::vector<std::string> usedByLines;
    std::string usedByFor;  // the file the lines are about
    bool usedByOk = false;
    bool usedByAsked = false;
    double usedByHoldUntil =
        0;  // editor time before which the tab does not scan again: a burst of edits never waits for a scan
};

}  // namespace fa::editor
