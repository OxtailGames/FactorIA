// assets.optimize_skin: a .glb or .gltf rewritten so that its skin costs less. Vertices keep their heaviest joints
// (renormalised), and joints that no vertex follows and nothing names leave the skin (their nodes stay, so animations and
// attachments are untouched). assets.import does the same with its "skin" setting. docs/assets/ASSETS_SKIN.md.
#include <cgltf.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <format>
#include <map>
#include <memory>
#include <set>
#include <string>
#include <tuple>
#include <vector>

#include "assets_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/strings.h"
#include "fa/scene/gltf_file.h"
#include "fa/scene/mesh_geometry.h"
#include "fa/scene/skeleton.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

constexpr int kSets = 4;  // JOINTS_0..3 are read, as the loader does
constexpr std::uint32_t kGlbMagic = 0x46546C67u, kJsonChunk = 0x4E4F534Au, kBinChunk = 0x004E4942u;
constexpr std::size_t kListed = 200;  // names listed per skin; the counts are always whole

std::uint32_t le32_at(const std::vector<std::uint8_t>& b, std::size_t at) {
    return std::uint32_t(b[at]) | (std::uint32_t(b[at + 1]) << 8) | (std::uint32_t(b[at + 2]) << 16) |
           (std::uint32_t(b[at + 3]) << 24);
}

void put32(std::vector<std::uint8_t>& out, std::uint32_t v) {
    for (int i = 0; i < 4; ++i) out.push_back(std::uint8_t(v >> (8 * i)));
}

void put_bytes(std::vector<std::uint8_t>& out, std::uint32_t v, int bytes) {
    for (int i = 0; i < bytes; ++i) out.push_back(std::uint8_t(v >> (8 * i)));
}

void put_float(std::vector<std::uint8_t>& out, float f) {
    std::uint32_t v = 0;
    std::memcpy(&v, &f, sizeof(v));
    put32(out, v);
}

// Extensions whose data this rewrite keeps right: none of them holds an accessor or buffer view index that it would
// have to renumber (EXT_mesh_gpu_instancing does, and is followed).
bool known_extension(const std::string& name) {
    static const std::set<std::string> plain{
        "KHR_lights_punctual", "KHR_mesh_quantization",   "KHR_xmp_json_ld",     "EXT_texture_webp",
        "MSFT_texture_dds",    "EXT_mesh_gpu_instancing", "KHR_node_visibility", "VRM"};
    return plain.contains(name) || starts_with(name, "KHR_materials_") || starts_with(name, "KHR_texture_") ||
           starts_with(name, "VRMC_");
}

struct CgltfFree {
    void operator()(cgltf_data* d) const { cgltf_free(d); }
};

// ---- the names something uses -------------------------------------------------------------------------------------

void use_name(std::map<std::string, std::string>& out, const std::string& text, const std::string& why) {
    if (text.empty() || text.size() > 256) return;
    out.try_emplace(text, why);
    if (text.find('/') != std::string::npos)  // a bone path: each of its parts
        for (const std::string& part : split(text, '/'))
            if (!part.empty()) out.try_emplace(part, why);
}

void use_strings(std::map<std::string, std::string>& out, const Json& v, const std::string& why, int depth) {
    if (depth > 64) return;
    if (v.is_string()) use_name(out, v.get<std::string>(), why);
    if (v.is_object())
        for (const auto& [key, value] : v.items()) use_strings(out, value, why, depth + 1);
    if (v.is_array())
        for (const Json& value : v) use_strings(out, value, why, depth + 1);
}

// The string literals of a script (comments skipped; a quote left open ends with its line).
void use_literals(std::map<std::string, std::string>& out, const std::string& js, const std::string& why) {
    for (std::size_t i = 0; i < js.size(); ++i) {
        const char c = js[i];
        if (c == '/' && i + 1 < js.size() && js[i + 1] == '/') {
            i = js.find('\n', i);
            if (i == std::string::npos) return;
        } else if (c == '/' && i + 1 < js.size() && js[i + 1] == '*') {
            i = js.find("*/", i + 2);
            if (i == std::string::npos) return;
            ++i;
        } else if (c == '"' || c == '\'' || c == '`') {
            std::string text;
            std::size_t at = i + 1;
            while (at < js.size() && js[at] != c && (c == '`' || js[at] != '\n')) {
                if (js[at] == '\\' && at + 1 < js.size()) ++at;
                text += js[at++];
            }
            use_name(out, text, why);
            i = at;
        }
    }
}

// Whether clip channel values differ from the node's own transform anywhere.
bool moves(const cgltf_animation_channel& ch) {
    const cgltf_node& n = *ch.target_node;
    const cgltf_accessor* out = ch.sampler ? ch.sampler->output : nullptr;
    if (!out || out->is_sparse || !out->buffer_view) return true;  // not readable here: taken as moving
    const bool rotation = ch.target_path == cgltf_animation_path_type_rotation;
    std::array<float, 4> rest{0, 0, 0, 0};
    if (ch.target_path == cgltf_animation_path_type_translation && n.has_translation)
        std::copy_n(n.translation, 3, rest.begin());
    else if (ch.target_path == cgltf_animation_path_type_scale)
        rest = n.has_scale ? std::array<float, 4>{n.scale[0], n.scale[1], n.scale[2], 0}
                           : std::array<float, 4>{1, 1, 1, 0};
    else if (rotation)
        rest = n.has_rotation ? std::array<float, 4>{n.rotation[0], n.rotation[1], n.rotation[2], n.rotation[3]}
                              : std::array<float, 4>{0, 0, 0, 1};
    const bool cubic = ch.sampler->interpolation == cgltf_interpolation_type_cubic_spline;
    const std::size_t width = rotation ? 4 : 3;
    for (cgltf_size i = 0; i < out->count; ++i) {
        float v[4] = {0, 0, 0, 0};
        if (!cgltf_accessor_read_float(out, i, v, width)) return true;
        const bool tangent = cubic && i % 3 != 1;
        if (tangent) {
            for (std::size_t k = 0; k < width; ++k)
                if (std::abs(v[k]) > 1e-4f) return true;
        } else if (rotation) {
            float dot = 0;
            for (int k = 0; k < 4; ++k) dot += v[k] * rest[std::size_t(k)];
            if (!(std::abs(dot) > 1.0f - 1e-6f)) return true;
        } else {
            for (std::size_t k = 0; k < width; ++k)
                if (!(std::abs(v[k] - rest[k]) <= 1e-4f)) return true;
        }
    }
    return false;
}

