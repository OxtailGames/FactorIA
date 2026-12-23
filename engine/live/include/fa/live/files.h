// Which files of a project the live link carries (docs/LIVE_EDITS.md, "What arrives").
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
    Asset,   // textures, models, sounds, shaders, materials, fonts...: sent when the device takes assets
    Config,  // factoria.json: not sent (the player reads it at start)
    Ignored  // never part of the running game: hidden files, tools/, tests, build/, types/
};

// A path the link may carry: project-relative, forward slashes, no "..", no hidden name, at most 512 bytes. What a peer
// says is checked with this before it reaches the file system.
bool valid_path(std::string_view path);
FileKind file_kind(std::string_view path);
// Whether files of this kind travel as text of the game (held in memory by both sides). Assets travel too, but are
// compared by hash and read from disk when they are sent.
bool is_sent(FileKind kind);
// A script or data file under tools/ or tests/: never part of the running game, and carried only when
// scripts/autoplay.js imports it (play.auto on a device needs the bot whole).
bool is_bot_support(std::string_view path);
// file_kind, but a bot support file is the Script or Data it is: how one that did arrive is treated.
FileKind carried_kind(std::string_view path);

// What a live export adds to the app: {"format": "factoria.live-assets/1", "files": {path: SHA-256 of the SOURCE file}}
// for every asset (and assets.json) of the project it was made from, so the device says what it has without reading it.
inline constexpr std::string_view kAssetIndexFile = "fa-live-assets.json";
inline constexpr std::string_view kAssetIndexFormat = "factoria.live-assets/1";

}  // namespace fa::live
