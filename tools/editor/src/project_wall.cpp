#include "project_wall.h"

#include <algorithm>
#include <cctype>
#include <cmath>
#include <filesystem>
#include <optional>
#include <set>

#include "fa/core/fs.h"
#include "fa/core/import_limits.h"
#include "fa/core/json.h"
#include "recent_projects.h"

namespace fa::editor {

namespace stdfs = std::filesystem;

namespace {

constexpr std::uintmax_t kMaxProjectJsonBytes = std::uintmax_t(4) << 20;  // factoria.json
constexpr std::uintmax_t kMaxSessionJsonBytes = std::uintmax_t(1) << 20;  // session.json
constexpr std::uintmax_t kMaxPictureBytes = std::uintmax_t(32) << 20;
constexpr std::size_t kMaxNameBytes = 200;
constexpr int kSessionsLooked = 5;  // the newest sessions whose end picture is tried
constexpr int kSessionFoldersRead =
    200;  // folders of .factoria/sessions looked at at most (a safety net: it is never near)

stdfs::path to_path(const std::string& utf8) { return fs::path_from_utf8(utf8); }

// A JSON file of a person's project, read only when it is not huge. nullopt: missing, too big, damaged or not an object.
std::optional<Json> read_small_json(const stdfs::path& file, std::uintmax_t maxBytes) {
    std::error_code ec;
    if (!stdfs::is_regular_file(file, ec)) return std::nullopt;
    const std::uintmax_t size = stdfs::file_size(file, ec);
    if (ec || size > maxBytes) return std::nullopt;
    auto j = load_json_file(fs::path_to_utf8(file));
    if (!j || !j->is_object()) return std::nullopt;
    return std::move(*j);
}

bool has_picture_extension(const std::string& name) {
    std::string ext = fs::path_to_utf8(fs::path_from_utf8(name).extension());
    std::transform(ext.begin(), ext.end(), ext.begin(), [](unsigned char c) { return char(std::tolower(c)); });
    return ext == ".png" || ext == ".jpg" || ext == ".jpeg";
}

bool is_file(const stdfs::path& p) {
    std::error_code ec;
    return stdfs::is_regular_file(p, ec);
}

std::string clip_name(std::string s) {
    if (s.size() > kMaxNameBytes) {
        s.resize(kMaxNameBytes);
        while (!s.empty() && (static_cast<unsigned char>(s.back()) & 0xC0) == 0x80)
            s.pop_back();  // not in the middle of a character
        if (!s.empty() && static_cast<unsigned char>(s.back()) >= 0xC0) s.pop_back();
    }
    return s;
}

std::int64_t seconds_of(const stdfs::path& file) {
    const std::int64_t ns = fs::host_modified_time(file);
    return ns < 0 ? 0 : ns / 1000000000;
}

std::string folder_name(const std::string& dir) { return fs::path_to_utf8(to_path(dir).filename()); }

bool plain_file_name(const std::string& s) {
    return !s.empty() && s != "." && s != ".." && s.find('/') == std::string::npos &&
           s.find('\\') == std::string::npos && s.find(':') == std::string::npos && s.find('\0') == std::string::npos;
}

}  // namespace

const char* cover_kind_name(CoverKind k) {
    switch (k) {
        case CoverKind::Cover: return "cover";
        case CoverKind::Icon: return "icon";
        case CoverKind::Session: return "session";
        case CoverKind::Generated: return "generated";
    }
    return "generated";
}

std::vector<WallEntry> build_wall(const std::vector<std::string>& recent, const std::vector<std::string>& detected,
                                  const std::map<std::string, std::int64_t>& times, std::size_t maxEntries) {
    std::vector<WallEntry> out;
    std::set<std::string> seen;
    std::error_code ec;
    auto add = [&](const std::string& raw, bool isRecent) {
        const std::string dir = normalize_project_path(raw);
        if (dir.empty() || !seen.insert(dir).second) return;
        const stdfs::path file = to_path(dir) / "factoria.json";
        if (!stdfs::is_regular_file(file, ec)) return;  // a folder that is gone (or never was a project) is not shown
        WallEntry e;
        e.dir = dir;
        e.recent = isRecent;
        if (auto it = times.find(dir); it != times.end() && it->second > 0)
            e.lastOpened = it->second;
        else
            e.lastOpened = seconds_of(file);
        out.push_back(std::move(e));
    };
    for (const std::string& r : recent) add(r, true);
    for (const std::string& d : detected) add(d, false);
    std::stable_sort(out.begin(), out.end(),
                     [](const WallEntry& a, const WallEntry& b) { return a.lastOpened > b.lastOpened; });
    if (out.size() > maxEntries) out.resize(maxEntries);
    for (WallEntry& e : out) {
        e.name.clear();
        if (auto j = read_small_json(to_path(e.dir) / "factoria.json", kMaxProjectJsonBytes))
            if (j->contains("name") && (*j)["name"].is_string()) e.name = clip_name((*j)["name"].get<std::string>());
        if (e.name.empty()) e.name = clip_name(folder_name(e.dir));
    }
    return out;
}

CoverPick find_cover(const std::string& projectDir, CoverKind from) {
    CoverPick pick;
    if (projectDir.empty()) return pick;
    const stdfs::path root = to_path(projectDir);
    // 1. the cover the editor wrote
    if (const stdfs::path cover = root / ".factoria" / "cover.png"; from <= CoverKind::Cover && is_file(cover)) {
        pick.kind = CoverKind::Cover;
        pick.path = fs::path_to_utf8(cover);
        return pick;
    }
    // 2. the project's icon (inside the project folder: a path that climbs out of it is not followed)
    if (auto j =
            from <= CoverKind::Icon ? read_small_json(root / "factoria.json", kMaxProjectJsonBytes) : std::nullopt) {
        if (j->contains("icon") && (*j)["icon"].is_string()) {
            const std::string icon = (*j)["icon"].get<std::string>();
            if (!icon.empty() && !fs::is_absolute(icon) && has_picture_extension(icon)) {
                const std::string rel = fs::normalize(icon);  // "" when it climbs out of the project
                if (!rel.empty())
                    if (const stdfs::path file = root / to_path(rel); is_file(file)) {
                        pick.kind = CoverKind::Icon;
                        pick.path = fs::path_to_utf8(file);
                        return pick;
                    }
            }
        }
    }
    // 3. the picture that ended the newest Play session
    if (from > CoverKind::Session) return pick;
    struct Session {
        std::int64_t time;
        std::string name;
    };
    std::vector<Session> sessions;
    std::error_code ec;
    const stdfs::path sdir = root / ".factoria" / "sessions";
    int looked = 0;
    for (stdfs::directory_iterator it(sdir, ec), end; !ec && it != end; it.increment(ec)) {
        if (++looked > kSessionFoldersRead) break;
        const stdfs::path json = it->path() / "session.json";
        if (!it->is_directory(ec) || !is_file(json)) continue;
        sessions.push_back({seconds_of(json), fs::path_to_utf8(it->path().filename())});
    }
    std::sort(sessions.begin(), sessions.end(),
              [](const Session& a, const Session& b) { return a.time != b.time ? a.time > b.time : a.name > b.name; });
    if (sessions.size() > std::size_t(kSessionsLooked)) sessions.resize(std::size_t(kSessionsLooked));
    for (const Session& s : sessions) {
        const stdfs::path folder = sdir / to_path(s.name);
        auto j = read_small_json(folder / "session.json", kMaxSessionJsonBytes);
        if (!j || !j->contains("endScreenshot") || !(*j)["endScreenshot"].is_string()) continue;
        const std::string shot = (*j)["endScreenshot"].get<std::string>();
        if (!plain_file_name(shot) || !has_picture_extension(shot)) continue;
        if (const stdfs::path file = folder / to_path(shot); is_file(file)) {
            pick.kind = CoverKind::Session;
            pick.path = fs::path_to_utf8(file);
            return pick;
        }
    }
    return pick;  // Generated
}

Image load_cover_picture(const std::string& path) {
    if (path.empty()) return {};
    std::error_code ec;
    const stdfs::path file = to_path(path);
    if (!stdfs::is_regular_file(file, ec)) return {};
    const std::uintmax_t size = stdfs::file_size(file, ec);
    if (ec || size == 0 || size > kMaxPictureBytes) return {};
    ImportLimits limits;
    limits.maxImageSide = 8192;
    limits.maxImagePixels = std::uint64_t(16) << 20;
    limits.maxDecompressedBytes = std::uint64_t(128) << 20;
    limits.maxFileBytes = kMaxPictureBytes;
    auto img = load_image(path, limits);
    if (!img || img->empty()) return {};
    return cover_image(*img, kCoverWidth, kCoverHeight);
}

bool image_is_flat(const Image& img) {
    if (img.empty() || img.rgba.size() < std::size_t(img.width) * std::size_t(img.height) * 4) return true;
    const std::uint8_t* first = img.rgba.data();
    const std::size_t n = std::size_t(img.width) * std::size_t(img.height);
    for (std::size_t i = 1; i < n; ++i) {
        const std::uint8_t* p = first + i * 4;
        for (int c = 0; c < 3; ++c)
            if (std::abs(int(p[c]) - int(first[c])) > 2) return false;
    }
    return true;
}

Image make_cover(const Image& frame) {
    if (frame.empty() || image_is_flat(frame)) return {};
    return cover_image(frame, kCoverWidth, kCoverHeight);
}

CoverWrite write_cover(const std::string& projectDir, const Image& frame, std::string* error) {
    if (projectDir.empty()) {
        if (error) *error = "No project folder to write the cover picture into.";
        return CoverWrite::Failed;
    }
    std::error_code ec;
    if (!stdfs::is_regular_file(to_path(projectDir) / "factoria.json",
                                ec)) {  // a deleted project: writing would make its folder again
        if (error)
            *error =
                "'" + projectDir + "' has no factoria.json (the project was deleted or moved): no cover was written.";
        return CoverWrite::Failed;
    }
    const Image cover = make_cover(frame);
    if (cover.empty()) return CoverWrite::Blank;
    const std::string path = fs::path_to_utf8(to_path(projectDir) / ".factoria" / "cover.png");
    auto r = save_png(cover, path);
    if (!r) {
        if (error) *error = r.error().to_string();
        return CoverWrite::Failed;
    }
    return CoverWrite::Written;
}

GeneratedTile generated_tile(const std::string& name) {
    GeneratedTile t;
    // Initials: the first character of the first two words (a word is a run of letters, digits and non-ASCII bytes).
    std::size_t i = 0;
    int words = 0;
    while (i < name.size() && words < 2) {
        auto word_byte = [&](std::size_t k) {
            const unsigned char c = static_cast<unsigned char>(name[k]);
            return c >= 0x80 || std::isalnum(c);
        };
        while (i < name.size() && !word_byte(i)) ++i;
        if (i >= name.size()) break;
        const std::size_t start = i;
        std::size_t len = 1;
        const unsigned char lead = static_cast<unsigned char>(name[i]);
        if (lead >= 0xF0)
            len = 4;
        else if (lead >= 0xE0)
            len = 3;
        else if (lead >= 0xC0)
            len = 2;
        len = std::min(len, name.size() - start);
        std::string ch = name.substr(start, len);
        if (ch.size() == 1) ch[0] = char(std::toupper(static_cast<unsigned char>(ch[0])));
        t.initials += ch;
        ++words;
        i = start + len;
        while (i < name.size() && word_byte(i)) ++i;
    }
    if (t.initials.empty()) t.initials = "?";
    // A colour from the name: FNV-1a, then a hue with a fixed saturation and value so the initials always read.
    std::uint32_t h = 2166136261u;
    for (unsigned char c : name) h = (h ^ c) * 16777619u;
    const float hue = float(h % 360u) / 60.0f, s = 0.45f, v = 0.55f;
    const int sector = int(hue);
    const float f = hue - float(sector);
    const float p = v * (1 - s), q = v * (1 - s * f), u = v * (1 - s * (1 - f));
    float rgb[3] = {v, u, p};
    switch (sector % 6) {
        case 0:
            rgb[0] = v;
            rgb[1] = u;
            rgb[2] = p;
            break;
        case 1:
            rgb[0] = q;
            rgb[1] = v;
            rgb[2] = p;
            break;
        case 2:
            rgb[0] = p;
            rgb[1] = v;
            rgb[2] = u;
            break;
        case 3:
            rgb[0] = p;
            rgb[1] = q;
            rgb[2] = v;
            break;
        case 4:
            rgb[0] = u;
            rgb[1] = p;
            rgb[2] = v;
            break;
        default:
            rgb[0] = v;
            rgb[1] = p;
            rgb[2] = q;
            break;
    }
    t.r = std::uint8_t(std::lround(rgb[0] * 255.0f));
    t.g = std::uint8_t(std::lround(rgb[1] * 255.0f));
    t.b = std::uint8_t(std::lround(rgb[2] * 255.0f));
    return t;
}

std::string wall_age_text(std::int64_t now, std::int64_t then) {
    if (then <= 0) return {};
    const std::int64_t d = now - then;
    if (d < -60) return {};
    auto plural = [](std::int64_t n, const char* unit) {
        return std::to_string(n) + " " + unit + (n == 1 ? "" : "s") + " ago";
    };
    if (d < 60) return "just now";
    if (d < 3600) return plural(d / 60, "minute");
    if (d < 86400) return plural(d / 3600, "hour");
    if (d < 2 * 86400) return "yesterday";
    const std::int64_t days = d / 86400;
    if (days < 60) return plural(days, "day");
    if (days < 730) return plural(days / 30, "month");
    return plural(days / 365, "year");
}

}  // namespace fa::editor