// Node indices that VRM's extensions name (humanoid bones, spring chains, colliders).
void vrm_nodes(const Json& v, bool named, std::set<std::size_t>& out, int depth) {
    if (depth > 64) return;
    if (named && v.is_number_unsigned()) out.insert(v.get<std::size_t>());
    if (v.is_object())
        for (const auto& [key, value] : v.items())
            vrm_nodes(value, key == "node" || key == "bone" || key == "bones" || key == "center", out, depth + 1);
    if (v.is_array())
        for (const Json& value : v) vrm_nodes(value, named, out, depth + 1);
}

// ---- vertices -----------------------------------------------------------------------------------------------------

struct Pair {
    cgltf_uint joint = 0;
    float weight = 0;
};

struct SkinArrays {
    int sets = 0;                       // 0: left as it is
    std::vector<std::uint32_t> joints;  // sets * 4 per vertex, the source's skin indices
    std::vector<float> weights;
};

struct Reduction {
    std::size_t vertices = 0;   // vertices that lost a joint
    int before = 0, after = 0;  // the most joints of one vertex
    double lost = 0;            // the largest share of weight a vertex lost
};

// ---- the output document ------------------------------------------------------------------------------------------

struct NewData {
    Json& doc;
    std::map<std::size_t, std::vector<std::uint8_t>> views;  // bufferViews whose bytes are new

    std::size_t accessor(std::vector<std::uint8_t> bytes, int componentType, const char* type, std::size_t count,
                         bool normalized) {
        const std::size_t view = doc["bufferViews"].size();
        doc["bufferViews"].push_back(Json::object({{"buffer", 0}, {"byteOffset", 0}, {"byteLength", bytes.size()}}));
        views[view] = std::move(bytes);
        Json a =
            Json::object({{"bufferView", view}, {"componentType", componentType}, {"count", count}, {"type", type}});
        if (normalized) a["normalized"] = true;
        doc["accessors"].push_back(std::move(a));
        return doc["accessors"].size() - 1;
    }
};

// Calls f on every accessor index the document holds.
template <class F>
void each_accessor_ref(Json& doc, F&& f) {
    auto ref = [&](Json& j) {
        if (j.is_number_unsigned()) f(j);
    };
    auto member = [&](Json& o, const char* key) {
        if (o.is_object() && o.contains(key)) ref(o[key]);
    };
    auto values = [&](Json& o) {
        if (o.is_object())
            for (auto& [key, value] : o.items()) ref(value);
    };
    if (doc.contains("meshes"))
        for (Json& mesh : doc["meshes"])
            if (mesh.is_object() && mesh.contains("primitives"))
                for (Json& p : mesh["primitives"]) {
                    if (!p.is_object()) continue;
                    if (p.contains("attributes")) values(p["attributes"]);
                    member(p, "indices");
                    if (p.contains("targets"))
                        for (Json& t : p["targets"]) values(t);
                }
    if (doc.contains("skins"))
        for (Json& s : doc["skins"]) member(s, "inverseBindMatrices");
    if (doc.contains("animations"))
        for (Json& a : doc["animations"])
            if (a.is_object() && a.contains("samplers"))
                for (Json& s : a["samplers"]) {
                    member(s, "input");
                    member(s, "output");
                }
    if (doc.contains("nodes"))
        for (Json& n : doc["nodes"])
            if (n.is_object() && n.contains("extensions") && n["extensions"].is_object() &&
                n["extensions"].contains("EXT_mesh_gpu_instancing")) {
                Json& e = n["extensions"]["EXT_mesh_gpu_instancing"];
                if (e.is_object() && e.contains("attributes")) values(e["attributes"]);
            }
}

// Calls f on every buffer view index the document holds.
template <class F>
void each_view_ref(Json& doc, F&& f) {
    auto member = [&](Json& o) {
        if (o.is_object() && o.contains("bufferView") && o["bufferView"].is_number_unsigned()) f(o["bufferView"]);
    };
    if (doc.contains("accessors"))
        for (Json& a : doc["accessors"]) {
            member(a);
            if (a.is_object() && a.contains("sparse") && a["sparse"].is_object())
                for (const char* part : {"indices", "values"})
                    if (a["sparse"].contains(part)) member(a["sparse"][part]);
        }
    if (doc.contains("images"))
        for (Json& image : doc["images"]) member(image);
}

// Removes the entries of `list` named by `candidates` that `refs` no longer finds, and renumbers the references.
template <class Refs>
void collect(Json& doc, const char* list, const std::set<std::size_t>& candidates, Refs&& refs,
             std::vector<std::size_t>& origin) {
    std::set<std::size_t> used;
    refs(doc, [&](Json& j) { used.insert(j.get<std::size_t>()); });
    std::vector<std::size_t> to(doc[list].size(), 0);
    Json kept = Json::array();
    origin.clear();
    for (std::size_t i = 0; i < doc[list].size(); ++i) {
        if (candidates.contains(i) && !used.contains(i)) continue;
        to[i] = kept.size();
        kept.push_back(doc[list][i]);
        origin.push_back(i);
    }
    refs(doc, [&](Json& j) {
        const std::size_t i = j.get<std::size_t>();
        if (i < to.size()) j = to[i];
    });
    doc[list] = std::move(kept);
}

}  // namespace

SkinOptimize skin_optimize_setting(const char* command, const Json& v, const std::string& pointer) {
    SkinOptimize out;
    if (v.is_null()) return out;
    if (!v.is_object())
        arg_error(command, pointer, "must be an object, got " + describe_json_value(v),
                  "Example: {\"maxInfluences\": 4, \"pruneJoints\": true}.");
    check_arg_keys(command, v, pointer, {"maxInfluences", "pruneJoints"});
    if (v.contains("maxInfluences") && !v["maxInfluences"].is_null()) {
        const Json& n = v["maxInfluences"];
        const double k = n.is_number() ? n.get<double>() : 0.0;
        if (!(k >= 1 && k <= kSkinMaxInfluences) || k != std::floor(k))
            arg_error(
                command, pointer + "/maxInfluences",
                std::format("must be a whole number from 1 to {}, got {}", kSkinMaxInfluences, describe_json_value(n)),
                "4 is what phones and the web are budgeted for.");
        out.maxInfluences = int(k);
    }
    if (v.contains("pruneJoints") && !v["pruneJoints"].is_null()) {
        if (!v["pruneJoints"].is_boolean())
            arg_error(command, pointer + "/pruneJoints",
                      "must be true or false, got " + describe_json_value(v["pruneJoints"]),
                      "true drops the joints nothing needs.");
        out.pruneJoints = v["pruneJoints"].get<bool>();
    }
    return out;
}

