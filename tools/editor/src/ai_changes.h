#pragma once
// What one run of the assistant changed, by entry: entities and their fields, and files. Built from the state before the
// run (the scene kept in memory, the checkpoint's files) and the state it left, away from the editor's thread. Also the
// plan that undoes or puts back some of those entries with the scene's own commands. No UI.

#include <atomic>
#include <cstdint>
#include <filesystem>
#include <map>
#include <memory>
#include <span>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/scene/world.h"

namespace fa::editor {

enum class ChangeKind : std::uint8_t {
    Field,             // one field of a component (of EntityInfo: name, tags, active)
    ComponentAdded,    // after: the component
    ComponentRemoved,  // before: the component
    EntityAdded,       // after: the entity with its children
    EntityRemoved,     // before: the same
    EntityMoved,       // before and after: {"parent": id or "", "index": n}
    File,
};
enum class ChangeFileState : std::uint8_t { Modified, Added, Deleted };
// What the person said about an entry: nothing yet, seen and kept, or taken back.
enum class ChangeMark : std::uint8_t { None, Kept, Undone };

struct ChangeLine {
    char op = ' ';  // ' ' kept, '-' removed, '+' added, '@' lines left out in between
    std::string text;
};

struct Change {
    ChangeKind kind = ChangeKind::Field;
    std::uint32_t group = 0;
    std::string component, field;       // of a scene entry
    Json before, after;                 // see ChangeKind; a field's values with the defaults filled in
    std::string beforeText, afterText;  // a field's values as read by a person
    bool tooLarge = false;              // the values were not kept: this entry cannot be undone alone
    bool colour = false;                // of a colour field: the texts are #rrggbb or #rrggbbaa
    int count = 0;                      // fields of a component, or components of an added or removed entity
    int children = 0;                   // of an added or removed entity
    // A file.
    ChangeFileState file = ChangeFileState::Modified;
    bool text = false;
    int linesAdded = 0, linesRemoved = 0;
    std::uint64_t sizeBefore = 0, sizeAfter = 0;
    std::string hashAfter;  // of what the run left ("" = it deleted the file)
    std::vector<ChangeLine> lines;
    bool linesCut = false;  // the diff was longer than what is kept
    // EntityAdded and EntityRemoved: where it hangs ("" = at the root) and its place there, and the entities inside it
    // that are in the scene without it too (the run moved them in or out): destroying it moves those out first.
    std::string parent;
    int index = 0;
    std::vector<std::string> others;
};

// Entries of one entity, of the scene's settings or of one file: `count` entries from `first`.
struct ChangeGroup {
    bool isFile = false;
    bool settings = false;
    std::string entity;  // its id
    std::string path;    // of a file
    std::string title;   // the entity's name, or the path
    std::uint32_t first = 0, count = 0;
};

struct ChangeModel {
    std::string checkpoint, scenePath;
    std::vector<ChangeGroup> groups;
    std::vector<Change> changes;
    std::size_t omitted = 0;    // entries past the limit
    bool noScene = false;       // the scene of before the run is not kept any more: only files are listed
    bool noCheckpoint = false;  // the checkpoint is gone: nothing to compare the files with
};

// What the person did with the entries. Kept apart from the model, so that a click rewrites a few bytes, not the values.
struct ChangeMarks {
    std::vector<ChangeMark> marks;              // by entry; the entries past its end are None
    std::map<std::size_t, std::string> safety;  // of a file taken back: the checkpoint that holds what the run had left
    ChangeMark of(std::size_t entry) const { return entry < marks.size() ? marks[entry] : ChangeMark::None; }
    void set(std::size_t entry, ChangeMark mark) {
        if (entry >= marks.size()) marks.resize(entry + 1, ChangeMark::None);
        marks[entry] = mark;
    }
};

// The marks an Undo or a Put back of the scene moved, carried by its undo step so that Ctrl+Z and Ctrl+Y move them too.
struct ChangeMarkStep {
    struct One {
        std::size_t entry = 0;
        ChangeMark before = ChangeMark::None, after = ChangeMark::None;
    };
    std::string checkpoint;
    std::vector<One> entries;
};

struct ChangeLimits {
    std::size_t entries = 10000;
    std::size_t valueBytes = 4u << 20;   // of before and after values kept in all
    std::size_t textBytes = 256u << 10;  // a longer text file is listed by size only
    std::size_t diffLines = 200;         // kept of one file's diff
    std::size_t diffBytes = 1u << 20;    // of diff lines kept in all
    std::size_t lineBytes = 400;         // of one diff line
};

struct ChangeFile {
    std::string path;  // project-relative, UTF-8
    ChangeFileState state = ChangeFileState::Modified;
    std::filesystem::path before, after;  // where their bytes are (empty = there is none)
    std::string hash;                     // of `after` when the run was closed ("" = taken when it is read)
};

struct ChangeSource {
    std::string checkpoint, scenePath;
    std::shared_ptr<const Json> before, after;  // snapshots of the open scene; either null = no scene to compare
    std::vector<ChangeFile> files;              // the scene's own file is left out when its entries tell the story
    bool noCheckpoint = false;
};

// Never throws. With `cancel` set from another thread it stops and returns what it had.
ChangeModel build_change_model(const ChangeSource& source, const ChangeLimits& limits = {},
                               const std::atomic<bool>* cancel = nullptr);

// Line by line: `added` and `removed` count every line; `lines` holds at most `maxLines` of the changed ones with two
// lines around them. Returns false when `lines` left some out.
bool diff_text_lines(const std::string& before, const std::string& after, std::size_t maxLines, std::size_t lineBytes,
                     int& added, int& removed, std::vector<ChangeLine>& lines,
                     const std::atomic<bool>* cancel = nullptr);

// Kept beside the chats (ai_change_store.h).
Json change_model_json(const ChangeModel& model);
ChangeModel change_model_from_json(const Json& j);  // what cannot be read is left out
Json change_marks_json(const ChangeMarks& marks);
ChangeMarks change_marks_from_json(const Json& j, std::size_t entries);  // `entries`: of the model they are about

struct ChangeStep {
    std::string command;  // scene.*
    Json args;
};
struct ChangePlan {
    std::vector<ChangeStep> steps;        // in the order to run them
    std::vector<std::size_t> scene;       // the entries the steps cover (or that are already as asked)
    std::vector<std::size_t> files;       // file entries: the caller restores them
    std::vector<std::size_t> changed;     // entries whose value is no longer the one that was left: ask before writing
    std::vector<std::size_t> impossible;  // entries that cannot be done (gone, too large)
};
// Undo (`redo` false) or put back the entries, against what the world holds now. Entries already in the state asked for
// need no step. Entries in `changed` have their steps too: the caller drops them by planning again without them.
ChangePlan plan_change(const ChangeModel& model, std::span<const std::size_t> entries, bool redo, const World& world);

// "player / Transform.position", "scripts/a.js": how an entry is named in a question or a message.
std::string change_name(const ChangeModel& model, std::size_t entry);

}  // namespace fa::editor
