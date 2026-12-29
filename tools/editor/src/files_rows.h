// What the Files panel's lists show of a ProjectBrowser: the files of the grid in the order of the query, the results of
// "Meaning" and the folders. They read the browser's listing where it lies, so a list costs what is on screen, not what
// the project holds. No editor and no disk: tools/editor/tests/project_browser_tests.cpp covers them.
#pragma once

#include <cstddef>
#include <cstdint>
#include <memory>
#include <optional>
#include <set>
#include <string>
#include <string_view>
#include <vector>

#include "fa/toolui/widgets/lists.h"
#include "project_browser_model.h"

namespace fa::editor {

inline constexpr const char* kRootFolder = "/";  // the tree's key of the project itself (a TreeModel's "" is above it)

// The file of the listing with this path, or nullptr.
const BrowserFile* find_file(const ProjectListing& listing, std::string_view path);

// How many bytes of a file's name a rename selects: what comes before its extension ("hero.anim.json": "hero"). 0:
// there is none, and the whole name is selected.
std::size_t stem_bytes(const std::string& name);

// What the lists say is said by `words` (the frame's; null: English).

// Why `value` is not a new name for the file or folder `path` (an empty text: it is). The command checks again; this
// says it under the field while the name is typed.
toolui::Text rename_problem(const ProjectBrowser& browser, const std::string& path, bool folder,
                            const std::string& value);

// The arguments of assets.move that rename `path` to `value` in its folder.
Json rename_args(const std::string& path, const std::string& value);

// The arguments of assets.move that put `sources` into `folder` ("" = the project). Those already there stay out.
// Nothing: there is nothing to move, or one of them is the folder itself or holds it.
std::optional<Json> move_into_args(const std::vector<std::string>& sources, const std::string& folder);

// The files the grid shows, in the order of the query.
class FileRows : public toolui::ListModel {
public:
    const ProjectBrowser* browser = nullptr;
    std::shared_ptr<const FileKinds> kinds;
    std::vector<std::uint32_t> shown;  // into the listing's files
    std::vector<std::uint32_t> row;    // of each file of the listing, or kNone
    std::uint64_t changes = 0;
    std::set<std::string, std::less<>> unsaved;  // files with changes open in a project's editors
    const toolui::Strings* words = nullptr;

    static constexpr std::uint32_t kNone = ~std::uint32_t(0);

    // Works out `shown` again when the read or the question changed, and only then (true: it did). With `meaningOn`
    // the grid shows nothing: the results have their own list.
    bool answer(bool meaningOn);
    void forget() { answered_.clear(); }  // another project: the next answer() works it out

    const BrowserFile& file(std::size_t i) const { return browser->listing.files[shown[i]]; }
    std::size_t count() const override { return shown.size(); }
    std::string key(std::size_t i) const override { return file(i).path; }
    std::optional<std::size_t> index_of(std::string_view key) const override;
    std::string text(std::size_t i) const override;
    std::string tip(std::size_t i) const override;
    std::optional<toolui::Icon> icon(std::size_t i) const override;
    std::string badge(std::size_t i) const override;
    std::string mark(std::size_t i) const override;
    bool can_rename(std::size_t) const override { return true; }
    std::size_t edit_select(std::size_t i) const override { return stem_bytes(text(i)); }
    std::uint64_t revision() const override { return changes; }

private:
    std::string answered_;  // the question `shown` answers
};

// The results of "Meaning": ranked, one row each.
class HitRows : public toolui::ListModel {
public:
    const ProjectBrowser* browser = nullptr;
    std::uint64_t changes = 0;

    const MeaningHit& hit(std::size_t i) const { return browser->meaning.hits[i]; }
    std::size_t count() const override { return browser->meaningReady ? browser->meaning.hits.size() : 0; }
    std::string key(std::size_t i) const override { return hit(i).file.path; }
    std::optional<std::size_t> index_of(std::string_view key) const override;
    std::string text(std::size_t i) const override { return hit(i).file.path; }
    bool can_rename(std::size_t) const override { return false; }
    bool mixed_heights() const override { return true; }
    float height(std::size_t) const override;
    std::uint64_t revision() const override { return changes; }
};

class FolderRows : public toolui::TreeModel {
public:
    const ProjectBrowser* browser = nullptr;
    const toolui::Strings* words = nullptr;

    const FolderNode* node(std::string_view key) const;
    std::size_t child_count(std::string_view key) const override;
    std::string child(std::string_view key, std::size_t i) const override;
    std::optional<std::string> parent(std::string_view key) const override;
    std::string text(std::string_view key) const override;
    std::string tip(std::string_view key) const override;
    std::optional<toolui::Icon> icon(std::string_view) const override { return toolui::Icon::Folder; }
    // Not the project itself, nor a folder the engine looks for by its name.
    bool can_rename(std::string_view key) const override;
    std::uint64_t revision() const override { return browser->revision; }
};

}  // namespace fa::editor
