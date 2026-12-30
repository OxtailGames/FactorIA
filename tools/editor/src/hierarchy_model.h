#pragma once
// What the Hierarchy shows of a World, for the toolkit's tree and list, and how its selection and the editor's are kept
// the same. No window and no Editor: the tests read a World alone.

#include <cstddef>
#include <cstdint>
#include <functional>
#include <optional>
#include <string>
#include <string_view>
#include <unordered_map>
#include <unordered_set>
#include <vector>

#include "fa/scene/world.h"
#include "fa/toolui/widgets/lists.h"
#include "selection.h"

namespace fa::editor {

// Whether an entity has a row: not one being destroyed, and not what a streamed cell or a character's appearance makes to
// draw with.
bool hierarchy_lists(const World& world, Entity e);
std::string hierarchy_label(const World& world, Entity e);  // "Name  (id)", or the id

// The entities as a tree, keyed by id.
class HierarchyTree final : public toolui::TreeModel {
public:
    // Before the tree is declared: the world it reads from here on (null: none). The roots are gathered again only when
    // the world's list of entities changed. A root with children is opened in `open` the first time it is seen with them.
    // `hold`: a change of the list of the same scene waits for a later look (a running game is read 10 times a second).
    void look(const World* world, toolui::OpenKeys& open, bool hold = false);
    std::size_t root_count() const { return roots_.size(); }

    std::size_t child_count(std::string_view key) const override;
    std::string child(std::string_view key, std::size_t i) const override;  // "": it has no row
    std::optional<std::string> parent(std::string_view key) const override;
    std::string text(std::string_view key) const override;
    std::string edit_text(std::string_view key) const override;  // the name alone
    std::string tip(std::string_view key) const override;        // the id, of an entity that shows its name
    std::uint64_t revision() const override { return revision_; }

private:
    const World* world_ = nullptr;
    std::uint64_t generation_ = 0, list_ = 0, revision_ = 0;
    std::vector<Entity> roots_;
    std::unordered_set<std::string> opened_;
};

// The entities whose name or id holds every word typed, as a flat list, in the order they were made. The World is looked
// at a part at a time: step() once a build while it says there is more.
class HierarchySearch final : public toolui::ListModel {
public:
    static constexpr std::size_t kPerStep = 5000;

    void query(std::string_view words);  // "": no search; the same words change nothing
    bool active() const { return !words_.empty(); }
    // Looks at up to `budget` more entities. True while the pass over the World is not finished. A World that changed
    // since the last pass is gone through again; what was found stays shown until that pass is done.
    // `hold`: no new pass over the same scene starts yet; one under way goes on.
    bool step(const World& world, std::size_t budget = kPerStep, bool hold = false);
    // The rows of these words are whole: a pass is over and none is under way.
    bool done() const { return active() && !running_ && !first_; }
    void forget();  // the World read is another, or gone
    // Puts ids in the order of the rows; one that has none goes last.
    void sort_as_shown(std::vector<std::string>& ids) const;

    std::size_t count() const override { return found_.ids.size(); }
    std::string key(std::size_t row) const override { return found_.ids[row]; }
    std::optional<std::size_t> index_of(std::string_view key) const override;
    std::string text(std::size_t row) const override;
    std::string edit_text(std::size_t row) const override;
    std::string tip(std::size_t row) const override;
    std::uint64_t revision() const override { return revision_; }

private:
    struct Found {
        std::vector<std::string> ids;
        std::unordered_map<std::string, std::size_t> index;
        void clear() {
            ids.clear();
            index.clear();
        }
    };
    struct Stamp {
        std::uint64_t generation = 0, list = 0, edit = 0;
        bool operator==(const Stamp&) const = default;
    };
    bool matches(const EntityInfo& info);

    const World* world_ = nullptr;
    std::string words_;
    std::vector<std::string> wanted_;  // the words, in lower case
    std::string hay_;                  // of the entity looked at: kept so that looking makes nothing
    std::vector<Entity> pass_;
    std::size_t at_ = 0;
    bool running_ = false, first_ = true;  // first_: nothing is shown yet for these words, so rows appear as found
    Stamp stamp_;
    Found found_, next_;
    std::uint64_t revision_ = 0;
};

// Puts ids in the order the tree shows them (each entity, then its children); one that is not there goes last.
void hierarchy_sort_as_shown(const World& world, std::vector<std::string>& ids);

// At this many and more the view is given its keys as one list, which it takes without sorting them.
inline constexpr std::size_t kHierarchyManyKeys = 4096;

// The editor's selection as the view's: its keys, with the cursor and the anchor on the primary.
void hierarchy_show_selection(const Selection& from, toolui::Selection& view);
// The view's selection as the editor's, after the user changed it. Those that stay selected keep their order and the new
// ones follow, in the order `sort` puts them in (the view holds them sorted by id; a selection of kHierarchyManyKeys and
// more takes the view's order). The primary is the row of the cursor,
// else the one before when it is still selected, else the last.
void hierarchy_take_selection(const toolui::Selection& view, Selection& to,
                              const std::function<void(std::vector<std::string>&)>& sort = {});

}  // namespace fa::editor
