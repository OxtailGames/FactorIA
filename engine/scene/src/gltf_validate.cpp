// gltf_validate.h: validating a glTF/GLB file. Every read of element data goes through an accessor that classify_all() passed.
#include "fa/scene/gltf_validate.h"

#include <cgltf.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <format>
#include <limits>
#include <map>
#include <set>

#include "fa/core/json.h"
#include "fa/core/strings.h"
#include "fa/scene/gltf_file.h"
#include "fa/scene/skeleton.h"

namespace fa {

namespace {

struct KindInfo {
    const char *code, *severity, *doc, *message, *hint;
};

static_assert(kSkinMaxJoints == 512, "the skin_joints rule below says the number");

constexpr KindInfo kKinds[] = {
    {"unreadable", "error",
     "The file does not parse as glTF, exceeds a limit of the project, or a base64 buffer is shorter than it says.",
     "'{path}' cannot be read as glTF 2.0.",
     "Export it again as glTF 2.0 (.glb or .gltf) from the tool that made it. A project limit (importLimits in "
     "factoria.json) is raised "
     "there."},
    {"buffer_missing", "error",
     "A .bin buffer is not next to the model, or its uri is not a file inside the model's folder.",
     "A buffer of '{path}' is not available: its .bin file is not next to the model, or its uri points outside the "
     "model's folder.",
     "Copy the .bin next to the model under the name the file uses (assets.import brings it along), or export a .glb, "
     "which embeds it."},
    {"accessor_bounds", "error",
     "An accessor or its buffer view reaches past the end of its buffer, or its stride is smaller than one element.",
     "Accessors read past the end of their buffer view or buffer, or have a stride smaller than one element: the game "
     "refuses to "
     "load this file.",
     "Export the model again from the tool that made it, or re-save it in a glTF viewer that validates (the Khronos "
     "glTF Validator "
     "names the accessor)."},
    {"accessor_alignment", "error", "An accessor starts or strides at a byte its components cannot be read from.",
     "Accessors start or stride at a byte that is not a multiple of their component size: the game refuses to load "
     "this file.",
     "Export the model again. In a .glb whose JSON chunk is not a multiple of 4 bytes long, pad the JSON chunk with "
     "spaces."},
    {"attribute_count", "error", "The attributes of one primitive do not have the same number of elements.",
     "Primitives whose attributes (POSITION, NORMAL, TEXCOORD ...) have different element counts.",
     "Export the model again: every attribute of a primitive has one element per vertex."},
    {"index_out_of_range", "error", "An index names a vertex that does not exist.",
     "Indices that name a vertex the primitive does not have.",
     "Export the model again from the tool that made it; the index accessor and the POSITION count must agree."},
    {"non_finite", "error", "NaN or infinity in POSITION, NORMAL or TEXCOORD data.",
     "Vertex data with NaN or infinite values: the mesh disappears or stretches to infinity.",
     "Fix it at the source: delete loose or collapsed vertices, apply the transforms (Blender: Ctrl+A) and export "
     "again."},
    {"joint_out_of_range", "error", "A vertex is bound, with a weight above 0, to a joint its skin does not have.",
     "Vertices bound to a joint their skin does not have; the loader drops that influence.",
     "Skin the mesh again in the 3D tool (Blender: Weights > Clean) and export again."},
    {"node_cycle", "error", "The node hierarchy contains a loop.", "Nodes whose parent chain loops back to itself.",
     "Export the model again: glTF nodes form a forest."},
    {"bounds_mismatch", "warning", "A POSITION accessor's min/max are not the bounds of its data.",
     "POSITION accessors whose min/max differ from the bounds of their data: culling and framing in viewers that trust "
     "them go wrong.",
     "Export the model again (most tools write the right bounds); model.import_clean recomputes them from the "
     "vertices."},
    {"normals_not_unit", "warning", "Normals that are zero or not of length 1.",
     "Normals that are not unit length: lighting gets too dark or too bright there.",
     "Normalise them on export or recalculate them in the 3D tool (Blender: Mesh > Normals > Recalculate Outside)."},
    {"weights_not_normalised", "warning", "Joint weights that do not sum to 1.",
     "Vertices whose joint weights do not sum to 1. The loader renormalises them, so the game looks right; other "
     "viewers may not.",
     "Normalise the weights in the 3D tool (Blender: Weights > Normalize All) and export again."},
    {"too_many_influences", "warning", "A vertex follows more than 8 joints.",
     "Vertices bound to more than 8 joints. The loader keeps the 8 heaviest of each and renormalises their weights.",
     "Limit the influences on export (Blender: Weights > Limit Total, 8) to see in the 3D tool what the game draws."},
    {"texcoord_missing", "warning", "A textured material is used by a primitive without the TEXCOORD_n it reads.",
     "Primitives with a textured material but no texture coordinates for it: the texture shows as one colour.",
     "Unwrap the mesh in the 3D tool (UVs) and export again, or remove the texture from the material."},
    {"degenerate", "warning", "Triangles with no area, or that repeat a vertex.",
     "Triangles with no area (or that repeat a vertex): they draw nothing and cost time.",
     "model.import_clean {\"source\":\"{path}\"} drops them (and welds, recentres and scales the mesh)."},
    {"mirrored_node", "warning", "A node with a negative scale.",
     "Nodes with a negative scale: the mesh is mirrored and its triangles wind the other way.",
     "Apply the scale in the 3D tool (Blender: Ctrl+A > Scale) so no node is mirrored; model.import_clean bakes node "
     "transforms into "
     "the mesh."},
    {"units", "warning", "The whole model is smaller than 2 cm or larger than 100 m.",
     "The model is a size games rarely use: probably exported in the wrong unit.",
     "Scale it to metres: model.import_clean {\"source\":\"{path}\",\"height\":1.8} (or \"scale\": 0.01 for "
     "centimetres), or export "
     "with metres as the unit."},
    {"skin_joints", "warning", "A skin with more than 512 joints.",
     "Skins with more than 512 joints: the renderer cannot skin them and draws the mesh in bind pose.",
     "assets.optimize_skin {\"path\":\"{path}\",\"pruneJoints\":true,\"overwrite\":true} drops the joints with no "
     "weight that nothing names; if more than 512 remain, split the mesh into parts with fewer joints and export "
     "again."},
    {"tangents_missing", "info", "A normal-mapped material on a primitive without TANGENT.",
     "Normal-mapped primitives with no TANGENT attribute. The loader computes them from the UVs.",
     "Nothing to fix for the game; export tangents to get the same shading in other viewers."},
    {"skin_joints_heavy", "info", "A skin with more joints than the budget of a platform.",
     "Skins over the joint budget.",
     "assets.optimize_skin {\"path\":\"{path}\",\"pruneJoints\":true,\"overwrite\":true} drops the joints with no "
     "weight that nothing names (\"dryRun\": true first lists what it would drop and keep). Or raise "
     "budgets.skinJoints "
     "in factoria.json."},
    {"skin_influences_heavy", "info", "Vertices that follow more joints than the budget of a platform.",
     "Vertices over the influence budget.",
     "assets.optimize_skin {\"path\":\"{path}\",\"maxInfluences\":4,\"overwrite\":true} keeps the heaviest of each "
     "vertex and renormalises them. Or raise budgets.vertexInfluences in factoria.json."},
    {"skinned_vertices_heavy", "info", "More skinned vertices than the budget of a platform.",
     "The model is over the budget of skinned vertices.",
     "No command reduces an imported skinned mesh: lower its detail where it was made and export again, take the parts "
     "that never bend out of the skin, or raise budgets.skinnedVertices in factoria.json."},
    {"morph_targets_heavy", "info", "A mesh with more morph targets than the budget of a platform.",
     "Meshes over the budget of morph targets.",
     "No command removes morph targets: export only the shapes the game animates, or raise budgets.morphTargets in "
     "factoria.json."},
    {"skin_palettes_heavy", "info", "More skins than the budget of a platform.",
     "The model is over the budget of skins.",
     "Bind the meshes to one skeleton (one skin) where the model was made and export again, or raise "
     "budgets.skinPalettes in factoria.json."},
    {"root_scale", "info", "A root node that scales its model.",
     "A root node scales the model, which usually means it was exported in other units.",
     "The game bakes node transforms, so it looks right; apply the scale in the 3D tool if the file is used elsewhere "
     "too."},
    {"up_axis", "info", "The model is longest along Z and flat in Y: probably Z-up.",
     "The model's longest side is Z and it is flat in Y: it may be Z-up (CAD and some exports) instead of Y-up.",
     "If it lies on its back in the game: model.import_clean {\"source\":\"{path}\",\"upAxis\":\"z\"} turns it "
     "upright."},
    {"unused_meshes", "info", "Meshes no node uses.", "Meshes that no node uses.",
     "Delete unused data when exporting (Blender: untick the export of unused data); it only makes the file bigger."},
    {"unused_materials", "info", "Materials no primitive uses.", "Materials that no primitive uses.",
     "Delete unused materials in the 3D tool before exporting."},
    {"unused_textures", "info", "Textures no material uses.", "Textures that no material uses.",
     "Delete unused textures in the 3D tool before exporting."},
    {"unused_images", "info", "Images no texture uses.",
     "Images that no texture uses: they are copied with the model and never drawn.",
     "Delete the unused images in the 3D tool before exporting."},
    {"unused_accessors", "info", "Accessors nothing uses.", "Accessors that nothing refers to.",
     "Export again without unused data; it only makes the file bigger."},
    {"unused_buffer_views", "info", "Buffer views nothing uses.", "Buffer views that nothing refers to.",
     "Export again without unused data; it only makes the file bigger."},
    {"compressed_data", "info",
     "Data compressed with EXT_meshopt_compression or KHR_draco_mesh_compression was not looked into.",
     "The file uses EXT_meshopt_compression or KHR_draco_mesh_compression: that data is opaque here, so the checks "
     "that read vertex "
     "data skipped the accessors on it. This is not a fault.",
     "Nothing to fix. Validate the uncompressed source to run those checks."},
    {"truncated", "info", "The element checks stopped at their work limit.",
     "The file has more vertex and index data than the validator reads in one run (a multiple of "
     "importLimits.maxVertices): the "
     "checks that read elements stopped there, so later faults of that kind may not be listed.",
     "Nothing to fix in the file. Raise \"importLimits.maxVertices\" in factoria.json to read more, or split the "
     "model."},
    {"sparse_skipped", "info", "Sparse accessors were not looked into.",
     "The file has sparse accessors (sparse morph targets are read by the importer): their element data was not "
     "checked here.",
     "Nothing to fix."},
};

std::string replace_path(std::string text, std::string_view path) {
    for (std::size_t at = text.find("{path}"); at != std::string::npos; at = text.find("{path}", at + path.size()))
        text.replace(at, 6, path);
    return text;
}

struct Bucket {
    std::size_t count = 0;
    std::vector<std::string> samples;
    std::string detail;
    std::string hint;  // in place of the table's when not empty
};

constexpr std::size_t kSizeMax = std::numeric_limits<std::size_t>::max();
std::size_t sat_add(std::size_t a, std::size_t b) { return a > kSizeMax - b ? kSizeMax : a + b; }
std::size_t sat_mul(std::size_t a, std::size_t b) { return a != 0 && b > kSizeMax / a ? kSizeMax : a * b; }

enum class Acc : std::uint8_t { Ok, Opaque, Sparse, Broken, Misaligned, Unloaded };

struct Finder {
    const GltfValidateOptions& opt;
    std::map<std::string, Bucket> buckets;
    void hit(const char* code, std::string sample, std::size_t n = 1, const std::string& detail = {}) {
        if (n == 0) return;
        Bucket& b = buckets[code];
        b.count = sat_add(b.count, n);
        if (b.samples.size() < opt.maxSamples && !sample.empty() &&
            std::find(b.samples.begin(), b.samples.end(), sample) == b.samples.end())
            b.samples.push_back(std::move(sample));
        if (b.detail.empty()) b.detail = detail;
    }
};

// ---- cgltf file access: buffers are loaded by validate_gltf itself, through GltfValidateOptions::readSidecar ----

cgltf_result sidecar_read(const cgltf_memory_options*, const cgltf_file_options*, const char*, cgltf_size*, void**) {
    return cgltf_result_file_not_found;  // cgltf_load_buffers is never called
}

void sidecar_release(const cgltf_memory_options*, const cgltf_file_options*, void*, cgltf_size) {}

// A uri the validator hands to readSidecar: relative, inside the folder, no scheme.
bool safe_relative_uri(const std::string& uri) {
    if (uri.empty() || uri[0] == '/' || uri[0] == '\\') return false;
    if (uri.find(':') != std::string::npos || uri.find('\\') != std::string::npos) return false;
    std::size_t start = 0;
    while (start <= uri.size()) {
        std::size_t end = uri.find('/', start);
        if (end == std::string::npos) end = uri.size();
        if (uri.compare(start, end - start, "..") == 0) return false;
        start = end + 1;
    }
    return true;
}

// ---- matrices (column-major, as glTF) ----

struct Mat {
    float m[16];
};

Mat mul(const Mat& a, const Mat& b) {
    Mat r{};
    for (int c = 0; c < 4; ++c)
        for (int row = 0; row < 4; ++row) {
            float s = 0;
            for (int k = 0; k < 4; ++k) s += a.m[k * 4 + row] * b.m[c * 4 + k];
            r.m[c * 4 + row] = s;
        }
    return r;
}

// The world matrices of every node in O(n): each is computed once from its parent's (a chain is walked up to the first node that is
// done, then unwound). A node whose parent chain loops, or reaches a node that does, has `cyclic` set and no matrix.
struct WorldMatrices {
    std::vector<Mat> world;
    std::vector<char> cyclic;
};

WorldMatrices world_matrices(const cgltf_data* d) {
    const std::size_t n = d->nodes_count;
    WorldMatrices out;
    out.world.resize(n);
    out.cyclic.assign(n, 0);
    enum : char { Todo = 0, Walking = 1, Done = 2 };
    std::vector<char> state(n, Todo);
    std::vector<std::size_t> chain;
    for (std::size_t start = 0; start < n; ++start) {
        if (state[start] == Done) continue;
        chain.clear();
        bool loops = false;
        const cgltf_node* cur = &d->nodes[start];
        while (cur) {
            const std::size_t i = std::size_t(cur - d->nodes);
            if (state[i] == Done) {
                loops = out.cyclic[i] != 0;
                break;
            }
            if (state[i] == Walking) {
                loops = true;
                break;
            }
            state[i] = Walking;
            chain.push_back(i);
            cur = cur->parent;
        }
        // unwind from the top: the parent of chain.back() is done (or there is none)
        for (std::size_t k = chain.size(); k-- > 0;) {
            const std::size_t i = chain[k];
            state[i] = Done;
            if (loops) {
                out.cyclic[i] = 1;
                continue;
            }
            Mat local;
            cgltf_node_transform_local(&d->nodes[i], local.m);
            const cgltf_node* parent = d->nodes[i].parent;
            out.world[i] = parent ? mul(out.world[std::size_t(parent - d->nodes)], local) : local;
        }
    }
    return out;
}

double determinant3(const Mat& a) {
    auto at = [&](int row, int col) { return double(a.m[col * 4 + row]); };
    return at(0, 0) * (at(1, 1) * at(2, 2) - at(1, 2) * at(2, 1)) -
           at(0, 1) * (at(1, 0) * at(2, 2) - at(1, 2) * at(2, 0)) +
           at(0, 2) * (at(1, 0) * at(2, 1) - at(1, 1) * at(2, 0));
}

std::string ptr(const char* what, std::size_t i) { return std::format("/{}/{}", what, i); }

struct Bounds {
    bool any = false;
    double mn[3] = {0, 0, 0}, mx[3] = {0, 0, 0};
    void add(const double p[3]) {
        for (int k = 0; k < 3; ++k) {
            if (!any || p[k] < mn[k]) mn[k] = p[k];
            if (!any || p[k] > mx[k]) mx[k] = p[k];
        }
        any = true;
    }
    void add(const Bounds& o) {
        if (!o.any) return;
        add(o.mn);
        add(o.mx);
    }
    double extent() const { return any ? std::max({mx[0] - mn[0], mx[1] - mn[1], mx[2] - mn[2]}) : 0; }
};

struct PositionScan {
    std::size_t nonFinite = 0;
    Bounds bounds;
};

class Validator {
public:
    Validator(const cgltf_data* data, std::string_view path, const GltfValidateOptions& opt, GltfValidateReport& report)
        : d_(data), path_(path), f_{opt}, report_(report), budgets_(opt.budgets) {
        if (budgets_.empty())
            for (const char* cls : {"desktop", "mobile", "web"}) budgets_.push_back(gltf_default_skin_budget(cls));
    }

