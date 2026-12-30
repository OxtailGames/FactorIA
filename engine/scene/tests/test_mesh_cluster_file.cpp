// M129.2: the .fclu file. What comes out of a page is what the builder made, a page holds whole groups and decodes
// alone, the roots are in the resident pages, and a damaged file is refused with a message.

#include <doctest.h>

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <map>
#include <set>

#include "fa/core/hash.h"
#include "fa/core/jobs.h"
#include "fa/scene/mesh_cluster_file.h"
#include "mesh_cluster_shapes.h"

using namespace fa;
using namespace fa::clusters;
using namespace fa::cluster_shapes;

namespace {

Built built_of(const Source& s) {
    auto r = build(s);
    if (!r.ok()) FAIL(r.error().message);
    return std::move(*r);
}

std::vector<std::uint8_t> file_of(const Built& b) {
    Key key{};
    key[0] = 7;
    auto r = write_cluster_file(b, key);
    if (!r.ok()) FAIL(r.error().message);
    return std::move(*r);
}

Result<FileInfo> info_of(const std::vector<std::uint8_t>& file) {
    return read_cluster_info(ktx2_memory_reader(file.data(), file.size()), file.size(), "test.fclu");
}

// Reads the whole file: the tables, every page and every cluster.
Result<void> read_all(const std::vector<std::uint8_t>& file) {
    const Reader read = ktx2_memory_reader(file.data(), file.size());
    auto info = read_cluster_info(read, file.size(), "test.fclu");
    if (!info) return info.error();
    std::vector<std::vector<std::uint8_t>> pages;
    for (std::uint32_t p = 0; p < info->pages.size(); ++p) {
        auto page = read_cluster_page(read, *info, p, "test.fclu");
        if (!page) return page.error();
        pages.push_back(std::move(*page));
    }
    for (std::uint32_t c = 0; c < info->clusters.size(); ++c) {
        auto decoded = decode_cluster(*info, pages[info->slots[c].page], c);
        if (!decoded) return decoded.error();
    }
    return {};
}

// The triangle codec keeps the order of the triangles and their winding, but may start each at another of its corners.
bool same_triangles(const std::vector<std::uint8_t>& got, const std::uint8_t* want) {
    for (std::size_t t = 0; t < got.size(); t += 3) {
        bool found = false;
        for (std::size_t r = 0; r < 3; ++r)
            found = found || (got[t] == want[t + r] && got[t + 1] == want[t + (r + 1) % 3] &&
                              got[t + 2] == want[t + (r + 2) % 3]);
        if (!found) return false;
    }
    return true;
}

void check_round_trip(const Built& b) {
    const std::vector<std::uint8_t> file = file_of(b);
    const Reader read = ktx2_memory_reader(file.data(), file.size());
    auto info = read_cluster_info(read, file.size(), "test.fclu");
    REQUIRE_MESSAGE(info.ok(), (info.ok() ? std::string() : info.error().message));
    REQUIRE(info->clusters.size() == b.clusters.size());
    REQUIRE(info->groups.size() == b.groups.size());
    CHECK(info->levels == b.levels);
    CHECK(info->sourceTriangles == b.sourceTriangles);
    CHECK(info->coarsestTriangles == b.coarsestTriangles);
    CHECK(info->key[0] == 7);
    REQUIRE(info->parts.size() == b.parts.size());
    CHECK(info->parts.back().name == b.parts.back().name);
    // The tables of the file choose the same cuts as what was built.
    const float away = length(b.boundsMax - b.boundsMin);
    for (const float pixels : {0.5f, 4.0f, 32.0f}) {
        const View view{b.boundsMax + Vec3{away, 0.0f, 0.0f}, 1000.0f, 0.1f};
        const auto cut = choose_clusters(info->clusters, info->groups, view, pixels);
        CHECK_FALSE(cut.empty());
        CHECK(cut == choose_clusters(b.clusters, b.groups, view, pixels));
    }

    std::vector<std::vector<std::uint8_t>> pages;
    for (std::uint32_t p = 0; p < info->pages.size(); ++p) {
        auto page = read_cluster_page(read, *info, p, "test.fclu");
        REQUIRE(page.ok());
        CHECK(page->size() <= kPageBytes);
        pages.push_back(std::move(*page));
    }
    for (std::uint32_t id = 0; id < info->clusters.size(); ++id) {
        const Cluster& c = b.clusters[id];
        CHECK(info->clusters[id].wind == c.wind);
        auto packed = unpack_cluster(*info, pages[info->slots[id].page], id);
        REQUIRE(packed.ok());
        REQUIRE(packed->vertices.size() == c.vertexCount);
        REQUIRE(packed->triangles.size() == std::size_t(c.triangleCount) * 3);
        CHECK(same_triangles(packed->triangles, b.triangles.data() + std::size_t(c.firstTriangle) * 3));
        std::int64_t wide = 0;  // the cluster's span of texture coordinates, in grid steps
        for (std::size_t i = 0; i < c.vertexCount; ++i)
            for (std::size_t j = 0; j < c.vertexCount; ++j)
                for (std::size_t k = 0; k < 2; ++k)
                    wide = std::max(wide, std::int64_t(b.vertices[b.vertex_of(c, i)].uv0[k]) -
                                              b.vertices[b.vertex_of(c, j)].uv0[k]);
        const std::int64_t uvError = wide <= 65535 ? 0 : wide / 65535 + 1;
        for (std::size_t i = 0; i < c.vertexCount; ++i) {
            const Vertex& want = b.vertices[b.vertex_of(c, i)];
            const Vertex& got = packed->vertices[i];
            REQUIRE(got.position == want.position);  // borders match bit for bit
            REQUIRE(got.normal == want.normal);
            REQUIRE(got.tangent == want.tangent);
            REQUIRE(got.color == want.color);
            REQUIRE(got.color1 == want.color1);  // the wind moves a border vertex the same from both sides
            REQUIRE(got.joints == want.joints);  // and so do the joints
            REQUIRE(got.weights == want.weights);
            // A cluster's bound in a pose is made of its joints: none may be missing from its list.
            if ((b.attributes & kHasSkin) == 0) continue;
            const ClusterBones& bones = info->bones[id];
            if (bones.count == kWholeMeshBound) continue;
            const auto listed = [&](std::uint16_t joint) {
                return std::find(bones.bones.begin(), bones.bones.begin() + bones.count, joint) !=
                       bones.bones.begin() + bones.count;
            };
            bool moved = false;
            for (std::size_t k = 0; k < 4; ++k)
                if (want.weights[k] != 0) {
                    moved = true;
                    REQUIRE(listed(want.joints[k]));
                }
            if (!moved) REQUIRE(listed(kNoJoint));
            for (std::size_t k = 0; k < 2; ++k) {
                REQUIRE(std::abs(std::int64_t(got.uv0[k]) - want.uv0[k]) <= uvError);
                if (uvError == 0) REQUIRE(got.uv1[k] == want.uv1[k]);
            }
        }
    }

    // A page holds whole groups: what one group replaces is in one page.
    std::map<std::int32_t, std::set<std::uint32_t>> pagesOfGroup;
    for (std::size_t id = 0; id < info->clusters.size(); ++id)
        if (info->clusters[id].parent >= 0) pagesOfGroup[info->clusters[id].parent].insert(info->slots[id].page);
    for (const auto& [group, set] : pagesOfGroup) CHECK(set.size() == 1);
    // Every root is in a resident page, and the first page holds the coarsest.
    for (std::size_t id = 0; id < info->clusters.size(); ++id)
        if (info->clusters[id].parent < 0) CHECK(info->slots[id].page < info->residentPages);
    // The links name the pages of the parents and the children.
    for (std::size_t id = 0; id < info->clusters.size(); ++id) {
        const Cluster& c = info->clusters[id];
        const std::uint32_t p = info->slots[id].page;
        for (std::size_t other = 0; other < info->clusters.size(); ++other) {
            const std::uint32_t q = info->slots[other].page;
            if (q == p) continue;
            const std::vector<std::uint32_t>* list = nullptr;
            if (c.parent >= 0 && info->clusters[other].group == c.parent) list = &info->pages[p].parents;
            if (c.group >= 0 && info->clusters[other].parent == c.group) list = &info->pages[p].children;
            if (list) REQUIRE(std::find(list->begin(), list->end(), q) != list->end());
        }
    }
}

}  // namespace

