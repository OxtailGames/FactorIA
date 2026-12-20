// M107.3d1: the runtime of the VoxelVolume component (fa/scene/voxel_volume.h): the document it shows, edits in world
// coordinates, which chunks an edit dirties, the chunk meshing jobs and their determinism, saving, the state hash, the checks.
#include <doctest.h>

#include <cmath>
#include <cstdint>
#include <cstring>
#include <filesystem>
#include <limits>
#include <set>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/core/jobs.h"
#include "fa/core/reflect.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/state_hash.h"
#include "fa/scene/voxel_doc.h"
#include "fa/scene/voxel_ops.h"
#include "fa/scene/voxel_volume.h"
#include "fa/scene/world.h"

using namespace fa;

namespace {

struct TempDir {
    std::filesystem::path dir;
    explicit TempDir(const char* prefix) : dir(fs::make_temp_dir(prefix).value()) {}
    ~TempDir() {
        std::error_code ec;
        std::filesystem::remove_all(dir, ec);
        clear_voxel_doc_cache();
    }
    TempDir(const TempDir&) = delete;
    TempDir& operator=(const TempDir&) = delete;
    std::string file(const char* name) const { return (dir / name).generic_string(); }
};

struct PoolScope {
    bool started = false;
    explicit PoolScope(const jobs::Settings* s) {
        if (!s) return;
        REQUIRE(jobs::start(*s).ok());
        started = true;
    }
    ~PoolScope() {
        if (started) jobs::stop();
    }
};

// A grid of blobs and slabs from a fixed generator: filled cells across every chunk border, holes inside.
VoxelGrid sample_grid(VoxelCoord size, int salt = 0) {
    VoxelGrid g(size.x, size.y, size.z);
    for (int y = 0; y < size.y; ++y) {
        for (int z = 0; z < size.z; ++z) {
            for (int x = 0; x < size.x; ++x) {
                const int h = (x * 7 + z * 13 + y * 31 + salt * 5) % 11;
                const bool ground = y < 6 + (x / 6 + z / 5 + salt) % 5;
                if (ground && h != 3) g.set(x, y, z, std::uint8_t(1 + (x / 4 + z / 4 + y) % 4));
            }
        }
    }
    return g;
}

VoxelDoc sample_doc(VoxelCoord size, int frames = 1) {
    VoxelDoc doc = *make_voxel_doc(size);
    doc.frames.clear();
    for (int f = 0; f < frames; ++f) doc.frames.push_back(VoxelFrame{});
    doc.grids.clear();
    for (int f = 0; f < frames; ++f) doc.grids.push_back(sample_grid(size, f));
    doc.pivot = {size.x * 0.5f, 0, size.z * 0.5f};
    doc.voxelSize = 0.25f;
    for (int i = 1; i <= 4; ++i)
        doc.palette[std::size_t(i)] = VoxelColor{std::uint8_t(40 * i), 90, std::uint8_t(250 - 40 * i), 255};
    return doc;
}

std::string write_doc(const TempDir& tmp, const char* name, const VoxelDoc& doc) {
    const std::string path = tmp.file(name);
    REQUIRE(fs::write_text(path, voxel_doc_to_json(doc).dump(2)).ok());
    return path;
}

std::uint64_t fnv(std::uint64_t h, const void* p, std::size_t n) {
    const auto* b = static_cast<const unsigned char*>(p);
    for (std::size_t i = 0; i < n; ++i) h = (h ^ b[i]) * 1099511628211ull;
    return h;
}

// Every bit of one chunk's mesh and boxes.
std::uint64_t chunk_hash(const VoxelChunkMesh& c) {
    std::uint64_t h = 1469598103934665603ull;
    if (c.mesh) {
        h = fnv(h, c.mesh->positions.data(), c.mesh->positions.size() * sizeof(float));
        h = fnv(h, c.mesh->normals.data(), c.mesh->normals.size() * sizeof(float));
        h = fnv(h, c.mesh->uvs.data(), c.mesh->uvs.size() * sizeof(float));
        h = fnv(h, c.mesh->colors.data(), c.mesh->colors.size() * sizeof(float));
        h = fnv(h, c.mesh->indices.data(), c.mesh->indices.size() * sizeof(std::uint32_t));
    }
    if (c.boxes) h = fnv(h, c.boxes->data(), c.boxes->size() * sizeof(VoxelBox));
    return h;
}

std::vector<std::uint64_t> all_hashes(const VoxelVolume& v) {
    std::vector<std::uint64_t> out;
    for (const VoxelChunkMesh& c : voxel_volume_chunks(v)) out.push_back(chunk_hash(c));
    return out;
}

std::vector<std::uint32_t> versions(const VoxelVolume& v) {
    std::vector<std::uint32_t> out;
    for (const VoxelChunkMesh& c : voxel_volume_chunks(v)) out.push_back(c.version);
    return out;
}

// The chunks whose version went up between two snapshots.
std::set<int> bumped(const std::vector<std::uint32_t>& before, const std::vector<std::uint32_t>& after) {
    std::set<int> out;
    REQUIRE(before.size() == after.size());
    for (std::size_t i = 0; i < before.size(); ++i)
        if (before[i] != after[i]) out.insert(int(i));
    return out;
}

// A volume of 3 x 2 x 2 chunks (70 x 40 x 36 cells) with its own cells.
VoxelVolume own_volume(bool smooth, bool collision = false) {
    VoxelVolume v;
    const VoxelGrid g = sample_grid({70, 40, 36});
    v.sizeX = g.sx;
    v.sizeY = g.sy;
    v.sizeZ = g.sz;
    v.voxels.assign(g.cells.data(), g.cells.size());
    v.smooth = smooth;
    v.collision = collision;
    return v;
}

int chunk_of(const VoxelVolume& v, int cx, int cy, int cz) {
    const VoxelVolumeInfo info = voxel_volume_info(v);
    return cx + info.chunks.x * (cz + info.chunks.z * cy);
}

std::string error_of(const Result<void>& r) {
    REQUIRE_FALSE(r.ok());
    return r.error().message + " | " + r.error().hint;
}

}  // namespace