    void run() {
        budget_ = std::size_t(std::min<std::uint64_t>(sat_mul(std::size_t(f_.opt.limits.maxVertices), 8),
                                                      std::numeric_limits<std::size_t>::max()));
        classify_all();
        if (f_.opt.budgetsOnly) {
            for (std::size_t i = 0; i < d_->nodes_count; ++i)
                if (d_->nodes[i].mesh && d_->nodes[i].skin) check_skin_weights(d_->nodes[i], i);
            check_skin_sizes();
            check_budgets();
        } else {
            count_stats();
            check_skin_sizes();
            check_primitives();
            check_nodes();
            check_budgets();
            check_unused();
        }
        if (truncated_) f_.hit("truncated", "");
    }

    Finder& finder() { return f_; }

private:
    const cgltf_data* d_;
    std::string path_;
    Finder f_;
    GltfValidateReport& report_;
    std::vector<GltfSkinBudget> budgets_;
    std::vector<Acc> acc_;
    std::map<const cgltf_accessor*, PositionScan> positions_;
    std::set<const cgltf_accessor*> normalsDone_, weightsDone_, uvDone_;
    std::map<const cgltf_mesh*, Bounds> meshBounds_;
    std::set<std::pair<const cgltf_skin*, const cgltf_mesh*>> skinScanDone_;
    // influenceCounts_[n] = the vertices that follow n joints (the last entry: that many or more), of the meshes scanned.
    std::array<std::size_t, 4 * kSkinReadSets + 1> influenceCounts_{};
    std::size_t budget_ = 0;  // elements the scans may still read; a deterministic count, not a time
    bool truncated_ = false;
    bool minMaxParsed_ = false;
    Json doc_;