// The one place that says which node names are in use, so that pruning never drops a joint something names: every string
// of every .json document of the project (a component's bone, socket, IK or spring field, a clip track, a chain) and
// every string literal of its scripts. A rig document's own bone definitions are not a use.
std::map<std::string, std::string> skin_names_in_use(const std::string& projectDir) {
    constexpr std::uintmax_t kFileBytes = 32u << 20, kTotalBytes = 512u << 20;
    std::map<std::string, std::string> out;
    const stdfs::path root = fs::path_from_utf8(projectDir);
    std::vector<stdfs::path> files;
    std::error_code ec;
    for (stdfs::recursive_directory_iterator it(root, stdfs::directory_options::skip_permission_denied, ec), end;
         !ec && it != end; it.increment(ec)) {
        const std::string name = fs::path_to_utf8(it->path().filename());
        if (it->is_directory(ec)) {
            if (starts_with(name, ".") || (it.depth() == 0 && (name == "build" || name == "export")))
                it.disable_recursion_pending();
            continue;
        }
        const std::string ext = to_lower(fs::path_to_utf8(it->path().extension()));
        if (ext == ".json" || ext == ".js" || ext == ".mjs") files.push_back(it->path());
    }
    if (ec)
        fail("failed", "assets.optimize_skin: cannot read the project's folders: " + ec.message() + ".",
             "Joints are only pruned when every document and script can be read.");
    std::sort(files.begin(), files.end());
    std::uintmax_t total = 0;
    for (const stdfs::path& file : files) {
        const std::string rel = fs::path_to_utf8(file.lexically_relative(root));
        const std::uintmax_t size = stdfs::file_size(file, ec);
        total += ec ? 0 : size;
        const auto text = ec || size > kFileBytes || total > kTotalBytes ? std::optional<std::string>()
                                                                         : tooling_detail::read_file(file);
        if (!text)
            fail("failed", "assets.optimize_skin: cannot read '" + rel + "' to see which joints it names.",
                 "Joints are only pruned when every .json, .js and .mjs of the project can be read (32 MB each, 512 MB "
                 "in "
                 "all): move the file out of the project, or leave pruneJoints out.");
        const std::string why = "named in " + rel;
        if (const std::string lower = to_lower(rel); ends_with(lower, ".js") || ends_with(lower, ".mjs")) {
            use_literals(out, *text, why);
            continue;
        }
        auto doc = parse_json(*text, rel);
        if (!doc.ok()) {
            use_literals(out, *text, why);  // broken JSON: its quoted words still count
            continue;
        }
        if (ends_with(to_lower(rel), ".rig.json") && doc->is_object() && doc->contains("bones") &&
            (*doc)["bones"].is_array())
            for (Json& bone : (*doc)["bones"])
                if (bone.is_object()) {
                    bone.erase("name");
                    bone.erase("parent");
                }
        use_strings(out, *doc, why, 0);
    }
    return out;
}

