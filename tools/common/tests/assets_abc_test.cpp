// assets.import of Alembic (.abc) and the .fageo geometry caches it writes. The files are built here by a small Ogawa
// writer of its own (nothing shared with the reader): no file from another program is part of these tests.
#include <doctest.h>

#include <cgltf.h>

#include <algorithm>
#include <array>
#include <chrono>
#include <cmath>
#include <cstring>
#include <map>
#include <memory>
#include <string>

#include "asset_test_helpers.h"
#include "assets_internal.h"
#include "fa/core/fs.h"
#include "fa/scene/geo_cache.h"
#include "fa/tooling/validate.h"

using namespace fa;
using namespace fa::testing;

namespace {

using Bytes = std::vector<std::uint8_t>;

// ---- the writer of the test files --------------------------------------------------------------------

void put(Bytes& out, std::uint64_t value, int bytes) {
    for (int i = 0; i < bytes; ++i) out.push_back(static_cast<std::uint8_t>(value >> (8 * i)));
}
void put_text(Bytes& out, const std::string& s) {
    put(out, s.size(), 4);
    for (char c : s) out.push_back(static_cast<std::uint8_t>(c));
}
void put_f32(Bytes& out, float v) {
    std::uint32_t bits = 0;
    std::memcpy(&bits, &v, 4);
    put(out, bits, 4);
}
void put_f64(Bytes& out, double v) {
    std::uint64_t bits = 0;
    std::memcpy(&bits, &v, 8);
    put(out, bits, 8);
}

// How the headers are encoded. The default is one way among several a file may use; `usual` is what programs write: the
// narrowest size that holds the numbers, a flag for a property that never changes and no first/last indices when every
// sample differs.
struct Style {
    int sizeHint = 2;      // 0, 1, 2: property headers use 1, 2 or 4 bytes per number
    bool indexed = false;  // metadata strings in the archive's table, not inline
    bool usual = false;    // 0x800 (constant), or no flag (every sample stored), instead of always 0x200
};

struct Ogawa {
    static constexpr std::uint64_t kData = std::uint64_t(1) << 63;
    Style style;
    std::vector<std::string> table;           // indexed metadata; index 0 is the empty string, so table[0] is index 1
    int constant = 0, plain = 0, ranged = 0;  // how many properties were written each way
    Bytes bytes = Bytes(16, 0);
    std::map<std::string, std::uint64_t> known;  // by the payload's bytes

