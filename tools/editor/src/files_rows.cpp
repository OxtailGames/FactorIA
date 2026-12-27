#include "files_rows.h"

#include <algorithm>

#include "fa/core/strings.h"

namespace fa::editor {

namespace {

constexpr float kRankedRow = 64.0f;

std::string file_tip(const ProjectListing& listing, const BrowserFile& f, const FileKind* kind) {
    std::string out = f.path + "\n" + f.type + ", " + size_text(f.size);
    const bool opens = f.type == "scene" || (kind && (kind->open || !kind->opensWith.empty()) &&
                                             kind->opensWith != "graph" && kind->opensWith != "anim3d");
    if (opens)
        out += "\nDouble-click to open";
    else if (f.type == "prefab")
        out += "\nDrag onto the Viewport to spawn it";
    if (const AssetRecipeStatus* recipe = recipe_of_file(listing, f.path)) {
        out += "\nMade by " + recipe->command;
        if (!recipe->missing.empty())
            out += ": input '" + recipe->missing.front() + "' is missing, so it cannot be made again";
        else if (recipe->stale())
            out += ": out of date ('" + recipe->changed.front() + "' changed). Right-click > Regenerate";
        else
            out += ": up to date";
    }
    return out;
}

}  // namespace

const BrowserFile* find_file(const ProjectListing& listing, std::string_view path) {
    const auto at = std::lower_bound(listing.files.begin(), listing.files.end(), path,
                                     [](const BrowserFile& f, std::string_view p) { return f.path < p; });
    return at != listing.files.end() && at->path == path ? &*at : nullptr;
}

bool FileRows::answer(bool meaningOn) {
    const BrowserQuery& q = browser->query;
    std::string question = std::to_string(browser->revision) + '\x1f' + q.folder + '\x1f' + q.type + '\x1f' + q.search +
                           '\x1f' + std::to_string(int(q.sort)) + (q.descending ? "d" : "a") + (meaningOn ? "m" : "");
    if (question == answered_) return false;
    answered_ = std::move(question);
    kinds = file_kinds();
    shown.clear();
    if (!meaningOn && browser->scanned) query_files(browser->listing, browser->index, q, shown);
    row.assign(browser->listing.files.size(), kNone);
    for (std::size_t i = 0; i < shown.size(); ++i) row[shown[i]] = std::uint32_t(i);
    ++changes;
    return true;
}

std::optional<std::size_t> FileRows::index_of(std::string_view key) const {
    const BrowserFile* f = find_file(browser->listing, key);
    if (!f) return std::nullopt;
    const auto at = std::size_t(f - browser->listing.files.data());
    if (at >= row.size() || row[at] == kNone) return std::nullopt;
    return std::size_t(row[at]);
}

std::string FileRows::text(std::size_t i) const { return file_name_of(file(i).path); }

std::string FileRows::tip(std::size_t i) const {
    const BrowserFile& f = file(i);
    return file_tip(browser->listing, f, kinds ? kind_of_file(*kinds, f.path) : nullptr);
}

std::optional<toolui::Icon> FileRows::icon(std::size_t i) const {
    const FileKind* kind = kinds ? kind_of_file(*kinds, file(i).path) : nullptr;
    return kind ? kind->icon : toolui::Icon::File;
}

std::string FileRows::badge(std::size_t i) const {
    const BrowserFile& f = file(i);
    const FileKind* kind = kinds ? kind_of_file(*kinds, f.path) : nullptr;
    return kind && !kind->badge.empty() ? kind->badge : type_badge(f.path, f.type);
}

std::string FileRows::mark(std::size_t i) const {
    const AssetRecipeStatus* recipe = recipe_of_file(browser->listing, file(i).path);
    if (!recipe || (recipe->missing.empty() && !recipe->stale())) return {};
    return recipe->stale() ? "stale" : "no source";
}

std::optional<std::size_t> HitRows::index_of(std::string_view key) const {
    for (std::size_t i = 0; i < count(); ++i)
        if (hit(i).file.path == key) return i;
    return std::nullopt;
}

float HitRows::height(std::size_t) const { return kRankedRow; }

const FolderNode* FolderRows::node(std::string_view key) const {
    if (key == kRootFolder) return &browser->tree;
    const auto at = browser->folders.find(std::string(key));
    return at == browser->folders.end() ? nullptr : at->second;
}

std::size_t FolderRows::child_count(std::string_view key) const {
    if (key.empty()) return browser->scanned ? 1 : 0;
    const FolderNode* n = node(key);
    return n ? n->children.size() : 0;
}

std::string FolderRows::child(std::string_view key, std::size_t i) const {
    if (key.empty()) return kRootFolder;
    return node(key)->children[i].path;
}

std::optional<std::string> FolderRows::parent(std::string_view key) const {
    if (key == kRootFolder) return std::string();
    if (!node(key)) return std::nullopt;
    const std::string up = folder_of(key);
    return up.empty() ? std::string(kRootFolder) : up;
}

std::string FolderRows::text(std::string_view key) const {
    if (key == kRootFolder) return "Project (all files)";
    const FolderNode* n = node(key);
    return n ? n->name : std::string();
}

std::string FolderRows::tip(std::string_view key) const {
    const FolderNode* n = node(key);
    if (!n) return {};
    return std::to_string(n->fileCount) + (n->fileCount == 1 ? " file" : " files") + " in it and below";
}

}  // namespace fa::editor
