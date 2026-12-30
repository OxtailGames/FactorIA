// The non-UI half of the Memory page of Settings (AI > Memory...; docs/editor/EDITOR_ASSISTANT.md, "Memory page"): the project memory
// (fa/ai/memory.h) read and changed through the ai.memory, ai.memory_set, ai.memory_delete and ai.memory_consolidate commands, the
// grouping and the search the window draws, the undo of the window's own edits, and the Tidy dry run that is shown before it is
// applied. The page is in settings_memory_page.cpp; the tests are in tests/ai_memory_tests.cpp.
//
// Every change is a command call made as the user (no CommandCallerScope), so an entry the window saves has the source "user".
// Tidy can ask a text model: that is a network call, so it runs on a worker thread of the model (poll_tidy() takes its answer on the
// UI thread); while it runs nothing else is changed. Reading the file is one small read, done by refresh(), never per frame.
#pragma once

#include "fa/toolui/text.h"
#include <atomic>
#include <cstdint>
#include <filesystem>
#include <mutex>
#include <optional>
#include <string>
#include <string_view>
#include <thread>
#include <vector>

#include "background_job.h"
#include "fa/ai/commands.h"
#include "fa/ai/memory.h"
#include "fa/core/command.h"
#include "fa/core/json.h"

namespace fa::editor {

// The entries of one kind, in the order the window lists them (the newest lastSeen first, as ai.memory returns them).
struct MemoryGroup {
    std::string kind;    // fact | decision | preference
    toolui::Text title;  // "Facts", "Decisions", "Preferences"
    std::vector<ai::MemoryEntry> entries;
};

// The kinds in the order the window shows them, and the title of a group.
const std::vector<std::string>& memory_kinds_in_order();
toolui::Text memory_kind_title(std::string_view kind);
// What a row says about who wrote it: "user", "ai" or "savers" (anything else is shown as it is).
std::string memory_source_label(std::string_view source);
// The entries grouped by kind (an empty group is left out). `query` keeps the entries whose text or id contains it (case-insensitive;
// "" keeps all).
std::vector<MemoryGroup> memory_groups(const std::vector<ai::MemoryEntry>& entries, std::string_view query);
// Seconds since 1970 of a time the memory wrote ("2026-12-09T10:00:00Z"), -1 when the text is not one.
long long memory_epoch_seconds(std::string_view iso);
// "just now", "5 min ago", "3 h ago", "2 days ago", or the date ("2026-10-01") for a month and more. `nowEpoch` is the current time
// (the caller passes it, so a test is not tied to the clock). An unreadable time is shown as it is.
toolui::Text memory_age_label(std::string_view iso, long long nowEpoch);
// "" when `text` can be stored as an entry; else what is wrong (empty or only <private>, longer than the limit), as a short line.
toolui::Text memory_text_problem(std::string_view text);
// True when `text` has a <private> span that will be cut out.
bool memory_has_private(std::string_view text);
// The lines the Tidy preview shows for a result of ai.memory_consolidate: one per merge, drop, link, ignored operation and note.
std::vector<toolui::Text> memory_tidy_lines(const Json& result);

// What the window can take back with Undo: the window's own edits, newest last.
struct MemoryUndoStep {
    enum class Op { Edit, Add, Delete } op = Op::Edit;
    toolui::Text label;      // "edit of mem-3", "adding mem-4", "delete of mem-2"
    ai::MemoryEntry before;  // Edit: the entry as it was; Delete: the entry that was removed
    std::string id;          // Edit/Add: the entry
    // Edit/Add: the entry as the step left it. Undo refuses when the entry is different now (the assistant or another program
    // changed it since), because putting the old text back would overwrite that change.
    ai::MemoryEntry after;
    bool hasAfter = false;
};

// The size and time of the memory file, to tell that it changed (one stat call).
struct MemoryStamp {
    bool exists = false;
    std::uintmax_t size = 0;
    std::filesystem::file_time_type time{};
    std::size_t hash =
        0;  // of the bytes: Windows file times step ~15 ms, so a same-size rewrite can keep size and time
    bool operator==(const MemoryStamp& o) const { return exists == o.exists && size == o.size && time == o.time; }
};

struct MemoryTidyReport {
    bool ok = false;
    bool dryRun = true;
    bool useModel = false;
    Json result;         // ai.memory_consolidate's answer (when ok)
    toolui::Text error;  // message and hint when not ok
    std::string project;
    std::size_t entriesHash =
        0;  // the entries the pass started from: a preview of entries that changed since is out of date
};

class AiMemoryModel {
public:
    // `options` configures the registry the model calls (the project's folder, the AI config for Tidy's model pass, the provider
    // factory a test replaces). `options.cancel` is replaced by the model's own flag.
    AiMemoryModel(std::string projectDir, ai::AiCommandOptions options);
    ~AiMemoryModel();
    AiMemoryModel(const AiMemoryModel&) = delete;
    AiMemoryModel& operator=(const AiMemoryModel&) = delete;