    std::uint64_t data(const Bytes& payload) {
        if (payload.empty()) return kData;
        std::string key(payload.begin(), payload.end());
        if (const auto it = known.find(key); it != known.end()) return it->second;
        const std::uint64_t at = bytes.size();
        put(bytes, payload.size(), 8);
        bytes.insert(bytes.end(), payload.begin(), payload.end());
        return known[std::move(key)] = at | kData;
    }
    std::uint64_t group(const std::vector<std::uint64_t>& children) {
        if (children.empty()) return 0;
        const std::uint64_t at = bytes.size();
        put(bytes, children.size(), 8);
        for (std::uint64_t c : children) put(bytes, c, 8);
        return at;
    }
};

enum PodCode { kBool = 0, kU8 = 1, kI8 = 2, kU32 = 5, kI32 = 6, kF32 = 10, kF64 = 11, kString = 12 };
enum Kind { kCompound = 0, kScalar = 1, kArray = 2 };

struct Prop {
    std::string name, meta;
    int kind = kCompound;
    int pod = 0, extent = 1, sampling = 0;
    std::vector<Bytes> samples;
    std::vector<Prop> children;
};

Prop compound(const std::string& name, std::vector<Prop> children, const std::string& meta = "") {
    Prop p;
    p.name = name;
    p.meta = meta;
    p.children = std::move(children);
    return p;
}

template <class T>
Prop numbers(const std::string& name, int kind, int pod, int extent, const std::vector<std::vector<T>>& samples,
             int sampling = 0, const std::string& meta = "") {
    Prop p;
    p.name = name;
    p.meta = meta;
    p.kind = kind;
    p.pod = pod;
    p.extent = extent;
    p.sampling = sampling;
    for (const std::vector<T>& sample : samples) {
        Bytes b;
        for (const T v : sample) {
            if (pod == kF32)
                put_f32(b, static_cast<float>(v));
            else if (pod == kF64)
                put_f64(b, static_cast<double>(v));
            else
                put(b, static_cast<std::uint64_t>(static_cast<long long>(v)), pod == kU32 || pod == kI32 ? 4 : 1);
        }
        p.samples.push_back(std::move(b));
    }
    return p;
}

std::uint64_t write_compound(Ogawa& f, const std::vector<Prop>& props) {
    if (props.empty()) return 0;
    std::vector<std::uint64_t> refs;
    Bytes headers;
    for (const Prop& p : props) {
        std::size_t first = 0, last = 0;
        if (p.kind == kCompound) {
            refs.push_back(write_compound(f, p.children));
        } else {
            // Samples equal to the first one at the start, and to the last one at the end, are stored once.
            for (std::size_t i = 1; i < p.samples.size(); ++i)
                if (p.samples[i] != p.samples[i - 1]) {
                    if (!first) first = i;
                    last = i;
                }
            std::vector<std::uint64_t> stored;
            const auto add = [&](const Bytes& sample) {
                Bytes full(16, 0);  // the hash a real file has; nobody here reads it
                full.insert(full.end(), sample.begin(), sample.end());
                stored.push_back(f.data(full));
                if (p.kind == kArray) stored.push_back(f.data({}));
            };
            add(p.samples.front());
            if (first)
                for (std::size_t i = first; i <= last; ++i) add(p.samples[i]);
            refs.push_back(f.group(stored));
        }
        std::uint32_t meta = 0xff;
        if (f.style.indexed) {
            meta = 0;
            if (!p.meta.empty()) {
                auto found = std::find(f.table.begin(), f.table.end(), p.meta);
                if (found == f.table.end()) found = f.table.insert(f.table.end(), p.meta);
                meta = static_cast<std::uint32_t>(found - f.table.begin()) + 1;
            }
        }
        const int width = 1 << f.style.sizeHint;
        std::uint32_t info =
            static_cast<std::uint32_t>(p.kind) | (static_cast<std::uint32_t>(f.style.sizeHint) << 2) | (meta << 20);
        bool range = false;  // whether first and last changed are written
        if (p.kind != kCompound) {
            info |= (static_cast<std::uint32_t>(p.pod) << 4) | (static_cast<std::uint32_t>(p.extent) << 12) |
                    (p.sampling ? 0x100u : 0u);
            if (f.style.usual && !first) {
                info |= 0x800u;
                ++f.constant;
            } else if (f.style.usual && first == 1 && last + 1 == p.samples.size()) {
                ++f.plain;
            } else {
                info |= 0x200u;
                range = true;
                ++f.ranged;
            }
        }
        put(headers, info, 4);
        if (p.kind != kCompound) {
            put(headers, p.samples.size(), width);
            if (range) {
                put(headers, first, width);
                put(headers, last, width);
            }
            if (p.sampling) put(headers, static_cast<std::uint64_t>(p.sampling), width);
        }
        put(headers, p.name.size(), width);
        headers.insert(headers.end(), p.name.begin(), p.name.end());
        if (meta == 0xff) {
            put(headers, p.meta.size(), width);
            headers.insert(headers.end(), p.meta.begin(), p.meta.end());
        }
    }
    refs.push_back(f.data(headers));
    return f.group(refs);
}

struct Obj {
    std::string name, schema;
    std::vector<Prop> props;
    std::vector<Obj> children;
    std::string source{};  // set: an instance of the object at this path
};

Obj instance(const std::string& name, const std::string& source) {
    Prop path;
    path.name = ".instanceSource";
    path.kind = kScalar;
    path.pod = kString;
    path.samples.push_back(Bytes(source.begin(), source.end()));
    path.samples.back().push_back(0);
    return {name, "", {path}, {}, source};
}

std::uint64_t write_object(Ogawa& f, const Obj& o) {
    std::vector<std::uint64_t> refs{write_compound(f, o.props)};
    Bytes headers;
    for (const Obj& child : o.children) {
        refs.push_back(write_object(f, child));
        put_text(headers, child.name);
        const std::string meta = !child.source.empty()  ? std::string("isInstance=1")
                                 : child.schema.empty() ? std::string()
                                                        : "schema=" + child.schema;
        if (f.style.indexed && !meta.empty()) {
            auto found = std::find(f.table.begin(), f.table.end(), meta);
            if (found == f.table.end()) found = f.table.insert(f.table.end(), meta);
            headers.push_back(static_cast<std::uint8_t>(found - f.table.begin() + 1));
        } else if (f.style.indexed) {
            headers.push_back(0);
        } else {
            headers.push_back(0xff);
            put_text(headers, meta);
        }
    }
    headers.insert(headers.end(), 32, 0);
    refs.push_back(f.data(headers));
    return f.group(refs);
}

struct Sampling {
    double timePerCycle = 1.0;
    std::vector<double> times{0.0};
};
const double kAcyclic = 1.7976931348623157e308 / 32.0;
const Sampling k24{1.0 / 24.0, {0.0}};  // sampling 1 of the files below unless they say otherwise

Bytes archive(const std::vector<Obj>& objects, const std::vector<Sampling>& samplings = {k24}, Ogawa f = {}) {
    Obj top;
    top.children = objects;
    Bytes version, library, times;
    put(version, 0, 4);
    put(library, 10709, 4);
    std::vector<Sampling> all{Sampling{}};
    all.insert(all.end(), samplings.begin(), samplings.end());
    for (const Sampling& s : all) {
        put(times, 1, 4);
        put_f64(times, s.timePerCycle);
        put(times, s.times.size(), 4);
        for (double t : s.times) put_f64(times, t);
    }
    const std::uint64_t versionRef = f.data(version), libraryRef = f.data(library), topRef = write_object(f, top);
    const std::uint64_t metadataRef = f.data({}), timesRef = f.data(times);
    Bytes table;
    for (const std::string& s : f.table) {
        table.push_back(static_cast<std::uint8_t>(s.size()));
        table.insert(table.end(), s.begin(), s.end());
    }
    const std::uint64_t root = f.group({versionRef, libraryRef, topRef, metadataRef, timesRef, f.data(table)});
    std::memcpy(f.bytes.data(), "Ogawa", 5);
    f.bytes[5] = 0xff;
    f.bytes[7] = 1;
    for (int i = 0; i < 8; ++i) f.bytes[std::size_t(8 + i)] = static_cast<std::uint8_t>(root >> (8 * i));
    return f.bytes;
}

// ---- meshes and transforms ----------------------------------------------------------------------------

using Floats = std::vector<std::vector<float>>;
using Ints = std::vector<std::vector<int>>;

// A polygon mesh. Faces are clockwise, as the format has them.
Obj mesh(const std::string& name, const Floats& points, const Ints& faceIndices, const Ints& faceCounts,
         std::vector<Prop> more = {}, int sampling = 1) {
    std::vector<Prop> geom{numbers("P", kArray, kF32, 3, points, sampling),
                           numbers(".faceIndices", kArray, kI32, 1, faceIndices, sampling),
                           numbers(".faceCounts", kArray, kI32, 1, faceCounts, sampling)};
    for (Prop& p : more) geom.push_back(std::move(p));
    return {name, "AbcGeom_PolyMesh_v1", {compound(".geom", std::move(geom))}, {}};
}

// One triangle in the XY plane, facing +Z.
Obj triangle(const std::string& name) { return mesh(name, {{0, 0, 0, 1, 0, 0, 0, 1, 0}}, {{0, 2, 1}}, {{3}}); }

const std::vector<float> kQuad{0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 1, 0};

// A unit square in the XY plane whose far corner rises by `rise` every sample.
Obj rising_quad(const std::string& name, int frames, float rise, int sampling = 1) {
    Floats points;
    for (int f = 0; f < frames; ++f) {
        std::vector<float> p = kQuad;
        p[8] = rise * float(f);
        points.push_back(p);
    }
    return mesh(name, points, {{0, 3, 2, 1}}, {{4}}, {}, sampling);
}

Obj xform(const std::string& name, const std::vector<int>& ops, const std::vector<std::vector<double>>& values,
          std::vector<Obj> children) {
    return {name,
            "AbcGeom_Xform_v3",
            {compound(".xform", {numbers<int>(".inherits", kScalar, kBool, 1, {{1}}),
                                 numbers(".ops", kScalar, kU8, static_cast<int>(ops.size()), Ints{ops}),
                                 numbers(".vals", kScalar, kF64, static_cast<int>(values.front().size()), values, 1)})},
            std::move(children)};
}

constexpr int kTranslate = 0x10, kRotateZ = 0x60, kScale = 0x00;

// ---- importing ----------------------------------------------------------------------------------------

Result<assets_detail::ImportOutput> convert(const Bytes& bytes, const std::string& dest = "assets/t.fageo",
                                            double precision = 1e-4) {
    assets_detail::ImportRequest request;
    request.source = "t.abc";
    request.dest = dest;
    request.precision = precision;
    return assets_detail::import_abc_bytes(bytes, request);
}

std::shared_ptr<const GeoCache> cache_of(const Bytes& abc, double precision = 1e-4) {
    assets_detail::ImportRequest request;
    request.source = "t.abc";
    request.dest = "assets/t.fageo";
    request.explicitDest = true;  // a cache even when a model would do
    request.precision = precision;
    auto out = assets_detail::import_abc_bytes(abc, request);
    REQUIRE_MESSAGE(out.ok(), out.error().message);
    REQUIRE(out->files.size() == 1);
    auto cache = GeoCache::open_bytes(out->files.front().bytes);
    REQUIRE_MESSAGE(cache.ok(), cache.error().message);
    return *cache;
}

GeoCacheFrame read(const GeoCache& cache, std::size_t track, std::size_t frame) {
    GeoCacheFrame out;
    const auto ok = cache.read_frame(track, frame, out);
    REQUIRE_MESSAGE(ok.ok(), ok.error().message);
    return out;
}

// True when a vertex of the frame, placed by its transform, is at `p`.
bool has_point(const GeoCacheFrame& f, Vec3 p, float tolerance = 1e-3f) {
    for (const Vec3& v : f.positions) {
        const Vec3 d = f.ref.transform.transform_point(v) - p;
        if (std::fabs(d.x) <= tolerance && std::fabs(d.y) <= tolerance && std::fabs(d.z) <= tolerance) return true;
    }
    return false;
}

std::size_t vertex_at(const GeoCacheFrame& f, Vec3 p) {
    for (std::size_t i = 0; i < f.positions.size(); ++i) {
        const Vec3 d = f.positions[i] - p;
        if (std::fabs(d.x) <= 1e-3f && std::fabs(d.y) <= 1e-3f && std::fabs(d.z) <= 1e-3f) return i;
    }
    FAIL("no vertex there");
    return 0;
}

std::filesystem::path write_abc(const AssetsProject& p, const std::string& name, const Bytes& bytes) {
    const std::filesystem::path path = p.tmp.path / "art" / name;
    write_all(path, std::string(bytes.begin(), bytes.end()));
    return path;
}

}  // namespace