TEST_CASE("mesh cluster file: a long material name is cut between two characters") {
    Source s = torus(16, 8);
    if (s.parts.empty()) {
        SourcePart all;
        all.indexCount = std::uint32_t(s.indices.size());
        s.parts.push_back(all);
    }
    // Byte 255 falls inside the two bytes of an "e" with an acute accent.
    s.parts[0].name = std::string(254, 'a') + "\xC3\xA9" + "tail";
    auto built = build(s, {});
    REQUIRE(built.ok());
    const std::vector<std::uint8_t> file = file_of(*built);
    auto info = read_cluster_info(ktx2_memory_reader(file.data(), file.size()), file.size(), "test.fclu");
    REQUIRE(info.ok());
    CHECK(info->parts[0].name == std::string(254, 'a'));
}

TEST_CASE("mesh cluster file: what a page decodes to is what the builder made") {
    check_round_trip(built_of(torus(150, 60)));
    check_round_trip(built_of(sheet(60)));
}

TEST_CASE("mesh cluster file: the wind weights go through the pages") {
    Source s = sheet(60);
    for (const Vec3& p : s.positions) s.colors1.push_back(windy_weights(p));
    const Built b = built_of(s);
    CHECK((b.attributes & kHasColors1) != 0);
    check_round_trip(b);
}

