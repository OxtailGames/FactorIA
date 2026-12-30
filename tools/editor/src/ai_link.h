// Where a link or a picture written in a chat may go. The model wrote it, so it is not trusted: a web address over
// https (or a page of this computer), a file inside the project or an entity of the open scene, and nothing else.
#pragma once

#include <cstdint>
#include <filesystem>
#include <functional>
#include <optional>
#include <string>

namespace fa::editor {

enum class AiLinkKind : std::uint8_t {
    None,    // not a link: it stays words
    Web,     // https://, or http://127.0.0.1:<port>
    File,    // a file of the project, in `file`
    Entity,  // an entity of the open scene, by its name
};

struct AiLink {
    AiLinkKind kind = AiLinkKind::None;
    std::filesystem::path file;
};

AiLink ai_link(const std::string& target, const std::filesystem::path& root,
               const std::function<bool(const std::string& name)>& hasEntity);

// The file a chat's picture is read from: inside the project (where the AI's attachments are kept too), or nothing.
std::optional<std::filesystem::path> ai_picture_file(const std::filesystem::path& root, const std::string& path);

}  // namespace fa::editor