TEST_CASE("voxel volume: a volume meshes its document and does nothing once nothing changed") {
    TempDir tmp("fa_voxel_volume");
    const VoxelDoc doc = sample_doc({70, 40, 36});
    VoxelVolume v;
    v.document = write_doc(tmp, "a.voxel.json", doc);
    CHECK(voxel_volume_chunks(v).empty());  // nothing before the first update
    const VoxelUpdateResult first = voxel_volume_update(v, {true, 0});
    INFO(first.error);
    CHECK(first.error.empty());
    CHECK(first.submitted == 12);
    CHECK(first.adopted == 12);
    CHECK(first.pending == 0);
    CHECK(first.dirty == 0);
    CHECK(first.changed);
    const VoxelVolumeInfo info = voxel_volume_info(v);
    CHECK(info.valid);
    CHECK(info.fromDocument);
    CHECK(info.size == VoxelCoord{70, 40, 36});
    CHECK(info.chunks == VoxelCoord{3, 2, 2});
    CHECK(info.voxelSize == 0.25f);
    CHECK(info.pivot.x == 35.0f);
    CHECK(info.pivot.z == 18.0f);
    std::size_t triangles = 0;
    for (const VoxelChunkMesh& c : voxel_volume_chunks(v)) {
        CHECK(c.version == 1);
        CHECK(c.boxes == nullptr);     // collision is off
        if (c.chunk.y == 1) continue;  // the ground is lower than 32 cells: the upper chunks are empty
        REQUIRE(c.mesh != nullptr);
        triangles += c.mesh->triangle_count();
        CHECK(c.mesh->tangents.size() == c.mesh->positions.size() / 3 * 4);
    }
    CHECK(triangles > 1000);
    // The mesh is in the volume's space: the pivot is the origin, a cell is voxelSize wide.
    const MeshData& m = *voxel_volume_chunks(v)[0].mesh;
    CHECK(m.bmin.x == doctest::Approx(-35 * 0.25f));
    CHECK(m.bmin.y == doctest::Approx(0.0f));
    // Nothing changed: the second update does no work.
    const std::vector<std::uint32_t> before = versions(v);
    const VoxelUpdateResult second = voxel_volume_update(v, {true, 0});
    CHECK(second.submitted == 0);
    CHECK(second.adopted == 0);
    CHECK_FALSE(second.changed);
    CHECK(versions(v) == before);
    // The palette is the document's.
    CHECK(voxel_volume_palette(v)[2] == doc.palette[2]);
    // A document that is not there says so, and the volume has no chunks.
    VoxelVolume lost;
    lost.document = tmp.file("nope.voxel.json");
    const VoxelUpdateResult bad = voxel_volume_update(lost, {true, 0});
    CHECK_FALSE(bad.error.empty());
    CHECK(voxel_volume_chunks(lost).empty());
    CHECK_FALSE(voxel_volume_info(lost).valid);
}

TEST_CASE("voxel volume: an edit dirties its chunk and the neighbours that read it, and no others") {
    for (const bool smooth : {false, true}) {
        INFO("smooth " << smooth);
        VoxelVolume v = own_volume(smooth);
        REQUIRE(voxel_volume_update(v, {true, 0}).adopted == 12);
        auto edit = [&](VoxelCoord at, std::uint8_t value) {
            const std::vector<std::uint32_t> before = versions(v);
            REQUIRE(voxel_volume_set(v, at, value).value() == 1);
            const VoxelUpdateResult r = voxel_volume_update(v, {true, 0});
            CHECK(r.dirty == 0);
            return bumped(before, versions(v));
        };
        // Inside a chunk and away from every border: that chunk only.
        CHECK(edit({10, 10, 10}, 9) == std::set<int>{chunk_of(v, 0, 0, 0)});
        CHECK(edit({10, 10, 10}, 5) == std::set<int>{chunk_of(v, 0, 0, 0)});
        // The same value again changes nothing: nothing is meshed again.
        {
            const std::vector<std::uint32_t> before = versions(v);
            CHECK(voxel_volume_set(v, {10, 10, 10}, 5).value() == 0);
            CHECK(voxel_volume_update(v, {true, 0}).submitted == 0);
            CHECK(bumped(before, versions(v)).empty());
        }
        // The last cell of chunk 0 on x is read by chunk 1 (the border is 1 cell for blocks, 3 for the smooth mesh).
        CHECK(edit({31, 10, 10}, 9) == std::set<int>{chunk_of(v, 0, 0, 0), chunk_of(v, 1, 0, 0)});
        // The first cell of chunk 1: read by chunk 0 as well.
        CHECK(edit({32, 10, 10}, 9) == std::set<int>{chunk_of(v, 0, 0, 0), chunk_of(v, 1, 0, 0)});
        // Two cells in: only the smooth mesh of the neighbour reads it.
        {
            const std::set<int> got = edit({34, 10, 10}, 9);
            if (smooth)
                CHECK(got == std::set<int>{chunk_of(v, 0, 0, 0), chunk_of(v, 1, 0, 0)});
            else
                CHECK(got == std::set<int>{chunk_of(v, 1, 0, 0)});
        }
        // Four cells in: no neighbour reads it.
        CHECK(edit({36, 10, 10}, 9) == std::set<int>{chunk_of(v, 1, 0, 0)});
        // A corner cell: the three borders at once (2 x 2 x 2 chunks).
        CHECK(edit({32, 32, 32}, 9) == std::set<int>{chunk_of(v, 0, 0, 0), chunk_of(v, 1, 0, 0), chunk_of(v, 0, 1, 0),
                                                     chunk_of(v, 1, 1, 0), chunk_of(v, 0, 0, 1), chunk_of(v, 1, 0, 1),
                                                     chunk_of(v, 0, 1, 1), chunk_of(v, 1, 1, 1)});
        // A cell outside the volume changes nothing.
        CHECK(voxel_volume_set(v, {-1, 0, 0}, 3).value() == 0);
        CHECK(voxel_volume_set(v, {70, 0, 0}, 3).value() == 0);
        CHECK(voxel_volume_update(v, {true, 0}).submitted == 0);
    }
}

