#include "fa/live/files.h"

#include <string>

#include "fa/core/strings.h"

namespace fa::live {

bool valid_path(std::string_view path) {
    if (path.empty() || path.size() > 512 || path.front() == '/' || path.back() == '/') return false;
    bool start = true;  // the first byte of a part
    for (char c : path) {
        if (static_cast<unsigned char>(c) < 0x20 || c == '\\' || c == ':') return false;
        if (start && (c == '.' || c == '/')) return false;  // "..", ".factoria", "a//b"
        start = c == '/';
    }
    return true;
}

FileKind file_kind(std::string_view path) {
    if (!valid_path(path)) return FileKind::Ignored;
    const std::string p = to_lower(path);
    for (const char* folder : {"tools/", "tests/", "build/", "types/", "node_modules/"})
        if (starts_with(p, folder)) return FileKind::Ignored;
    if (ends_with(p, ".test.js") || ends_with(p, ".d.ts")) return FileKind::Ignored;
    if (p == kAssetIndexFile) return FileKind::Ignored;
    if (p == "factoria.json") return FileKind::Config;
    if (ends_with(p, ".js") || ends_with(p, ".mjs")) return FileKind::Script;
    if (ends_with(p, ".scene.json")) return FileKind::Scene;
    if (ends_with(p, ".prefab.json")) return FileKind::Prefab;
    if (ends_with(p, ".table.json")) return FileKind::Table;
    // Data the renderer and the audio load as assets.
    for (const char* asset : {".material.json", ".lightmap.json", ".song.json", ".sfx.json"})
        if (ends_with(p, asset)) return FileKind::Asset;
    if (ends_with(p, ".json")) return starts_with(p, "locales/") ? FileKind::Locale : FileKind::Data;
    if (ends_with(p, ".txt") || ends_with(p, ".csv")) return FileKind::Data;
    return FileKind::Asset;
}

bool is_sent(FileKind kind) {
    return kind == FileKind::Script || kind == FileKind::Scene || kind == FileKind::Prefab || kind == FileKind::Table ||
           kind == FileKind::Locale || kind == FileKind::Data;
}

bool is_bot_support(std::string_view path) {
    if (!valid_path(path)) return false;
    const std::string p = to_lower(path);
    if (!starts_with(p, "tools/") && !starts_with(p, "tests/")) return false;
    for (const char* suffix : {".js", ".mjs", ".json", ".txt", ".csv"})
        if (ends_with(p, suffix)) return true;
    return false;
}

FileKind carried_kind(std::string_view path) {
    if (!is_bot_support(path)) return file_kind(path);
    const std::string p = to_lower(path);
    return ends_with(p, ".js") || ends_with(p, ".mjs") ? FileKind::Script : FileKind::Data;
}

}  // namespace fa::live