    // Takes `n` elements from the budget; false (and a `truncated` finding at the end) when they are not there.
    bool spend(std::size_t n) {
        if (n > budget_) {
            truncated_ = true;
            return false;
        }
        budget_ -= n;
        return true;
    }

    // The raw JSON says how many numbers min/max have (cgltf does not keep it): a POSITION accessor needs 3 of each.
    bool minmax_has_three(const cgltf_accessor* a) {
        if (!minMaxParsed_) {
            minMaxParsed_ = true;
            auto parsed =
                parse_json(std::string(d_->json ? d_->json : "", d_->json ? std::size_t(d_->json_size) : 0), path_);
            if (parsed.ok()) doc_ = std::move(*parsed);
        }
        if (!doc_.is_object() || !doc_.contains("accessors") || !doc_["accessors"].is_array()) return true;
        const Json& list = doc_["accessors"];
        const std::size_t i = index_of(a);
        if (i >= list.size() || !list[i].is_object()) return true;
        for (const char* key : {"min", "max"})
            if (list[i].contains(key) && !(list[i][key].is_array() && list[i][key].size() == 3)) return false;
        return true;
    }

    std::size_t index_of(const cgltf_accessor* a) const { return std::size_t(a - d_->accessors); }

    // ---- accessors ----

    void classify_all() {
        acc_.assign(d_->accessors_count, Acc::Ok);
        for (std::size_t i = 0; i < d_->accessors_count; ++i) {
            const cgltf_accessor& a = d_->accessors[i];
            if (a.is_sparse) {
                acc_[i] = Acc::Sparse;
                f_.hit("sparse_skipped", ptr("accessors", i));
                continue;
            }
            if (!a.buffer_view) {
                acc_[i] =
                    Acc::Opaque;  // no data in the file (zeros, or KHR_draco_mesh_compression decodes it): never read
                continue;
            }
            const cgltf_buffer_view& v = *a.buffer_view;
            if (v.has_meshopt_compression) {
                acc_[i] = Acc::Opaque;
                continue;
            }
            if (!v.buffer) {
                acc_[i] = Acc::Broken;
                f_.hit("accessor_bounds", ptr("accessors", i));
                continue;
            }
            const std::size_t elem = cgltf_calc_size(a.type, a.component_type);
            const std::size_t bufSize = v.buffer->size;
            bool bad = v.offset > bufSize || v.size > bufSize - v.offset || a.stride < elem;
            if (!bad && a.count > 0) {
                const std::size_t need = sat_add(sat_mul(a.stride, a.count - 1), elem);
                bad = a.offset > v.size || need > v.size - a.offset;
            }
            if (bad) {
                // a buffer that was not loaded is reported as buffer_missing, not as a broken accessor
                if (!v.buffer->data) {
                    acc_[i] = Acc::Unloaded;
                    continue;
                }
                acc_[i] = Acc::Broken;
                f_.hit("accessor_bounds", ptr("accessors", i));
                continue;
            }
            if (!v.buffer->data) {
                acc_[i] = Acc::Unloaded;
                continue;
            }
            const std::size_t comp = cgltf_component_size(a.component_type);
            const auto address = reinterpret_cast<std::uintptr_t>(v.buffer->data) + v.offset + a.offset;
            if (comp > 1 && (a.stride % comp != 0 || a.offset % comp != 0 || address % comp != 0)) {
                acc_[i] = Acc::Misaligned;
                f_.hit("accessor_alignment", ptr("accessors", i));
            }
        }
        for (std::size_t mi = 0; mi < d_->meshes_count; ++mi)
            for (cgltf_size pi = 0; pi < d_->meshes[mi].primitives_count; ++pi)
                if (d_->meshes[mi].primitives[pi].has_draco_mesh_compression) {
                    report_.stats.compressed = true;
                    f_.hit("compressed_data", std::format("/meshes/{}/primitives/{}", mi, pi));
                }
        for (std::size_t i = 0; i < d_->buffer_views_count; ++i)
            if (d_->buffer_views[i].has_meshopt_compression) {
                report_.stats.compressed = true;
                f_.hit("compressed_data", ptr("bufferViews", i));
            }
    }

