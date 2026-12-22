// The storage of review sheets (fa/tooling/review.h): sheet folders under .factoria/review/, their manifests, and review.pick's
// moves of dropped candidates. Every write of shared state happens under the repo's cross-process lock.
#include "fa/tooling/review.h"

#include <algorithm>
#include <cctype>
#include <cmath>
#include <cstdint>
#include <exception>
#include <filesystem>
#include <format>
#include <functional>
#include <set>
#include <system_error>

#include "fa/core/command.h"
#include "fa/core/date.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/tooling/feedback_share.h"
#include "fa/tooling/project_fs.h"
#include "util.h"

namespace fa {

namespace {

namespace stdfs = std::filesystem;

// Path conventions of the engine: `projectDir` and every string handed to fa::fs are NATIVE (the ANSI code page on Windows, whatever
// the caller got from argv, current_path().string() or the editor); only the text of JSON (relative paths in arguments and manifests) is
// UTF-8. utf8() is for messages and JSON values that show a path; native() is for fa::fs.
std::string utf8(const stdfs::path& p) {
    const std::u8string u = p.generic_u8string();
    return std::string(reinterpret_cast<const char*>(u.data()), u.size());
}

std::string native(const stdfs::path& p) { return p.string(); }

stdfs::path from_utf8(const std::string& s) {
    return stdfs::path(std::u8string(reinterpret_cast<const char8_t*>(s.data()), s.size()));
}

stdfs::path project_path(const std::string& projectDir, const std::string& rel) {
    return stdfs::path(projectDir) / from_utf8(rel);
}

// The form of a path to hand to std::filesystem calls: past MAX_PATH on Windows it takes the \\?\ prefix (fs::os_path).
stdfs::path os(const stdfs::path& p) { return fs::os_path(p); }

// A manifest is a file anyone can edit: any key may hold any type. These read what is there, or the default; they never throw
// (nlohmann's value() throws type_error on a key of the wrong type).
std::string str_of(const Json& j, const char* key, std::string def = {}) {
    if (!j.is_object()) return def;
    const auto it = j.find(key);
    return it != j.end() && it->is_string() ? it->get<std::string>() : def;
}

bool bool_of(const Json& j, const char* key, bool def) {
    if (!j.is_object()) return def;
    const auto it = j.find(key);
    return it != j.end() && it->is_boolean() ? it->get<bool>() : def;
}

// True and `out` set when `key` holds a whole number that fits an int.
bool whole_of(const Json& j, const char* key, int& out) {
    if (!j.is_object()) return false;
    const auto it = j.find(key);
    if (it == j.end() || !it->is_number_integer()) return false;
    if (it->is_number_unsigned()) {
        const std::uint64_t u = it->get<std::uint64_t>();
        if (u > 2147483647u) return false;
        out = int(u);
        return true;
    }
    const std::int64_t v = it->get<std::int64_t>();
    if (v < -2147483647 - 1 || v > 2147483647) return false;
    out = int(v);
    return true;
}

int int_of(const Json& j, const char* key, int def) {
    int v = def;
    return whole_of(j, key, v) ? v : def;
}

ReviewOutcome failure(std::string code, std::string message, std::string hint = {}) {
    ReviewOutcome o;
    o.ok = false;
    o.code = std::move(code);
    o.message = std::move(message);
    o.hint = std::move(hint);
    return o;
}

ReviewOutcome success(Json value) {
    ReviewOutcome o;
    o.value = std::move(value);
    return o;
}

std::string sheet_name(long number) { return std::format("sheet-{:04d}", number); }

// "sheet-0012" -> 12; -1 when `name` is not a sheet id (sheet- and 1 to 9 digits).
long sheet_number(const std::string& name) {
    if (name.size() < 7 || name.size() > 15 || name.compare(0, 6, "sheet-") != 0) return -1;
    long value = 0;
    for (std::size_t i = 6; i < name.size(); ++i) {
        if (!std::isdigit(static_cast<unsigned char>(name[i]))) return -1;
        value = value * 10 + (name[i] - '0');
    }
    return value;
}

// The sheet folders, ascending by number. `finishedOnly`: only those with a manifest.json.
std::vector<std::pair<long, std::string>> sheet_ids(const std::string& projectDir, bool finishedOnly) {
    std::vector<std::pair<long, std::string>> out;
    std::error_code ec;
    const stdfs::path root = project_path(projectDir, kReviewDir);
    for (stdfs::directory_iterator it(os(root), ec), end; !ec && it != end; it.increment(ec)) {
        std::error_code e2;
        if (!it->is_directory(e2)) continue;
        const std::u8string u = it->path().filename().u8string();
        const std::string name(reinterpret_cast<const char*>(u.data()), u.size());
        const long number = sheet_number(name);
        if (number < 0) continue;
        if (finishedOnly && !stdfs::is_regular_file(os(it->path() / "manifest.json"), e2)) continue;
        out.emplace_back(number, name);
    }
    std::sort(out.begin(), out.end());
    return out;
}

// Takes the lock of the review folder, or says why not (nothing is changed then).
struct ReviewLock {
    ShareLock lock;
    explicit ReviewLock(const std::string& projectDir) : lock(share_env(), project_path(projectDir, kReviewDir)) {}
    bool held() const { return lock.held(); }
    ReviewOutcome busy() const {
        if (lock.unwritable())
            return failure("failed", "The review sheets of this project cannot be changed: " + lock.error(),
                           "Nothing was changed. Check that the project is not read-only and that you may write in " +
                               std::string(kReviewDir) + ".");
        return failure("busy",
                       "The review sheets of this project are being changed by another process: " + lock.error(),
                       "Nothing was changed. Try again in a few seconds.");
    }
};

// Resolves "latest", "3", "sheet-3" or "sheet-0003" to the folder name, or an error that lists the sheets there are.
ReviewOutcome resolve_sheet(const std::string& projectDir, const std::string& ref) {
    const auto all = sheet_ids(projectDir, true);
    const std::string lowered = to_lower(ref);
    if (lowered == "latest") {
        if (all.empty())
            return failure(
                "not_found", "There is no review sheet in this project yet.",
                "review.sheet makes one: {\"items\":[{\"image\":\"assets/a.png\"},{\"image\":\"assets/b.png\"}]}.");
        return success(Json(all.back().second));
    }
    long number = -1;
    if (!lowered.empty() &&
        std::all_of(lowered.begin(), lowered.end(), [](unsigned char c) { return std::isdigit(c); }) &&
        lowered.size() <= 9)
        number = std::stol(lowered);
    else
        number = sheet_number(lowered);
    if (number >= 0) {
        const std::string name = sheet_name(number);
        for (const auto& s : all)
            if (s.second == name) return success(Json(name));
        // A longer number written with leading zeros ("sheet-00003") names the same sheet.
        for (const auto& s : all)
            if (s.first == number) return success(Json(s.second));
    }
    std::vector<std::string> names;
    for (auto it = all.rbegin(); it != all.rend() && names.size() < 12; ++it) names.push_back(it->second);
    std::string hint = names.empty() ? "There is no sheet yet: review.sheet makes one." : did_you_mean(ref, names);
    if (!names.empty())
        hint +=
            " Sheets (newest first): " + join(names, ", ") + ". review.list shows them all; \"latest\" is the newest.";
    return failure("not_found", "'" + ref + "' is not a review sheet of this project.", hint);
}

ReviewOutcome read_manifest(const std::string& projectDir, const std::string& id) {
    const std::string rel = std::string(kReviewDir) + "/" + id + "/manifest.json";
    auto text = fs::read_text(native(project_path(projectDir, rel)));
    if (!text.ok()) return failure("not_found", "Cannot read " + rel + ": " + text.error().message, text.error().hint);
    auto parsed = parse_json(*text, rel);
    if (!parsed.ok())
        return failure("failed", rel + " is not valid JSON: " + parsed.error().message,
                       "Delete the sheet folder " + std::string(kReviewDir) + "/" + id + " or fix the file.");
    if (!parsed->is_object() || str_of(*parsed, "format", std::string()) != kReviewFormat)
        return failure("failed", rel + " is not a " + kReviewFormat + " manifest.",
                       "It was not written by review.sheet; leave it alone or delete the folder.");
    return success(std::move(*parsed));
}

ReviewOutcome write_text_file(const stdfs::path& file, const std::string& text) {
    auto r = fs::write_bytes(native(file), text.data(), text.size());
    if (!r.ok())
        return failure("failed", "Cannot write " + utf8(file) + ": " + r.error().message,
                       r.error().hint.empty() ? "Check that the disk has room and the folder is writable."
                                              : r.error().hint);
    return success(Json());
}

std::string who_name(const std::string& given) {
    if (!given.empty()) return given;
    switch (command_caller()) {
        case CommandCaller::Agent: return "agent";
        case CommandCaller::Mcp: return "mcp";
        default: return "user";
    }
}

// The project's main scene (project-relative), "" when unknown: a candidate must never be that file.
std::string main_scene_of(const std::string& projectDir) {
    auto project = load_json_file(native(project_path(projectDir, "factoria.json")));
    if (!project.ok() || !project->is_object()) return {};
    const auto it = project->find("mainScene");
    return it != project->end() && it->is_string() ? it->get<std::string>() : std::string();
}

bool in_vcs_folder(const std::string& key) {
    const std::string first = key.substr(0, key.find('/'));
    return first == ".git" || first == ".hg" || first == ".svn";
}

bool ends_with_text(const std::string& text, const char* tail) {
    const std::string t = tail;
    return text.size() >= t.size() && text.compare(text.size() - t.size(), t.size(), t) == 0;
}

bool starts_with_text(const std::string& text, const std::string& head) {
    return text.compare(0, head.size(), head) == 0;
}

// A path that is certainly not project-relative: "/x", "\\x", "C:..." or "~/x".
bool looks_absolute(const std::string& rel) {
    return !rel.empty() && (rel[0] == '/' || rel[0] == '\\' || rel[0] == '~' || (rel.size() > 1 && rel[1] == ':'));
}

// Seconds since 1970 of the engine's clock (overridable in tests through ShareEnv).
std::int64_t clock_now() { return share_env().clock(); }

// The key (review_path_key) of where `resolved` (the real path resolve_project_path found) lies in the project, "" when it cannot be
// told. Two names can reach one file through a link to a folder inside the project; this one is the file's own.
std::string canonical_key(const std::string& projectDir, const stdfs::path& resolved) {
    const auto root =
        resolve_project_path(projectDir, ".");  // the canonical project folder, in the same form as `resolved`
    if (!root.ok()) return {};
    const stdfs::path rel = resolved.lexically_relative(*root);
    if (rel.empty() || *rel.begin() == stdfs::path("..")) return {};
    return review_path_key(utf8(rel));
}

// canonical_key of a project-relative path given as JSON text; "" when it cannot be resolved.
std::string real_key_of(const std::string& projectDir, const std::string& rel) {
    auto norm = fs::normalize_checked(rel);
    if (!norm.ok() || norm->empty()) return {};
    auto resolved = resolve_project_path(projectDir, *norm);
    return resolved.ok() ? canonical_key(projectDir, *resolved) : std::string();
}

struct Move {
    int n = 0;
    std::string label, from, to;
    stdfs::path absFrom, absTo;
    bool done = false;
};

// Puts back the moves already made, newest first. Returns the files that could not be put back.
std::vector<std::string> roll_back(std::vector<Move>& moves) {
    std::vector<std::string> stuck;
    for (auto it = moves.rbegin(); it != moves.rend(); ++it) {
        if (!it->done) continue;
        std::error_code ec;
        fs::replace_file(os(it->absTo), os(it->absFrom), ec);
        if (ec)
            stuck.push_back(it->to + " (" + ec.message() + ")");
        else
            it->done = false;
    }
    return stuck;
}

}  // namespace

std::string review_drop_file_name(int number, const std::string& source) {
    std::string name = std::format("{:02d}_{}", number, fs::filename(source));
    constexpr std::size_t kMaxName = 255;
    if (name.size() <= kMaxName) return name;
    const std::size_t dot = name.rfind('.');
    const std::string ext =
        dot != std::string::npos && dot > 3 && name.size() - dot <= 16 ? name.substr(dot) : std::string();
    std::size_t keep = kMaxName - ext.size();
    while (keep > 0 && (static_cast<unsigned char>(name[keep]) & 0xC0) == 0x80)
        --keep;  // do not cut a multi-byte character
    return name.substr(0, keep) + ext;
}

ReviewOutcome review_reserve(const std::string& projectDir) {
    ReviewLock lock(projectDir);
    if (!lock.held()) return lock.busy();
    const auto all = sheet_ids(projectDir, false);
    const long next = all.empty() ? 1 : all.back().first + 1;
    const std::string id = sheet_name(next);
    std::error_code ec;
    stdfs::create_directories(os(project_path(projectDir, std::string(kReviewDir) + "/" + id + "/thumbs")), ec);
    if (ec)
        return failure("failed", "Cannot create " + std::string(kReviewDir) + "/" + id + ": " + ec.message(),
                       "Check that the project folder is writable and the disk has room.");
    return success(Json::object({{"id", id}, {"dir", std::string(kReviewDir) + "/" + id}}));
}

void review_abandon(const std::string& projectDir, const std::string& id) {
    if (sheet_number(id) < 0) return;
    const stdfs::path dir = project_path(projectDir, std::string(kReviewDir) + "/" + id);
    std::error_code ec;
    if (stdfs::exists(os(dir / "manifest.json"), ec)) return;
    fs::remove_tree(dir, ec);
}

ReviewOutcome review_commit(const std::string& projectDir, const std::string& id, Json manifest, const Image& sheet,
                            const std::vector<ReviewThumb>& thumbs) {
    if (sheet_number(id) < 0) return failure("invalid_argument", "'" + id + "' is not a sheet id.");
    const std::string dirRel = std::string(kReviewDir) + "/" + id;
    const stdfs::path dir = project_path(projectDir, dirRel);
    for (const ReviewThumb& t : thumbs) {
        const std::vector<std::uint8_t> png = encode_png(t.picture);
        auto r = fs::write_bytes(native(dir / std::format("thumbs/{:02d}.png", t.n)), png.data(), png.size());
        if (!r.ok())
            return failure("failed",
                           "Cannot write the thumbnail " + std::to_string(t.n) + " of " + id + ": " + r.error().message,
                           "Check that the disk has room.");
    }
    const std::vector<std::uint8_t> png = encode_png(sheet);
    auto picture = fs::write_bytes(native(dir / "sheet.png"), png.data(), png.size());
    if (!picture.ok())
        return failure("failed", "Cannot write the picture of " + id + ": " + picture.error().message,
                       "Check that the disk has room.");

    const std::int64_t now = share_env().clock();
    Json out = Json::object();
    out["format"] = kReviewFormat;
    out["id"] = id;
    out["createdAt"] = iso_utc_ms(now * 1000);
    out["createdUnix"] = now;
    out["engineVersion"] = share_env().version();
    for (auto it = manifest.begin(); it != manifest.end(); ++it) out[it.key()] = it.value();
    if (!out.contains("picked")) out["picked"] = nullptr;
    auto written = write_text_file(dir / "manifest.json", out.dump(2) + "\n");
    if (!written.ok) return written;
    return success(std::move(out));
}

ReviewOutcome review_load(const std::string& projectDir, const std::string& sheet) {
    ReviewOutcome id = resolve_sheet(projectDir, sheet);
    if (!id.ok) return id;
    return read_manifest(projectDir, id.value.get<std::string>());
}

ReviewOutcome review_list(const std::string& projectDir, int limit) {
    limit = std::clamp(limit, 1, kReviewListMax);
    const auto all = sheet_ids(projectDir, true);
    Json sheets = Json::array();
    Json unreadable = Json::array();
    for (auto it = all.rbegin(); it != all.rend() && int(sheets.size()) < limit; ++it) {
        ReviewOutcome m = read_manifest(projectDir, it->second);
        if (!m.ok) {
            unreadable.push_back(Json::object({{"id", it->second}, {"problem", m.message}}));
            continue;
        }
        const Json& j = m.value;
        Json picked = nullptr;
        std::string pickedLabel;
        const auto p = j.find("picked");
        if (p != j.end() && p->is_object()) {
            picked = int_of(*p, "n", 0);
            if (const auto pl = p->find("label"); pl != p->end() && pl->is_string())
                pickedLabel = pl->get<std::string>();
        }
        Json picture = nullptr;
        if (const auto pic = j.find("picture"); pic != j.end() && pic->is_object())
            picture = str_of(*pic, "path", std::string());
        const auto items = j.find("items");
        const auto meta = j.find("meta");
        sheets.push_back(Json::object({{"id", it->second},
                                       {"label", str_of(j, "label", std::string())},
                                       {"createdAt", str_of(j, "createdAt", std::string())},
                                       {"count", items != j.end() && items->is_array() ? int(items->size()) : 0},
                                       {"picked", picked},
                                       {"pickedLabel", pickedLabel},
                                       {"picture", picture},
                                       {"meta", meta != j.end() && meta->is_object() ? *meta : Json::object()},
                                       {"dir", std::string(kReviewDir) + "/" + it->second}}));
    }
    Json out = Json::object({{"total", int(all.size())}, {"sheets", sheets}});
    if (!unreadable.empty()) out["unreadable"] = unreadable;
    // Folders with no manifest: a sheet being made right now, or one whose process died (review_cleanup removes the old ones).
    Json orphans = Json::array();
    for (const auto& s : sheet_ids(projectDir, false))
        if (std::none_of(all.begin(), all.end(), [&](const auto& f) { return f.first == s.first; }))
            orphans.push_back(s.second);
    if (!orphans.empty()) out["orphans"] = orphans;
    return success(std::move(out));
}

std::string review_newest(const std::string& projectDir, const std::function<bool(const Json& meta)>& match) {
    const auto all = sheet_ids(projectDir, true);
    for (auto it = all.rbegin(); it != all.rend(); ++it) {
        ReviewOutcome m = read_manifest(projectDir, it->second);
        if (!m.ok) continue;
        const auto meta = m.value.find("meta");
        if (match(meta != m.value.end() && meta->is_object() ? *meta : Json::object())) return it->second;
    }
    return {};
}

std::string review_path_key(const std::string& rel) {
    std::string text = rel;
    std::replace(text.begin(), text.end(), '\\', '/');
    const std::string norm = fs::normalize(text);
    if (!norm.empty()) text = norm;
    std::string out;
    for (const std::string& part : split(text, '/')) {
        std::string p = part;
        const bool onlyDots = !p.empty() && p.find_first_not_of('.') == std::string::npos;
        if (!onlyDots)
            while (!p.empty() && (p.back() == '.' || p.back() == ' '))
                p.pop_back();  // Windows ignores a trailing dot or space
        if (p.empty()) continue;
        if (!out.empty()) out += '/';
        out += p;
    }
    return to_lower(out);
}

std::string review_candidate_problem(const std::string& projectDir, const std::string& type, const std::string& rel) {
    if (rel.empty()) return "it names no file";
    if (looks_absolute(rel)) return "'" + rel + "' is an absolute path, and only files inside the project can be moved";
    auto norm = fs::normalize_checked(rel);
    if (!norm.ok() || norm->empty()) return "'" + rel + "' is not a path inside the project";
    auto resolved = resolve_project_path(projectDir, *norm);
    if (!resolved.ok()) return resolved.error().message;
    const std::string key = review_path_key(*norm);
    const std::string realKey = canonical_key(projectDir, *resolved);
    if (type == "scene") {
        if (!ends_with_text(key, ".scene.json")) return "'" + *norm + "' is not a scene (.scene.json)";
    } else if (type == "prefab") {
        if (!ends_with_text(key, ".prefab.json")) return "'" + *norm + "' is not a prefab (.prefab.json)";
    } else if (type == "vfx") {
        if (!ends_with_text(key, ".vfx.json")) return "'" + *norm + "' is not an effect (.vfx.json)";
    } else if (type == "model") {
        if (!ends_with_text(key, ".model.json")) return "'" + *norm + "' is not a model document (.model.json)";
    } else if (type == "vector") {
        if (!ends_with_text(key, ".svg")) return "'" + *norm + "' is not an SVG";
    } else if (type == "image") {
        if (!ends_with_text(key, ".png") && !ends_with_text(key, ".jpg") && !ends_with_text(key, ".jpeg") &&
            !ends_with_text(key, ".bmp") && !ends_with_text(key, ".tga"))
            return "'" + *norm + "' is not a picture (.png, .jpg, .jpeg, .bmp, .tga)";
    } else {
        return "a '" + type + "' item has no file to move";
    }
    // Both the name that was given and the file it really is (a link to a folder inside the project must not dodge these rules).
    const std::string mainScene = main_scene_of(projectDir);
    std::string mainKey, mainRealKey;
    if (!mainScene.empty()) {
        mainKey = review_path_key(mainScene);
        if (auto mainResolved = resolve_project_path(projectDir, mainScene); mainResolved.ok())
            mainRealKey = canonical_key(projectDir, *mainResolved);
    }
    for (const std::string& k : {key, realKey}) {
        if (k.empty()) continue;
        if (k == "factoria.json" || k == "assets.json") return "'" + *norm + "' is a file of the project itself";
        if (k == ".factoria" || starts_with_text(k, ".factoria/"))
            return "'" + *norm + "' is inside .factoria/, where the tools keep their own files";
        if (in_vcs_folder(k)) return "'" + *norm + "' is inside a version-control folder";
        if (fs::is_ai_config_path(k))
            return "'" + *norm + "' is the configuration of an AI tool, which only the user edits";
        if (!mainKey.empty() && k == mainKey) return "'" + *norm + "' is the main scene of the project";
        if (!mainRealKey.empty() && k == mainRealKey) return "'" + *norm + "' is the main scene of the project";
    }
    return {};
}

std::string review_drop_dir_problem(const std::string& dropDir) {
    if (dropDir.empty() || looks_absolute(dropDir)) return "'" + dropDir + "' is not a folder inside the project";
    auto norm = fs::normalize_checked(dropDir);
    if (!norm.ok() || norm->empty()) return "'" + dropDir + "' is not a folder inside the project";
    const std::string key = review_path_key(*norm);
    if (!starts_with_text(key, ".factoria/") || key.size() <= 10)
        return "'" + *norm + "' is not a folder below .factoria/";
    if (key == ".factoria/tmp" || starts_with_text(key, ".factoria/tmp/"))
        return "'" + *norm + "' is the scratch folder, which commands empty";
    if (key == ".factoria/review") return "'" + *norm + "' is the folder of the sheets themselves";
    if (starts_with_text(key, ".factoria/review/") && key != std::string(kReviewDropDir) &&
        !starts_with_text(key, std::string(kReviewDropDir) + "/"))
        return "'" + *norm + "' is inside a sheet's folder; use " + kReviewDropDir +
               " or a folder outside .factoria/review/";
    return {};
}

ReviewOutcome review_pick(const std::string& projectDir, const std::string& sheet, long n,
                          const ReviewPickOptions& options) {
    ReviewLock lock(projectDir);
    if (!lock.held()) return lock.busy();
    // Resolved under the lock: "latest" cannot move between the lookup and the change.
    ReviewOutcome idOutcome = resolve_sheet(projectDir, sheet);
    if (!idOutcome.ok) return idOutcome;
    const std::string id = idOutcome.value.get<std::string>();
    ReviewOutcome loaded = read_manifest(projectDir, id);
    if (!loaded.ok) return loaded;
    Json manifest = std::move(loaded.value);

    if (const auto p = manifest.find("picked"); p != manifest.end() && p->is_object())
        return failure(
            "already_picked",
            std::format("{} was already answered: number {} was picked ({}).", id, int_of(*p, "n", 0),
                        str_of(*p, "at", std::string("earlier"))),
            "A choice is final. To choose again make a new sheet with review.sheet. Files that were dropped are listed "
            "in the manifest (picked.dropped: from, to); move one back by hand to bring it back.");
    if (!options.step.check && !options.step.apply) {
        if (const auto meta = manifest.find("meta");
            meta != manifest.end() && meta->is_object() &&
            str_of(*meta, "kind", std::string()) == kReviewAssetCandidatesKind) {
            const std::string slot = str_of(*meta, "slot", std::string());
            return failure(
                "invalid_argument",
                std::format("review.pick: {} holds the candidates assets.generate_image made for '{}', and only "
                            "assets.pick answers it (it also moves the chosen picture to '{}' with its provenance).",
                            id, slot, slot),
                std::format("Call assets.pick {{\"slot\": \"{}\", \"n\": {}}} with the number the person gave you. "
                            "Nothing was changed.",
                            slot, n));
        }
    }
    const auto itemsIt = manifest.find("items");
    if (itemsIt == manifest.end() || !itemsIt->is_array() || itemsIt->empty())
        return failure("failed", id + " has no items.", "Make a new sheet with review.sheet.");
    const Json& items = *itemsIt;
    if (n < 1 || n > long(items.size()))
        return failure(
            "invalid_argument",
            std::format("review.pick /n: {} is not on {}; its numbers go from 1 to {}.", n, id, items.size()),
            "Use the number printed on the thumbnail the person chose. Ask them if you do not have it: never choose "
            "for them.");
    const Json& chosen = items[std::size_t(n - 1)];
    if (!bool_of(chosen, "ok", true))
        return failure("invalid_argument",
                       std::format("review.pick /n: item {} of {} failed to render ({}), so it cannot be picked.", n,
                                   id, str_of(chosen, "error", std::string("no reason recorded"))),
                       "Pick another number, or make a new sheet.");
    if (options.step.check) {
        ReviewOutcome checked;
        try {
            checked = options.step.check(manifest, chosen);
        } catch (const std::exception& e) {
            checked = failure("failed", std::string("review.pick: the caller's check failed: ") + e.what(),
                              "Nothing was changed.");
        }
        if (!checked.ok) return checked;
    }
    // The folder the caller's step may move its own files into: this sheet's drop folder, when the manifest names a usable one.
    std::string stepDropFolder;
    if (const std::string manifestDrop = str_of(manifest, "dropDir", std::string(kReviewDropDir));
        review_drop_dir_problem(manifestDrop).empty())
        stepDropFolder = *fs::normalize_checked(manifestDrop) + "/" + id;

    // ---- the moves ----
    // The manifest is a file anyone can edit, so nothing in it is trusted: every file to move is checked again here, exactly as
    // review.sheet checked it when the candidate was asked for, before the first one moves.
    std::vector<std::string> warnings;
    std::vector<Move> moves;
    if (options.drop) {
        const std::string manifestDrop = str_of(manifest, "dropDir", std::string(kReviewDropDir));
        if (const std::string why = review_drop_dir_problem(manifestDrop); !why.empty())
            return failure(
                "failed", "The manifest of " + id + " names '" + manifestDrop + "' as its drop folder: " + why + ".",
                "Nothing was moved. Edit dropDir in the manifest to a folder below .factoria/ (the default is " +
                    std::string(kReviewDropDir) + "), or pick with drop: false.");
        const std::string dropDir = *fs::normalize_checked(manifestDrop);
        // The files that stay: any file another item reads (the stage scene of an effect) is never moved, whoever it belongs to.
        std::set<std::string> inUse;
        for (const Json& item : items)
            if (const auto spec = item.find("spec"); spec != item.end() && spec->is_object())
                if (const auto stage = spec->find("stage"); stage != spec->end() && stage->is_string()) {
                    inUse.insert(review_path_key(stage->get<std::string>()));
                    if (const std::string real = real_key_of(projectDir, stage->get<std::string>()); !real.empty())
                        inUse.insert(real);
                }
        std::set<std::string> taken;  // sources already planned (paths are case-insensitive on Windows and macOS)
        const std::string chosenSource = review_path_key(str_of(chosen, "source", std::string()));
        const std::string chosenReal = real_key_of(projectDir, str_of(chosen, "source", std::string()));
        for (const Json& item : items) {
            if (!bool_of(item, "candidate", false)) continue;
            int number = 0;
            if (!whole_of(item, "n", number))
                return failure(
                    "failed",
                    std::format(
                        "An item of {} that is marked as a candidate has no whole number `n` in the manifest ({}).", id,
                        str_of(item, "source", std::string("no source"))),
                    "Nothing was moved. Fix `n` of that item in the manifest (the number printed on its thumbnail), or "
                    "pick with drop: false.");
            if (number == n) continue;
            const std::string source = str_of(item, "source", std::string());
            if (source.empty()) continue;
            const std::string type = str_of(item, "type", std::string());
            if (const std::string why = review_candidate_problem(projectDir, type, source); !why.empty())
                return failure(
                    "failed",
                    std::format("Item {} of {} names '{}' as its candidate file, which review.pick may not move: {}.",
                                number, id, source, why),
                    "Nothing was moved. Pick with drop: false, or fix `source` of that item in the manifest.");
            const std::string norm = *fs::normalize_checked(source);
            const std::string key = review_path_key(norm);
            const std::string realKey = real_key_of(projectDir, norm);
            if (inUse.count(key) || (!realKey.empty() && inUse.count(realKey)))
                return failure("failed",
                               std::format("Item {} of {} would move '{}', which another item of the sheet uses as the "
                                           "stage of an effect.",
                                           number, id, norm),
                               "Nothing was moved. Pick with drop: false, or make the sheet again with a stage scene "
                               "that is not a candidate.");
            if (key == chosenSource || (!realKey.empty() && realKey == chosenReal) ||
                !taken.insert(realKey.empty() ? key : realKey).second) {
                warnings.push_back(std::format("Item {} shares its file '{}' with the picked item or another dropped "
                                               "one, so it was left where it is.",
                                               number, norm));
                continue;
            }
            Move m;
            m.n = number;
            m.label = str_of(item, "label", std::string());
            m.from = norm;
            m.to = std::format("{}/{}/{}", dropDir, id, review_drop_file_name(number, norm));
            if (auto where = resolve_project_path(projectDir, m.to); !where.ok())
                return failure(
                    "failed",
                    std::format("Item {} of {} cannot be moved to '{}': {}", number, id, m.to, where.error().message),
                    "Nothing was moved. The drop folder must be a real folder inside the project.");
            m.absFrom = project_path(projectDir,
                                     m.from);  // the file (or link) itself: it was checked to stay inside the project
            m.absTo = project_path(projectDir, m.to);
            moves.push_back(std::move(m));
        }
        // Preflight: every file is there, every destination is free. Nothing has moved yet.
        std::vector<Move> existing;
        for (Move& m : moves) {
            std::error_code ec;
            if (!stdfs::is_regular_file(os(m.absFrom), ec)) {
                warnings.push_back(std::format("Item {} ('{}') is no longer at '{}': there was nothing to move.", m.n,
                                               m.label, m.from));
                continue;
            }
            if (stdfs::exists(os(m.absTo), ec))
                return failure("exists",
                               std::format("'{}' already exists, so item {} cannot be moved there.", m.to, m.n),
                               "Nothing was moved. Rename or remove that file (it is a leftover of an earlier pick), "
                               "then pick again.");
            existing.push_back(std::move(m));
        }
        moves = std::move(existing);
        for (Move& m : moves) {
            ShareLock::
                keep_alive();  // a long change keeps the lock's file fresh so another process never takes it over
            std::error_code ec;
            stdfs::create_directories(os(m.absTo.parent_path()), ec);
            if (ec) {
                const auto stuck = roll_back(moves);
                return failure("failed", "Cannot create the drop folder for '" + m.from + "': " + ec.message(),
                               stuck.empty() ? "Nothing was changed." : "Could not put back: " + join(stuck, "; "));
            }
            fs::replace_file(os(m.absFrom), os(m.absTo), ec);
            if (ec) {
                const auto stuck = roll_back(moves);
                const bool busy = fs::is_sharing_violation(ec);
                std::string hint = busy ? "The file is open in another program (an editor, a viewer, an antivirus "
                                          "scan). Close it and pick again; nothing was changed."
                                        : "Nothing was changed.";
                if (!stuck.empty()) hint = "These could not be put back, move them by hand: " + join(stuck, "; ");
                return failure(busy ? "busy" : "failed",
                               "Cannot move '" + m.from + "' to '" + m.to + "': " + ec.message() +
                                   (stuck.empty() ? " The files already moved were put back." : ""),
                               hint);
            }
            m.done = true;
        }
    }

    // ---- the caller's own change ----
    Json stepValue = Json::object();
    if (options.step.apply) {
        ReviewOutcome applied;
        try {
            applied = options.step.apply(manifest, chosen, stepDropFolder);
        } catch (const std::exception& e) {  // the moves are put back whatever the step did
            applied = failure("failed", std::string("review.pick: the caller's change failed: ") + e.what() + ".",
                              "Call again once the cause is fixed.");
        }
        if (!applied.ok) {
            const auto stuck = roll_back(moves);
            if (!moves.empty())
                applied.message += stuck.empty()
                                       ? " The files of the other candidates were put back; nothing was changed."
                                       : " These files could not be put back, move them by hand: " + join(stuck, "; ");
            return applied;
        }
        if (applied.value.is_object()) stepValue = std::move(applied.value);
    }

    // ---- record the choice ----
    std::int64_t now = clock_now();
    Json dropped = Json::array();
    for (const Move& m : moves)
        dropped.push_back(
            Json::object({{"n", m.n}, {"label", m.label}, {"from", m.from}, {"to", m.to}, {"status", "moved"}}));
    if (const auto more = stepValue.find("dropped"); more != stepValue.end()) {
        if (more->is_array())
            for (const Json& e : *more) {
                int number = 0;
                if (!whole_of(e, "n", number)) continue;
                dropped.push_back(Json::object({{"n", number},
                                                {"label", str_of(e, "label", std::string())},
                                                {"from", str_of(e, "from", std::string())},
                                                {"to", str_of(e, "to", std::string())},
                                                {"status", "moved"}}));
            }
        stepValue.erase(more);
    }
    Json picked = Json::object({{"n", n},
                                {"label", str_of(chosen, "label", std::string())},
                                {"at", iso_utc_ms(now * 1000)},
                                {"atUnix", now},
                                {"who", who_name(options.who)},
                                {"note", options.note},
                                {"drop", options.drop},
                                {"dropped", dropped},
                                {"spec", chosen.contains("spec") ? chosen["spec"] : Json::object()}});
    manifest["picked"] = picked;
    auto written = write_text_file(project_path(projectDir, std::string(kReviewDir) + "/" + id + "/manifest.json"),
                                   manifest.dump(2) + "\n");
    if (!written.ok) {
        std::string stuckStep;
        if (options.step.undo) {
            try {
                stuckStep = options.step.undo();
            } catch (const std::exception& e) {
                stuckStep = std::string("the caller's own change (") + e.what() + ")";
            }
        }
        const auto stuck = roll_back(moves);
        if (stuck.empty() && stuckStep.empty())
            written.message += " The files that were moved were put back; nothing was changed.";
        else
            written.message += " These could not be put back, move them by hand: " + join(stuck, "; ") +
                               (stuck.empty() || stuckStep.empty() ? "" : "; ") + stuckStep;
        return written;
    }

    // assets.json is not edited by a pick: say which of the moved files it still lists.
    if (!moves.empty()) {
        auto assets = load_json_file(native(project_path(projectDir, "assets.json")));
        if (assets.ok() && assets->is_object()) {
            const auto list = assets->find("assets");
            if (list != assets->end() && list->is_object())
                for (const Move& m : moves)
                    if (list->contains(m.from))
                        warnings.push_back(
                            "assets.json still lists '" + m.from + "', which moved to '" + m.to +
                            "': remove that entry (or move the file back); project.validate reports it.");
        }
    }

    Json result = Json::object({{"sheet", id},
                                {"n", n},
                                {"label", str_of(chosen, "label", std::string())},
                                {"type", str_of(chosen, "type", std::string())},
                                {"source", str_of(chosen, "source", std::string())},
                                {"spec", chosen.contains("spec") ? chosen["spec"] : Json::object()},
                                {"drop", options.drop},
                                {"dropped", dropped},
                                {"who", picked["who"]},
                                {"at", picked["at"]}});
    const auto meta = manifest.find("meta");
    result["meta"] = meta != manifest.end() && meta->is_object() ? *meta : Json::object();
    if (options.step.apply) result["step"] = stepValue;
    result["warnings"] = warnings;
    return success(std::move(result));
}

namespace {

// The newest change of anything in `dir` (itself included), nanoseconds since 1970; -1 when nothing can be read.
std::int64_t newest_change_ns(const stdfs::path& dir) {
    std::int64_t newest = fs::host_modified_time(dir);
    std::error_code ec;
    for (stdfs::recursive_directory_iterator it(os(dir), ec), end; !ec && it != end; it.increment(ec))
        newest = std::max(newest, fs::host_modified_time(it->path()));
    return newest;
}

}  // namespace

ReviewOutcome review_cleanup(const std::string& projectDir, const ReviewCleanupOptions& options) {
    ReviewLock lock(projectDir);
    if (!lock.held()) return lock.busy();
    const std::int64_t now = clock_now();
    Json expired = Json::array(), orphans = Json::array(), skipped = Json::array();
    Json runFolders = Json::array();
    int examined = 0, changed = 0;
    bool more = false;
    if (options.runFolderDays > 0) {
        // fix-NNNN and build-NNNN: the pictures of review.fix_step and review.build_to. They are not sheets, so nothing else removes them.
        const std::int64_t waitSec = std::int64_t(std::clamp(options.runFolderDays, 0, 100000)) * 86400;
        const stdfs::path root = project_path(projectDir, kReviewDir);
        std::vector<std::string> names;
        std::error_code listEc;
        for (stdfs::directory_iterator it(os(root), listEc), end; !listEc && it != end; it.increment(listEc)) {
            const std::string name = fs::path_to_utf8(it->path().filename());
            const std::size_t dash = name.find('-');
            if (dash == std::string::npos || (name.compare(0, dash, "fix") != 0 && name.compare(0, dash, "build") != 0))
                continue;
            if (name.size() == dash + 1 || name.size() > dash + 10) continue;
            if (!std::all_of(name.begin() + long(dash) + 1, name.end(), [](char c) { return c >= '0' && c <= '9'; }))
                continue;
            std::error_code st;
            const stdfs::file_status status = stdfs::symlink_status(it->path(), st);
            if (st || status.type() != stdfs::file_type::directory) continue;
            names.push_back(name);
        }
        std::sort(names.begin(), names.end());
        for (const std::string& name : names) {
            if (changed >= kReviewCleanupMax) {
                more = true;
                break;
            }
            ShareLock::keep_alive();
            ++examined;
            const stdfs::path dir = root / fs::path_from_utf8(name);
            const std::int64_t newest = newest_change_ns(dir);
            if (newest < 0 || now - newest / 1'000'000'000 < waitSec) continue;
            if (!options.dryRun) {
                std::error_code rm;
                fs::remove_tree(dir, rm);
                if (rm) {
                    skipped.push_back(
                        Json::object({{"sheet", name}, {"reason", "cannot remove the folder: " + rm.message()}}));
                    continue;
                }
            }
            runFolders.push_back(name);
            ++changed;
        }
    }
    for (const auto& [number, id] : sheet_ids(projectDir, false)) {
        (void)number;
        if (changed >= kReviewCleanupMax) {
            more = true;
            break;
        }
        ShareLock::keep_alive();
        ++examined;
        const stdfs::path dir = project_path(projectDir, std::string(kReviewDir) + "/" + id);
        std::error_code ec;
        if (!stdfs::is_regular_file(os(dir / "manifest.json"), ec)) {
            // Nothing wrote a manifest: review_commit writes it last, so this is a sheet in the making or one whose process died.
            if (options.orphanMinutes <= 0) continue;
            const std::int64_t newest = newest_change_ns(dir);
            if (newest < 0) continue;
            const std::int64_t ageSec = now - newest / 1'000'000'000;
            if (ageSec < std::int64_t(options.orphanMinutes) * 60) continue;
            if (!options.dryRun) {
                std::error_code rm;
                fs::remove_tree(dir, rm);
                if (rm) {
                    skipped.push_back(Json::object(
                        {{"sheet", id},
                         {"reason", "cannot remove the folder of a sheet that was never finished: " + rm.message()}}));
                    continue;
                }
            }
            orphans.push_back(id);
            ++changed;
            continue;
        }
        if (options.droppedDays <= 0) continue;
        ReviewOutcome loaded = read_manifest(projectDir, id);
        if (!loaded.ok) {
            skipped.push_back(Json::object({{"sheet", id}, {"reason", loaded.message}}));
            continue;
        }
        Json manifest = std::move(loaded.value);
        const auto pickedIt = manifest.find("picked");
        if (pickedIt == manifest.end() || !pickedIt->is_object())
            continue;  // not answered: nothing was moved, and it is never expired
        Json& picked = *pickedIt;
        const auto atIt = picked.find("atUnix");
        if (atIt == picked.end() || !atIt->is_number()) continue;
        // The manifest is a file anyone can edit: clamp before any arithmetic (a double past int64 is undefined behaviour to convert).
        // (an unsigned number above INT64_MAX is read as unsigned: as a signed one it would wrap negative and expire the entry)
        const double atRaw = atIt->is_number_unsigned()  ? double(atIt->get<std::uint64_t>())
                             : atIt->is_number_integer() ? double(atIt->get<std::int64_t>())
                                                         : atIt->get<double>();
        const std::int64_t at = std::int64_t(std::clamp(std::isnan(atRaw) ? 0.0 : atRaw, 0.0, 4e12));
        const std::int64_t waitSec = std::int64_t(std::clamp(options.droppedDays, 0, 100000)) * 86400;
        if (now < at + waitSec) continue;
        const auto droppedIt = picked.find("dropped");
        if (droppedIt == picked.end() || !droppedIt->is_array()) continue;
        const std::string manifestDrop = str_of(manifest, "dropDir", std::string(kReviewDropDir));
        if (const std::string why = review_drop_dir_problem(manifestDrop); !why.empty()) {
            skipped.push_back(Json::object(
                {{"sheet", id},
                 {"reason", "the drop folder '" + manifestDrop + "' is not one review.pick uses: " + why}}));
            continue;
        }
        const std::string prefix = review_path_key(*fs::normalize_checked(manifestDrop)) + "/" + to_lower(id) + "/";
        Json files = Json::array();
        bool touched = false;
        for (Json& entry : *droppedIt) {
            if (!entry.is_object() || str_of(entry, "status", std::string()) != "moved") continue;
            ShareLock::keep_alive();
            int entryNumber = 0;
            if (!whole_of(entry, "n", entryNumber)) {
                skipped.push_back(
                    Json::object({{"sheet", id},
                                  {"reason", "an entry of picked.dropped ('" + str_of(entry, "to", std::string()) +
                                                 "') has no whole number `n`, so it cannot be matched with the file a "
                                                 "pick wrote, and was left alone"}}));
                continue;
            }
            const std::string to = str_of(entry, "to", std::string());
            const std::string from = str_of(entry, "from", std::string());
            const std::string key = review_path_key(to);
            // Only the file review.pick itself put in the sheet's drop folder: <dropDir>/<id>/<NN>_<name of the source>.
            const std::string expectedName = review_drop_file_name(entryNumber, from);
            if (!starts_with_text(key, prefix) || key.find('/', prefix.size()) != std::string::npos ||
                key.substr(prefix.size()) != review_path_key(expectedName) ||
                !resolve_project_path(projectDir, to).ok()) {
                skipped.push_back(Json::object({{"sheet", id},
                                                {"reason", "'" + to + "' is not a file review.pick put in " + prefix +
                                                               ", so it was left alone"}}));
                continue;
            }
            const stdfs::path file = project_path(projectDir, to);
            std::error_code st;
            const stdfs::file_status status = stdfs::symlink_status(os(file), st);
            if (status.type() == stdfs::file_type::not_found) {
                if (!options.dryRun) entry["status"] = "gone";  // moved back (or removed by hand): nothing to delete
                touched = true;
                continue;
            }
            if (st) {  // any other answer (no permission, a folder that cannot be read) is not "gone"
                skipped.push_back(
                    Json::object({{"sheet", id},
                                  {"reason", "cannot look at '" + to + "': " + st.message() + "; it was left alone"}}));
                continue;
            }
            if (!stdfs::is_regular_file(status)) {
                skipped.push_back(Json::object(
                    {{"sheet", id}, {"reason", "'" + to + "' is not a plain file, so it was left alone"}}));
                continue;
            }
            if (!options.dryRun) {
                std::error_code rm;
                fs::remove_file(os(file), rm);
                if (rm) {
                    skipped.push_back(
                        Json::object({{"sheet", id},
                                      {"reason", "cannot delete '" + to + "': " + rm.message() +
                                                     (fs::is_sharing_violation(rm)
                                                          ? " (open in another program; the next cleanup tries again)"
                                                          : "")}}));
                    continue;
                }
                entry["status"] = "expired";
            }
            files.push_back(to);
            touched = true;
        }
        if (!touched) continue;
        if (!options.dryRun) {
            auto written = write_text_file(dir / "manifest.json", manifest.dump(2) + "\n");
            if (!written.ok) {
                skipped.push_back(Json::object(
                    {{"sheet", id},
                     {"reason", written.message + " The files were deleted; the next cleanup marks them."}}));
            }
            std::error_code rm;
            stdfs::remove(os(project_path(projectDir, *fs::normalize_checked(manifestDrop) + "/" + id)),
                          rm);  // only when empty
        }
        if (!files.empty()) expired.push_back(Json::object({{"sheet", id}, {"files", files}}));
        ++changed;
    }
    Json out = Json::object({{"droppedExpired", expired},
                             {"orphansRemoved", orphans},
                             {"runFoldersRemoved", runFolders},
                             {"skipped", skipped},
                             {"examined", examined},
                             {"more", more},
                             {"dryRun", options.dryRun},
                             {"droppedDays", options.droppedDays},
                             {"orphanMinutes", options.orphanMinutes},
                             {"runFolderDays", options.runFolderDays}});
    return success(std::move(out));
}

}  // namespace fa
