// assets.move: rename and move project files and folders, rewriting what names them. What names a file is
// project.graph's answer (build_project_graph): there is no second list of who holds a path. A move is planned from the
// disk (read-only, any thread), checked by the host, then written all or nothing.
#include "fa/tooling/assets_move.h"

#include <algorithm>
#include <chrono>
#include <cstdint>
#include <deque>
#include <filesystem>
#include <map>
#include <mutex>
#include <set>
#include <utility>

#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/log.h"
#include "fa/core/reflect.h"
#include "fa/core/strings.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/project.h"
#include "fa/scene/components.h"
#include "fa/scene/dialogue.h"
#include "fa/scene/serialize.h"
#include "fa/scene/table.h"
#include "fa/scene/world.h"
#include "fa/tooling/project_graph.h"
#include "js_scan.h"
#include "json_scan.h"
#include "util.h"

namespace stdfs = std::filesystem;

namespace fa {

namespace {

constexpr std::size_t kMaxSources = 1000;
constexpr std::size_t kMaxListedRewrites = 500;
constexpr std::size_t kMaxListedMentions = 100;
constexpr std::size_t kMaxListedFiles = 2000;
constexpr std::size_t kMaxNeedles = 200;
constexpr std::size_t kMaxReferencesPerFile = 200000;  // a move rewrites all of a file's references, or none
constexpr std::uintmax_t kMaxMentionBytes = 1u << 20;
constexpr std::size_t kMaxJournalEntries = 32;
constexpr std::size_t kMaxJournalBytes = 256u << 20;
constexpr const char* kManifestName = "assets.json";

struct Rename {
    std::string from, to;
    bool folder = false;
    bool sidecar = false;
};

struct Rewrite {
    std::string oldPath, newPath;
    std::string before, after;
    std::vector<std::pair<std::size_t, std::size_t>> replaced;  // byte ranges of `after` that hold new paths
    std::size_t references = 0;
    bool restored = false;  // `after` is the file as it was before the move this one reverses
};

struct Mention {
    std::string file;
    int line = 0;
    std::string text;
    std::string why;
};

// One finished move, kept so that the reverse request (an undo, a redo) puts back the very bytes.
struct JournalEntry {
    std::string project;
    std::vector<std::pair<std::string, std::string>> requested;
    std::vector<Rename> renames;
    struct File {
        std::string oldPath, newPath, before, afterHash;
    };
    std::vector<File> files;
    std::size_t bytes = 0;
};

std::mutex& journal_mutex() {
    static std::mutex m;
    return m;
}
std::deque<std::shared_ptr<const JournalEntry>>& journal() {
    static std::deque<std::shared_ptr<const JournalEntry>> j;
    return j;
}

[[noreturn]] void refuse(const std::string& code, const std::string& message, const std::string& hint) {
    throw CommandError(code, message, hint);
}

std::string name_of(const std::string& path) {
    const std::size_t slash = path.find_last_of('/');
    return slash == std::string::npos ? path : path.substr(slash + 1);
}

std::string joined(const std::string& folder, const std::string& name) {
    return folder.empty() ? name : folder + "/" + name;
}

bool under(const std::string& path, const std::string& folder) {
    return path.size() > folder.size() && path[folder.size()] == '/' && path.compare(0, folder.size(), folder) == 0;
}

// "assets/a.png" from "scenes" -> "../assets/a.png"; inside `folder` -> "x.png".
std::string relative_path(const std::string& target, const std::string& folder) {
    const std::vector<std::string> t = split(target, '/');
    const std::vector<std::string> f = folder.empty() ? std::vector<std::string>{} : split(folder, '/');
    std::size_t same = 0;
    while (same < f.size() && same + 1 < t.size() && f[same] == t[same]) ++same;
    std::string out;
    for (std::size_t i = same; i < f.size(); ++i) out += "../";
    for (std::size_t i = same; i < t.size(); ++i) {
        if (i > same) out += '/';
        out += t[i];
    }
    return out;
}

// The same as a script or a module writes it: "./x" or "../x".
std::string relative_spec(const std::string& target, const std::string& folder) {
    std::string r = relative_path(target, folder);
    if (!starts_with(r, "../")) r.insert(0, "./");
    return r;
}

std::string percent_encode_uri(const std::string& s) {
    static constexpr char kHex[] = "0123456789ABCDEF";
    std::string out;
    for (const char c : s) {
        const auto u = static_cast<unsigned char>(c);
        const bool plain = (u >= 'a' && u <= 'z') || (u >= 'A' && u <= 'Z') || (u >= '0' && u <= '9') ||
                           std::string_view("-._~!$&'()*+,;=@/").find(c) != std::string_view::npos;
        if (plain) {
            out += c;
        } else {
            out += '%';
            out += kHex[u >> 4];
            out += kHex[u & 15];
        }
    }
    return out;
}

// A text with some byte ranges replaced; `spans` gets where the new pieces landed.
struct Edit {
    std::size_t begin, end;
    std::string text;
};
std::string spliced(const std::string& source, std::vector<Edit>& edits,
                    std::vector<std::pair<std::size_t, std::size_t>>& spans) {
    std::sort(edits.begin(), edits.end(), [](const Edit& a, const Edit& b) { return a.begin < b.begin; });
    std::string out;
    std::size_t at = 0;
    for (const Edit& e : edits) {
        if (e.begin < at || e.end > source.size()) continue;  // two edges at one place: the first stands
        out.append(source, at, e.begin - at);
        spans.emplace_back(out.size(), out.size() + e.text.size());
        out += e.text;
        at = e.end;
    }
    out.append(source, at, std::string::npos);
    return out;
}

// The extension that says what a file is: the two-part ones of the engine's documents first.
std::string kind_suffix(const std::string& path) {
    const std::string lower = to_lower(name_of(path));
    for (const char* s :
         {".anim.json",      ".anim.js",       ".animgraph.json", ".archive.json",  ".audio.json", ".biomes.json",
          ".daycycle.json",  ".image.json",    ".impostor.json",  ".import.json",   ".kit.json",   ".level.json",
          ".levelbake.json", ".lightmap.json", ".material.json",  ".mcp.js",        ".model.json", ".moods.json",
          ".motiondb.json",  ".note.json",     ".perf.json",      ".prefab.json",   ".probe.json", ".rewrite.json",
          ".rig.json",       ".scene.json",    ".scriptmap.json", ".sfx.json",      ".song.json",  ".table.json",
          ".terrains.json",  ".test.js",       ".tileset.json",   ".timeline.json", ".vfx.json",   ".visemes.json",
          ".voxel.json",     ".weather.json",  ".world.json",     ".worldmap.json"})
        if (ends_with(lower, s)) return s;
    return fs::extension(lower);
}

// The names on disk, a folder's listing read once.
struct Disk {
    stdfs::path root;
    std::map<std::string, std::vector<std::string>> listings;

    stdfs::path os(const std::string& rel) const { return fs::os_path(root / fs::path_from_utf8(rel)); }