    bool readable(const cgltf_accessor* a) const { return a && acc_[index_of(a)] == Acc::Ok; }

    void count_stats() {
        GltfValidateStats& s = report_.stats;
        s.nodes = d_->nodes_count;
        s.meshes = d_->meshes_count;
        s.materials = d_->materials_count;
        s.textures = d_->textures_count;
        s.images = d_->images_count;
        s.skins = d_->skins_count;
        s.animations = d_->animations_count;
        for (std::size_t i = 0; i < d_->extensions_used_count; ++i) {
            s.extensionsUsed.push_back(d_->extensions_used[i]);
            if (std::strcmp(d_->extensions_used[i], "KHR_mesh_quantization") == 0) s.quantized = true;
        }
        std::sort(s.extensionsUsed.begin(), s.extensionsUsed.end());
    }

    void check_skin_sizes() {
        for (std::size_t i = 0; i < d_->skins_count; ++i) {
            if (d_->skins[i].joints_count > std::size_t(kSkinMaxJoints))
                f_.hit("skin_joints", ptr("skins", i), 1, std::format("It has {} joints.", d_->skins[i].joints_count));
        }
    }

    // ---- budgets per platform ----

    // "on android (64) and web (128)" for the platforms whose `limit` is below `value`; "" when none is.
    std::string over_on(std::size_t value, std::size_t GltfSkinBudget::* limit) const {
        std::vector<std::string> over;
        for (const GltfSkinBudget& b : budgets_)
            if (value > b.*limit) over.push_back(std::format("{} ({})", b.platform, b.*limit));
        if (over.empty()) return {};
        std::string text = "on " + over.front();
        for (std::size_t i = 1; i < over.size(); ++i) text += (i + 1 == over.size() ? " and " : ", ") + over[i];
        return text;
    }

    // The smallest `limit` of the platforms: what a fix has to reach.
    std::size_t lowest(std::size_t GltfSkinBudget::* limit) const {
        std::size_t least = budgets_.front().*limit;
        for (const GltfSkinBudget& b : budgets_) least = std::min(least, b.*limit);
        return least;
    }

    void check_budgets() {
        if (budgets_.empty()) return;
        // joints of each skin
        std::size_t worst = 0, count = 0, worstSkin = 0;
        const std::size_t jointLimit = lowest(&GltfSkinBudget::joints);
        for (std::size_t i = 0; i < d_->skins_count; ++i) {
            const std::size_t joints = d_->skins[i].joints_count;
            if (joints <= jointLimit || joints > std::size_t(kSkinMaxJoints)) continue;  // over 512: skin_joints
            ++count;
            if (joints > worst) worst = joints, worstSkin = i;
        }
        if (count > 0)
            f_.hit("skin_joints_heavy", ptr("skins", worstSkin), count,
                   std::format("It has {} joints, over the budget {} (budgets.skinJoints). Each joint is a matrix "
                               "computed every frame for every instance, and {} bytes of its palette.",
                               worst, over_on(worst, &GltfSkinBudget::joints), worst * 48));

        // skinned vertices and skins; morph targets of each mesh
        std::map<const cgltf_mesh*, std::size_t> meshVertices;  // counted once per mesh, blended once per node
        std::set<const cgltf_skin*> skins;
        std::size_t vertices = 0, mostTargets = 0, heavyMeshes = 0, worstMesh = 0;
        for (std::size_t i = 0; i < d_->nodes_count; ++i) {
            const cgltf_node& node = d_->nodes[i];
            if (!node.mesh || !node.skin) continue;
            skins.insert(node.skin);
            const auto [at, added] = meshVertices.try_emplace(node.mesh, 0);
            if (added)
                for (cgltf_size p = 0; p < node.mesh->primitives_count; ++p)
                    if (const cgltf_accessor* a = attribute(node.mesh->primitives[p], cgltf_attribute_type_position, 0))
                        at->second = sat_add(at->second, a->count);
            vertices = sat_add(vertices, at->second);
        }
        const std::size_t targetLimit = lowest(&GltfSkinBudget::morphTargets);
        for (std::size_t m = 0; m < d_->meshes_count; ++m) {
            std::size_t targets = 0;
            for (cgltf_size p = 0; p < d_->meshes[m].primitives_count; ++p)
                targets = std::max<std::size_t>(targets, d_->meshes[m].primitives[p].targets_count);
            if (targets <= targetLimit) continue;
            ++heavyMeshes;
            if (targets > mostTargets) mostTargets = targets, worstMesh = m;
        }
        if (vertices > lowest(&GltfSkinBudget::vertices))
            f_.hit("skinned_vertices_heavy", "", 1,
                   std::format("It has {} skinned vertices, over the budget {} (budgets.skinnedVertices). Each is "
                               "blended again in every pass that draws the model (view, shadows, prepass).",
                               vertices, over_on(vertices, &GltfSkinBudget::vertices)));
        if (heavyMeshes > 0)
            f_.hit("morph_targets_heavy", ptr("meshes", worstMesh), heavyMeshes,
                   std::format("It has {} morph targets, over the budget {} (budgets.morphTargets). Each keeps the "
                               "offsets of its vertices in GPU memory and costs a blend per vertex while its weight "
                               "is not 0.",
                               mostTargets, over_on(mostTargets, &GltfSkinBudget::morphTargets)));
        if (skins.size() > lowest(&GltfSkinBudget::palettes))
            f_.hit("skin_palettes_heavy", "", 1,
                   std::format("It has {} skins, over the budget {} (budgets.skinPalettes). Each is a palette of its "
                               "own, computed and uploaded every frame for every instance.",
                               skins.size(), over_on(skins.size(), &GltfSkinBudget::palettes)));

        // influences per vertex (counted by check_skin_weights)
        const std::size_t influenceLimit = lowest(&GltfSkinBudget::influences);
        std::size_t heavy = 0, most = 0;
        for (std::size_t n = 0; n < influenceCounts_.size(); ++n) {
            if (n <= influenceLimit || influenceCounts_[n] == 0) continue;
            heavy = sat_add(heavy, influenceCounts_[n]);
            most = n;
        }
        if (heavy == 0) return;
        f_.hit("skin_influences_heavy", "", heavy,
               std::format("{} vertices follow up to {} joints, over the budget {} (budgets.vertexInfluences). Each "
                           "influence is one more matrix blended per vertex in every pass.",
                           heavy, most, over_on(most, &GltfSkinBudget::influences)));
        f_.buckets["skin_influences_heavy"].hint = std::format(
            "assets.optimize_skin {{\"path\":\"{{path}}\",\"maxInfluences\":{},\"overwrite\":true}} keeps the heaviest "
            "of each vertex and renormalises them. Or raise budgets.vertexInfluences in factoria.json.",
            std::min<std::size_t>(influenceLimit, std::size_t(kSkinMaxInfluences)));
    }

    // ---- element scans (each only on an accessor that passed classify_all) ----