TEST_CASE("voxel volume: meshes kept up to date by edits equal the meshes built from scratch") {
    // This is what makes the border of the dirty rule sufficient: every edit near a border, then the whole volume built again.
    for (const bool smooth : {false, true}) {
        INFO("smooth " << smooth);
        VoxelVolume v = own_volume(smooth, true);
        REQUIRE(voxel_volume_update(v, {true, 0}).adopted == 12);
        Rng rng(77);
        for (int i = 0; i < 60; ++i) {
            // Around the chunk borders x = 32, 64, y = 32, z = 32.
            auto near_border = [&](int border, int limit) {
                return std::clamp(border + int(rng.next_u32() % 9) - 4, 0, limit - 1);
            };
            const VoxelCoord at{i % 3 == 0 ? near_border(32, 70) : near_border(64, 70), near_border(32, 40),
                                near_border(32, 36)};
            REQUIRE(voxel_volume_set(v, at, std::uint8_t(rng.next_u32() % 4 == 0 ? 0 : 1 + rng.next_u32() % 4)).ok());
            if (i % 7 == 0) REQUIRE(voxel_volume_update(v, {true, 0}).error.empty());
        }
        REQUIRE(voxel_volume_sphere(v, {40, 10, 20}, 6, 0).ok());
        REQUIRE(voxel_volume_box(v, {60, 5, 30}, {66, 12, 34}, 3).ok());
        voxel_volume_build_all(v);
        // A fresh volume with a copy of the same cells.
        VoxelVolume fresh;
        fresh.sizeX = v.sizeX;
        fresh.sizeY = v.sizeY;
        fresh.sizeZ = v.sizeZ;
        fresh.voxels.assign(v.voxels.cdata(), v.voxels.size());
        fresh.smooth = smooth;
        fresh.collision = true;
        voxel_volume_build_all(fresh);
        const std::vector<std::uint64_t> a = all_hashes(v), b = all_hashes(fresh);
        REQUIRE(a.size() == 12);
        CHECK(a == b);
    }
}

namespace {

// What a run of edits and updates leaves, hashed after every update: the same list whatever the pool is.
std::vector<std::uint64_t> run_edits(const jobs::Settings* settings, bool smooth, bool wait) {
    PoolScope pool(settings);
    VoxelVolume v = own_volume(smooth, true);
    std::vector<std::uint64_t> log;
    auto snapshot = [&] {
        std::uint64_t h = 1469598103934665603ull;
        const auto hashes = all_hashes(v);
        h = fnv(h, hashes.data(), hashes.size() * sizeof(std::uint64_t));
        const auto vs = versions(v);
        h = fnv(h, vs.data(), vs.size() * sizeof(std::uint32_t));
        log.push_back(h);
    };
    VoxelUpdateOptions o;
    o.wait = wait;
    o.maxChunks = 5;  // several updates before everything is built
    for (int step = 0; step < 14; ++step) {
        if (step >= 3) {
            REQUIRE(voxel_volume_sphere(v, {10 + step * 4, 12, 8 + step * 2}, 3 + step % 4, step % 2 ? 0 : 3).ok());
            REQUIRE(voxel_volume_set(v, {31 + step % 3, 20, 31}, 2).ok());
        }
        voxel_volume_update(v, o);
        snapshot();
    }
    for (int i = 0; i < 4; ++i) {
        voxel_volume_update(v, o);
        snapshot();
    }
    return log;
}

}  // namespace

TEST_CASE("voxel volume: the same chunk meshes at every update with 0, 1 and 8 job threads") {
    for (const bool smooth : {false, true}) {
        for (const bool wait : {false, true}) {
            INFO("smooth " << smooth << " wait " << wait);
            const std::vector<std::uint64_t> none = run_edits(nullptr, smooth, wait);
            const jobs::Settings inlineJobs = jobs::Settings::inline_jobs();
            CHECK(run_edits(&inlineJobs, smooth, wait) == none);
            if (jobs::threads_supported()) {
                const jobs::Settings one = jobs::Settings::threads(1), eight = jobs::Settings::threads(8);
                CHECK(run_edits(&one, smooth, wait) == none);
                CHECK(run_edits(&eight, smooth, wait) == none);
            }
            // The log moves: the volume really was built step by step.
            std::set<std::uint64_t> distinct(none.begin(), none.end());
            CHECK(distinct.size() > 10);
        }
    }
}

TEST_CASE("voxel volume: results are adopted by the next update, and an edit made meanwhile is kept dirty") {
    VoxelVolume v = own_volume(false);
    const VoxelUpdateResult first = voxel_volume_update(v);
    CHECK(first.submitted == 12);
    CHECK(first.adopted == 0);  // started, not taken over yet
    CHECK(first.pending == 12);
    CHECK(voxel_volume_chunks(v)[0].version == 0);
    REQUIRE(voxel_volume_set(v, {5, 5, 5}, 9).ok());  // while the jobs are out
    const VoxelUpdateResult second = voxel_volume_update(v);
    CHECK(second.adopted == 12);
    CHECK(second.submitted == 1);  // chunk 0 again
    CHECK(second.pending == 1);
    CHECK(voxel_volume_chunks(v)[0].version == 1);
    const VoxelUpdateResult third = voxel_volume_update(v);
    CHECK(third.adopted == 1);
    CHECK(third.submitted == 0);
    CHECK(voxel_volume_chunks(v)[0].version == 2);
    // With the cap, the rest waits.
    VoxelVolume w = own_volume(false);
    VoxelUpdateOptions few;
    few.maxChunks = 5;
    const VoxelUpdateResult capped = voxel_volume_update(w, few);
    CHECK(capped.submitted == 5);
    CHECK(capped.dirty == 7);
    CHECK(voxel_volume_update(w, few).submitted == 5);
    CHECK(voxel_volume_update(w, few).submitted == 2);
}