    const std::string& project_dir() const { return projectDir_; }

    // Reads the entries and the recently removed ones. A file that cannot be read leaves both empty and sets error().
    void refresh();
    // The same read on a worker thread, for the page: a large memory.json costs more than a frame (500 entries: about
    // 10 ms in a Debug build). The lists keep what they had until poll_read() takes the answer; asking again while it
    // reads does nothing, and a refresh() meanwhile drops it.
    void refresh_aside();
    bool poll_read();                               // true when an answer arrived and was taken
    bool reading() const { return read_.valid(); }  // asked and not taken yet
    void wait_read();                               // tests: blocks until the answer is there, and takes it
    // Counts the reads: what is made from the entries is made again when it changes.
    std::uint64_t revision() const { return revision_; }
    // The memory file's size or time differs from the last refresh (an agent wrote it, or Tidy ran): one stat call.
    bool changed_on_disk() const;
    const std::vector<ai::MemoryEntry>& entries() const { return entries_; }
    const std::vector<ai::MemoryDeleted>& removed() const { return removed_; }
    const ai::MemoryEntry* find(std::string_view id) const;
    // The text of the last failure (message and hint), "" after a success; and the last success's note.
    // The file exists but could not be read (not JSON, a wrong shape): the lists are empty because of that, not because nothing is kept.
    bool unreadable() const { return !readError_.empty(); }
    const toolui::Text& error() const { return readError_.empty() ? error_ : readError_; }
    const toolui::Text& notice() const { return notice_; }
    void clear_messages() {
        error_ = {};
        notice_ = {};
    }

    // The changes. Each returns whether it worked (error() says why not) and reads the file again. Add and edit store the text with the
    // source "user". `kind` is fact, decision or preference.
    bool add(std::string_view kind, std::string_view text);
    bool edit(std::string_view id, std::string_view kind, std::string_view text);
    bool remove(std::string_view id);
    bool restore(std::string_view id);
    // Undo of the window's own changes: an edit puts the old kind, text and source back, an add deletes the entry, a delete restores it.
    bool can_undo() const { return !undo_.empty(); }
    const toolui::Text& undo_label() const;
    bool undo();

    // Tidy. The command must exist in this build (tidy_available()). preview = a dry run (nothing is written); apply = the real pass.
    // Both run on a worker thread: poll_tidy() returns true on the frame the answer arrives. After an apply the entries are read again.
    bool tidy_available() const;
    bool start_tidy(bool dryRun, bool useModel);
    bool tidy_running() const { return tidyRunning_.load(); }
    bool poll_tidy();
    const std::optional<MemoryTidyReport>& tidy_report() const { return report_; }
    std::uint64_t report_serial() const { return reportSerial_; }  // a new report, another number
    void dismiss_tidy() {
        report_.reset();
        previewStale_ = false;
    }
    // A Tidy preview whose entries changed after it was made (an agent wrote them, or a change from this window; a finished run that only counts itself in the file does not count): its Apply would
    // not do what the preview says, so the window offers a new Tidy instead. Set by refresh(), which the window runs when the file's
    // stamp changes.
    bool tidy_preview_stale() const { return previewStale_; }
    void wait_tidy();  // tests: blocks until the worker is done

    // Counts how many entries link to `id`.
    std::size_t linked_from(std::string_view id) const;

private:
    struct Read {
        MemoryStamp stamp;  // of the file before it was read: a change while reading is seen afterwards
        std::vector<ai::MemoryEntry> entries;
        std::vector<ai::MemoryDeleted> removed;
        toolui::Text error;
    };
    static Read read_memory(const std::string& projectDir);
    void take(Read read);
    static MemoryStamp stamp_of_file(const std::string& projectDir, bool withHash);
    CommandResult call(const std::string& name, const Json& args);
    bool fail(const CommandResult& r, const toolui::Text& what);
    std::size_t entries_hash() const;  // of the entries read, not of the file's counters
    void drop_preview();  // a change made in the window: the dry run on screen no longer describes the file
    void record_after(MemoryUndoStep& step) const;

    std::string projectDir_;
    CommandRegistry registry_;
    std::atomic<bool> cancel_{false};
    std::uint64_t revision_ = 0;
    std::vector<ai::MemoryEntry> entries_;
    std::vector<ai::MemoryDeleted> removed_;
    toolui::Text error_, readError_, notice_;
    std::vector<MemoryUndoStep> undo_;

    MemoryStamp stamp_;
    bool previewStale_ = false;
    BackgroundJob<Read> read_;

    std::thread tidyThread_;
    std::atomic<bool> tidyRunning_{false};
    std::mutex tidyMu_;
    std::optional<MemoryTidyReport> tidyDone_;  // the worker's answer, taken by poll_tidy
    std::optional<MemoryTidyReport> report_;
    std::uint64_t reportSerial_ = 0;
};

}  // namespace fa::editor
