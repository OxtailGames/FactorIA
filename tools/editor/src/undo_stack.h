// The editor's undo and redo stacks (docs/EDITOR.md, "Undo entries").
//
// An UndoEntry is one step. Its kind says how it is undone:
//  - Snapshot: `data` is the whole scene as `snapshot_scene` wrote it; undoing restores it (Editor::begin_edit).
//  - Special: `data` is an object with one `$...` key (`$clip`, `$clip3d`, `$rig2d`, `$kit`, `$image`, `$vector`, `$sound`, `$particle`,
//    `$music`, `$modeler`, `$animgraph`) that points at a step of a document panel; the panel undoes it.
//  - Command: `forward` and `inverse` are lists of commands ({cmd, args}), in the order they are run. Undoing runs
//    `inverse`, redoing runs `forward`; nothing stores the scene. Editor::edit_command makes them for the commands that
//    have an inverse builder (undo_inverse.h: set_component, remove_component, spawn, destroy, set_parent, paste, bones.create);
//    the others still snapshot.
// Every entry knows its approximate size in bytes, so a stack can be capped by memory as well as by length.
#pragma once

#include <cstddef>
#include <cstdint>
#include <deque>
#include <memory>
#include <string>
#include <type_traits>
#include <unordered_set>
#include <vector>

#include "fa/core/json.h"

namespace fa::editor {

struct UndoCommand {
    std::string cmd;
    Json args = Json::object();
    // What this call sets, for CoalesceMode::Merge: a later call with the same non-empty target replaces this one. Empty =
    // never merged by target.
    std::string target;
    // terrain.undo / terrain.redo and foliage.undo / foliage.redo: the absolute number of the terrain's undo step this call undoes or redoes (the terrain's
    // history_lost() plus its undo_depth() when the step was made), 0 = not numbered. The editor's list and the terrain's history
    // trim on their own: the number says which entries name a step the terrain let go (undo_inverse.h, drop_terrain_steps).
    std::uint64_t step = 0;
    // foliage.undo / foliage.redo only: the `historyId` of the foliage history the step belongs to (0 = not numbered). `step` is then
    // the step's absolute number in THAT history (`historyLost + undoDepth` right after the edit; undo_inverse.h, drop_foliage_steps).
    // A history that was pruned and made again has a new id, so the rows of the old one are not mistaken for the new one's.
    std::uint64_t historyId = 0;
};

// An entry's commands: a deque (a drag over a selection takes the first command out and adds it at the end, once per
// entity and write) behind a pointer. A deque's own move is not noexcept on every standard library, so a std::vector of
// entries would copy each one, with its Json, when it grows; and an empty libstdc++ deque takes half a kilobyte.
class UndoCommands {
public:
    using List = std::deque<UndoCommand>;
    UndoCommands() = default;
    UndoCommands(UndoCommands&&) noexcept = default;
    UndoCommands& operator=(UndoCommands&&) noexcept = default;
    UndoCommands(const UndoCommands& other) : impl_(other.impl_ ? std::make_unique<Impl>(*other.impl_) : nullptr) {}
    UndoCommands& operator=(const UndoCommands& other) {
        UndoCommands copy(other);
        impl_ = std::move(copy.impl_);
        return *this;
    }

    const List& list() const {
        static const List kNone;
        return impl_ ? impl_->list : kNone;
    }
    std::size_t size() const { return list().size(); }
    bool empty() const { return list().empty(); }
    const UndoCommand& front() const { return list().front(); }
    const UndoCommand& operator[](std::size_t i) const { return list()[i]; }
    List::const_iterator begin() const { return list().begin(); }
    List::const_iterator end() const { return list().end(); }

    // To change the list in any way: what holds_target() knew is forgotten.
    List& edit() {
        Impl& impl = made();
        impl.indexed = false;
        impl.targets.clear();
        return impl.list;
    }
    // Whether a command has this target. The first question reads the list, the next ones do not, as long as it is
    // changed through append() and move_to_back() only.
    bool holds_target(const std::string& target) {
        Impl& impl = made();
        if (!impl.indexed) {
            for (const UndoCommand& c : impl.list) impl.targets.insert(c.target);
            impl.indexed = true;
        }
        return impl.targets.count(target) > 0;
    }
    void append(UndoCommand c) {
        Impl& impl = made();
        if (impl.indexed) impl.targets.insert(c.target);
        impl.list.push_back(std::move(c));
    }
    // The list to look for a command in, and then move_to_back() it.
    List& merging() { return made().list; }
    // `c`, which has the target of the command at `at`, takes its place at the end.
    void move_to_back(List::iterator at, UndoCommand c) {
        impl_->list.erase(at);
        impl_->list.push_back(std::move(c));
    }

private:
    struct Impl {
        List list;
        std::unordered_set<std::string> targets;  // of `list`, while `indexed`
        bool indexed = false;
    };
    Impl& made() {
        if (!impl_) impl_ = std::make_unique<Impl>();
        return *impl_;
    }
    std::unique_ptr<Impl> impl_;
};

struct UndoEntry {
    enum class Kind { Snapshot, Command, Special };