    const std::vector<std::string>& names(const std::string& folder) {
        const auto it = listings.find(folder);
        if (it != listings.end()) return it->second;
        std::vector<std::string> out;
        std::error_code ec;
        for (stdfs::directory_iterator d(folder.empty() ? fs::os_path(root) : os(folder), ec), end; !ec && d != end;
             d.increment(ec))
            out.push_back(fs::path_to_utf8(d->path().filename()));
        std::sort(out.begin(), out.end());
        return listings.emplace(folder, std::move(out)).first->second;
    }
    // The entry of `folder` that a disk which ignores case takes `name` for: the exact one first; "" when none.
    std::string stored(const std::string& folder, const std::string& name) {
        const std::vector<std::string>& all = names(folder);
        if (std::binary_search(all.begin(), all.end(), name)) return name;
        for (const std::string& n : all)
            if (fs::same_name_ignoring_case(n, name)) return n;
        return {};
    }
    // `rel` with each part spelt as on disk; "" when a part is missing.
    std::string spelt(const std::string& rel) {
        std::string out;
        for (const std::string& part : split(rel, '/')) {
            const std::string s = stored(out, part);
            if (s.empty()) return {};
            out = joined(out, s);
        }
        return out;
    }
    bool folder(const std::string& rel) {
        std::error_code ec;
        return !rel.empty() && stdfs::is_directory(os(rel), ec);
    }
    bool file(const std::string& rel) {
        std::error_code ec;
        return stdfs::is_regular_file(os(rel), ec);
    }
};

std::string clean_argument(const Json& v, const std::string& pointer, bool rootAllowed, bool* trailingSlash) {
    if (!v.is_string())
        refuse("invalid_argument", pointer + ": expected a project-relative path (a string).",
               "Write it like \"assets/hero.png\".");
    std::string p = v.get<std::string>();
    std::replace(p.begin(), p.end(), '\\', '/');
    while (starts_with(p, "./")) p.erase(0, 2);
    if (trailingSlash) *trailingSlash = p.size() > 1 && p.back() == '/';
    while (p.size() > 1 && p.back() == '/') p.pop_back();
    if (p == ".") p.clear();
    if (p.empty()) {
        if (rootAllowed) return p;
        refuse("invalid_argument", pointer + ": an empty path names nothing.", "Write it like \"assets/hero.png\".");
    }
    const auto normal = fs::normalize_checked(p);
    if (fs::is_absolute(p) || p[0] == '/' || !normal || *normal != p || p.find('\0') != std::string::npos)
        refuse(
            "invalid_argument", pointer + ": '" + v.get<std::string>() + "' is not a plain path inside the project.",
            "Give the path relative to the project folder, with forward slashes and no \"..\": \"assets/hero.png\".");
    return p;
}

// The folders whose names the engine looks for.
bool convention_folder(const std::string& path) {
    for (const char* name :
         {"assets", "scenes", "scripts", "locales", "tools", "tests", "shaders", "materials", "prefabs"})
        if (path == name) return true;
    return false;
}

bool generated_path(const std::string& path) {
    const std::string lower = to_lower(path);
    for (const char* top : {"build", "exports", "node_modules"})
        if (lower == top || starts_with(lower, std::string(top) + "/")) return true;
    return lower.find("/node_modules") != std::string::npos;
}

void check_writable_path(const std::string& projectDir, const std::string& rel, const std::string& pointer) {
    if (generated_path(rel))
        refuse("protected_path", pointer + ": '" + rel + "' is in a generated folder.",
               "build/, exports/ and node_modules/ are made again by the tools; move the sources instead.");
    auto r = fs::resolve_for_write_in(stdfs::path(fs::path_from_utf8(projectDir)), fs::WriteRoot::Project, rel,
                                      /*allowAnywhere=*/false, fs::ManagedFolders::Refuse);
    if (!r)
        refuse(fs::path_error_code(r.error()).empty() ? "protected_path" : std::string(fs::path_error_code(r.error())),
               pointer + ": " + r.error().message, r.error().hint);
}

// A field that holds a name or words to show (EntityInfo's, Text.text, a label): a move never rewrites it, on disk or in
// memory, even when what it says is the path of a file that moves.
bool holds_words(std::string_view type, const FieldInfo& f) {
    if (f.kind == FieldKind::Asset) return false;
    if (type == "EntityInfo") return true;  // id, name, tags (`prefab` is followed by hand)
    for (const char* name : {"text", "label", "tooltip", "placeholder", "format", "prefix", "suffix"})
        if (f.name == name) return true;
    return false;
}

// The same for the place of a string in a scene or a prefab: under .../<Component>/<field>, or an entity's id, name or tags.
bool words_at(const std::string& pointer) {
    const std::vector<std::string> parts = split(pointer, '/');
    bool component = false;
    for (std::size_t i = 0; i + 1 < parts.size(); ++i) {
        component = component || parts[i] == "components";
        const TypeInfo* type = TypeRegistry::global().find(parts[i]);
        if (!type) continue;
        for (const FieldInfo& f : type->fields)
            if (f.name == parts[i + 1]) return holds_words(type->name, f);
    }
    if (component || parts.empty()) return false;
    if (parts.back() == "id" || parts.back() == "name") return true;
    return parts.size() > 1 && parts[parts.size() - 2] == "tags";
}

// A field of the open scene that can hold the path of a file.
bool holds_path(std::string_view type, const FieldInfo& f) {
    return f.serialized && !holds_words(type, f) &&
           (f.kind == FieldKind::String || f.kind == FieldKind::Asset || f.kind == FieldKind::Json);
}

// The new path for `text` when it names a moved file, as the rewrite on disk reads it: a string of a document names a
// file only when it has a '.', an asset field always.
const std::string* followed_text(const std::string& text, bool assetField, const AssetMove& move) {
    if (!assetField && (text.size() < 3 || text.size() > 512 || text.find('.') == std::string::npos)) return nullptr;
    return move.followed(text);
}

// Every string of a component's field that names a moved file takes the new one.
bool follow_move(Json& value, const AssetMove& move, int depth) {
    bool changed = false;
    if (value.is_string()) {
        if (const std::string* to = followed_text(value.get_ref<const std::string&>(), false, move)) {
            value = *to;
            changed = true;
        }
    } else if (value.is_structured() && depth < tooling_detail::kMaxJsonDepth) {
        for (Json& item : value) changed = follow_move(item, move, depth + 1) || changed;
    }
    return changed;
}

// Whether follow_move would change `value`, without copying it.
bool names_moved(const Json& value, const AssetMove& move, int depth) {
    if (value.is_string()) return followed_text(value.get_ref<const std::string&>(), false, move) != nullptr;
    if (value.is_structured() && depth < tooling_detail::kMaxJsonDepth)
        for (const Json& item : value)
            if (names_moved(item, move, depth + 1)) return true;
    return false;
}

// The reflected fields of `object` that name a moved file, as a patch; null when none does. It runs on every component of
// the open scene on the main thread, so a field that names no moved file allocates nothing.
Json moved_fields(const TypeInfo& type, const void* object, const AssetMove& move) {
    Json patch;
    for (const FieldInfo& f : type.fields) {
        if (!holds_path(type.name, f)) continue;
        if (f.kind == FieldKind::Json) {
            const Json& held = *static_cast<const Json*>(f.ptr(object));
            if (!names_moved(held, move, 0)) continue;
            Json value = held;
            follow_move(value, move, 0);
            patch[f.name] = std::move(value);
        } else if (const std::string* to = followed_text(*static_cast<const std::string*>(f.ptr(object)),
                                                         f.kind == FieldKind::Asset, move)) {
            patch[f.name] = *to;
        }
    }
    return patch;
}

}  // namespace

std::string asset_kind_suffix(const std::string& path) { return kind_suffix(path); }

bool asset_folder_fixed(const std::string& path) { return convention_folder(path); }

struct AssetMove::Data {
    std::string project;  // UTF-8
    stdfs::path root;
    bool dryRun = false;
    bool committed = false;
    std::vector<std::pair<std::string, std::string>> requested;
    std::vector<Rename> renames;
    std::vector<Rewrite> rewrites;
    std::vector<Mention> mentions;
    std::size_t mentionTotal = 0;
    std::map<std::string, std::size_t> folderFiles;  // moved folder -> files in it
    std::map<std::string, std::string> literals;     // a string that names a moved file -> its new path
    std::size_t searched = 0;                        // the renames whose mentions were looked for
    std::map<std::string, std::string> fileMoves;
    std::vector<std::pair<std::string, std::string>> folderMoves;
    std::vector<std::pair<std::string, std::string>> pairs;  // every rename, as hosts read them

    void index() {
        pairs.clear();
        for (const Rename& r : renames) pairs.emplace_back(r.from, r.to);
        fileMoves.clear();
        folderMoves.clear();
        for (const Rename& r : renames) {
            if (r.folder)
                folderMoves.emplace_back(r.from, r.to);
            else
                fileMoves.emplace(r.from, r.to);
        }
    }
    std::string moved_to(const std::string& path) const {
        const auto it = fileMoves.find(path);
        if (it != fileMoves.end()) return it->second;
        for (const auto& [from, to] : folderMoves) {
            if (path == from) return to;
            if (under(path, from)) return to + path.substr(from.size());
        }
        return {};
    }
    std::string new_name(const std::string& path) const {
        std::string n = moved_to(path);
        return n.empty() ? path : n;
    }
    std::string full(const std::string& rel) const { return fs::path_to_utf8(root / fs::path_from_utf8(rel)); }
    std::optional<std::string> read(const std::string& rel) const {
        return tooling_detail::read_file(fs::os_path(root / fs::path_from_utf8(rel)));
    }
    void mention(std::string file, int line, std::string text, std::string why) {
        ++mentionTotal;
        if (mentions.size() >= kMaxListedMentions) return;
        if (text.size() > 160) {
            std::size_t cut = 157;
            while (cut > 0 && (static_cast<unsigned char>(text[cut]) & 0xC0) == 0x80) --cut;
            text = text.substr(0, cut) + "...";
        }
        mentions.push_back({std::move(file), line, std::move(text), std::move(why)});
    }
};

struct AssetMoveBuilder {
    AssetMove::Data& d;
    const std::atomic<bool>* cancel;
    Disk disk;
    ProjectGraph graph;
    std::set<std::string> files;
    std::set<std::string> folders;
    std::map<std::string, std::vector<const GraphEdge*>> edgesFrom, edgesTo;

    void cancelled() const {
        if (cancel && cancel->load()) refuse("cancelled", "assets.move was cancelled.", "Run it again.");
    }

    void read_project() {
        auto g = build_project_graph(d.project, cancel, kMaxReferencesPerFile);
        cancelled();
        if (!g) refuse("io_error", g.error().message, g.error().hint);
        graph = std::move(*g);
        if (graph.truncated)
            refuse("limit_exceeded",
                   "The project has more than " + std::to_string(kMaxGraphFiles) +
                       " files: not every reference could be found, so nothing was moved.",
                   "Take generated files out of the project folder (or into build/) and try again.");
        if (!graph.cut.empty())
            refuse("limit_exceeded",
                   "'" + graph.cut + "' names more than " + std::to_string(kMaxReferencesPerFile) +
                       " files or paths: not every reference could be rewritten, so nothing was moved.",
                   "Split that file into smaller ones and try again.");
        for (const std::string& f : graph.files) {
            files.insert(f);
            for (std::string p = fs::parent(f); !p.empty(); p = fs::parent(p))
                if (!folders.insert(p).second) break;
        }
        for (const GraphEdge& e : graph.edges) {
            edgesFrom[e.from].push_back(&e);
            if (e.exists) edgesTo[e.to].push_back(&e);
        }
    }