    const PositionScan& scan_positions(const cgltf_accessor* a) {
        auto [it, fresh] = positions_.try_emplace(a);
        if (!fresh) return it->second;
        PositionScan& s = it->second;
        if (!spend(a->count)) return s;
        for (cgltf_size i = 0; i < a->count; ++i) {
            cgltf_float v[4] = {0, 0, 0, 0};
            if (!cgltf_accessor_read_float(a, i, v, 3)) continue;
            if (!std::isfinite(v[0]) || !std::isfinite(v[1]) || !std::isfinite(v[2])) {
                ++s.nonFinite;
                continue;
            }
            const double p[3] = {v[0], v[1], v[2]};
            s.bounds.add(p);
        }
        if (s.nonFinite)
            f_.hit("non_finite", ptr("accessors", index_of(a)), s.nonFinite);
        else if (!a->normalized && a->component_type == cgltf_component_type_r_32f && a->has_min && a->has_max &&
                 s.bounds.any && !minmax_has_three(a)) {
            f_.hit("bounds_mismatch", ptr("accessors", index_of(a)), 1, "Its min and max must have 3 numbers each.");
        } else if (!a->normalized && a->component_type == cgltf_component_type_r_32f && a->has_min && a->has_max &&
                   s.bounds.any) {
            const double tol = 1e-4 * std::max(1.0, s.bounds.extent());
            for (int k = 0; k < 3; ++k)
                if (std::abs(a->min[k] - s.bounds.mn[k]) > tol || std::abs(a->max[k] - s.bounds.mx[k]) > tol) {
                    f_.hit("bounds_mismatch", ptr("accessors", index_of(a)));
                    break;
                }
        }
        return s;
    }

    void scan_normals(const cgltf_accessor* a) {
        if (!normalsDone_.insert(a).second || !spend(a->count)) return;
        std::size_t bad = 0, nonFinite = 0;
        for (cgltf_size i = 0; i < a->count; ++i) {
            cgltf_float v[4] = {0, 0, 0, 0};
            if (!cgltf_accessor_read_float(a, i, v, 3)) continue;
            if (!std::isfinite(v[0]) || !std::isfinite(v[1]) || !std::isfinite(v[2])) {
                ++nonFinite;
                continue;
            }
            const double len = std::sqrt(double(v[0]) * v[0] + double(v[1]) * v[1] + double(v[2]) * v[2]);
            if (std::abs(len - 1.0) > 0.05) ++bad;
        }
        f_.hit("non_finite", ptr("accessors", index_of(a)), nonFinite);
        f_.hit("normals_not_unit", ptr("accessors", index_of(a)), bad);
    }

    void scan_uvs(const cgltf_accessor* a) {
        if (!uvDone_.insert(a).second || !spend(a->count)) return;
        std::size_t nonFinite = 0;
        for (cgltf_size i = 0; i < a->count; ++i) {
            cgltf_float v[4] = {0, 0, 0, 0};
            if (!cgltf_accessor_read_float(a, i, v, 2)) continue;
            if (!std::isfinite(v[0]) || !std::isfinite(v[1])) ++nonFinite;
        }
        f_.hit("non_finite", ptr("accessors", index_of(a)), nonFinite);
    }

    // The textures a material points at (every texture slot, the extensions' included).
    static std::vector<const cgltf_texture_view*> texture_views(const cgltf_material& m) {
        std::vector<const cgltf_texture_view*> v{&m.normal_texture, &m.occlusion_texture, &m.emissive_texture};
        if (m.has_pbr_metallic_roughness) {
            v.push_back(&m.pbr_metallic_roughness.base_color_texture);
            v.push_back(&m.pbr_metallic_roughness.metallic_roughness_texture);
        }
        if (m.has_pbr_specular_glossiness) {
            v.push_back(&m.pbr_specular_glossiness.diffuse_texture);
            v.push_back(&m.pbr_specular_glossiness.specular_glossiness_texture);
        }
        if (m.has_clearcoat) {
            v.push_back(&m.clearcoat.clearcoat_texture);
            v.push_back(&m.clearcoat.clearcoat_roughness_texture);
            v.push_back(&m.clearcoat.clearcoat_normal_texture);
        }
        if (m.has_transmission) v.push_back(&m.transmission.transmission_texture);
        if (m.has_specular) {
            v.push_back(&m.specular.specular_texture);
            v.push_back(&m.specular.specular_color_texture);
        }
        if (m.has_volume) v.push_back(&m.volume.thickness_texture);
        if (m.has_sheen) {
            v.push_back(&m.sheen.sheen_color_texture);
            v.push_back(&m.sheen.sheen_roughness_texture);
        }
        if (m.has_iridescence) {
            v.push_back(&m.iridescence.iridescence_texture);
            v.push_back(&m.iridescence.iridescence_thickness_texture);
        }
        if (m.has_diffuse_transmission) {
            v.push_back(&m.diffuse_transmission.diffuse_transmission_texture);
            v.push_back(&m.diffuse_transmission.diffuse_transmission_color_texture);
        }
        if (m.has_anisotropy) v.push_back(&m.anisotropy.anisotropy_texture);
        return v;
    }

    const cgltf_accessor* attribute(const cgltf_primitive& p, cgltf_attribute_type type, int index) const {
        for (cgltf_size i = 0; i < p.attributes_count; ++i)
            if (p.attributes[i].type == type && p.attributes[i].index == index) return p.attributes[i].data;
        return nullptr;
    }

    void check_primitives() {
        GltfValidateStats& st = report_.stats;
        for (std::size_t mi = 0; mi < d_->meshes_count; ++mi) {
            const cgltf_mesh& mesh = d_->meshes[mi];
            Bounds& mb = meshBounds_[&mesh];
            for (std::size_t pi = 0; pi < mesh.primitives_count; ++pi) {
                const cgltf_primitive& prim = mesh.primitives[pi];
                const std::string where = std::format("/meshes/{}/primitives/{}", mi, pi);
                ++st.primitives;
                const cgltf_accessor* pos = attribute(prim, cgltf_attribute_type_position, 0);
                // all attributes agree on the vertex count
                if (pos)
                    for (cgltf_size a = 0; a < prim.attributes_count; ++a)
                        if (prim.attributes[a].data && prim.attributes[a].data->count != pos->count) {
                            f_.hit("attribute_count", where, 1,
                                   std::format("POSITION has {} elements, {} has {}.", std::size_t(pos->count),
                                               prim.attributes[a].name ? prim.attributes[a].name : "an attribute",
                                               std::size_t(prim.attributes[a].data->count)));
                            break;
                        }
                const std::size_t vertexCount = pos ? std::size_t(pos->count) : 0;
                st.vertices = sat_add(st.vertices, vertexCount);
                const bool triangles = prim.type == cgltf_primitive_type_triangles;
                if (triangles)
                    st.triangles = sat_add(st.triangles, (prim.indices ? prim.indices->count : vertexCount) / 3);

                PositionScan posScan;
                const bool posOk = pos && pos->type == cgltf_type_vec3 && readable(pos);
                if (posOk) {
                    posScan = scan_positions(pos);
                    mb.add(posScan.bounds);
                } else if (pos && pos->has_min && pos->has_max && pos->type == cgltf_type_vec3 && !pos->normalized &&
                           pos->component_type == cgltf_component_type_r_32f) {
                    const double lo[3] = {pos->min[0], pos->min[1], pos->min[2]},
                                 hi[3] = {pos->max[0], pos->max[1], pos->max[2]};
                    if (std::isfinite(lo[0] + lo[1] + lo[2] + hi[0] + hi[1] + hi[2])) {
                        mb.add(lo);
                        mb.add(hi);
                    }
                }
                if (const cgltf_accessor* n = attribute(prim, cgltf_attribute_type_normal, 0);
                    n && n->type == cgltf_type_vec3 && readable(n))
                    scan_normals(n);
                for (int set = 0; set < 8; ++set)
                    if (const cgltf_accessor* uv = attribute(prim, cgltf_attribute_type_texcoord, set);
                        uv && uv->type == cgltf_type_vec2 && readable(uv))
                        scan_uvs(uv);

                check_indices(prim, where, pos, posOk ? &posScan : nullptr, triangles);
                check_material(prim, where);
            }
        }
    }

