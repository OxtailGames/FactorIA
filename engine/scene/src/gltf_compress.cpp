// compress_glb / compress_gltf: KHR_mesh_quantization + EXT_meshopt_compression writer (gltf_compress.h). The glTF is handled as JSON
// plus its one binary buffer; the output is built from scratch (a new buffer, new buffer views for what changed) so that nothing of
// the old layout is half kept. Everything is read through bounds-checked 64-bit arithmetic: a file is hostile until it is not.
#include "fa/scene/gltf_compress.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <format>
#include <map>
#include <optional>
#include <set>

#include <meshoptimizer.h>

#include "fa/core/json.h"
#include "fa/scene/gltf_file.h"

namespace fa {

namespace {

constexpr int kByte = 5120, kUByte = 5121, kShort = 5122, kUShort = 5123, kUInt = 5125, kFloat = 5126;
constexpr int kArrayBuffer = 34962, kElementBuffer = 34963;
constexpr std::uint32_t kJsonChunk = 0x4E4F534Au, kBinChunk = 0x004E4942u;
constexpr const char* kMeshopt = "EXT_meshopt_compression";
constexpr const char* kQuantization = "KHR_mesh_quantization";
// Stream version 0 is the one every decoder of the extension reads (the newer one is not in the older libraries of other tools).
constexpr int kVertexVersion = 0;
constexpr int kNormalBits = 8;  // octahedral filter, stride 4: about half a degree

std::size_t comp_size(int c) {
    switch (c) {
        case kByte:
        case kUByte: return 1;
        case kShort:
        case kUShort: return 2;
        case kUInt:
        case kFloat: return 4;
        default: return 0;
    }
}

// Components of a vector type; 0 for the matrices (never touched: they are not vertex data) and unknown names.
std::size_t type_count(const std::string& t) {
    if (t == "SCALAR") return 1;
    if (t == "VEC2") return 2;
    if (t == "VEC3") return 3;
    if (t == "VEC4") return 4;
    return 0;
}

const char* type_name(std::size_t n) {
    switch (n) {
        case 1: return "SCALAR";
        case 2: return "VEC2";
        case 3: return "VEC3";
        default: return "VEC4";
    }
}

std::uint64_t round_up4(std::uint64_t n) { return (n + 3) / 4 * 4; }

const Json* member(const Json& o, const char* key) {
    if (!o.is_object()) return nullptr;
    auto it = o.find(key);
    return it == o.end() ? nullptr : &*it;
}

// A whole number of 0 or more.
bool whole_of(const Json* j, std::uint64_t& out) {
    if (!j || !j->is_number_integer()) return false;
    if (j->is_number_unsigned()) {
        out = j->get<std::uint64_t>();
        return true;
    }
    const std::int64_t v = j->get<std::int64_t>();
    if (v < 0) return false;
    out = std::uint64_t(v);
    return true;
}

bool whole_member(const Json& o, const char* key, std::uint64_t& out) { return whole_of(member(o, key), out); }

std::string pointer_of(const char* array, std::size_t i) { return std::format("/{}/{}", array, i); }

void put_u16(std::string& s, std::uint32_t v) {
    s.push_back(char(v & 0xFF));
    s.push_back(char(v >> 8 & 0xFF));
}
void put_u32(std::string& s, std::uint32_t v) {
    for (int i = 0; i < 4; ++i) s.push_back(char(v >> (8 * i) & 0xFF));
}

std::uint32_t get_u32(const unsigned char* p) {
    return std::uint32_t(p[0]) | std::uint32_t(p[1]) << 8 | std::uint32_t(p[2]) << 16 | std::uint32_t(p[3]) << 24;
}

int quantize_unorm(double v, int bits) {
    const double scale = double((1u << bits) - 1);
    return int(std::lround(std::clamp(v, 0.0, 1.0) * scale));
}
int quantize_snorm16(double v) { return int(std::lround(std::clamp(v, -1.0, 1.0) * 32767.0)); }

// ---- what a mesh stream is for ----------------------------------------------------------------------------------------

enum class Kind : std::uint8_t { None, Keep, Position, Normal, Tangent, Uv, Color, Weights, Plain, Tris, Seq };

struct Use {
    Kind kind = Kind::None;
    int mesh = -1;  // Position: the mesh whose bounds quantise it
};

// An accessor used by two kinds of stream (or two meshes, for a position) is read as it is: copied, never quantised.
void mark(Use& u, Kind k, int mesh) {
    if (u.kind == Kind::Keep) return;
    if (k == Kind::Keep || (u.kind != Kind::None && u.kind != k)) {
        const bool trisAndSeq = (u.kind == Kind::Tris && k == Kind::Seq) || (u.kind == Kind::Seq && k == Kind::Tris);
        u.kind = k == Kind::Keep ? Kind::Keep : (trisAndSeq ? Kind::Seq : Kind::Plain);
        return;
    }
    if (u.kind == Kind::None) {
        u.kind = k;
        u.mesh = mesh;
    } else if (k == Kind::Position && u.mesh != mesh) {
        u.kind = Kind::Plain;
    }
}

struct Src {
    int comp = 0;
    std::size_t n = 0;  // components
    bool normalized = false;
    std::uint64_t count = 0;
    std::size_t elem = 0;                  // bytes of one element
    std::uint64_t offset = 0, stride = 0;  // position of element 0 in the buffer; bytes between elements
};

struct Stream {
    std::string data;  // count * stride bytes
    std::uint64_t count = 0;
    std::size_t stride = 0;
    int comp = 0;
    bool normalized = false;
    std::size_t n = 0;
    bool formatChanged = false;
    bool needsQuantization = false;  // KHR_mesh_quantization must be in the file for this accessor
    const char* filter = nullptr;
    bool index = false, triangles = false;
    bool hasMinMax = false;
    Json minv, maxv;
};

struct MeshInfo {
    std::vector<std::size_t> users;  // nodes that show the mesh
    bool skinned = false, morph = false, instanced = false;
    bool quantPosition = false;
    float c[3] = {0, 0, 0}, h[3] = {1, 1, 1};  // dequantisation: position = c + h * (int16 / 32767)
};

struct Ctx {
    Json doc;
    std::string bin;
    const GltfCompressOptions& opt;
    std::vector<std::string> notes;
    std::uint64_t produced = 0;