TEST_CASE("mesh cluster file: the joints and weights of a skin go through the pages") {
    const Built two = built_of(arm(120, 48));
    check_round_trip(two);
    auto info = info_of(file_of(two));
    REQUIRE(info.ok());
    CHECK(info->joints == 2);
    CHECK(info->bones.size() == two.clusters.size());

    // Forty joints in rows along a sheet, and a strip that none of them moves: a cluster of the coarse levels follows more
    // than a list holds.
    Source many = sheet(90);
    many.jointCount = 40;
    for (const Vec3& p : many.positions) {
        const auto joint = std::uint16_t(std::min(39.0f, std::floor(p.z * 4.4f)));
        many.joints.push_back({joint, 0, 0, 0});
        many.weights.push_back({p.x < 0.5f ? std::uint16_t(0) : std::uint16_t(65535), 0, 0, 0});
    }
    const Built b = built_of(many);
    check_round_trip(b);
    info = info_of(file_of(b));
    REQUIRE(info.ok());
    std::size_t listed = 0, whole = 0, rest = 0;
    for (const ClusterBones& bones : info->bones) {
        if (bones.count == kWholeMeshBound) {
            ++whole;
            continue;
        }
        ++listed;
        if (std::find(bones.bones.begin(), bones.bones.begin() + bones.count, kNoJoint) !=
            bones.bones.begin() + bones.count)
            ++rest;
    }
    CHECK(listed > 0);
    CHECK(whole > 0);
    CHECK(rest > 0);

    // A list that names a joint past the skin's is refused.
    Built wrong = two;
    wrong.joints = 1;
    const auto refused = info_of(file_of(wrong));
    REQUIRE_FALSE(refused.ok());
    CHECK(refused.error().message.find("joints of cluster") != std::string::npos);
    wrong.joints = 0;
    CHECK_FALSE(info_of(file_of(wrong)).ok());
}

TEST_CASE("mesh cluster file: a mesh of many pages keeps its groups whole") {
    const Built b = built_of(terrain(230, 0.4f));
    check_round_trip(b);
    auto info = info_of(file_of(b));
    REQUIRE(info.ok());
    CHECK(info->pages.size() > 4);
    CHECK(info->residentPages == 1);
    // At most 16 bytes per source triangle with every level, on a mesh this dense.
    CHECK(info->fileBytes <= info->sourceTriangles * 16);
}

