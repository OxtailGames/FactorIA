#include "model_eval_cache.h"

#include <algorithm>
#include <chrono>
#include <cstdint>
#include <cstring>
#include <filesystem>
#include <format>
#include <memory>
#include <mutex>
#include <string_view>
#include <utility>
#include <vector>

#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/import_limits.h"
#include "fa/core/strings.h"
#include "fa/tooling/model_bake.h"
#include "fa/tooling/project_fs.h"

namespace fa::model_eval_cache {

namespace {

namespace stdfs = std::filesystem;

struct File {
    std::string rel;
    std::string hash;  // "" = there is no such file
};

struct Entry {
    std::string key;
    std::vector<File> files;
    std::shared_ptr<const ModelBuild> build;
    std::size_t bytes = 0;
};

struct State {
    std::mutex mutex;
    std::vector<Entry> entries;  // the last used first
    std::size_t hits = 0, misses = 0;
};

State& state() {
    static State s;
    return s;
}

std::string key_of(const std::string& projectDir, const std::string& rel, const Json& json,
                   const ModelKnobValues& knobs, const ModelEvalOptions& options) {
    std::string key = projectDir + '\n' + rel + '\n' + json.dump() + '\n';
    for (const auto& [name, value] : knobs) key += name + '=' + value.dump() + ';';
    key += std::format("\n{};", options.defaultTexelsPerMeter);
    for (const Vec4& c : options.stylePalette) key += std::format("{},{},{},{};", c.x, c.y, c.z, c.w);
    for (const ImportLimitInfo& info : import_limit_table())
        key += std::format("{};", options.importLimits.*info.field);
    if (const ModelUvSplit* split = options.uvSplit.get()) {
        const auto hash = [](const auto& v) { return sha256_hex(v.data(), v.size() * sizeof(*v.data())); };
        key += std::format("\nsplit {} {} {} {} {}", split->vertices, hash(split->indices), hash(split->triParts),
                           hash(split->cut), hash(split->uvs));
    }
    return key;
}

// True when a .glb names no file of its own: every buffer is in it. False when that cannot be told.
bool self_contained_glb(const std::vector<std::uint8_t>& bytes) {
    const auto u32 = [&bytes](std::size_t at) {
        return std::uint32_t(bytes[at]) | std::uint32_t(bytes[at + 1]) << 8 | std::uint32_t(bytes[at + 2]) << 16 |
               std::uint32_t(bytes[at + 3]) << 24;
    };
    if (bytes.size() < 20 || std::memcmp(bytes.data(), "glTF", 4) != 0 || u32(16) != 0x4E4F534Au) return false;
    const std::size_t length = u32(12);
    if (length > bytes.size() - 20) return false;
    const auto json = parse_json(std::string_view(reinterpret_cast<const char*>(bytes.data()) + 20, length), "glb");
    if (!json.ok() || !json->is_object()) return false;
    const auto buffers = json->find("buffers");
    if (buffers == json->end()) return true;
    if (!buffers->is_array()) return false;
    for (const Json& buffer : *buffers) {
        if (!buffer.is_object()) return false;
        const auto uri = buffer.find("uri");
        if (uri != buffer.end() && (!uri->is_string() || !starts_with(uri->get<std::string>(), "data:"))) return false;
    }
    return true;
}

std::string hash_of(const std::string& rel) {
    const auto bytes = fs::read_bytes(rel);
    return bytes.ok() ? sha256_hex(bytes->data(), bytes->size()) : std::string();
}

bool unchanged(const std::vector<File>& files) {
    return std::all_of(files.begin(), files.end(), [](const File& f) { return hash_of(f.rel) == f.hash; });
}

// The files a build read, as they are now. False when they cannot all be told, or one was written after `before`: the build
// may then be of other content than what is on disk.
bool files_of(const std::string& projectDir, const ModelBuild& build, stdfs::file_time_type before,
              std::vector<File>& out) {
    for (const std::string& rel : build.inputs) {
        const std::string lower = to_lower(rel);
        if (ends_with(lower, ".gltf")) return false;
        const auto path = resolve_project_path(projectDir, rel);
        if (!path.ok()) return false;
        std::error_code ec;
        const auto written = stdfs::last_write_time(*path, ec);
        if (!ec && written >= before) return false;
        const auto bytes = fs::read_bytes(rel);
        if (bytes.ok() && ends_with(lower, ".glb") && !self_contained_glb(*bytes)) return false;
        out.push_back({rel, bytes.ok() ? sha256_hex(bytes->data(), bytes->size()) : std::string()});
    }
    return true;
}

std::size_t size_of(const ModelBuild& build) {
    const MeshData& d = build.data;
    const std::size_t floats = d.positions.size() + d.normals.size() + d.uvs.size() + d.uvs1.size() +
                               d.tangents.size() + d.colors.size() + d.windData.size();
    std::size_t bytes = floats * sizeof(float) + d.indices.size() * sizeof(std::uint32_t);
    if (const ModelUvSplit* s = build.uvSplit.get())
        bytes += (s->indices.size() + s->triParts.size() + s->cut.size()) * sizeof(std::uint32_t) +
                 s->uvs.size() * sizeof(Vec2);
    return bytes;
}

}  // namespace

Result<ModelBuild> evaluate(const std::string& projectDir, const std::string& rel, const Json& json,
                            const ModelKnobValues& knobs, const ModelDoc& doc,
                            std::shared_ptr<const ModelUvSplit> uvSplit) {
    ModelEvalOptions options = model_project_eval_options(projectDir);
    options.uvSplit = std::move(uvSplit);
    if (!json.is_object()) return evaluate_model(doc, options);  // no content to know the document by
    const std::string key = key_of(projectDir, rel, json, knobs, options);
    State& s = state();
    std::shared_ptr<const ModelBuild> held;
    std::vector<File> heldFiles;
    {
        std::lock_guard lock(s.mutex);
        for (const Entry& e : s.entries)
            if (e.key == key) {
                held = e.build;
                heldFiles = e.files;
            }
    }
    // the files are read outside the lock
    if (held && unchanged(heldFiles)) {
        {
            std::lock_guard lock(s.mutex);
            ++s.hits;
            const auto it =
                std::find_if(s.entries.begin(), s.entries.end(), [&key](const Entry& e) { return e.key == key; });
            if (it != s.entries.end()) std::rotate(s.entries.begin(), it, it + 1);
        }
        return ModelBuild(*held);  // `held` keeps it alive, whatever another call drops meanwhile
    }

    // file times are coarse (2 s on some file systems): a file written in the last moments is not trusted
    const auto before = stdfs::file_time_type::clock::now() - std::chrono::seconds(2);
    auto built = evaluate_model(doc, options);
    Entry entry;
    const bool keep = built.ok() && size_of(*built) <= kMaxBytes && files_of(projectDir, *built, before, entry.files);
    if (keep) {
        entry.key = key;
        entry.bytes = size_of(*built);
        entry.build = std::make_shared<const ModelBuild>(*built);
    }
    std::lock_guard lock(s.mutex);
    ++s.misses;
    std::erase_if(s.entries, [&key](const Entry& e) { return e.key == key; });
    if (keep) {
        s.entries.insert(s.entries.begin(), std::move(entry));
        std::size_t total = 0, n = 0;
        while (n < s.entries.size() && n < kEntries && total + s.entries[n].bytes <= kMaxBytes)
            total += s.entries[n++].bytes;
        s.entries.resize(n);
    }
    return built;
}

Stats stats() {
    State& s = state();
    std::lock_guard lock(s.mutex);
    return {s.hits, s.misses, s.entries.size()};
}

void clear() {
    State& s = state();
    std::lock_guard lock(s.mutex);
    s.entries.clear();
}

}  // namespace fa::model_eval_cache