TEST_CASE("alembic: transforms are composed in order, and a file that never deforms becomes a model with a clip") {
    // translate (1,2,3) then (2,2,3), outside a quarter turn about Z: the point (1,0,0) goes to (1,3,3), then (2,3,3).
    const Bytes abc =
        archive({xform("move", {kTranslate, kRotateZ}, {{1, 2, 3, 90}, {2, 2, 3, 90}}, {triangle("tri")})});
    const auto cache = cache_of(abc);
    REQUIRE(cache->info().frame_count() == 2);
    CHECK(cache->info().times[1] == doctest::Approx(1.0 / 24.0));
    CHECK(cache->info().tracks[0].name == "move/tri");
    CHECK(has_point(read(*cache, 0, 0), {1, 3, 3}));
    CHECK(has_point(read(*cache, 0, 0), {0, 2, 3}));
    CHECK(has_point(read(*cache, 0, 1), {2, 3, 3}));
    CHECK(cache->frame(0, 0).geometryChunk == cache->frame(0, 1).geometryChunk);  // only the transform moves

    AssetsProject p;
    const auto source = write_abc(p, "anim.abc", abc);
    const Json r = p.ok("assets.import", {{"source", source.string()}, {"license", "CC0"}});
    CHECK(r["importer"] == "abc");
    CHECK(r["path"] == "assets/models/anim.glb");
    CHECK(r["details"]["result"] == "model");
    CHECK(r["details"]["clip"] == "anim");
    CHECK(has_text(r["nextSteps"], "Animator"));
    CHECK(p.manifest()["assets"]["assets/models/anim.glb"]["provenance"]["origin"] == "imported");

    const std::string glb = read_all(p.file("assets/models/anim.glb"));
    cgltf_options options{};
    cgltf_data* data = nullptr;
    REQUIRE(cgltf_parse(&options, glb.data(), glb.size(), &data) == cgltf_result_success);
    REQUIRE(cgltf_load_buffers(&options, data, nullptr) == cgltf_result_success);
    REQUIRE(data->animations_count == 1);
    REQUIRE(data->animations[0].channels_count == 1);  // the rotation does not move: no channel for it
    const cgltf_animation_channel& channel = data->animations[0].channels[0];
    CHECK(std::string(channel.target_node->name) == "move");
    CHECK(channel.target_path == cgltf_animation_path_type_translation);
    float key[3] = {};
    REQUIRE(cgltf_accessor_read_float(channel.sampler->output, 1, key, 3));
    CHECK(key[0] == doctest::Approx(2.0f));
    CHECK(key[1] == doctest::Approx(2.0f));
    CHECK(key[2] == doctest::Approx(3.0f));
    cgltf_free(data);
}

