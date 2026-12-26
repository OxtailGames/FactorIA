// The memory overlay of fa::fs: files held in memory, looked up before the mounted pack, the loose files and the Android
// assets by read_text, read_bytes, read_view, warm, exists, is_directory, file_size, modified_time and list (fs.h). Only the
// development player's live link fills it (docs/LIVE_EDITS.md): nothing is written to disk, and it dies with the process.
// write_bytes, write_text, remove_file and remove_tree keep a file it holds in step: it reads as what they left, not as the
// copy from before.
//
// Paths are project-relative (an absolute path, or one that leaves the project with "../", is refused). Every function is
// safe to call from any thread, so the loader threads read it while the game thread changes it; a FileView keeps the bytes
// it was given. A program that calls none of these functions links none of this file.
#pragma once

#include <cstdint>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/types.h"

namespace fa::fs {

// Makes `path` read as `bytes`, also when nothing below has it. Its modified_time is new and later than any the overlay gave.
Result<void> overlay_put(std::string_view path, std::vector<std::uint8_t> bytes);
// Makes `path` read as deleted, also when the pack or the disk below still has it.
Result<void> overlay_remove(std::string_view path);
// Forgets everything: readers see what is below again.
void overlay_clear();
// True while a file (or a removal) is held in memory over the disk: the disk alone does not say what the project is then.
bool overlay_active();

struct OverlayFile {
    std::string path;
    std::uint64_t size = 0;
    bool deleted = false;
};
// What the overlay holds, sorted by path.
std::vector<OverlayFile> overlay_files();
// The sum of the sizes of the files it holds.
std::uint64_t overlay_bytes();

}  // namespace fa::fs
