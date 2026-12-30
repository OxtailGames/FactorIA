#include "project_browser_model.h"

#include "editor_strings.h"

#include <algorithm>
#include <cctype>
#include <cmath>
#include <chrono>
#include <cstdio>
#include <filesystem>
#include <map>
#include <thread>
#include <unordered_map>

#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/platform/app.h"
#include "fa/runtime/project.h"
#include "fa/tooling/assets_search.h"
#include "fa/tooling/project_graph.h"
#include "inspector_model.h"
#include "fa/toolui/text.h"

namespace fa::editor {

using toolui::operator""_k;
void DeleteScanHandle::start(const std::string& projectDir, const std::string& path) {
    cancel();
    state_ = std::make_shared<DeleteScan>();
    std::thread([state = state_, dir = projectDir, path] {
        const AppWakeOnExit wake("project browser");
        DeleteBreaks out;
        out.path = path;
        auto graph = build_project_graph(dir, &state->cancel);
        if (!graph.ok()) {
            out.ok = false;
        } else {
            std::vector<GraphEdge> strong, weak;
            for (GraphEdge& e : graph_breaks_if_removed(*graph, path)) (e.weak ? weak : strong).push_back(std::move(e));
            out.lines = graph_break_lines(strong);
            out.weakLines = graph_break_lines(weak);
        }
        state->result = std::move(out);
        state->done.store(true);
    }).detach();
}

DeleteBreaks DeleteScanHandle::take() {
    if (!state_) return {};
    DeleteBreaks out = std::move(state_->result);
    state_.reset();
    return out;
}

void DeleteScanHandle::cancel() {
    if (state_) state_->cancel.store(true);
    state_.reset();
}

DeleteScanHandle::~DeleteScanHandle() {
    if (!state_) return;
    state_->cancel.store(true);
    const auto deadline = std::chrono::steady_clock::now() + std::chrono::milliseconds(kCloseWaitMs);
    while (!state_->done.load(std::memory_order_acquire) && std::chrono::steady_clock::now() < deadline)
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
    state_.reset();  // a scan that outlasted the wait ends by itself: the thread holds its own share of the state
}

std::string meaning_kind_of_type(std::string_view type) {
    if (type == "texture" || type == "audio" || type == "font") return std::string(type);
    if (type == "mesh") return "model";
    return "";
}

namespace stdfs = std::filesystem;

MeaningResult run_meaning_search(const std::string& projectDir, const std::string& query, const std::string& type,
                                 const std::atomic<bool>* cancel) {
    MeaningResult out;
    out.query = query;
    out.type = type;
    assets_search::Options o;
    o.query = query;
    o.kind = meaning_kind_of_type(type);
    o.limit = assets_search::kMaxLimit;
    o.cancel = cancel;
    auto r = assets_search::search(fs::path_from_utf8(projectDir), o);
    if (!r.ok()) {
        out.error = r.error().message;
        return out;
    }
    out.cancelled = r->stats.cancelled;
    out.pending = r->stats.pending;
    out.matches = r->matches;
    for (const assets_search::Hit& h : r->hits) {
        MeaningHit m;
        m.file.path = h.path;
        m.file.type = file_type_of(*file_kinds(), h.path);
        if (type != "all" && m.file.type != type) continue;
        std::error_code ec;
        const auto sz = stdfs::file_size(fs::path_from_utf8(projectDir) / fs::path_from_utf8(h.path), ec);
        m.file.size = ec ? 0 : std::uint64_t(sz);
        m.score = h.score;
        m.caption = h.caption;
        // "colour blue (red), name potion": the field and the word of the asset, with the query word when it differs.
        for (const assets_search::Why& w : h.why) {
            if (m.why.size() > 160) break;  // the line is one row of the list: the first reasons are the strongest
            if (!m.why.empty()) m.why += ", ";
            m.why += w.field + " " + w.word;
            if (!w.query.empty() && w.query != w.word) m.why += " (" + w.query + ")";
        }
        out.hits.push_back(std::move(m));
    }
    return out;
}

void MeaningSearchHandle::start(const std::string& projectDir, const std::string& query, const std::string& type) {
    cancel();
    state_ = std::make_shared<MeaningSearch>();
    std::thread([state = state_, dir = projectDir, query, type] {
        const AppWakeOnExit wake("file search");
        MeaningResult out = run_meaning_search(dir, query, type, &state->cancel);
        state->result = std::move(out);
        state->done.store(true);
    }).detach();
}

MeaningResult MeaningSearchHandle::take() {
    if (!state_) return {};
    MeaningResult out = std::move(state_->result);
    state_.reset();
    return out;
}

void MeaningSearchHandle::cancel() {
    if (state_) state_->cancel.store(true);
    state_.reset();
}

MeaningSearchHandle::~MeaningSearchHandle() {
    if (!state_) return;
    state_->cancel.store(true);
    const auto deadline = std::chrono::steady_clock::now() + std::chrono::milliseconds(kCloseWaitMs);
    while (!state_->done.load(std::memory_order_acquire) && std::chrono::steady_clock::now() < deadline)
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
    state_.reset();  // a search that outlasted the wait ends by itself: the thread holds its own share of the state
}

ProjectListing scan_project(const std::string& projectDir, std::size_t limit, const std::atomic<bool>* cancel,
                            const FileKinds* kinds) {
    ProjectListing out;
    if (projectDir.empty()) return out;
    const std::shared_ptr<const FileKinds> now = kinds ? nullptr : file_kinds();
    const FileKinds& table = kinds ? *kinds : *now;
    std::error_code ec;
    const stdfs::path root(projectDir);
    stdfs::recursive_directory_iterator it(root, stdfs::directory_options::skip_permission_denied, ec), end;
    for (; !ec && it != end; it.increment(ec)) {
        if (cancel && cancel->load(std::memory_order_relaxed)) return out;
        const std::string name = fs::path_to_utf8(it->path().filename());
        std::error_code e2;
        const bool folder = it->is_directory(e2);
        if (folder && skip_project_dir(name)) {
            it.disable_recursion_pending();
            continue;
        }
        if (!folder && !it->is_regular_file(e2)) continue;
        // lexically: the walk only gives paths under the root, and relative() would ask the disk about every file.
        std::string rel = fs::path_to_utf8(it->path().lexically_relative(root));
        if (rel.empty()) continue;
        if (folder) {
            out.folders.push_back(std::move(rel));
            continue;
        }
        if (out.files.size() >= limit) {
            out.truncated = true;
            break;
        }
        BrowserFile f;
        f.type = file_type_of(table, rel);
        f.path = std::move(rel);
        const auto size = it->file_size(e2);
        f.size = e2 ? 0 : std::uint64_t(size);
        const auto time = it->last_write_time(e2);
        f.modified = e2 ? 0 : std::int64_t(time.time_since_epoch().count());
        out.files.push_back(std::move(f));
    }
    std::sort(out.files.begin(), out.files.end(),
              [](const BrowserFile& a, const BrowserFile& b) { return a.path < b.path; });
    std::sort(out.folders.begin(), out.folders.end());
    out.recipes = asset_recipe_statuses(projectDir);
    return out;
}

const AssetRecipeStatus* recipe_of_file(const ProjectListing& listing, std::string_view path) {
    const auto it = std::lower_bound(listing.recipes.begin(), listing.recipes.end(), path,
                                     [](const AssetRecipeStatus& r, std::string_view p) { return r.path < p; });
    return it != listing.recipes.end() && it->path == path ? &*it : nullptr;
}

std::vector<std::string> stale_assets(const ProjectListing& listing) {
    std::vector<std::string> out;
    for (const AssetRecipeStatus& r : listing.recipes)
        if (r.stale()) out.push_back(r.path);
    return out;
}

std::string recipe_inputs_stamp(const std::string& projectDir, const ProjectListing& listing) {
    std::string out;
    for (const AssetRecipeStatus& r : listing.recipes)
        for (const std::string& in : r.inputs) {
            std::error_code ec;
            const stdfs::path file = stdfs::path(projectDir) / in;
            const auto size = stdfs::file_size(file, ec);
            const std::int64_t time =
                ec ? -1 : fs::host_modified_time(file);  // fs:: so the Windows file rules cover it
            out += in + ':' +
                   (ec ? std::string("-") : std::to_string(std::uint64_t(size)) + '@' + std::to_string(time)) + ';';
        }
    return out;
}

RecipeCheck check_recipes(const std::string& projectDir, const std::vector<AssetRecipeStatus>& known,
                          const std::string& stamp, bool reread) {
    RecipeCheck out;
    ProjectListing listing;
    listing.recipes = known;
    if (!reread && recipe_inputs_stamp(projectDir, listing) == stamp) return out;
    listing.recipes = asset_recipe_statuses(projectDir);
    out.changed = true;
    out.stale = stale_assets(listing);
    out.stamp = recipe_inputs_stamp(projectDir, listing);
    out.recipes = std::move(listing.recipes);
    return out;
}

std::string folder_of(std::string_view path) {
    const auto slash = path.rfind('/');
    return slash == std::string_view::npos ? std::string() : std::string(path.substr(0, slash));
}

std::string file_name_of(std::string_view path) {
    const auto slash = path.rfind('/');
    return std::string(slash == std::string_view::npos ? path : path.substr(slash + 1));
}

FolderNode build_folder_tree(const ProjectListing& listing) {
    // Every folder and every folder a file is in, with the files in it and below. A parent sorts before its children.
    std::map<std::string, int> counts;
    auto count = [&](std::string_view folder, int files) {
        while (!folder.empty()) {
            counts[std::string(folder)] += files;
            const auto slash = folder.rfind('/');
            folder = slash == std::string_view::npos ? std::string_view() : folder.substr(0, slash);
        }
    };
    for (const std::string& f : listing.folders) count(f, 0);
    std::map<std::string, int> direct;
    for (const BrowserFile& f : listing.files) ++direct[folder_of(f.path)];
    for (const auto& [folder, files] : direct) count(folder, files);

    struct Made {
        const std::string* path = nullptr;
        int files = 0;
        std::vector<std::size_t> children;
    };
    std::vector<Made> made(1);  // the root
    made[0].files = int(listing.files.size());
    std::unordered_map<std::string_view, std::size_t> at;
    for (const auto& [path, files] : counts) {
        const auto slash = path.rfind('/');
        const std::size_t parent = slash == std::string::npos ? 0 : at[std::string_view(path).substr(0, slash)];
        at[path] = made.size();
        made[parent].children.push_back(made.size());
        made.push_back(Made{&path, files, {}});
    }
    auto node = [&](auto&& self, std::size_t i) -> FolderNode {
        FolderNode out;
        out.name = made[i].path ? file_name_of(*made[i].path) : std::string("Project");
        if (made[i].path) out.path = *made[i].path;
        out.fileCount = made[i].files;
        out.children.reserve(made[i].children.size());
        for (const std::size_t c : made[i].children) out.children.push_back(self(self, c));
        std::vector<std::pair<std::string, std::size_t>> order;
        order.reserve(out.children.size());
        for (std::size_t k = 0; k < out.children.size(); ++k) order.emplace_back(to_lower(out.children[k].name), k);
        std::sort(order.begin(), order.end());
        std::vector<FolderNode> sorted;
        sorted.reserve(out.children.size());
        for (const auto& entry : order) sorted.push_back(std::move(out.children[entry.second]));
        out.children = std::move(sorted);
        return out;
    };
    return node(node, 0);
}

FolderMap folder_map(const FolderNode& root) {
    FolderMap out;
    std::vector<const FolderNode*> rest{&root};
    while (!rest.empty()) {
        const FolderNode* n = rest.back();
        rest.pop_back();
        for (const FolderNode& c : n->children) {
            out.emplace(c.path, &c);
            rest.push_back(&c);
        }
    }
    return out;
}

const std::vector<std::string>& browser_type_filters() {
    static const std::vector<std::string> v = {"all",   "texture", "audio",    "font", "mesh", "script",
                                               "scene", "prefab",  "material", "vfx",  "hdri", "geometryCache"};
    return v;
}

namespace {

// The distinct values of `of`, sorted, and which of them each entry has.
void number_values(const std::vector<std::string>& of, std::vector<std::string>& values,
                   std::vector<std::uint32_t>& which) {
    std::map<std::string_view, std::uint32_t> seen;
    for (const std::string& v : of) seen.emplace(v, 0);
    values.clear();
    values.reserve(seen.size());
    for (auto& [value, id] : seen) {
        id = std::uint32_t(values.size());
        values.emplace_back(value);
    }
    which.resize(of.size());
    for (std::size_t i = 0; i < of.size(); ++i) which[i] = seen.find(of[i])->second;
}

}  // namespace

FileIndex index_files(const ProjectListing& listing) {
    FileIndex out;
    const std::size_t count = listing.files.size();
    std::vector<std::string> folders, types;
    out.folded.reserve(count);
    folders.reserve(count);
    types.reserve(count);
    for (const BrowserFile& f : listing.files) {
        out.folded.push_back(to_lower(f.path));
        folders.push_back(folder_of(f.path));
        types.push_back(f.type);
    }
    number_values(folders, out.folders, out.folder);
    number_values(types, out.types, out.type);
    out.byName.resize(count);
    for (std::size_t i = 0; i < count; ++i) out.byName[i] = std::uint32_t(i);
    std::sort(out.byName.begin(), out.byName.end(), [&](std::uint32_t a, std::uint32_t b) {
        const int c = out.folded[a].compare(out.folded[b]);
        return c != 0 ? c < 0 : listing.files[a].path < listing.files[b].path;
    });
    out.byType = out.byName;
    std::stable_sort(out.byType.begin(), out.byType.end(),
                     [&](std::uint32_t a, std::uint32_t b) { return out.type[a] < out.type[b]; });
    out.bySize = out.byName;
    std::stable_sort(out.bySize.begin(), out.bySize.end(),
                     [&](std::uint32_t a, std::uint32_t b) { return listing.files[a].size < listing.files[b].size; });
    return out;
}

void query_files(const ProjectListing& listing, const FileIndex& index, const BrowserQuery& q,
                 std::vector<std::uint32_t>& out) {
    out.clear();
    if (index.byName.size() != listing.files.size()) return;
    const std::string needle = to_lower(q.search);
    constexpr std::uint32_t kAny = 0xffffffffu, kNone = 0xfffffffeu;
    auto number = [](const std::vector<std::string>& values, const std::string& value) {
        const auto it = std::lower_bound(values.begin(), values.end(), value);
        return it != values.end() && *it == value ? std::uint32_t(it - values.begin()) : kNone;
    };
    const std::uint32_t type = q.type == "all" || q.type.empty() ? kAny : number(index.types, q.type);
    const std::uint32_t folder = !needle.empty() || q.folder.empty() ? kAny : number(index.folders, q.folder);
    auto take = [&](std::uint32_t i) {
        if (type != kAny && index.type[i] != type) return;
        if (folder != kAny && index.folder[i] != folder) return;
        if (!needle.empty() && index.folded[i].find(needle) == std::string::npos) return;
        out.push_back(i);
    };
    const std::vector<std::uint32_t>& order = q.sort == BrowserSort::Type   ? index.byType
                                              : q.sort == BrowserSort::Size ? index.bySize
                                                                            : index.byName;
    if (!q.descending) {
        for (const std::uint32_t i : order) take(i);
        return;
    }
    if (q.sort == BrowserSort::Name) {
        for (auto it = order.rbegin(); it != order.rend(); ++it) take(*it);
        return;
    }
    // Descending by type or size: the groups of equal keys from last to first, each still in path order.
    auto same = [&](std::uint32_t a, std::uint32_t b) {
        return q.sort == BrowserSort::Type ? index.type[a] == index.type[b]
                                           : listing.files[a].size == listing.files[b].size;
    };
    for (std::size_t end = order.size(); end > 0;) {
        std::size_t begin = end - 1;
        while (begin > 0 && same(order[begin - 1], order[end - 1])) --begin;
        for (std::size_t i = begin; i < end; ++i) take(order[i]);
        end = begin;
    }
}

std::vector<std::size_t> query_files(const ProjectListing& listing, const BrowserQuery& q) {
    std::vector<std::uint32_t> found;
    query_files(listing, index_files(listing), q, found);
    return std::vector<std::size_t>(found.begin(), found.end());
}

ProjectSnapshot read_project(const std::string& projectDir, const FileKinds& kinds, const std::atomic<bool>& cancel,
                             std::size_t limit) {
    ProjectSnapshot out;
    out.listing = scan_project(projectDir, limit, &cancel, &kinds);
    if (cancel.load()) return out;
    out.tree = build_folder_tree(out.listing);
    out.folders = folder_map(out.tree);
    out.index = index_files(out.listing);
    out.stale = stale_assets(out.listing);
    out.inputsStamp = recipe_inputs_stamp(projectDir, out.listing);
    out.names = path_names(out.listing, out.folders);
    return out;
}

std::unordered_set<std::string> path_names(const ProjectListing& listing, const FolderMap& folders) {
    std::unordered_set<std::string> out;
    out.reserve(listing.files.size() + folders.size());
    for (const BrowserFile& f : listing.files) out.insert(to_lower(f.path));
    for (const auto& [path, node] : folders) out.insert(to_lower(path));
    return out;
}

std::string size_text(std::uint64_t bytes) {
    char buf[32];
    if (bytes < 1024)
        std::snprintf(buf, sizeof buf, "%llu B", (unsigned long long)bytes);
    else if (bytes < 1024 * 1024)
        std::snprintf(buf, sizeof buf, "%.1f KB", double(bytes) / 1024.0);
    else
        std::snprintf(buf, sizeof buf, "%.1f MB", double(bytes) / (1024.0 * 1024.0));
    return buf;
}

std::string type_badge(std::string_view path, std::string_view type) {
    if (type == "scene") return "SCN";
    if (type == "prefab") return "PFB";
    if (type == "material") return "MAT";
    if (type == "vfx") return "VFX";
    if (type == "script") return "JS";
    if (type == "mesh") return "3D";
    const auto dot = path.rfind('.');
    if (dot == std::string_view::npos || dot + 1 >= path.size()) return "FILE";
    std::string ext = to_lower(path.substr(dot + 1));
    if (ext.size() > 4) ext.resize(4);
    for (char& c : ext) c = char(std::toupper(static_cast<unsigned char>(c)));
    return ext;
}

Vec3 drop_point_3d(Vec3 o, Vec3 d, float fallbackDistance, float maxDistance) {
    const float len = length(d);
    if (len < 1e-8f) return o;
    d = d * (1.0f / len);
    if (std::fabs(d.y) > 1e-6f) {
        const float t = -o.y / d.y;
        if (t >= 0 && t <= maxDistance) return o + d * t;
    }
    return o + d * fallbackDistance;
}

// ------------------------------------------------------------------------------------------------ file actions (right-click menu)
namespace {

std::string ext_of(std::string_view path) {
    const auto dot = path.rfind('.');
    const auto slash = path.find_last_of("/\\");
    if (dot == std::string_view::npos || (slash != std::string_view::npos && dot < slash)) return {};
    return to_lower(path.substr(dot));
}

// "assets\Hero.png", "assets/hero.PNG", "assets//hero.png", "assets/./hero.png" and "assets/x/../hero.png" are one file on Windows and
// macOS: compare the normalized path, lower case.
std::string same_file_key(std::string_view p) {
    std::string text(p);
    for (char& c : text)
        if (c == '\\') c = '/';
    std::string out = fs::normalize(text);
    if (out.empty()) out = text;  // a path that escapes the project: compared as written
    out = to_lower(out);
    while (out.rfind("./", 0) == 0) out.erase(0, 2);
    return out;
}

std::string stem_path(std::string_view path) {  // "assets/hero.png" -> "assets/hero"
    const std::string ext = ext_of(path);
    return std::string(path.substr(0, path.size() - ext.size()));
}

bool json_string(const Json& o, const char* key, std::string& out) {
    if (!o.is_object()) return false;
    const auto it = o.find(key);
    if (it == o.end() || !it->is_string()) return false;
    out = it->get<std::string>();
    return true;
}
bool json_int(const Json& o, const char* key, long long& out) {
    if (!o.is_object()) return false;
    const auto it = o.find(key);
    if (it == o.end() || !it->is_number()) return false;
    out = it->is_number_integer() ? it->get<long long>() : static_cast<long long>(std::llround(it->get<double>()));
    return true;
}
bool json_double(const Json& o, const char* key, double& out) {
    if (!o.is_object()) return false;
    const auto it = o.find(key);
    if (it == o.end() || !it->is_number()) return false;
    out = it->get<double>();
    return true;
}
bool json_pair(const Json& o, const char* key, long long& a, long long& b) {
    if (!o.is_object()) return false;
    const auto it = o.find(key);
    if (it == o.end() || !it->is_array() || it->size() != 2 || !(*it)[0].is_number() || !(*it)[1].is_number())
        return false;
    a = static_cast<long long>(std::llround((*it)[0].get<double>()));
    b = static_cast<long long>(std::llround((*it)[1].get<double>()));
    return true;
}
std::string num_text(double v, int decimals) {  // rounded, so arm64 and x86 print the same digits
    char buf[48];
    std::snprintf(buf, sizeof buf, "%.*f", decimals, v);
    return buf;
}
std::string trim_text(std::string_view s) {
    std::size_t a = 0, b = s.size();
    while (a < b && std::isspace(static_cast<unsigned char>(s[a]))) ++a;
    while (b > a && std::isspace(static_cast<unsigned char>(s[b - 1]))) --b;
    return std::string(s.substr(a, b - a));
}

}  // namespace

bool browser_same_file(std::string_view a, std::string_view b) { return same_file_key(a) == same_file_key(b); }

std::vector<BrowserAction> browser_actions(std::string_view path) {
    const std::string ext = ext_of(path);
    if (ext == ".mpg" || ext == ".mpeg") return {BrowserAction::SheetFromVideo};
    if (ext == ".png") return {BrowserAction::FixSheet, BrowserAction::TraceToVector};
    if (ext == ".jpg" || ext == ".jpeg" || ext == ".bmp" || ext == ".tga") return {BrowserAction::TraceToVector};
    if (ext == ".glb" || ext == ".gltf" || ends_with(to_lower(path), ".model.json"))
        return {BrowserAction::Retopologise};
    return {};
}

toolui::Text browser_action_label(BrowserAction a) {
    switch (a) {
        case BrowserAction::SheetFromVideo: return toolui::Text("editor.project_browser_model.say.makeSpriteSheet"_k);
        case BrowserAction::FixSheet: return toolui::Text("editor.project_browser_model.say.fixSheet"_k);
        case BrowserAction::TraceToVector: return toolui::Text("editor.project_browser_model.say.traceToVector"_k);
        case BrowserAction::Retopologise: return toolui::Text("editor.project_browser_model.say.retopologise"_k);
    }
    return {};
}
const char* browser_action_command(BrowserAction a) {
    switch (a) {
        case BrowserAction::SheetFromVideo: return "image.sheet_from_video";
        case BrowserAction::FixSheet: return "image.sheet_fix";
        case BrowserAction::TraceToVector: return "vector.trace";
        case BrowserAction::Retopologise: return "model.retopo";
    }
    return "";
}
const char* browser_action_track(BrowserAction a) {
    switch (a) {
        case BrowserAction::SheetFromVideo: return "sheet-from-video";
        case BrowserAction::FixSheet: return "fix-sheet";
        case BrowserAction::TraceToVector: return "trace";
        case BrowserAction::Retopologise: return "retopo";
    }
    return "";
}

Json video_sheet_args(std::string_view path, const VideoSheetForm& f, bool dryRun) {
    Json a = Json::object({{"path", std::string(path)}});
    if (f.fps > 0) a["fps"] = std::clamp(std::round(f.fps * 100.0) / 100.0, 0.01, 60.0);
    a["loop"] = f.loop;
    a["minLoopFrames"] = std::clamp(f.minLoopFrames, 1, 256);
    if (f.background == "auto")
        a["background"] = "auto";
    else if (f.background == "colour")
        a["background"] = trim_text(f.colour);
    const std::string out = trim_text(f.out);
    if (!out.empty()) a["out"] = out;
    if (dryRun) a["dryRun"] = true;
    return a;
}

Json sheet_fix_args(std::string_view path, const SheetFixForm& f, bool dryRun) {
    Json a = Json::object({{"path", std::string(path)}});
    a["pivot"] = f.pivot == "center" || f.pivot == "keep" ? f.pivot : std::string("feet");
    if (f.keepMotion) a["keepMotion"] = true;
    if (!f.mirror) a["mirror"] = "off";
    if (f.fps > 0) a["fps"] = std::clamp(std::round(f.fps * 100.0) / 100.0, 0.01, 1000.0);
    if (f.columns > 0 && f.rows > 0) {
        a["columns"] = std::clamp(f.columns, 1, 1024);
        a["rows"] = std::clamp(f.rows, 1, 16384);
    }
    const std::string out = trim_text(f.out);
    if (!out.empty()) a["out"] = out;
    if (dryRun) a["dryRun"] = true;
    return a;
}

Json trace_args(std::string_view path, const TraceForm& f, bool dryRun) {
    Json a = Json::object({{"image", std::string(path)}});
    a["colours"] = std::clamp(f.colours, 1, 64);
    a["minArea"] = std::clamp(f.minArea, 0, 100000);
    const std::string out = trim_text(f.out);
    if (!out.empty()) a["out"] = out;
    if (f.overwrite) a["overwrite"] = true;
    a["preview"] = false;  // the popup shows numbers; the vector panel shows the picture
    if (dryRun) a["dryRun"] = true;
    return a;
}

Json retopo_args(std::string_view path, const RetopoForm& f) {
    Json a = Json::object({{"path", std::string(path)}});
    a["faces"] = std::clamp(f.faces, 4, 200000);
    if (f.symmetry == "x" || f.symmetry == "y" || f.symmetry == "z") a["symmetry"] = f.symmetry;
    a["keepHard"] = std::clamp(std::round(f.keepHard), 0.0, 180.0);
    if (f.bake)
        a["bake"] = Json::object({{"size", std::clamp(f.size, 16, 4096)}});
    else
        a["bake"] = false;
    if (f.uv == "unwrap") a["uv"] = "unwrap";
    const std::string out = trim_text(f.out);
    if (!out.empty()) a["out"] = out;
    if (f.overwrite) a["overwrite"] = true;
    return a;
}

toolui::Text retopo_problem(std::string_view, const RetopoForm& f) {
    const std::string out = trim_text(f.out);
    if (!out.empty() && !(starts_with(out, "assets/") && ends_with(to_lower(out), ".model.json")))
        return toolui::Text("editor.project_browser_model.say.outIsNotAModelJson"_k, Json{{"out", out}});
    return {};
}

toolui::Text video_sheet_problem(std::string_view, const VideoSheetForm& f) {
    const std::string out = trim_text(f.out);
    if (!out.empty() && ext_of(out) != ".png")
        return toolui::Text("editor.project_browser_model.say.outIsNotAPngFile"_k, Json{{"out", out}});
    if (f.background == "colour") {
        const std::string c = trim_text(f.colour);
        bool hex = c.size() == 7 && c[0] == '#';
        for (std::size_t i = 1; hex && i < c.size(); ++i) hex = std::isxdigit(static_cast<unsigned char>(c[i])) != 0;
        if (!hex) return toolui::Text("editor.project_browser_model.say.backgroundIsNotAColourLike"_k, Json{{"c", c}});
    }
    return {};
}

toolui::Text sheet_fix_problem(std::string_view path, const SheetFixForm& f) {
    const std::string out = trim_text(f.out);
    if ((f.columns > 0) != (f.rows > 0))
        return toolui::Text("editor.project_browser_model.say.columnsAndRowsGoTogetherFill"_k);
    if (out.empty()) return {};
    if (ext_of(out) != ".png")
        return toolui::Text("editor.project_browser_model.say.outIsNotAPngFile2"_k,
                            Json{{"out", out}, {"path", stem_path(path)}});
    if (browser_same_file(out, path) && !f.replaceSource)
        return toolui::Text("editor.project_browser_model.say.outIsThePictureItselfSo"_k,
                            Json{{"out", out}, {"path", stem_path(path)}});
    return {};
}

toolui::Text trace_problem(std::string_view, const TraceForm& f) {
    const std::string out = trim_text(f.out);
    if (!out.empty() && ext_of(out) != ".svg")
        return toolui::Text("editor.project_browser_model.say.outIsNotAnSvgFile"_k, Json{{"out", out}});
    return {};
}

std::string browser_action_next_step(const Json& result) {
    if (!result.is_object()) return {};
    const auto it = result.find("nextSteps");
    if (it == result.end() || !it->is_array()) return {};
    for (const Json& s : *it)
        if (s.is_string()) return s.get<std::string>();
    return {};
}

std::vector<toolui::Text> browser_action_preview(BrowserAction a, const Json& r, const Json& args) {
    std::vector<toolui::Text> lines;
    if (!r.is_object()) return lines;
    long long w = 0, h = 0;
    std::string text;
    if (a == BrowserAction::SheetFromVideo) {
        if (json_string(r, "wouldWrite", text))
            lines.push_back(
                toolui::Text("editor.project_browser_model.say.wouldWriteAndItsSheetEntry"_k, Json{{"text", text}}));
        if (const auto s = r.find("sampled"); s != r.end() && s->is_object()) {
            long long kept = 0, dup = 0;
            double fps = 0;
            json_int(*s, "kept", kept);
            json_int(*s, "duplicatesDropped", dup);
            json_double(*s, "fps", fps);
            lines.push_back(toolui::Text("editor.project_browser_model.say.sampledAtFpsFramesKeptRepeated"_k,
                                         Json{{"fps", num_text(fps, 2)}, {"kept", kept}, {"dup", dup}}));
        }
        if (const auto l = r.find("loop"); l != r.end() && l->is_object()) {
            long long frames = 0, start = 0, end = 0;
            double t0 = 0, t1 = 0, seam = 0;
            json_int(*l, "frames", frames);
            json_int(*l, "start", start);
            json_int(*l, "end", end);
            json_double(*l, "startTime", t0);
            json_double(*l, "endTime", t1);
            json_double(*l, "seamError", seam);
            const bool enabled = l->value("enabled", true);
            lines.push_back(enabled ? toolui::Text("editor.project_browser_model.say.loopFoundFramesToSTo"_k,
                                                   Json{{"frames", frames},
                                                        {"start", start},
                                                        {"end", end},
                                                        {"t0", num_text(t0, 2)},
                                                        {"t1", num_text(t1, 2)},
                                                        {"seam", num_text(seam, 3)}})
                                    : toolui::Text("editor.project_browser_model.say.noLoopSearchEveryFrameIs"_k,
                                                   Json{{"frames", frames}}));
        }
        if (json_pair(r, "frameSize", w, h)) {
            long long iw = 0, ih = 0;
            json_pair(r, "imageSize", iw, ih);
            lines.push_back(toolui::Text("editor.project_browser_model.say.eachFrameIsXPxThe"_k,
                                         Json{{"w", w}, {"h", h}, {"iw", iw}, {"ih", ih}}));
        }
        if (const auto b = r.find("background"); b != r.end() && b->is_object() && json_string(*b, "colour", text))
            lines.push_back(
                toolui::Text("editor.project_browser_model.say.backgroundKeyedOut"_k, Json{{"text", text}}));
    } else if (a == BrowserAction::FixSheet) {
        const bool changed = r.value("changed", false);
        std::string pivot;
        json_string(r, "pivot", pivot);
        long long sw = 0, sh = 0;
        const bool haveCell = json_pair(r, "cell", w, h);
        const bool haveOld = json_pair(r, "sourceCell", sw, sh);
        const bool speedGiven = args.is_object() && args.contains("fps");  // a new speed alone rewrites the sheet entry
        if (!changed && speedGiven)
            lines.push_back(json_string(r, "path", text)
                                ? toolui::Text("editor.project_browser_model.say.thePictureNeedsNoChangePivot"_k,
                                               Json{{"pivot", pivot}, {"text", text}})
                                : toolui::Text("editor.project_browser_model.say.thePictureNeedsNoChangeSheet"_k,
                                               Json{{"pivot", pivot}}));
        else if (!changed)
            lines.push_back(
                toolui::Text("editor.project_browser_model.say.theSheetNeedsNoChangePivot"_k, Json{{"pivot", pivot}}));
        else if (json_string(r, "path", text))
            lines.push_back(toolui::Text("editor.project_browser_model.say.wouldWritePivot"_k,
                                         Json{{"text", text}, {"pivot", pivot}}));
        if (haveCell)
            lines.push_back(haveOld
                                ? toolui::Text("editor.project_browser_model.say.newCellWas"_k,
                                               Json{{"w", w}, {"h", h}, {"sw", sw}, {"sh", sh}})
                                : toolui::Text("editor.project_browser_model.say.newCell"_k, Json{{"w", w}, {"h", h}}));
        if (const auto m = r.find("mirrored"); m != r.end() && m->is_array()) {
            std::string list;
            for (const Json& i : *m)
                if (i.is_number()) list += (list.empty() ? "" : ", ") + std::to_string(i.get<long long>());
            lines.push_back(
                list.empty() ? toolui::Text("editor.project_browser_model.say.noFrameIsMirrored"_k)
                             : toolui::Text("editor.project_browser_model.say.mirroredFrames"_k, Json{{"list", list}}));
        }
        if (const auto f = r.find("frames"); f != r.end() && f->is_array()) {
            std::string offsets;
            for (const Json& fr : *f) {
                long long dx = 0, dy = 0, idx = 0;
                if (!json_int(fr, "index", idx) || !json_pair(fr, "offset", dx, dy)) continue;
                offsets += (offsets.empty() ? "" : "; ") + std::to_string(idx) + ": " + std::to_string(dx) + "," +
                           std::to_string(dy);
            }
            if (!offsets.empty())
                lines.push_back(toolui::Text("editor.project_browser_model.say.frameOffsetsFrameDxDy"_k,
                                             Json{{"offsets", offsets}}));
        }
    } else if (a == BrowserAction::Retopologise) {
        // model.retopo has no dry run: these are the lines of its result, kept on screen after the run
        if (json_string(r, "summary", text)) lines.push_back(toolui::literal_text(text));
        if (json_string(r, "path", text))
            lines.push_back(toolui::Text("editor.project_browser_model.say.wrote"_k, Json{{"path", text}}));
        if (const auto rep = r.find("report"); rep != r.end() && rep->is_object()) {
            double mean = 0, largest = 0;
            if (json_double(*rep, "meanDistance", mean) && json_double(*rep, "maxDistance", largest))
                lines.push_back(toolui::Text("editor.project_browser_model.say.distanceToTheOriginalOnAverage"_k,
                                             Json{{"mean", num_text(mean, 4)}, {"largest", num_text(largest, 4)}}));
            if (const auto uv = rep->find("uv"); uv != rep->end() && uv->is_object()) {
                long long charts = 0;
                json_int(*uv, "charts", charts);
                double share = 0;
                if (const auto s = uv->find("seamInSight");
                    s != uv->end() && s->is_object() && json_double(*s, "share", share))
                    lines.push_back(toolui::Text("editor.project_browser_model.say.uvChartsSeam"_k,
                                                 Json{{"count", charts}, {"share", num_text(share * 100.0, 0)}}));
                else
                    lines.push_back(
                        toolui::Text("editor.project_browser_model.say.uvCharts"_k, Json{{"count", charts}}));
            }
        }
        if (const auto m = r.find("maps"); m != r.end() && m->is_object()) {
            std::string list;
            for (auto it = m->begin(); it != m->end(); ++it) list += (list.empty() ? "" : ", ") + it.key();
            lines.push_back(toolui::Text("editor.project_browser_model.say.mapsBaked"_k, Json{{"list", list}}));
        }
        if (const auto rep = r.find("report"); rep != r.end() && rep->is_object())
            if (const auto wr = rep->find("warnings"); wr != rep->end() && wr->is_array())
                for (const Json& x : *wr)
                    if (x.is_string())
                        lines.push_back(toolui::Text("editor.project_browser_model.say.warning"_k,
                                                     Json{{"why", x.get<std::string>()}}));
    } else {
        if (json_int(r, "width", w) && json_int(r, "height", h))
            lines.push_back(toolui::Text("editor.project_browser_model.say.pictureSize"_k, Json{{"w", w}, {"h", h}}));
        long long layers = 0, paths = 0, nodes = 0;
        json_int(r, "colours", layers);
        json_int(r, "paths", paths);
        json_int(r, "nodes", nodes);
        lines.push_back(toolui::Text("editor.project_browser_model.say.coloursPathsNodes"_k,
                                     Json{{"colours", layers}, {"paths", paths}, {"nodes", nodes}}));
        double match = 0;
        if (json_double(r, "colourMatch", match))
            lines.push_back(toolui::Text("editor.project_browser_model.say.colourMatchOfThePixels"_k,
                                         Json{{"match", num_text(match * 100.0, 1)}}));
        if (json_string(r, "path", text))
            lines.push_back(toolui::Text("editor.project_browser_model.say.wouldWrite"_k, Json{{"text", text}}));
    }
    if (const auto wr = r.find("warnings"); wr != r.end() && wr->is_array())
        for (const Json& x : *wr)
            if (x.is_string())
                lines.push_back(
                    toolui::Text("editor.project_browser_model.say.warning"_k, Json{{"why", x.get<std::string>()}}));
    if (const std::string next = browser_action_next_step(r); !next.empty() && a != BrowserAction::TraceToVector)
        lines.push_back(toolui::Text("editor.project_browser_model.say.next"_k, Json{{"next", next}}));
    return lines;
}

toolui::Text browser_action_done(BrowserAction a, const Json& r, std::string& file) {
    file.clear();
    if (!r.is_object()) return toolui::Text("editor.project_browser_model.say.done"_k);
    std::string text;
    long long w = 0, h = 0;
    switch (a) {
        case BrowserAction::SheetFromVideo: {
            if (json_string(r, "out", file)) {
                long long frames = 0;
                if (const auto l = r.find("loop"); l != r.end()) json_int(*l, "frames", frames);
                if (json_pair(r, "frameSize", w, h))
                    return toolui::Text("editor.project_browser_model.say.wroteSheetSized"_k,
                                        Json{{"path", file}, {"count", frames}, {"w", w}, {"h", h}});
                return toolui::Text("editor.project_browser_model.say.wroteSheet"_k,
                                    Json{{"path", file}, {"count", frames}});
            }
            return toolui::Text("editor.project_browser_model.say.nothingWasWritten"_k);
        }
        case BrowserAction::FixSheet: {
            const bool wrote = r.value("written", false);
            if (wrote && json_string(r, "path", file)) {
                const auto m = r.find("mirrored");
                const std::size_t flipped = m != r.end() && m->is_array() ? m->size() : 0;
                if (flipped)
                    return toolui::Text("editor.project_browser_model.say.wroteMirrored"_k,
                                        Json{{"path", file}, {"count", flipped}});
                return toolui::Text("editor.project_browser_model.say.wrote"_k, Json{{"path", file}});
            }
            return toolui::Text("editor.project_browser_model.say.thePictureNeededNoChangeSo"_k);
        }
        case BrowserAction::TraceToVector: {
            if (json_string(r, "written", file)) {
                long long paths = 0, nodes = 0;
                json_int(r, "paths", paths);
                json_int(r, "nodes", nodes);
                return toolui::Text("editor.project_browser_model.say.wroteTrace"_k,
                                    Json{{"path", file}, {"paths", paths}, {"nodes", nodes}});
            }
            return toolui::Text("editor.project_browser_model.say.nothingWasWritten"_k);
        }
        case BrowserAction::Retopologise: {
            if (json_string(r, "path", file)) {
                std::string summary;
                json_string(r, "summary", summary);
                return two_sentences(toolui::Text("editor.project_browser_model.say.wrote"_k, Json{{"path", file}}),
                                     toolui::literal_text(summary));
            }
            return toolui::Text("editor.project_browser_model.say.nothingWasWritten"_k);
        }
    }
    return toolui::Text("editor.project_browser_model.say.done"_k);
}

std::string prefab_path_in(const std::string& folder, const std::string& entityId) {
    std::size_t length = std::min<std::size_t>(entityId.size(), 120);
    // Not in the middle of a character: a byte 10xxxxxx continues the one before it.
    while (length > 0 && length < entityId.size() && (static_cast<unsigned char>(entityId[length]) & 0xC0) == 0x80)
        --length;
    std::string name = entityId.substr(0, length);
    for (char& c : name)
        if (static_cast<unsigned char>(c) < 32 || std::string_view("/\\:*?\"<>|").find(c) != std::string_view::npos)
            c = '_';
    if (name.empty() || name.front() == '.') name.insert(0, "entity");
    return (folder.empty() ? std::string("prefabs") : folder) + "/" + name + ".prefab.json";
}

}  // namespace fa::editor
