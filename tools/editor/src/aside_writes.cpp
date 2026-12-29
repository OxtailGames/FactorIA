// The commands that rewrite a big document (a data table, a Blockout level, a voxel model) on a thread of their own, so
// that the person's press never waits for the file. One runs at a time, in the order pressed; each has its step of Undo
// on the stack from the press, and whatever must see the file (Undo, Play, a command from the console or an agent,
// another project, the window closing) waits for all of them with finish_aside_writes().
#include <utility>

#include "editor_internal.h"
#include "project_scene.h"
#include "project_windows.h"

namespace fa::editor {

void Editor::start_aside() {
    if (asideJob_ || aside_.empty()) return;
    asideJob_ = std::make_unique<FileCommandJob>();
    AsideCommand& c = aside_.front();
    asideJob_->start(projectDir_, c.command, c.args, asideWaits_, c.hooks);
}

TableEditResult Editor::take_aside(FileCommandDone done) {
    asideJob_.reset();
    const AsideCommand c = std::move(aside_.front());
    aside_.pop_front();
    TableEditResult out = c.done(done.result);  // which may put a next one in front
    start_aside();
    wake_in(0.0, "aside");
    return out;
}

void Editor::poll_aside_writes() {
    if (!asideJob_ || !engine_) return;
    if (std::optional<FileCommandDone> done = asideJob_->take()) (void)take_aside(std::move(*done));
}

TableEditResult Editor::run_aside(AsideCommand command) {
    aside_.push_back(std::move(command));
    start_aside();
    // An agent's press runs here and then (FileCommandsHere) and gets its answer.
    TableEditResult out{true, {}, {}};
    while (out.ok && asideJob_ && asideJob_->ready()) out = take_aside(*asideJob_->take());
    return out;
}

bool Editor::finish_aside_writes() {
    if (projectWindows_) projectWindows_->finish_saves();  // a file of a project's editor on its way to the disk
    bool ok = true;
    while (!aside_.empty()) {
        start_aside();
        std::optional<FileCommandDone> done = asideJob_->finish();
        if (!done) break;  // not reached: a job that was started has a result
        ok = take_aside(std::move(*done)).ok && ok;
    }
    // What a stroke or a drag of the project's scene files still has to write is part of the same promise.
    if (projectWindows_) projectWindows_->scene().finish();
    return ok;
}

namespace {
// A level or a voxel model file from this size on is read, rewritten and written in more than the press may take.
constexpr std::int64_t kDocumentAsideBytes = 16 * 1024;
}  // namespace

bool Editor::document_write_aside(const std::string& path, bool big) const {
    if (FileCommandsHere::active() || path.empty()) return false;
    const std::int64_t bytes = fs::file_size(path);
    return bytes >= 0 && (big || bytes > kDocumentAsideBytes);
}

void Editor::finish_document_writes() {
    for (const AsideCommand& c : aside_)
        if (c.command != "data.set") {
            (void)finish_aside_writes();
            return;
        }
}

std::uint64_t Editor::push_pending_step(const char* key) {
    Json step = Json::object();
    step[key] = nullptr;  // first: a special step is told by its first key
    step["pending"] = ++asideSteps_;
    undo_.push_back(std::move(step));
    lastEditKey_.clear();
    lastEditKind_ = UndoEntry::Kind::Special;  // neither a snapshot nor a command edit merges into it
    return asideSteps_;
}

void Editor::settle_pending_step(const char* key, std::uint64_t step, const Json& payload) {
    bool made = false;
    undo_.erase_if([&](UndoEntry& e) {
        if (!e.is_special(key) || e.data.value("pending", std::uint64_t(0)) != step) return false;
        if (payload.is_null()) return true;
        Json filled = Json::object();
        filled[key] = payload;
        e = UndoEntry(std::move(filled));
        made = true;
        return false;
    });
    if (made) redo_.clear();
}

}  // namespace fa::editor