    [[noreturn]] void missing(const std::string& path, const std::string& pointer) {
        std::vector<std::string> candidates(files.begin(), files.end());
        candidates.insert(candidates.end(), folders.begin(), folders.end());
        std::string hint = did_you_mean(path, candidates, 0);
        const std::string spelt = disk.spelt(path);
        if (!spelt.empty()) hint = "Did you mean '" + spelt + "'? Paths are written with the case the disk has.";
        if (hint.empty()) hint = "asset.list and fs.list show what the project has.";
        refuse("not_found", pointer + ": no file or folder '" + path + "' in the project.", hint);
    }

    // ---- what moves -----------------------------------------------------------------------------------------------

    struct Pair {
        std::string from, to;
        bool folder = false;
        std::string pointer;
    };

    std::vector<Pair> pairs(const Json& args) {
        const auto from = args.find("from");
        const auto to = args.find("to");
        if (from == args.end() || to == args.end())
            refuse("invalid_argument", "assets.move needs `from` and `to`.",
                   "{\"from\": \"assets/hero.png\", \"to\": \"assets/characters/hero.png\"}");
        std::vector<Pair> out;
        const bool many = from->is_array();
        const std::size_t count = many ? from->size() : 1;
        if (count == 0) refuse("invalid_argument", "/from: the list is empty.", "Name at least one file or folder.");
        if (count > kMaxSources)
            refuse("limit_exceeded",
                   "/from: " + std::to_string(count) + " paths; at most " + std::to_string(kMaxSources) + " at once.",
                   "Move their folder, or call assets.move again for the rest.");
        if (to->is_array() && (!many || to->size() != count))
            refuse("invalid_argument", "/to: a list of destinations needs a list in `from` of the same length.",
                   "Give one destination for each source, or one existing folder as `to`.");
        for (std::size_t i = 0; i < count; ++i) {
            Pair p;
            p.pointer = many ? "/from/" + std::to_string(i) : "/from";
            p.from = clean_argument(many ? (*from)[i] : *from, p.pointer, false, nullptr);
            const bool isFile = files.count(p.from) > 0;
            p.folder = !isFile && disk.folder(p.from) && disk.spelt(p.from) == p.from;
            if (!isFile && !p.folder) {
                if (disk.spelt(p.from) != p.from || !disk.file(p.from)) missing(p.from, p.pointer);
            }
            out.push_back(std::move(p));
        }
        // A path inside a folder that moves goes with it.
        std::set<std::string> movedFolders;
        for (const Pair& p : out)
            if (p.folder) movedFolders.insert(p.from);
        std::set<std::string> seen;
        std::vector<Pair> kept;
        for (Pair& p : out) {
            bool inside = false;
            for (std::string f = fs::parent(p.from); !f.empty() && !inside; f = fs::parent(f))
                inside = movedFolders.count(f) > 0;
            if (!inside && seen.insert(p.from).second) kept.push_back(std::move(p));
        }
        if (to->is_array()) {
            std::vector<Pair> exact;
            for (std::size_t i = 0; i < count; ++i) {
                const std::string toPointer = "/to/" + std::to_string(i);
                const std::string f = clean_argument((*from)[i], "/from/" + std::to_string(i), false, nullptr);
                for (Pair& p : kept)
                    if (p.from == f && p.to.empty()) {
                        p.to = clean_argument((*to)[i], toPointer, false, nullptr);
                        break;
                    }
            }
            return kept;
        }
        bool slash = false;
        const std::string dest = clean_argument(*to, "/to", true, &slash);
        const bool intoFolder =
            dest.empty() || folders.count(dest) > 0 || (disk.folder(dest) && disk.spelt(dest) == dest);
        if (!intoFolder && (many || slash))
            refuse("not_found", "/to: there is no folder '" + dest + "'.",
                   many ? "Several paths move into a folder that exists; make it first (fs.write a file into it) or "
                          "name one that is there."
                        : "Without the trailing '/', `to` is the new path of the file or folder.");
        for (Pair& p : kept) p.to = intoFolder ? joined(dest, name_of(p.from)) : dest;
        return kept;
    }

    // `reverses`: a move this process made is being undone, and gave the folder that name.
    void check_source(const Pair& p, bool reverses) {
        const std::string lower = to_lower(p.from);
        if (lower == to_lower(kProjectFileName) || lower == to_lower(kFeedbackFileName) || lower == kManifestName)
            refuse("protected_path", p.pointer + ": the engine finds " + p.from + " by that name; it cannot move.",
                   "Move other files; this one stays at the project root.");
        if (p.folder && !reverses && convention_folder(p.from))
            refuse("protected_path", p.pointer + ": the engine looks for the folder '" + p.from + "/' by that name.",
                   "Move what is inside it instead.");
        check_writable_path(d.project, p.from, p.pointer);
    }

    void check_locale(const std::string& from) {
        if (!starts_with(from, "locales/") && from != "locales") return;
        for (const GraphEdge* e : edgesTo[from])
            if (e->kind == "localization")
                refuse("unsupported", "'" + from + "' is the table of a language: its file name is the language code.",
                       "Change localization.languages in factoria.json first, or keep the name.");
    }

    void check_destination(const Pair& p, const std::string& pointer) {
        if (p.to == p.from || under(p.to, p.from))
            refuse("invalid_argument", pointer + ": '" + p.from + "' cannot move inside itself.",
                   "Choose a destination outside it.");
        check_writable_path(d.project, p.to, pointer);
        const std::string lower = to_lower(p.to);
        if (lower == to_lower(kProjectFileName) || lower == to_lower(kFeedbackFileName) || lower == kManifestName)
            refuse("protected_path", pointer + ": " + p.to + " is a file of the engine.", "Choose another name.");
        if (!p.folder && (kind_suffix(p.from) != kind_suffix(p.to) ||
                          to_lower(fs::extension(p.from)) != to_lower(fs::extension(p.to))))
            refuse("invalid_argument",
                   pointer + ": '" + name_of(p.to) + "' would change what kind of file '" + name_of(p.from) + "' is.",
                   "Keep the extension '" + kind_suffix(p.from) + "'.");
        // The parts that exist keep their spelling, and nothing is in the way.
        std::string folder;
        const std::vector<std::string> parts = split(p.to, '/');
        for (std::size_t i = 0; i < parts.size(); ++i) {
            const std::string here = joined(folder, parts[i]);
            const std::string stored = disk.stored(folder, parts[i]);
            const bool last = i + 1 == parts.size();
            if (stored.empty()) break;
            const std::string there = joined(folder, stored);
            if (last) {
                const bool itself = fs::parent(p.from) == folder && stored == name_of(p.from);  // only the case changes
                if (!itself)
                    refuse("already_exists", pointer + ": '" + there + "' already exists.",
                           "Choose another name; assets.move never overwrites.");
            } else {
                if (stored != parts[i])
                    refuse("invalid_argument", pointer + ": the folder is spelt '" + there + "', not '" + here + "'.",
                           "Write the path with the case the disk has.");
                if (!disk.folder(there))
                    refuse("invalid_argument", pointer + ": '" + there + "' is a file, not a folder.",
                           "Choose a folder for the destination.");
            }
            folder = there;
        }
    }

    // Nothing is at `to`, or only `from` itself (a rename that changes the case).
    bool destination_free(const std::string& to, const std::string& from) {
        const std::string folder = fs::parent(to);
        if (!folder.empty() && disk.spelt(folder).empty()) return true;
        const std::string stored = disk.stored(folder, name_of(to));
        return stored.empty() || (fs::parent(from) == folder && stored == name_of(from));
    }

    // A file that goes along with `owner`, when it is there and nothing else claims it.
    void sidecar(std::vector<Rename>& out, const std::string& from, const std::string& to) {
        if (!files.count(from) || from == to) return;
        for (const Rename& r : out)
            if (r.from == from || (r.folder && under(from, r.from))) return;
        if (!destination_free(to, from))
            refuse("already_exists",
                   "'" + to + "' already exists, and '" + from + "' belongs to a file that moves there.",
                   "Move or delete '" + to + "' first.");
        check_writable_path(d.project, from, "/from");
        check_writable_path(d.project, to, "/to");
        out.push_back({from, to, false, true});
    }

    // Another file of the folder with the same name and another extension of the group: a `<stem>.*` sidecar may be its.
    bool shares_stem(const std::string& path, std::initializer_list<const char*> extensions,
                     const std::vector<Rename>& moving) {
        const std::string stem = path.substr(0, path.size() - fs::extension(path).size());
        for (const char* ext : extensions) {
            const std::string other = stem + ext;
            if (other == path || !files.count(other)) continue;
            bool moves = false;
            for (const Rename& r : moving) moves = moves || r.from == other;
            if (!moves) return true;
        }
        return false;
    }