    Kind kind = Kind::Snapshot;
    Json data;             // Snapshot: the scene; Special: {"$key": ...}; Command: null
    UndoCommands forward;  // Command only: what redo runs
    UndoCommands inverse;  // Command only: what undo runs
    // Entries that lie together and share a number that is not 0 are one step: what one event of a window of the project
    // changed (project_windows.h).
    std::uint64_t group = 0;
    size_t bytes = 0;      // approximate memory of the entry (set by the constructors)
    // Snapshot: what the person marked in the assistant's changes with this step (ai_changes.h), moved with it.
    std::shared_ptr<const struct ChangeMarkStep> aiMarks;

    UndoEntry() = default;
    // A raw Json is a Special entry when it is an object whose first key starts with '$', a Snapshot otherwise.
    UndoEntry(Json j);  // NOLINT: implicit on purpose, so `undo_.push_back(snapshot)` keeps working
    static UndoEntry snapshot(Json scene);
    static UndoEntry special(Json obj);
    static UndoEntry command(std::vector<UndoCommand> forward, std::vector<UndoCommand> inverse);
    // Estimates `bytes` again after the command lists changed (a Command entry that lost some of its commands).
    void refresh_bytes();

    // The scene or the special object (null for a Command entry): lets `for (const Json& e : stack)` loops that look for
    // their `$key` keep working.
    operator const Json&() const { return data; }  // NOLINT

    // True for a Special entry whose key is `key` ("$clip", ...). Replaces the old `entry.contains(key)`.
    bool is_special(const char* key) const;
    // The payload of that special entry, or null.
    const Json& special_payload(const char* key) const;
};
// The stack is a std::vector: it moves its entries when it grows, and never copies them.
static_assert(std::is_nothrow_move_constructible_v<UndoEntry>);

// Approximate bytes a Json value takes in memory: nodes, strings, container slots. Never allocates; walks the value once.
size_t estimate_json_bytes(const Json& j);

// True when an edit with `key` at `now` merges into the previous edit: same key within kEditCoalesceSeconds.
constexpr double kEditCoalesceSeconds = 0.8;
bool edit_coalesces(const std::string& key, const std::string& lastKey, double now, double lastTime);

enum class CoalesceMode {
    Replace,  // the new forward replaces the old one, the old inverse stays: for "set X to v" commands
    Chain,    // forward = old then new, inverse = new then old: for relative commands
    // A one-command call whose `target` an earlier forward command has replaces that command and goes last in the forward
    // list (the inverse list stays: it holds the oldest values); with a new target it is added like Chain. For a drag that
    // writes several entities under one key.
    Merge,
};

// A stack of entries capped by length and by memory. `push_back` drops the oldest entries while there are more than
// `max_entries()` or, with more than one entry, more than `max_bytes()` bytes (the newest entry always stays).
class UndoStack {
public:
    static constexpr size_t kMaxEntries = 100;
    static constexpr size_t kMaxBytes = size_t(256) << 20;  // estimated in-memory size, not file size

    UndoStack() = default;
    UndoStack(size_t maxEntries, size_t maxBytes) : maxEntries_(maxEntries), maxBytes_(maxBytes) {}

    void push_back(UndoEntry e);
    // Records a command entry, or merges it into the newest one when `coalesce` is true and that one is a Command entry
    // (then nothing else changes). Returns true when a new entry was pushed.
    bool push_command(std::vector<UndoCommand> forward, std::vector<UndoCommand> inverse, bool coalesce,
                      CoalesceMode mode = CoalesceMode::Replace);

    // True when the newest entry is one command with this (non-empty) target, undone by one command: a later write of the
    // same drag only has to change that command (replace_newest), and Undo keeps what it had.
    bool newest_is_only(const std::string& target) const;
    void replace_newest(UndoCommand forward);

    bool empty() const { return v_.empty(); }
    size_t size() const { return v_.size(); }
    size_t bytes() const { return bytes_; }
    // How many entries were ever lost to the caps, clear() or erase_if (not to pop_back: that is Undo). A depth noted
    // earlier means the same entry only while this has not changed.
    size_t lost() const { return lost_; }
    size_t max_entries() const { return maxEntries_; }
    size_t max_bytes() const { return maxBytes_; }
    UndoEntry& back() { return v_.back(); }
    const UndoEntry& back() const { return v_.back(); }
    void pop_back();
    void clear();
    UndoEntry take_back();  // pop_back that returns the entry
    // Removes the entries for which `pred` is true.
    template <class Pred>
    void erase_if(Pred pred) {
        std::vector<UndoEntry> kept;
        for (UndoEntry& e : v_)
            if (!pred(e)) kept.push_back(std::move(e));
        lost_ += v_.size() - kept.size();
        v_ = std::move(kept);
        recount();
    }
    std::vector<UndoEntry>::const_iterator begin() const { return v_.begin(); }
    std::vector<UndoEntry>::const_iterator end() const { return v_.end(); }
    const UndoEntry& operator[](size_t i) const { return v_[i]; }

private:
    void trim();
    void recount();
    std::vector<UndoEntry> v_;
    size_t bytes_ = 0;
    size_t lost_ = 0;
    size_t maxEntries_ = kMaxEntries;
    size_t maxBytes_ = kMaxBytes;
};

// One gesture of many writes under one key (a brush stroke, a number being dragged): one undo step, which a cancel takes
// back with everything it changed.
struct EditGesture {
    bool active = false, wrote = false;
    std::string key;
    UndoStack redoBefore;
    bool dirtyBefore = false;
};

}  // namespace fa::editor
