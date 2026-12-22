// Which files of a project the live link carries (docs/LIVE_EDITS.md, "What is sent").
#pragma once

#include <string_view>

namespace fa::live {

enum class FileKind {
    Script,  // .js, .mjs
    Scene,   // .scene.json
    Prefab,  // .prefab.json
    Table,   // .table.json
    Locale,  // locales/*.json
    Data,    // other .json, .txt, .csv
    Asset,   // textures, models, sounds, shaders, materials, fonts...: not sent
    Config,  // factoria.json: not sent (the player reads it at start)
    Ignored  // never part of the running game: hidden files, tools/, tests, build/, types/
};

// A path the link may carry: project-relative, forward slashes, no "..", no hidden name, at most 512 bytes. What a peer
// says is checked with this before it reaches the file system.
bool valid_path(std::string_view path);
FileKind file_kind(std::string_view path);
// Whether files of this kind travel.
bool is_sent(FileKind kind);

}  // namespace fa::live