Result<SkinOptimizeOutput> optimize_skin_file(const std::vector<std::uint8_t>& bytes, const std::string& rel,
                                              const std::string& binName, const SkinOptimize& options,
                                              const std::map<std::string, std::string>& inUse,
                                              const ImportLimits& limits, const SkinSidecars& sidecar) {
    const auto refuse = [&](const std::string& why, const std::string& hint) {
        return make_error("'" + rel + "': " + why, hint);
    };
    if (auto fit = gltf_check_limits(bytes.data(), bytes.size(), rel, limits); !fit.ok()) return fit.error();
    const bool binary = bytes.size() >= 4 && le32_at(bytes, 0) == kGlbMagic;
    std::string text;
    if (binary) {
        if (bytes.size() < 20 || le32_at(bytes, 16) != kJsonChunk || le32_at(bytes, 12) > bytes.size() - 20)
            return refuse("it has no readable JSON chunk.", "Export the model again as glTF 2.0.");
        text.assign(reinterpret_cast<const char*>(bytes.data()) + 20, le32_at(bytes, 12));
    } else {
        text.assign(bytes.begin(), bytes.end());
    }
    auto parsed = parse_json(text, rel);
    if (!parsed.ok()) return parsed.error();
    Json doc = std::move(*parsed);
    if (!doc.is_object()) return refuse("it is not a glTF document.", "Export the model again as glTF 2.0.");
    if (doc.contains("extensionsUsed") && doc["extensionsUsed"].is_array())
        for (const Json& e : doc["extensionsUsed"])
            if (e.is_string() && !known_extension(e.get<std::string>()))
                return refuse("it uses " + e.get<std::string>() + ", which this rewrite would not keep right.",
                              "Export the model without that extension (compression is applied by `factoria export`).");

    cgltf_options copts{};
    cgltf_data* raw = nullptr;
    if (cgltf_parse(&copts, bytes.data(), bytes.size(), &raw) != cgltf_result_success)
        return refuse("it is not a glTF file that can be read.", "Check it with assets.validate_model.");
    const std::unique_ptr<cgltf_data, CgltfFree> data(raw);
    if (auto ok = gltf_check_buffer_sizes(data.get(), rel); !ok.ok()) return ok.error();
    std::map<std::string, std::vector<std::uint8_t>> external;  // several buffers may name one file: it is read once
    for (cgltf_size i = 0; i < data->buffers_count; ++i) {
        cgltf_buffer& b = data->buffers[i];
        if (!b.uri || starts_with(b.uri, "data:")) continue;
        std::string uri = b.uri;
        uri.resize(cgltf_decode_uri(uri.data()));
        auto file = external.find(uri);
        if (file == external.end())
            if (auto read = sidecar(uri)) file = external.emplace(uri, std::move(*read)).first;
        if (file == external.end() || file->second.size() < b.size)
            return refuse("its buffer '" + uri + "' is missing or shorter than it says.",
                          "Copy the .bin next to the .gltf.");
        b.data = file->second.data();
        b.data_free_method = cgltf_data_free_method_none;
    }
    if (cgltf_load_buffers(&copts, data.get(), nullptr) != cgltf_result_success)
        return refuse("its buffers cannot be read.", "Check it with assets.validate_model.");
    if (auto ok = gltf_check(data.get(), rel); !ok.ok()) return ok.error();

    // ---- which skins each mesh is bound to ----
    std::map<const cgltf_mesh*, std::set<const cgltf_skin*>> meshSkins;
    for (cgltf_size i = 0; i < data->nodes_count; ++i)
        if (data->nodes[i].mesh && data->nodes[i].skin) meshSkins[data->nodes[i].mesh].insert(data->nodes[i].skin);
    std::map<const cgltf_skin*, std::string> wholeBecause;  // skins whose joints cannot be renumbered
    for (const auto& [mesh, skins] : meshSkins)
        if (skins.size() > 1)
            for (const cgltf_skin* s : skins) wholeBecause[s] = "one mesh is drawn with several skins";

    // ---- vertices: the joints each follows afterwards ----
    Reduction red;
    std::vector<std::vector<char>> weighted(data->skins_count);
    for (cgltf_size s = 0; s < data->skins_count; ++s) weighted[s].assign(data->skins[s].joints_count, 0);
    struct Prim {
        std::size_t mesh = 0, primitive = 0;
        const cgltf_skin* skin = nullptr;
        SkinArrays out;
        int sourceSets = 0;
        int jointType = 5121, weightType = 5126;
        bool reduced = false;
        std::size_t same = SIZE_MAX;  // the entry of `prims` with these very accessors and skin, which holds the arrays
    };
    std::vector<Prim> prims;
    // The materials of one mesh often share its vertices: read, counted and written once.
    using Source = std::tuple<std::array<const cgltf_accessor*, kSets>, std::array<const cgltf_accessor*, kSets>,
                              const cgltf_skin*>;
    std::map<Source, std::size_t> sources;
    std::set<std::pair<const cgltf_accessor*, const cgltf_accessor*>> counted;
    std::size_t work = 0;
    for (cgltf_size m = 0; m < data->meshes_count; ++m) {
        const auto bound = meshSkins.find(&data->meshes[m]);
        if (bound == meshSkins.end()) continue;
        for (cgltf_size p = 0; p < data->meshes[m].primitives_count; ++p) {
            const cgltf_primitive& prim = data->meshes[m].primitives[p];
            std::array<const cgltf_accessor*, kSets> js{}, ws{};
            for (cgltf_size a = 0; a < prim.attributes_count; ++a) {
                const cgltf_attribute& at = prim.attributes[a];
                if (at.index < 0 || at.index >= kSets) continue;
                if (at.type == cgltf_attribute_type_joints) js[std::size_t(at.index)] = at.data;
                if (at.type == cgltf_attribute_type_weights) ws[std::size_t(at.index)] = at.data;
            }
            int sets = 0;
            while (sets < kSets && js[sets] && ws[sets]) ++sets;
            if (sets == 0) continue;
            const std::string where = std::format("/meshes/{}/primitives/{}", std::size_t(m), std::size_t(p));
            const cgltf_size vertices = js[0]->count;
            for (int s = 0; s < sets; ++s)
                if (js[s]->is_sparse || ws[s]->is_sparse || js[s]->type != cgltf_type_vec4 ||
                    ws[s]->type != cgltf_type_vec4 || js[s]->count != vertices || ws[s]->count != vertices)
                    return refuse(where + " has sparse or mismatched JOINTS / WEIGHTS attributes.",
                                  "Export the model again with plain skin attributes.");
            const bool firstUse = counted.insert({js[0], ws[0]}).second;
            if (firstUse) work += vertices;
            if (work > limits.maxVertices)
                return refuse("its skinned primitives hold over importLimits.maxVertices vertices.",
                              "Raise importLimits.maxVertices in factoria.json.");
            for (const cgltf_skin* skin : bound->second) {
                const std::size_t index = std::size_t(skin - data->skins);
                Prim out;
                out.mesh = std::size_t(m);
                out.primitive = std::size_t(p);
                out.skin = skin;
                out.sourceSets = sets;
                if (const auto [at, added] = sources.try_emplace(Source{js, ws, skin}, prims.size()); !added) {
                    out.same = at->second;
                    prims.push_back(std::move(out));
                    continue;
                }
                const int k = options.maxInfluences;
                out.out.sets = k > 0 ? std::min(sets, (k + 3) / 4) : sets;
                const std::size_t slots = std::size_t(out.out.sets) * 4;
                out.out.joints.assign(std::size_t(vertices) * slots, 0);
                out.out.weights.assign(std::size_t(vertices) * slots, 0.0f);
                for (int s = 0; s < sets; ++s)
                    if (js[s]->component_type == cgltf_component_type_r_16u) out.jointType = 5123;
                if (ws[0]->component_type == cgltf_component_type_r_8u) out.weightType = 5121;
                if (ws[0]->component_type == cgltf_component_type_r_16u) out.weightType = 5123;
                for (cgltf_size v = 0; v < vertices; ++v) {
                    std::array<Pair, kSets * 4> source{}, merged{};
                    int count = 0;
                    for (int s = 0; s < sets; ++s) {
                        cgltf_uint j[4] = {0, 0, 0, 0};
                        cgltf_float w[4] = {0, 0, 0, 0};
                        cgltf_accessor_read_uint(js[s], v, j, 4);
                        cgltf_accessor_read_float(ws[s], v, w, 4);
                        for (int c = 0; c < 4; ++c) {
                            if (!(w[c] > 0) || !std::isfinite(w[c])) continue;
                            if (j[c] >= skin->joints_count)
                                return refuse(where + " names a joint its skin does not have.",
                                              "Run assets.validate_model for the vertices, and export again.");
                            source[std::size_t(s * 4 + c)] = {j[c], w[c]};
                            int at = 0;
                            while (at < count && merged[std::size_t(at)].joint != j[c]) ++at;
                            if (at == count) merged[std::size_t(count++)] = {j[c], 0.0f};
                            merged[std::size_t(at)].weight += w[c];
                        }
                    }
                    red.before = std::max(red.before, count);
                    const std::size_t base = std::size_t(v) * slots;
                    const bool over = k > 0 && count > k;
                    bool inPlace = !over;
                    for (std::size_t s = slots; s < source.size(); ++s) inPlace = inPlace && source[s].weight <= 0;
                    if (inPlace) {
                        for (std::size_t s = 0; s < slots; ++s) {
                            out.out.joints[base + s] = source[s].joint;
                            out.out.weights[base + s] = source[s].weight;
                        }
                    } else {
                        float total = 0, kept = 0;
                        for (int i = 0; i < count; ++i) total += merged[std::size_t(i)].weight;
                        if (over) {
                            std::sort(merged.begin(), merged.begin() + count, [](const Pair& a, const Pair& b) {
                                return a.weight != b.weight ? a.weight > b.weight : a.joint < b.joint;
                            });
                            count = k;
                            out.reduced = true;
                            if (firstUse && skin == *bound->second.begin()) ++red.vertices;
                        }
                        for (int i = 0; i < count; ++i) kept += merged[std::size_t(i)].weight;
                        if (over && total > 0) red.lost = std::max(red.lost, double(total - kept) / double(total));
                        for (int i = 0; i < count && std::size_t(i) < slots; ++i) {
                            out.out.joints[base + std::size_t(i)] = merged[std::size_t(i)].joint;
                            out.out.weights[base + std::size_t(i)] =
                                over && kept > 0 ? merged[std::size_t(i)].weight / kept : merged[std::size_t(i)].weight;
                        }
                    }
                    red.after = std::max(red.after, std::min(count, int(slots)));
                    for (std::size_t s = 0; s < slots; ++s)
                        if (out.out.weights[base + s] > 0) weighted[index][out.out.joints[base + s]] = 1;
                }
                prims.push_back(std::move(out));
            }
        }
    }

    // ---- joints that stay ----
    std::set<std::size_t> vrm;
    if (doc.contains("extensions") && doc["extensions"].is_object())
        for (const auto& [key, value] : doc["extensions"].items())
            if (key == "VRM" || starts_with(key, "VRMC_")) vrm_nodes(value, false, vrm, 0);
    std::map<const cgltf_node*, std::string> animated;
    for (cgltf_size a = 0; a < data->animations_count; ++a)
        for (cgltf_size c = 0; c < data->animations[a].channels_count; ++c) {
            const cgltf_animation_channel& ch = data->animations[a].channels[c];
            if (!ch.target_node || ch.target_path == cgltf_animation_path_type_weights) continue;
            if (options.pruneJoints && !animated.contains(ch.target_node) && moves(ch))
                animated[ch.target_node] =
                    std::string("moved by the clip '") +
                    (data->animations[a].name ? gltf_name(data->animations[a].name) : "(unnamed)") + "'";
        }

    std::vector<std::vector<std::uint32_t>> remap(data->skins_count);
    Json skinReports = Json::array();
    bool pruned = false;
    for (cgltf_size s = 0; s < data->skins_count; ++s) {
        const cgltf_skin& skin = data->skins[s];
        const std::size_t joints = skin.joints_count;
        remap[s].resize(joints);
        for (std::size_t i = 0; i < joints; ++i) remap[s][i] = std::uint32_t(i);
        const auto name_of = [&](const cgltf_node* n) {
            return n->name && *n->name ? gltf_name(n->name) : std::format("node {}", std::size_t(n - data->nodes));
        };
        Json report = Json::object({{"skin", skin.name ? gltf_name(skin.name) : std::format("skin {}", std::size_t(s))},
                                    {"joints", joints},
                                    {"jointsAfter", joints}});
        const auto whole = wholeBecause.find(&skin);
        const bool bound = std::any_of(prims.begin(), prims.end(), [&](const Prim& p) { return p.skin == &skin; });
        if (options.pruneJoints && (whole != wholeBecause.end() || !bound))
            report["keptWhole"] = whole != wholeBecause.end() ? whole->second : "no skinned primitive uses it";
        if (options.pruneJoints && whole == wholeBecause.end() && bound) {
            std::vector<std::string> why(joints);  // why a joint without weight stays ("" = it can go)
            std::vector<char> marked(data->nodes_count, 0);
            for (std::size_t i = 0; i < joints; ++i) {
                const cgltf_node* n = skin.joints[i];
                const std::size_t node = std::size_t(n - data->nodes);
                const Json& extras = doc["nodes"][node].contains("extras") ? doc["nodes"][node]["extras"] : Json();
                if (const auto at = n->name ? inUse.find(gltf_name(n->name)) : inUse.end(); at != inUse.end())
                    why[i] = at->second;
                else if (const auto clip = animated.find(n); clip != animated.end())
                    why[i] = clip->second;
                else if (extras.is_object() && extras.contains("role") && extras["role"].is_string())
                    why[i] = "rig role '" + extras["role"].get<std::string>() + "'";
                else if (extras.is_object() && extras.contains("chain") && extras["chain"].is_string())
                    why[i] = "in the chain '" + extras["chain"].get<std::string>() + "'";
                else if (vrm.contains(node))
                    why[i] = "named by the VRM data";
                else if (n == skin.skeleton)
                    why[i] = "the skin's skeleton root";
                if (!why[i].empty() || weighted[s][i])
                    for (const cgltf_node* up = n; up && !marked[std::size_t(up - data->nodes)]; up = up->parent)
                        marked[std::size_t(up - data->nodes)] = 1;
            }
            Json removed = Json::array(), kept = Json::array();
            std::size_t removedCount = 0, keptCount = 0;
            std::uint32_t next = 0;
            for (std::size_t i = 0; i < joints; ++i) {
                const cgltf_node* n = skin.joints[i];
                if (!marked[std::size_t(n - data->nodes)]) continue;
                ++next;
            }
            if (next > 0) {  // a skin nothing needs at all is left alone: it cannot be empty
                next = 0;
                for (std::size_t i = 0; i < joints; ++i) {
                    const cgltf_node* n = skin.joints[i];
                    if (marked[std::size_t(n - data->nodes)]) {
                        remap[s][i] = next++;
                        if (!weighted[s][i] && ++keptCount <= kListed)
                            kept.push_back(Json::object(
                                {{"joint", name_of(n)},
                                 {"why", why[i].empty() ? std::string("a joint below it stays") : why[i]}}));
                    } else {
                        remap[s][i] = UINT32_MAX;
                        if (++removedCount <= kListed) removed.push_back(name_of(n));
                    }
                }
                report["jointsAfter"] = next;
                report["removedCount"] = removedCount;
                report["removed"] = removed;
                report["keptWithoutWeightCount"] = keptCount;
                report["keptWithoutWeight"] = kept;
                pruned = pruned || removedCount > 0;
            }
        }
        skinReports.push_back(std::move(report));
    }

    // ---- write ----
    SkinOptimizeOutput result;
    result.report = Json::object({{"skins", skinReports},
                                  {"influences", Json::object({{"before", red.before}, {"after", red.after}})},
                                  {"verticesReduced", red.vertices},
                                  {"largestWeightDropped", std::round(red.lost * 1e4) / 1e4}});
    bool narrowed = false;
    for (const Prim& p : prims) narrowed = narrowed || (p.same == SIZE_MAX && p.out.sets < p.sourceSets);
    if (!pruned && !narrowed && red.vertices == 0) return result;

    for (const char* key : {"accessors", "bufferViews"})
        if (!doc.contains(key) || !doc[key].is_array()) return refuse("it has no accessors.", "Export it again.");
    NewData fresh{doc, {}};
    std::set<std::size_t> replaced;
    std::set<std::pair<std::size_t, std::size_t>> done;
    std::map<std::size_t, Json> writtenFor;  // entry of `prims` that holds the arrays -> its new JOINTS_n and WEIGHTS_n
    for (std::size_t entry = 0; entry < prims.size(); ++entry) {
        const Prim& user = prims[entry];
        if (!done.insert({user.mesh, user.primitive}).second) continue;  // several skins: the same vertices for each
        const std::size_t holder = user.same == SIZE_MAX ? entry : user.same;
        const Prim& p = prims[holder];
        const std::vector<std::uint32_t>& map = remap[std::size_t(p.skin - data->skins)];
        bool renumbered = false;
        for (std::size_t i = 0; i < map.size(); ++i) renumbered = renumbered || map[i] != i;
        if (!p.reduced && p.out.sets == p.sourceSets && !renumbered) continue;
        Json& attributes = doc["meshes"][user.mesh]["primitives"][user.primitive]["attributes"];
        // A JOINTS_n without its WEIGHTS_n goes too: nothing reads it, and its numbers would be the old ones.
        for (int set = 0; set < kSets; ++set)
            for (const char* semantic : {"JOINTS_", "WEIGHTS_"}) {
                const std::string name = semantic + std::to_string(set);
                if (!attributes.contains(name)) continue;
                replaced.insert(attributes[name].get<std::size_t>());
                attributes.erase(name);
            }
        if (const auto before = writtenFor.find(holder); before != writtenFor.end()) {
            for (const auto& [name, accessor] : before->second.items()) attributes[name] = accessor;
            continue;
        }
        Json made = Json::object();
        const std::size_t slots = std::size_t(p.out.sets) * 4;
        const std::size_t vertices = p.out.joints.size() / slots;
        const float scale = p.weightType == 5121 ? 255.0f : p.weightType == 5123 ? 65535.0f : 1.0f;
        std::vector<std::uint32_t> quantised(p.out.weights.size(), 0);
        if (p.weightType != 5126)
            for (std::size_t v = 0; v < vertices; ++v) {
                // Largest remainder, so the integers add up to what the floats did.
                const std::size_t base = v * slots;
                float sum = 0;
                long long total = 0;
                std::array<float, kSets * 4> rest{};
                for (std::size_t s = 0; s < slots; ++s) {
                    const float x = std::clamp(p.out.weights[base + s], 0.0f, 1.0f) * scale;
                    sum += x;
                    quantised[base + s] = std::uint32_t(std::floor(x));
                    rest[s] = x - std::floor(x);
                    total += quantised[base + s];
                }
                for (long long left = std::llround(sum) - total; left > 0; --left) {
                    const std::size_t at = std::size_t(
                        std::max_element(rest.begin(), rest.begin() + std::ptrdiff_t(slots)) - rest.begin());
                    ++quantised[base + at];
                    rest[at] = -1;
                }
            }
        for (int set = 0; set < p.out.sets; ++set) {
            std::vector<std::uint8_t> joints, weights;
            for (std::size_t v = 0; v < vertices; ++v)
                for (std::size_t c = 0; c < 4; ++c) {
                    const std::size_t at = v * slots + std::size_t(set) * 4 + c;
                    const std::uint32_t j = p.out.weights[at] > 0 ? map[p.out.joints[at]] : 0u;
                    put_bytes(joints, j, p.jointType == 5123 ? 2 : 1);
                    if (p.weightType == 5126)
                        put_float(weights, p.out.weights[at]);
                    else
                        put_bytes(weights, quantised[at], p.weightType == 5123 ? 2 : 1);
                }
            made["JOINTS_" + std::to_string(set)] =
                fresh.accessor(std::move(joints), p.jointType, "VEC4", vertices, false);
            made["WEIGHTS_" + std::to_string(set)] =
                fresh.accessor(std::move(weights), p.weightType, "VEC4", vertices, p.weightType != 5126);
        }
        for (const auto& [name, accessor] : made.items()) attributes[name] = accessor;
        writtenFor[holder] = std::move(made);
    }
    for (cgltf_size s = 0; s < data->skins_count; ++s) {
        const cgltf_skin& skin = data->skins[s];
        Json joints = Json::array();
        std::vector<std::uint8_t> matrices;
        bool changed = false;
        for (std::size_t i = 0; i < skin.joints_count; ++i) {
            if (remap[s][i] == UINT32_MAX) {
                changed = true;
                continue;
            }
            joints.push_back(std::size_t(skin.joints[i] - data->nodes));
            if (!skin.inverse_bind_matrices) continue;
            float m[16] = {1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1};
            if (i < skin.inverse_bind_matrices->count) cgltf_accessor_read_float(skin.inverse_bind_matrices, i, m, 16);
            for (const float f : m) put_float(matrices, f);
        }
        if (!changed) continue;
        Json& out = doc["skins"][std::size_t(s)];
        const std::size_t count = joints.size();
        out["joints"] = std::move(joints);
        if (skin.inverse_bind_matrices) {
            replaced.insert(out["inverseBindMatrices"].get<std::size_t>());
            out["inverseBindMatrices"] = fresh.accessor(std::move(matrices), 5126, "MAT4", count, false);
        }
    }

    // Drop what nothing points at any more, then lay the views out again in one buffer.
    std::set<std::size_t> views;
    for (const std::size_t a : replaced)
        if (const Json& acc = doc["accessors"][a]; acc.contains("bufferView"))
            views.insert(acc["bufferView"].get<std::size_t>());
    std::vector<std::size_t> origin;
    collect(doc, "accessors", replaced, [](Json& d, auto&& f) { each_accessor_ref(d, f); }, origin);
    collect(doc, "bufferViews", views, [](Json& d, auto&& f) { each_view_ref(d, f); }, origin);
    std::vector<std::uint8_t> buffer;
    for (std::size_t i = 0; i < origin.size(); ++i) {
        Json& view = doc["bufferViews"][i];
        const std::uint8_t* from = nullptr;
        std::size_t size = 0, align = 0;
        if (const auto it = fresh.views.find(origin[i]); it != fresh.views.end()) {
            from = it->second.data();
            size = it->second.size();
        } else {
            const cgltf_buffer_view& v = data->buffer_views[origin[i]];
            if (!v.buffer || !v.buffer->data) return refuse("a buffer view has no data.", "Export it again.");
            from = static_cast<const std::uint8_t*>(v.buffer->data) + v.offset;
            size = v.size;
            align = v.offset % 4;  // accessors stay aligned as they were
        }
        while (buffer.size() % 4 != align) buffer.push_back(0);
        view["buffer"] = 0;
        view["byteOffset"] = buffer.size();
        buffer.insert(buffer.end(), from, from + size);
    }
    while (buffer.size() % 4) buffer.push_back(0);
    Json only = Json::object({{"byteLength", buffer.size()}});
    if (!binary) only["uri"] = binName;
    doc["buffers"] = Json::array({only});
    std::string json = doc.dump();
    result.changed = true;
    if (!binary) {
        result.file.assign(json.begin(), json.end());
        result.bin = std::move(buffer);
        return result;
    }
    while (json.size() % 4) json += ' ';
    const std::uint64_t total = std::uint64_t(12) + 8 + json.size() + 8 + buffer.size();
    if (total > 0xFFFFFFFFull) return refuse("the file would pass the 4 GB a GLB can say.", "Split the model.");
    put32(result.file, kGlbMagic);
    put32(result.file, 2);
    put32(result.file, std::uint32_t(total));
    put32(result.file, std::uint32_t(json.size()));
    put32(result.file, kJsonChunk);
    result.file.insert(result.file.end(), json.begin(), json.end());
    put32(result.file, std::uint32_t(buffer.size()));
    put32(result.file, kBinChunk);
    result.file.insert(result.file.end(), buffer.begin(), buffer.end());
    return result;
}

