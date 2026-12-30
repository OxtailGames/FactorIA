// Files panel (Panels > Project): the project's files. A tree of folders on the left, the files of the chosen folder on the
// right as tiles (thumbnails for pictures, a word for the rest), a type filter, a search box, "Meaning" (assets.search)
// and the played preview of a selected sprite sheet. The project is read on a job (project_browser_model.h) when the
// panel is shown and something may have changed, never per frame, and the pictures are read on another
// (file_thumbnails.h).
//
// Actions, all through the commands the AI uses: dragging a file onto an Inspector asset field sets that field and a
// prefab onto the Viewport spawns it (viewport_drop); a double click opens it;
// the right-click menu reveals it, copies its path, renames it, regenerates it, runs an art action on it
// (files_actions.cpp) or deletes it (fs.delete, after a confirmation). F2 and "Rename" edit a name in place, and files
// and folders dragged onto a folder of the tree move there: both are assets.move (files_move.cpp).
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <filesystem>
#include <fstream>
#include <iterator>
#include <set>
#include <utility>

#include "sokol_app.h"

#include "editor_internal.h"
#include "project_windows.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/jobs.h"
#include "fa/core/strings.h"
#include "fa/runtime/project.h"
#include "fa/tooling/assets_move.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/feedback.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/lists.h"
#include "fa/toolui/widgets/menus.h"
#include "file_thumbnails.h"
#include "files_rows.h"
#include "project_browser_model.h"
#include "sheet_preview_model.h"
#include "ui_backend.h"

namespace fa::editor {

namespace menus = toolui::menus;
using toolui::operator""_k;

namespace {

constexpr float kTile = 72.0f, kRankedPicture = 56.0f;
constexpr std::uint64_t kThumbnailBytes = 16u * 1024u * 1024u;  // a bigger file gets no picture
constexpr std::uint64_t kPictureFile = 64u * 1024u * 1024u;     // nor is one past this read for the sheet preview
constexpr int kSheetSide = 1024;

std::uint64_t file_stamp(const BrowserFile& f) {
    return (std::uint64_t(f.modified) * 1099511628211ull) ^ std::uint64_t(f.size);
}

menus::Item files_item(const toolui::Strings& words, const char* at, const toolui::Text& label,
                       std::function<void()> run) {
    menus::Item item = menus::action(words.resolve(label), std::move(run));
    if (words.language() != "en") item.searchAlso = words.resolve_english(label);
    item.key = item.atName = at;
    return item;
}

// Files picked up in the grid or in the results. One is what the Inspector, the Viewport and the other fields take;
// several can only be moved.
std::optional<toolui::DragData> file_drag(const std::vector<std::string>& keys) {
    if (keys.empty()) return std::nullopt;
    toolui::DragData data;
    data.kind = "asset";
    data.data = keys.front();
    data.label = keys.front();
    if (keys.size() > 1) {
        data.kind = "assets";
        data.data = Json(keys);
        data.label += " +" + std::to_string(keys.size() - 1);
    }
    return data;
}

std::optional<toolui::DragData> folder_drag(const std::vector<std::string>& keys) {
    if (keys.size() != 1 || keys.front() == kRootFolder || asset_folder_fixed(keys.front())) return std::nullopt;
    toolui::DragData data;
    data.kind = "folder";
    data.data = keys.front();
    data.label = keys.front();
    return data;
}

// The paths a drag of the panel's own holds; none: something else is being dragged.
std::vector<std::string> drag_sources(const toolui::DragData& data) {
    std::vector<std::string> out;
    if (data.kind != "asset" && data.kind != "assets" && data.kind != "folder") return out;
    if (data.data.is_string()) out.push_back(data.data.get<std::string>());
    if (data.data.is_array())
        for (const Json& path : data.data)
            if (path.is_string()) out.push_back(path.get<std::string>());
    return out;
}

}  // namespace

// What the toolkit's Files panel remembers between builds.
struct FilesPanel : toolui::ThumbnailSource {
    FileThumbnails thumbs;
    const ProjectBrowser* browser = nullptr;
    FileRows rows;
    HitRows hits;
    FolderRows folders;
    toolui::Selection view, folderView;
    toolui::OpenKeys open;
    std::string project;
    std::string seenSelected;  // ProjectBrowser::selected as the view shows it
    std::string reveal;        // a file the grid scrolls to at the next build
    std::string renameAsk;     // the row whose rename the menu asked for, and whether it is a folder
    bool renameFolder = false;
    std::vector<menus::Item> menu;
    toolui::Overlay menuAt;
    bool menuKeyboard = false;
    int side = 128;          // pixels of a tile's picture at the window's scale
    float treeWidth = 0.0f;  // what the splitter starts at, from the panel's first width
    std::uint64_t focusSeen = 0;
    std::string hitsFor;                    // what hits.changes was bumped for
    std::vector<toolui::DropOption> types;  // the type filter's choices
    std::uint64_t typesRevision = 0;        // file_kinds_revision() of `types`, plus one
    // Sheet preview.
    std::string sheetShown;  // the picture the preview holds
    // For the autotest and the agents, filled while one listens: (name, node) of what the last build declared.
    std::vector<std::pair<std::string, std::string>> nodes;
    std::vector<std::pair<std::string, std::string>> dialogNodes;
    std::string deleteDialogFor;