TEST_CASE("voxel volume: the first edit copies the document into the volume and the meshes stay valid") {
    TempDir tmp("fa_voxel_volume");
    const VoxelDoc doc = sample_doc({40, 20, 40}, 2);
    VoxelVolume v;
    v.document = write_doc(tmp, "a.voxel.json", doc);
    v.frame = 1;
    REQUIRE(voxel_volume_update(v, {true, 0}).error.empty());
    const std::vector<std::uint64_t> shown = all_hashes(v);
    CHECK(v.voxels.empty());
    CHECK(voxel_volume_get(v, {3, 2, 1}) == doc.grid(1, 0).get(3, 2, 1));
    CHECK(v.voxels.empty());  // reading does not copy
    REQUIRE(voxel_volume_materialize(v).ok());
    CHECK(v.sizeX == 40);
    CHECK(v.sizeY == 20);
    CHECK(v.sizeZ == 40);
    REQUIRE(v.voxels.size() == 40u * 20u * 40u);
    CHECK(std::memcmp(v.voxels.cdata(), doc.grid(1, 0).cells.data(), v.voxels.size()) == 0);
    const VoxelUpdateResult after = voxel_volume_update(v, {true, 0});
    CHECK(after.submitted == 0);  // the same cells: the same meshes
    CHECK(all_hashes(v) == shown);
    CHECK_FALSE(voxel_volume_info(v).fromDocument);
    // From now on `frame` does not touch the volume.
    v.frame = 0;
    CHECK(voxel_volume_update(v, {true, 0}).submitted == 0);
    CHECK(voxel_volume_get(v, {3, 2, 1}) == doc.grid(1, 0).get(3, 2, 1));
    // While the volume shows its document, a frame change shows the other frame.
    VoxelVolume w;
    w.document = v.document;
    w.frame = 0;
    REQUIRE(voxel_volume_update(w, {true, 0}).error.empty());
    const std::vector<std::uint64_t> frame0 = all_hashes(w);
    w.frame = 1;
    const VoxelUpdateResult changed = voxel_volume_update(w, {true, 0});
    CHECK(changed.submitted > 0);
    CHECK(all_hashes(w) == shown);
    CHECK(all_hashes(w) != frame0);
    w.frame = 99;  // past the last: the last
    CHECK(voxel_volume_update(w, {true, 0}).submitted == 0);
    // A volume with no document and no cells cannot be edited, and says how to get cells.
    VoxelVolume empty;
    const std::string why = error_of(voxel_volume_materialize(empty));
    CHECK(why.find("no cells") != std::string::npos);
    CHECK(why.find("document") != std::string::npos);
    REQUIRE_FALSE(voxel_volume_set(empty, {0, 0, 0}, 1).ok());
    // ... and an empty volume of a size can be made, then edited.
    REQUIRE(voxel_volume_create(empty, {10, 10, 10}).ok());
    CHECK(voxel_volume_set(empty, {3, 3, 3}, 7).value() == 1);
    CHECK(voxel_volume_get(empty, {3, 3, 3}) == 7);
    CHECK_FALSE(voxel_volume_create(empty, {4, 4, 4}).ok());  // already has cells
    VoxelVolume huge;
    CHECK_FALSE(voxel_volume_create(huge, {5000, 1, 1}).ok());
    // The default palette serves a volume without a document.
    CHECK(voxel_volume_palette(empty)[1] == voxel_default_palette()[1]);
}

TEST_CASE("voxel volume: edits keep their order, report the changes and agree with the grid kernel") {
    VoxelVolume v = own_volume(false);
    VoxelGrid reference = sample_grid({70, 40, 36});
    // A sphere and a box against the kernel's.
    std::vector<VoxelChange> changes;
    const int dug = voxel_volume_sphere(v, {35, 12, 18}, 7, 0, &changes).value();
    const auto kernel = voxel_sphere(reference, {35, 12, 18}, 7, 0);
    REQUIRE(kernel.ok());
    CHECK(std::size_t(dug) == kernel.value().size());
    CHECK(changes.size() == kernel.value().size());
    CHECK(std::memcmp(v.voxels.cdata(), reference.cells.data(), reference.cells.size()) == 0);
    for (const VoxelChange& c : changes) {
        CHECK(c.after == 0);
        CHECK(c.before != 0);
    }
    changes.clear();
    const int boxed = voxel_volume_box(v, {20, 30, 30}, {10, 25, 20}, 6, &changes).value();  // corners in any order
    const auto kernelBox = voxel_box(reference, {20, 30, 30}, {10, 25, 20}, 6);
    REQUIRE(kernelBox.ok());
    CHECK(std::size_t(boxed) == kernelBox.value().size());
    CHECK(std::memcmp(v.voxels.cdata(), reference.cells.data(), reference.cells.size()) == 0);
    // A sphere partly outside is clipped; too large a radius is an error that names the limit.
    CHECK(voxel_volume_sphere(v, {0, 0, 0}, 5, 8).ok());
    const auto tooBig = voxel_volume_sphere(v, {0, 0, 0}, 500, 8);
    REQUIRE_FALSE(tooBig.ok());
    CHECK(tooBig.error().message.find("127") != std::string::npos);
    // An undo list restores the cells.
    std::vector<VoxelChange> undo;
    const std::vector<std::uint8_t> before(v.voxels.cdata(), v.voxels.cdata() + v.voxels.size());
    REQUIRE(voxel_volume_sphere(v, {50, 20, 20}, 9, 4, &undo).ok());
    CHECK_FALSE(undo.empty());
    for (auto it = undo.rbegin(); it != undo.rend(); ++it) REQUIRE(voxel_volume_set(v, it->at, it->before).ok());
    CHECK(std::memcmp(v.voxels.cdata(), before.data(), before.size()) == 0);
    // Writes made straight into `voxels` are seen too.
    REQUIRE(voxel_volume_update(v, {true, 0}).error.empty());
    const std::vector<std::uint32_t> versionsBefore = versions(v);
    v.voxels.set(std::size_t(60) + 70u * (std::size_t(5) + 36u * 30u), 1);  // cell (60, 30, 5)
    voxel_volume_update(v, {true, 0});
    const std::set<int> got = bumped(versionsBefore, versions(v));
    CHECK(got.count(chunk_of(v, 1, 0, 0)) == 1);  // cell x = 60 is in chunk 1, y = 30 and z = 5 in chunk 0 ...
    CHECK(got.size() <= 2);
}

