#include "file_kinds.h"

#include <algorithm>
#include <cctype>
#include <mutex>
#include <utility>

#include "fa/core/strings.h"
#include "fa/runtime/project.h"
#include "project_browser_model.h"

namespace fa::editor {

namespace {

FileKind kind(std::string id, std::vector<std::string> endings, std::string name, toolui::Icon icon,
              std::string opensWith = {}, std::string creates = {}) {
    FileKind k;
    k.id = std::move(id);
    k.endings = std::move(endings);
    k.name = std::move(name);
    k.icon = icon;
    k.opensWith = std::move(opensWith);
    k.creates = std::move(creates);
    return k;
}

FileKinds built_in() {
    using toolui::Icon;
    return {
        kind("scene", {".scene.json"}, "Scene", Icon::Scene, "scene"),
        kind("prefab", {".prefab.json"}, "Prefab", Icon::Entity, {}, "prefab.save"),
        kind("imageDocument", {".image.json"}, "Layered picture", Icon::Image, "image", "image.create"),
        kind("vector", {".svg"}, "Vector drawing", Icon::Image, "vector"),
        kind("song", {".song.json"}, "Song", Icon::Sound, "music", "music.create"),
        kind("soundDocument", {".sfx.json", ".audio.json"}, "Sound effect", Icon::Sound, "sound"),
        kind("sample", {".wav", ".ogg"}, "Sound", Icon::Sound, "sound"),
        kind("compressedSound", {".mp3", ".qoa"}, "Sound", Icon::Sound),
        kind("vfx", {".vfx.json"}, "Particle effect", Icon::File, "particles"),
        kind("material", {".material.json"}, "Material", Icon::File, "graph"),
        kind("timeline", {".timeline.json"}, "Timeline", Icon::File, "timeline", "timeline.create"),
        kind("voxel", {".voxel.json"}, "Voxel model", Icon::Model, "voxel"),
        kind("level", {".level.json"}, "Level", Icon::Scene, "level"),
        kind("table", {".table.json"}, "Table", Icon::File, "table"),
        kind("dialogue", {".dialogue"}, "Dialogue", Icon::File, "dialogue"),
        kind("modelDocument", {".model.json"}, "Model", Icon::Model, "model"),
        kind("clip3d", {".anim.json"}, "Animation clip", Icon::File, "anim3d"),
        kind("animGraph", {".animgraph.json"}, "Animation graph", Icon::File, "animgraph"),
        kind("picture", {".png", ".jpg", ".jpeg", ".tga", ".bmp"}, "Picture", Icon::Image),
        kind("mesh", {".obj", ".gltf", ".glb"}, "Mesh", Icon::Model),
        kind("script", {".js"}, "Script", Icon::Script),
        kind("font", {".ttf", ".otf"}, "Font", Icon::File),
        kind("video", {".mpg", ".mpeg"}, "Video", Icon::File),
        kind("skyImage", {".hdr", ".exr"}, "HDR picture", Icon::Image),
        kind("geometryCache", {".fageo"}, "Geometry cache", Icon::Model),
    };
}

struct Table {
    std::mutex mutex;
    std::shared_ptr<const FileKinds> kinds = std::make_shared<const FileKinds>(built_in());
    std::uint64_t revision = 1;
};

Table& table() {
    static Table t;
    return t;
}

}  // namespace

std::shared_ptr<const FileKinds> file_kinds() {
    Table& t = table();
    const std::scoped_lock lock(t.mutex);
    return t.kinds;
}

std::uint64_t file_kinds_revision() {
    Table& t = table();
    const std::scoped_lock lock(t.mutex);
    return t.revision;
}

Result<void> add_file_kind(FileKind added) {
    if (added.id.empty())
        return make_error("a file kind has no id", "give it a short name of its own, such as \"note\"");
    if (added.endings.empty())
        return make_error("the file kind '" + added.id + "' has no ending", "add one such as \".note.json\"");
    for (const std::string& end : added.endings)
        if (end.size() < 2 || end.front() != '.' || end != to_lower(end))
            return make_error("the file kind '" + added.id + "' has the ending '" + end + "'",
                              "an ending starts with a dot and is lower case, such as \".note.json\"");
    Table& t = table();
    const std::scoped_lock lock(t.mutex);
    for (const FileKind& k : *t.kinds) {
        if (k.id == added.id)
            return make_error("there is a file kind '" + added.id + "' already", "remove it first, or use another id");
        for (const std::string& end : added.endings)
            if (std::find(k.endings.begin(), k.endings.end(), end) != k.endings.end())
                return make_error("the ending '" + end + "' is of the file kind '" + k.id + "'",
                                  "use an ending of your own, or remove '" + k.id + "' first");
    }
    auto next = std::make_shared<FileKinds>(*t.kinds);
    next->push_back(std::move(added));
    t.kinds = std::move(next);
    ++t.revision;
    return {};
}

bool remove_file_kind(std::string_view id) {
    Table& t = table();
    const std::scoped_lock lock(t.mutex);
    auto next = std::make_shared<FileKinds>(*t.kinds);
    const auto at = std::find_if(next->begin(), next->end(), [&](const FileKind& k) { return k.id == id; });
    if (at == next->end()) return false;
    next->erase(at);
    t.kinds = std::move(next);
    ++t.revision;
    return true;
}

const FileKind* kind_of_file(const FileKinds& kinds, std::string_view path) {
    const FileKind* found = nullptr;
    std::size_t longest = 0;
    for (const FileKind& k : kinds)
        for (const std::string& end : k.endings) {
            if (end.size() <= longest || end.size() > path.size()) continue;
            const std::string_view tail = path.substr(path.size() - end.size());
            if (!std::equal(tail.begin(), tail.end(), end.begin(), [](char a, char b) {
                    return std::tolower(static_cast<unsigned char>(a)) == static_cast<unsigned char>(b);
                }))
                continue;
            found = &k;
            longest = end.size();
        }
    return found;
}

std::string file_type_of(const FileKinds& kinds, std::string_view path) {
    const FileKind* k = kind_of_file(kinds, path);
    return k && !k->type.empty() ? k->type : asset_type_of(path);
}

std::vector<std::string> file_type_filters(const FileKinds& kinds) {
    std::vector<std::string> out = browser_type_filters();
    for (const FileKind& k : kinds)
        if (!k.type.empty() && std::find(out.begin(), out.end(), k.type) == out.end()) out.push_back(k.type);
    return out;
}

}  // namespace fa::editor