    void sidecars(std::vector<Rename>& out) {
        const std::size_t sources = out.size();
        for (std::size_t i = 0; i < sources; ++i) {
            const Rename r = out[i];
            if (r.folder) continue;
            const std::string ext = to_lower(fs::extension(r.from));
            const std::string stem = r.from.substr(0, r.from.size() - fs::extension(r.from).size());
            const std::string newStem = r.to.substr(0, r.to.size() - fs::extension(r.to).size());
            sidecar(out, r.from + ".import.json", r.to + ".import.json");
            if (ends_with(to_lower(r.from), ".scene.json"))
                sidecar(out, r.from.substr(0, r.from.size() - 11) + ".import.json",
                        r.to.substr(0, r.to.size() - 11) + ".import.json");
            if (tooling_detail::is_audio_file(r.from) && !shares_stem(r.from, {".wav", ".ogg", ".mp3", ".qoa"}, out))
                sidecar(out, stem + ".visemes.json", newStem + ".visemes.json");
            if ((ext == ".glb" || ext == ".gltf" || ext == ".obj") &&
                !shares_stem(r.from, {".glb", ".gltf", ".obj"}, out))
                for (const char* s : {".impostor.json", ".impostor.png", ".impostor.normal.png"})
                    sidecar(out, stem + s, newStem + s);
            if (ext == ".png" || ext == ".jpg" || ext == ".jpeg" || ext == ".tga" || ext == ".bmp") {
                if (shares_stem(r.from, {".png", ".jpg", ".jpeg", ".tga", ".bmp"}, out)) continue;
                sidecar(out, stem + ".image.json", newStem + ".image.json");
                std::vector<std::string> terrains;
                for (auto it = files.lower_bound(stem + "."); it != files.end() && starts_with(*it, stem + "."); ++it)
                    if (ends_with(*it, ".terrains.json") && it->find('/', stem.size()) == std::string::npos)
                        terrains.push_back(*it);
                for (const std::string& t : terrains) sidecar(out, t, newStem + t.substr(stem.size()));
            }
        }
    }

    // A model that changes folder takes what it can only reach from beside it: a .gltf's buffers and images must stay
    // inside its folder; an .obj takes the .mtl nothing else uses.
    void model_files(std::vector<Rename>& out) {
        for (std::size_t i = 0; i < out.size(); ++i) {
            const Rename r = out[i];
            if (r.folder) continue;
            const std::string ext = to_lower(fs::extension(r.from));
            const std::string oldFolder = fs::parent(r.from), newFolder = fs::parent(r.to);
            if (ext == ".obj") {
                const std::string stem = r.from.substr(0, r.from.size() - 4);
                for (const GraphEdge* e : edgesFrom[r.from]) {
                    if (e->kind != "mtllib" || !e->exists || e->to != stem + ".mtl") continue;
                    bool others = false;
                    for (const GraphEdge* u : edgesTo[e->to]) others = others || (u->from != r.from && !u->weak);
                    if (!others) sidecar(out, e->to, r.to.substr(0, r.to.size() - 4) + ".mtl");
                }
            } else if (ext == ".gltf" && oldFolder != newFolder) {
                for (const GraphEdge* e : edgesFrom[r.from]) {
                    if ((e->kind != "buffer" && e->kind != "image") || !e->exists) continue;
                    const std::string target = e->to;
                    std::string now = target;
                    for (const Rename& m : out) {
                        if (m.from == target)
                            now = m.to;
                        else if (m.folder && under(target, m.from))
                            now = m.to + target.substr(m.from.size());
                    }
                    if (newFolder.empty() || under(now, newFolder)) continue;
                    const bool beside = oldFolder.empty() || under(target, oldFolder);
                    bool shared = false;
                    for (const GraphEdge* u : edgesTo[target])
                        shared = shared || ((u->kind == "buffer" || u->kind == "image") && u->from != r.from &&
                                            !moving(out, u->from));
                    if (now != target || !beside || shared)
                        refuse("unsupported",
                               "'" + r.from + "' reads '" + target +
                                   "', which a .gltf can only do from inside its own folder" +
                                   (shared ? " (another model that stays reads it too)." : "."),
                               "Move the whole folder '" + (oldFolder.empty() ? r.from : oldFolder) + "' instead.");
                    const std::string inside = oldFolder.empty() ? target : target.substr(oldFolder.size() + 1);
                    sidecar(out, target, joined(newFolder, inside));
                }
            }
        }
    }

    static bool moving(const std::vector<Rename>& out, const std::string& path) {
        for (const Rename& m : out)
            if (m.from == path || (m.folder && under(path, m.from))) return true;
        return false;
    }

    // A dialogue that changes its name takes its voice recordings (assets/voice/<language>/<name>/).
    void voices(std::vector<Rename>& out) {
        const std::size_t count = out.size();
        for (std::size_t i = 0; i < count; ++i) {
            const Rename r = out[i];
            if (r.folder || !ends_with(to_lower(r.from), kDialogueSuffix)) continue;
            auto stem_of = [](const std::string& path) {
                const std::string n = name_of(path);
                return n.substr(0, n.size() - std::string_view(kDialogueSuffix).size());
            };
            const std::string oldStem = stem_of(r.from), newStem = stem_of(r.to);
            if (dialogue_file_key(oldStem) == dialogue_file_key(newStem)) continue;
            bool kept = false;
            for (const std::string& f : files)
                kept = kept || (ends_with(to_lower(f), kDialogueSuffix) && !moving(out, f) &&
                                dialogue_file_key(stem_of(f)) == dialogue_file_key(oldStem));
            if (kept) continue;
            std::vector<std::string> recordings;
            for (const std::string& f : folders) {
                const std::vector<std::string> parts = split(f, '/');
                if (parts.size() == 4 && parts[0] == "assets" && parts[1] == "voice" &&
                    dialogue_file_key(parts[3]) == dialogue_file_key(oldStem))
                    recordings.push_back(f);
            }
            for (const std::string& f : recordings) {
                if (moving(out, f)) continue;
                const std::string to = joined(fs::parent(f), newStem);
                if (!destination_free(to, f))
                    refuse("already_exists",
                           "'" + to + "' already exists: the recordings of '" + r.from + "' cannot follow it.",
                           "Choose another name for the dialogue, or move that folder first.");
                out.push_back({f, to, true, true});
            }
        }
    }

    // ---- what is rewritten ----------------------------------------------------------------------------------------

    void rewrite_json(const std::string& file, const std::string& text, const std::vector<const GraphEdge*>& edges,
                      std::vector<Edit>& edits, std::size_t& references) {
        const bool gltf = ends_with(to_lower(file), ".gltf");
        const bool entities = ends_with(to_lower(file), ".scene.json") || ends_with(to_lower(file), ".prefab.json");
        const std::string newFile = d.new_name(file);
        std::multimap<std::string, const GraphEdge*> byPointer;
        for (const GraphEdge* e : edges) byPointer.emplace(e->pointer, e);
        std::set<std::string> manifestKeys;
        if (file == kManifestName) {
            tooling_detail::scan_json_text(
                text, cancel, [&](const std::string& s, bool isKey, const auto&, std::size_t, std::size_t) {
                    if (isKey) manifestKeys.insert(s);
                    return true;
                });
        }
        tooling_detail::scan_json_text(
            text, cancel,
            [&](const std::string& s, bool isKey, const auto& pointer, std::size_t begin, std::size_t end) {
                const std::string at = pointer();
                const auto range = byPointer.equal_range(at);
                for (auto it = range.first; it != range.second; ++it) {
                    const GraphEdge& e = *it->second;
                    std::string value;
                    if (e.kind == "table") {
                        if (isKey || !table_renamed(e.to, s, value)) continue;
                    } else if (gltf) {
                        if (isKey) continue;
                        const std::string target = d.new_name(e.to);
                        const std::string oldUri = relative_path(e.to, fs::parent(file));
                        const std::string newUri = relative_path(target, fs::parent(newFile));
                        if (oldUri == newUri) continue;
                        value = percent_encode_uri(newUri);
                    } else {
                        if (s != e.written || e.kind == "localization") continue;
                        if (entities && e.kind == "string" && words_at(at)) continue;
                        value = d.moved_to(e.to);
                        if (value.empty()) continue;
                        if (isKey && manifestKeys.count(value)) {
                            d.mention(newFile, 0, s, "assets.json already has an entry for the new path");
                            continue;
                        }
                    }
                    edits.push_back({begin, end, Json(value).dump()});
                    ++references;
                    break;
                }
                return true;
            });
    }

    // A `row` column names its table by the table's name, which is the file name unless the table says another.
    bool table_renamed(const std::string& table, const std::string& written, std::string& newName) {
        const std::string now = d.moved_to(table);
        if (now.empty()) return false;
        auto stem = [](const std::string& path) {
            const std::string n = name_of(path);
            return n.substr(0, n.size() - std::string_view(kTableSuffix).size());
        };
        newName = stem(now);
        return written == stem(table) && newName != written;
    }