TEST_CASE("voxel volume: world coordinates follow the entity's transform and the pivot") {
    TempDir tmp("fa_voxel_volume");
    VoxelDoc doc = *make_voxel_doc({8, 8, 8});
    doc.voxelSize = 0.5f;
    doc.pivot = {4, 0, 4};
    for (int y = 0; y < 2; ++y)
        for (int z = 0; z < 8; ++z)
            for (int x = 0; x < 8; ++x) doc.grid(0, 0).set(x, y, z, 1);  // a floor 2 cells thick
    doc.palette[1] = VoxelColor{200, 60, 20, 255};
    VoxelVolume v;
    v.document = write_doc(tmp, "floor.voxel.json", doc);
    // The entity stands at (10, 1, -3), turned 90 degrees about y and scaled by 2: a cell is 1 world unit wide.
    const Mat4 world = Mat4::trs({10, 1, -3}, {0, 90, 0}, {2, 2, 2});
    REQUIRE(voxel_volume_update(v, {true, 0}).error.empty());  // loads the document: its voxelSize and pivot
    const VoxelSpace space = voxel_volume_space(v, world);
    REQUIRE(space.valid);
    CHECK(space.cellWorldSize == doctest::Approx(1.0f));
    // The pivot cell point (4, 0, 4) is the entity's origin.
    const Vec3 origin = voxel_cell_to_world(space, {4, 0, 4});
    CHECK(origin.x == doctest::Approx(10.0f));
    CHECK(origin.y == doctest::Approx(1.0f));
    CHECK(origin.z == doctest::Approx(-3.0f));
    const Vec3 back = voxel_world_to_cell(space, voxel_cell_to_world(space, {1.5f, 1.25f, 6.0f}));
    CHECK(back.x == doctest::Approx(1.5f));
    CHECK(back.y == doctest::Approx(1.25f));
    CHECK(back.z == doctest::Approx(6.0f));
    // The cell (1, 0, 6) has its centre at the world point of cell coordinates (1.5, 0.5, 6.5).
    const Vec3 centre = voxel_cell_to_world(space, {1.5f, 0.5f, 6.5f});
    CHECK(voxel_world_to_voxel(space, centre) == VoxelCoord{1, 0, 6});
    // A ray straight down onto it hits its top face.
    const VoxelVolumeHit hit = voxel_volume_raycast(v, space, {centre.x, centre.y + 20, centre.z}, {0, -1, 0}, 100);
    REQUIRE(hit.hit);
    CHECK(hit.cell == VoxelCoord{1, 1, 6});  // the top layer of the floor
    CHECK(hit.before == VoxelCoord{1, 2, 6});
    CHECK(hit.value == 1);
    CHECK(hit.normal.y == doctest::Approx(1.0f));
    CHECK(hit.point.y == doctest::Approx(3.0f));  // the top of the floor: the entity's y 1 plus 2 cells of 1 unit
    CHECK(hit.point.x == doctest::Approx(centre.x));
    CHECK(hit.distance == doctest::Approx(18.5f).epsilon(0.001));
    // A ray that stops short, one that misses and one going away.
    CHECK_FALSE(voxel_volume_raycast(v, space, {centre.x, centre.y + 20, centre.z}, {0, -1, 0}, 5).hit);
    CHECK_FALSE(voxel_volume_raycast(v, space, {centre.x + 500, centre.y + 20, centre.z}, {0, -1, 0}, 100).hit);
    CHECK_FALSE(voxel_volume_raycast(v, space, {centre.x, centre.y + 20, centre.z}, {0, 1, 0}, 100).hit);
    CHECK_FALSE(voxel_volume_raycast(v, space, {centre.x, centre.y + 20, centre.z}, {0, 0, 0}, 100).hit);
    CHECK(v.voxels.empty());  // nothing was copied by reading
    // A sphere of 1 world unit (1 cell here) dug at the centre of the hit cell (1, 1, 6).
    const Vec3 hitCentre = voxel_cell_to_world(space, {1.5f, 1.5f, 6.5f});
    const Result<int> dug = voxel_volume_sphere_world(v, space, hitCentre, 1.0f, 0);
    REQUIRE(dug.ok());
    CHECK(
        dug.value() ==
        6);  // the cell and its 4 floor neighbours (the cell above is air): (1,1,6) (1,0,6) (0,1,6) (2,1,6) (1,1,5) (1,1,7)
    CHECK_FALSE(voxel_volume_info(v).fromDocument);
    CHECK(voxel_volume_get(v, {1, 1, 6}) == 0);
    CHECK(voxel_volume_get(v, {1, 0, 6}) == 0);
    CHECK(voxel_volume_get(v, {0, 0, 6}) == 1);  // 2 cells away
    CHECK(voxel_volume_get(v, {3, 1, 6}) == 1);
    CHECK_FALSE(voxel_volume_raycast(v, space, {centre.x, centre.y + 20, centre.z}, {0, -1, 0}, 100)
                    .hit);  // a hole through the floor
    const Vec3 beside = voxel_cell_to_world(space, {4.5f, 0.5f, 6.5f});
    CHECK(voxel_volume_raycast(v, space, {beside.x, beside.y + 20, beside.z}, {0, -1, 0}, 100).hit);
    // A transform that cannot be inverted is refused, with the way out.
    const VoxelSpace flat = voxel_volume_space(v, Mat4::scale({0, 1, 1}));
    CHECK_FALSE(flat.valid);
    const auto refused = voxel_volume_sphere_world(v, flat, {0, 0, 0}, 1.0f, 0);
    REQUIRE_FALSE(refused.ok());
    CHECK(refused.error().hint.find("scale") != std::string::npos);
    CHECK_FALSE(voxel_volume_raycast(v, flat, {0, 10, 0}, {0, -1, 0}, 100).hit);
    CHECK_FALSE(voxel_volume_sphere_world(v, space, hitCentre, std::nanf(""), 0).ok());
    CHECK_FALSE(voxel_volume_sphere_world(v, space, hitCentre, 1.0e9f, 0).ok());
}