TEST_CASE("alembic: a deforming mesh of constant topology, with indexed uvs, vertex colours and a face set") {
    const Floats uvs{{0, 0, 1, 0, 1, 1, 0, 1}};
    const Floats colors{{1, 0, 0, 0, 1, 0, 0, 0, 1, 1, 1, 1}};
    Obj quad = rising_quad("cloth", 3, 0.25f);
    Prop& geom = quad.props[0];
    geom.children.push_back(compound(
        "uv", {numbers(".vals", kArray, kF32, 2, uvs), numbers(".indices", kArray, kU32, 1, Ints{{0, 3, 2, 1}})},
        "geoScope=fvr"));
    geom.children.push_back(
        compound(".arbGeomParams", {numbers("Cd", kArray, kF32, 3, colors, 0, "geoScope=vtx;interpretation=rgb")}));
    quad.children.push_back(
        {"front", "AbcGeom_FaceSet_v1", {compound(".faceset", {numbers(".faces", kArray, kI32, 1, Ints{{0}})})}, {}});

    const auto cache = cache_of(archive({quad}));
    const GeoCacheInfo& info = cache->info();
    REQUIRE(info.frame_count() == 3);
    REQUIRE(info.tracks.size() == 1);
    const GeoCacheTrackInfo& track = info.tracks[0];
    CHECK(track.constantTopology);
    CHECK(track.hasNormals);
    CHECK(track.hasUvs);
    CHECK(track.hasColors);
    CHECK_FALSE(track.hasVelocities);
    CHECK(track.maxVertices == 4);
    CHECK(track.maxIndices == 6);
    REQUIRE_FALSE(track.materials.empty());
    CHECK(track.materials.front() == "front");
    CHECK(info.boundsMax.z == doctest::Approx(0.5f).epsilon(0.001));

    const GeoCacheFrame first = read(*cache, 0, 0), last = read(*cache, 0, 2);
    CHECK(cache->frame(0, 0).topologyChunk == cache->frame(0, 2).topologyChunk);
    CHECK(cache->frame(0, 0).geometryChunk != cache->frame(0, 2).geometryChunk);
    CHECK(has_point(last, {1, 1, 0.5f}));
    REQUIRE(first.submeshes.size() == 1);
    CHECK(first.submeshes[0].material == 0);
    CHECK(first.submeshes[0].count == 6);
    for (const Vec3& n : first.normals) CHECK(n.z == doctest::Approx(1.0f).epsilon(0.001));
    // Counter-clockwise from the front: the faces of the file were turned around, the model was not mirrored.
    REQUIRE(first.indices.size() == 6);
    const Vec3 a = first.positions[first.indices[0]], b = first.positions[first.indices[1]],
               c = first.positions[first.indices[2]];
    CHECK((b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x) > 0.0f);
    const std::size_t corner = vertex_at(first, {0, 0, 0});
    CHECK(first.uvs[corner].x == doctest::Approx(0.0f));
    CHECK(first.uvs[corner].y == doctest::Approx(1.0f));  // the file's v goes up
    const std::size_t second = vertex_at(first, {1, 0, 0});
    CHECK(first.colors[second * 4 + 0] == doctest::Approx(0.0f));
    CHECK(first.colors[second * 4 + 1] == doctest::Approx(1.0f));
    CHECK(first.colors[second * 4 + 3] == doctest::Approx(1.0f));

    const GeoCacheSample between = cache->sample(info.times[1] + 0.25 / 24.0);
    CHECK(between.frame0 == 1);
    CHECK(between.frame1 == 2);
    CHECK(between.alpha == doctest::Approx(0.25f).epsilon(0.001));
    CHECK(cache->sample(-1.0).frame1 == 0);
    CHECK(cache->sample(99.0).frame0 == 2);
    CHECK(cache->sample(std::nan("")).frame0 == 0);
}

TEST_CASE("alembic: topology that changes keeps the velocities") {
    const Floats points{kQuad, {0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 1, 0, 2, 0, 0, 2, 1, 0}};
    const Ints indices{{0, 3, 2, 1}, {0, 3, 2, 1, 1, 2, 5, 4}};
    const Ints counts{{4}, {4, 4}};
    const Floats velocities{std::vector<float>(12, 2.0f), std::vector<float>(18, 2.0f)};
    const auto cache = cache_of(
        archive({mesh("water", points, indices, counts, {numbers(".velocities", kArray, kF32, 3, velocities, 1)})}));
    const GeoCacheTrackInfo& track = cache->info().tracks[0];
    CHECK_FALSE(track.constantTopology);
    CHECK(track.hasVelocities);
    CHECK(track.maxVertices == 6);
    CHECK(track.maxIndices == 12);
    const GeoCacheFrame first = read(*cache, 0, 0), second = read(*cache, 0, 1);
    CHECK(first.positions.size() == 4);
    CHECK(second.positions.size() == 6);
    CHECK(second.indices.size() == 12);
    REQUIRE(second.velocities.size() == 6);
    CHECK(second.velocities[0].y == doctest::Approx(2.0f));
    CHECK(has_point(second, {2, 1, 0}));
}