    void check_indices(const cgltf_primitive& prim, const std::string& where, const cgltf_accessor* pos,
                       const PositionScan* posScan, bool triangles) {
        if (!pos) return;
        const cgltf_accessor* idx = prim.indices;
        if (idx && (idx->type != cgltf_type_scalar || !readable(idx))) idx = nullptr;
        if (idx && !spend(idx->count)) return;
        std::size_t outOfRange = 0;
        if (idx)
            for (cgltf_size i = 0; i < idx->count; ++i)
                if (cgltf_accessor_read_index(idx, i) >= pos->count) ++outOfRange;
        f_.hit("index_out_of_range", where, outOfRange);
        if (!triangles || !posScan || outOfRange || (prim.indices && !idx)) return;
        // No bounds: the position scan did not run (its budget ran out: the `truncated` finding says so), so the area threshold would be
        // taken from an extent of 0 and flag nearly every triangle.
        if (!posScan->bounds.any) return;
        const std::size_t n = (idx ? idx->count : pos->count) / 3;
        if (!spend(sat_mul(n, 3))) return;
        const double ext = posScan->bounds.extent();
        const double minArea2 = std::max(1e-7 * ext * ext, 1e-14);  // twice the area
        std::size_t degenerate = 0;
        std::string first;
        for (std::size_t t = 0; t < n; ++t) {
            std::size_t v[3];
            for (int c = 0; c < 3; ++c)
                v[c] = idx ? cgltf_accessor_read_index(idx, t * 3 + std::size_t(c)) : t * 3 + std::size_t(c);
            bool bad = v[0] == v[1] || v[1] == v[2] || v[2] == v[0];
            if (!bad) {
                double p[3][3];
                bool ok = true;
                for (int c = 0; c < 3; ++c) {
                    cgltf_float q[4] = {0, 0, 0, 0};
                    ok = ok && cgltf_accessor_read_float(pos, v[c], q, 3);
                    for (int k = 0; k < 3; ++k) p[c][k] = q[k];
                }
                if (!ok || !std::isfinite(p[0][0] + p[0][1] + p[0][2] + p[1][0] + p[1][1] + p[1][2] + p[2][0] +
                                          p[2][1] + p[2][2]))
                    continue;
                const double e1[3] = {p[1][0] - p[0][0], p[1][1] - p[0][1], p[1][2] - p[0][2]},
                             e2[3] = {p[2][0] - p[0][0], p[2][1] - p[0][1], p[2][2] - p[0][2]};
                const double cx = e1[1] * e2[2] - e1[2] * e2[1], cy = e1[2] * e2[0] - e1[0] * e2[2],
                             cz = e1[0] * e2[1] - e1[1] * e2[0];
                bad = std::sqrt(cx * cx + cy * cy + cz * cz) <= minArea2;
            }
            if (!bad) continue;
            if (degenerate++ == 0) first = std::format("{} (triangle {})", where, t);
        }
        f_.hit("degenerate", first, degenerate);
    }

    void check_material(const cgltf_primitive& prim, const std::string& where) {
        if (!prim.material) return;
        bool normalMapped = prim.material->normal_texture.texture != nullptr;
        if (normalMapped && !attribute(prim, cgltf_attribute_type_tangent, 0)) f_.hit("tangents_missing", where);
        for (const cgltf_texture_view* v : texture_views(*prim.material)) {
            if (!v->texture) continue;
            if (!attribute(prim, cgltf_attribute_type_texcoord, std::max(0, int(v->texcoord)))) {
                f_.hit("texcoord_missing", where, 1, std::format("It needs TEXCOORD_{}.", int(v->texcoord)));
                break;
            }
        }
    }

    // ---- nodes: skins, transforms, bounds ----

    void check_skin_weights(const cgltf_node& node, std::size_t nodeIndex) {
        if (!skinScanDone_.insert({node.skin, node.mesh}).second) return;
        const std::size_t joints = node.skin->joints_count;
        for (cgltf_size pi = 0; pi < node.mesh->primitives_count; ++pi) {
            const cgltf_primitive& prim = node.mesh->primitives[pi];
            // The pairs of JOINTS_n / WEIGHTS_n the loader reads: the weights of a vertex add up over all of them.
            const cgltf_accessor* js[kSkinReadSets] = {};
            const cgltf_accessor* ws[kSkinReadSets] = {};
            bool allWeights = true;
            std::size_t work = 0;
            for (int set = 0; set < kSkinReadSets; ++set) {
                const cgltf_accessor* j = attribute(prim, cgltf_attribute_type_joints, set);
                const cgltf_accessor* w = attribute(prim, cgltf_attribute_type_weights, set);
                if (!j || j->type != cgltf_type_vec4 || !readable(j)) continue;
                js[set] = j;
                if (w && w->type == cgltf_type_vec4 && w->count == j->count && readable(w))
                    ws[set] = w;
                else
                    allWeights = false;
                work = sat_add(work, sat_mul(j->count, ws[set] ? 2 : 1));
            }
            if (work == 0) continue;
            if (!spend(work)) return;
            cgltf_size vertices = 0;
            for (const cgltf_accessor* j : js)
                if (j) vertices = std::max(vertices, j->count);
            const bool haveW = allWeights && ws[0];
            std::size_t outOfRange = 0, notNormal = 0, tooMany = 0;
            for (cgltf_size v = 0; v < vertices; ++v) {
                bool bad = false;
                double sum = 0;
                std::array<cgltf_uint, 4 * kSkinReadSets> bound{};
                std::size_t influences = 0;  // the joints this vertex follows with a weight above 0
                for (int set = 0; set < kSkinReadSets; ++set) {
                    if (!js[set] || v >= js[set]->count) continue;
                    cgltf_uint ji[4] = {0, 0, 0, 0};
                    cgltf_float wi[4] = {0, 0, 0, 0};
                    if (set == 0 && !ws[set]) wi[0] = 1;
                    cgltf_accessor_read_uint(js[set], v, ji, 4);
                    if (ws[set]) cgltf_accessor_read_float(ws[set], v, wi, 4);
                    for (int k = 0; k < 4; ++k) {
                        sum += double(wi[k]);
                        if (wi[k] <= 0) continue;
                        if (ji[k] >= joints)
                            bad = true;
                        else if (std::find(bound.begin(), bound.begin() + std::ptrdiff_t(influences), ji[k]) ==
                                 bound.begin() + std::ptrdiff_t(influences))
                            bound[influences++] = ji[k];
                    }
                }
                if (bad) ++outOfRange;
                if (influences > std::size_t(kSkinMaxInfluences)) ++tooMany;
                ++influenceCounts_[std::min(influences, influenceCounts_.size() - 1)];
                if (haveW && !(std::abs(sum - 1.0) <= 0.01)) ++notNormal;
            }
            const std::string where = std::format("/meshes/{}/primitives/{} (node {})",
                                                  std::size_t(node.mesh - d_->meshes), std::size_t(pi), nodeIndex);
            f_.hit("joint_out_of_range", where, outOfRange, std::format("The skin has {} joints.", joints));
            f_.hit("too_many_influences", where, tooMany);
            if (haveW && weightsDone_.insert(ws[0]).second) f_.hit("weights_not_normalised", where, notNormal);
        }
    }