TEST_CASE("voxel volume: collision boxes cover the solid cells of each chunk and follow the edits") {
    VoxelVolume v = own_volume(false, true);
    voxel_volume_build_all(v);
    auto covered = [&](const VoxelVolume& vol) {
        std::vector<std::uint8_t> mark(vol.voxels.size(), 0);
        for (const VoxelChunkMesh& c : voxel_volume_chunks(vol)) {
            if (!c.boxes) continue;
            for (const VoxelBox& b : *c.boxes) {
                // A box stays inside its chunk.
                CHECK((b.min.x >> 5) == c.chunk.x);
                CHECK((b.max.x >> 5) == c.chunk.x);
                CHECK((b.min.y >> 5) == c.chunk.y);
                CHECK((b.max.y >> 5) == c.chunk.y);
                CHECK((b.min.z >> 5) == c.chunk.z);
                CHECK((b.max.z >> 5) == c.chunk.z);
                for (int y = b.min.y; y <= b.max.y; ++y)
                    for (int z = b.min.z; z <= b.max.z; ++z)
                        for (int x = b.min.x; x <= b.max.x; ++x)
                            ++mark[std::size_t(x) +
                                   std::size_t(vol.sizeX) * (std::size_t(z) + std::size_t(vol.sizeZ) * std::size_t(y))];
            }
        }
        return mark;
    };
    auto exact = [&](const VoxelVolume& vol) {
        const std::vector<std::uint8_t> mark = covered(vol);
        for (std::size_t i = 0; i < mark.size(); ++i)
            if ((mark[i] == 1) != (vol.voxels.cdata()[i] != 0) || mark[i] > 1) return false;
        return true;
    };
    CHECK(exact(v));
    REQUIRE(voxel_volume_sphere(v, {33, 8, 17}, 8, 0).ok());
    REQUIRE(voxel_volume_box(v, {50, 20, 3}, {52, 24, 6}, 2).ok());
    CHECK_FALSE(exact(v));  // not yet: the chunks are meshed at the next update
    voxel_volume_build_all(v);
    CHECK(exact(v));
    // Collision off drops the boxes (every chunk is built again).
    v.collision = false;
    voxel_volume_build_all(v);
    for (const VoxelChunkMesh& c : voxel_volume_chunks(v)) CHECK(c.boxes == nullptr);
    // A chunk with no solid cell has no mesh and no box.
    VoxelVolume sparse;
    REQUIRE(voxel_volume_create(sparse, {70, 40, 36}).ok());
    sparse.collision = true;
    REQUIRE(voxel_volume_set(sparse, {1, 1, 1}, 3).ok());
    voxel_volume_build_all(sparse);
    int withMesh = 0;
    for (const VoxelChunkMesh& c : voxel_volume_chunks(sparse)) {
        CHECK(c.version == 1);
        withMesh += c.mesh != nullptr;
        CHECK((c.mesh != nullptr) == (c.boxes != nullptr));
    }
    CHECK(withMesh == 1);
}

TEST_CASE("voxel volume: a copy of the component starts without runtime state, a move keeps it") {
    VoxelVolume v = own_volume(false);
    voxel_volume_build_all(v);
    const std::uint64_t id = voxel_volume_info(v).id;
    REQUIRE(id != 0);
    VoxelVolume copy = v;
    CHECK(voxel_volume_chunks(copy).empty());
    CHECK(voxel_volume_info(copy).id == 0);
    CHECK(copy.voxels.size() == v.voxels.size());
    voxel_volume_build_all(copy);
    CHECK(voxel_volume_info(copy).id != id);
    CHECK(all_hashes(copy) == all_hashes(v));
    VoxelVolume assigned;
    assigned = v;
    CHECK(voxel_volume_chunks(assigned).empty());
    VoxelVolume moved = std::move(v);
    CHECK(voxel_volume_info(moved).id == id);
    CHECK(voxel_volume_chunks(moved).size() == 12);
    // The world's pool relocates components by moving them: the meshes survive a growing pool.
    World w;
    Entity e = w.create("v", "v0");
    VoxelVolume& first = w.add<VoxelVolume>(e);
    first = own_volume(false);
    first.runtime = {};
    voxel_volume_build_all(w.get<VoxelVolume>(e) ? *w.get<VoxelVolume>(e) : first);
    const std::uint64_t poolId = voxel_volume_info(*w.get<VoxelVolume>(e)).id;
    for (int i = 0; i < 40; ++i) w.add<VoxelVolume>(w.create("v", "x" + std::to_string(i)));
    CHECK(voxel_volume_info(*w.get<VoxelVolume>(e)).id == poolId);
    CHECK(voxel_volume_chunks(*w.get<VoxelVolume>(e)).size() == 12);
}

