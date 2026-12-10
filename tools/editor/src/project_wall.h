// The "My games" wall of the start window (dialogs.cpp): one tile per project with its cover picture, name and the time it was
// last opened. Pure functions of the folders on disk, so tools/editor/tests/project_wall_tests.cpp can run them on a temp dir. No
// ImGui, no engine, no GPU: the editor loads a picture into a texture itself.
//
// The cover picture has ONE convention: `.factoria/cover.png`, 320 x 180, written by the editor when Play stops, when the project
// closes and when the scene is saved (write_cover). A project without one falls back, in this order, to its `icon`, the picture
// that ended its newest Play session under .factoria/sessions/, and a generated tile (initials on a colour from the name).
#pragma once

#include <cstdint>
#include <map>
#include <string>
#include <vector>

#include "fa/core/image.h"

namespace fa::editor {

inline constexpr int kCoverWidth = 320;
inline constexpr int kCoverHeight = 180;
inline constexpr const char* kCoverFile = ".factoria/cover.png";  // project-relative

// Where a tile's picture comes from, best first.
enum class CoverKind { Cover, Icon, Session, Generated };
const char* cover_kind_name(CoverKind k);

struct CoverPick {
    CoverKind kind = CoverKind::Generated;
    std::string path;  // absolute UTF-8 path of the picture file; "" for Generated
};

// What the wall shows for one project.
struct WallEntry {
    std::string dir;              // normalised absolute project folder (recent_projects.h normalize_project_path)
    std::string name;             // "name" of factoria.json, else the folder's name
    std::int64_t lastOpened = 0;  // seconds since 1970: when this editor opened it, else the time of factoria.json; 0 = unknown
    bool recent = false;          // it is in the recent list (else only found by the folder scan)
};

// The entries to draw: every folder of `recent` (most recent first) and then of `detected` that still holds factoria.json (a
// missing folder is dropped, a folder in both lists once), at most `maxEntries`, newest `lastOpened` first. `times` maps a
// normalised folder to the seconds it was last opened (read_recent_times). A tie keeps the order of the lists, so the result is the
// same on every run. Reads each project's factoria.json for its name (a file over 4 MiB, damaged or without a name gives the
// folder's name) and its time; nothing else.
std::vector<WallEntry> build_wall(const std::vector<std::string>& recent, const std::vector<std::string>& detected,
                                  const std::map<std::string, std::int64_t>& times, std::size_t maxEntries);

// The picture of a project, by the order above; only files that exist and have a picture's extension (png, jpg, jpeg) are
// picked. The icon must stay inside the project folder; a session is looked at only among its newest five (by session.json
// time) and through its `endScreenshot`, a plain file name. Generated when nothing is found. `from`: the first kind to try, so a
// caller whose picture of one kind turned out damaged asks again for the kinds after it.
CoverPick find_cover(const std::string& projectDir, CoverKind from = CoverKind::Cover);

// The picture file as a tile: decoded under tight limits (the file at most 32 MiB, 8192 px a side, 16 million pixels) and
// filled into kCoverWidth x kCoverHeight. An empty image for a missing, oversized or damaged file: the caller shows the generated
// tile. Never throws and never reads past the file.
Image load_cover_picture(const std::string& path);

// The frame of the game as a cover: filled into 320 x 180 (the long side loses its edges). Empty for an empty frame and for a
// flat one (every pixel the same colour within 2/255: a black screen before the scene drew is no cover).
Image make_cover(const Image& frame);
bool image_is_flat(const Image& img);

enum class CoverWrite { Written, Blank, Failed };
// Writes make_cover(frame) to <projectDir>/.factoria/cover.png. Blank: the frame was empty or flat and the old cover (if any)
// stays. `error` (when not null) says why a write failed.
CoverWrite write_cover(const std::string& projectDir, const Image& frame, std::string* error = nullptr);

// The generated tile: up to two initials (letters and digits of the first two words, capitals for ASCII; "?" for a name with
// none) on a colour chosen by a hash of the name, so a project keeps its colour. Colour channels 0..255.
struct GeneratedTile {
    std::string initials;
    std::uint8_t r = 0, g = 0, b = 0;
};
GeneratedTile generated_tile(const std::string& name);

// "just now", "5 minutes ago", "3 hours ago", "yesterday", "12 days ago", "3 months ago", "2 years ago"; "" when `then` is 0 or
// in the future of `now` by more than a minute (a clock that was set back).
std::string wall_age_text(std::int64_t now, std::int64_t then);

}  // namespace fa::editor