TEST_CASE("alembic: cyclic and uneven time samplings, repeated samples, a frame rate and a frame range") {
    SUBCASE("cyclic: two samples a second") {
        const auto cache = cache_of(archive({rising_quad("m", 4, 1.0f)}, {Sampling{1.0, {0.0, 0.25}}}));
        REQUIRE(cache->info().frame_count() == 4);
        const std::vector<double> expected{0.0, 0.25, 1.0, 1.25};
        for (std::size_t i = 0; i < 4; ++i) CHECK(cache->info().times[i] == doctest::Approx(expected[i]));
        CHECK(has_point(read(*cache, 0, 3), {1, 1, 3}));
    }
    SUBCASE("uneven, sampled at a frame rate") {
        assets_detail::ImportRequest request;
        request.source = "t.abc";
        request.dest = "assets/t.fageo";
        const Bytes abc = archive({rising_quad("m", 3, 1.0f)}, {Sampling{kAcyclic, {0.0, 0.1, 0.5}}});
        request.fps = 10.0;
        auto all = assets_detail::import_abc_bytes(abc, request);
        REQUIRE_MESSAGE(all.ok(), all.error().message);
        auto cache = GeoCache::open_bytes(all->files.front().bytes);
        REQUIRE(cache.ok());
        REQUIRE((*cache)->info().frame_count() == 6);
        CHECK(has_point(read(**cache, 0, 3), {1, 1, 1.5f}));  // half way from 0.1 to 0.5

        request.frames = std::array<long long, 2>{1, 3};
        auto part = assets_detail::import_abc_bytes(abc, request);
        REQUIRE_MESSAGE(part.ok(), part.error().message);
        CHECK(part->details["startSeconds"] == doctest::Approx(0.1));
        cache = GeoCache::open_bytes(part->files.front().bytes);
        REQUIRE(cache.ok());
        REQUIRE((*cache)->info().frame_count() == 3);
        CHECK((*cache)->info().times[0] == doctest::Approx(0.0));
        CHECK(has_point(read(**cache, 0, 0), {1, 1, 1}));
        CHECK(has_point(read(**cache, 0, 2), {1, 1, 1.5f}));

        request.frames = std::array<long long, 2>{3, 1};
        auto backwards = assets_detail::import_abc_bytes(abc, request);
        REQUIRE_FALSE(backwards.ok());
        CHECK(backwards.error().message.find("/frames") != std::string::npos);
    }
    SUBCASE("repeated samples are stored once") {
        std::vector<float> high = kQuad;
        high[8] = 1.0f;
        const Floats points{kQuad, kQuad, high, high, kQuad};
        const auto cache = cache_of(archive({mesh("m", points, {{0, 3, 2, 1}}, {{4}})}));
        REQUIRE(cache->info().frame_count() == 5);
        CHECK(cache->frame(0, 0).geometryChunk == cache->frame(0, 1).geometryChunk);
        CHECK(cache->frame(0, 2).geometryChunk == cache->frame(0, 3).geometryChunk);
        CHECK(cache->frame(0, 0).geometryChunk == cache->frame(0, 4).geometryChunk);
        CHECK(cache->frame(0, 0).geometryChunk != cache->frame(0, 2).geometryChunk);
        CHECK(has_point(read(*cache, 0, 3), {1, 1, 1}));
    }
}

TEST_CASE("alembic: positions are off by less than the precision, and the same file gives the same bytes") {
    Floats points(2);
    Ints indices(1), counts(1);
    for (int i = 0; i < 48; ++i) {
        for (int frame = 0; frame < 2; ++frame)
            for (int axis = 0; axis < 3; ++axis) {
                const double x = double(i * 3 + axis + 1) * 0.6180339887498949 * double(frame + 1);
                points[std::size_t(frame)].push_back(static_cast<float>((x - std::floor(x)) * 20.0 - 10.0));
            }
        indices[0].push_back(i);
    }
    counts[0].assign(16, 3);
    const Bytes abc = archive({mesh("soup", points, indices, counts)});
    for (const double precision : {0.01, 1e-4}) {
        const auto cache = cache_of(abc, precision);
        CHECK(cache->info().precision == doctest::Approx(precision));
        for (std::size_t frame = 0; frame < 2; ++frame) {
            const GeoCacheFrame f = read(*cache, 0, frame);
            REQUIRE(f.positions.size() == 48);
            for (std::size_t i = 0; i < 48; ++i) {
                const float* source = &points[frame][i * 3];
                bool found = false;
                for (const Vec3& v : f.positions) {
                    const double dx = double(v.x) - source[0], dy = double(v.y) - source[1],
                                 dz = double(v.z) - source[2];
                    found = found || std::sqrt(dx * dx + dy * dy + dz * dz) <= precision;
                }
                CHECK(found);
            }
        }
    }
    auto one = convert(abc), two = convert(abc);
    REQUIRE(one.ok());
    REQUIRE(two.ok());
    CHECK(one->files.front().bytes == two->files.front().bytes);
}

TEST_CASE("alembic: what is not imported is named, and hidden meshes are left out") {
    Obj hidden = triangle("ghost");
    hidden.props.push_back(numbers<int>("visible", kScalar, kI8, 1, {{0}}));
    Obj cage = triangle("cage");
    cage.schema = "AbcGeom_SubD_v1";
    const Obj curves{"hair", "AbcGeom_Curve_v2", {}, {}};
    const Obj camera{"cam", "AbcGeom_Camera_v1", {}, {}};
    auto out = convert(archive({cage, hidden, curves, camera}), "assets/t.glb");
    REQUIRE_MESSAGE(out.ok(), out.error().message);
    Json warnings = Json::array();
    for (const std::string& w : out->warnings) warnings.push_back(w);
    CHECK(has_text(warnings, "control cage"));
    CHECK(has_text(warnings, "curves"));
    CHECK(has_text(warnings, "cameras"));
    CHECK(has_text(warnings, "hidden"));
    CHECK(out->details["meshes"] == 1);
    CHECK(out->details["why"] == "nothing in the file is animated");

    Obj blink = triangle("blink");
    blink.props.push_back(numbers<int>("visible", kScalar, kI8, 1, {{1}, {0}}, 1));
    const auto cache = cache_of(archive({blink}));
    REQUIRE(cache->info().frame_count() == 2);
    CHECK(cache->frame(0, 0).visible);
    CHECK_FALSE(cache->frame(0, 1).visible);
}

TEST_CASE("alembic: scale, up and front axes turn the model without mirroring it") {
    AssetsProject p;
    const auto source = write_abc(p, "up.abc", archive({rising_quad("m", 2, 100.0f)}));
    const Json r = p.ok("assets.import", {{"source", source.string()}, {"scale", 0.01}, {"upAxis", "z"}});
    CHECK(r["path"] == "assets/models/up.fageo");
    auto cache = GeoCache::open(fs::path_to_utf8(p.file("assets/models/up.fageo")));
    REQUIRE_MESSAGE(cache.ok(), cache.error().message);
    // (x, y, z) of a Z-up file in centimetres is (x, z, -y) metres here.
    CHECK(has_point(read(**cache, 0, 1), {0.01f, 1.0f, -0.01f}, 2e-4f));
    CHECK(has_point(read(**cache, 0, 0), {0.01f, 0.0f, 0.0f}, 2e-4f));
}