    void rewrite_script(const std::string& file, const std::string& text, const std::vector<const GraphEdge*>& edges,
                        std::vector<Edit>& edits, std::size_t& references) {
        const std::string newFile = d.new_name(file);
        const std::string folder = fs::parent(file), newFolder = fs::parent(newFile);
        std::map<std::string, std::string> replacements;  // the text of a literal -> its new text
        for (const GraphEdge* e : edges) {
            if (e->spec.empty() || !e->exists) continue;
            const bool relative = starts_with(e->spec, "./") || starts_with(e->spec, "../");
            std::string spec = e->spec, query;
            std::string target = e->to, now = d.new_name(target);
            const bool import = e->kind == "import";
            if (import) {
                const std::size_t q = spec.find('?');
                if (q != std::string::npos) {
                    query = spec.substr(q);
                    spec.resize(q);
                }
                if (spec.find('*') != std::string::npos) {  // a glob: only its folder can follow
                    const std::string from = fs::parent(target);
                    const std::string to = d.moved_to(from);
                    target = joined(from, name_of(spec));
                    now = joined(to.empty() ? from : to, name_of(spec));
                } else if (!ends_with(to_lower(spec), ".js") && ends_with(target, ".js") &&
                           ends_with(now, ".js")) {  // written without its extension
                    target.resize(target.size() - 3);
                    now.resize(now.size() - 3);
                }
            }
            std::string value;
            if (relative) {
                value = relative_spec(now, newFolder);
                if (value == relative_spec(target, folder)) continue;
            } else {
                if (now == target) continue;
                value = starts_with(spec, "/") ? "/" + now : now;
            }
            replacements.emplace(e->spec, value + query);
        }
        if (replacements.empty()) return;
        const tooling_detail::Masked m = tooling_detail::mask_source(text);
        tooling_detail::for_each_plain_literal(m.code, [&](std::size_t start, std::size_t len) {
            const auto it = replacements.find(m.code.substr(start, len));
            if (it == replacements.end()) return true;
            const char quote = m.code[start - 1];
            std::string value;
            for (const char c : it->second) {
                if (c == quote || c == '\\' || (quote == '`' && c == '$')) value += '\\';
                value += c;
            }
            edits.push_back({start, start + len, value});
            ++references;
            return true;
        });
    }

    // .obj and .mtl (a relative name at the end of a line) and .dialogue (`call` names and `#voice:` paths).
    void rewrite_lines(const std::string& file, const std::string& text, const std::vector<const GraphEdge*>& edges,
                       std::vector<Edit>& edits, std::size_t& references) {
        const std::string newFile = d.new_name(file);
        std::multimap<int, const GraphEdge*> byLine;
        for (const GraphEdge* e : edges)
            if (e->line > 0) byLine.emplace(e->line, e);
        const std::string folder = fs::parent(file);
        // The graph names a `call` once per function, so every line of a moved one is looked for here.
        std::map<std::string, std::string> calls;  // function -> the file its script moves to
        for (const GraphEdge* e : edges)
            if (e->kind == "call" && d.new_name(e->to) != e->to) calls.emplace(script_name(e->to), d.new_name(e->to));
        std::size_t at = 0;
        int lineNo = 0;
        while (at < text.size()) {
            ++lineNo;
            std::size_t end = text.find('\n', at);
            if (end == std::string::npos) end = text.size();
            std::size_t stop = end;
            while (stop > at && (text[stop - 1] == '\r' || text[stop - 1] == ' ' || text[stop - 1] == '\t')) --stop;
            const std::string line = text.substr(at, stop - at);
            const auto range = byLine.equal_range(lineNo);
            for (auto it = range.first; it != range.second; ++it) {
                const GraphEdge& e = *it->second;
                const std::string now = d.new_name(e.to);
                if (e.kind == "mtllib" || e.kind == "map") {
                    if (relative_path(e.to, folder) == relative_path(now, fs::parent(newFile))) continue;
                    if (replace_model_name(line, at, folder, e, relative_path(now, fs::parent(newFile)), edits))
                        ++references;
                    else
                        d.mention(newFile, lineNo, line, "a model path written in a way that was not rewritten");
                } else if (now != e.to && e.kind == "voice") {
                    const std::size_t p = line.find(e.written);
                    if (p != std::string::npos) {
                        edits.push_back({at + p, at + p + e.written.size(), now});
                        ++references;
                    } else if (!found_by_convention(newFile, e.to, now)) {
                        d.mention(newFile, lineNo, line, "the recording of this line is found by its name");
                    }
                }
            }
            if (!calls.empty()) rewrite_call(newFile, line, at, lineNo, calls, edits, references);
            at = end + 1;
        }
    }

    // "scripts/give.js" -> "give": the name `call` finds it by.
    static std::string script_name(const std::string& path) {
        const std::string n = path.substr(8);  // after "scripts/"
        return n.substr(0, n.size() - fs::extension(n).size());
    }

    // `call name(arguments)`: the name follows the script, when the new one is still a name `call` can write.
    void rewrite_call(const std::string& file, const std::string& line, std::size_t offset, int lineNo,
                      const std::map<std::string, std::string>& calls, std::vector<Edit>& edits,
                      std::size_t& references) {
        std::size_t p = line.find_first_not_of(" \t");
        if (p == std::string::npos || line.compare(p, 4, "call") != 0) return;
        p = line.find_first_not_of(" \t", p + 4);
        if (p == std::string::npos) return;
        std::size_t q = p;
        while (q < line.size() && tooling_detail::js_ident_char(line[q])) ++q;
        if (q == p || q >= line.size() || line[q] != '(') return;
        const auto it = calls.find(line.substr(p, q - p));
        if (it == calls.end()) return;
        const std::string& now = it->second;
        const std::string newName = starts_with(now, "scripts/") ? script_name(now) : std::string();
        const bool identifier =
            !newName.empty() && std::all_of(newName.begin(), newName.end(), tooling_detail::js_ident_char);
        if (identifier) {
            edits.push_back({offset + p, offset + q, newName});
            ++references;
        } else {
            d.mention(file, lineNo, line, "`call` finds scripts/<name>.js by its name");
        }
    }

    static bool found_by_convention(const std::string& dialogue, const std::string& was, const std::string& now) {
        const std::string stem =
            name_of(dialogue).substr(0, name_of(dialogue).size() - std::string_view(kDialogueSuffix).size());
        const std::vector<std::string> parts = split(now, '/');
        return parts.size() == 5 && parts[0] == "assets" && parts[1] == "voice" &&
               dialogue_file_key(parts[3]) == dialogue_file_key(stem) && name_of(was) == parts[4];
    }

    static bool replace_model_name(const std::string& line, std::size_t offset, const std::string& folder,
                                   const GraphEdge& e, const std::string& value, std::vector<Edit>& edits) {
        for (std::size_t p = 1; p < line.size(); ++p) {
            if (line[p - 1] != ' ' && line[p - 1] != '\t') continue;
            if (line[p] == ' ' || line[p] == '\t') continue;
            // The rest of the line is one name; else each word is one.
            for (std::size_t end : {line.size(), std::min(line.find_first_of(" \t", p), line.size())}) {
                std::string name = line.substr(p, end - p);
                std::replace(name.begin(), name.end(), '\\', '/');
                for (const std::string& base : {folder, fs::parent(folder)}) {
                    const auto n = fs::normalize_checked(joined(base, name));
                    if (!n || to_lower(*n) != to_lower(e.written)) continue;
                    edits.push_back({offset + p, offset + end, value});
                    return true;
                }
            }
        }
        return false;
    }

    void rewrites() {
        for (const auto& [file, edges] : edgesFrom) {
            cancelled();
            const std::string newFile = d.new_name(file);
            bool wanted = false;
            for (const GraphEdge* e : edges)
                wanted = wanted || !d.moved_to(e->to).empty() || fs::parent(newFile) != fs::parent(file);
            if (!wanted) continue;
            auto text = d.read(file);
            if (!text) refuse("io_error", "Cannot read '" + file + "', which names what moves.", "Check the file.");
            const std::string lower = to_lower(file);
            std::vector<Edit> edits;
            std::size_t references = 0;
            if (ends_with(lower, ".json") || ends_with(lower, ".gltf"))
                rewrite_json(file, *text, edges, edits, references);
            else if (ends_with(lower, ".obj") || ends_with(lower, ".mtl") || ends_with(lower, kDialogueSuffix))
                rewrite_lines(file, *text, edges, edits, references);
            else
                rewrite_script(file, *text, edges, edits, references);
            if (edits.empty()) continue;
            Rewrite w;
            w.oldPath = file;
            w.newPath = newFile;
            w.after = spliced(*text, edits, w.replaced);
            if (w.after == *text) continue;
            w.references = references;
            w.before = std::move(*text);
            d.rewrites.push_back(std::move(w));
        }
    }

    // ---- what is left for a person ---------------------------------------------------------------------------------

    struct Needle {
        std::string text;
        bool endsName = false;    // the next character must not continue a file name
        bool startsName = false;  // the previous one must not be part of a name
    };