TEST_CASE("mesh cluster file: positions, normals, tangents and texture coordinates stay within their stated error") {
    Source s = torus(96, 40);
    for (const Vec2& uv : s.uv0) {
        const float a = uv.x / 6.0f * kTurn;
        s.tangents.push_back({-det::sin(a), 0, det::cos(a), 1});
    }
    for (Vec2& uv : s.uv1) uv = {uv.x * 900.0f - 300.0f, uv.y};  // clusters that span more than the 16-bit range
    const Built b = built_of(s);
    const std::vector<std::uint8_t> file = file_of(b);
    const Reader read = ktx2_memory_reader(file.data(), file.size());
    auto info = read_cluster_info(read, file.size(), "test.fclu");
    REQUIRE(info.ok());
    // 2.7 m across: the grid's step is the smallest power of two with at most 65535 steps over it.
    CHECK(info->grid.step <= 2.7f * 2.0f / 65535.0f);
    float worstPosition = 0, worstNormal = 0, worstTangent = 0, worstUv = 0, worstWide = 0;
    int checked = 0;
    for (std::uint32_t id = 0; id < info->clusters.size() && checked < 30; ++id) {
        if (info->clusters[id].group >= 0) continue;  // the source's own vertices are in the finest clusters
        ++checked;
        auto page = read_cluster_page(read, *info, info->slots[id].page, "test.fclu");
        REQUIRE(page.ok());
        auto d = decode_cluster(*info, *page, id);
        REQUIRE(d.ok());
        REQUIRE(d->tangents.size() == d->positions.size());
        for (std::size_t i = 0; i < d->positions.size(); ++i) {
            // The source vertex it came from: the same place, and among the seam's copies the same coordinates.
            std::size_t from = 0;
            float best = 1e30f;
            for (std::size_t v = 0; v < s.positions.size(); ++v) {
                const Vec2 off{s.uv0[v].x - d->uv0[i].x, s.uv0[v].y - d->uv0[i].y};
                const float score = length_sq(s.positions[v] - d->positions[i]) * 1e4f + off.x * off.x + off.y * off.y;
                if (score < best) best = score, from = v;
            }
            worstPosition = std::max(worstPosition, distance(s.positions[from], d->positions[i]));
            worstNormal = std::max(worstNormal, distance(s.normals[from], d->normals[i]));
            const Vec4 t = d->tangents[i];
            const Vec4 w = s.tangents[from];
            CHECK(t.w == w.w);
            CHECK(std::fabs(dot(Vec3{t.x, t.y, t.z}, d->normals[i])) < 0.001f);
            worstTangent = std::max(worstTangent, distance(Vec3{t.x, t.y, t.z}, Vec3{w.x, w.y, w.z}));
            worstUv =
                std::max({worstUv, std::fabs(s.uv0[from].x - d->uv0[i].x), std::fabs(s.uv0[from].y - d->uv0[i].y)});
            worstWide = std::max(worstWide, std::fabs(s.uv1[from].x - d->uv1[i].x));
        }
    }
    CHECK(checked == 30);
    CHECK(worstPosition <= info->grid.step * 0.87f);  // half a step along each axis
    CHECK(worstNormal <= 0.001f);
    CHECK(worstTangent <= 0.003f);
    CHECK(worstUv <= info->grid.uvStep);
    // uv1 spans 900 units here: a cluster of it spans some 150, more than 65535 steps of 2^-16.
    CHECK(worstWide > info->grid.uvStep);
    CHECK(worstWide <= 900.0f / 65535.0f);
}

TEST_CASE("mesh cluster file: the same mesh gives the same file on any number of threads") {
    const Source s = torus(100, 40);
    if (jobs::running()) jobs::stop();
    REQUIRE(jobs::start(jobs::Settings::inline_jobs()).ok());
    const std::vector<std::uint8_t> alone = file_of(built_of(s));
    jobs::stop();
    REQUIRE(jobs::start(jobs::Settings::threads(8)).ok());
    const std::vector<std::uint8_t> eight = file_of(built_of(s));
    jobs::stop();
    CHECK(alone == eight);
    CHECK(sha256_hex(alone.data(), alone.size()).substr(0, 16) == "fced7b30bc4c664f");
}

