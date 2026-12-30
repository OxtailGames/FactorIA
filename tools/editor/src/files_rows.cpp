#include "files_rows.h"

#include <memory>

#include "editor_strings.h"

#include <algorithm>

#include "fa/core/strings.h"
#include "fa/tooling/assets_move.h"

namespace fa::editor {
using toolui::operator""_k;

namespace {

constexpr float kRankedRow = 64.0f;

const toolui::Strings& words_of(const toolui::Strings* words) {
    static const std::unique_ptr<toolui::Strings> english = [] {
        auto s = std::make_unique<toolui::Strings>();
        add_editor_strings(*s);
        return s;
    }();
    return words ? *words : *english;
}

std::string file_tip(const ProjectListing& listing, const BrowserFile& f, const FileKind* kind,
                     const toolui::Strings& words) {
    std::string out = f.path + "\n" + f.type + ", " + size_text(f.size);
    const bool opens = f.type == "scene" || (kind && (kind->open || !kind->opensWith.empty()) &&
                                             kind->opensWith != "graph" && kind->opensWith != "anim3d");
    if (opens)
        out += "\n" + words.resolve("editor.files_rows.say.doubleClickToOpen"_k);
    else if (f.type == "prefab")
        out += "\n" + words.resolve("editor.files_rows.say.dragOntoTheViewport"_k);
    if (const AssetRecipeStatus* recipe = recipe_of_file(listing, f.path)) {
        const Json of = {{"command", recipe->command},
                         {"missing", recipe->missing.empty() ? "" : recipe->missing.front()},
                         {"changed", recipe->changed.empty() ? "" : recipe->changed.front()}};
        const toolui::Text made = !recipe->missing.empty()
                                      ? toolui::Text("editor.files_rows.say.madeByInputMissing"_k, of)
                                  : recipe->stale() ? toolui::Text("editor.files_rows.say.madeByOutOfDate"_k, of)
                                                    : toolui::Text("editor.files_rows.say.madeByUpToDate"_k, of);
        out += "\n" + words.resolve(made);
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
    return file_tip(browser->listing, f, kinds ? kind_of_file(*kinds, f.path) : nullptr, words_of(words));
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
    if (unsaved.contains(file(i).path)) return words_of(words).resolve("editor.files_rows.say.unsaved"_k);
    const AssetRecipeStatus* recipe = recipe_of_file(browser->listing, file(i).path);
    if (!recipe || (recipe->missing.empty() && !recipe->stale())) return {};
    return words_of(words).resolve(recipe->stale() ? toolui::Text("editor.files_rows.say.stale"_k)
                                                   : toolui::Text("editor.files_rows.say.noSource"_k));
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
    if (key == kRootFolder) return words_of(words).resolve("editor.files_rows.say.projectAllFiles"_k);
    const FolderNode* n = node(key);
    return n ? n->name : std::string();
}

std::string FolderRows::tip(std::string_view key) const {
    const FolderNode* n = node(key);
    if (!n) return {};
    return words_of(words).resolve(toolui::Text("editor.files_rows.say.inItAndBelow"_k, Json{{"count", n->fileCount}}));
}

// ------------------------------------------------------------------------------------------------- rename and move

std::size_t stem_bytes(const std::string& name) {
    const std::string suffix = asset_kind_suffix(name);
    return suffix.empty() || suffix.size() >= name.size() ? 0 : name.size() - suffix.size();
}

bool FolderRows::can_rename(std::string_view key) const {
    return key != kRootFolder && !asset_folder_fixed(std::string(key));
}

toolui::Text rename_problem(const ProjectBrowser& browser, const std::string& path, bool folder,
                            const std::string& value) {
    const std::string old = file_name_of(path);
    if (value == old) return {};
    if (value.empty()) return "editor.files.renameEmpty"_k;
    const bool control = std::any_of(value.begin(), value.end(), [](char c) { return std::uint8_t(c) < 32; });
    if (control || value.find_first_of("/\\:*?\"<>|") != std::string::npos) return "editor.files.renameSlash"_k;
    if (value.front() == '.' || value.back() == '.' || value.back() == ' ') return "editor.files.renameDot"_k;
    if (!folder && to_lower(asset_kind_suffix(value)) != to_lower(asset_kind_suffix(old)))
        return toolui::Text("editor.files.renameKind"_k, Json::object({{"ext", asset_kind_suffix(old)}}));
    if (to_lower(value) == to_lower(old)) return {};  // only the case of its letters
    const std::string up = folder_of(path), wanted = to_lower(up.empty() ? value : up + "/" + value);
    // A name that differs only in case is the same one on Windows and macOS.
    if (browser.names.count(wanted) != 0)
        return toolui::Text("editor.files.renameExists"_k, Json::object({{"name", value}}));
    return {};
}

Json rename_args(const std::string& path, const std::string& value) {
    const std::string up = folder_of(path);
    return Json::object({{"from", path}, {"to", up.empty() ? value : up + "/" + value}});
}

std::optional<Json> move_into_args(const std::vector<std::string>& sources, const std::string& folder) {
    Json from = Json::array(), to = Json::array();
    for (const std::string& source : sources) {
        if (source.empty() || source == kRootFolder) return std::nullopt;
        if (folder == source || folder.starts_with(source + "/")) return std::nullopt;
        if (folder_of(source) == folder) continue;
        const std::string name = file_name_of(source);
        from.push_back(source);
        to.push_back(folder.empty() ? name : folder + "/" + name);
    }
    if (from.empty()) return std::nullopt;
    if (from.size() == 1) return Json::object({{"from", from[0]}, {"to", to[0]}});
    return Json::object({{"from", std::move(from)}, {"to", std::move(to)}});
}

}  // namespace fa::editor