    std::vector<Needle> needles() {
        std::vector<Needle> out;
        std::map<std::string, int> names;
        for (const std::string& f : graph.files) ++names[to_lower(name_of(f))];
        for (const Rename& r : d.renames) {
            if (out.size() >= kMaxNeedles) break;
            ++d.searched;
            if (r.folder) {
                out.push_back({r.from + "/", false, true});
                for (const char q : {'"', '\'', '`'}) out.push_back({q + r.from + q, false, false});
                continue;
            }
            out.push_back({r.from, true, true});
            const std::string ext = fs::extension(r.from);
            const std::string bare = r.from.substr(0, r.from.size() - ext.size());
            if (!ext.empty() && bare.find('/') != std::string::npos) out.push_back({bare, true, true});
            const std::string name = name_of(r.from);
            if (name != r.from && names[to_lower(name)] == 1) out.push_back({name, true, true});
            const std::string stem = name.substr(0, name.size() - ext.size());
            if (name_of(r.to) != name &&
                (ends_with(to_lower(r.from), kDialogueSuffix) || ends_with(to_lower(r.from), kTableSuffix))) {
                const std::string id = ext == ".json" ? stem.substr(0, stem.size() - 6) : stem;  // ".table"
                for (const char q : {'"', '\'', '`'}) out.push_back({q + id + q, false, false});
            }
        }
        return out;
    }

    void mentions() {
        const std::vector<Needle> all = needles();
        std::map<std::string, const Rewrite*> rewritten;
        for (const Rewrite& w : d.rewrites) rewritten.emplace(w.oldPath, &w);
        std::size_t scanned = 0;
        for (const std::string& file : graph.files) {
            const std::string lower = to_lower(file);
            const std::string ext = fs::extension(lower);
            bool textual = false;
            for (const char* e : {".js", ".ts", ".json", ".dialogue", ".glsl", ".md", ".txt", ".csv", ".yaml", ".yml",
                                  ".svg", ".gltf", ".obj", ".mtl", ".html", ".css"})
                textual = textual || ext == e;
            if (!textual || file == kFeedbackFileName) continue;
            if ((++scanned & 255) == 0) cancelled();
            const auto w = rewritten.find(file);
            if (w != rewritten.end() && w->second->restored) continue;  // the bytes it had before
            std::string text;
            if (w != rewritten.end()) {
                text = w->second->after;
                for (const auto& [a, b] : w->second->replaced)
                    std::fill(text.begin() + std::ptrdiff_t(a), text.begin() + std::ptrdiff_t(b), '\x01');
            } else {
                std::error_code ec;
                const auto size = stdfs::file_size(disk.os(file), ec);
                if (ec) continue;
                if (size > kMaxMentionBytes) continue;
                auto read = d.read(file);
                if (!read) continue;
                text = std::move(*read);
            }
            std::set<std::size_t> found;  // offsets
            for (const Needle& n : all) {
                for (std::size_t p = text.find(n.text); p != std::string::npos; p = text.find(n.text, p + 1)) {
                    const std::size_t end = p + n.text.size();
                    if (n.endsName && end < text.size() &&
                        (tooling_detail::js_ident_char(text[end]) || text[end] == '-' ||
                         (text[end] == '.' && end + 1 < text.size() && tooling_detail::js_ident_char(text[end + 1]))))
                        continue;
                    if (n.startsName && p > 0 &&
                        (tooling_detail::js_ident_char(text[p - 1]) || text[p - 1] == '-' || text[p - 1] == '.'))
                        continue;
                    found.insert(p);
                    if (found.size() > kMaxListedMentions) break;
                }
            }
            if (found.empty()) continue;
            const bool script = ext == ".js" || ext == ".ts";
            tooling_detail::Masked m;
            if (script) m = tooling_detail::mask_source(text);
            std::size_t lineStart = 0;
            int line = 1, last = 0;
            for (const std::size_t p : found) {
                for (std::size_t nl = text.find('\n', lineStart); nl != std::string::npos && nl < p;
                     nl = text.find('\n', lineStart)) {
                    ++line;
                    lineStart = nl + 1;
                }
                if (line == last) continue;
                last = line;
                std::size_t end = text.find('\n', lineStart);
                if (end == std::string::npos) end = text.size();
                const std::string& shown = w != rewritten.end() ? w->second->after : text;
                std::string content(trim(shown.substr(lineStart, end - lineStart)));
                const bool comment = script && p < m.code.size() && m.code[p] == ' ' && text[p] != ' ';
                d.mention(d.new_name(file), line, std::move(content),
                          comment  ? "comment"
                          : script ? "built in code"
                                   : "text");
            }
        }
        for (const std::string& s : graph.skipped) {
            const std::size_t cut = s.rfind(" (");
            d.mention(d.new_name(s.substr(0, cut)), 0, "", "too big to read: look in it yourself");
        }
    }

    // ---- planning ----------------------------------------------------------------------------------------------------

    // The newest move this process made that `asked` reverses, when there is one.
    std::shared_ptr<const JournalEntry> reversed(const std::vector<Pair>& asked) const {
        const std::lock_guard<std::mutex> lock(journal_mutex());
        for (auto it = journal().rbegin(); it != journal().rend(); ++it) {
            const JournalEntry& e = **it;
            if (e.project != d.project || e.requested.size() != asked.size()) continue;
            std::set<std::pair<std::string, std::string>> reverse;
            for (const auto& [from, to] : e.requested) reverse.emplace(to, from);
            bool same = true;
            for (const Pair& p : asked) same = same && reverse.count({p.from, p.to}) > 0;
            if (same) return *it;
        }
        return nullptr;
    }

    // What went along then comes back, also where the plan from the disk would not take it (a file that shares its name
    // has appeared beside it since).
    void journal_sidecars(const JournalEntry& entry, std::vector<Rename>& out) {
        for (const Rename& r : entry.renames) {
            if (!r.sidecar || moving(out, r.to) || !(r.folder ? disk.folder(r.to) : disk.file(r.to))) continue;
            if (destination_free(r.from, r.to)) out.push_back({r.to, r.from, r.folder, true});
        }
    }

    // A file that is as that move left it gets the very bytes it had. One saved since keeps the plan's rewrite, which
    // only touches the references.
    void journal_bytes(const JournalEntry& entry) {
        for (const JournalEntry::File& f : entry.files) {
            if (d.new_name(f.newPath) != f.oldPath) continue;
            auto now = d.read(f.newPath);
            if (!now || sha256_hex(now->data(), now->size()) != f.afterHash) continue;
            auto w = std::find_if(d.rewrites.begin(), d.rewrites.end(),
                                  [&](const Rewrite& r) { return r.oldPath == f.newPath; });
            if (w == d.rewrites.end()) {
                d.rewrites.push_back({f.newPath, f.oldPath, {}, {}, {}, 1, false});
                w = d.rewrites.end() - 1;
            }
            w->before = std::move(*now);
            w->after = f.before;
            w->replaced.clear();
            w->restored = true;
        }
    }

    // One set of every place a file or a folder goes to, ignoring case: two that would land on one are refused.
    void collisions() {
        std::map<std::u32string, std::string> taken;  // destination -> what goes there
        auto claim = [&](const std::string& to, const std::string& from) {
            const auto [it, added] = taken.emplace(fs::ignore_case_key(to), from);
            if (!added)
                refuse("already_exists", "/to: '" + it->second + "' and '" + from + "' would both become '" + to + "'.",
                       "Move them into different folders, or rename one of them first.");
        };
        for (const Rename& r : d.renames) {
            claim(r.to, r.from);
            if (!r.folder) continue;
            for (auto it = files.lower_bound(r.from + "/"); it != files.end() && under(*it, r.from); ++it)
                claim(r.to + it->substr(r.from.size()), *it);
        }
        // Anything else that goes inside the new place of a folder would be merged with it.
        for (const Rename& folder : d.renames) {
            if (!folder.folder) continue;
            const std::u32string inside = fs::ignore_case_key(folder.to + "/");
            for (const Rename& r : d.renames)
                if (&r != &folder && fs::ignore_case_key(r.to).starts_with(inside))
                    refuse("already_exists",
                           "/to: '" + r.from + "' would go into '" + r.to + "', where the folder '" + folder.from +
                               "' moves.",
                           "Move them in two steps.");
        }
    }

    // What the open scene's strings are compared with: the same references the files on disk are rewritten by.
    void literals() {
        auto moves = [&](const std::string& written, const std::string& file) {
            if (std::string to = d.moved_to(file); !to.empty()) d.literals.emplace(written, std::move(to));
        };
        for (const Rename& r : d.renames) {
            if (!r.folder) {
                moves(r.from, r.from);
                continue;
            }
            for (auto it = files.lower_bound(r.from + "/"); it != files.end() && under(*it, r.from); ++it)
                moves(*it, *it);
        }
        for (const GraphEdge& e : graph.edges)  // written with another case
            if (e.exists && e.caseOnly && e.kind != "localization" && ends_with(to_lower(e.from), ".json"))
                moves(e.written, e.to);
    }

