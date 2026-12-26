#include "project_browser_model.h"

#include <algorithm>
#include <cctype>
#include <cmath>
#include <chrono>
#include <cstdio>
#include <filesystem>
#include <map>
#include <thread>

#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/platform/app.h"
#include "fa/runtime/project.h"
#include "fa/tooling/assets_search.h"
#include "fa/tooling/project_graph.h"
#include "inspector_model.h"

namespace fa::editor {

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
        m.file.type = asset_type_of(h.path);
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

ProjectListing scan_project(const std::string& projectDir, std::size_t limit) {
    ProjectListing out;
    if (projectDir.empty()) return out;
    std::error_code ec;
    const stdfs::path root(projectDir);
    stdfs::recursive_directory_iterator it(root, stdfs::directory_options::skip_permission_denied, ec), end;
    for (; !ec && it != end; it.increment(ec)) {
        const std::string name = it->path().filename().string();
        std::error_code e2;
        if (it->is_directory(e2)) {
            if (skip_project_dir(name)) {
                it.disable_recursion_pending();
                continue;
            }
            const std::string rel = stdfs::relative(it->path(), root, e2).generic_string();
            if (!e2 && !rel.empty()) out.folders.push_back(rel);
            continue;
        }
        if (!it->is_regular_file(e2)) continue;
        const std::string rel = stdfs::relative(it->path(), root, e2).generic_string();
        if (e2 || rel.empty()) continue;
        if (out.files.size() >= limit) {
            out.truncated = true;
            break;
        }
        BrowserFile f;
        f.path = rel;
        f.type = asset_type_of(rel);
        const auto sz = it->file_size(e2);
        f.size = e2 ? 0 : std::uint64_t(sz);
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

std::string folder_of(std::string_view path) {
    const auto slash = path.rfind('/');
    return slash == std::string_view::npos ? std::string() : std::string(path.substr(0, slash));
}

std::string file_name_of(std::string_view path) {
    const auto slash = path.rfind('/');
    return std::string(slash == std::string_view::npos ? path : path.substr(slash + 1));
}

FolderNode build_folder_tree(const ProjectListing& listing) {
    FolderNode root;
    root.name = "Project";
    auto child_of = [](FolderNode& parent, const std::string& name, const std::string& path) -> FolderNode& {
        for (FolderNode& c : parent.children)
            if (c.name == name) return c;
        parent.children.push_back(FolderNode{name, path, 0, {}});
        return parent.children.back();
    };
    // Walks (and creates) the chain of `folder`; the callback sees each node on the way.
    auto ensure = [&](const std::string& folder, bool countFile) {
        FolderNode* node = &root;
        if (countFile) ++node->fileCount;
        std::size_t pos = 0;
        while (pos < folder.size()) {
            std::size_t next = folder.find('/', pos);
            if (next == std::string::npos) next = folder.size();
            node = &child_of(*node, folder.substr(pos, next - pos), folder.substr(0, next));
            if (countFile) ++node->fileCount;
            pos = next + 1;
        }
    };
    for (const std::string& f : listing.folders) ensure(f, false);
    for (const BrowserFile& f : listing.files) ensure(folder_of(f.path), true);
    auto sort_rec = [](auto&& self, FolderNode& n) -> void {
        std::sort(n.children.begin(), n.children.end(),
                  [](const FolderNode& a, const FolderNode& b) { return to_lower(a.name) < to_lower(b.name); });
        for (FolderNode& c : n.children) self(self, c);
    };
    sort_rec(sort_rec, root);
    return root;
}

const std::vector<std::string>& browser_type_filters() {
    static const std::vector<std::string> v = {"all",   "texture", "audio",    "font", "mesh", "script",
                                               "scene", "prefab",  "material", "vfx",  "hdri", "geometryCache"};
    return v;
}

std::vector<std::size_t> query_files(const ProjectListing& listing, const BrowserQuery& q) {
    std::vector<std::size_t> out;
    const std::string needle = to_lower(q.search);
    for (std::size_t i = 0; i < listing.files.size(); ++i) {
        const BrowserFile& f = listing.files[i];
        if (q.type != "all" && !q.type.empty() && f.type != q.type) continue;
        if (!needle.empty()) {
            if (to_lower(f.path).find(needle) == std::string::npos) continue;
        } else if (!q.folder.empty() && folder_of(f.path) != q.folder) {
            continue;
        }
        out.push_back(i);
    }
    auto less = [&](std::size_t a, std::size_t b) {
        const BrowserFile& x = listing.files[a];
        const BrowserFile& y = listing.files[b];
        int c = 0;
        if (q.sort == BrowserSort::Type)
            c = x.type.compare(y.type);
        else if (q.sort == BrowserSort::Size)
            c = x.size < y.size ? -1 : x.size > y.size ? 1 : 0;
        if (c == 0) {
            const std::string lx = to_lower(x.path), ly = to_lower(y.path);
            c = lx.compare(ly);
            if (c == 0) c = x.path.compare(y.path);
            if (q.descending && q.sort == BrowserSort::Name) return c > 0;
            return c < 0;  // ties keep path order whichever way the main key goes
        }
        return q.descending ? c > 0 : c < 0;
    };
    std::stable_sort(out.begin(), out.end(), less);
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

const char* browser_action_label(BrowserAction a) {
    switch (a) {
        case BrowserAction::SheetFromVideo: return "Make sprite sheet...";
        case BrowserAction::FixSheet: return "Fix sheet...";
        case BrowserAction::TraceToVector: return "Trace to vector...";
        case BrowserAction::Retopologise: return "Retopologise...";
    }
    return "";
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

std::string retopo_problem(std::string_view, const RetopoForm& f) {
    const std::string out = trim_text(f.out);
    if (!out.empty() && !(starts_with(out, "assets/") && ends_with(to_lower(out), ".model.json")))
        return "/out: '" + out +
               "' is not a .model.json file under assets/. Example: assets/models/hero_low.model.json.";
    return {};
}

std::string video_sheet_problem(std::string_view, const VideoSheetForm& f) {
    const std::string out = trim_text(f.out);
    if (!out.empty() && ext_of(out) != ".png")
        return "/out: '" + out + "' is not a .png file. Example: assets/video/walk_sheet.png.";
    if (f.background == "colour") {
        const std::string c = trim_text(f.colour);
        bool hex = c.size() == 7 && c[0] == '#';
        for (std::size_t i = 1; hex && i < c.size(); ++i) hex = std::isxdigit(static_cast<unsigned char>(c[i])) != 0;
        if (!hex)
            return "/background: '" + c +
                   "' is not a colour like #00ff00. Pick Auto to measure it from the video's borders.";
    }
    return {};
}

std::string sheet_fix_problem(std::string_view path, const SheetFixForm& f) {
    const std::string out = trim_text(f.out);
    if ((f.columns > 0) != (f.rows > 0))
        return "/columns and /rows go together: fill in both for a picture with no sheet entry, or leave both at 0.";
    if (out.empty()) return {};
    if (ext_of(out) != ".png")
        return "/out: '" + out + "' is not a .png file. Example: " + stem_path(path) + "_fixed.png.";
    if (browser_same_file(out, path) && !f.replaceSource)
        return "/out: '" + out +
               "' is the picture itself, so applying would replace it. Tick \"Replace the original\" to do that, or "
               "leave "
               "Save as empty to write " +
               stem_path(path) + "_fixed.png and keep the original.";
    return {};
}

std::string trace_problem(std::string_view, const TraceForm& f) {
    const std::string out = trim_text(f.out);
    if (!out.empty() && ext_of(out) != ".svg")
        return "/out: '" + out + "' is not an .svg file. Example: assets/art/hero.svg.";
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

std::vector<std::string> browser_action_preview(BrowserAction a, const Json& r, const Json& args) {
    std::vector<std::string> lines;
    if (!r.is_object()) return lines;
    long long w = 0, h = 0;
    std::string text;
    if (a == BrowserAction::SheetFromVideo) {
        if (json_string(r, "wouldWrite", text)) lines.push_back("Would write " + text + " and its sheet entry.");
        if (const auto s = r.find("sampled"); s != r.end() && s->is_object()) {
            long long kept = 0, dup = 0;
            double fps = 0;
            json_int(*s, "kept", kept);
            json_int(*s, "duplicatesDropped", dup);
            json_double(*s, "fps", fps);
            lines.push_back("Sampled at " + num_text(fps, 2) + " fps: " + std::to_string(kept) + " frames kept, " +
                            std::to_string(dup) + " repeated ones dropped.");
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
            lines.push_back(enabled ? "Loop found: " + std::to_string(frames) + " frames (" + std::to_string(start) +
                                          " to " + std::to_string(end) + ", " + num_text(t0, 2) + " s to " +
                                          num_text(t1, 2) + " s), seam error " + num_text(seam, 3) + " (0 is perfect)."
                                    : "No loop search: every frame is kept (" + std::to_string(frames) + " frames).");
        }
        if (json_pair(r, "frameSize", w, h)) {
            long long iw = 0, ih = 0;
            json_pair(r, "imageSize", iw, ih);
            lines.push_back("Each frame is " + std::to_string(w) + " x " + std::to_string(h) + " px; the sheet is " +
                            std::to_string(iw) + " x " + std::to_string(ih) + " px.");
        }
        if (const auto b = r.find("background"); b != r.end() && b->is_object() && json_string(*b, "colour", text))
            lines.push_back("Background keyed out: " + text + ".");
    } else if (a == BrowserAction::FixSheet) {
        const bool changed = r.value("changed", false);
        std::string pivot;
        json_string(r, "pivot", pivot);
        long long sw = 0, sh = 0;
        const bool haveCell = json_pair(r, "cell", w, h);
        const bool haveOld = json_pair(r, "sourceCell", sw, sh);
        const bool speedGiven = args.is_object() && args.contains("fps");  // a new speed alone rewrites the sheet entry
        if (!changed && speedGiven)
            lines.push_back("The picture needs no change (pivot " + pivot +
                            "): it is not rewritten, and the new speed is saved in the sheet entry of " +
                            (json_string(r, "path", text) ? text : std::string("the sheet")) + ".");
        else if (!changed)
            lines.push_back("The sheet needs no change (pivot " + pivot + "): nothing would be written.");
        else if (json_string(r, "path", text))
            lines.push_back("Would write " + text + " (pivot " + pivot + ").");
        if (haveCell)
            lines.push_back(
                "New cell " + std::to_string(w) + " x " + std::to_string(h) + " px" +
                (haveOld ? " (was " + std::to_string(sw) + " x " + std::to_string(sh) + ")" : std::string()) + ".");
        if (const auto m = r.find("mirrored"); m != r.end() && m->is_array()) {
            std::string list;
            for (const Json& i : *m)
                if (i.is_number()) list += (list.empty() ? "" : ", ") + std::to_string(i.get<long long>());
            lines.push_back(list.empty() ? "No frame is mirrored." : "Mirrored frames: " + list + ".");
        }
        if (const auto f = r.find("frames"); f != r.end() && f->is_array()) {
            std::string offsets;
            for (const Json& fr : *f) {
                long long dx = 0, dy = 0, idx = 0;
                if (!json_int(fr, "index", idx) || !json_pair(fr, "offset", dx, dy)) continue;
                offsets += (offsets.empty() ? "" : "; ") + std::to_string(idx) + ": " + std::to_string(dx) + "," +
                           std::to_string(dy);
            }
            if (!offsets.empty()) lines.push_back("Frame offsets (frame: dx,dy): " + offsets + ".");
        }
    } else if (a == BrowserAction::Retopologise) {
        // model.retopo has no dry run: these are the lines of its result, kept on screen after the run
        if (json_string(r, "summary", text)) lines.push_back(text);
        if (json_string(r, "path", text)) lines.push_back("Wrote " + text + ".");
        if (const auto rep = r.find("report"); rep != r.end() && rep->is_object()) {
            double mean = 0, largest = 0;
            if (json_double(*rep, "meanDistance", mean) && json_double(*rep, "maxDistance", largest))
                lines.push_back("Distance to the original: " + num_text(mean, 4) + " on average, " +
                                num_text(largest, 4) + " at most.");
            if (const auto uv = rep->find("uv"); uv != rep->end() && uv->is_object()) {
                long long charts = 0;
                json_int(*uv, "charts", charts);
                std::string line = "UVs: " + std::to_string(charts) + (charts == 1 ? " chart" : " charts");
                double share = 0;
                if (const auto s = uv->find("seamInSight");
                    s != uv->end() && s->is_object() && json_double(*s, "share", share))
                    line += ", " + num_text(share * 100.0, 0) + "% of the seam length in sight";
                lines.push_back(line + ".");
            }
        }
        if (const auto m = r.find("maps"); m != r.end() && m->is_object()) {
            std::string list;
            for (auto it = m->begin(); it != m->end(); ++it) list += (list.empty() ? "" : ", ") + it.key();
            lines.push_back("Maps baked: " + list + ".");
        }
        if (const auto rep = r.find("report"); rep != r.end() && rep->is_object())
            if (const auto wr = rep->find("warnings"); wr != rep->end() && wr->is_array())
                for (const Json& x : *wr)
                    if (x.is_string()) lines.push_back("Warning: " + x.get<std::string>());
    } else {
        if (json_int(r, "width", w) && json_int(r, "height", h))
            lines.push_back("Picture " + std::to_string(w) + " x " + std::to_string(h) + " px.");
        long long layers = 0, paths = 0, nodes = 0;
        json_int(r, "colours", layers);
        json_int(r, "paths", paths);
        json_int(r, "nodes", nodes);
        lines.push_back(std::to_string(layers) + " colours, " + std::to_string(paths) + " paths, " +
                        std::to_string(nodes) + " nodes.");
        double match = 0;
        if (json_double(r, "colourMatch", match))
            lines.push_back("Colour match " + num_text(match * 100.0, 1) + "% of the pixels.");
        if (json_string(r, "path", text)) lines.push_back("Would write " + text + ".");
    }
    if (const auto wr = r.find("warnings"); wr != r.end() && wr->is_array())
        for (const Json& x : *wr)
            if (x.is_string()) lines.push_back("Warning: " + x.get<std::string>());
    if (const std::string next = browser_action_next_step(r); !next.empty() && a != BrowserAction::TraceToVector)
        lines.push_back("Next: " + next);
    return lines;
}

std::string browser_action_done(BrowserAction a, const Json& r, std::string& file) {
    file.clear();
    if (!r.is_object()) return "Done.";
    std::string text;
    long long w = 0, h = 0;
    switch (a) {
        case BrowserAction::SheetFromVideo: {
            if (json_string(r, "out", file)) {
                std::string size;
                if (json_pair(r, "frameSize", w, h))
                    size = ", " + std::to_string(w) + " x " + std::to_string(h) + " px each";
                long long frames = 0;
                if (const auto l = r.find("loop"); l != r.end()) json_int(*l, "frames", frames);
                return "Wrote " + file + " (" + std::to_string(frames) + " frames" + size + ").";
            }
            return "Nothing was written.";
        }
        case BrowserAction::FixSheet: {
            const bool wrote = r.value("written", false);
            if (wrote && json_string(r, "path", file)) {
                const auto m = r.find("mirrored");
                const std::size_t flipped = m != r.end() && m->is_array() ? m->size() : 0;
                return "Wrote " + file +
                       (flipped ? " (" + std::to_string(flipped) + (flipped == 1 ? " frame" : " frames") + " mirrored)."
                                : std::string("."));
            }
            return "The picture needed no change, so no new file was written (a new speed alone is saved in the sheet "
                   "entry).";
        }
        case BrowserAction::TraceToVector: {
            if (json_string(r, "written", file)) {
                long long paths = 0, nodes = 0;
                json_int(r, "paths", paths);
                json_int(r, "nodes", nodes);
                return "Wrote " + file + " (" + std::to_string(paths) + " paths, " + std::to_string(nodes) + " nodes).";
            }
            return "Nothing was written.";
        }
        case BrowserAction::Retopologise: {
            if (json_string(r, "path", file)) {
                std::string summary;
                json_string(r, "summary", summary);
                return "Wrote " + file + (summary.empty() ? std::string(".") : ". " + summary);
            }
            return "Nothing was written.";
        }
    }
    return "Done.";
}

}  // namespace fa::editor