TEST_CASE("assets.import: a geometry cache is recorded, inspected and checked by project.validate") {
    AssetsProject p;
    write_all(p.file("project.json"), R"({"name":"g","version":"1.0.0"})");
    const auto source = write_abc(p, "flag.abc", archive({rising_quad("flag", 3, 0.25f)}));

    CommandResult model = p.call("assets.import", {{"source", source.string()}, {"path", "assets/models/flag.glb"}});
    REQUIRE_FALSE(model.ok);
    CHECK(model.error["message"].get<std::string>().find("deforms") != std::string::npos);
    CHECK(model.error["hint"].get<std::string>().find(".fageo") != std::string::npos);
    CHECK_FALSE(p.exists("assets/models/flag.glb"));

    CommandResult frames = p.call("assets.import", {{"source", source.string()}, {"frames", Json::array({0.5, 2})}});
    REQUIRE_FALSE(frames.ok);
    CHECK(frames.error["message"].get<std::string>().find("frames") != std::string::npos);
    CommandResult axes = p.call("assets.import", {{"source", source.string()}, {"upAxis", "y"}, {"frontAxis", "-y"}});
    REQUIRE_FALSE(axes.ok);
    CHECK(axes.error["message"].get<std::string>().find("/frontAxis") != std::string::npos);

    const Json r = p.ok("assets.import", {{"source", source.string()}, {"license", "CC0"}});
    CHECK(r["path"] == "assets/models/flag.fageo");
    CHECK(r["details"]["result"] == "geometryCache");
    CHECK(r["details"]["frames"] == 3);
    CHECK(r["written"][0]["kind"] == "geometryCache");
    CHECK(r["written"][0]["bytes"] == read_all(p.file("assets/models/flag.fageo")).size());
    CHECK(has_text(r["nextSteps"], "a GeometryCache with \"cache\": \"assets/models/flag.fageo\""));
    CHECK(p.manifest()["assets"]["assets/models/flag.fageo"]["provenance"]["license"] == "CC0");

    CommandResult again = p.call("assets.import", {{"source", source.string()}});
    REQUIRE_FALSE(again.ok);
    CHECK(again.error["code"] == "exists");
    p.ok("assets.import", {{"source", source.string()}, {"overwrite", true}});
    // Nothing is left next to the file, whether the import went through or not.
    for (const auto& entry : std::filesystem::directory_iterator(p.file("assets/models")))
        CHECK(entry.path().filename() == std::filesystem::path("flag.fageo"));

    const Json seen = p.ok("assets.inspect", {{"path", "assets/models/flag.fageo"}});
    CHECK(seen["geometryCache"]["frames"] == 3);
    CHECK(seen["geometryCache"]["tracks"][0]["name"] == "flag");
    CHECK(seen["geometryCache"]["tracks"][0]["maxTriangles"] == 2);

    const auto errors_about_the_cache = [&] {
        int count = 0;
        for (const ValidationIssue& e : validate_project(p.dir).errors)
            count += e.file == "assets/models/flag.fageo" ? 1 : 0;
        return count;
    };
    CHECK(errors_about_the_cache() == 0);
    const std::string whole = read_all(p.file("assets/models/flag.fageo"));
    write_all(p.file("assets/models/flag.fageo"), whole.substr(0, whole.size() - 1));
    CHECK(errors_about_the_cache() == 1);
}

TEST_CASE("alembic and fageo: files cut short or damaged are errors, never a crash") {
    Obj quad = rising_quad("m", 2, 0.5f);
    const Bytes abc = archive({xform("root", {kScale, kTranslate}, {{2, 2, 2, 0, 0, 0}, {2, 2, 2, 1, 0, 0}}, {quad})});
    auto whole = convert(abc);
    REQUIRE_MESSAGE(whole.ok(), whole.error().message);
    const Bytes cache = whole->files.front().bytes;

    for (std::size_t length = 0; length < abc.size(); ++length) {
        const auto out = convert(Bytes(abc.begin(), abc.begin() + static_cast<std::ptrdiff_t>(length)));
        CHECK_MESSAGE(!out.ok(), "cut to " << length);
    }
    for (std::size_t length = 0; length < cache.size(); ++length) {
        const auto out =
            GeoCache::open_bytes(Bytes(cache.begin(), cache.begin() + static_cast<std::ptrdiff_t>(length)));
        CHECK_MESSAGE(!out.ok(), "cut to " << length);
    }
    // A changed byte may still be a valid file; it must only never be read out of bounds (the sanitizer jobs see that).
    for (std::size_t i = 0; i < abc.size(); ++i) {
        Bytes damaged = abc;
        damaged[i] ^= 0xff;
        (void)convert(damaged);
    }
    for (std::size_t i = 0; i < cache.size(); ++i) {
        Bytes damaged = cache;
        damaged[i] ^= 0xff;
        const auto out = GeoCache::open_bytes(std::move(damaged));
        if (!out.ok()) continue;
        GeoCacheFrame frame;
        for (std::size_t t = 0; t < (*out)->info().tracks.size(); ++t)
            for (std::size_t f = 0; f < (*out)->info().frame_count(); ++f) (void)(*out)->read_frame(t, f, frame);
    }

    Bytes hdf5{0x89, 'H', 'D', 'F', '\r', '\n', 0x1a, '\n'};
    hdf5.resize(64);
    auto old = convert(hdf5);
    REQUIRE_FALSE(old.ok());
    CHECK(old.error().message.find("HDF5") != std::string::npos);
    CHECK(old.error().hint.find("Ogawa") != std::string::npos);
    Bytes open = abc;
    open[5] = 0;
    auto unfinished = convert(open);
    REQUIRE_FALSE(unfinished.ok());
    CHECK(unfinished.error().message.find("never finished") != std::string::npos);

    GeoCacheFrame frame;
    auto good = GeoCache::open_bytes(cache);
    REQUIRE(good.ok());
    CHECK_FALSE((*good)->read_frame(1, 0, frame).ok());
    CHECK_FALSE((*good)->read_frame(0, 2, frame).ok());
}