namespace {

// The copy comes from where the model came from: its record in assets.json, without the recipe (which makes the model).
void copy_skin_provenance(const std::string& projectDir, const std::string& from, const std::string& to) {
    {
        ProjectRootGuard root(projectDir);
        const Json entry = assets::entry(from);
        if (!entry.is_object() || !entry.contains("provenance") || !entry["provenance"].is_object()) return;
        Json provenance = entry["provenance"];
        provenance.erase("recipe");
        std::string notes = provenance.contains("notes") && provenance["notes"].is_string()
                                ? provenance["notes"].get<std::string>() + " "
                                : std::string();
        provenance["notes"] = notes + "Skin reduced from " + from + " by assets.optimize_skin.";
        auto r = assets::update_entry(to, [&](Json& e) { e["provenance"] = provenance; });
        if (!r.ok())
            fail("failed", "The model was written, but assets.json was not updated: " + r.error().message,
                 r.error().hint);
    }
    (void)embed_recorded_source(projectDir, to);
}

Json optimize_skin_command(const std::string& projectDir, const Json& a) {
    const char* command = "assets.optimize_skin";
    check_arg_keys(command, a, "", {"path", "out", "overwrite", "dryRun", "maxInfluences", "pruneJoints"});
    const auto model_path = [&](const std::string& given, const std::string& pointer) {
        auto norm = fs::normalize_checked(given);
        const std::string lower = norm.ok() ? to_lower(*norm) : std::string();
        if (!norm.ok() || norm->empty() || !(ends_with(lower, ".glb") || ends_with(lower, ".gltf")))
            arg_error(command, pointer, "'" + given + "' is not a project-relative .glb or .gltf file",
                      "Name a model of the project, e.g. \"assets/models/robot.glb\".");
        return *norm;
    };
    const std::string rel = model_path(tooling_detail::arg_string(a, "path", true), "/path");
    const std::string outArg = tooling_detail::arg_string(a, "out", false);
    const std::string out = outArg.empty() ? rel : model_path(outArg, "/out");
    Json setting = Json::object();
    for (const char* key : {"maxInfluences", "pruneJoints"})
        if (a.contains(key)) setting[key] = a[key];
    const SkinOptimize options = skin_optimize_setting(command, setting, "");
    if (!options.any())
        fail("invalid_argument", "assets.optimize_skin: there is nothing to do.",
             "Pass \"maxInfluences\" (1 to 8; 4 for phones and the web), \"pruneJoints\": true, or both.");
    const bool gltf = ends_with(to_lower(rel), ".gltf");
    if (gltf != ends_with(to_lower(out), ".gltf") || (gltf && fs::parent(rel) != fs::parent(out)))
        arg_error(command, "/out",
                  "'" + out + "' must keep the kind of '" + rel +
                      "' (and, for a .gltf, its folder: its textures are named from there)",
                  "Change only the file name.");
    const bool dryRun = tooling_detail::arg_bool(a, "dryRun", false);
    const stdfs::path source = project_file(projectDir, rel);
    std::error_code ec;
    if (!stdfs::is_regular_file(source, ec))
        fail("not_found", "assets.optimize_skin: '" + rel + "' does not exist.",
             "Import a model first: assets.import {\"source\":\"/path/robot.glb\"}.");
    // Never the name of a file that is there: the .gltf as it is now may read it, until its replacement is in place.
    const std::string stem = fs::path_to_utf8(fs::path_from_utf8(out).stem());
    std::string binName = stem + ".skin.bin";
    const auto beside = [&](const std::string& name) {
        return fs::parent(out).empty() ? name : fs::parent(out) + "/" + name;
    };
    for (int n = 2; gltf && stdfs::exists(project_file(projectDir, beside(binName)), ec); ++n)
        binName = std::format("{}.skin{}.bin", stem, n);
    const std::string binRel = beside(binName);
    stdfs::path target, binTarget;
    if (!dryRun) {
        target = project_write_file(projectDir, out);
        if (gltf) binTarget = project_write_file(projectDir, binRel);
        if (stdfs::exists(target, ec) && !tooling_detail::arg_bool(a, "overwrite", false))
            fail("exists", "assets.optimize_skin: '" + out + "' already exists.",
                 "Pass \"overwrite\": true to replace it, \"out\" for another name, or \"dryRun\": true to only see "
                 "what would change.");
    }
    const ImportLimits limits = project_import_limits(projectDir);
    if (auto fit = check_file_size(source, limits); !fit.ok()) fail("too_large", fit.error().message, fit.error().hint);
    auto bytes = read_bytes(source);
    if (!bytes.ok()) fail("failed", bytes.error().message, bytes.error().hint);
    const std::map<std::string, std::string> inUse =
        options.pruneJoints ? skin_names_in_use(projectDir) : std::map<std::string, std::string>();
    const std::string dir = fs::parent(rel);
    const SkinSidecars sidecar = [&](const std::string& uri) -> std::optional<std::vector<std::uint8_t>> {
        const stdfs::path side = project_file(projectDir, dir.empty() ? uri : dir + "/" + uri);
        if (!check_file_size(side, limits).ok()) return std::nullopt;
        auto read = read_bytes(side);
        if (!read.ok()) return std::nullopt;
        return std::move(*read);
    };
    auto done = optimize_skin_file(*bytes, rel, binName, options, inUse, limits, sidecar);
    if (!done.ok()) fail("failed", done.error().message, done.error().hint);
    Json result = std::move(done->report);
    result["path"] = rel;
    result["changed"] = done->changed;
    Json written = Json::array();
    if (done->changed && !dryRun) {
        // The buffer first: until the .gltf is replaced, the old one still names the old buffers.
        const auto write = [&](const stdfs::path& to, const std::string& name, const std::vector<std::uint8_t>& what) {
            std::string err;
            if (!tooling_detail::write_file(
                    to, std::string_view(reinterpret_cast<const char*>(what.data()), what.size()), &err))
                fail("failed", "assets.optimize_skin: cannot write '" + name + "': " + err,
                     "Is it read-only or open in another program? The model was not replaced.");
            written.push_back(name);
        };
        if (gltf) write(binTarget, binRel, done->bin);
        write(target, out, done->file);
        if (out != rel) copy_skin_provenance(projectDir, rel, out);
        result["nextSteps"] = Json::array(
            {"Importing the model again brings its whole skin back: pass the same options as `skin` to assets.import, "
             "which remembers them for the next time."});
    }
    result["written"] = written;
    if (dryRun) result["dryRun"] = true;
    return result;
}

}  // namespace