TEST_CASE("mesh cluster file: damaged files are refused with a message") {
    const std::vector<std::uint8_t> file = file_of(built_of(terrain(90, 0.4f)));
    REQUIRE(read_all(file).ok());
    SUBCASE("cut short anywhere") {
        for (std::size_t size = 0; size < file.size(); size += 1 + size / 3) {
            const auto r = read_all({file.begin(), file.begin() + std::ptrdiff_t(size)});
            REQUIRE_FALSE(r.ok());
            CHECK(r.error().message.find("test.fclu") != std::string::npos);
        }
        CHECK_FALSE(read_all({file.begin(), file.end() - 1}).ok());
    }
    SUBCASE("longer than its directory says") {
        std::vector<std::uint8_t> longer = file;
        longer.push_back(0);
        CHECK_FALSE(read_all(longer).ok());
    }
    SUBCASE("one bit flipped") {
        auto info = info_of(file);
        REQUIRE(info.ok());
        int refused = 0, tried = 0;
        // Every part of the header and tables, and places all over the pages' data.
        for (std::size_t at = 0; at < file.size(); at += at < info->pagesOffset ? 7 : 911) {
            std::vector<std::uint8_t> flipped = file;
            flipped[at] ^= std::uint8_t(1u << (at % 8));
            // The padding after the tables and after each page's data is not read.
            std::uint64_t tablesEnd = 0;
            std::memcpy(&tablesEnd, file.data() + 8, 4);
            const bool used = at < tablesEnd ||
                              (at >= info->pagesOffset && (at - info->pagesOffset) % kPageBytes <
                                                              info->pages[(at - info->pagesOffset) / kPageBytes].bytes);
            const auto r = read_all(flipped);
            if (used) {
                ++tried;
                if (!r.ok()) ++refused;
            }
        }
        CHECK(tried > 100);
        CHECK(refused == tried);
    }
    SUBCASE("another kind of file") {
        std::vector<std::uint8_t> other(4096, 0x41);
        const auto r = read_all(other);
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find("not a mesh cluster file") != std::string::npos);
    }
}

// By hand: FA_CLUSTER_MEASURE=<thousands of triangles> prints the file's size and the time a page takes to decode.
TEST_CASE("mesh cluster file: measure") {
    const char* wanted = std::getenv("FA_CLUSTER_MEASURE");
    if (!wanted) return;
    const int side = int(std::sqrt(double(std::atoi(wanted)) * 500.0));
    for (const bool noisy : {false, true}) {
        const Source s = noisy ? terrain(side, 0.4f) : sphere(side, side);
        if (jobs::running()) jobs::stop();
        REQUIRE(jobs::start(jobs::Settings::automatic()).ok());
        const Built b = built_of(s);
        auto start = std::chrono::steady_clock::now();
        const std::vector<std::uint8_t> file = file_of(b);
        const double write = std::chrono::duration<double>(std::chrono::steady_clock::now() - start).count();
        jobs::stop();
        const Reader read = ktx2_memory_reader(file.data(), file.size());
        auto info = read_cluster_info(read, file.size(), "test.fclu");
        REQUIRE(info.ok());
        std::vector<double> times;
        std::vector<std::vector<std::uint32_t>> inPage(info->pages.size());
        for (std::uint32_t c = 0; c < info->clusters.size(); ++c) inPage[info->slots[c].page].push_back(c);
        for (std::uint32_t p = 0; p < info->pages.size(); ++p) {
            auto page = read_cluster_page(read, *info, p, "test.fclu");
            REQUIRE(page.ok());
            std::size_t vertices = 0;
            start = std::chrono::steady_clock::now();
            for (const std::uint32_t c : inPage[p]) vertices += unpack_cluster(*info, *page, c)->vertices.size();
            times.push_back(std::chrono::duration<double>(std::chrono::steady_clock::now() - start).count() * 1000.0);
            CHECK(vertices > 0);
        }
        std::sort(times.begin(), times.end());
        std::printf("%s: %llu triangles, %zu bytes (%.2f per triangle), %zu pages (%u resident), written in %.2f s, "
                    "page decode median %.3f ms, worst %.3f ms\n",
                    noisy ? "terrain" : "sphere", static_cast<unsigned long long>(b.sourceTriangles), file.size(),
                    double(file.size()) / double(b.sourceTriangles), info->pages.size(), info->residentPages, write,
                    times[times.size() / 2], times.back());
    }
}