TEST_CASE("voxel volume: the dug cells survive a scene save and load, and the state hash sees them") {
    TempDir tmp("fa_voxel_volume");
    const std::string docPath = write_doc(tmp, "a.voxel.json", sample_doc({40, 20, 40}));
    World w;
    const Json scene = Json::parse(
        R"({"format":"factoria.scene/1","entities":[{"id":"hill","components":{"VoxelVolume":{"document":)" +
        Json(docPath).dump() + "}}}]}");
    REQUIRE(load_scene(w, scene, "volume.scene.json").ok());
    VoxelVolume* vol = w.get<VoxelVolume>(w.find("hill"));
    REQUIRE(vol != nullptr);
    const Json untouched = save_scene(w);
    const StateHash hashBefore = world_state_hash(w);
    voxel_volume_update(*vol, {true, 0});
    CHECK(save_scene(w) == untouched);  // meshing does not change what is saved
    CHECK(world_state_hash(w).hash == hashBefore.hash);
    REQUIRE(voxel_volume_sphere(*vol, {20, 10, 20}, 5, 0).ok());
    // The state hash of the dug world differs, and equals the one of a world made of the same cells.
    const StateHash hashDug = world_state_hash(w);
    CHECK(hashDug.hash != hashBefore.hash);
    const Json saved = save_scene(w);
    CHECK(saved != untouched);
    World again;
    REQUIRE(load_scene(again, saved, "again.scene.json").ok());
    VoxelVolume* loaded = again.get<VoxelVolume>(again.find("hill"));
    REQUIRE(loaded != nullptr);
    REQUIRE(loaded->voxels.size() == vol->voxels.size());
    CHECK(std::memcmp(loaded->voxels.cdata(), vol->voxels.cdata(), vol->voxels.size()) == 0);
    CHECK(loaded->sizeX == 40);
    CHECK(world_state_hash(again).hash == hashDug.hash);
    CHECK(save_scene(again) == saved);
    // The loaded volume meshes the same chunks.
    voxel_volume_build_all(*vol);
    voxel_volume_build_all(*loaded);
    CHECK(all_hashes(*loaded) == all_hashes(*vol));
    // One more cell changes the hash.
    REQUIRE(voxel_volume_set(*loaded, {1, 18, 1}, 5).value() == 1);
    CHECK(world_state_hash(again).hash != hashDug.hash);
}

TEST_CASE("voxel volume: the checks of a volume's fields name the pointer and the way out") {
    ensure_builtin_components();
    auto find = [](const std::vector<WorldProblem>& ps, const std::string& pointer) -> const WorldProblem* {
        for (const WorldProblem& p : ps)
            if (p.pointer == pointer) return &p;
        return nullptr;
    };
    {
        VoxelVolume v;
        CHECK(voxel_volume_problems(v).empty());
        v = own_volume(false);
        CHECK(voxel_volume_problems(v).empty());
    }
    {
        VoxelVolume v;
        v.sizeX = 4;
        v.sizeY = 4;
        v.sizeZ = 4;
        v.voxels.resize(63);
        const auto ps = voxel_volume_problems(v);
        REQUIRE(ps.size() == 1);
        CHECK(ps[0].error);
        CHECK(ps[0].pointer == "/voxels");
        CHECK(ps[0].message.find("63") != std::string::npos);
        CHECK(ps[0].message.find("64") != std::string::npos);
        CHECK_FALSE(ps[0].hint.empty());
    }
    {
        VoxelVolume v;
        v.voxels.resize(10);  // sizes left at 0
        const auto ps = voxel_volume_problems(v);
        const auto* p = find(ps, "/voxels");
        REQUIRE(p != nullptr);
        CHECK(p->hint.find("0") != std::string::npos);
    }
    {
        VoxelVolume v;
        v.sizeX = 1024;
        v.sizeY = 1024;
        v.sizeZ = 1024;
        const auto ps = voxel_volume_problems(v);
        const auto* p = find(ps, "/sizeX");
        REQUIRE(p != nullptr);
        CHECK(p->message.find("16777216") != std::string::npos);
        CHECK(p->hint.find("split") != std::string::npos);
    }
    {
        VoxelVolume v;
        v.lodDistances.assign(std::vector<float>{10, 20, 30, 40, 50}.data(), 5);
        CHECK(find(voxel_volume_problems(v), "/lodDistances") != nullptr);
        const std::vector<float> down = {40, 20};
        v.lodDistances.assign(down.data(), down.size());
        const auto ps = voxel_volume_problems(v);
        const auto* p = find(ps, "/lodDistances/1");
        REQUIRE(p != nullptr);
        CHECK(p->message.find("not above") != std::string::npos);
        const std::vector<float> zero = {0, 20};
        v.lodDistances.assign(zero.data(), zero.size());
        CHECK(find(voxel_volume_problems(v), "/lodDistances/0") != nullptr);
        const std::vector<float> nan = {std::nanf(""), 20};
        v.lodDistances.assign(nan.data(), nan.size());
        CHECK(find(voxel_volume_problems(v), "/lodDistances/0") != nullptr);
        const std::vector<float> fine = {40, 120, 300, 700};
        v.lodDistances.assign(fine.data(), fine.size());
        CHECK(voxel_volume_problems(v).empty());
    }
    // The scene loader reports them as errors with the full pointer.
    World w;
    const LoadReport report = load_scene(w, Json::parse(R"({"format":"factoria.scene/1","entities":[
      {"id":"v","components":{"VoxelVolume":{"sizeX":2,"sizeY":2,"sizeZ":2,"voxels":[1,2,3]}}}]})"),
                                         "bad.scene.json");
    CHECK_FALSE(report.ok());
    bool named = false;
    for (const auto& m : report.messages)
        named = named || m.to_string().find("/VoxelVolume/voxels") != std::string::npos;
    INFO(report.summary());
    CHECK(named);
}

TEST_CASE("voxel volume: the default palette is the same everywhere and has no repeated colour") {
    const VoxelPalette& p = voxel_default_palette();
    CHECK(p[0] == VoxelColor{0, 0, 0, 255});
    std::set<std::uint32_t> seen;
    for (std::size_t i = 1; i < 256; ++i) {
        CHECK(p[i].a == 255);
        seen.insert(std::uint32_t(p[i].r) << 16 | std::uint32_t(p[i].g) << 8 | p[i].b);
    }
    CHECK(seen.size() == 255);
    CHECK(p[1] == VoxelColor{0, 0, 0, 255});
    CHECK(p[15] == VoxelColor{255, 255, 255, 255});
    CHECK(p[16] == VoxelColor{255, 0, 0, 255});  // the first hue at full saturation and value
}