    void note(std::string s) {
        if (notes.size() < 8 && std::find(notes.begin(), notes.end(), s) == notes.end()) notes.push_back(std::move(s));
    }
    Error fail(const std::string& pointer, const std::string& what, const std::string& fix) const {
        return make_error(std::format("'{}': {}: {}", opt.path, pointer, what), fix);
    }
    const Json* array(const char* key) const {
        const Json* a = member(doc, key);
        return a && a->is_array() ? a : nullptr;
    }
    // The output of the encoders counts like a decoded file: bounded before it is allocated.
    Result<void> reserve(std::uint64_t bytes, const std::string& pointer) {
        produced = bytes > UINT64_MAX - produced ? UINT64_MAX : produced + bytes;
        return check_import_limit(opt.limits, ImportLimit::DecompressedBytes, produced, opt.path,
                                  std::format("{}: the streams to write come to {} bytes in all", pointer, produced));
    }
};

// The data of accessor `acc` inside the buffer, or nothing when it is left alone (no buffer view, sparse, a matrix, no elements).
// A view or accessor that reaches outside the buffer is an error: the engine would refuse the file at load as well.
Result<std::optional<Src>> source_of(const Ctx& c, std::size_t acc) {
    const Json& a = (*c.array("accessors"))[acc];
    const std::string pointer = pointer_of("accessors", acc);
    if (!a.is_object() || a.contains("sparse")) return std::optional<Src>();
    std::uint64_t bv = 0, comp = 0, count = 0;
    const Json* type = member(a, "type");
    if (!whole_member(a, "bufferView", bv) || !whole_member(a, "componentType", comp) ||
        !whole_member(a, "count", count) || !type || !type->is_string())
        return std::optional<Src>();
    Src s;
    s.comp = int(std::min<std::uint64_t>(comp, 1u << 20));
    s.n = type_count(type->get<std::string>());
    if (s.n == 0 || comp_size(s.comp) == 0 || count == 0) return std::optional<Src>();
    s.normalized =
        member(a, "normalized") && member(a, "normalized")->is_boolean() && member(a, "normalized")->get<bool>();
    s.count = count;
    s.elem = s.n * comp_size(s.comp);
    const Json* views = c.array("bufferViews");
    if (!views || bv >= views->size() || !(*views)[bv].is_object()) return std::optional<Src>();
    const Json& view = (*views)[bv];
    std::uint64_t buffer = 0, vOff = 0, vLen = 0, aOff = 0, vStride = 0;
    whole_member(view, "byteOffset", vOff);
    whole_member(a, "byteOffset", aOff);
    whole_member(view, "byteStride", vStride);
    if (!whole_member(view, "buffer", buffer) || buffer != 0 || !whole_member(view, "byteLength", vLen))
        return std::optional<Src>();
    if (vOff > c.bin.size() || vLen > c.bin.size() - vOff)
        return c.fail(pointer_of("bufferViews", bv), "the view reaches past the end of the buffer",
                      "Export the model again from the tool that made it.");
    s.stride = vStride ? vStride : s.elem;
    if (s.stride < s.elem)
        return c.fail(pointer, "the byteStride of its view is smaller than one element",
                      "Export the model again from the tool that made it.");
    if (aOff > vLen || s.elem > vLen - aOff || (count - 1) > (vLen - aOff - s.elem) / s.stride)
        return c.fail(pointer, "the accessor reaches past its buffer view",
                      "Export the model again from the tool that made it.");
    s.offset = vOff + aOff;
    return std::optional<Src>(s);
}

float read_f32(const Ctx& c, const Src& s, std::uint64_t i, std::size_t k) {
    float f;
    std::memcpy(&f, c.bin.data() + s.offset + i * s.stride + k * 4, 4);
    return f;
}

std::uint32_t read_index(const Ctx& c, const Src& s, std::uint64_t i) {
    const char* p = c.bin.data() + s.offset + i * s.stride;
    if (s.comp == kUByte) return std::uint8_t(*p);
    if (s.comp == kUShort) {
        std::uint16_t v;
        std::memcpy(&v, p, 2);
        return v;
    }
    std::uint32_t v;
    std::memcpy(&v, p, 4);
    return v;
}

// All the floats of a float accessor (count * n), or empty when one is not finite.
std::vector<float> read_floats(const Ctx& c, const Src& s) {
    std::vector<float> v(std::size_t(s.count) * s.n);
    for (std::uint64_t i = 0; i < s.count; ++i)
        for (std::size_t k = 0; k < s.n; ++k) {
            const float f = read_f32(c, s, i, k);
            if (!std::isfinite(f)) return {};
            v[std::size_t(i) * s.n + k] = f;
        }
    return v;
}

bool is_float(const Src& s, std::size_t n) { return s.comp == kFloat && !s.normalized && s.n == n; }

// ---- the streams ------------------------------------------------------------------------------------------------------

Result<Stream> plain_stream(Ctx& c, const Src& s, std::size_t acc) {
    Stream st;
    st.count = s.count;
    st.stride = std::size_t(round_up4(s.elem));
    st.comp = s.comp;
    st.normalized = s.normalized;
    st.n = s.n;
    if (auto r = c.reserve(s.count * st.stride, pointer_of("accessors", acc)); !r.ok()) return r.error();
    st.data.assign(std::size_t(s.count) * st.stride, '\0');
    for (std::uint64_t i = 0; i < s.count; ++i)
        std::memcpy(&st.data[std::size_t(i) * st.stride], c.bin.data() + s.offset + i * s.stride, s.elem);
    return st;
}

// A float unit vector (NORMAL, or the xyz of a TANGENT) to what the options ask: the octahedral filter in four bytes, or
// normalised int16. `w` > 0 keeps a fourth component (the sign of a tangent). False: the values do not fit, the caller copies.
bool direction_stream(Ctx& c, const Src& s, bool tangent, Stream& st) {
    if (!is_float(s, tangent ? 4 : 3)) return false;
    const std::vector<float> v = read_floats(c, s);
    if (v.empty()) return false;
    const std::size_t n = s.n;
    std::vector<float> in(std::size_t(s.count) * 4, 0.0f);
    for (std::uint64_t i = 0; i < s.count; ++i) {
        const float* p = &v[std::size_t(i) * n];
        const double len = std::sqrt(double(p[0]) * p[0] + double(p[1]) * p[1] + double(p[2]) * p[2]);
        if (!(std::fabs(len - 1.0) <= 0.1)) return false;
        if (tangent && !(std::fabs(std::fabs(double(p[3])) - 1.0) <= 0.01)) return false;
        for (int k = 0; k < 3; ++k) in[std::size_t(i) * 4 + k] = float(p[k] / len);
        if (tangent) in[std::size_t(i) * 4 + 3] = p[3] < 0 ? -1.0f : 1.0f;
    }
    st.count = s.count;
    st.formatChanged = true;
    st.needsQuantization = true;
    st.normalized = true;
    if (c.opt.compress) {  // octahedral: x, y, 1, w as four normalised bytes
        st.stride = 4;
        st.comp = kByte;
        st.n =
            tangent
                ? 4
                : 3;  // a NORMAL is a VEC3 whose fourth byte is padding (the filter needs a stride of 4); a TANGENT is a VEC4
        st.filter = "OCTAHEDRAL";
        st.data.assign(std::size_t(s.count) * 4, '\0');
        meshopt_encodeFilterOct(st.data.data(), std::size_t(s.count), 4, kNormalBits, in.data());
    } else {
        st.comp = kShort;
        st.n = tangent ? 4 : 3;
        st.stride = 8;
        st.data.reserve(std::size_t(s.count) * 8);
        for (std::uint64_t i = 0; i < s.count; ++i) {
            for (int k = 0; k < 4; ++k)
                put_u16(st.data,
                        k < int(st.n)
                            ? std::uint32_t(std::uint16_t(std::int16_t(quantize_snorm16(in[std::size_t(i) * 4 + k]))))
                            : 0u);
        }
    }
    return true;
}

// Floats in 0..1 to normalised unsigned integers of `bits` (8 or 16). `limit` is how far outside 0..1 a value may be and still
// be taken for a rounding error of the exporter.
bool unorm_stream(Ctx& c, const Src& s, std::size_t n, int bits, Stream& st) {
    if (!is_float(s, n)) return false;
    const std::vector<float> v = read_floats(c, s);
    if (v.empty()) return false;
    const double limit = 1.0 / double((1u << bits) - 1);
    for (float f : v)
        if (f < -limit || f > 1.0 + limit) return false;
    st.count = s.count;
    st.formatChanged = true;
    st.normalized = true;
    st.n = n;
    st.comp = bits == 8 ? kUByte : kUShort;
    st.stride = bits == 8 ? 4 : std::size_t(round_up4(2 * n));
    st.data.assign(std::size_t(s.count) * st.stride, '\0');
    for (std::uint64_t i = 0; i < s.count; ++i)
        for (std::size_t k = 0; k < n; ++k) {
            const int q = quantize_unorm(v[std::size_t(i) * n + k], bits);
            char* at = &st.data[std::size_t(i) * st.stride + k * (bits / 8)];
            at[0] = char(q & 0xFF);
            if (bits == 16) at[1] = char(q >> 8 & 0xFF);
        }
    return true;
}

// The WEIGHTS_n sets of ONE primitive: unorm8 that add up to exactly 255 over ALL the sets of a vertex (the extra or missing units
// go to the biggest weight), so that a primitive with 8 influences keeps weights that sum to 1. False: the values do not fit.
bool weights_streams(Ctx& c, const std::vector<Src>& sets, std::vector<Stream>& out) {
    std::vector<std::vector<float>> v;
    for (const Src& s : sets) {
        if (!is_float(s, 4) || s.count != sets[0].count) return false;
        v.push_back(read_floats(c, s));
        if (v.back().empty()) return false;
        for (float f : v.back())
            if (f < 0.0f || f > 1.001f) return false;
    }
    out.assign(sets.size(), Stream{});
    for (std::size_t k = 0; k < sets.size(); ++k) {
        Stream& st = out[k];
        st.count = sets[k].count;
        st.formatChanged = true;
        st.normalized = true;
        st.n = 4;
        st.comp = kUByte;
        st.stride = 4;
        st.data.assign(std::size_t(st.count) * 4, '\0');
    }
    const std::size_t total = sets.size() * 4;
    std::vector<int> q(total);
    for (std::uint64_t i = 0; i < sets[0].count; ++i) {
        double sum = 0.0;
        for (std::size_t k = 0; k < sets.size(); ++k)
            for (int j = 0; j < 4; ++j) sum += v[k][std::size_t(i) * 4 + std::size_t(j)];
        if (!(sum > 0.0)) continue;  // an unweighted vertex stays zero
        int units = 0;
        std::size_t biggest = 0;
        float biggestWeight = -1.0f;
        for (std::size_t m = 0; m < total; ++m) {
            const float w = v[m / 4][std::size_t(i) * 4 + m % 4];
            q[m] = int(std::lround(w / sum * 255.0));
            units += q[m];
            if (w > biggestWeight) {
                biggestWeight = w;
                biggest = m;
            }
        }
        q[biggest] = std::max(0, q[biggest] + 255 - units);
        for (std::size_t m = 0; m < total; ++m) out[m / 4].data[std::size_t(i) * 4 + m % 4] = char(q[m]);
    }
    return true;
}

// POSITION of a mesh whose bounds are known: normalised int16 (x, y, z, two bytes of padding).
Stream position_stream(const Ctx& c, const Src& s, const MeshInfo& m) {
    Stream st;
    st.count = s.count;
    st.stride = 8;
    st.comp = kShort;
    st.normalized = true;
    st.n = 3;
    st.formatChanged = true;
    st.needsQuantization = true;
    st.hasMinMax = true;
    st.data.reserve(std::size_t(s.count) * 8);
    int lo[3] = {32767, 32767, 32767}, hi[3] = {-32767, -32767, -32767};
    for (std::uint64_t i = 0; i < s.count; ++i) {
        for (int k = 0; k < 3; ++k) {
            const int q = quantize_snorm16((double(read_f32(c, s, i, std::size_t(k))) - m.c[k]) / m.h[k]);
            lo[k] = std::min(lo[k], q);
            hi[k] = std::max(hi[k], q);
            put_u16(st.data, std::uint16_t(std::int16_t(q)));
        }
        put_u16(st.data, 0);
    }
    st.minv = Json::array({lo[0], lo[1], lo[2]});
    st.maxv = Json::array({hi[0], hi[1], hi[2]});
    return st;
}

Result<Stream> index_stream(Ctx& c, const Src& s, Kind kind, std::size_t acc) {
    Stream st;
    st.count = s.count;
    st.index = true;
    st.n = 1;
    st.normalized = false;
    std::vector<std::uint32_t> values(std::size_t(s.count));
    std::uint32_t most = 0;
    for (std::uint64_t i = 0; i < s.count; ++i) {
        values[std::size_t(i)] = read_index(c, s, i);
        most = std::max(most, values[std::size_t(i)]);
    }
    st.triangles = kind == Kind::Tris && s.count % 3 == 0;
    st.comp = most < 65535 ? kUShort : kUInt;
    st.formatChanged = st.comp != s.comp;
    st.stride = comp_size(st.comp);
    if (auto r = c.reserve(s.count * st.stride, pointer_of("accessors", acc)); !r.ok()) return r.error();
    st.data.reserve(std::size_t(s.count) * st.stride);
    for (std::uint32_t v : values) {
        if (st.stride == 2)
            put_u16(st.data, v);
        else
            put_u32(st.data, v);
    }
    // The decoded copy for the encoder: the codec reads 32-bit indices.
    return st;
}

// ---- the file ---------------------------------------------------------------------------------------------------------

// Calls `f(Json&)` for every integer under a "bufferView" key of `j`.
template <class F>
void walk_views(Json& j, F& f) {
    if (j.is_object()) {
        for (auto it = j.begin(); it != j.end(); ++it) {
            if (it.key() == "bufferView" && it->is_number_integer())
                f(*it);
            else
                walk_views(it.value(), f);
        }
    } else if (j.is_array()) {
        for (Json& e : j) walk_views(e, f);
    }
}

void add_extension(Json& doc, const char* list, const char* name) {
    Json& a = doc[list];
    if (!a.is_array()) a = Json::array();
    for (const Json& e : a)
        if (e.is_string() && e.get<std::string>() == name) return;
    a.push_back(name);
}

bool lists_extension(const Json& doc, const char* name) {
    const Json* a = member(doc, "extensionsUsed");
    if (!a || !a->is_array()) return false;
    for (const Json& e : *a)
        if (e.is_string() && e.get<std::string>() == name) return true;
    return false;
}

void rotate_by(const double q[4], const double v[3], double out[3]) {
    // v' = v + 2w (u x v) + 2 u x (u x v), u = (x, y, z)
    const double ux = q[0], uy = q[1], uz = q[2], w = q[3];
    const double cx = uy * v[2] - uz * v[1], cy = uz * v[0] - ux * v[2], cz = ux * v[1] - uy * v[0];
    out[0] = v[0] + 2 * (w * cx + (uy * cz - uz * cy));
    out[1] = v[1] + 2 * (w * cy + (uz * cx - ux * cz));
    out[2] = v[2] + 2 * (w * cz + (ux * cy - uy * cx));
}

bool numbers_of(const Json* j, std::size_t n, double* out) {
    if (!j || !j->is_array() || j->size() != n) return false;
    for (std::size_t i = 0; i < n; ++i) {
        if (!(*j)[i].is_number()) return false;
        out[i] = (*j)[i].get<double>();
    }
    return true;
}

Json array_of(const double* v, std::size_t n) {
    Json a = Json::array();
    for (std::size_t i = 0; i < n; ++i) a.push_back(v[i]);
    return a;
}

Result<GltfCompressed> unchanged(Ctx& c, std::string_view original, std::string_view bin, const std::string& why,
                                 bool json) {
    GltfCompressed r;
    r.bytes = std::string(original);
    if (json) r.bin = std::string(bin);
    c.note(why);
    r.notes = c.notes;
    return r;
}

// The whole job on a parsed document and its binary buffer. `glb`: the buffer is the GLB chunk (no uri), else the file named by
// buffers[0].uri. `original`/`originalBin`: what comes back when there is nothing to do.
Result<GltfCompressed> rewrite(Ctx& c, bool glb, std::string_view original, std::string_view originalBin) {
    const bool json = !glb;
    Json& doc = c.doc;
    if (!doc.is_object())
        return c.fail("", "the glTF is not a JSON object", "Export the model again from the tool that made it.");
    if (const Json* asset = member(doc, "asset"); !asset || !member(*asset, "version") ||
                                                  !member(*asset, "version")->is_string() ||
                                                  member(*asset, "version")->get<std::string>().rfind("2", 0) != 0)
        return unchanged(c, original, originalBin, "it is not a glTF 2 file", json);
    for (const char* ext : {kMeshopt, "KHR_meshopt_compression", "KHR_draco_mesh_compression"})
        if (lists_extension(doc, ext))
            return unchanged(c, original, originalBin,
                             std::format("it already uses {} (meshes are compressed once)", ext), json);
    const Json* buffers = c.array("buffers");
    const Json* views = c.array("bufferViews");
    const Json* accessors = c.array("accessors");
    const Json* meshes = c.array("meshes");
    if (!buffers || !views || !accessors || !meshes || buffers->size() != 1 || accessors->empty())
        return unchanged(c, original, originalBin,
                         buffers && buffers->size() > 1 ? "it has more than one buffer (files with one are rewritten)"
                                                        : "it has no mesh data to compress",
                         json);
    const Json& buffer0 = (*buffers)[0];
    std::uint64_t bufferLength = 0;
    const Json* uri = member(buffer0, "uri");
    if (!whole_member(buffer0, "byteLength", bufferLength) || bufferLength > c.bin.size())
        return c.fail("/buffers/0", "the buffer's byteLength is missing or longer than the data of the file",
                      "Export the model again from the tool that made it.");
    if (glb ? uri != nullptr : (uri == nullptr || !uri->is_string() || uri->get<std::string>().rfind("data:", 0) == 0))
        return unchanged(c, original, originalBin,
                         glb ? "its buffer is a separate file" : "its buffer is not a file next to the .gltf", json);
    for (const Json& v : *views)
        if (member(v, "extensions"))
            return unchanged(c, original, originalBin, "a buffer view carries extensions of its own", json);
    c.bin.resize(std::size_t(bufferLength));

    // 1. What every accessor is used for.
    std::vector<Use> uses(accessors->size());
    auto use = [&](const Json* a, Kind k, int mesh) {
        std::uint64_t i = 0;
        if (whole_of(a, i) && i < uses.size()) mark(uses[std::size_t(i)], k, mesh);
    };
    std::vector<MeshInfo> info(meshes->size());
    std::vector<std::vector<std::size_t>> weightGroups;  // per primitive with weights
    std::map<std::size_t, std::size_t> weightGroupOf;    // accessor -> its group
    std::set<std::size_t> weightConflict;                // shared by two primitives with different sets: stays floats
    std::map<std::size_t, Stream> weightsMade;           // the streams of a group, made when its first accessor comes
    for (std::size_t m = 0; m < meshes->size(); ++m) {
        const Json& mesh = (*meshes)[m];
        if (member(mesh, "weights")) info[m].morph = true;
        const Json* prims = member(mesh, "primitives");
        if (!prims || !prims->is_array()) continue;
        for (const Json& p : *prims) {
            if (const Json* attrs = member(p, "attributes"); attrs && attrs->is_object()) {
                for (auto it = attrs->begin(); it != attrs->end(); ++it) {
                    const std::string& name = it.key();
                    Kind k = Kind::Plain;
                    if (name == "POSITION")
                        k = Kind::Position;
                    else if (name == "NORMAL")
                        k = Kind::Normal;
                    else if (name == "TANGENT")
                        k = Kind::Tangent;
                    else if (name.rfind("TEXCOORD_", 0) == 0)
                        k = Kind::Uv;
                    else if (name.rfind("COLOR_", 0) == 0)
                        k = Kind::Color;
                    else if (name.rfind("WEIGHTS_", 0) == 0)
                        k = Kind::Weights;
                    use(&*it, k, int(m));
                }
                std::vector<std::size_t>
                    group;  // the WEIGHTS_0, WEIGHTS_1... accessors of this primitive, in set order
                for (int set = 0; set < 16; ++set) {
                    std::uint64_t acc = 0;
                    if (whole_member(*attrs, ("WEIGHTS_" + std::to_string(set)).c_str(), acc) && acc < uses.size())
                        group.push_back(std::size_t(acc));
                }
                if (!group.empty()) {
                    for (std::size_t acc : group) {
                        auto [at, fresh] = weightGroupOf.emplace(acc, weightGroups.size());
                        if (!fresh && weightGroups[at->second] != group) weightConflict.insert(acc);
                    }
                    weightGroups.push_back(std::move(group));
                }
            }
            if (const Json* targets = member(p, "targets"); targets && targets->is_array() && !targets->empty()) {
                info[m].morph = true;
                for (const Json& t : *targets)
                    if (t.is_object())
                        for (auto it = t.begin(); it != t.end(); ++it) use(&*it, Kind::Plain, int(m));
            }
            const std::uint64_t mode = [&] {
                std::uint64_t v = 4;
                whole_member(p, "mode", v);
                return v;
            }();
            use(member(p, "indices"), mode == 4 ? Kind::Tris : Kind::Seq, int(m));
        }
    }
    if (const Json* anims = c.array("animations"))
        for (const Json& a : *anims)
            if (const Json* samplers = member(a, "samplers"); samplers && samplers->is_array())
                for (const Json& s : *samplers) {
                    use(member(s, "input"), Kind::Keep, -1);
                    use(member(s, "output"), Kind::Keep, -1);
                }
    if (const Json* skins = c.array("skins"))
        for (const Json& s : *skins) use(member(s, "inverseBindMatrices"), Kind::Keep, -1);

    // 2. Which nodes show which mesh; which nodes animation moves.
    std::set<std::size_t> animated;
    bool anyPointer = false;
    if (const Json* anims = c.array("animations"))
        for (const Json& a : *anims) {
            const Json* channels = member(a, "channels");
            if (!channels || !channels->is_array()) continue;
            for (const Json& ch : *channels) {
                const Json* target = member(ch, "target");
                if (!target) continue;
                if (member(*target, "extensions")) anyPointer = true;
                const Json* path = member(*target, "path");
                std::uint64_t node = 0;
                if (path && path->is_string() && path->get<std::string>() != "weights" &&
                    whole_member(*target, "node", node))
                    animated.insert(std::size_t(node));
            }
        }
    // A node that is a joint of a skin, or a skeleton root, takes part in the skin's transforms: a scale put on it would scale the
    // skeleton, so the mesh goes to a child node of its own.
    std::set<std::size_t> jointNodes;
    if (const Json* skins = c.array("skins"))
        for (const Json& sk : *skins) {
            std::uint64_t n = 0;
            if (whole_member(sk, "skeleton", n)) jointNodes.insert(std::size_t(n));
            if (const Json* js = member(sk, "joints"); js && js->is_array())
                for (const Json& j : *js)
                    if (j.is_number_unsigned()) jointNodes.insert(std::size_t(j.get<std::uint64_t>()));
        }
    const Json* nodes = c.array("nodes");
    if (nodes)
        for (std::size_t n = 0; n < nodes->size(); ++n) {
            const Json& node = (*nodes)[n];
            std::uint64_t mesh = 0;
            if (!whole_member(node, "mesh", mesh) || mesh >= info.size()) continue;
            MeshInfo& mi = info[std::size_t(mesh)];
            mi.users.push_back(n);
            if (member(node, "skin")) mi.skinned = true;
            if (const Json* ext = member(node, "extensions"); ext && member(*ext, "EXT_mesh_gpu_instancing"))
                mi.instanced = true;
            if (member(node, "weights")) mi.morph = true;
        }

    // 3. The positions that can become integers: the mesh is static, shown by at least one node, and every position is a finite float.
    if (c.opt.quantize)
        for (std::size_t m = 0; m < meshes->size(); ++m) {
            MeshInfo& mi = info[m];
            if (mi.users.empty()) continue;
            if (mi.skinned || mi.morph || mi.instanced) {
                c.note(std::format("mesh {}: positions stay floats ({})", m,
                                   mi.skinned ? "a skinned mesh ignores its node's transform"
                                   : mi.morph ? "it has morph targets"
                                              : "it is instanced"));
                continue;
            }
            const Json* prims = member((*meshes)[m], "primitives");
            if (!prims || !prims->is_array()) continue;
            double lo[3] = {INFINITY, INFINITY, INFINITY}, hi[3] = {-INFINITY, -INFINITY, -INFINITY};
            bool ok = true, any = false;
            std::set<std::uint64_t> seen;
            for (const Json& p : *prims) {
                const Json* attrs = member(p, "attributes");
                std::uint64_t acc = 0;
                if (!attrs || !whole_member(*attrs, "POSITION", acc)) continue;
                if (acc >= uses.size() || uses[std::size_t(acc)].kind != Kind::Position ||
                    uses[std::size_t(acc)].mesh != int(m)) {
                    ok = false;
                    break;
                }
                if (!seen.insert(acc).second) continue;
                auto src = source_of(c, std::size_t(acc));
                if (!src.ok()) return src.error();
                if (!*src || !is_float(**src, 3)) {
                    ok = false;
                    break;
                }
                const std::vector<float> v = read_floats(c, **src);
                if (v.empty()) {
                    c.note(std::format("mesh {}: positions stay floats (a position is NaN or infinite)", m));
                    ok = false;
                    break;
                }
                for (std::size_t i = 0; i < v.size(); ++i) {
                    lo[i % 3] = std::min(lo[i % 3], double(v[i]));
                    hi[i % 3] = std::max(hi[i % 3], double(v[i]));
                }
                any = true;
            }
            if (!ok || !any) continue;
            // ONE scale for the three axes (the largest half size) and a centre per axis: a node scale that differs per axis would
            // tilt the normals, which readers transform by its inverse transpose.
            float half = 0.0f;
            for (int k = 0; k < 3; ++k) {
                mi.c[k] = float((lo[k] + hi[k]) * 0.5);
                half = std::max(half, float((hi[k] - lo[k]) * 0.5));
                if (!std::isfinite(mi.c[k])) mi.c[k] = 0.0f;
            }
            if (!(half > 1e-20f) || !std::isfinite(half)) half = 1.0f;
            for (int k = 0; k < 3; ++k) mi.h[k] = half;
            mi.quantPosition = true;
        }

    // 4. The streams, accessor by accessor, in order.
    std::vector<std::optional<Stream>> streams(accessors->size());
    std::size_t processed = 0;
    bool quantUsed = false;
    for (std::size_t a = 0; a < accessors->size(); ++a) {
        const Kind kind = uses[a].kind;
        if (kind == Kind::None || kind == Kind::Keep) continue;
        auto src = source_of(c, a);
        if (!src.ok()) return src.error();
        if (!*src) continue;
        const Src& s = **src;
        std::optional<Stream> st;
        bool plainMade = false;
        Stream made;
        const bool q = c.opt.quantize;
        if (kind == Kind::Position && q && uses[a].mesh >= 0 && info[std::size_t(uses[a].mesh)].quantPosition &&
            is_float(s, 3)) {
            made = position_stream(c, s, info[std::size_t(uses[a].mesh)]);
            st = std::move(made);
        } else if (q && (kind == Kind::Normal || kind == Kind::Tangent)) {
            if (direction_stream(c, s, kind == Kind::Tangent, made))
                st = std::move(made);
            else
                c.note(std::format("accessor {}: normals or tangents stay floats (not unit length or not finite)", a));
        } else if (q && kind == Kind::Uv) {
            if (unorm_stream(c, s, 2, 16, made))
                st = std::move(made);
            else
                c.note(std::format("accessor {}: UVs stay floats (outside 0..1 or not finite)", a));
        } else if (q && kind == Kind::Color) {
            if (s.n >= 3 && unorm_stream(c, s, s.n, 8, made))
                st = std::move(made);
            else
                c.note(std::format("accessor {}: colours stay floats (outside 0..1 or not finite)", a));
        } else if (q && kind == Kind::Weights) {
            const auto g = weightGroupOf.find(a);
            if (g == weightGroupOf.end() || weightConflict.contains(a)) {
                c.note(std::format("accessor {}: weights stay floats (shared by primitives with different weight sets)",
                                   a));
            } else {
                if (!weightsMade.contains(a)) {
                    std::vector<Src> sets;
                    bool all = true;
                    for (std::size_t member_acc : weightGroups[g->second]) {
                        auto one = source_of(c, member_acc);
                        if (!one.ok()) return one.error();
                        if (!*one || weightConflict.contains(member_acc)) {
                            all = false;
                            break;
                        }
                        sets.push_back(**one);
                    }
                    std::vector<Stream> made_sets;
                    if (all && weights_streams(c, sets, made_sets))
                        for (std::size_t k = 0; k < sets.size(); ++k)
                            weightsMade.emplace(weightGroups[g->second][k], std::move(made_sets[k]));
                }
                if (auto done = weightsMade.find(a); done != weightsMade.end()) st = std::move(done->second);
            }
        }
        if (!st && (kind == Kind::Tris || kind == Kind::Seq)) {
            if (c.opt.compress && (s.comp == kUByte || s.comp == kUShort || s.comp == kUInt) && s.n == 1) {
                auto idx = index_stream(c, s, kind, a);
                if (!idx.ok()) return idx.error();
                st = std::move(*idx);
            }
        } else if (!st && c.opt.compress) {
            auto plain = plain_stream(c, s, a);
            if (!plain.ok()) return plain.error();
            st = std::move(*plain);
            plainMade = true;
        }
        if (!st) continue;
        if (!st->index && !plainMade) {
            if (auto r = c.reserve(st->data.size(), pointer_of("accessors", a)); !r.ok()) return r.error();
        }
        quantUsed = quantUsed || st->needsQuantization;
        streams[a] = std::move(st);
        ++processed;
    }
    if (processed == 0) return unchanged(c, original, originalBin, "it has no mesh data to compress", json);

    // 5. The new buffer: the views that stay, then one view per rewritten accessor.
    Json outViews = Json::array();
    std::map<std::size_t, std::size_t> remap;
    std::set<std::size_t> keep;
    {
        auto collect = [&](Json& v) { keep.insert(std::size_t(v.get<std::uint64_t>())); };
        for (auto it = doc.begin(); it != doc.end(); ++it) {
            const std::string& key = it.key();
            if (key == "buffers" || key == "bufferViews") continue;
            if (key == "accessors" && it->is_array()) {
                for (std::size_t a = 0; a < it->size(); ++a)
                    if (!streams[a]) walk_views((*it)[a], collect);
                continue;
            }
            walk_views(it.value(), collect);
        }
    }
    std::string bin;
    const bool compress = c.opt.compress;
    std::uint64_t fallback = 0;  // bytes of the fallback buffer (the decoded views), only with compress
    for (std::size_t v = 0; v < views->size(); ++v) {
        if (!keep.contains(v)) continue;
        const Json& view = (*views)[v];
        std::uint64_t buffer = 0, off = 0, len = 0;
        whole_member(view, "byteOffset", off);
        if (!whole_member(view, "buffer", buffer) || buffer != 0 || !whole_member(view, "byteLength", len) ||
            off > c.bin.size() || len > c.bin.size() - off)
            return c.fail(pointer_of("bufferViews", v), "the view is outside the buffer or names another one",
                          "Export the model again from the tool that made it.");
        if (auto r = c.reserve(len, pointer_of("bufferViews", v)); !r.ok()) return r.error();
        while (bin.size() % 4) bin.push_back('\0');
        Json nv = view;
        nv["buffer"] = 0;
        if (nv.contains("byteOffset")) nv.erase("byteOffset");
        if (!bin.empty()) nv["byteOffset"] = bin.size();
        bin.append(c.bin, std::size_t(off), std::size_t(len));
        remap[v] = outViews.size();
        outViews.push_back(std::move(nv));
    }

    Json& outAccessors = doc["accessors"];
    for (std::size_t a = 0; a < streams.size(); ++a) {
        if (!streams[a]) continue;
        Stream& st = *streams[a];
        Json view = Json::object();
        const std::uint64_t decodedLength = st.data.size();
        if (compress) {
            std::string packed;
            if (st.index) {
                std::vector<std::uint32_t> values(std::size_t(st.count));
                for (std::size_t i = 0; i < values.size(); ++i) {
                    std::uint32_t v = 0;
                    std::memcpy(&v, &st.data[i * st.stride], st.stride);
                    values[i] = v;
                }
                const std::uint32_t most = values.empty() ? 0 : *std::max_element(values.begin(), values.end());
                const std::size_t bound = st.triangles
                                              ? meshopt_encodeIndexBufferBound(values.size(), std::size_t(most) + 1)
                                              : meshopt_encodeIndexSequenceBound(values.size(), std::size_t(most) + 1);
                packed.resize(bound);
                const std::size_t used =
                    st.triangles ? meshopt_encodeIndexBuffer(reinterpret_cast<unsigned char*>(packed.data()), bound,
                                                             values.data(), values.size())
                                 : meshopt_encodeIndexSequence(reinterpret_cast<unsigned char*>(packed.data()), bound,
                                                               values.data(), values.size());
                packed.resize(used);
            } else {
                const std::size_t bound = meshopt_encodeVertexBufferBound(std::size_t(st.count), st.stride);
                packed.resize(bound);
                const std::size_t used = meshopt_encodeVertexBufferLevel(
                    reinterpret_cast<unsigned char*>(packed.data()), bound, st.data.data(), std::size_t(st.count),
                    st.stride, 2, kVertexVersion);
                packed.resize(used);
            }
            if (packed.empty())
                return c.fail(pointer_of("accessors", a), "the meshoptimizer encoder produced nothing",
                              "Report this file: it should be encodable.");
            while (bin.size() % 4) bin.push_back('\0');
            Json ext = Json::object();
            ext["buffer"] = 0;
            ext["byteOffset"] = bin.size();
            ext["byteLength"] = packed.size();
            ext["byteStride"] = st.stride;
            ext["count"] = st.count;
            ext["mode"] = st.index ? (st.triangles ? "TRIANGLES" : "INDICES") : "ATTRIBUTES";
            if (st.filter) ext["filter"] = st.filter;
            bin.append(packed);
            view["buffer"] = 1;  // the fallback buffer: no data, the extension holds the stream
            if (fallback != 0) view["byteOffset"] = fallback;
            view["byteLength"] = decodedLength;
            if (!st.index) view["byteStride"] = st.stride;
            view["target"] = st.index ? kElementBuffer : kArrayBuffer;
            Json exts = Json::object();
            exts[kMeshopt] = std::move(ext);
            view["extensions"] = std::move(exts);
            fallback += round_up4(decodedLength);
        } else {
            while (bin.size() % 4) bin.push_back('\0');
            view["buffer"] = 0;
            if (!bin.empty()) view["byteOffset"] = bin.size();
            view["byteLength"] = decodedLength;
            if (!st.index) view["byteStride"] = st.stride;
            view["target"] = st.index ? kElementBuffer : kArrayBuffer;
            bin.append(st.data);
        }
        Json& acc = outAccessors[a];
        acc["bufferView"] = outViews.size();
        if (acc.contains("byteOffset")) acc.erase("byteOffset");
        if (st.formatChanged) {
            acc["componentType"] = st.comp;
            acc["type"] = type_name(st.n);
            if (st.normalized)
                acc["normalized"] = true;
            else if (acc.contains("normalized"))
                acc.erase("normalized");
            if (!st.hasMinMax) {
                if (acc.contains("min")) acc.erase("min");
                if (acc.contains("max")) acc.erase("max");
            }
        }
        if (st.hasMinMax) {
            acc["min"] = st.minv;
            acc["max"] = st.maxv;
        }
        outViews.push_back(std::move(view));
    }

    // The references of everything else (images, sparse accessors, extensions) follow their view to its new place.
    {
        auto renumber = [&](Json& v) {
            auto it = remap.find(std::size_t(v.get<std::uint64_t>()));
            if (it != remap.end()) v = it->second;
        };
        for (auto it = doc.begin(); it != doc.end(); ++it) {
            const std::string& key = it.key();
            if (key == "buffers" || key == "bufferViews") continue;
            if (key == "accessors" && it->is_array()) {
                for (std::size_t a = 0; a < it->size(); ++a)
                    if (!streams[a]) walk_views((*it)[a], renumber);
                continue;
            }
            walk_views(it.value(), renumber);
        }
    }
    doc["bufferViews"] = std::move(outViews);
    {
        Json b0 = (*c.array("buffers"))[0];
        b0["byteLength"] = bin.size();
        Json bufs = Json::array();
        bufs.push_back(std::move(b0));
        if (compress) {
            Json fb = Json::object();
            fb["byteLength"] = fallback;
            Json ext = Json::object();
            ext[kMeshopt] = Json::object({{"fallback", true}});
            fb["extensions"] = std::move(ext);
            bufs.push_back(std::move(fb));
        }
        doc["buffers"] = std::move(bufs);
    }

    // 6. The nodes that put the quantised positions back.
    std::uint32_t quantizedMeshes = 0;
    if (nodes)
        for (std::size_t m = 0; m < info.size(); ++m) {
            if (!info[m].quantPosition) continue;
            ++quantizedMeshes;
            const double cc[3] = {info[m].c[0], info[m].c[1], info[m].c[2]};
            const double hh[3] = {info[m].h[0], info[m].h[1], info[m].h[2]};
            for (std::size_t n : info[m].users) {
                Json& node = doc["nodes"][n];
                const bool needsChild = (member(node, "children") && !(*member(node, "children")).empty()) ||
                                        animated.contains(n) || anyPointer || jointNodes.contains(n);
                if (needsChild) {
                    Json child = Json::object();
                    child["mesh"] = m;
                    child["translation"] = array_of(cc, 3);
                    child["scale"] = array_of(hh, 3);
                    const std::size_t at = doc["nodes"].size();
                    node.erase("mesh");
                    if (!node.contains("children") || !node["children"].is_array()) node["children"] = Json::array();
                    node["children"].push_back(at);
                    doc["nodes"].push_back(std::move(child));
                    c.note("a mesh on a node with children, animation or a skin joint gets a child node of its own "
                           "that puts its positions back");
                    continue;
                }
                double mat[16];
                if (numbers_of(member(node, "matrix"), 16, mat)) {  // M * T(c) * S(h)
                    // The matrix is column-major: the new translation is M * c (the ORIGINAL columns), then the columns take the scale.
                    for (int r = 0; r < 4; ++r)
                        mat[12 + r] += mat[0 + r] * cc[0] + mat[4 + r] * cc[1] + mat[8 + r] * cc[2];
                    for (int col = 0; col < 3; ++col)
                        for (int r = 0; r < 4; ++r) mat[col * 4 + r] *= hh[col];
                    node["matrix"] = array_of(mat, 16);
                    continue;
                }
                double t[3] = {0, 0, 0}, r[4] = {0, 0, 0, 1}, s[3] = {1, 1, 1};
                numbers_of(member(node, "translation"), 3, t);
                numbers_of(member(node, "rotation"), 4, r);
                numbers_of(member(node, "scale"), 3, s);
                const double scaled[3] = {s[0] * cc[0], s[1] * cc[1], s[2] * cc[2]};
                double moved[3];
                rotate_by(r, scaled, moved);
                const double nt[3] = {t[0] + moved[0], t[1] + moved[1], t[2] + moved[2]};
                const double ns[3] = {s[0] * hh[0], s[1] * hh[1], s[2] * hh[2]};
                node["translation"] = array_of(nt, 3);
                node["scale"] = array_of(ns, 3);
            }
        }

    if (quantUsed) {
        add_extension(doc, "extensionsUsed", kQuantization);
        add_extension(doc, "extensionsRequired", kQuantization);
    }
    if (compress) {
        add_extension(doc, "extensionsUsed", kMeshopt);
        add_extension(doc, "extensionsRequired", kMeshopt);
    }

    GltfCompressed out;
    out.changed = true;
    out.quantized = quantUsed;
    out.compressed = compress;
    out.meshesQuantized = quantizedMeshes;
    out.notes = c.notes;
    std::string text = doc.dump();
    if (glb) {
        while (text.size() % 4) text.push_back(' ');
        while (bin.size() % 4) bin.push_back('\0');
        std::string file = "glTF";
        put_u32(file, 2);
        put_u32(file, std::uint32_t(12 + 8 + text.size() + 8 + bin.size()));
        put_u32(file, std::uint32_t(text.size()));
        put_u32(file, kJsonChunk);
        file += text;
        put_u32(file, std::uint32_t(bin.size()));
        put_u32(file, kBinChunk);
        file += bin;
        out.bytes = std::move(file);
    } else {
        out.bytes = std::move(text);
        out.bin = std::move(bin);
    }
    return out;
}

}  // namespace

Result<GltfCompressed> compress_glb(std::string_view glb, const GltfCompressOptions& options) {
    const auto* bytes = reinterpret_cast<const unsigned char*>(glb.data());
    if (glb.size() < 20 || std::memcmp(bytes, "glTF", 4) != 0)
        return make_error(std::format("'{}': this is not a binary glTF (no \"glTF\" header)", options.path),
                          "Pass a .glb file, or use compress_gltf for a .gltf.");
    if (auto r = gltf_check_limits(bytes, glb.size(), options.path, options.limits); !r.ok()) return r.error();
    const std::uint64_t total = get_u32(bytes + 4) == 2 ? get_u32(bytes + 8) : 0;
    if (total < 20 || total > glb.size())
        return make_error(std::format("'{}': the binary glTF header is damaged (version {}, length {} of {} bytes)",
                                      options.path, get_u32(bytes + 4), total, glb.size()),
                          "Export the model again from the tool that made it.");
    std::string_view jsonText, binChunk;
    bool haveBin = false;
    std::uint64_t at = 12;
    while (at + 8 <= total) {
        const std::uint64_t len = get_u32(bytes + at);
        const std::uint32_t type = get_u32(bytes + at + 4);
        if (len > total - at - 8)
            return make_error(
                std::format("'{}': a chunk of the binary glTF reaches past the end of the file", options.path),
                "Export the model again from the tool that made it.");
        const std::string_view body(glb.data() + at + 8, std::size_t(len));
        if (type == kJsonChunk && jsonText.empty())
            jsonText = body;
        else if (type == kBinChunk && !haveBin) {
            binChunk = body;
            haveBin = true;
        }
        at += 8 + round_up4(len);
    }
    if (jsonText.empty())
        return make_error(std::format("'{}': the binary glTF has no JSON chunk", options.path),
                          "Export the model again from the tool that made it.");
    while (!jsonText.empty() && (jsonText.back() == ' ' || jsonText.back() == '\0')) jsonText.remove_suffix(1);
    auto doc = parse_json(jsonText, options.path);
    if (!doc.ok()) return doc.error();
    Ctx c{std::move(*doc), std::string(binChunk), options, {}, 0};
    if (glb.size() < options.minBytes)
        return unchanged(c, glb, {}, "it is smaller than the minimum worth compressing", false);
    return rewrite(c, true, glb, {});
}

Result<GltfCompressed> compress_gltf(std::string_view json, std::string_view bin, const GltfCompressOptions& options) {
    if (auto r = gltf_check_limits(reinterpret_cast<const std::uint8_t*>(json.data()), json.size(), options.path,
                                   options.limits);
        !r.ok())
        return r.error();
    auto doc = parse_json(json, options.path);
    if (!doc.ok()) return doc.error();
    Ctx c{std::move(*doc), std::string(bin), options, {}, 0};
    if (json.size() + bin.size() < options.minBytes)
        return unchanged(c, json, bin, "it is smaller than the minimum worth compressing", true);
    return rewrite(c, false, json, bin);
}

}  // namespace fa