    void check_nodes() {
        const WorldMatrices matrices = world_matrices(d_);
        const std::vector<char> showsMesh = subtrees_with_mesh();
        Bounds world;
        for (std::size_t ni = 0; ni < d_->nodes_count; ++ni) {
            const cgltf_node& node = d_->nodes[ni];
            if (matrices.cyclic[ni]) {
                f_.hit("node_cycle", ptr("nodes", ni));
                continue;
            }
            const Mat& w = matrices.world[ni];
            if (determinant3(w) < 0) f_.hit("mirrored_node", ptr("nodes", ni));
            if (!node.parent && (node.has_scale || node.has_matrix) && showsMesh[ni]) {
                const double sx =
                    std::sqrt(double(w.m[0]) * w.m[0] + double(w.m[1]) * w.m[1] + double(w.m[2]) * w.m[2]);
                if (std::isfinite(sx) && (sx > 2.0 || sx < 0.5) && sx > 0)
                    f_.hit("root_scale", ptr("nodes", ni), 1, std::format("It scales by {:.4g}.", sx));
            }
            if (!node.mesh) continue;
            if (node.skin) check_skin_weights(node, ni);
            const Bounds& mb = meshBounds_[node.mesh];
            if (!mb.any) continue;
            for (int corner = 0; corner < 8; ++corner) {
                const double c[3] = {corner & 1 ? mb.mx[0] : mb.mn[0], corner & 2 ? mb.mx[1] : mb.mn[1],
                                     corner & 4 ? mb.mx[2] : mb.mn[2]};
                double p[3];
                for (int r = 0; r < 3; ++r) p[r] = w.m[r] * c[0] + w.m[4 + r] * c[1] + w.m[8 + r] * c[2] + w.m[12 + r];
                if (std::isfinite(p[0] + p[1] + p[2])) world.add(p);
            }
        }
        if (world.any) {
            GltfValidateStats& s = report_.stats;
            s.hasBounds = true;
            for (int k = 0; k < 3; ++k) {
                s.bmin[k] = world.mn[k];
                s.bmax[k] = world.mx[k];
            }
            const double size[3] = {world.mx[0] - world.mn[0], world.mx[1] - world.mn[1], world.mx[2] - world.mn[2]};
            const double biggest = std::max({size[0], size[1], size[2]});
            const std::string dims = std::format("It measures {:.4g} x {:.4g} x {:.4g} m.", size[0], size[1], size[2]);
            if (biggest > 0 && (biggest < 0.02 || biggest > 100)) f_.hit("units", "", 1, dims);
            if (size[2] > 2 * size[0] && size[2] > 2 * size[1] && size[1] < 0.6 * size[0] && size[2] > 0.1)
                f_.hit("up_axis", "", 1, dims);
        }
    }

    // For each node: does it or a node below it show a mesh. Walks up from each mesh node and stops at a node already marked, so each
    // node is visited once, loops included.
    std::vector<char> subtrees_with_mesh() const {
        std::vector<char> shows(d_->nodes_count, 0);
        for (std::size_t i = 0; i < d_->nodes_count; ++i) {
            if (!d_->nodes[i].mesh) continue;
            for (const cgltf_node* n = &d_->nodes[i]; n; n = n->parent) {
                char& mark = shows[std::size_t(n - d_->nodes)];
                if (mark) break;
                mark = 1;
            }
        }
        return shows;
    }

    // ---- unused data ----

