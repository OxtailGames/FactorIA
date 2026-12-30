#include "quick_field.h"

#include <algorithm>
#include <atomic>
#include <mutex>
#include <thread>
#include <utility>

#include "fa/core/file_watch.h"
#include "fa/core/fs.h"
#include "fa/toolui/widgets/menus.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::SearchEntry;
using toolui::operator""_k;

namespace {

constexpr std::size_t kChangesPerFrame = 500;  // of the file watcher
constexpr std::size_t kShownQueryBytes = 200;  // of the text in the last row

}  // namespace

struct QuickField::Data {
    QuickSearch search;
    std::vector<SearchEntry> entries;
    std::uint64_t entriesOf = 0;  // search.revision() they were made of
    std::string entriesQuery;
    std::uint64_t revision = 1;  // of `entries`

    std::atomic<bool> cancel{false}, ready{false}, active{false};
    std::mutex mutex;
    QuickFiles walked;
    bool filesIn = false;
    std::vector<FileChange> changes;
    std::size_t applied = 0;
    std::thread walker;
    std::unique_ptr<FileWatcher> watch;  // last: it stops before what its wake reads goes

    ~Data() {
        watch.reset();
        cancel = true;
        if (walker.joinable()) walker.join();
    }
};

QuickField::QuickField() = default;
QuickField::~QuickField() = default;

const QuickSearch* QuickField::search() const { return data_ ? &data_->search : nullptr; }

void QuickField::finish_walk() {
    if (data_ && data_->walker.joinable()) data_->walker.join();
}

void QuickField::leave(toolui::Ui& ui) {
    ++reset_;
    wantFocus_ = false;
    if (data_) {
        data_->search.set_query({});  // a search under way has nobody waiting for it
        data_->search.stop_index();
    }
    ui.give_back_focus(previous_);
    left_ = true;
    ui.invalidate();
}

void QuickField::escape(toolui::Ui& ui) {
    // What had the keyboard may be gone (a dialog that closed since): then nothing has it, not this field again.
    const toolui::Node* back = ui.find(previous_);
    if (!back || !back->shown) previous_.clear();
    leave(ui);
}

void QuickField::use(const QuickFieldHost& host) {
    if (data_) return;
    data_ = std::make_unique<Data>();
    Data& d = *data_;
    if (host.root.empty()) return;
    // The watcher first: what changes while the files are walked is heard.
    WatchOptions watch;
    watch.root = host.root;
    watch.skipTop = {"build", "node_modules", "dist", "export"};
    watch.wake = [&d, wake = host.wakeThread] {
        if (wake && d.active.load()) wake();
    };
    d.watch = FileWatcher::start(std::move(watch));
    d.walker = std::thread([&d, root = host.root, wake = host.wakeThread] {
        QuickFiles files = walk_quick_files(root, d.cancel);
        {
            const std::lock_guard<std::mutex> lock(d.mutex);
            d.walked = std::move(files);
        }
        d.ready = true;
        if (wake && d.active.load()) wake();
    });
}

// True: there is more to do.
bool QuickField::advance(const QuickFieldHost& host, toolui::Ui& ui) {
    Data& d = *data_;
    if (d.ready.exchange(false)) {
        const std::lock_guard<std::mutex> lock(d.mutex);
        d.search.set_files(std::move(d.walked));
        d.walked = {};
        d.filesIn = true;
    }
    if (d.filesIn && d.watch) {
        if (d.applied == d.changes.size() && d.watch->pending()) {
            d.changes = d.watch->take();
            d.applied = 0;
        }
        const std::size_t end = std::min(d.changes.size(), d.applied + kChangesPerFrame);
        for (; d.applied < end; ++d.applied)
            d.search.change_file(d.changes[d.applied].path, d.changes[d.applied].time >= 0);
    }
    bool more = d.applied < d.changes.size();
    d.search.set_changing(more);
    if (!d.search.query().empty()) {
        const double now = ui.now();
        std::uint64_t key = 0;
        if (host.objectsKey && host.objects) {
            key = host.objectsKey();
            if (d.search.wants_objects(key, now)) d.search.set_objects(key, host.objects(), now);
        }
        more = d.search.step(host.nameOf, now) || more;
        // Nothing to do now, something later: one frame then, not one after another until it.
        if (const double due = d.search.due_in(key, now); !more && due >= 0.0) ui.wake_in(due);
    }
    return more;
}

