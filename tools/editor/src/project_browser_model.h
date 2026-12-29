// Model of the Files panel (files_panel.cpp): the project's files as a cached listing, the folder tree, and the filter /
// sort that decide which files are shown. No ImGui, no engine: tested in tools/editor/tests/project_browser_tests.cpp.
#pragma once

#include <atomic>
#include <cstdint>
#include <memory>
#include <string>
#include <string_view>
#include <unordered_map>
#include <unordered_set>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/tooling/asset_recipes.h"
#include "fa/toolui/text.h"
#include "background_job.h"
#include "file_kinds.h"

namespace fa::editor {

// The most files the panel holds; a project with more says so.
inline constexpr std::size_t kMaxProjectFiles = 50000;

// The ImGui drag and drop payload type of a project file: the payload is the project-relative path, NUL terminated.
inline constexpr const char* kAssetPayload = "FA_ASSET";

struct BrowserFile {
    std::string path;  // project-relative, forward slashes
    std::string type;  // file_type_of(path): texture, audio, font, mesh, script, scene, prefab, material, vfx, other
    std::uint64_t size = 0;
    std::int64_t modified = 0;  // the file's time as the scan saw it: only to tell that it changed
};

// What one walk of the disk found. The panel keeps it until a refresh is due: it never walks the disk per frame.
struct ProjectListing {
    std::vector<BrowserFile> files;    // sorted by path
    std::vector<std::string> folders;  // every folder walked (empty ones too), sorted
    bool truncated = false;            // more than the limit: the rest was left out
    std::vector<AssetRecipeStatus>
        recipes;  // the made assets (assets.json provenance.recipe), sorted by path, with their input check
};

// Walks `projectDir` (the same skips as list_asset_files: hidden folders, build, node_modules, dist, export). `cancel`
// is looked at between files; `kinds` says what each file is (null: the table as it is now).
ProjectListing scan_project(const std::string& projectDir, std::size_t limit = kMaxProjectFiles,
                            const std::atomic<bool>* cancel = nullptr, const FileKinds* kinds = nullptr);

// The recipe state of `path` in the listing, or nullptr when it has no recipe.
const AssetRecipeStatus* recipe_of_file(const ProjectListing& listing, std::string_view path);
// The made assets whose inputs changed since they were made (what assets.regenerate {stale:true} would run), sorted.
std::vector<std::string> stale_assets(const ProjectListing& listing);
// A fingerprint of the recipe inputs on disk (path, size, modification time): it changes when a source is saved. The editor polls
// it every second or so and rescans only when it changes.
std::string recipe_inputs_stamp(const std::string& projectDir, const ProjectListing& listing);

struct FolderNode {
    std::string name;                  // last path part ("Project" for the root)
    std::string path;                  // project-relative, "" for the root
    int fileCount = 0;                 // files in it and below
    std::vector<FolderNode> children;  // sorted by name, case-insensitive
};
FolderNode build_folder_tree(const ProjectListing& listing);

enum class BrowserSort { Name, Type, Size };
struct BrowserQuery {
    std::string folder;        // "" = every file of the project; else only the files directly in that folder
    std::string type = "all";  // "all" or an asset type
    std::string search;        // case-insensitive substring of the path; when set it looks through the whole project
    BrowserSort sort = BrowserSort::Name;
    bool descending = false;
};

// The type filter's choices in the order the combo shows them: all, texture, audio, font, mesh, script, scene, prefab, material.
const std::vector<std::string>& browser_type_filters();
// What a query reads, computed once for a listing (on the job that scans it), so that a letter typed in the search
// costs one pass over the files: no folding, no sorting and no allocation then.
struct FileIndex {
    std::vector<std::string> folded;    // the path of each file, lower case
    std::vector<std::string> folders;   // the folders that hold files directly, sorted
    std::vector<std::uint32_t> folder;  // of each file, in `folders`
    std::vector<std::string> types;     // the types there are, sorted
    std::vector<std::uint32_t> type;    // of each file, in `types`
    // Every file in the order of each sort, ascending; ties by path.
    std::vector<std::uint32_t> byName, byType, bySize;
};
FileIndex index_files(const ProjectListing& listing);
// The indices into listing.files that the query shows, in its order, into `out`. `index` is index_files(listing).
void query_files(const ProjectListing& listing, const FileIndex& index, const BrowserQuery& q,
                 std::vector<std::uint32_t>& out);
// The same without an index at hand.
std::vector<std::size_t> query_files(const ProjectListing& listing, const BrowserQuery& q);

// The folders of a tree by path (the root is not in it). The pointers hold while the tree is only moved.
using FolderMap = std::unordered_map<std::string, const FolderNode*>;
FolderMap folder_map(const FolderNode& root);

// One read of the project, made on a job and put in place on the UI thread by swapping (nothing is copied).
struct ProjectSnapshot {
    ProjectListing listing;
    FolderNode tree;
    FolderMap folders;
    FileIndex index;
    std::vector<std::string> stale;         // stale_assets(listing)
    std::string inputsStamp;                // recipe_inputs_stamp(listing)
    std::unordered_set<std::string> names;  // path_names(listing, folders)
};
// Every file and folder path in lower case: what a new name would collide with on a disk that ignores case. A rename
// field looks a name up here each time it is built, so it walks no list.
std::unordered_set<std::string> path_names(const ProjectListing& listing, const FolderMap& folders);
// scan_project and everything built from it. Cancelled: what it has so far, which the caller drops.
ProjectSnapshot read_project(const std::string& projectDir, const FileKinds& kinds, const std::atomic<bool>& cancel,
                             std::size_t limit = kMaxProjectFiles);

std::string folder_of(std::string_view path);     // "assets/a/b.png" -> "assets/a"; "b.png" -> ""
std::string file_name_of(std::string_view path);  // "assets/a/b.png" -> "b.png"
std::string size_text(std::uint64_t bytes);       // "812 B", "4.2 KB", "1.5 MB"
// The short label of a file icon with no thumbnail: "WAV", "JS", "SCN", "PFB"...
std::string type_badge(std::string_view path, std::string_view type);

// Where a prefab dropped on a 3D viewport lands: the point where the mouse ray meets the ground plane (y = 0) in front of the
// camera; when the ray misses it (parallel, pointing up, or farther than `maxDistance`) the point `fallbackDistance` along it.
Vec3 drop_point_3d(Vec3 rayOrigin, Vec3 rayDir, float fallbackDistance = 10.0f, float maxDistance = 1000.0f);

// ------------------------------------------------------------------------------------------------ file actions (right-click menu)
// The art commands the right-click menu runs on one file: a video becomes a sprite sheet, a picture's sheet is fixed, a picture is
// traced to a vector, a dense mesh is retopologised. Which of them a file gets, the arguments each popup builds and the lines its result shows are decided here (no
// ImGui, no engine), so tools/editor/tests/project_browser_tests.cpp covers them; files_actions.cpp draws the dialog and
// runs the command in a child process.
enum class BrowserAction { SheetFromVideo, FixSheet, TraceToVector, Retopologise };
// The actions of a file, by its extension (any case): .mpg/.mpeg -> SheetFromVideo; .png -> FixSheet and TraceToVector; the other
// pictures vector.trace reads (.jpg, .jpeg, .bmp, .tga) -> TraceToVector; .glb, .gltf and .model.json -> Retopologise. Empty
// for every other file.
std::vector<BrowserAction> browser_actions(std::string_view path);
toolui::Text browser_action_label(BrowserAction a);   // "Make sprite sheet...", "Fix sheet...", "Trace to vector..."
const char* browser_action_command(BrowserAction a);  // "image.sheet_from_video", "image.sheet_fix", "vector.trace"
const char* browser_action_track(BrowserAction a);    // the autotest name after "proj:ctx:"

struct VideoSheetForm {
    double fps = 0;                   // 0: the video's own rate
    bool loop = true;                 // pick the best looping part
    int minLoopFrames = 4;            // the fewest frames the loop may have
    std::string background = "none";  // "none", "auto" or "colour"
    std::string colour = "#00ff00";   // the background colour when background == "colour"
    std::string out;                  // "" = <video>_sheet.png next to the video
};
struct SheetFixForm {
    std::string pivot = "feet";  // "feet", "center" or "keep"
    bool keepMotion = false;
    double fps = 0;              // 0: the sheet's own
    bool mirror = true;          // mirror "auto" (true) or "off"
    int columns = 0, rows = 0;   // for a PNG with no sheet entry (0 = use the entry)
    std::string out;             // "" = <name>_fixed.png next to the picture (the source is kept)
    bool replaceSource = false;  // `out` may be the picture itself: only when this is set
};
struct TraceForm {
    int colours = 8;
    int minArea = 4;  // pixel art: 1
    std::string out;  // "" = the picture's path with .svg
    bool overwrite = false;
};
struct RetopoForm {
    int faces = 2000;
    std::string symmetry = "none";  // "none", "x", "y" or "z"
    double keepHard = 40;           // degrees
    bool bake = true;               // bake the original's maps onto the new mesh
    int size = 1024;                // pixels of each side of the maps
    std::string uv = "hidden";      // "hidden" or "unwrap"
    std::string out;                // "" = <name>_retopo.model.json next to the source
    bool overwrite = false;
};

// The arguments of the command for one file. dryRun true adds "dryRun" (the Preview button); every number is clamped to what the
// command accepts, so the popup never sends a value it would refuse by range.
Json video_sheet_args(std::string_view path, const VideoSheetForm& f, bool dryRun);
Json sheet_fix_args(std::string_view path, const SheetFixForm& f, bool dryRun);
Json trace_args(std::string_view path, const TraceForm& f, bool dryRun);
Json retopo_args(std::string_view path, const RetopoForm& f);  // model.retopo has no dryRun: its popup has no Preview
// True when two project-relative paths name one file the way the disk does (case-insensitive, either slash).
bool browser_same_file(std::string_view a, std::string_view b);
// What is wrong with a form before the command runs (empty when nothing is): a contradiction the command would refuse after reading
// the file, or one that would replace a file the user did not ask to replace.
toolui::Text video_sheet_problem(std::string_view path, const VideoSheetForm& f);
toolui::Text sheet_fix_problem(std::string_view path, const SheetFixForm& f);
toolui::Text trace_problem(std::string_view path, const TraceForm& f);
toolui::Text retopo_problem(std::string_view path, const RetopoForm& f);

// The lines a command's result shows in the popup (Preview) and the one-line summary after a real run. Read without trusting the
// shape: a missing or mistyped key is skipped.
std::vector<toolui::Text> browser_action_preview(BrowserAction a, const Json& result, const Json& args = Json());
// What a real run wrote: "Wrote assets/walk_sheet.png (8 frames, 64 x 64 each)." The file written is `file` ("" when nothing was).
toolui::Text browser_action_done(BrowserAction a, const Json& result, std::string& file);
// The first of the result's nextSteps ("" when it has none).
std::string browser_action_next_step(const Json& result);

// The popup's state (kept by the editor; reset when the project changes).
struct BrowserActionUi {
    bool open = false;  // the popup is shown (or about to be)
    BrowserAction action = BrowserAction::FixSheet;
    std::string path;  // the file it works on
    VideoSheetForm video;
    SheetFixForm fix;
    TraceForm trace;
    RetopoForm retopo;
    // The command in flight (a child process, child_command_job.h): what it was started for, so a result that arrives after the
    // project, the file or the popup changed is judged against this and not against what is on screen now.
    bool running = false;
    bool runDry = false;
    BrowserAction runAction = BrowserAction::FixSheet;
    std::string runPath, runProject, runCommand;
    Json runArgs;
    // The last Preview: its lines and the arguments it was made for (the lines are marked out of date when the form changed).
    std::vector<toolui::Text> previewLines;
    std::string previewKey;
    bool previewBad = false;
    toolui::Text message;  // what the last run said when it failed or was cancelled
    bool messageBad = false;
    int shownSecond = -1;  // of the running command, as the dialog shows it
};

// What deleting a file would leave pointing nowhere (project.graph's `delete`), computed off the UI thread when the Delete
// confirmation opens.
struct DeleteBreaks {
    std::string path;                // the file it is about
    std::vector<std::string> lines;  // one per reference: "scenes/main.scene.json /entities/0/prefab (prefab)"
    std::vector<std::string>
        weakLines;   // the same for the entries of assets.json (a note about the file, not a use of it)
    bool ok = true;  // false: the project could not be read, `lines` is empty
};

// The graph scan of one Delete confirmation, on its own thread. The thread owns a share of the state, so the panel never waits for
// it: cancel() (another file, another project, and the move-assignment that replaces a handle) sets `cancel`, which
// build_project_graph checks between files, and the thread ends by itself without anyone waiting. Only the destructor waits, up to
// kCloseWaitMs, like GraphPreview's: a thread still running while the process tears down its statics (the type registry, the option
// tables build_project_graph reads) would crash at exit, and a cancelled scan ends within a file or two. A handle that is a member (the panel's `deleteJob`) is
// destroyed with its owner, so quitting waits that long at most; a scan that outlasts the wait is let go and ends by itself.
struct DeleteScan {
    std::atomic<bool> cancel{false};
    std::atomic<bool> done{false};  // `result` is complete (it is written before this is set)
    DeleteBreaks result;
};
class DeleteScanHandle {
public:
    DeleteScanHandle() = default;
    DeleteScanHandle(const DeleteScanHandle&) = delete;
    DeleteScanHandle& operator=(const DeleteScanHandle&) = delete;
    DeleteScanHandle(DeleteScanHandle&& o) noexcept : state_(std::move(o.state_)) {}
    DeleteScanHandle& operator=(DeleteScanHandle&& o) noexcept {
        if (this != &o) {
            cancel();
            state_ = std::move(o.state_);
        }
        return *this;
    }
    ~DeleteScanHandle();
    static constexpr int kCloseWaitMs = 300;
    // Starts a scan of `projectDir` for what deleting `path` would break (any scan in flight is cancelled).
    void start(const std::string& projectDir, const std::string& path);
    bool running() const { return state_ && !state_->done.load(); }
    bool ready() const { return state_ && state_->done.load(); }
    bool valid() const { return state_ != nullptr; }
    // The finished result (ready() is true); the handle is empty afterwards.
    DeleteBreaks take();
    // Tells a scan in flight to stop and lets go of it, without waiting (the UI thread calls it on every other file).
    void cancel();

private:
    std::shared_ptr<DeleteScan> state_;
};

// ------------------------------------------------------------------------------------------------ search by meaning
// The panel's "By meaning" mode asks assets.search (assets_search.h: what a picture shows, what a sound sounds like, the
// captions and tags of assets.json) instead of matching the path. The search runs on its own thread: the first one measures
// the files that have no features yet, which can take a while on a big project.
struct MeaningHit {
    BrowserFile file;
    double score = 0;
    std::string why;  // the reasons, "colour blue (red), name potion": what matched and which query word it answered
    std::string caption;  // the caption of assets.json ("" when there is none)
};
struct MeaningResult {
    std::string query;             // the text it was run for (as typed, trimmed)
    std::string type;              // the type filter it was run for
    std::string error;             // what assets.search said when it refused ("" when it ran)
    std::vector<MeaningHit> hits;  // ranked, best first; only the files of `type` when that is not "all"
    std::size_t matches = 0;       // files with a score above 0 (hits may hold fewer)
    std::size_t pending = 0;       // files whose features were not measured yet (a search again measures them)
    bool cancelled = false;
};
// The type filter's choice as the kind assets.search takes ("" for "all" and for the types it has no kind for).
std::string meaning_kind_of_type(std::string_view type);
// The same search the command runs, for the project at `projectDir`, with `cancel` checked between files.
MeaningResult run_meaning_search(const std::string& projectDir, const std::string& query, const std::string& type,
                                 const std::atomic<bool>* cancel = nullptr);

struct MeaningSearch {
    std::atomic<bool> cancel{false};
    std::atomic<bool> done{false};  // `result` is complete (it is written before this is set)
    MeaningResult result;
};
// One search on its own thread, with the lifetime rules of DeleteScanHandle (the thread owns a share of the state; cancel() and
// the move-assignment never wait; only the destructor waits, up to kCloseWaitMs).
class MeaningSearchHandle {
public:
    MeaningSearchHandle() = default;
    MeaningSearchHandle(const MeaningSearchHandle&) = delete;
    MeaningSearchHandle& operator=(const MeaningSearchHandle&) = delete;
    MeaningSearchHandle(MeaningSearchHandle&& o) noexcept : state_(std::move(o.state_)) {}
    MeaningSearchHandle& operator=(MeaningSearchHandle&& o) noexcept {
        if (this != &o) {
            cancel();
            state_ = std::move(o.state_);
        }
        return *this;
    }
    ~MeaningSearchHandle();
    static constexpr int kCloseWaitMs = 300;
    // Starts a search (any search in flight is cancelled).
    void start(const std::string& projectDir, const std::string& query, const std::string& type);
    bool running() const { return state_ && !state_->done.load(); }
    bool ready() const { return state_ && state_->done.load(); }
    bool valid() const { return state_ != nullptr; }
    // The finished result (ready() is true); the handle is empty afterwards.
    MeaningResult take();
    void cancel();

private:
    std::shared_ptr<MeaningSearch> state_;
};

// The recipes read again when a source or the project changed (the watcher's job).
struct RecipeCheck {
    bool changed = false;  // the rest is filled in
    std::vector<AssetRecipeStatus> recipes;
    std::vector<std::string> stale;
    std::string stamp;
};
// `known` and `stamp` are what was read last; `reread` asks for the recipes whatever the stamp says.
RecipeCheck check_recipes(const std::string& projectDir, const std::vector<AssetRecipeStatus>& known,
                          const std::string& stamp, bool reread);

// The panel's state (kept by the editor for the whole run). What a scan found is swapped in whole.
struct ProjectBrowser {
    bool wanted = false;  // the list is needed with the Files panel closed (the Inspector offers files to pick)
    ProjectListing listing;
    FolderNode tree;  // build_folder_tree(listing)
    FolderMap folders;
    FileIndex index;
    std::vector<std::string> staleList;     // stale_assets(listing)
    std::unordered_set<std::string> names;  // path_names(listing, folders)
    std::uint64_t revision = 0;             // goes up each time one of the above is replaced
    BrowserQuery query;
    bool stale = true;  // to be read again: set by Refresh, the panel gaining the keyboard and the editor's writes
    bool scanned = false;
    BackgroundJob<ProjectSnapshot> scanJob;
    std::uint64_t kindsRevision = 0;  // file_kinds_revision() of the scan
    BackgroundJob<RecipeCheck> watchJob;
    // Nothing asked for is still to come.
    bool settled() const { return !stale && !scanJob.valid(); }
    std::string selected;        // the clicked file (path)
    std::string deleteAsk;       // file waiting for the Delete confirmation
    std::string deleteGraphFor;  // the file deleteBreaks is (or will be) about
    bool deleteBreaksReady = false;
    DeleteBreaks deleteBreaks;
    DeleteScanHandle deleteJob;  // the graph scan of the file in deleteAsk
    std::string project;         // the project dir the listing is of
    int scans = 0;               // how many times the disk was walked (tests, and a check that drawing does not rescan)
    bool windowFocused = false;  // the panel had the keyboard last frame
    bool recipesDirty = false;   // files were written: the recipes' check is read again by the watcher
    bool recipesLoaded =
        false;                // listing.recipes holds a first read (the watcher reads it even when the panel is closed)
    std::string inputsStamp;  // recipe_inputs_stamp at the last scan
    double inputsPolled = -100;  // editor time of the last stamp check
    std::uint64_t inputsSeen = 0;
    std::string offeredStale;  // the stale list (joined) the banner was dismissed for: quiet until the list changes
    std::string staleJoined;   // the stale list, joined at revision staleJoinedAt
    std::uint64_t staleJoinedAt = ~std::uint64_t{0};
    std::string regenerateError;  // what the last Regenerate said when it failed
    // "By meaning" (the toggle next to the search box). `meaningKey` names what `meaning` and `meaningJob` are for (query, type and
    // the scan count, so a changed file searches again); when it differs from the current one the panel starts a new search.
    bool byMeaning = false;
    std::string meaningKey;
    MeaningResult meaning;
    bool meaningReady = false;  // `meaning` holds the answer for meaningKey
    MeaningSearchHandle meaningJob;
    bool meaningStarted =
        false;  // the job for meaningKey was started (it waits a moment after the last key, so typing starts one)
    double meaningStart = 0;  // editor time at which the job for meaningKey may start
};

// The file a prefab of `entityId` is saved as when the entity is dropped on `folder` ("": the project's root, where
// prefabs/ is used, as that is where project.info and project.validate look for them). Characters no file name may hold
// become '_'.
std::string prefab_path_in(const std::string& folder, const std::string& entityId);

}  // namespace fa::editor