void register_optimize_skin_command(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = "assets.optimize_skin";
    info.category = "assets";
    info.summary = "Make a .glb or .gltf's skin cost less: keep each vertex's heaviest joints (maxInfluences) and drop "
                   "the joints no vertex follows and nothing names (pruneJoints), with a report of what stays and why.";
    info.description =
        "Rewrites the skin of a model of the project. `maxInfluences` (1 to 8) keeps that many joints per vertex, the "
        "heaviest, renormalised; the second JOINTS/WEIGHTS set goes when nothing needs it. `pruneJoints` takes out of "
        "each skin the joints with no weight that have no joint to keep below them and that nothing names. A joint "
        "stays "
        "when its name appears in any .json of the project (an attachment, socket, IK or spring field, a clip track, a "
        "chain; a rig document's own bone list does not count) or in a string of a script, when a clip of the file "
        "moves "
        "it, when rig.bake gave it a role, when the VRM data names it, or when it is the skin's skeleton root. A name "
        "a "
        "script puts together at run time is not seen. Its node stays in the file either way. The result lists, per "
        "skin, `removed` and `keptWithoutWeight` with the reason, plus `verticesReduced` and `largestWeightDropped`. "
        "Replacing a file needs \"overwrite\": true; \"dryRun\": true writes nothing. A .gltf gets its data in "
        "a new file, <name>.skin.bin (skin2, skin3... when it exists). Files with compressed geometry or unknown "
        "extensions are refused." FA_COMMAND_DETAILS
        "assets.import does the same to the model it writes with its `skin` argument, or the import setting \"skin\" "
        "(assets.json). Details: docs/assets/ASSETS_SKIN.md.";
    info.inputSchema = Json::object(
        {{"type", "object"},
         {"required", Json::array({"path"})},
         {"additionalProperties", false},
         {"properties",
          Json::object(
              {{"path", path_property("read", "The model: a project-relative .glb or .gltf.")},
               {"out", path_property("write", "Where the result goes, of the same kind as `path`. Default: `path`.")},
               {"maxInfluences", Json::object({{"type", "integer"},
                                               {"minimum", 1},
                                               {"maximum", kSkinMaxInfluences},
                                               {"description", "Joints a vertex follows at most (4 for phones)."}})},
               {"pruneJoints",
                Json::object(
                    {{"type", "boolean"}, {"default", false}, {"description", "Drop the joints nothing needs."}})},
               {"overwrite",
                Json::object({{"type", "boolean"}, {"default", false}, {"description", "Replace the file at `out`."}})},
               {"dryRun",
                Json::object(
                    {{"type", "boolean"}, {"default", false}, {"description", "Only report what would change."}})}})}});
    registry.add(info, [projectDir](const Json& args) {
        return optimize_skin_command(projectDir, args.is_null() ? Json::object() : args);
    });
    using namespace capability_sets;
    declare_command_capabilities(registry, {{"assets.optimize_skin", writes_project()}});
}

}  // namespace fa::assets_detail