TEST_CASE("alembic: every way of encoding the headers reads the same") {
    // A property that never changes (the faces), one where every sample differs (the points) and one that changes once,
    // in the middle (the transform); a face set and uvs for the metadata.
    Obj quad = rising_quad("cloth", 4, 0.25f);
    quad.props[0].children.push_back(
        compound("uv", {numbers(".vals", kArray, kF32, 2, Floats{{0, 0, 1, 0, 1, 1, 0, 1}})}, "geoScope=vtx"));
    quad.children.push_back(
        {"front", "AbcGeom_FaceSet_v1", {compound(".faceset", {numbers(".faces", kArray, kI32, 1, Ints{{0}})})}, {}});
    const std::vector<Obj> scene{xform("move", {kTranslate}, {{0, 0, 0}, {0, 0, 0}, {1, 0, 0}, {1, 0, 0}}, {quad})};
    const auto baseline = convert(archive(scene));
    REQUIRE_MESSAGE(baseline.ok(), baseline.error().message);
    for (int hint = 0; hint < 3; ++hint)
        for (const bool indexed : {false, true})
            for (const bool usual : {false, true}) {
                CAPTURE(hint);
                CAPTURE(indexed);
                CAPTURE(usual);
                Ogawa writer;
                writer.style = {hint, indexed, usual};
                const auto out = convert(archive(scene, {k24}, writer));
                REQUIRE_MESSAGE(out.ok(), out.error().message);
                CHECK(out->files.front().bytes == baseline->files.front().bytes);
                CHECK(out->warnings == baseline->warnings);
            }
    // The `usual` encoding has all three kinds of property in this scene.
    Ogawa writer;
    writer.style.usual = true;
    Obj top;
    top.children = scene;
    write_object(writer, top);
    CHECK(writer.constant > 0);
    CHECK(writer.plain > 0);
    CHECK(writer.ranged > 0);
}

TEST_CASE("alembic: an instance is a copy of its source under the instance's own place") {
    const auto move = [](const std::string& name, double x, double y, double z, std::vector<Obj> children) {
        return xform(name, {kTranslate}, {{x, y, z}}, std::move(children));
    };
    const auto cache = cache_of(archive({
        move("a", 1, 0, 0, {triangle("tri")}),
        move("b", 10, 0, 0, {instance("tri", "/a/tri")}),     // a mesh
        move("c", 0, 5, 0, {instance("group", "/a")}),        // a parent with its children and its transform
        move("d", 0, 0, 3, {instance("x", "/c/group/tri")}),  // through an instance
    }));
    REQUIRE(cache->info().tracks.size() == 4);
    const std::array<std::pair<const char*, Vec3>, 4> expected{
        {{"a/tri", {2, 0, 0}}, {"b/tri", {11, 0, 0}}, {"c/group/tri", {2, 5, 0}}, {"d/x", {1, 0, 3}}}};
    for (std::size_t i = 0; i < expected.size(); ++i) {
        CAPTURE(i);
        CHECK(cache->info().tracks[i].name == expected[i].first);
        CHECK(has_point(read(*cache, i, 0), expected[i].second));
    }
}

TEST_CASE("alembic: the instances of a mesh that never deforms share one mesh of the model") {
    std::vector<Obj> objects{triangle("tri")};
    for (int i = 1; i <= 4; ++i)
        objects.push_back(
            xform("at" + std::to_string(i), {kTranslate}, {{i * 10.0, 0, 0}}, {instance("copy", "/tri")}));
    objects.push_back(triangle("other"));  // its own data: a mesh of its own
    auto out = convert(archive(objects), "assets/t.glb");
    REQUIRE_MESSAGE(out.ok(), out.error().message);
    const auto& bytes = out->files.front().bytes;
    cgltf_options options{};
    cgltf_data* data = nullptr;
    REQUIRE(cgltf_parse(&options, bytes.data(), bytes.size(), &data) == cgltf_result_success);
    CHECK(data->meshes_count == 2);
    std::size_t placed = 0;
    for (std::size_t i = 0; i < data->nodes_count; ++i) placed += data->nodes[i].mesh == &data->meshes[0] ? 1 : 0;
    CHECK(placed == 5);
    cgltf_free(data);
    CHECK(out->details["vertices"] == 18);  // what is drawn: six triangles
    CHECK(out->details["triangles"] == 6);
}

TEST_CASE("alembic: an instance with no source is left out, a cycle and a runaway expansion are errors") {
    const auto missing = convert(archive({triangle("tri"), instance("ghost", "/nowhere/tri")}));
    REQUIRE_MESSAGE(missing.ok(), missing.error().message);
    CHECK(has_text(Json(missing->warnings), "ghost"));
    CHECK(has_text(Json(missing->warnings), "/nowhere/tri"));

    const auto holder = [](const std::string& name, std::vector<Obj> children) {
        return xform(name, {kTranslate}, {{0, 0, 0}}, std::move(children));
    };
    const std::vector<std::vector<Obj>> cycles{
        {triangle("tri"), holder("a", {instance("again", "/a")})},
        {triangle("tri"), holder("a", {instance("toB", "/b")}), holder("b", {instance("toA", "/a")})},
        {triangle("tri"), instance("s", "/s")},
        {triangle("tri"), instance("s", "/t"), instance("t", "/s")},
    };
    for (std::size_t i = 0; i < cycles.size(); ++i) {
        CAPTURE(i);
        const auto out = convert(archive(cycles[i]));
        REQUIRE_FALSE(out.ok());
        CHECK(out.error().message.find("cycle") != std::string::npos);
    }

    // Each level holds two instances of the one before: 2^30 objects from a file of a few kilobytes.
    std::vector<Obj> doubling{holder("l0", {triangle("tri")})};
    for (int level = 1; level <= 30; ++level) {
        const std::string below = "/l" + std::to_string(level - 1);
        doubling.push_back(holder("l" + std::to_string(level), {instance("one", below), instance("two", below)}));
    }
    const Bytes bomb = archive(doubling);
    CHECK(bomb.size() < 64 * 1024);
    assets_detail::ImportRequest request;
    request.source = "t.abc";
    request.dest = "assets/t.fageo";
    request.limits.maxNodes = 5000;
    const auto out = assets_detail::import_abc_bytes(bomb, request);
    REQUIRE_FALSE(out.ok());
    CHECK(out.error().hint.find("maxNodes") != std::string::npos);
}

