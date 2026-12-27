// The kinds of file the Files panel knows, in one table that every caller reads: the badge and the icon of a tile, the
// choices of the type filter, what a double click opens and the command that makes a new one. A tool that brings a file
// of its own adds its kind here and takes it away when it goes. No ImGui, no engine.
#pragma once

#include <cstdint>
#include <functional>
#include <memory>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/types.h"
#include "fa/toolui/icons.h"

namespace fa::editor {

struct FileKind {
    std::string id;                    // "scene", "picture"...: what adds it and removes it by
    std::vector<std::string> endings;  // of the file's name, lower case and with the dot: ".scene.json", ".png"
    std::string name;                  // in plain words: "Scene", "Picture"
    std::string type;                  // what its files show and filter as; "" = what asset_type_of says of them
    std::string badge;                 // on a tile with no thumbnail, 4 letters at most; "" = from the type or ending
    toolui::Icon icon = toolui::Icon::File;
    std::string opensWith;  // the editor's panel that opens it ("scene", "image"...); "" = nothing does
    // Opens a file of a kind a tool added, instead of opensWith. false: it did not open it.
    std::function<bool(const std::string& path)> open;
    std::string creates;  // the command that makes a new one ("" = none)
};
using FileKinds = std::vector<FileKind>;

// The table as it is now. A table never changes once given out, so a job reads the one it was handed.
std::shared_ptr<const FileKinds> file_kinds();
// Goes up each time a kind is added or removed: what was read with an older table is read again.
std::uint64_t file_kinds_revision();
// Refuses a kind with no id or no ending, an ending that is not lower case or has no dot, and an id or an ending that
// another kind has; a refused kind changes nothing.
Result<void> add_file_kind(FileKind kind);
// false: there is no such kind.
bool remove_file_kind(std::string_view id);

// The kind whose ending the path has, in any case: the longest ending wins (".image.json" over ".json"). nullptr: none.
const FileKind* kind_of_file(const FileKinds& kinds, std::string_view path);
// What a file shows and filters as: its kind's type, else asset_type_of(path).
std::string file_type_of(const FileKinds& kinds, std::string_view path);
// The type filter's choices: browser_type_filters(), then the types only the kinds added by tools have.
std::vector<std::string> file_type_filters(const FileKinds& kinds);

}  // namespace fa::editor