    std::optional<toolui::Thumbnail> thumbnail(const std::string& key) override {
        const BrowserFile* f = browser ? find_file(browser->listing, key) : nullptr;
        if (!f || f->type != "texture" || f->size >= kThumbnailBytes) return std::nullopt;
        const ThumbnailPicture* p = thumbs.get(key, file_stamp(*f), side);
        if (!p) return std::nullopt;
        toolui::Thumbnail out;
        out.view = p->view;
        out.size = Vec2{float(p->width), float(p->height)};
        out.nearest = std::max(p->width, p->height) <= side;  // pixel art keeps its pixels
        return out;
    }
};

namespace {

FilesPanel& files_panel(std::shared_ptr<FilesPanel>& slot) {
    if (!slot) slot = std::make_shared<FilesPanel>();
    return *slot;
}

}  // namespace

void Editor::project_files_changed() {
    projBrowser_.stale = true;
    projBrowser_.recipesDirty = true;
    forget_script_check();  // the Export window's check of the scripts reads them again
}

void Editor::files_panel_follow(const AssetMove& move) {
    ProjectBrowser& pb = projBrowser_;
    FilesPanel& panel = files_panel(files_);
    const auto to = [&](const std::string& path) {
        const std::string now = path.empty() ? std::string() : move.moved_to(path);
        return now.empty() ? path : now;
    };
    // The same files stay selected, under their new names, and the panel shows the one the cursor is on.
    toolui::KeySet::Set keys;
    for (const std::string& key : panel.view.keys) keys.insert(to(key));
    const std::string cursor = to(panel.view.cursor);
    const bool followed = cursor != panel.view.cursor;
    panel.view.keys = toolui::KeySet(std::move(keys));
    panel.view.cursor = panel.view.anchor = cursor;
    pb.selected = to(pb.selected);
    panel.seenSelected = to(panel.seenSelected);
    if (followed) panel.reveal = cursor;

    pb.query.folder = to(pb.query.folder);
    if (followed && !pb.query.folder.empty() && !cursor.starts_with(pb.query.folder + "/"))
        pb.query.folder = folder_of(cursor);
    std::set<std::string, std::less<>> open;
    for (const std::string& key : panel.open.flipped()) open.insert(key == kRootFolder ? key : to(key));
    panel.open.restore(std::move(open));
    for (std::string up = folder_of(pb.query.folder); !up.empty(); up = folder_of(up)) panel.open.set(up, true, false);
    panel.folderView.clear();
    pb.scanJob.cancel();  // one that started before the move would not know the new folders
}

toolui::DropVerdict Editor::move_verdict(const toolui::DragData& data, const std::string& folder) const {
    using toolui::operator""_k;
    if (!move_into_args(drag_sources(data), folder)) return toolui::drop_refuse();  // there already, or into itself
    if (play_ != PlayState::Edit) return toolui::drop_refuse("editor.files.movePlaying"_k);
    if (filesMove_) return toolui::drop_refuse("editor.files.moveBusy"_k);
    return toolui::drop_accept();
}

toolui::DropVerdict Editor::prefab_verdict(const toolui::DragData& data, const std::string& folder) const {
    using toolui::operator""_k;
    if (data.kind != "entity" || !data.data.is_string()) return toolui::drop_refuse();
    if (play_ != PlayState::Edit) return toolui::drop_refuse("editor.files.prefabPlaying"_k);
    const std::string id = data.data.get<std::string>();
    if (selection_.size() > 1 && selection_.contains(id)) return toolui::drop_refuse("editor.files.prefabOne"_k);
    const std::string path = prefab_path_in(folder, id);
    if (find_file(projBrowser_.listing, path))
        return toolui::drop_refuse(toolui::Text("editor.files.prefabExists"_k, Json::object({{"path", path}})));
    return toolui::drop_accept();
}

void Editor::save_prefab_into(const toolui::DragData& data, const std::string& folder) {
    if (!data.data.is_string() || !engine_) return;
    const std::string id = data.data.get<std::string>(), path = prefab_path_in(folder, id);
    const Json args = Json::object({{"id", id}, {"path", path}});
    std::string err;
    if (!edit_command("proj:prefab", "prefab.save", args, &err).ok) {
        notify(toolui::Text("editor.files.say.couldNotSaveThePrefab"_k, Json{{"err", err}}), 2);
        return;
    }
    // Undo deletes the file, unless something else wrote it since.
    Json remove = Json::object({{"path", path}});
    const CommandResult written = engine_->commands().call("fs.read", remove);
    if (written.ok && written.result.contains("revision")) remove["expectedRevision"] = written.result["revision"];
    if (undo_.push_command({{.cmd = "prefab.save", .args = args}}, {{.cmd = "fs.delete", .args = remove}}, false,
                           CoalesceMode::Replace))
        redo_.clear();
    lastEditKey_.clear();
    lastEditKind_ = UndoEntry::Kind::Command;
    project_files_changed();
    notify(toolui::Text("editor.files.say.saved"_k, Json{{"path", path}}));
}

// Every frame: what the jobs finished is taken and what is due is started. Nothing here reads a file.
void Editor::poll_files() {
    ProjectBrowser& pb = projBrowser_;
    if (!engine_ || projectDir_.empty()) return;
    poll_files_move();
    FilesPanel& panel = files_panel(files_);
    if (pb.project != projectDir_ || panel.project != projectDir_) {  // another project, or a new engine
        pb = ProjectBrowser{};
        pb.project = projectDir_;
        panel.project = projectDir_;
        panel.browser = panel.rows.browser = panel.hits.browser = panel.folders.browser = &pb;
        panel.rows.words = panel.folders.words = &menu_words();
        panel.thumbs.clear();
        panel.rows.forget();
        panel.view = {};
        panel.folderView = {};
        panel.open.clear();
        panel.open.set(kRootFolder, true, false);
        panel.seenSelected.clear();
        panel.menu.clear();
        panel.renameAsk.clear();
        panel.rows.shown.clear();
        panel.rows.row.clear();
        FileThumbnails::Textures textures;
        textures.make = [](const Image& image, std::uint32_t& texture, std::uint32_t& view) {
            return ui::make_texture(image.width, image.height, image.rgba.data(), texture, view);
        };
        textures.drop = [this](std::uint32_t texture, std::uint32_t view) {
            retiredTextures_.push_back({uiFrame_, texture, view});  // this frame may still draw it
        };
        const std::filesystem::path root(projectDir_);
        panel.thumbs.set_functions(std::move(textures), [root, limits = import_limits()](const std::string& path) {
            std::error_code ec;
            const std::filesystem::path file = root / fs::path_from_utf8(path);
            const auto size = std::filesystem::file_size(file, ec);
            if (ec || size == 0 || size > kPictureFile) return Image{};
            std::ifstream in(file, std::ios::binary);
            std::vector<std::uint8_t> bytes(static_cast<std::size_t>(size));
            if (!in.read(reinterpret_cast<char*>(bytes.data()), std::streamsize(bytes.size()))) return Image{};
            Result<Image> image = decode_image(bytes.data(), bytes.size(), limits, path);
            return image ? std::move(*image) : Image{};
        });
    }
    const bool shown = shell_ && shell_->shown("project");
    bool changed = false;
    if (!shown) pb.windowFocused = false;
    if (panel.focusSeen != focusReturns_) {  // the window is back: the files may have changed meanwhile
        panel.focusSeen = focusReturns_;
        pb.stale = true;
    }

    if (pb.scanJob.ready()) {
        ProjectSnapshot got = pb.scanJob.take();
        std::swap(pb.listing, got.listing);
        std::swap(pb.tree, got.tree);
        std::swap(pb.folders, got.folders);
        std::swap(pb.index, got.index);
        std::swap(pb.staleList, got.stale);
        std::swap(pb.names, got.names);
        pb.inputsStamp = std::move(got.inputsStamp);
        pb.scanned = true;
        pb.recipesLoaded = true;
        ++pb.revision;
        ++pb.scans;
        if (!pb.query.folder.empty() && !pb.folders.count(pb.query.folder)) pb.query.folder.clear();
        // The old read is freed off this thread: tens of thousands of strings.
        jobs::submit("editor.files.release", [old = std::make_shared<ProjectSnapshot>(std::move(got))] {});
        changed = true;
    }
    if ((shown || pb.wanted) && !pb.scanJob.valid() &&
        (pb.stale || !pb.scanned || pb.kindsRevision != file_kinds_revision())) {
        pb.kindsRevision = file_kinds_revision();
        pb.stale = false;
        pb.wanted = false;
        pb.recipesDirty = false;  // the read has the recipes too
        pb.scanJob.start("files scan", [dir = projectDir_, kinds = file_kinds()](const std::atomic<bool>& cancel) {
            return read_project(dir, *kinds, cancel);
        });
    }

    // Has a recipe input changed on disk (a source .svg or .anim.js saved)? Also while the panel is closed, once a
    // second at most: a stat per input, the hashes only when one changed.
    if (pb.watchJob.ready()) {
        RecipeCheck got = pb.watchJob.take();
        if (got.changed) {
            const bool first = !pb.recipesLoaded;
            pb.listing.recipes = std::move(got.recipes);
            pb.staleList = std::move(got.stale);
            pb.inputsStamp = std::move(got.stamp);
            pb.recipesLoaded = true;
            if (!first) pb.stale = true;
            ++pb.revision;
            changed = true;
        }
    }
    if (!pb.watchJob.valid() && !pb.scanJob.valid() && files_due(pb.inputsPolled, pb.inputsSeen, 1.0)) {
        const bool reread = pb.recipesDirty || !pb.recipesLoaded;
        pb.recipesDirty = false;
        pb.watchJob.start_quiet(
            "files recipes",
            [dir = projectDir_, known = pb.listing.recipes, stamp = pb.inputsStamp, reread](const std::atomic<bool>&) {
                return check_recipes(dir, known, stamp, reread);
            },
            [](const RecipeCheck& got) { return got.changed; });
    }

    if (shown) changed = poll_files_meaning() || changed;
    changed = panel.thumbs.pump() || changed;
    if (changed && shell_) {
        shell_->ui().invalidate();
        wake_in(0.0, "files");
    }
}

// "Meaning": one search at a time on its own thread, started a moment after the last key and again when the query, the
// type or the listing changes; the answer shows when it is for what is typed now.
bool Editor::poll_files_meaning() {
    ProjectBrowser& pb = projBrowser_;
    const std::string query(trim(pb.query.search));
    if (!pb.byMeaning || query.empty()) {
        if (pb.meaningJob.valid()) pb.meaningJob.cancel();
        const bool had = !pb.meaningKey.empty();
        pb.meaningKey.clear();
        pb.meaningReady = false;
        return had;
    }
    bool changed = false;
    const std::string key = query + '\x1f' + pb.query.type + '\x1f' + std::to_string(pb.scans);
    if (key != pb.meaningKey) {
        pb.meaningKey = key;
        pb.meaningReady = false;
        pb.meaningStarted = false;
        pb.meaningJob.cancel();
        pb.meaningStart = time_ + 0.2;
        changed = true;
    }
    if (!pb.meaningStarted && time_ >= pb.meaningStart) {
        pb.meaningStarted = true;
        pb.meaningJob.start(projectDir_, query, pb.query.type);
    } else if (!pb.meaningStarted) {
        wake_in(pb.meaningStart - time_, "search");  // the pause after the last key
    }
    if (pb.meaningJob.ready()) {
        MeaningResult got = pb.meaningJob.take();
        if (got.query == query && got.type == pb.query.type) {
            pb.meaning = std::move(got);
            pb.meaningReady = true;
            changed = true;
        }
    }
    return changed;
}

bool Editor::files_busy() const {
    const ProjectBrowser& pb = projBrowser_;
    // A read that has ended is still to be picked up by the next frame: the list is not up to date before.
    return pb.scanJob.valid() || pb.meaningJob.running() || files_move_running() || (files_ && files_->thumbs.busy());
}

void Editor::declare_files_panel() {
    toolui::Ui& ui = shell_->ui();
    FilesPanel& panel = files_panel(files_);
    panel.nodes.clear();
    ProjectBrowser& pb = projBrowser_;
    if (!engine_ || panel.project != projectDir_) return;
    const std::string area = ui.child_id("");  // "<the panel's body>/"
    const bool focused = ui.focus().starts_with(area);
    if (focused && !pb.windowFocused) pb.stale = true;  // coming back to the panel: the files may have changed
    pb.windowFocused = focused;
    panel.side = std::clamp(int(kTile * ui.scale()), 64, FileThumbnails::kTileSide);
    BrowserQuery& q = pb.query;
    const bool recording = at_recording();
    const auto note = [&](std::string name, std::string node) {
        if (recording) panel.nodes.emplace_back(std::move(name), std::move(node));
    };

    // ---- toolbar
    ui.row("top", toolui::Layout{.gap = toolui::Space::X4,
                                 .paddingX = toolui::Space::X4,
                                 .paddingY = toolui::Space::X4,
                                 .align = toolui::Align::Center,
                                 .wrap = true});
    {
        toolui::ButtonProps refresh;
        refresh.name = "editor.files.refresh"_k;
        refresh.icon = toolui::Icon::Refresh;
        refresh.tooltip = "editor.files.refreshTip"_k;
        note("proj:refresh", ui.child_id("refresh"));
        if (toolui::button(ui, "refresh", refresh).clicked) pb.stale = true;

        // Regenerate: the selected made asset, else every stale one (assets.regenerate).
        const AssetRecipeStatus* sel = recipe_of_file(pb.listing, pb.selected);
        const bool canSel = sel && sel->missing.empty();
        toolui::ButtonProps again;
        again.name = canSel
                         ? toolui::Text("editor.files.regenerate"_k)
                         : toolui::Text("editor.files.regenerateStale"_k, Json::object({{"n", pb.staleList.size()}}));
        again.enabled = canSel || !pb.staleList.empty();
        again.tooltip = canSel                 ? "editor.files.regenerateTip"_k
                        : pb.staleList.empty() ? "editor.files.regenerateNoneTip"_k
                                               : "editor.files.regenerateStaleTip"_k;
        again.reason = "editor.files.regenerateNoneTip"_k;
        note("proj:regenerate", ui.child_id("regenerate"));
        if (toolui::button(ui, "regenerate", again).clicked)
            regenerate_assets(canSel ? Json::object({{"path", pb.selected}}) : Json::object({{"stale", true}}));

        // A new file of a project's own editor, in the folder shown.
        if (projectWindows_ && !projectWindows_->new_files().empty()) {
            toolui::ButtonProps fresh;
            fresh.name = toolui::Text("editor.files.say.new"_k);
            fresh.icon = toolui::Icon::Add;
            note("proj:new", ui.child_id("new"));
            const std::string newId = ui.child_id("new");
            if (toolui::button(ui, "new", fresh).clicked) {
                panel.menu = new_file_items(q.folder);
                panel.menuAt = {};
                panel.menuAt.rect = ui.last_rect(newId);
                panel.menuKeyboard = false;
            }
        }

        if (panel.typesRevision != file_kinds_revision() + 1) {
            panel.typesRevision = file_kinds_revision() + 1;
            panel.types.clear();
            for (const std::string& t : file_type_filters(*file_kinds()))
                panel.types.push_back({.key = t, .name = toolui::literal_text(t)});
        }
        const std::vector<toolui::DropOption>& types = panel.types;
        toolui::DropDownProps type;
        type.name = "editor.files.type"_k;
        type.options = types;
        type.revision = panel.typesRevision;
        type.value = q.type;
        type.tooltip = "editor.files.typeTip"_k;
        type.layout.width = 110.0f;
        note("proj:type", ui.child_id("type"));
        if (recording)
            for (const toolui::DropOption& t : types)
                note("proj:type:" + t.key, ui.child_id("type.list") + "/rows/o:" + t.key);
        if (const toolui::DropDownResult r = toolui::drop_down(ui, "type", type); r.changed) q.type = r.value;

        toolui::TextFieldProps search;
        search.name = "editor.files.search"_k;
        search.value = q.search;
        search.placeholder = pb.byMeaning ? "editor.files.describeHint"_k : "editor.files.searchHint"_k;
        search.search = true;
        search.reportsEdits = false;
        search.tooltip = "editor.files.searchTip"_k;
        search.layout.grow = 1.0f;
        search.layout.minWidth = 140.0f;
        note("proj:search", ui.child_id("search"));
        const toolui::TextFieldResult typed = toolui::text_field(ui, "search", search);
        if (typed.changed || typed.value != q.search) q.search = typed.value;

        toolui::CheckboxProps meaning;
        meaning.name = "editor.files.meaning"_k;
        meaning.value = pb.byMeaning ? toolui::CheckState::On : toolui::CheckState::Off;
        meaning.tooltip = "editor.files.meaningTip"_k;
        note("proj:meaning", ui.child_id("meaning"));
        if (const toolui::CheckResult r = toolui::checkbox(ui, "meaning", meaning); r.changed) pb.byMeaning = r.checked;

        std::vector<toolui::DropOption> sorts = {{.key = "name", .name = "editor.files.sortName"_k},
                                                 {.key = "type", .name = "editor.files.sortType"_k},
                                                 {.key = "size", .name = "editor.files.sortSize"_k}};
        static constexpr const char* kSorts[] = {"name", "type", "size"};
        toolui::DropDownProps sort;
        sort.name = "editor.files.sort"_k;
        sort.options = sorts;
        sort.value = kSorts[int(q.sort)];
        sort.tooltip = "editor.files.sortTip"_k;
        sort.layout.width = 90.0f;
        note("proj:sort", ui.child_id("sort"));
        if (const toolui::DropDownResult r = toolui::drop_down(ui, "sort", sort); r.changed)
            q.sort = r.value == "type" ? BrowserSort::Type : r.value == "size" ? BrowserSort::Size : BrowserSort::Name;

        toolui::CheckboxProps desc;
        desc.name = "editor.files.descending"_k;
        desc.value = q.descending ? toolui::CheckState::On : toolui::CheckState::Off;
        desc.tooltip = "editor.files.descendingTip"_k;
        note("proj:desc", ui.child_id("desc"));
        if (const toolui::CheckResult r = toolui::checkbox(ui, "desc", desc); r.changed) q.descending = r.checked;
    }
    ui.close();

    const std::string meaningQuery(trim(q.search));
    const bool meaningOn = pb.byMeaning && !meaningQuery.empty();

    static const std::set<std::string, std::less<>> kNoMarks;
    const std::set<std::string, std::less<>>& marks = projectWindows_ ? projectWindows_->unsaved_files() : kNoMarks;
    if (panel.rows.unsaved != marks) {
        panel.rows.unsaved = marks;
        ++panel.rows.changes;
    }
    panel.rows.answer(meaningOn);  // only when the read or the question changed
    std::string hitsFor = pb.meaningKey + (pb.meaningReady ? "+" : "-");
    if (hitsFor != panel.hitsFor) {
        panel.hitsFor = std::move(hitsFor);
        ++panel.hits.changes;
    }

    // ---- counts
    ui.row("counts", toolui::Layout{.paddingX = toolui::Space::X4});
    {
        toolui::LabelProps count;
        count.dim = true;
        if (!meaningOn) {
            const Json n = Json::object({{"count", panel.rows.shown.size()}, {"limit", kMaxProjectFiles}});
            count.text = !pb.scanned            ? toolui::Text("editor.files.reading"_k)
                         : pb.listing.truncated ? toolui::Text("editor.files.countCut"_k, n)
                                                : toolui::Text("editor.files.count"_k, n);
        } else if (!pb.meaningReady) {
            count.text = "editor.files.searching"_k;
        } else if (!pb.meaning.error.empty()) {
            count.text = toolui::Text("editor.files.cannotSearch"_k, Json::object({{"why", pb.meaning.error}}));
        } else {
            count.text =
                toolui::Text(pb.meaning.pending > 0 ? "editor.files.matchesPending"_k : "editor.files.matches"_k,
                             Json::object({{"count", pb.meaning.matches}}));
        }
        note("proj:count", ui.child_id("count"));
        toolui::label(ui, "count", count);
    }
    ui.close();

    // ---- folders | files
    const Rect body = ui.last_rect(area.substr(0, area.size() - 1));
    const float scale = ui.scale() > 0.0f ? ui.scale() : 1.0f;
    toolui::SplitterProps split;
    split.name = "editor.files.split"_k;
    if (panel.treeWidth <= 0.0f && body.w > 0.0f) panel.treeWidth = std::clamp(body.w / scale * 0.22f, 130.0f, 240.0f);
    split.size = panel.treeWidth > 0.0f ? panel.treeWidth : 180.0f;  // another width asked for would undo a drag
    split.min = 100.0f;
    split.minOther = 160.0f;
    split.layout.grow = 1.0f;

    std::string treeId, gridId;
    toolui::ListResult files, folders;
    const std::shared_ptr<const assets::Sheet> sheet =
        !pb.selected.empty() && asset_type_of(pb.selected) == "texture" ? assets::sheet(pb.selected) : nullptr;
    if (!sheet) {
        sheetPreviewFrame_ = -1;
        if (!panel.sheetShown.empty()) panel.thumbs.release(std::exchange(panel.sheetShown, {}), true);
    }

    const std::string wantedFolder = q.folder.empty() ? std::string(kRootFolder) : q.folder;
    if (!panel.folderView.contains(wantedFolder)) panel.folderView.select(wantedFolder);
    if (pb.selected != panel.seenSelected) {  // chosen elsewhere (a command, another panel): the grid shows it
        panel.seenSelected = pb.selected;
        if (pb.selected.empty())
            panel.view.clear();
        else
            panel.view.select(pb.selected);
        panel.reveal = pb.selected;
    }

    toolui::splitter(
        ui, "split", split,
        [&] {
            toolui::TreeProps tree;
            tree.name = "editor.files.folders"_k;
            tree.model = &panel.folders;
            tree.selection = &panel.folderView;
            tree.open = &panel.open;
            tree.multiple = false;
            tree.content = [&](toolui::Ui& u, const toolui::RowInfo& row) {
                toolui::LabelProps name;
                name.text = toolui::literal_text(row.text);
                name.layout.grow = 1.0f;
                name.layout.minWidth = 0.0f;
                note("proj:folder:" + (row.key == kRootFolder ? std::string() : row.key), u.child_id("name"));
                toolui::label(u, "name", name);
                if (const FolderNode* n = panel.folders.node(row.key)) {
                    toolui::LabelProps count;
                    count.text = toolui::literal_text(std::to_string(n->fileCount));
                    count.dim = true;
                    toolui::label(u, "count", count);
                }
            };
            tree.layout.grow = 1.0f;
            tree.dropBetween = false;
            tree.drag = folder_drag;
            tree.accept = [&](const toolui::DragData& data, const toolui::DropPlace& place) {
                const std::string folder = place.key == kRootFolder ? std::string() : place.key;
                return data.kind == "entity" ? prefab_verdict(data, folder) : move_verdict(data, folder);
            };
            tree.renamable = true;
            tree.renameCheck = [&](const toolui::Rename& r) { return rename_problem(pb, r.key, true, r.value); };
            if (!panel.renameAsk.empty() && panel.renameFolder) tree.rename = std::exchange(panel.renameAsk, {});
            treeId = ui.child_id("folders");
            folders = toolui::tree(ui, "folders", tree);
        },
        [&] {
            const std::string rightId = ui.child_id("right");
            ui.column("right", toolui::Layout{.minHeight = 0.0f, .grow = 1.0f});
            if (meaningOn) {
                if (!pb.meaningReady || !pb.meaning.error.empty() || pb.meaning.hits.empty()) {
                    toolui::LabelProps say;
                    say.wrap = true;
                    say.dim = true;
                    say.layout.paddingX = toolui::Space::X4;
                    say.layout.grow = 1.0f;
                    if (!pb.meaningReady)
                        say.text = toolui::Text("editor.files.searchingFor"_k, Json::object({{"query", meaningQuery}}));
                    else if (!pb.meaning.error.empty())
                        say.text = toolui::literal_text(pb.meaning.error);
                    else
                        say.text = toolui::Text("editor.files.noHits"_k, Json::object({{"query", meaningQuery}}));
                    note("proj:status", ui.child_id("status"));
                    toolui::label(ui, "status", say);
                } else {
                    gridId = ui.child_id("ranked");
                    toolui::ListProps list;
                    list.name = "editor.files.results"_k;
                    list.model = &panel.hits;
                    list.selection = &panel.view;
                    list.multiple = false;
                    list.typeToFind = true;
                    list.layout.grow = 1.0f;
                    list.drag = file_drag;
                    list.content = [&](toolui::Ui& u, const toolui::RowInfo& row) {
                        const auto i = panel.hits.index_of(row.key);
                        if (!i) return;
                        const MeaningHit& hit = panel.hits.hit(*i);
                        const BrowserFile* f = find_file(pb.listing, row.key);
                        toolui::PictureProps picture;
                        picture.name = toolui::literal_text(file_name_of(row.key));
                        picture.size = Vec2{1.0f, 1.0f};
                        picture.layout.width = picture.layout.height = kRankedPicture;
                        picture.layout.shrink = 0.0f;
                        if (f) {
                            if (const std::optional<toolui::Thumbnail> t = panel.thumbnail(row.key)) {
                                picture.view = t->view;
                                picture.size = t->size;
                                picture.nearest = t->nearest;
                            }
                        }
                        toolui::picture(u, "picture", picture);
                        u.column("text", toolui::Layout{.minWidth = 0.0f, .grow = 1.0f});
                        note("proj:file:" + row.key, u.child_id("path"));
                        u.text("path", toolui::literal_text(row.key),
                               toolui::TextLook{.elide = render::UiTextElide::End});
                        char score[32];
                        std::snprintf(score, sizeof score, "%.1f  ", hit.score);
                        toolui::LabelProps why;
                        why.text = toolui::literal_text(score + hit.why);
                        why.dim = true;
                        toolui::label(u, "why", why);
                        if (!hit.caption.empty()) {
                            toolui::LabelProps caption;
                            caption.text = toolui::literal_text(hit.caption);
                            caption.dim = true;
                            toolui::label(u, "caption", caption);
                        }
                        u.close();
                    };
                    files = toolui::list(ui, "ranked", list);
                }
            } else {
                gridId = ui.child_id("grid");
                toolui::GridProps grid;
                grid.name = "editor.files.files"_k;
                grid.model = &panel.rows;
                grid.selection = &panel.view;
                grid.tile = kTile;
                grid.thumbnails = &panel;
                grid.multiple = true;
                grid.renamable = true;
                grid.renameCheck = [&](const toolui::Rename& r) { return rename_problem(pb, r.key, false, r.value); };
                if (!panel.renameAsk.empty() && !panel.renameFolder) grid.rename = std::exchange(panel.renameAsk, {});
                grid.placeholder = !pb.scanned                ? "editor.files.reading"_k
                                   : pb.listing.files.empty() ? "editor.files.noFiles"_k
                                                              : "editor.files.noMatch"_k;
                grid.drag = file_drag;
                grid.dropInto = true;
                grid.accept = [&](const toolui::DragData& data, const toolui::DropPlace&) {
                    return prefab_verdict(data, q.folder);
                };
                grid.layout.grow = 1.0f;
                if (!panel.reveal.empty() && panel.rows.index_of(panel.reveal))
                    ui.reveal(gridId, std::exchange(panel.reveal, {}));
                files = toolui::grid(ui, "grid", grid);
            }
            if (sheet) {
                const float h = std::clamp(ui.last_rect(rightId).h / scale * 0.55f, 96.0f, 150.0f);
                declare_sheet_preview(pb.selected, *sheet, h);
            }
            ui.close();
        });

    if (recording && !meaningOn && !gridId.empty())
        for (std::size_t i = files.first; i < files.first + files.declared && i < panel.rows.count(); ++i)
            note("proj:file:" + panel.rows.key(i), toolui::view_row_id(gridId, panel.rows.key(i)));

    if (folders.dropped) {
        const std::string& key = folders.dropped->place.key;
        const std::string folder = key == kRootFolder ? std::string() : key;
        const toolui::DragData& data = folders.dropped->data;
        if (data.kind == "entity")
            save_prefab_into(data, folder);
        else if (std::optional<Json> args = move_into_args(drag_sources(data), folder))
            start_files_move(std::move(*args));
    }
    if (files.dropped) save_prefab_into(files.dropped->data, q.folder);
    for (const std::optional<toolui::Rename>* renamed : {&folders.renamed, &files.renamed})
        if (*renamed && (*renamed)->value != file_name_of((*renamed)->key))
            start_files_move(rename_args((*renamed)->key, (*renamed)->value));
    if (folders.changed && !panel.folderView.cursor.empty())
        q.folder = panel.folderView.cursor == kRootFolder ? std::string() : panel.folderView.cursor;
    if (files.changed) {
        const toolui::KeySet& chosen = panel.view.keys;  // the cursor may sit on a row that was just let go
        pb.selected = panel.seenSelected = chosen.contains(panel.view.cursor) ? panel.view.cursor
                                           : chosen.empty()                   ? std::string()
                                                                              : *chosen.begin();
    }
    if (files.context && !files.context->empty()) {
        pb.selected = panel.seenSelected = *files.context;
        if (panel.view.contains(*files.context))
            panel.view.cursor = *files.context;  // one of several: they stay, to be dragged together
        else
            panel.view.select(*files.context);
    }

    // A press gives the keyboard to what was pressed (the views do not take it by themselves), and so does the panel's
    // tab picked in the dock.
    const bool picked = shell_->take_keys("project") && !ui.focus().starts_with(area);
    const bool typing = !files.renameField.empty() || !folders.renameField.empty();  // the field has the keys
    if (!typing && (files.clicked || files.changed || files.activated || files.context || (picked && !gridId.empty())))
        ui.set_focus(gridId);
    else if (!typing && (folders.clicked || folders.changed || folders.context || picked))
        ui.set_focus(treeId);

    if (files.activated) {
        // A result of the search by meaning may not be in the listing (past its limit, or made after the last read).
        if (const BrowserFile* f = find_file(pb.listing, *files.activated))
            open_project_file(std::string(f->path), std::string(f->type));
        else if (meaningOn)
            open_project_file(*files.activated, file_type_of(*file_kinds(), *files.activated));
    }
    if (files.remove.size() > 1)
        notify("editor.files.say.deleteRemovesOneFileAt"_k, 1);
    else if (!files.remove.empty())
        pb.deleteAsk = files.remove.front();

    const auto open_menu = [&](const std::string& viewId, const std::string& key) {
        panel.menuKeyboard = false;
        panel.menuAt = {};
        const Rect at = ui.last_rect(toolui::view_row_id(viewId, key));
        const std::optional<Vec2> pointer = ui.pointer();
        if (pointer && at.contains(*pointer)) {  // at the pointer, unless the keyboard asked for it
            panel.menuAt.rect = Rect{pointer->x, pointer->y, 1.0f, 1.0f};
        } else {
            panel.menuAt.rect = at;
            panel.menuKeyboard = true;
        }
        ui.invalidate();
    };
    if (files.context && !files.context->empty()) {
        panel.menu = file_menu_items(*files.context);
        if (projectWindows_) {  // the project's own (tools/actions), for the file or for all that are selected with it
            ActionTarget target{{}, {*files.context}, true};
            if (panel.view.contains(*files.context))
                target.paths.assign(panel.view.keys.begin(), panel.view.keys.end());
            std::vector<menus::Item> own = projectWindows_->action_items("files", target);
            if (!own.empty()) panel.menu.push_back(menus::separator());
            std::move(own.begin(), own.end(), std::back_inserter(panel.menu));
        }
        open_menu(gridId, *files.context);
    } else if (folders.context && !folders.context->empty() && panel.folders.can_rename(*folders.context)) {
        panel.menu = {rename_menu_item(*folders.context, true)};
        std::vector<menus::Item> fresh = new_file_items(*folders.context);
        std::move(fresh.begin(), fresh.end(), std::back_inserter(panel.menu));
        open_menu(treeId, *folders.context);
    }
    if (!panel.menu.empty()) {
        toolui::PopupMenuProps popup;
        popup.name = "editor.files.menu"_k;
        popup.items = panel.menu;
        popup.where = panel.menuAt;
        popup.keyboard = panel.menuKeyboard;
        if (toolui::popup_menu(ui, "menu", popup).closed) {
            panel.menu.clear();
            ui.invalidate();
        }
    }

    if (ui.focus().starts_with(area)) {
        filesFocusFrame_ = uiFrame_;
    }
    panel.thumbs.end_build();                  // tiles that no longer show (a grid left out, a folder left) let go
    if (panel.thumbs.pump()) ui.invalidate();  // what this build asked for is read now, not a frame later
}

std::vector<menus::Item> Editor::new_file_items(const std::string& folder) {
    std::vector<menus::Item> out;
    if (!projectWindows_) return out;
    const std::string into = folder == kRootFolder ? std::string() : folder;
    for (const auto& [editor, kind] : projectWindows_->new_files()) {
        menus::Item item =
            files_item(menu_words(), "", toolui::Text("editor.files_panel.say.new"_k, Json{{"kind", kind}}),
                       [this, name = editor, into] {
                           if (!projectWindows_) return;
                           if (const std::string refused = projectWindows_->create_file(name, into); !refused.empty())
                               notify(toolui::literal_text(refused), 2);
                           shell_->ui().invalidate();
                       });
        item.key = item.atName = "proj:new:" + editor;
        out.push_back(std::move(item));
    }
    return out;
}

menus::Item Editor::rename_menu_item(const std::string& key, bool folder) {
    menus::Item item = files_item(menu_words(), "proj:ctx:rename", toolui::Text("editor.files_panel.say.rename"_k),
                                  [this, key, folder] {
                                      FilesPanel& panel = files_panel(files_);
                                      panel.renameAsk = key;
                                      panel.renameFolder = folder;
                                      shell_->ui().invalidate();
                                  });
    item.shortcut = "F2";
    return item;
}

std::vector<menus::Item> Editor::file_menu_items(const std::string& path) {
    std::vector<menus::Item> out;
    ProjectBrowser& pb = projBrowser_;
    const BrowserFile* f = find_file(pb.listing, path);  // null: a search result the listing does not have
    const std::string type = f ? f->type : file_type_of(*file_kinds(), path);
    out.push_back(files_item(menu_words(), "proj:ctx:reveal",
                             toolui::Text("editor.files_panel.say.showIn"_k, Json{{"app", file_manager_name()}}),
                             [this, path] {
                                 const std::string err = reveal_in_file_manager(projectDir_ + "/" + path);
                                 if (!err.empty()) notify(toolui::literal_text(err), 1);
                             }));
    out.push_back(files_item(menu_words(), "proj:ctx:copy", toolui::Text("editor.files_panel.say.copyPath"_k),
                             [path] { clipboard_set_text(path.c_str()); }));
    if (f && !(pb.byMeaning && !trim(pb.query.search).empty())) out.push_back(rename_menu_item(path, false));
    if (const AssetRecipeStatus* recipe = recipe_of_file(pb.listing, path)) {
        menus::Item again =
            files_item(menu_words(), "proj:ctx:regenerate", toolui::Text("editor.files_panel.say.regenerate"_k),
                       [this, path] { regenerate_assets(Json::object({{"path", path}})); });
        again.enabled = recipe->missing.empty();
        if (!again.enabled)
            again.reason = menu_words().resolve(
                toolui::Text("editor.files_panel.say.inputNoLongerExists"_k,
                             Json{{"front", recipe->missing.front()}, {"command", recipe->command}}));
        out.push_back(std::move(again));
    }
    // The art actions of this file type (files_actions.cpp): each opens a dialog with the command's options.
    for (const BrowserAction act : browser_actions(path)) {
        menus::Item item = files_item(menu_words(), "", browser_action_label(act), [this, act, path] {
            open_browser_action(act, path);
            shell_->ui().invalidate();
        });
        item.key = item.atName = std::string("proj:ctx:") + browser_action_track(act);
        item.enabled = !browserAct_.running;
        item.reason = menu_words().resolve("editor.files_panel.say.anotherArtActionIsStillRunning"_k);
        out.push_back(std::move(item));
    }
    if (type == "texture")
        out.push_back(files_item(menu_words(), "proj:ctx:checkart", toolui::Text("editor.files_panel.say.checkArt"_k),
                                 [this, path] { open_art_check(path); }));
    out.push_back(menus::separator());
    out.push_back(
        files_item(menu_words(), "proj:ctx:delete", toolui::Text("editor.files_panel.say.delete"_k), [this, path] {
            projBrowser_.deleteAsk = path;
            shell_->ui().invalidate();
        }));
    out.back().shortcut = "Delete";
    return out;
}

// The strip under the files for a selected sprite sheet: a menu of its clips ("(all frames)" first), the clip played the
// way a SpriteAnimator plays it (same fps, loop and pivot, the padding gutter skipped), the frame number and the pivot.
void Editor::declare_sheet_preview(const std::string& path, const assets::Sheet& sheet, float height) {
    toolui::Ui& ui = shell_->ui();
    FilesPanel& panel = *files_;
    if (path != sheetPreviewPath_) {  // another sheet: start with its first clip
        sheetPreviewPath_ = path;
        const std::vector<std::string> choices = sheet_preview_choices(sheet);
        sheetPreviewChoice_ = choices.size() > 1 ? choices[1] : std::string(kAllFrames);
        sheetPreviewStart_ = time_;
    }
    if (panel.sheetShown != path) {
        if (!panel.sheetShown.empty()) panel.thumbs.release(panel.sheetShown, true);
        panel.sheetShown = path;
    }
    const BrowserFile* f = find_file(projBrowser_.listing, path);
    const ThumbnailPicture* tex = f ? panel.thumbs.get(path, file_stamp(*f), kSheetSide) : nullptr;
    ui.row("sheet", toolui::Layout{.height = height,
                                   .gap = toolui::Space::X8,
                                   .paddingX = toolui::Space::X4,
                                   .paddingY = toolui::Space::X4});
    if (!tex || tex->width <= 0 || tex->height <= 0) {
        if (!f || panel.thumbs.failed(path, true))
            ui.text("cannot", toolui::Text("editor.files.cannotShow"_k, Json::object({{"path", path}})));
        sheetPreviewFrame_ = -1;
        ui.close();
        return;
    }
    const float scale = ui.scale() > 0.0f ? ui.scale() : 1.0f;
    const float side = height - 12.0f;
    const SheetPreviewFrame fr =
        sheet_preview_frame(sheet, sheetPreviewChoice_, time_ - sheetPreviewStart_, tex->width, tex->height);
    sheetPreviewFrame_ = fr.frame;
    if (fr.steps > 1 && !fr.ended) preview_in(1.0 / 30.0);
    const float fit = std::min(side / std::max(1.0f, fr.rect.w), side / std::max(1.0f, fr.rect.h));
    const Vec2 size{fr.rect.w * fit, fr.rect.h * fit};
    const Vec2 corner{(side - size.x) * 0.5f, (side - size.y) * 0.5f};

    // The frame on a sunken square, and over it its outline and its pivot.
    toolui::NodeDesc stage;
    stage.role = toolui::Role::Image;
    stage.name = toolui::literal_text(file_name_of(path));
    stage.layout.width = stage.layout.height = side;
    stage.layout.shrink = 0.0f;
    stage.decor.skin = toolui::Skin::Panel;
    ui.open("stage", stage);
    toolui::NodeDesc picture;
    picture.layout.width = size.x;
    picture.layout.height = size.y;
    picture.decor.picture = tex->view;
    picture.decor.pictureSize = Vec2{fr.rect.w, fr.rect.h};
    picture.decor.uv0 = Vec2{fr.rect.x / float(tex->width), fr.rect.y / float(tex->height)};
    picture.decor.uv1 = Vec2{(fr.rect.x + fr.rect.w) / float(tex->width), (fr.rect.y + fr.rect.h) / float(tex->height)};
    picture.decor.nearest = true;
    picture.placed = toolui::Placed{Vec2{corner.x * scale, corner.y * scale}, 1.0f};
    ui.leaf("picture", picture);
    auto marks = std::make_shared<toolui::Canvas>();
    marks->width = marks->height = std::round(side * scale);
    const Color outline = ui.theme().colors[std::size_t(toolui::ColorRole::Focus)];
    const Color cross = ui.theme().colors[std::size_t(toolui::ColorRole::Danger)];
    const Vec2 a{corner.x * scale, corner.y * scale}, b{(corner.x + size.x) * scale, (corner.y + size.y) * scale};
    marks->lines.push_back({{a, Vec2{b.x, a.y}, b, Vec2{a.x, b.y}, a}, outline, scale});
    const Vec2 pivot{a.x + fr.pivot.x * (b.x - a.x), a.y + fr.pivot.y * (b.y - a.y)};
    marks->lines.push_back({{Vec2{pivot.x - 5 * scale, pivot.y}, Vec2{pivot.x + 5 * scale, pivot.y}}, cross, scale});
    marks->lines.push_back({{Vec2{pivot.x, pivot.y - 5 * scale}, Vec2{pivot.x, pivot.y + 5 * scale}}, cross, scale});
    toolui::NodeDesc over;
    over.layout.width = over.layout.height = side;
    over.placed = toolui::Placed{Vec2{}, 1.0f};
    over.canvas = std::move(marks);
    ui.leaf("marks", over);
    ui.close();  // the stage

    ui.column("about", toolui::Layout{.minWidth = 0.0f, .grow = 1.0f, .gap = toolui::Space::X2});
    ui.text("path", toolui::literal_text(path), toolui::TextLook{.elide = render::UiTextElide::End});
    ui.row("clip-row", toolui::Layout{.gap = toolui::Space::X4, .align = toolui::Align::Center});
    std::vector<toolui::DropOption> choices;
    for (const std::string& c : sheet_preview_choices(sheet))
        choices.push_back({.key = c, .name = toolui::literal_text(c)});
    toolui::DropDownProps clip;
    clip.name = "editor.files.clip"_k;
    clip.options = choices;
    clip.value = sheetPreviewChoice_;
    clip.tooltip = "editor.files.clipTip"_k;
    clip.layout.width = 160.0f;
    if (at_recording()) {
        panel.nodes.emplace_back("sheet:clip", ui.child_id("clip"));
        for (const toolui::DropOption& c : choices)
            panel.nodes.emplace_back("sheet:choice:" + c.key, ui.child_id("clip.list") + "/rows/o:" + c.key);
    }
    if (const toolui::DropDownResult r = toolui::drop_down(ui, "clip", clip); r.changed) {
        sheetPreviewChoice_ = r.value;
        sheetPreviewStart_ = time_;
    }
    toolui::ButtonProps restart;
    restart.name = "editor.files.restart"_k;
    if (at_recording()) panel.nodes.emplace_back("sheet:restart", ui.child_id("restart"));
    if (toolui::button(ui, "restart", restart).clicked) sheetPreviewStart_ = time_;
    ui.close();
    ui.text("frame",
            toolui::Text(fr.ended ? "editor.files.frameEnded"_k : "editor.files.frame"_k,
                         Json::object({{"frame", fr.frame}, {"step", fr.step + 1}, {"steps", fr.steps}})),
            toolui::TextLook{.tabular = true});
    char info[128];
    std::snprintf(info, sizeof info, "%dx%d grid, frame %.0fx%.0f px, pivot [%.2f, %.2f] from the top-left",
                  sheet.columns, sheet.rows, double(fr.rect.w), double(fr.rect.h), double(fr.pivot.x),
                  double(fr.pivot.y));
    toolui::LabelProps grid;
    grid.text = toolui::literal_text(info);
    grid.dim = true;
    grid.wrap = true;
    toolui::label(ui, "grid", grid);
    ui.close();  // about
    ui.close();  // the strip
}

// The dialogs of the panel, declared over the whole window: the Delete confirmation and an art action.
void Editor::declare_files_dialogs() {
    if (!shell_ || !files_) return;
    FilesPanel& panel = *files_;
    toolui::Ui& ui = shell_->ui();
    ProjectBrowser& pb = projBrowser_;
    panel.dialogNodes.clear();
    if (!panel.menu.empty() && !shell_->shown("project")) panel.menu.clear();
    declare_browser_action_dialog(panel.dialogNodes);
    if (const std::size_t others = files_move_question()) {
        toolui::DialogProps move;
        move.title = "editor.files.moveTitle"_k;
        move.message = toolui::Text("editor.files.moveAsk"_k, Json::object({{"count", others}}));
        move.buttons = {{.key = "cancel", .name = "editor.files.cancel"_k, .cancel = true},
                        {.key = "move", .name = "editor.files.move"_k}};
        move.layout.width = 440.0f;
        toolui::DialogResult answer = toolui::dialog_begin(ui, "editor/files-move", move);
        toolui::dialog_end(ui, move, answer);
        if (at_recording() && answer.node != toolui::kNoNode) {
            const std::string id(ui.node(answer.node).id);
            panel.dialogNodes.emplace_back("proj:move-cancel", id + "/buttons/cancel");
            panel.dialogNodes.emplace_back("proj:move-confirm", id + "/buttons/move");
        }
        if (!answer.chosen.empty()) {
            answer_files_move(answer.chosen == "move");
            ui.invalidate();
        }
        return;
    }
    if (pb.deleteAsk.empty()) return;

    // What would point nowhere (project.graph): scanned off the UI thread, shown when it is ready.
    if (pb.deleteGraphFor != pb.deleteAsk) {  // start() drops the scan of an older file
        pb.deleteGraphFor = pb.deleteAsk;
        pb.deleteBreaksReady = false;
        pb.deleteJob.start(projectDir_, pb.deleteAsk);
    }
    if (!pb.deleteBreaksReady && pb.deleteJob.ready()) {
        DeleteBreaks got = pb.deleteJob.take();
        if (got.path == pb.deleteAsk) {
            pb.deleteBreaks = std::move(got);
            pb.deleteBreaksReady = true;
        }
    }
    if (!pb.deleteBreaksReady) wake_in(0.1, "files");

    toolui::DialogProps props;
    props.title = "editor.files.deleteTitle"_k;
    props.message = toolui::Text("editor.files.deleteAsk"_k, Json::object({{"path", pb.deleteAsk}}));
    props.buttons = {{.key = "cancel", .name = "editor.files.cancel"_k, .cancel = true},
                     {.key = "delete", .name = "editor.files.delete"_k, .danger = true}};
    props.layout.width = 440.0f;
    toolui::DialogResult dialog = toolui::dialog_begin(ui, "editor/files-delete", props);
    const auto say = [&](std::string_view key, const toolui::Text& text, toolui::ColorRole ink, bool bold = false) {
        toolui::NodeDesc line;
        line.text = text;
        line.look.wrap = true;
        line.look.bold = bold;
        line.decor.ink = ink;
        ui.leaf(key, line);
    };
    say("forever", "editor.files.deleteForever"_k, toolui::ColorRole::Danger);
    if (pb.deleteAsk == scenePath_) say("open", "editor.files.deleteOpenScene"_k, toolui::ColorRole::Text, true);
    if (!pb.deleteBreaksReady) {
        say("checking", "editor.files.deleteChecking"_k, toolui::ColorRole::TextDim);
    } else if (!pb.deleteBreaks.ok) {
        say("failed", "editor.files.deleteUnknown"_k, toolui::ColorRole::TextDim);
    } else if (pb.deleteBreaks.lines.empty() && pb.deleteBreaks.weakLines.empty()) {
        say("free", "editor.files.deleteUnused"_k, toolui::ColorRole::TextDim);
    } else {
        // The assets.json lines only describe the file: they go after the references that break.
        const auto list = [&](const char* key, const toolui::Text& title, const std::vector<std::string>& lines) {
            if (lines.empty()) return;
            say(std::string(key) + ":title", title, toolui::ColorRole::Text, true);
            const std::size_t most = std::min<std::size_t>(lines.size(), 10);
            for (std::size_t i = 0; i < most; ++i)
                say(std::string(key) + ":" + std::to_string(i), toolui::literal_text(lines[i]),
                    toolui::ColorRole::Text);
            if (lines.size() > most)
                say(std::string(key) + ":more",
                    toolui::Text("editor.files.deleteMore"_k, Json::object({{"n", lines.size() - most}})),
                    toolui::ColorRole::TextDim);
        };
        list("broken", "editor.files.deleteBroken"_k, pb.deleteBreaks.lines);
        list("listed", "editor.files.deleteListed"_k, pb.deleteBreaks.weakLines);
    }
    toolui::dialog_end(ui, props, dialog);
    if (at_recording() && dialog.node != toolui::kNoNode) {
        const std::string id(ui.node(dialog.node).id);
        panel.dialogNodes.emplace_back("proj:delete-cancel", id + "/buttons/cancel");
        panel.dialogNodes.emplace_back("proj:delete-confirm", id + "/buttons/delete");
    }
    if (dialog.chosen.empty()) return;
    if (dialog.chosen == "delete") {
        std::string err;
        const CommandResult r = edit_command("proj:delete", "fs.delete", Json::object({{"path", pb.deleteAsk}}), &err);
        if (!r.ok)
            notify(toolui::Text("editor.files.say.couldNotDelete"_k, Json{{"deleteAsk", pb.deleteAsk}, {"err", err}}),
                   2);
        else
            notify(toolui::Text("editor.files.say.deleted"_k, Json{{"deleteAsk", pb.deleteAsk}}));
        if (pb.selected == pb.deleteAsk) pb.selected.clear();
        pb.stale = true;
    }
    pb.deleteAsk.clear();
    pb.deleteGraphFor.clear();
    pb.deleteJob.cancel();
    ui.invalidate();
}

// The autotest's and the agents' handles on the panel, once the frame is built.
void Editor::track_files() {
    if (!at_recording() || !shell_ || !files_ || shell_->stage()) return;
    FilesPanel& panel = *files_;
    toolui::Ui& ui = shell_->ui();
    for (const auto* list : {&panel.nodes, &panel.dialogNodes})
        for (const auto& [name, node] : *list) {
            const toolui::Node* at = ui.find(node);
            if (!at) continue;
            // A row is pressed as a whole: what was noted is a label in it.
            const bool inRow = name.starts_with("proj:folder:") ||
                               (name.starts_with("proj:file:") && at->role != toolui::Role::ListItem);
            if (inRow && at->parent != toolui::kNoNode) {
                at_track_node(name, std::string(ui.node(at->parent).id));
            } else {
                at_track_node(name, node);
            }
            track_browser_action(name);
        }
    at_track_menu(panel.menu);
}

// A file dragged over the view (declare_scene_room calls this as the view's room is declared). A prefab dropped there
// becomes an entity with scene.spawn {prefab, position} and a geometry cache (.fageo) an entity with a GeometryCache that
// plays it: in 2D at the world point under the mouse on the z = 0 plane, in 3D where the mouse ray meets the ground
// (y = 0), else 10 units in front of the camera. It is selected. Other file types are refused (the pointer says so).
void Editor::viewport_drop(toolui::Ui& ui, const toolui::DropHover& over) {
    using toolui::operator""_k;
    if (over.data->kind != "asset" || !over.data->data.is_string() || !engine_) return;
    Renderer* r = engine_->renderer();
    const float scale = dpi_ > 0.0f ? dpi_ : 1.0f;
    const Vec2 at{over.pointer.x / scale - vpImageMin_.x, over.pointer.y / scale - vpImageMin_.y};
    // Only the picture of the game takes it: not the bands around it, a comparison or Play in the whole window.
    if (!r || vpImageFrame_ + 1 < uiFrame_ || at.x < 0.0f || at.y < 0.0f || at.x >= vpImageSize_.x ||
        at.y >= vpImageSize_.y) {
        ui.drop_verdict(toolui::drop_refuse());
        return;
    }
    const std::string path = over.data->data.get<std::string>();
    const std::string type = asset_type_of(path);
    if (type != "prefab" && type != "geometryCache") {
        ui.drop_verdict(toolui::drop_refuse("editor.view.dropOnly"_k));
        return;
    }
    ui.drop_verdict(toolui::drop_accept());
    if (!over.dropped) return;
    const Vec2 design{at.x / vpImageSize_.x * float(r->target_width()),
                      at.y / vpImageSize_.y * float(r->target_height())};
    Json pos;
    if (view_is_flat()) {
        const Vec3 wp = r->view_screen_to_world(design, 0.0f);
        pos = Json::array({wp.x, wp.y});
    } else {
        Vec3 o, d;
        r->view_screen_ray(design, o, d);
        const Vec3 wp = drop_point_3d(o, d);
        pos = Json::array({wp.x, wp.y, wp.z});
    }
    Json args = Json::object({{"prefab", path}, {"position", pos}});
    if (type == "geometryCache") {
        const std::size_t slash = path.find_last_of('/');
        const std::string file = slash == std::string::npos ? path : path.substr(slash + 1);
        args = Json::object({{"name", file.substr(0, file.find_last_of('.'))},
                             {"position", pos},
                             {"components", Json::object({{"GeometryCache", Json::object({{"cache", path}})}})}});
    }
    std::string err;
    CommandResult res = edit_command("proj:spawn:" + std::to_string(uiFrame_), "scene.spawn", args, &err);
    if (!res.ok)
        notify(toolui::Text("editor.files.say.couldNotSpawn"_k, Json{{"path", path}, {"err", err}}), 2);
    else
        select_id(res.result.value("id", std::string()));
}

// What the registry of kinds says opens a file; false when nothing does.
bool Editor::open_project_file(const std::string& path, const std::string& type) {
    if (type == "scene") {
        if (has_unsaved_scene())
            pendingScene_ = path;  // the "Unsaved changes" dialog asks first
        else
            open_scene(path);
        return true;
    }
    const std::shared_ptr<const FileKinds> kinds = file_kinds();
    const FileKind* kind = kind_of_file(*kinds, path);
    if (!kind) return false;
    if (kind->open) return kind->open(path);
    const std::string_view with = kind->opensWith;
    if (with == "image")
        open_image_document(path);
    else if (with == "vector")
        open_vector_document(path);
    else if (with == "music")
        open_music_document(path);
    else if (with == "sound")
        open_sound_document(path);
    else if (with == "particles")
        open_particle_document(path);
    else if (with == "graph" && graph_file_has_graph(projectDir_, path))
        open_graph_document(path);
    else if (with == "timeline")
        open_timeline_document(path);
    else if (with == "voxel")
        open_voxel_document(path);
    else if (with == "level")
        open_level_document(path);
    else if (with == "table")
        open_table_document(path);
    else if (with == "dialogue")
        open_dialogue_document(path);
    else if (with == "model")
        open_model_document(path);
    else if (with == "anim3d" && anim3d_file_is_3d(projectDir_, path))
        open_anim3d_clip(path);
    else if (with == "animgraph")
        open_anim_graph(path, "");
    else
        return false;
    return true;
}

// ------------------------------------------------------------------------------------- recipes (assets.regenerate)
// Runs assets.regenerate and says what it did: one toast with the count, or the first failure. The recipes and the
// files are read again on their jobs.
void Editor::regenerate_assets(const Json& args) {
    std::string err;
    const CommandResult r = edit_command("proj:regen", "assets.regenerate", args, &err);
    ProjectBrowser& pb = projBrowser_;
    pb.stale = true;
    pb.recipesDirty = true;
    pb.inputsPolled = -100;
    if (!r.ok) {
        pb.regenerateError = err;
        notify(toolui::Text("editor.files.say.couldNotRegenerate"_k, Json{{"err", err}}), 2);
        return;
    }
    pb.regenerateError.clear();
    const Json& v = r.result;
    const std::size_t done = v.contains("regenerated") && v["regenerated"].is_array() ? v["regenerated"].size() : 0;
    const std::size_t failed = v.contains("failed") && v["failed"].is_array() ? v["failed"].size() : 0;
    if (failed) {
        const std::string first = v["failed"][0].is_object() && v["failed"][0].contains("error")
                                      ? v["failed"][0]["error"].value("message", "")
                                      : "";
        pb.regenerateError = first;
        notify(toolui::Text("editor.files.say.regeneratedFailed"_k,
                            Json{{"done", done}, {"failed", failed}, {"first", first}}),
               2);
    } else {
        notify(done == 0 ? toolui::Text("editor.files.say.nothingToRegenerate"_k)
                         : toolui::Text("editor.files.say.regenerated"_k, Json{{"count", done}}));
    }
}

// "N assets are out of date  [Regenerate] [Not now]", over the bottom of the window.
void Editor::declare_recipe_notice() {
    ProjectBrowser& pb = projBrowser_;
    if (!engine_ || !shell_ || !files_) return;
    std::erase_if(files_->dialogNodes, [](const auto& node) { return node.first.starts_with("recipe:"); });
    if (pb.project != projectDir_ || pb.staleList.empty()) return;
    if (pb.staleJoinedAt != pb.revision) {
        pb.staleJoinedAt = pb.revision;
        pb.staleJoined.clear();
        for (const std::string& p : pb.staleList) pb.staleJoined += p + ";";
    }
    if (pb.staleJoined == pb.offeredStale) return;
    toolui::Ui& ui = shell_->ui();
    const float scale = dpi_ > 0 ? dpi_ : 1.0f;
    const float lift = disk_update_due() ? 84.0f : 34.0f;
    toolui::NodeDesc box;
    box.role = toolui::Role::Group;
    box.name = "editor.files.noticeName"_k;
    box.layout.direction = toolui::Direction::Column;
    box.layout.gap = toolui::Space::X4;
    box.layout.paddingX = box.layout.paddingY = toolui::Space::X8;
    box.layout.maxWidth = 580.0f;
    box.decor.skin = toolui::Skin::Popup;
    toolui::Overlay where;
    where.rect = Rect{float(sapp_width()) * 0.5f, float(sapp_height()) - lift * scale, 0.0f, 0.0f};
    where.side = toolui::Side::Above;
    where.align = toolui::Align::Center;
    box.overlay = where;
    ui.open("recipe-notice", box);
    const bool recording = at_recording();
    if (recording) files_->dialogNodes.emplace_back("recipe:notice", ui.child_id("text"));
    ui.text("text",
            toolui::Text("editor.files.outOfDate"_k,
                         Json::object({{"count", pb.staleList.size()}, {"first", pb.staleList.front()}})),
            toolui::TextLook{.wrap = true});
    ui.row("buttons", toolui::Layout{.gap = toolui::Space::X4});
    toolui::ButtonProps again;
    again.name = "editor.files.regenerate"_k;
    if (recording) files_->dialogNodes.emplace_back("recipe:regenerate", ui.child_id("regenerate"));
    if (toolui::button(ui, "regenerate", again).clicked) regenerate_assets(Json::object({{"stale", true}}));
    toolui::ButtonProps later;
    later.name = "editor.files.notNow"_k;
    if (recording) files_->dialogNodes.emplace_back("recipe:notnow", ui.child_id("notnow"));
    if (toolui::button(ui, "notnow", later).clicked) {
        pb.offeredStale = pb.staleJoined;  // quiet until the list of stale assets changes
        ui.invalidate();
    }
    ui.close();
    ui.close();
}

}  // namespace fa::editor