TEST_CASE("alembic: more face sets than a mesh can have are refused") {
    const auto with_sets = [](int count) {
        Obj quad = rising_quad("cloth", 1, 0.0f);
        for (int i = 0; i < count; ++i)
            quad.children.push_back({"s" + std::to_string(i),
                                     "AbcGeom_FaceSet_v1",
                                     {compound(".faceset", {numbers(".faces", kArray, kI32, 1, Ints{{0}})})},
                                     {}});
        return archive({quad});
    };
    const auto most = convert(with_sets(4095));
    CHECK_MESSAGE(most.ok(), (most.ok() ? "" : most.error().message));
    const auto over = convert(with_sets(4096));
    REQUIRE_FALSE(over.ok());
    CHECK(over.error().message.find("4096 face sets") != std::string::npos);
}

TEST_CASE("alembic: a node that leaves its parent part way has its own place at every frame") {
    Obj child = xform("child", {kTranslate}, {{0, 2, 0}, {0, 2, 0}}, {triangle("tri")});
    child.props[0].children[0] = numbers<int>(".inherits", kScalar, kBool, 1, {{1}, {0}}, 1);
    const Bytes abc = archive({xform("parent", {kTranslate}, {{5, 0, 0}, {5, 0, 0}}, {child})});
    const auto cache = cache_of(abc);
    CHECK(has_point(read(*cache, 0, 0), {5, 2, 0}));
    CHECK(has_point(read(*cache, 0, 1), {0, 2, 0}));

    const auto model = convert(abc, "assets/t.glb");
    REQUIRE_MESSAGE(model.ok(), model.error().message);
    const std::vector<std::uint8_t>& glb = model->files.front().bytes;
    cgltf_options options{};
    cgltf_data* data = nullptr;
    REQUIRE(cgltf_parse(&options, glb.data(), glb.size(), &data) == cgltf_result_success);
    bool found = false;
    for (cgltf_size i = 0; i < data->nodes_count; ++i) {
        const cgltf_node& node = data->nodes[i];
        if (std::string(node.name) != "child") continue;
        found = true;
        CHECK(node.parent == nullptr);
        CHECK(node.translation[0] == doctest::Approx(5.0f));  // its place in the world at the first frame
        CHECK(node.translation[1] == doctest::Approx(2.0f));
    }
    CHECK(found);
    cgltf_free(data);
}

TEST_CASE("alembic: an existing destination is said before the meshes are converted") {
    // A deforming mesh whose face names a point that is not there: found only when the mesh is converted.
    const Floats points{{0, 0, 0, 1, 0, 0, 0, 1, 0}, {0, 0, 0, 1, 0, 0, 0, 2, 0}};
    const Bytes abc = archive({mesh("bad", points, {{0, 2, 9}}, {{3}})});
    AssetsProject p;
    const auto source = write_abc(p, "bad.abc", abc);
    const Json args{{"source", source.string()}, {"license", "CC0"}};
    const CommandResult fresh = p.call("assets.import", args);
    REQUIRE_FALSE(fresh.ok);
    CHECK(fresh.error["code"] == "failed");

    write_all(p.file("assets/models/bad.fageo"), "taken");
    const CommandResult taken = p.call("assets.import", args);
    REQUIRE_FALSE(taken.ok);
    CHECK(taken.error["code"] == "exists");
    CHECK(taken.error["message"].get<std::string>().find("bad.fageo") != std::string::npos);
    CHECK(read_all(p.file("assets/models/bad.fageo")) == "taken");
}

TEST_CASE("alembic: an import sweeps the old leftovers of its own destination, and nothing else") {
    AssetsProject p;
    const auto source = write_abc(p, "anim.abc", archive({rising_quad("cloth", 3, 0.25f)}));
    const auto models = p.file("assets/models");
    const std::vector<std::string> swept{"anim.fageo.fa-tmp1_0", "anim.glb.fa-tmp23_4"};
    const std::vector<std::string> kept{"other.fageo.fa-tmp1_0", "anim.fageo.fa-tmp1_x", "anim.fageo.fa-tmp1",
                                        "anim.fageo.fa-tmp1_0.bak", "anim.png.fa-tmp1_0"};
    const auto old = std::filesystem::file_time_type::clock::now() - std::chrono::hours(1);
    for (const auto* names : {&swept, &kept})
        for (const std::string& name : *names) {
            write_all(models / name, "left");
            std::filesystem::last_write_time(models / name, old);
        }
    write_all(models / "anim.fageo.fa-tmp9_9", "being written");  // just now: an import that is running
    p.ok("assets.import", {{"source", source.string()}, {"license", "CC0"}});
    for (const std::string& name : swept) {
        CAPTURE(name);
        CHECK_FALSE(p.exists("assets/models/" + name));
    }
    for (const std::string& name : kept) {
        CAPTURE(name);
        CHECK(p.exists("assets/models/" + name));
    }
    CHECK(p.exists("assets/models/anim.fageo.fa-tmp9_9"));
    CHECK(p.exists("assets/models/anim.fageo"));

    // A destination written in capitals: its temporary file has the extension in lower case all the same.
    write_all(models / "Loud.fageo.fa-tmp5_0", "left");
    std::filesystem::last_write_time(models / "Loud.fageo.fa-tmp5_0", old);
    p.ok("assets.import", {{"source", source.string()}, {"path", "assets/models/Loud.FAGEO"}, {"license", "CC0"}});
    CHECK_FALSE(p.exists("assets/models/Loud.fageo.fa-tmp5_0"));
}