    void build(const Json& args) {
        read_project();
        std::vector<Pair> asked = pairs(args);
        // What is already where it was asked to go stays; a call with nothing else to do says so.
        std::vector<Pair> moves;
        for (Pair& p : asked)
            if (p.from != p.to) moves.push_back(std::move(p));
        if (moves.empty())
            refuse("invalid_argument", "/to: everything is already there.", "Give a new name or another folder.");
        for (const Pair& p : moves) d.requested.emplace_back(p.from, p.to);
        const std::shared_ptr<const JournalEntry> earlier = reversed(moves);
        for (const Pair& p : moves) {
            check_source(p, earlier != nullptr);
            check_destination(p, "/to");
            check_locale(p.from);
            for (const Pair& other : moves)
                if (other.folder && (p.to == other.from || under(p.to, other.from)))
                    refuse("invalid_argument", "/to: '" + p.to + "' is inside '" + other.from + "', which moves.",
                           "Move them in two steps.");
            d.renames.push_back({p.from, p.to, p.folder, false});
        }
        if (earlier) journal_sidecars(*earlier, d.renames);
        sidecars(d.renames);
        model_files(d.renames);
        voices(d.renames);
        d.index();
        collisions();
        for (const Rename& r : d.renames) {
            if (!r.folder) continue;
            std::size_t n = 0;
            for (auto it = files.lower_bound(r.from + "/"); it != files.end() && under(*it, r.from); ++it) ++n;
            d.folderFiles[r.from] = n;
        }
        rewrites();
        if (earlier) journal_bytes(*earlier);
        mentions();
        literals();
    }

    // ---- writing -----------------------------------------------------------------------------------------------------

    static void commit(AssetMove::Data& d, const AssetMoveFault& fault) {
        const std::lock_guard<std::mutex> lock(tooling_detail::file_change_mutex());
        Disk disk{d.root, {}};
        auto changed = [](const std::string& path) {
            refuse("conflict", "'" + path + "' changed while the move was being prepared; nothing was moved.",
                   "Run assets.move again.");
        };
        for (const Rewrite& w : d.rewrites) {
            const auto now = d.read(w.oldPath);
            if (!now || *now != w.before) changed(w.oldPath);
        }
        std::set<std::string> busy;
        for (const Rename& r : d.renames) {
            if (r.folder ? !disk.folder(r.from) : !disk.file(r.from)) changed(r.from);
            std::error_code ec;
            if (stdfs::exists(disk.os(r.to), ec) && !stdfs::equivalent(disk.os(r.from), disk.os(r.to), ec))
                changed(r.to);
            const stdfs::path held = r.folder ? fs::find_file_in_use(disk.os(r.from), {}, kMaxGraphFiles)
                                              : (fs::file_in_use(disk.os(r.from)) ? disk.os(r.from) : stdfs::path());
            if (!held.empty())
                refuse("file_in_use",
                       "'" + fs::path_to_utf8(held.filename()) + "' in '" + r.from +
                           "' is open in another program; nothing was moved.",
                       "Close it there and run assets.move again.");
        }
        for (const Rewrite& w : d.rewrites)
            if (fs::file_in_use(disk.os(w.oldPath)))
                refuse("file_in_use", "'" + w.oldPath + "' is open in another program; nothing was moved.",
                       "Close it there and run assets.move again.");

        struct Done {
            std::string from, to;
        };
        std::vector<Done> renamed;
        std::vector<std::string> created;  // folders made for destinations
        std::vector<const Rewrite*> replaced;
        std::vector<std::pair<std::string, const Rewrite*>> temps;  // where each temporary file is now
        static std::atomic<unsigned> counter{0};
        std::string failure;

        auto fails = [&](std::string_view step, const std::string& path) {
            if (!fault || !fault(step, path)) return false;
            failure = "writing '" + path + "' failed (" + std::string(step) + ")";
            return true;
        };
        // Looked at again right before each replacement, which would overwrite.
        auto taken = [&](const std::string& to) {
            std::error_code ec;
            if (!stdfs::exists(stdfs::symlink_status(disk.os(to), ec))) return false;
            failure = "'" + to + "' appeared while the files were being moved";
            return true;
        };
        auto rename = [&](const std::string& from, const std::string& to) {
            std::error_code ec;
            fs::replace_file(disk.os(from), disk.os(to), ec);
            if (ec) {
                failure = "moving '" + from + "' to '" + to + "' failed: " + ec.message();
                return false;
            }
            fs::note_write(disk.os(from));
            renamed.push_back({from, to});
            return true;
        };
        const unsigned batch = ++counter;
        auto run = [&] {
            // New contents first, each beside the file it replaces.
            std::size_t n = 0;
            for (const Rewrite& w : d.rewrites) {
                const std::string temp = w.oldPath + ".fa-tmp" + std::to_string(batch) + "_" + std::to_string(++n);
                if (fails("write", w.oldPath)) return false;
                auto ok = fs::write_bytes(d.full(temp), w.after.data(), w.after.size());
                if (!ok) {
                    failure = ok.error().message;
                    return false;
                }
                temps.emplace_back(temp, &w);
            }
            for (const Rename& r : d.renames) {
                if (fails("rename", r.from)) return false;
                std::string parent;
                for (const std::string& part : split(fs::parent(r.to), '/')) {
                    if (part.empty()) continue;
                    parent = joined(parent, part);
                    std::error_code ec;
                    if (stdfs::create_directory(disk.os(parent), ec)) created.push_back(parent);
                    if (ec) {
                        failure = "making the folder '" + parent + "' failed: " + ec.message();
                        return false;
                    }
                }
                if (fs::same_name_ignoring_case(r.from, r.to)) {  // only the case changes: through another name
                    const std::string via = r.from + ".fa-tmp" + std::to_string(batch) + "_0";
                    if (!rename(r.from, via) || taken(r.to) || !rename(via, r.to)) return false;
                } else if (taken(r.to) || !rename(r.from, r.to)) {
                    return false;
                }
                // A temporary inside a folder that just moved went with it.
                if (r.folder)
                    for (auto& [temp, w] : temps)
                        if (under(temp, r.from)) temp = r.to + temp.substr(r.from.size());
            }
            for (auto& [temp, w] : temps) {
                if (fails("replace", w->newPath)) return false;
                if (const auto now = d.read(w->newPath); !now || *now != w->before) {
                    failure = "'" + w->newPath + "' was saved while the files were being moved";
                    return false;
                }
                std::error_code ec;
                fs::replace_file(disk.os(temp), disk.os(w->newPath), ec);
                if (ec) {
                    failure = "writing '" + w->newPath + "' failed: " + ec.message();
                    return false;
                }
                replaced.push_back(w);
                temp.clear();
            }
            return true;
        };
        if (run()) {
            d.committed = true;
            return;
        }

        // Put everything back.
        std::vector<std::string> stuck;
        for (const Rewrite* w : replaced)
            if (!fs::write_bytes(d.full(w->newPath), w->before.data(), w->before.size()))
                stuck.push_back(w->newPath + " (still has the new paths)");
        for (auto it = renamed.rbegin(); it != renamed.rend(); ++it) {
            std::error_code ec;
            if (stdfs::exists(stdfs::symlink_status(disk.os(it->from), ec))) {  // something new has that name
                stuck.push_back(it->to + " (was " + it->from + ", which exists again)");
                continue;
            }
            fs::replace_file(disk.os(it->to), disk.os(it->from), ec);
            if (ec) stuck.push_back(it->to + " (was " + it->from + ")");
            for (auto& [temp, w] : temps)
                if (temp == it->to)
                    temp = it->from;
                else if (under(temp, it->to))
                    temp = it->from + temp.substr(it->to.size());
        }
        for (const auto& [temp, w] : temps) {
            std::error_code ec;
            if (!temp.empty()) fs::remove_file(disk.os(temp), ec);
        }
        for (auto it = created.rbegin(); it != created.rend(); ++it) {
            std::error_code ec;
            stdfs::remove(disk.os(*it), ec);  // only an empty one goes
        }
        if (stuck.empty())
            refuse("io_error", "The move failed and everything was put back as it was: " + failure + ".",
                   "Close what holds the file, check the disk and the permissions, and run assets.move again.");
        std::string list;
        for (const std::string& s : stuck) list += (list.empty() ? "" : "; ") + s;
        refuse("io_error", "The move failed (" + failure + ") and these could not be put back: " + list + ".",
               "Restore them from version control or by hand.");
    }