    void check_unused() {
        std::vector<char> mesh(d_->meshes_count), material(d_->materials_count), texture(d_->textures_count),
            image(d_->images_count), accessor(d_->accessors_count), view(d_->buffer_views_count);
        auto mark = [](std::vector<char>& v, const void* item, const void* base, std::size_t size) {
            if (!item) return;
            const std::size_t i = std::size_t(static_cast<const char*>(item) - static_cast<const char*>(base)) / size;
            if (i < v.size()) v[i] = 1;
        };
        auto markAccessor = [&](const cgltf_accessor* a) { mark(accessor, a, d_->accessors, sizeof(cgltf_accessor)); };
        auto markAttributes = [&](const cgltf_attribute* attrs, cgltf_size n) {
            for (cgltf_size i = 0; i < n; ++i) markAccessor(attrs[i].data);
        };
        for (std::size_t i = 0; i < d_->nodes_count; ++i) {
            const cgltf_node& n = d_->nodes[i];
            mark(mesh, n.mesh, d_->meshes, sizeof(cgltf_mesh));
            if (n.has_mesh_gpu_instancing)
                markAttributes(n.mesh_gpu_instancing.attributes, n.mesh_gpu_instancing.attributes_count);
        }
        for (std::size_t mi = 0; mi < d_->meshes_count; ++mi)
            for (cgltf_size pi = 0; pi < d_->meshes[mi].primitives_count; ++pi) {
                const cgltf_primitive& p = d_->meshes[mi].primitives[pi];
                mark(material, p.material, d_->materials, sizeof(cgltf_material));
                for (cgltf_size k = 0; k < p.mappings_count; ++k)
                    mark(material, p.mappings[k].material, d_->materials, sizeof(cgltf_material));
                markAccessor(p.indices);
                markAttributes(p.attributes, p.attributes_count);
                for (cgltf_size t = 0; t < p.targets_count; ++t)
                    markAttributes(p.targets[t].attributes, p.targets[t].attributes_count);
                if (p.has_draco_mesh_compression) {
                    mark(view, p.draco_mesh_compression.buffer_view, d_->buffer_views, sizeof(cgltf_buffer_view));
                    markAttributes(p.draco_mesh_compression.attributes, p.draco_mesh_compression.attributes_count);
                }
            }
        for (std::size_t i = 0; i < d_->skins_count; ++i) markAccessor(d_->skins[i].inverse_bind_matrices);
        for (std::size_t i = 0; i < d_->animations_count; ++i)
            for (cgltf_size s = 0; s < d_->animations[i].samplers_count; ++s) {
                markAccessor(d_->animations[i].samplers[s].input);
                markAccessor(d_->animations[i].samplers[s].output);
            }
        for (std::size_t i = 0; i < d_->materials_count; ++i)
            for (const cgltf_texture_view* v : texture_views(d_->materials[i]))
                mark(texture, v->texture, d_->textures, sizeof(cgltf_texture));
        for (std::size_t i = 0; i < d_->textures_count; ++i) {
            const cgltf_texture& t = d_->textures[i];
            mark(image, t.image, d_->images, sizeof(cgltf_image));
            mark(image, t.basisu_image, d_->images, sizeof(cgltf_image));
            mark(image, t.webp_image, d_->images, sizeof(cgltf_image));
        }
        for (std::size_t i = 0; i < d_->accessors_count; ++i) {
            const cgltf_accessor& a = d_->accessors[i];
            mark(view, a.buffer_view, d_->buffer_views, sizeof(cgltf_buffer_view));
            if (a.is_sparse) {
                mark(view, a.sparse.indices_buffer_view, d_->buffer_views, sizeof(cgltf_buffer_view));
                mark(view, a.sparse.values_buffer_view, d_->buffer_views, sizeof(cgltf_buffer_view));
            }
        }
        for (std::size_t i = 0; i < d_->images_count; ++i)
            mark(view, d_->images[i].buffer_view, d_->buffer_views, sizeof(cgltf_buffer_view));
        auto report = [&](const char* code, const char* what, const std::vector<char>& used) {
            for (std::size_t i = 0; i < used.size(); ++i)
                if (!used[i]) f_.hit(code, ptr(what, i));
        };
        report("unused_meshes", "meshes", mesh);
        report("unused_materials", "materials", material);
        report("unused_textures", "textures", texture);
        report("unused_images", "images", image);
        report("unused_accessors", "accessors", accessor);
        report("unused_buffer_views", "bufferViews", view);
    }
};

void finish(Finder& f, std::string_view path, GltfValidateReport& report) {
    // errors first, then warnings, then info; inside a group the table's order
    for (const char* severity : {"error", "warning", "info"})
        for (const KindInfo& k : kKinds) {
            if (std::strcmp(k.severity, severity) != 0) continue;
            auto it = f.buckets.find(k.code);
            if (it == f.buckets.end() || it->second.count == 0) continue;
            if (std::find(f.opt.ignore.begin(), f.opt.ignore.end(), k.code) != f.opt.ignore.end()) continue;
            const Bucket& b = it->second;
            GltfFinding out;
            out.code = k.code;
            out.severity = k.severity;
            out.count = b.count;
            out.samples = b.samples;
            out.message = replace_path(k.message, path);
            if (!b.detail.empty()) out.message += " " + b.detail;
            if (!b.samples.empty()) {
                out.message += " Where: " + join(b.samples, ", ");
                if (b.count > b.samples.size())
                    out.message += std::format(" (and {} more)", b.count - b.samples.size());
                out.message += ".";
            }
            out.hint = replace_path(b.hint.empty() ? std::string(k.hint) : b.hint, path);
            if (out.severity == "error")
                ++report.errors;
            else if (out.severity == "warning")
                ++report.warnings;
            else
                ++report.infos;
            report.findings.push_back(std::move(out));
        }
}

}  // namespace

GltfSkinBudget gltf_default_skin_budget(std::string_view platform) {
    GltfSkinBudget b;
    b.platform = std::string(platform);
    if (platform == "android" || platform == "ios" || platform == "mobile") {
        b.joints = 64;
        b.influences = 4;
        b.vertices = 30000;
        b.morphTargets = 52;
        b.palettes = 4;
    } else if (platform == "web") {
        b.joints = 128;
        b.influences = 4;
        b.vertices = 50000;
        b.morphTargets = 52;
        b.palettes = 8;
    }
    return b;
}

bool is_skin_budget_code(std::string_view code) {
    return code == "skin_joints_heavy" || code == "skin_influences_heavy" || code == "skinned_vertices_heavy" ||
           code == "morph_targets_heavy" || code == "skin_palettes_heavy";
}

const std::vector<GltfValidateKind>& gltf_validate_kinds() {
    static const std::vector<GltfValidateKind> kinds = [] {
        std::vector<GltfValidateKind> v;
        for (const KindInfo& k : kKinds) v.push_back({k.code, k.severity, k.doc});
        return v;
    }();
    return kinds;
}

GltfValidateReport validate_gltf(const std::vector<std::uint8_t>& bytes, std::string_view pathView,
                                 const GltfValidateOptions& options) {
    GltfValidateReport report;
    const std::string path(pathView);
    Finder early{options};
    auto unreadable = [&](const std::string& detail) {
        early.hit("unreadable", "", 1, detail);
        finish(early, path, report);
        return report;
    };
    if (auto fit = gltf_check_limits(bytes.data(), bytes.size(), path, options.limits); !fit)
        return unreadable(fit.error().message + " " + fit.error().hint);

    cgltf_options opts{};
    opts.file.read = &sidecar_read;
    opts.file.release = &sidecar_release;
    cgltf_data* data = nullptr;
    const cgltf_result parsed = cgltf_parse(&opts, bytes.data(), bytes.size(), &data);
    if (parsed != cgltf_result_success)
        return unreadable(std::format("cgltf could not parse it (error code {}).", int(parsed)));
    struct Guard {
        cgltf_data* d;
        ~Guard() { cgltf_free(d); }
    } guard{data};
    if (auto sizes = gltf_check_buffer_sizes(data, path); !sizes) return unreadable(sizes.error().message);
    report.stats.parsed = true;

    // the buffers, one by one (cgltf_load_buffers stops at the first it cannot read). Nothing is copied: the data of a buffer
    // points into `bytes` (a GLB's BIN chunk) or into what readSidecar returned, and cgltf never frees it.
    Finder missing{options};
    for (cgltf_size i = 0; i < data->buffers_count; ++i) {
        cgltf_buffer& b = data->buffers[i];
        if (b.data) continue;
        if (!b.uri) {
            // the BIN chunk of a .glb is buffer 0 and has no uri (the rule of cgltf_load_buffers)
            if (i == 0 && data->bin) {
                if (data->bin_size < b.size) {
                    missing.hit("buffer_missing", ptr("buffers", i), 1,
                                std::format("The BIN chunk holds {} bytes, the file declares {}.",
                                            std::size_t(data->bin_size), std::size_t(b.size)));
                    continue;
                }
                b.data = const_cast<void*>(data->bin);
                b.data_free_method = cgltf_data_free_method_none;
            } else {
                missing.hit("buffer_missing", ptr("buffers", i), 1,
                            std::format("Buffer {} has no uri and no BIN chunk.", std::size_t(i)));
            }
            continue;
        }
        if (std::strncmp(b.uri, "data:", 5) == 0) {
            // a base64 data URI: decoded here (its declared size was checked against the payload by gltf_check_buffer_sizes)
            const char* comma = std::strchr(b.uri, ',');
            void* mem = nullptr;
            if (comma && comma - b.uri >= 7 && std::strncmp(comma - 7, ";base64", 7) == 0 &&
                cgltf_load_buffer_base64(&opts, b.size, comma + 1, &mem) == cgltf_result_success) {
                b.data = mem;
                b.data_free_method = cgltf_data_free_method_memory_free;
            } else {
                missing.hit("buffer_missing", ptr("buffers", i), 1, "Its data URI is not valid base64.");
            }
            continue;
        }
        std::string uri = b.uri;
        std::vector<char> decoded(uri.begin(), uri.end());
        decoded.push_back('\0');
        cgltf_decode_uri(decoded.data());
        const std::string rel(decoded.data());
        std::string why;
        const std::vector<std::uint8_t>* content = nullptr;
        if (!safe_relative_uri(rel))
            why = std::format("'{}' is not a file inside the model's folder.", rel);
        else if (!options.readSidecar)
            why = std::format("Missing: '{}'.", rel);
        else {
            content = options.readSidecar(rel, why);
            if (!content && why.empty()) why = std::format("Missing: '{}'.", rel);
        }
        if (content && content->size() < b.size) {
            why = std::format("'{}' holds {} bytes, the file declares {}.", rel, content->size(), std::size_t(b.size));
            content = nullptr;
        }
        if (!content) {
            missing.hit("buffer_missing", ptr("buffers", i), 1, why);
            continue;
        }
        b.data = const_cast<std::uint8_t*>(content->data());
        b.data_free_method = cgltf_data_free_method_none;
    }

    Validator v(data, path, options, report);
    v.run();
    for (auto& [code, bucket] : missing.buckets) v.finder().buckets[code] = std::move(bucket);
    finish(v.finder(), path, report);
    return report;
}

}  // namespace fa
