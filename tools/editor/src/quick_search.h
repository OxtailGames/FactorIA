// What the field at the bottom of the editor finds: panels and actions (few, given whole), the objects of the open scene
// and the files of the project (many: indexed once and searched in slices of a fixed count, so a key costs the same
// however big the project is). No window and no world in here: the editor feeds it and draws its answer.
#pragma once

#include <atomic>
#include <cstddef>
#include <cstdint>
#include <filesystem>
#include <functional>
#include <string>
#include <string_view>
#include <unordered_map>
#include <utility>
#include <vector>

#include "fa/toolui/widgets/menus.h"

namespace fa::editor {

enum class QuickKind : std::uint8_t { Panel, Action, Object, File };
inline constexpr std::size_t kQuickKinds = 4;

// A panel or an action.
struct QuickFixed {
    QuickKind kind = QuickKind::Action;
    std::string key;  // the panel's id, the action's path of keys
    std::string name;
    std::string detail;  // searched too
    std::string shortcut;
    bool enabled = true;
    std::string reason;  // why it is off
    std::string also{};  // searched, never shown: what it is called in English
};

struct QuickObject {
    std::uint64_t id = 0;
    std::string name, folded;
};

struct QuickFile {
    std::string path;  // relative to the project, "/" between folders, UTF-8
    std::string folded;
    std::size_t name = 0;  // where the file's name starts in `path` (and in `folded`)
};

struct QuickFiles {
    std::vector<QuickFile> list;
    std::unordered_map<std::string, std::size_t> at;  // of each path in `list`
    bool truncated = false;                           // there are more than the limit
};

inline constexpr std::size_t kMaxQuickFiles = 200'000;
inline constexpr std::size_t kMaxQuickNameBytes = 512;  // a longer name is searched and shown by its start

QuickFile quick_file(std::string path);
// Every file of the project the editor shows (not hidden folders, build, node_modules, dist or export). Any thread; it
// stops early when `cancel` turns true.
QuickFiles walk_quick_files(const std::filesystem::path& root, const std::atomic<bool>& cancel,
                            std::size_t limit = kMaxQuickFiles);
// The first `bytes` of a text, cut between characters, with line breaks and other control characters as spaces.
std::string one_line(std::string_view text, std::size_t bytes = kMaxQuickNameBytes);

struct QuickHit {
    QuickKind kind = QuickKind::Panel;
    std::size_t index = 0;  // a panel or an action: in fixed(); else what object() or file() read
    int rank = 0;           // as toolui::search_rank: the smaller the better
    bool operator==(const QuickHit&) const = default;
};

class QuickSearch {
public:
    static constexpr std::size_t kSearchSlice = 10'000;  // names looked at by one step()
    static constexpr std::size_t kIndexSlice = 4'000;    // objects read into the index by one step()
    static constexpr std::size_t kPerKind = 8;           // results shown of each kind
    // At the most one new index of the objects, or one new pass for files that changed, in this many seconds.
    static constexpr double kRefreshSeconds = 0.5;
    // The name of an object, "" when it has none or is gone.
    using NameOf = std::function<std::string(std::uint64_t id)>;

    void set_fixed(std::vector<QuickFixed> items);
    const std::vector<QuickFixed>& fixed() const { return fixed_; }

    // True: give the objects there are now (set_objects). The first time at once; after that when `key`, one number for
    // each state of the scene, is another, but not while an index or a search is running nor sooner than
    // kRefreshSeconds after the last one. The last whole index answers meanwhile. `now` in seconds.
    bool wants_objects(std::uint64_t key, double now) const;
    void set_objects(std::uint64_t key, std::vector<std::uint64_t> ids, double now = 0.0);
    // Gives up the index being made (the field is closed): nothing of it is kept.
    void stop_index();
    const std::vector<QuickObject>& objects() const { return objects_; }

    void set_files(QuickFiles files);
    // One file came or went. It is not searched for at once: step() starts one new pass for all that changed.
    void change_file(const std::string& path, bool exists);
    // True while there are more changes to give: the new pass waits for the last.
    void set_changing(bool changing) { changing_ = changing; }
    const QuickFiles& files() const { return files_; }

    // What is typed. Another text gives up the search under way.
    void set_query(std::string_view text);
    const std::string& query() const { return query_; }
    // One slice of the index and one of the search, side by side. True: there is more, ask for another frame.
    bool step(const NameOf& name_of, double now = 0.0);
    bool busy() const { return indexing_ || searching_; }
    // Something waits for its turn (the scene that `key` names, files that changed): the seconds to it. Below zero:
    // nothing does.
    double due_in(std::uint64_t key, double now) const;

    // The answer so far, the kind with the best hit first, the best of each kind first.
    const std::vector<QuickHit>& hits() const { return hits_; }
    // What a hit of hits() names, as it was found: it stays until the answer changes, whatever the index does.
    const QuickObject& object(const QuickHit& hit) const { return foundObjects_[hit.index]; }
    const QuickFile& file(const QuickHit& hit) const { return foundFiles_[hit.index]; }
    // Grows when hits() or what they name changes.
    std::uint64_t revision() const { return revision_; }
    // How many names were looked at, ever (tests).
    std::uint64_t looked() const { return looked_; }

private:
    struct Best {
        int rank = 0;
        std::size_t length = 0, index = 0;
    };
    void restart(bool keepShown);
    void index_slice(const NameOf& name_of);
    void search_slice();
    void take(QuickKind kind, int rank, std::size_t length, std::size_t index);
    void publish();

    std::vector<QuickFixed> fixed_;
    std::vector<std::pair<std::string, std::string>> fixedFolded_;  // name, detail
    std::vector<QuickObject> objects_, next_;  // next_: the index being made, over the names of an older one
    std::size_t nextCount_ = 0;                // how many of next_ are of this index
    std::vector<std::uint64_t> ids_;
    std::uint64_t objectsKey_ = 0, nextKey_ = 0;
    bool hasObjects_ = false, indexing_ = false;
    bool dirty_ = false, changing_ = false;  // files changed since the pass began; more of them are coming
    double refreshedAt_ = -1.0e18;           // when the last index or pass for changed files began
    std::size_t indexed_ = 0;
    QuickFiles files_;

    std::string query_;
    toolui::SearchQuery wanted_{""};
    bool searching_ = false, keepShown_ = false;
    std::size_t object_ = 0, file_ = 0;  // where the search is
    std::vector<Best> best_[kQuickKinds];
    std::vector<QuickHit> hits_;
    std::vector<QuickObject> foundObjects_;  // of hits_
    std::vector<QuickFile> foundFiles_;
    std::uint64_t revision_ = 1, looked_ = 0;
};

}  // namespace fa::editor