void QuickField::rebuild(const std::string& query) {
    Data& d = *data_;
    if (d.entriesOf == d.search.revision() && d.entriesQuery == query) return;
    d.entriesOf = d.search.revision();
    d.entriesQuery = query;
    ++d.revision;
    d.entries.clear();
    if (query.empty()) return;
    for (const QuickHit& hit : d.search.hits()) {
        SearchEntry entry;
        switch (hit.kind) {
            case QuickKind::Panel:
            case QuickKind::Action: {
                const QuickFixed& item = d.search.fixed()[hit.index];
                entry.key = (hit.kind == QuickKind::Panel ? "p:" : "a:") + item.key;
                entry.name = literal_text(one_line(item.name));
                entry.section = hit.kind == QuickKind::Panel ? "editor.ask.panels"_k : "editor.ask.actions"_k;
                entry.shortcut = item.shortcut;
                entry.enabled = item.enabled;
                entry.reason = literal_text(item.reason);
                break;
            }
            case QuickKind::Object: {
                const QuickObject& object = d.search.object(hit);
                entry.key = "o:" + std::to_string(object.id);
                entry.name = literal_text(one_line(object.name));
                entry.section = "editor.ask.objects"_k;
                break;
            }
            case QuickKind::File: {
                const QuickFile& file = d.search.file(hit);
                entry.key = "f:" + file.path;
                const std::string_view path = file.path;
                const std::size_t name = std::min(file.name, path.size());
                std::string shown = one_line(path.substr(name));
                if (name > 0) shown += "  " + one_line(path.substr(0, name - 1), kShownQueryBytes);
                entry.name = literal_text(std::move(shown));
                entry.section = "editor.ask.files"_k;
                break;
            }
        }
        d.entries.push_back(std::move(entry));
    }
    SearchEntry ask;
    ask.key = "ask";
    ask.name = toolui::Text("editor.ask.ai"_k, Json{{"text", one_line(query, kShownQueryBytes)}});
    ask.section = "editor.ask.assistant"_k;
    d.entries.push_back(std::move(ask));
}

QuickPick QuickField::declare(toolui::Ui& ui, const QuickFieldHost& host, const toolui::Layout& layout) {
    QuickPick pick;
    id_ = ui.child_id("ask");
    if (std::exchange(left_, false) && ui.focus() == id_ && !wantFocus_)
        ui.set_focus({});  // see escape(): it was refused
    if (ui.focus() != id_ && !wantFocus_) previous_ = ui.focus();
    const bool active = wantFocus_ || ui.focus() == id_;
    if (active) use(host);
    bool more = false;
    if (data_) {
        data_->active = active;
        if (active) {
            more = advance(host, ui);
            rebuild(data_->search.query());
        } else {
            data_->search.stop_index();
        }
    }

    static const std::vector<SearchEntry> kNone;
    toolui::SearchBoxProps props;
    props.name = "editor.ask.field"_k;
    props.placeholder = toolui::Text("editor.ask.placeholder"_k, Json{{"keys", host.shortcut}});
    props.tooltip = "editor.ask.tip"_k;
    props.entries = data_ ? data_->entries : kNone;
    props.revision = data_ ? data_->revision : 0;
    props.ranked = true;
    props.choosesDisabled = true;
    props.visibleRows = 14;
    props.reset = reset_;
    props.layout = layout;
    const toolui::SearchBoxResult box = toolui::search_box(ui, "ask", props);

    if (wantFocus_) {
        ui.set_focus(id_);
        wantFocus_ = false;
        more = true;
    }
    if (!box.chosen.empty()) {
        const std::string_view key = box.chosen;
        const std::string_view rest = key.substr(std::min<std::size_t>(2, key.size()));
        if (key == "ask") {
            pick.kind = QuickPick::Kind::Ask;
            pick.value = box.query.empty() ? data_->entriesQuery : box.query;
        } else if (key.starts_with("p:")) {
            pick.kind = QuickPick::Kind::Panel;
            pick.value = std::string(rest);
        } else if (key.starts_with("a:")) {
            pick.kind = QuickPick::Kind::Action;
            pick.value = std::string(rest);
        } else if (key.starts_with("o:")) {
            pick.kind = QuickPick::Kind::Object;
            for (const char c : rest) pick.object = pick.object * 10 + std::uint64_t(c - '0');
        } else if (key.starts_with("f:")) {
            pick.kind = QuickPick::Kind::File;
            pick.value = std::string(rest);
        }
        leave(ui);
        return pick;
    }
    if (data_ && active && box.query != data_->search.query()) {
        if (data_->search.query().empty() && host.fixed) data_->search.set_fixed(host.fixed());
        data_->search.set_query(box.query);
        more = true;
    }
    if (more && host.again) host.again();
    return pick;
}

}  // namespace fa::editor