    static void remember(const AssetMove::Data& d) {
        auto e = std::make_shared<JournalEntry>();
        e->project = d.project;
        e->requested = d.requested;
        e->renames = d.renames;
        for (const Rewrite& w : d.rewrites) {
            e->files.push_back({w.oldPath, w.newPath, w.before, sha256_hex(w.after.data(), w.after.size())});
            e->bytes += w.before.size();
        }
        if (e->bytes > kMaxJournalBytes) return;  // the reverse move still works, by rewriting the references again
        const std::lock_guard<std::mutex> lock(journal_mutex());
        journal().push_back(std::move(e));
        std::size_t bytes = 0;
        for (const auto& entry : journal()) bytes += entry->bytes;
        while (journal().size() > kMaxJournalEntries || bytes > kMaxJournalBytes) {
            bytes -= journal().front()->bytes;
            journal().pop_front();
        }
    }
};

// ---- AssetMove -------------------------------------------------------------------------------------------------------

AssetMove AssetMove::plan(const std::string& projectDir, const Json& args, const std::atomic<bool>* cancel) {
    AssetMove move;
    move.d_ = std::make_shared<Data>();
    Data& d = *move.d_;
    d.project = projectDir;
    d.root = fs::path_from_utf8(projectDir);
    d.dryRun = tooling_detail::arg_bool(args, "dryRun", false);
    AssetMoveBuilder b{d, cancel, {d.root, {}}, {}, {}, {}, {}, {}};
    b.build(args);
    return move;
}

void AssetMove::commit(const AssetMoveFault& fault) {
    AssetMoveBuilder::commit(*d_, fault);
    AssetMoveBuilder::remember(*d_);
}

bool AssetMove::dry_run() const { return d_->dryRun; }

std::string AssetMove::moved_to(const std::string& path) const { return d_->moved_to(path); }

const std::string* AssetMove::followed(const std::string& written) const {
    const auto it = d_->literals.find(written);
    return it == d_->literals.end() ? nullptr : &it->second;
}

const std::vector<std::pair<std::string, std::string>>& AssetMove::renames() const { return d_->pairs; }

std::vector<std::pair<std::string, std::string>> AssetMove::rewrites() const {
    std::vector<std::pair<std::string, std::string>> out;
    for (const Rewrite& w : d_->rewrites) out.emplace_back(w.oldPath, w.newPath);
    return out;
}

std::size_t AssetMove::other_files_rewritten() const {
    std::size_t n = 0;
    for (const Rewrite& w : d_->rewrites)
        if (w.oldPath == w.newPath) ++n;
    return n;
}

Json AssetMove::result() const {
    const Data& d = *d_;
    Json moved = Json::array();
    for (const Rename& r : d.renames) {
        Json m = Json::object({{"from", r.from}, {"to", r.to}});
        if (r.folder) {
            m["folder"] = true;
            const auto n = d.folderFiles.find(r.from);
            m["files"] = n == d.folderFiles.end() ? 0 : n->second;
        }
        if (r.sidecar) m["sidecar"] = true;
        moved.push_back(std::move(m));
    }
    Json rewritten = Json::array();
    Json scripts = Json::array();
    std::size_t references = 0;
    for (const Rewrite& w : d.rewrites) {
        references += w.references;
        if (rewritten.size() < kMaxListedRewrites)
            rewritten.push_back({{"path", w.newPath}, {"references", w.references}});
        const std::string ext = fs::extension(to_lower(w.newPath));
        if ((ext == ".js" || ext == ".ts") && scripts.size() < kMaxListedRewrites) scripts.push_back(w.newPath);
    }
    Json mentions = Json::array();
    for (const Mention& m : d.mentions)
        mentions.push_back({{"file", m.file}, {"line", m.line}, {"text", m.text}, {"why", m.why}});
    Json out = {{"dryRun", !d.committed},
                {"moved", std::move(moved)},
                {"rewritten", std::move(rewritten)},
                {"filesRewritten", d.rewrites.size()},
                {"references", references},
                {"scripts", std::move(scripts)},
                {"notRewritten", std::move(mentions)},
                {"notRewrittenTotal", d.mentionTotal}};
    if (d.searched < d.renames.size())
        out["note"] = "Mentions were only looked for for the first " + std::to_string(d.searched) + " of " +
                      std::to_string(d.renames.size()) +
                      " renamed paths: search the project for the others (fs.search).";
    if (!d.committed) return out;
    Json touched = Json::array();
    for (const Rename& r : d.renames) {
        if (touched.size() + 2 > kMaxListedFiles) break;
        touched.push_back(r.from);
        touched.push_back(r.to);
    }
    for (const Rewrite& w : d.rewrites) {
        if (touched.size() >= kMaxListedFiles) break;
        if (w.oldPath == w.newPath) touched.push_back(w.newPath);
    }
    out["files"] = std::move(touched);
    Json from = Json::array(), to = Json::array();
    for (const auto& [a, b] : d.requested) {
        from.push_back(b);
        to.push_back(a);
    }
    out["undo"] = {{"command", "assets.move"}, {"args", {{"from", std::move(from)}, {"to", std::move(to)}}}};
    return out;
}

// ---- the command -----------------------------------------------------------------------------------------------------

Json run_asset_move(const std::string& projectDir, const Json& args, const AssetMoveHooks& hooks) {
    AssetMove move = AssetMove::plan(projectDir, args, command_cancel_flag());
    if (hooks.check) hooks.check(move);
    if (move.dry_run()) return move.result();
    move.commit(hooks.fault);
    if (hooks.applied) hooks.applied(move);
    return move.result();
}

void register_asset_move_command(CommandRegistry& registry, const std::string& projectDir, AssetMoveHooks hooks) {
    const Json paths = {{"type", Json::array({"string", "array"})}, {"items", {{"type", "string"}}}};
    Json from = paths;
    from["description"] = "What moves: a project file or folder, or a list of them.";
    from["x-fa-path"] = "write";
    Json to = paths;
    to["description"] =
        "The new path; or a folder that exists, to move into it (\"\" is the project root). A list gives one new path "
        "for each entry of `from`.";
    to["x-fa-path"] = "write";
    registry.add(
        {.name = "assets.move",
         .summary = "Rename or move files and folders, rewriting every reference to them",
         .description =
             "Moves files or folders with their sidecar files and rewrites what names them: scenes, prefabs, data "
             "documents, factoria.json, path literals and imports in scripts, models, dialogues. All or nothing. "
             "`dryRun: true` answers the same and writes nothing. `notRewritten` lists the mentions it could not "
             "rewrite (a path built in code, a comment) with file and line: check them. Never use fs.write/fs.delete "
             "to rename.",
         .inputSchema =
             {{"type", "object"},
              {"properties",
               {{"from", std::move(from)},
                {"to", std::move(to)},
                {"dryRun",
                 {{"type", "boolean"}, {"description", "Only answer what would happen."}, {"default", false}}}}},
              {"required", Json::array({"from", "to"})},
              {"additionalProperties", false}},
         .category = "assets"},
        [projectDir, hooks = std::move(hooks)](const Json& args) { return run_asset_move(projectDir, args, hooks); });
    declare_command_capabilities(registry, {{"assets.move", capability_sets::writes_project()}});
}

// ---- a running engine ------------------------------------------------------------------------------------------------

void check_engine_for_move(Engine& engine) {
    if (engine.play_world())
        refuse("invalid_state", "A Play session is running: its world is a copy that Stop throws away.",
               "Stop the game first, then move the files.");
}

struct AssetMoveFollow::State {
    Engine& engine;
    AssetMove move;
    std::vector<const TypeInfo*>
        types;                     // the components with a field that can hold a path, then EntityInfo (its prefab)
    std::vector<Entity> entities;  // of types[type]
    std::size_t type = 0, at = 0;
    bool listed = false, done = false;
};

AssetMoveFollow::AssetMoveFollow(Engine& engine, const AssetMove& move) : s_(new State{engine, move, {}, {}}) {
    for (const TypeInfo* type : TypeRegistry::global().all())
        if (std::any_of(type->fields.begin(), type->fields.end(),
                        [&](const FieldInfo& f) { return holds_path(type->name, f); }))
            s_->types.push_back(type);
    s_->types.push_back(TypeRegistry::global().of<EntityInfo>());
    // First: the watch of the files follows before the next frame looks at them.
    std::vector<std::string> rewritten;
    for (const auto& [before, after] : move.rewrites()) rewritten.push_back(after);
    engine.files_moved([&](const std::string& path) { return move.moved_to(path); }, rewritten);
}

AssetMoveFollow::~AssetMoveFollow() = default;

bool AssetMoveFollow::step(double budgetMs) {
    State& s = *s_;
    if (s.done) return true;
    // Editor work, not the simulation: a wall clock decides how much of it one frame does.
    const auto start = std::chrono::steady_clock::now();
    const auto spent = [&] {
        return budgetMs > 0 &&
               std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - start).count() >= budgetMs;
    };
    World& world = s.engine.world();
    std::size_t visited = 0;
    for (; s.type < s.types.size(); ++s.type, s.listed = false) {
        const TypeInfo& type = *s.types[s.type];
        const bool prefab = s.type + 1 == s.types.size();
        if (!s.listed) {
            if (spent()) return false;
            s.entities = world.entities_with(&type);
            s.at = 0;
            s.listed = true;
        }
        while (s.at < s.entities.size()) {
            if ((++visited & 31) == 0 && spent()) return false;
            const Entity e = s.entities[s.at++];
            if (prefab) {
                const EntityInfo* info = std::as_const(world).get<EntityInfo>(e);
                if (!info || info->prefab.empty()) continue;
                if (const std::string* to = s.move.followed(info->prefab)) world.get<EntityInfo>(e)->prefab = *to;
                continue;
            }
            const void* component = std::as_const(world).get(e, type);
            if (!component) continue;
            const Json patch = moved_fields(type, component, s.move);
            if (patch.empty()) continue;
            if (auto ok = patch_component(world, e, type, patch, PatchSource::File); !ok)
                FA_WARN("assets", "assets.move: {}: {}", type.name, ok.error().message);
        }
    }
    if (const TypeInfo* settings = TypeRegistry::global().of<SceneSettings>()) {
        const Json patch = moved_fields(*settings, &world.settings(), s.move);
        if (!patch.empty())
            if (auto ok = patch_settings(world, patch); !ok)
                FA_WARN("assets", "assets.move: scene settings: {}", ok.error().message);
    }
    s.done = true;
    return true;
}

void apply_asset_move(Engine& engine, const AssetMove& move) {
    AssetMoveFollow follow(engine, move);
    follow.step(0);
}

}  // namespace fa
