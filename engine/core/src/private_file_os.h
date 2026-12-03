// The OS part of fa::fs::write_private / make_private (private_file.cpp): private_file_posix.cpp, private_file_win32.cpp.
#pragma once

#include <filesystem>
#include <string>
#include <string_view>

namespace fa::detail {

// Creates `file` (it must not exist) readable by its owner only from its first moment, and writes `bytes` to it. "" on success,
// else what went wrong (with the OS message).
std::string create_private_file(const std::filesystem::path& file, std::string_view bytes);

// Restricts the existing file to its owner. "" on success, else what went wrong.
std::string restrict_to_owner(const std::filesystem::path& file);

// Gives the complete file `tmp` the name `target` only when nothing is there (POSIX: fsync, then link() and unlink() of the
// temporary name; Windows: MoveFileExW without MOVEFILE_REPLACE_EXISTING). "" on success, "a file is there already" when
// the name is taken, else what went wrong. `tmp` stays on failure: the caller removes it.
std::string publish_new(const std::filesystem::path& tmp, const std::filesystem::path& target);

}  // namespace fa::detail