TEST_CASE("voxel volume: a driven volume is built by the passive users again once nobody updates it") {
    VoxelVolume v = own_volume(false);
    auto toggle = [&](VoxelCoord c) {
        const std::uint8_t now = voxel_volume_get(v, c);
        REQUIRE(voxel_volume_set(v, c, now == 0 ? 3 : 0).value() == 1);
    };
    CHECK(voxel_volume_ensure_built(v));                                // nobody drives it: meshed at once
    const VoxelUpdateResult first = voxel_volume_update(v, {true, 0});  // the simulation takes over
    CHECK_FALSE(first.changed);
    toggle({5, 5, 5});
    const std::vector<std::uint32_t> before = versions(v);
    for (std::uint32_t i = 0; i < kVoxelDrivenGraceReads; ++i)
        CHECK_FALSE(voxel_volume_ensure_built(v));  // the owner's frames
    CHECK(versions(v) == before);
    CHECK(voxel_volume_ensure_built(v));  // the owner stopped: the passive user builds the edit
    CHECK(versions(v) != before);
    // an update from the owner gives the volume back to it
    toggle({6, 6, 6});
    voxel_volume_update(v, {true, 0});
    const std::vector<std::uint32_t> after = versions(v);
    toggle({7, 7, 7});
    CHECK_FALSE(voxel_volume_ensure_built(v));
    CHECK(versions(v) == after);
}

TEST_CASE("voxel volume: the cell view reads the cells the chunks were made for") {
    VoxelVolume v = own_volume(false);
    CHECK(voxel_volume_cells(v).cells == nullptr);  // before the first update
    voxel_volume_build_all(v);
    const VoxelCellView view = voxel_volume_cells(v);
    REQUIRE(view.cells != nullptr);
    CHECK(view.size == VoxelCoord{70, 40, 36});
    for (const VoxelCoord c :
         {VoxelCoord{0, 0, 0}, VoxelCoord{10, 3, 20}, VoxelCoord{69, 39, 35}, VoxelCoord{33, 20, 7}})
        CHECK(view.solid(c.x, c.y, c.z) == (voxel_volume_get(v, c) != 0));
    CHECK_FALSE(view.solid(-1, 0, 0));
    CHECK_FALSE(view.solid(70, 0, 0));
    CHECK_FALSE(view.solid(0, 40, 0));
    CHECK_FALSE(view.solid(0, 0, 36));
}

TEST_CASE("voxel volume: a sphere centred near the end of the int range changes nothing and does not overflow") {
    VoxelVolume v = own_volume(false);
    const int big = std::numeric_limits<int>::max();
    for (const VoxelCoord c :
         {VoxelCoord{big, big, big}, VoxelCoord{-big - 1, 0, 0}, VoxelCoord{0, big - 3, 0}, VoxelCoord{0, 0, -big}}) {
        const Result<int> r = voxel_volume_sphere(v, c, 100, 0);
        REQUIRE(r.ok());
        CHECK(r.value() == 0);
    }
    // A centre just outside still reaches in by its radius.
    const Result<int> edge = voxel_volume_sphere(v, {-1, 5, 5}, 2, 0);
    REQUIRE(edge.ok());
    CHECK(edge.value() > 0);
}

TEST_CASE("voxel volume: a world radius over 127 cells is refused by the range check, not by the rounded cell count") {
    VoxelVolume v = own_volume(false);
    const VoxelSpace space = voxel_volume_space(v, Mat4::identity());
    const float oneCell = space.cellWorldSize;
    const auto half = voxel_volume_sphere_world(v, space, {1, 1, 1}, 127.5f * oneCell, 0);
    REQUIRE_FALSE(half.ok());
    CHECK(half.error().message.find("it must be 0..127") != std::string::npos);
    CHECK(half.error().message.find("128 cells") == std::string::npos);
    CHECK(voxel_volume_sphere_world(v, space, {1, 1, 1}, 127.0f * oneCell, 0).ok());
}

TEST_CASE("voxel volume: a side outside 0..1024 is a problem with its own pointer") {
    VoxelVolume v;
    v.sizeX = 2000;
    v.sizeY = -3;
    const auto ps = voxel_volume_problems(v);
    std::set<std::string> pointers;
    for (const WorldProblem& p : ps) pointers.insert(p.pointer);
    CHECK(pointers.count("/sizeX") == 1);
    CHECK(pointers.count("/sizeY") == 1);
    CHECK(pointers.count("/sizeZ") == 0);
}

TEST_CASE("voxel volume: after a load and ONE update of the simulation, the passive users still get the chunks built") {
    VoxelVolume v = own_volume(false);
    // The engine's fixed step calls voxel_volume_update with the default options: it only STARTS the jobs of a new volume.
    const VoxelUpdateResult first = voxel_volume_update(v);
    CHECK(first.submitted > 0);
    CHECK(first.adopted == 0);
    for (const VoxelChunkMesh& c : voxel_volume_chunks(v)) CHECK(c.version == 0);
    // The frame drawn before the second step (or the only one, a capture) builds it, although the volume is driven.
    CHECK(voxel_volume_ensure_built(v));
    int built = 0;
    for (const VoxelChunkMesh& c : voxel_volume_chunks(v)) built += c.version > 0 ? 1 : 0;
    CHECK(built > 0);
    // From then on the owner is left alone again: an edit waits for its next update.
    const std::vector<std::uint32_t> before = versions(v);
    REQUIRE(voxel_volume_set(v, {5, 5, 5}, 0).value() == 1);
    CHECK_FALSE(voxel_volume_ensure_built(v));
    CHECK(versions(v) == before);
    voxel_volume_update(v);
    voxel_volume_update(v);
    CHECK(versions(v) != before);
}
