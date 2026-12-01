// The project's import limits against what a glTF file says about itself (M151.2), read from the JSON BEFORE cgltf parses it:
// cgltf allocates arrays for the counts the file declares and truncates a "count": 5000.5 to 5000 (or wraps a huge one), so the
// check looks at the JSON text itself.
#include <algorithm>
#include <cstdint>
#include <cstring>
#include <format>
#include <initializer_list>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/import_limits.h"
#include "fa/core/json.h"
#include "fa/scene/gltf_file.h"

namespace fa {

namespace {

constexpr std::uint64_t kJsonChunk = 0x4E4F534Au;  // "JSON"

std::uint32_t read_le32(const std::uint8_t* p) {
    return std::uint32_t(p[0]) | std::uint32_t(p[1]) << 8 | std::uint32_t(p[2]) << 16 | std::uint32_t(p[3]) << 24;
}

// The JSON text of a .gltf (the whole file) or of a .glb (its first chunk). Empty when a .glb is cut short: cgltf says so.
std::string_view json_text_of(const std::uint8_t* bytes, std::size_t size) {
    if (size >= 20 && std::memcmp(bytes, "glTF", 4) == 0) {
        const std::uint64_t length = read_le32(bytes + 12);
        if (read_le32(bytes + 16) != kJsonChunk || length > size - 20) return {};
        return {reinterpret_cast<const char*>(bytes) + 20, std::size_t(length)};
    }
    return {reinterpret_cast<const char*>(bytes), size};
}

// `object[key]` or null (no copy).
const Json* member(const Json& object, const char* key) {
    if (!object.is_object()) return nullptr;
    auto it = object.find(key);
    return it == object.end() ? nullptr : &*it;
}

Error not_whole(std::string_view path, const std::string& pointer, const Json& value) {
    return make_error(
        std::format("'{}': {} is {}, not a whole number of 0 or more (a count, an offset or a byte size is an integer; "
                    "cgltf would truncate or wrap it)",
                    path, pointer, value.dump()),
        "Write it without a decimal point or exponent, for example 5000, or export the model again from the tool that "
        "made it.");
}

// `object[key]` as a whole number. Absent: nullopt. Present but not an integer of 0 or more: the error above.
Result<std::optional<std::uint64_t>> whole(const Json& object, const char* key, const std::string& pointer,
                                           std::string_view path) {
    if (!object.is_object()) return std::optional<std::uint64_t>();
    auto it = object.find(key);
    if (it == object.end()) return std::optional<std::uint64_t>();
    if (!it->is_number_unsigned()) return not_whole(path, pointer + "/" + key, *it);  // 5000.0, 5000.5, -1, "5"
    return std::optional<std::uint64_t>(it->get<std::uint64_t>());
}

// Every whole-number field of the glTF arrays that holds a count, an offset or a size is refused when it is not one, and
// bounded by the limit that fits it. `limit` null: only the integer check.
struct Field {
    const char* key;
    ImportLimit limit;
    bool bounded;
};

Result<void> check_array(const Json& root, const char* array, std::initializer_list<Field> fields,
                         std::string_view path, const ImportLimits& limits) {
    auto it = root.find(array);
    if (it == root.end() || !it->is_array()) return {};
    if (auto r =
            check_import_limit(limits, ImportLimit::Nodes, it->size(), path, std::format("{} {}", it->size(), array));
        !r.ok())
        return r;
    for (std::size_t i = 0; i < it->size(); ++i) {
        const std::string pointer = std::format("/{}/{}", array, i);
        for (const Field& f : fields) {
            auto v = whole((*it)[i], f.key, pointer, path);
            if (!v.ok()) return v.error();
            if (!v->has_value()) continue;
            if (f.bounded)
                if (auto r =
                        check_import_limit(limits, f.limit, **v, path, std::format("{}/{} = {}", pointer, f.key, **v));
                    !r.ok())
                    return r;
        }
    }
    return {};
}

}  // namespace

Result<void> gltf_check_limits(const std::uint8_t* bytes, std::size_t size, std::string_view path,
                               const ImportLimits& limits) {
    if (auto r = check_import_limit(limits, ImportLimit::FileBytes, size, path, std::format("{} bytes", size)); !r.ok())
        return r;
    const std::string_view text = json_text_of(bytes, size);
    if (text.empty()) return {};
    const Json root = parse_json_lenient(text);
    if (!root.is_object()) return {};  // cgltf refuses what is not a glTF, with its own message

    // The arrays of the file, each against maxNodes, and the whole-number fields inside them.
    for (const char* array :
         {"nodes", "meshes", "materials", "images", "skins", "animations", "textures", "samplers", "scenes", "cameras"})
        if (auto r = check_array(root, array, {}, path, limits); !r.ok()) return r;
    // The buffers: byteLength a whole number, and (for a buffer that is a file or the GLB chunk) bounded by maxFileBytes, all together
    // by maxDecompressedBytes. A base64 data URI buffer is left to gltf_check_buffer_sizes, which compares its declared size with
    // the data it holds, so its size is already at most the file's own.
    std::uint64_t bufferBytes = 0;
    if (const Json* list = member(root, "buffers"); list && list->is_array()) {
        if (auto r = check_import_limit(limits, ImportLimit::Nodes, list->size(), path,
                                        std::format("{} buffers", list->size()));
            !r.ok())
            return r;
        for (std::size_t i = 0; i < list->size(); ++i) {
            const Json& buffer = (*list)[i];
            auto length = whole(buffer, "byteLength", std::format("/buffers/{}", i), path);
            if (!length.ok()) return length.error();
            const Json* uri = member(buffer, "uri");
            if (!length->has_value() || (uri && uri->is_string() && uri->get<std::string>().rfind("data:", 0) == 0))
                continue;
            if (auto r = check_import_limit(limits, ImportLimit::FileBytes, **length, path,
                                            std::format("/buffers/{}/byteLength = {}", i, **length));
                !r.ok())
                return r;
            bufferBytes = **length > UINT64_MAX - bufferBytes ? UINT64_MAX : bufferBytes + **length;
        }
    }
    if (auto r = check_import_limit(limits, ImportLimit::DecompressedBytes, bufferBytes, path,
                                    std::format("/buffers hold {} bytes in all", bufferBytes));
        !r.ok())
        return r;
    if (auto r = check_array(root, "bufferViews",
                             {{"byteLength", ImportLimit::FileBytes, true},
                              {"byteOffset", ImportLimit::FileBytes, true},
                              {"byteStride", ImportLimit::FileBytes, true}},
                             path, limits);
        !r.ok())
        return r;
    if (auto r = check_array(root, "accessors",
                             {{"count", ImportLimit::Vertices, true}, {"byteOffset", ImportLimit::FileBytes, true}},
                             path, limits);
        !r.ok())
        return r;
    // The sparse blocks of the accessors hold counts and offsets too.
    if (const Json* list = member(root, "accessors"); list && list->is_array()) {
        for (std::size_t i = 0; i < list->size(); ++i) {
            const Json* sparse = member((*list)[i], "sparse");
            if (!sparse || !sparse->is_object()) continue;
            const std::string pointer = std::format("/accessors/{}/sparse", i);
            auto count = whole(*sparse, "count", pointer, path);
            if (!count.ok()) return count.error();
            if (count->has_value())
                if (auto r = check_import_limit(limits, ImportLimit::Vertices, **count, path,
                                                std::format("{}/count = {}", pointer, **count));
                    !r.ok())
                    return r;
            for (const char* part : {"indices", "values"}) {
                const Json* block = member(*sparse, part);
                if (!block) continue;
                auto offset = whole(*block, "byteOffset", pointer + "/" + part, path);
                if (!offset.ok()) return offset.error();
            }
        }
    }

    // The vertices the file puts in the world: a node that uses a mesh adds every POSITION of its primitives, so ten thousand
    // nodes sharing one big mesh count ten thousand times (the readers build a copy per node).
    auto meshes = root.find("meshes"), nodes = root.find("nodes"), accessors = root.find("accessors");
    if (meshes == root.end() || nodes == root.end() || accessors == root.end() || !meshes->is_array() ||
        !nodes->is_array() || !accessors->is_array())
        return {};
    std::vector<std::uint64_t> perMesh(meshes->size(), 0);
    for (std::size_t m = 0; m < meshes->size(); ++m) {
        const Json* primitives = member((*meshes)[m], "primitives");
        if (!primitives || !primitives->is_array()) continue;
        for (const Json& prim : *primitives) {
            const Json* attributes = member(prim, "attributes");
            const Json* position = attributes ? member(*attributes, "POSITION") : nullptr;
            if (!position || !position->is_number_unsigned() || position->get<std::uint64_t>() >= accessors->size())
                continue;
            const Json* count = member((*accessors)[position->get<std::size_t>()], "count");
            if (count && count->is_number_unsigned())
                perMesh[m] += std::min<std::uint64_t>(count->get<std::uint64_t>(), UINT64_C(1) << 53);
        }
    }
    std::uint64_t vertices = 0;
    bool stopped = false;
    for (const Json& node : *nodes) {
        const Json* mesh = member(node, "mesh");
        if (!mesh || !mesh->is_number_unsigned() || mesh->get<std::uint64_t>() >= perMesh.size()) continue;
        const std::uint64_t add = perMesh[mesh->get<std::size_t>()];
        vertices = add > UINT64_MAX - vertices ? UINT64_MAX : vertices + add;
        if (vertices > import_limit_value(limits, ImportLimit::Vertices)) {  // already over: no need to add the rest
            stopped = true;
            break;
        }
    }
    return check_import_limit(limits, ImportLimit::Vertices, vertices, path,
                              std::format("{}{} vertices (the POSITIONs of every node that uses a mesh)",
                                          stopped ? "at least " : "", vertices));
}

}  // namespace fa
