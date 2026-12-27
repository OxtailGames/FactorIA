// What the Files panel's lists show of a ProjectBrowser: the files of the grid in the order of the query, the results of
// "Meaning" and the folders. They read the browser's listing where it lies, so a list costs what is on screen, not what
// the project holds. No editor and no disk: tools/editor/tests/project_browser_tests.cpp covers them.
#pragma once

#include <cstddef>
#include <cstdint>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/toolui/widgets/lists.h"
#include "project_browser_model.h"

namespace fa::editor {

inline constexpr const char* kRootFolder = "/";  // the tree's key of the project itself (a TreeModel's "" is above it)

// The file of the listing with this path, or nullptr.
const BrowserFile* find_file(const ProjectListing& listing, std::string_view path);

// The files the grid shows, in the order of the query.
class FileRows : public toolui::ListModel {
public:
    const ProjectBrowser* browser = nullptr;
    std::shared_ptr<const FileKinds> kinds;
    std::vector<std::uint32_t> shown;  // into the listing's files
    std::vector<std::uint32_t> row;    // of each file of the listing, or kNone
    std::uint64_t changes = 0;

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
    bool can_rename(std::size_t) const override { return false; }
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

    const FolderNode* node(std::string_view key) const;
    std::size_t child_count(std::string_view key) const override;
    std::string child(std::string_view key, std::size_t i) const override;
    std::optional<std::string> parent(std::string_view key) const override;
    std::string text(std::string_view key) const override;
    std::string tip(std::string_view key) const override;
    std::optional<toolui::Icon> icon(std::string_view) const override { return toolui::Icon::Folder; }
    bool can_rename(std::string_view) const override { return false; }
    std::uint64_t revision() const override { return browser->revision; }
};

}  // namespace fa::editor
