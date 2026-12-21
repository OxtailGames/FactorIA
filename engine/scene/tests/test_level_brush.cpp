// The brush kernel of level documents (M113.1a): the closed solid of each kind, the slots of its faces, the fold of add and subtract
// brushes and the world UVs. Geometry is compared by volume and counts with tolerances, never by exact float bits.
#include <doctest.h>

#include <algorithm>
#include <array>
#include <chrono>
#include <cmath>
#include <map>
#include <string>
#include <vector>

#include "fa/scene/level_brush.h"
#include "fa/scene/model_modifiers.h"

using namespace fa;

namespace {

LevelDoc doc_with_slots(std::initializer_list<const char*> extra = {}) {
    LevelDoc d = make_level_doc();
    for (const char* n : extra) {
        LevelMaterial m;
        m.name = n;
        d.materials.insert(d.materials.end() - 1, m);  // the order is the slot index; "default" stays last
    }
    return d;
}

LevelBrush make_brush(LevelBrushKind kind, Vec3 pos, Vec3 size, LevelBrushMode mode = LevelBrushMode::Add) {
    static int counter = 0;
    LevelBrush b;
    b.id = "t" + std::to_string(++counter);
    b.kind = kind;
    b.mode = mode;
    b.position = pos;
    b.size = size;
    return b;
}

ModelMesh mesh_of(const LevelDoc& d, std::size_t i) {
    auto r = brush_mesh(d, i);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    return std::move(*r);
}

void check_solid(const ModelMesh& m, double volume, double tolerance = 1e-3) {
    const ModelMeshStats s = model_mesh_stats(m);
    CHECK(s.closed());
    CHECK(s.degenerateTriangles == 0);
    CHECK(s.volume == doctest::Approx(volume).epsilon(tolerance));
    CHECK(m.triParts.size() == m.triangle_count());
    CHECK(m.normals.size() == m.positions.size());
}

Vec3 tri_normal(const ModelMesh& m, std::size_t t) {
    const Vec3 a = m.positions[m.indices[t * 3]], b = m.positions[m.indices[t * 3 + 1]],
               c = m.positions[m.indices[t * 3 + 2]];
    return normalize(cross(b - a, c - a));
}

std::size_t count_part(const ModelMesh& m, std::uint32_t part) {
    std::size_t n = 0;
    for (std::uint32_t p : m.triParts) n += p == part ? 1 : 0;
    return n;
}

}  // namespace

TEST_CASE("level brush: every kind is a closed solid of the expected volume") {
    const float pi = 3.14159265f;
    LevelDoc d = make_level_doc();
    d.brushes.push_back(make_brush(LevelBrushKind::Box, {1, 2, 3}, {2, 3, 4}));
    d.brushes.push_back(make_brush(LevelBrushKind::Wedge, {0, 0, 0}, {2, 3, 4}));
    LevelBrush cyl = make_brush(LevelBrushKind::Cylinder, {0, 0, 0}, {4, 2, 2});
    cyl.sides = 16;
    d.brushes.push_back(cyl);
    LevelBrush st = make_brush(LevelBrushKind::Stairs, {0, 0, 0}, {2, 4, 4});
    st.steps = 4;
    d.brushes.push_back(st);
    LevelBrush arch = make_brush(LevelBrushKind::Arch, {0, 0, 0}, {4, 4, 1});
    arch.segments = 12;
    arch.openingWidth = 1;
    arch.openingHeight = 2;
    d.brushes.push_back(arch);
    LevelBrush poly = make_brush(LevelBrushKind::Polygon, {0, 0, 0}, {0, 2, 0});
    poly.points = {{0, 0}, {0, 3}, {1, 3}, {1, 1}, {4, 1}, {4, 0}};
    d.brushes.push_back(poly);
    for (const LevelIssue& i : level_doc_issues(d)) MESSAGE(i.pointer, ": ", i.message);
    REQUIRE(level_doc_issues(d).empty());

    check_solid(mesh_of(d, 0), 24);
    check_solid(mesh_of(d, 1), 12);
    check_solid(mesh_of(d, 2), 16 * 0.5 * 2.0 * 1.0 * std::sin(2 * pi / 16) * 2.0);
    check_solid(mesh_of(d, 3), 2.0 * 1.0 * (1 + 2 + 3 + 4));
    const double hole = 1.0 * 1.5 + 6 * 0.25 * std::sin(pi / 12);
    check_solid(mesh_of(d, 4), 16.0 - hole);
    check_solid(mesh_of(d, 5), 12);
}

TEST_CASE("level brush: the box is placed, rotated and flipped by its frame") {
    LevelBrush b = make_brush(LevelBrushKind::Box, {10, 0, 0}, {2, 2, 2});
    b.rotation = {0, 90, 0};
    b.flip = {true, false, false};
    LevelDoc d = make_level_doc();
    d.brushes.push_back(b);
    const ModelMesh m = mesh_of(d, 0);
    check_solid(m, 8);
    Vec3 lo, hi;
    m.bounds(lo, hi);
    CHECK(lo.x == doctest::Approx(9).epsilon(1e-4));
    CHECK(hi.x == doctest::Approx(11).epsilon(1e-4));
}

TEST_CASE("level brush: corner offsets bend a face and keep the solid closed") {
    LevelBrush b = make_brush(LevelBrushKind::Box, {0, 0, 0}, {2, 2, 2});
    b.corners[std::size_t(level_corner_index("+x+y+z"))] = {0, 1, 0};
    LevelDoc d = make_level_doc();
    d.brushes.push_back(b);
    const ModelMesh m = mesh_of(d, 0);
    const ModelMeshStats s = model_mesh_stats(m);
    CHECK(s.closed());
    CHECK(s.volume > 8.0);
}

TEST_CASE("level brush: faces carry the slot of their key, faceMaterials over the brush material") {
    LevelDoc d = doc_with_slots({"red", "blue"});  // red = 0, blue = 1, default = 2
    LevelBrush b = make_brush(LevelBrushKind::Box, {0, 0, 0}, {2, 2, 2});
    b.material = "blue";
    b.faceMaterials = {{"+y", "red"}};
    d.brushes.push_back(b);
    LevelBrush st = make_brush(LevelBrushKind::Stairs, {5, 0, 0}, {2, 2, 2});
    st.steps = 2;
    st.faceMaterials = {{"tread", "red"}};
    d.brushes.push_back(st);
    REQUIRE(level_doc_issues(d).empty());
    const ModelMesh m = mesh_of(d, 0);
    for (std::size_t t = 0; t < m.triangle_count(); ++t) CHECK(m.triParts[t] == (tri_normal(m, t).y > 0.9f ? 0u : 1u));
    const ModelMesh s = mesh_of(d, 1);
    for (std::size_t t = 0; t < s.triangle_count(); ++t) {
        const Vec3 n = tri_normal(s, t);
        const bool tread = n.y > 0.9f;
        CHECK(s.triParts[t] == (tread ? 0u : 2u));
    }
}

TEST_CASE("level brush: a clip plane cuts the solid and its face has the clip slot") {
    LevelDoc d = doc_with_slots({"cut"});  // cut = 0
    LevelBrush b = make_brush(LevelBrushKind::Box, {0, 0, 0}, {2, 2, 2});
    b.faceMaterials = {{"clip", "cut"}};
    b.clips.push_back(LevelClip{{0, 1, 0}, 0.0f});
    d.brushes.push_back(b);
    const ModelMesh m = mesh_of(d, 0);
    check_solid(m, 4);
    CHECK(count_part(m, 0) >= 2);  // the cap
    for (std::size_t t = 0; t < m.triangle_count(); ++t)
        if (m.triParts[t] == 0) CHECK(tri_normal(m, t).y > 0.99f);

    d.brushes[0].clips[0] = LevelClip{{0, 1, 0}, -5.0f};  // everything is on the removed side
    auto r = brush_mesh(d, 0);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/brushes/0/clips/0") != std::string::npos);
    CHECK(r.error().message.find("leave nothing") != std::string::npos);
}

TEST_CASE("level fold: a room subtracted from a block keeps the walls and gives the inside its own slot") {
    LevelDoc d = doc_with_slots({"inside"});  // inside = 0, default = 1
    LevelBrush block = make_brush(LevelBrushKind::Box, {0, 0, 0}, {10, 4, 10});
    LevelBrush room = make_brush(LevelBrushKind::Box, {0, 0, 0}, {8, 3, 8}, LevelBrushMode::Subtract);
    room.material = "inside";
    d.brushes = {block, room};
    std::vector<LevelFoldItem> items;
    for (std::size_t i = 0; i < 2; ++i) items.push_back({i, d.brushes[i].mode, mesh_of(d, i)});
    auto r = level_fold(items);
    REQUIRE(r.ok());
    check_solid(*r, 400 - 192);
    CHECK(count_part(*r, 0) > 0);  // the room's faces
    CHECK(count_part(*r, 1) > 0);  // the outer walls
    for (std::size_t t = 0; t < r->triangle_count(); ++t) {
        const Vec3 c = (r->positions[r->indices[t * 3]] + r->positions[r->indices[t * 3 + 1]] +
                        r->positions[r->indices[t * 3 + 2]]) /
                       3.0f;
        const bool inner = std::fabs(c.x) < 4.01f && std::fabs(c.z) < 4.01f && std::fabs(c.y) < 1.51f;
        CHECK(r->triParts[t] == (inner ? 0u : 1u));
        if (inner) {  // the cavity's walls face into the room
            CHECK(dot(tri_normal(*r, t), Vec3{0, 0, 0} - c) > -1e-3f);
        }
    }
}

TEST_CASE("level fold: a brush added after a subtraction fills it again") {
    LevelDoc d = make_level_doc();
    d.brushes.push_back(make_brush(LevelBrushKind::Box, {0, 0, 0}, {10, 4, 10}));
    d.brushes.push_back(make_brush(LevelBrushKind::Box, {0, 0, 0}, {4, 4, 4}, LevelBrushMode::Subtract));
    d.brushes.push_back(make_brush(LevelBrushKind::Box, {0, 0, 0}, {2, 2, 2}));
    std::vector<LevelFoldItem> items;
    for (std::size_t i = 0; i < 3; ++i) items.push_back({i, d.brushes[i].mode, mesh_of(d, i)});
    auto r = level_fold(items);
    REQUIRE(r.ok());
    check_solid(*r, 400 - 64 + 8);
    // A subtract with nothing before it is skipped; an all-subtract list is an empty level, not an error.
    auto none = level_fold({items[1]});
    REQUIRE(none.ok());
    CHECK(none->empty());
    auto nothing = level_fold({});
    REQUIRE(nothing.ok());
    CHECK(nothing->empty());
}

TEST_CASE("level fold: consecutive adds are one union, a subtract run is one difference") {
    LevelDoc d = make_level_doc();
    d.brushes.push_back(make_brush(LevelBrushKind::Box, {0, 0, 0}, {4, 2, 2}));
    d.brushes.push_back(make_brush(LevelBrushKind::Box, {3, 0, 0}, {4, 2, 2}));  // overlaps by 1 in x
    d.brushes.push_back(make_brush(LevelBrushKind::Box, {0, 0, 0}, {1, 2, 2}, LevelBrushMode::Subtract));
    d.brushes.push_back(make_brush(LevelBrushKind::Box, {3, 0, 0}, {1, 2, 2}, LevelBrushMode::Subtract));
    std::vector<LevelFoldItem> items;
    for (std::size_t i = 0; i < d.brushes.size(); ++i) items.push_back({i, d.brushes[i].mode, mesh_of(d, i)});
    auto r = level_fold(items);
    REQUIRE(r.ok());
    check_solid(*r, (7 - 2) * 4.0);
}

TEST_CASE("level fold: errors name the brush and teach") {
    LevelDoc d = make_level_doc();
    d.brushes.push_back(make_brush(LevelBrushKind::Box, {0, 0, 0}, {2, 2, 2}));
    d.brushes.push_back(make_brush(LevelBrushKind::Box, {0, 0, 0}, {2, 2, 2}));
    ModelMesh open = mesh_of(d, 1);
    open.indices.resize(open.indices.size() - 6);  // a hole
    open.triParts.resize(open.triParts.size() - 2);
    auto r = level_fold({{3, LevelBrushMode::Add, mesh_of(d, 0)}, {7, LevelBrushMode::Add, open}});
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/brushes/3") != std::string::npos);
    CHECK(r.error().message.find("/brushes/7") != std::string::npos);
    CHECK_FALSE(r.error().hint.empty());

    auto bad = brush_mesh(d, 9);
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("/brushes/9") != std::string::npos);

    d.brushes[0].size = {0, 1, 1};
    auto flat = brush_mesh(d, 0);
    REQUIRE_FALSE(flat.ok());
    CHECK(flat.error().message.find("/brushes/0") != std::string::npos);
}

TEST_CASE("level fold: a boolean over the triangle cap is a teaching error that names the brushes") {
    LevelDoc d = make_level_doc();
    d.brushes.push_back(make_brush(LevelBrushKind::Box, {0, 0, 0}, {2, 2, 2}));
    ModelMesh big = mesh_of(d, 0);
    ModelMesh one = big;
    while (big.triangle_count() < kModelMaxBooleanTriangles / 2 + 100)
        big.append(one);  // never read as a solid: the cap comes first
    auto r = level_fold({{0, LevelBrushMode::Add, big}, {1, LevelBrushMode::Add, big}});
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/brushes/0 to /brushes/1") != std::string::npos);
    CHECK(r.error().hint.find("several documents") != std::string::npos);
}

TEST_CASE("level brush: a concave polygon is triangulated without covering its notch") {
    LevelDoc d = make_level_doc();
    LevelBrush poly = make_brush(LevelBrushKind::Polygon, {0, 0, 0}, {0, 1, 0});
    poly.points = {{0, 0}, {6, 0}, {6, 4}, {4, 4}, {4, 1}, {2, 1}, {2, 4}, {0, 4}};  // a U
    d.brushes.push_back(poly);
    check_solid(mesh_of(d, 0), 24 - 2 * 3);
    // the same outline written the other way round is the same solid
    std::reverse(d.brushes[0].points.begin(), d.brushes[0].points.end());
    check_solid(mesh_of(d, 0), 18);
}

TEST_CASE("level uv: the projection is in world metres and continues across coplanar brushes") {
    LevelDoc d = make_level_doc();
    d.materials[0].metresPerTile = 2.0f;
    d.brushes.push_back(make_brush(LevelBrushKind::Box, {0, 0, 0}, {4, 2, 4}));
    d.brushes.push_back(make_brush(LevelBrushKind::Box, {4, 0, 0}, {4, 2, 4}));
    std::vector<LevelFoldItem> items;
    for (std::size_t i = 0; i < 2; ++i) items.push_back({i, LevelBrushMode::Add, mesh_of(d, i)});
    auto r = level_fold(items);
    REQUIRE(r.ok());
    ModelMesh m = *r;
    REQUIRE(level_world_uv(m, d.materials).ok());
    REQUIRE(m.uvs.size() == m.positions.size());
    std::size_t tops = 0;
    for (std::size_t t = 0; t < m.triangle_count(); ++t) {
        if (tri_normal(m, t).y < 0.9f) continue;
        for (int k = 0; k < 3; ++k) {
            const std::uint32_t v = m.indices[t * 3 + std::size_t(k)];
            CHECK(m.uvs[v].x == doctest::Approx(m.positions[v].x / 2.0f).epsilon(1e-4));
            CHECK(m.uvs[v].y == doctest::Approx(-m.positions[v].z / 2.0f).epsilon(1e-4));
        }
        ++tops;
    }
    CHECK(tops >= 2);
    // +X faces use u = -z, v = y
    for (std::size_t t = 0; t < m.triangle_count(); ++t)
        if (tri_normal(m, t).x > 0.9f) {
            const std::uint32_t v = m.indices[t * 3];
            CHECK(m.uvs[v].x == doctest::Approx(-m.positions[v].z / 2.0f).epsilon(1e-4));
            CHECK(m.uvs[v].y == doctest::Approx(m.positions[v].y / 2.0f).epsilon(1e-4));
        }
}

TEST_CASE("level uv: the slot's scale, rotation and offset apply; a bad slot index is an error") {
    LevelDoc d = make_level_doc();
    d.materials[0].metresPerTile = 1.0f;
    d.materials[0].scale = {2, 1};
    d.materials[0].offset = {0.5f, 0};
    d.brushes.push_back(make_brush(LevelBrushKind::Box, {0, 0, 0}, {2, 2, 2}));
    ModelMesh m = mesh_of(d, 0);
    REQUIRE(level_world_uv(m, d.materials).ok());
    for (std::size_t t = 0; t < m.triangle_count(); ++t)
        if (tri_normal(m, t).y > 0.9f) {
            const std::uint32_t v = m.indices[t * 3];
            CHECK(m.uvs[v].x == doctest::Approx((m.positions[v].x + 0.5f) / 2.0f).epsilon(1e-4));
            CHECK(m.uvs[v].y == doctest::Approx(-m.positions[v].z).epsilon(1e-4));  // scale.y = 1, m = 1
        }
    d.materials[0].rotation = 90;
    d.materials[0].scale = {1, 1};
    d.materials[0].offset = {0, 0};
    ModelMesh r = mesh_of(d, 0);
    REQUIRE(level_world_uv(r, d.materials).ok());
    for (std::size_t t = 0; t < r.triangle_count(); ++t)
        if (tri_normal(r, t).y > 0.9f) {
            const std::uint32_t v = r.indices[t * 3];
            const float u = r.positions[v].x, w = -r.positions[v].z;
            CHECK(r.uvs[v].x == doctest::Approx(-w).epsilon(1e-3).scale(1.0));
            CHECK(r.uvs[v].y == doctest::Approx(u).epsilon(1e-3).scale(1.0));
        }
    ModelMesh bad = mesh_of(d, 0);
    bad.triParts[0] = 9;
    auto e = level_world_uv(bad, d.materials);
    REQUIRE_FALSE(e.ok());
    CHECK(e.error().message.find("slot 9") != std::string::npos);
}

TEST_CASE("level uv: the documented numeric example") {
    LevelDoc d = make_level_doc();
    d.materials[0].metresPerTile = 2.0f;
    d.materials[0].offset = {1, 0};
    ModelMesh m;  // one +Z triangle at x = 3, 4, 3
    m.positions = {{3, 0, 0}, {4, 0, 0}, {3, 1, 0}};
    m.normals = {{0, 0, 1}, {0, 0, 1}, {0, 0, 1}};
    m.uvs.assign(3, Vec2{});
    m.indices = {0, 1, 2};
    m.triParts = {0};
    REQUIRE(level_world_uv(m, d.materials).ok());
    CHECK(m.uvs[0].x == doctest::Approx(2.0f));
    CHECK(m.uvs[0].y == doctest::Approx(0.0f));
    CHECK(m.uvs[2].y == doctest::Approx(0.5f));
    d.materials[0].offset = {0, 0};
    d.materials[0].rotation = 90;
    m.positions[0] = {2, 0, 0};
    m.positions[1] = {3, 0, 0};
    m.positions[2] = {2, 1, 0};
    REQUIRE(level_world_uv(m, d.materials).ok());
    CHECK(m.uvs[0].x == doctest::Approx(0.0f).scale(1.0));
    CHECK(m.uvs[0].y == doctest::Approx(1.0f));
}

TEST_CASE("level brush: a corner pushed past the opposite one is a teaching error with the brush") {
    LevelDoc d = make_level_doc();
    LevelBrush b = make_brush(LevelBrushKind::Box, {0, 0, 0}, {2, 2, 2});
    b.corners[std::size_t(level_corner_index("+x+y+z"))] = {-2.5f, 0, 0};
    d.brushes.push_back(b);
    auto r = brush_mesh(d, 0);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/brushes/0") != std::string::npos);
    CHECK(r.error().message.find("+x+y+z") != std::string::npos);
    CHECK_FALSE(r.error().hint.empty());
}

TEST_CASE("level brush: the same document gives the same mesh twice") {
    LevelDoc d = make_level_doc();
    d.brushes.push_back(make_brush(LevelBrushKind::Box, {0, 0, 0}, {10, 4, 10}));
    LevelBrush cyl = make_brush(LevelBrushKind::Cylinder, {1, 0, 1}, {3, 6, 3}, LevelBrushMode::Subtract);
    cyl.clips.push_back(LevelClip{{1, 0, 0}, 0.2f});
    d.brushes.push_back(cyl);
    auto build = [&] {
        std::vector<LevelFoldItem> items;
        for (std::size_t i = 0; i < d.brushes.size(); ++i) items.push_back({i, d.brushes[i].mode, mesh_of(d, i)});
        auto r = level_fold(items);
        REQUIRE(r.ok());
        REQUIRE(level_world_uv(*r, d.materials).ok());
        return std::move(*r);
    };
    const ModelMesh a = build(), b = build();
    CHECK(a.indices == b.indices);
    CHECK(a.triParts == b.triParts);
    REQUIRE(a.positions.size() == b.positions.size());
    for (std::size_t i = 0; i < a.positions.size(); ++i) {
        CHECK(a.positions[i].x == b.positions[i].x);
        CHECK(a.positions[i].y == b.positions[i].y);
        CHECK(a.uvs[i].x == b.uvs[i].x);
    }
}

namespace {
// A small deterministic generator (std distributions differ between standard libraries).
struct Lcg {
    std::uint64_t s = 12345;
    float next(float lo, float hi) {
        s = s * 6364136223846793005ull + 1442695040888963407ull;
        return lo + (hi - lo) * float((s >> 40) & 0xFFFFFF) / float(0x1000000);
    }
};
}  // namespace

TEST_CASE("level brush: stairs are closed for every step count and non-binary sizes") {
    for (int steps : {1, 2, 3, 5, 6, 7, 8, 10, 12, 37, 128})
        for (Vec3 size : {Vec3{2, 3, 3}, Vec3{1.8f, 1.8f, 2.7f}, Vec3{1.1f, 4.1f, 3.3f}}) {
            LevelDoc d = make_level_doc();
            LevelBrush st = make_brush(LevelBrushKind::Stairs, {0, 0, 0}, size);
            st.steps = steps;
            d.brushes.push_back(st);
            auto r = brush_mesh(d, 0);
            INFO("steps ", steps, " size ", size.x, " ", size.y, " ", size.z, ": ",
                 r.ok() ? std::string() : r.error().message);
            REQUIRE(r.ok());
            CHECK(model_mesh_stats(*r).closed());
        }
}

TEST_CASE("level brush: a clip of a brush away from the origin cuts it") {
    LevelDoc d = make_level_doc();
    LevelBrush poly = make_brush(LevelBrushKind::Polygon, {100, 0, 0}, {0, 1, 0});
    poly.points = {{100, 0}, {100, 2}, {101, 2}, {101, 0}};
    poly.clips.push_back(LevelClip{{0, 1, 0}, 0.25f});
    poly.clips.push_back(LevelClip{normalize(Vec3{1, 0.01f, 0}), 100.5f});
    d.brushes.push_back(poly);
    auto r = brush_mesh(d, 0);
    REQUIRE(r.ok());
    const ModelMeshStats s = model_mesh_stats(*r);
    CHECK(s.closed());
    CHECK(s.volume < 2.0 * 0.75 + 0.01);
    CHECK(s.volume > 2.0 * 0.5 * 0.75 - 0.05);
}

TEST_CASE("level brush: many oblique clips of a cube leave a closed solid that folds") {
    Lcg g;
    int made = 0;
    for (int i = 0; i < 300; ++i) {
        LevelDoc d = make_level_doc();
        LevelBrush b = make_brush(LevelBrushKind::Box, {0, 0, 0}, {g.next(1, 4), g.next(2, 4), g.next(1, 4)});
        b.clips.push_back(LevelClip{normalize(Vec3{g.next(-1, 1), g.next(-1, 1), g.next(-1, 1)}), g.next(-1, 1)});
        d.brushes.push_back(b);
        auto r = brush_mesh(d, 0);
        if (!r.ok()) continue;  // a plane that leaves nothing is an error, never an open solid
        ++made;
        CHECK(model_mesh_stats(*r).closed());
        auto cut = level_fold({{0, LevelBrushMode::Add, *r}, {1, LevelBrushMode::Subtract, mesh_of(d, 0)}});
        CHECK(cut.ok());
    }
    CHECK(made > 200);
}

TEST_CASE("level brush: concave polygons on a grid keep every cap triangle") {
    Lcg g;
    for (int i = 0; i < 300; ++i) {
        LevelDoc d = make_level_doc();
        LevelBrush poly = make_brush(LevelBrushKind::Polygon, {0, 0, 0}, {0, 1, 0});
        // a star-shaped outline of 18 points snapped to 0.01: simple and often concave
        for (int k = 0; k < 18; ++k) {
            const float a = 6.2831853f * float(k) / 18.0f, r = g.next(1.0f, 3.0f);
            poly.points.push_back(
                {std::round(r * std::cos(a) * 100.0f) / 100.0f, std::round(r * std::sin(a) * 100.0f) / 100.0f});
        }
        d.brushes.push_back(poly);
        auto r = brush_mesh(d, 0);
        if (!r.ok()) continue;
        CHECK(model_mesh_stats(*r).closed());
    }
}

TEST_CASE("level brush: bent corners are a closed solid or a teaching error about corners") {
    Lcg g;
    int errors = 0;
    for (int i = 0; i < 300; ++i) {
        LevelDoc d = make_level_doc();
        LevelBrush b = make_brush(LevelBrushKind::Box, {0, 0, 0}, {2, 2, 2});
        for (Vec3& c : b.corners) c = {g.next(-1.2f, 1.2f), g.next(-1.2f, 1.2f), g.next(-1.2f, 1.2f)};
        d.brushes.push_back(b);
        auto r = brush_mesh(d, 0);
        if (r.ok()) {
            const ModelMeshStats s = model_mesh_stats(*r);
            CHECK(s.closed());
            CHECK(s.volume > 0);
        } else {
            ++errors;
            CHECK(r.error().message.find("/brushes/0") != std::string::npos);
            CHECK_FALSE(r.error().hint.empty());
        }
    }
    CHECK(errors > 0);
}

TEST_CASE("level brush: numbers that are not finite are refused; an arch with the smallest doorway is closed") {
    LevelDoc d = make_level_doc();
    LevelBrush b = make_brush(LevelBrushKind::Box, {0, 0, 0}, {2, 2, 2});
    b.rotation = {0, std::nanf(""), 0};
    d.brushes.push_back(b);
    CHECK_FALSE(brush_mesh(d, 0).ok());
    d.brushes[0].rotation = {0, 0, 0};
    d.brushes[0].corners[3] = {INFINITY, 0, 0};
    CHECK_FALSE(brush_mesh(d, 0).ok());
    LevelBrush poly = make_brush(LevelBrushKind::Polygon, {0, 0, 0}, {0, 0, 0});
    poly.points = {{0, 0}, {0, 1}, {1, 1}, {1, 0}};
    d.brushes[0] = poly;
    auto flat = brush_mesh(d, 0);
    REQUIRE_FALSE(flat.ok());
    CHECK(flat.error().message.find("/brushes/0") != std::string::npos);

    LevelBrush arch = make_brush(LevelBrushKind::Arch, {0, 0, 0}, {4, 4, 1});
    arch.openingWidth = 0.01f;
    arch.openingHeight = 1.0f;
    d.brushes[0] = arch;
    auto r = brush_mesh(d, 0);
    REQUIRE(r.ok());
    CHECK(model_mesh_stats(*r).closed());
    d.brushes[0].openingHeight = d.brushes[0].openingWidth * 0.5f;  // the doorway is only its half circle
    auto low = brush_mesh(d, 0);
    REQUIRE(low.ok());
    CHECK(model_mesh_stats(*low).closed());
}

TEST_CASE("level fold: separate rooms are folded apart and a later brush joins the pieces it touches") {
    // 15 x 15 rooms, 10 m apart: a 6 m block, then a 3 m room cut out of it (alternating add and subtract).
    LevelDoc d = make_level_doc();
    for (int gx = 0; gx < 15; ++gx)
        for (int gz = 0; gz < 15; ++gz) {
            d.brushes.push_back(make_brush(LevelBrushKind::Box, {10.0f * float(gx), 0, 10.0f * float(gz)}, {6, 4, 6}));
            d.brushes.push_back(make_brush(LevelBrushKind::Box, {10.0f * float(gx), 0, 10.0f * float(gz)}, {3, 2, 3},
                                           LevelBrushMode::Subtract));
        }
    std::vector<LevelFoldItem> items;
    for (std::size_t i = 0; i < d.brushes.size(); ++i) items.push_back({i, d.brushes[i].mode, mesh_of(d, i)});
    const auto t0 = std::chrono::steady_clock::now();
    auto r = level_fold(items);
    const double seconds = std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count();
    MESSAGE("450 alternating brushes folded in ", seconds, " s");
    REQUIRE(r.ok());
    check_solid(*r, 225.0 * (6 * 4 * 6 - 3 * 2 * 3));
    CHECK(seconds < 60.0);  // the work is a count of small booleans; this is a safety net far above a normal run

    // A bridge between two neighbouring rooms joins them (they are cut and merged as one piece), then a cutter through both.
    d.brushes.push_back(make_brush(LevelBrushKind::Box, {5, 0, 0}, {6, 1, 1}));
    items.push_back({d.brushes.size() - 1, LevelBrushMode::Add, mesh_of(d, d.brushes.size() - 1)});
    auto bridged = level_fold(items);
    REQUIRE(bridged.ok());
    // the bridge covers x 2..8; the rooms' walls occupy x 1..3 and 7..9, so the bridge adds x 3..7 (4 m of 1 x 1) plus what falls in the rooms' cavities (none: their cavity is y +-1, the bridge y +-0.5, x +-1.5 -> 1.5 inside)
    const double extraVolume = model_mesh_stats(*bridged).volume - model_mesh_stats(*r).volume;
    CHECK(extraVolume > 4.0 - 0.01);
    CHECK(extraVolume < 6.0);
    CHECK(model_mesh_stats(*bridged).closed());
}

namespace {

struct BoxSpec {
    Vec3 pos, size;
    LevelBrushMode mode;
};

Result<ModelMesh> fold_boxes(const std::vector<BoxSpec>& boxes) {
    LevelDoc d = make_level_doc();
    for (const BoxSpec& b : boxes) d.brushes.push_back(make_brush(LevelBrushKind::Box, b.pos, b.size, b.mode));
    std::vector<LevelFoldItem> items;
    for (std::size_t i = 0; i < d.brushes.size(); ++i) items.push_back({i, d.brushes[i].mode, mesh_of(d, i)});
    return level_fold(items);
}

constexpr LevelBrushMode kAdd = LevelBrushMode::Add;
constexpr LevelBrushMode kSub = LevelBrushMode::Subtract;

// The signed volume of every separate closed surface of a mesh (shells, by welded vertices): positive for an outer shell,
// negative for the wall of a cavity.
std::vector<double> shell_volumes(const ModelMesh& m) {
    std::map<std::array<long long, 3>, std::size_t> ids;  // positions to 1e-4
    std::vector<std::size_t> parent;
    auto id_of = [&](Vec3 p) {
        const std::array<long long, 3> key = {std::llround(p.x * 1e4f), std::llround(p.y * 1e4f),
                                              std::llround(p.z * 1e4f)};
        auto [it, fresh] = ids.emplace(key, parent.size());
        if (fresh) parent.push_back(parent.size());
        return it->second;
    };
    auto find = [&](std::size_t x) {
        while (parent[x] != x) x = parent[x] = parent[parent[x]];
        return x;
    };
    std::vector<std::size_t> first(m.triangle_count());
    for (std::size_t t = 0; t < m.triangle_count(); ++t) {
        const std::size_t a = id_of(m.positions[m.indices[t * 3]]), b = id_of(m.positions[m.indices[t * 3 + 1]]),
                          c = id_of(m.positions[m.indices[t * 3 + 2]]);
        parent[find(b)] = find(a);
        parent[find(c)] = find(a);
        first[t] = a;
    }
    std::map<std::size_t, double> volume;  // root -> signed volume
    for (std::size_t t = 0; t < m.triangle_count(); ++t) {
        const Vec3 a = m.positions[m.indices[t * 3]], b = m.positions[m.indices[t * 3 + 1]],
                   c = m.positions[m.indices[t * 3 + 2]];
        volume[find(first[t])] += double(dot(a, cross(b, c))) / 6.0;
    }
    std::vector<double> out;
    for (const auto& [root, v] : volume) out.push_back(v);
    return out;
}

// How many separate closed surfaces a mesh has (shells), by welded vertices.
std::size_t shell_count(const ModelMesh& m) { return shell_volumes(m).size(); }

// How many of them are the wall of a closed cavity.
std::size_t cavity_count(const ModelMesh& m) {
    std::size_t n = 0;
    for (double v : shell_volumes(m)) n += v < 0 ? 1 : 0;
    return n;
}

}  // namespace

TEST_CASE("level fold: a closed cavity is legal geometry (a void left inside the solid)") {
    // a block, a room cut out of it, a box that refills the left half of the room, then a cut that lies fully inside the solid
    auto r = fold_boxes({{{0, 0, 0}, {10, 10, 10}, kAdd},
                         {{0, 0, 0}, {6, 6, 6}, kSub},
                         {{-1.5f, 0, 0}, {3, 6, 6}, kAdd},
                         {{-2, 0, 0}, {2, 2, 2}, kSub}});
    INFO((r.ok() ? std::string() : r.error().to_string()));
    REQUIRE(r.ok());
    check_solid(*r, 1000 - 216 + 108 - 8);
    CHECK(shell_count(*r) == 3);  // the outside, the open half of the room and the void inside the solid
}

TEST_CASE("level fold: a box in a void in a box, and a void inside that box") {
    auto r = fold_boxes({{{0, 0, 0}, {10, 10, 10}, kAdd},
                         {{0, 0, 0}, {6, 6, 6}, kSub},    // a void: the block is hollow
                         {{0, 0, 0}, {2, 2, 2}, kAdd},    // a box floating in the void
                         {{0, 0, 0}, {1, 1, 1}, kSub}});  // a void inside that box
    INFO((r.ok() ? std::string() : r.error().to_string()));
    REQUIRE(r.ok());
    check_solid(*r, 1000 - 216 + 8 - 1);
    CHECK(shell_count(*r) == 4);
    // the same list with the box added before the void is cut: the same solid
    auto same =
        fold_boxes({{{0, 0, 0}, {10, 10, 10}, kAdd}, {{0, 0, 0}, {6, 6, 6}, kSub}, {{0, 0, 0}, {2, 2, 2}, kAdd}});
    REQUIRE(same.ok());
    check_solid(*same, 1000 - 216 + 8);
}

TEST_CASE("level fold: an add that crosses into a cavity, a subtract that opens it to the outside") {
    const std::vector<BoxSpec> hollow = {{{0, 0, 0}, {10, 10, 10}, kAdd}, {{0, 0, 0}, {6, 6, 6}, kSub}};
    auto with = [&](BoxSpec extra) {
        std::vector<BoxSpec> list = hollow;
        list.push_back(extra);
        return fold_boxes(list);
    };
    auto crossing = with({{3.5f, 0, 0}, {5, 2, 2}, kAdd});  // x 1..6: 2 m of it lie in the cavity
    REQUIRE(crossing.ok());
    check_solid(*crossing, 1000 - 216 + 8 + 4);  // 2 m in the cavity and 1 m out of the wall's far side
    CHECK(shell_count(*crossing) == 2);
    auto opened = with({{4, 0, 0}, {6, 2, 2}, kSub});  // x 1..7: through the wall (x 3..5) and out
    REQUIRE(opened.ok());
    check_solid(*opened, 1000 - 216 - 8);
    CHECK(shell_count(*opened) == 1);  // the cavity is part of the outside now: one surface
    auto same = fold_boxes({{{0, 0, 0}, {10, 10, 10}, kAdd}, {{0, 0, 0}, {6, 6, 6}, kSub}});
    REQUIRE(same.ok());
    check_solid(*same, 1000 - 216);
    // folding the same list twice gives the same triangles
    auto again = fold_boxes({{{0, 0, 0}, {10, 10, 10}, kAdd}, {{0, 0, 0}, {6, 6, 6}, kSub}});
    REQUIRE(again.ok());
    CHECK(same->indices == again->indices);
    CHECK(same->triParts == again->triParts);
}

// The plain fold: one boolean per brush against everything so far. False where the plain fold itself refuses the list.
static bool plain_fold(const std::vector<BoxSpec>& boxes, ModelMesh& acc) {
    LevelDoc d = make_level_doc();
    for (const BoxSpec& b : boxes) d.brushes.push_back(make_brush(LevelBrushKind::Box, b.pos, b.size, b.mode));
    acc = ModelMesh{};
    for (std::size_t i = 0; i < d.brushes.size(); ++i) {
        const ModelMesh m = mesh_of(d, i);
        if (d.brushes[i].mode == kSub && acc.empty()) continue;
        auto r = acc.empty()
                     ? Result<ModelMesh>(m)
                     : model_boolean({acc, m},
                                     d.brushes[i].mode == kAdd ? ModelBooleanMode::Union : ModelBooleanMode::Difference,
                                     {"the solid so far", "the brush"});
        if (!r) return false;
        acc = std::move(*r);
    }
    return true;
}

TEST_CASE("level fold: the island fold equals the plain one-by-one fold over random lists with cavities") {
    Lcg g;
    int compared = 0, withCavity = 0;
    // The small mixed lists first: an add, a subtract, a refill add, brushes that only share a face, a cut through everything.
    const std::vector<std::vector<BoxSpec>> mixed = {
        {{{0, 0, 0}, {8, 8, 8}, kAdd},
         {{0, 0, 0}, {4, 4, 4}, kSub},
         {{0, 0, 0}, {2, 2, 2}, kAdd},
         {{4, 0, 0}, {2, 2, 2}, kAdd},  // x 3..5: through the wall (x 2..4) and out of it
         {{0, 0, 3}, {1, 1, 1}, kSub}},
        {{{0, 0, 0}, {4, 4, 4}, kAdd},
         {{4, 0, 0}, {4, 4, 4}, kAdd},  // face-touching the first
         {{2, 0, 0}, {2, 2, 2}, kSub},  // a cut that straddles the shared face
         {{0, 4, 0}, {4, 4, 4}, kAdd}},
        {{{0, 0, 0}, {8, 8, 8}, kAdd},
         {{-1, 0, 0}, {3, 3, 3}, kSub},
         {{2, 0, 0}, {3, 3, 3}, kSub},
         {{0, 0, 0}, {1, 1, 1}, kAdd}},
    };
    for (int n = 0; n < 120 + int(mixed.size()); ++n) {
        std::vector<BoxSpec> boxes;
        const int count = 3 + int(g.next(0, 6));
        const bool listed = n >= 120;
        if (listed) boxes = mixed[std::size_t(n - 120)];
        for (int k = 0; !listed && k < count; ++k) {
            // a big block first, then a box well inside it (a sealed cavity), then smaller boxes on a 1 m grid, so faces
            // are often coplanar and the cavity is refilled, cut open or kept
            const bool big = k == 0, inner = k == 1;
            const float lim = big ? 4.0f : inner ? 2.0f : 3.0f;
            const float maxSize = inner ? 3.99f : 4.0f;
            const Vec3 size = big ? Vec3{8, 8, 8}
                                  : Vec3{std::round(g.next(1, maxSize)), std::round(g.next(1, maxSize)),
                                         std::round(g.next(1, maxSize))};
            const Vec3 pos =
                big ? Vec3{0, 0, 0}
                    : Vec3{std::round(g.next(-lim, lim)), std::round(g.next(-lim, lim)), std::round(g.next(-lim, lim))};
            boxes.push_back({pos, size, big || (!inner && g.next(0, 1) < 0.35f) ? kAdd : kSub});
        }
        auto island = fold_boxes(boxes);
        // the plain fold: one boolean per brush against everything so far
        ModelMesh acc;
        const bool plainOk = plain_fold(boxes, acc);
        if (!plainOk)
            continue;  // two solids that only touch along an edge are not a manifold: the plain fold refuses them
        INFO("list " << n << ": " << (island.ok() ? std::string() : island.error().to_string()));
        // a list the plain fold folds is folded: where the islands' cavities pinch the fold retries without them
        REQUIRE(island.ok());
        const ModelMeshStats a = model_mesh_stats(*island), b = model_mesh_stats(acc);
        CHECK(a.closed());
        CHECK(a.volume == doctest::Approx(b.volume).epsilon(1e-4));
        CHECK(shell_count(*island) == shell_count(acc));
        CHECK(cavity_count(*island) == cavity_count(acc));
        withCavity += cavity_count(acc) > 0 ? 1 : 0;
        ++compared;
    }
    CHECK(compared > 80);
    CHECK(withCavity > 30);  // the test is about cavities: enough lists must have one
}

TEST_CASE("level fold: a list whose cavities pinch along an edge is folded like the plain fold (the island fold falls "
          "back)") {
    // found by the random test above: the island fold alone refused it as "not a manifold solid"
    const std::vector<BoxSpec> boxes = {{{0, 0, 0}, {8, 8, 8}, kAdd},  {{-2, 0, 2}, {1, 3, 3}, kSub},
                                        {{0, 0, 0}, {3, 2, 1}, kSub},  {{0, -2, 0}, {3, 3, 1}, kSub},
                                        {{1, -2, 1}, {1, 3, 4}, kAdd}, {{2, -1, 0}, {2, 3, 2}, kAdd},
                                        {{3, 1, -1}, {1, 3, 2}, kAdd}, {{-3, 1, 1}, {2, 4, 3}, kSub}};
    ModelMesh plain;
    REQUIRE(plain_fold(boxes, plain));
    auto folded = fold_boxes(boxes);
    REQUIRE(folded.ok());
    const ModelMeshStats a = model_mesh_stats(*folded), b = model_mesh_stats(plain);
    CHECK(a.closed());
    CHECK(a.volume == doctest::Approx(b.volume).epsilon(1e-4));
    CHECK(fold_boxes(boxes).ok());  // the same list takes the same path again
}

TEST_CASE(
    "level fold: a shell that faces inwards and no shell owns is a boolean error that names the brush and teaches") {
    LevelDoc d = make_level_doc();
    d.brushes.push_back(make_brush(LevelBrushKind::Box, {0, 0, 0}, {4, 4, 4}));
    d.brushes.push_back(make_brush(LevelBrushKind::Box, {1, 0, 0}, {4, 4, 4}));
    ModelMesh inside_out = mesh_of(d, 1);  // a negative-volume shell: what an unowned cavity looks like
    for (std::size_t t = 0; t < inside_out.triangle_count(); ++t)
        std::swap(inside_out.indices[t * 3 + 1], inside_out.indices[t * 3 + 2]);
    auto r = level_fold({{2, LevelBrushMode::Add, mesh_of(d, 0)}, {5, LevelBrushMode::Add, inside_out}});
    INFO((r.ok() ? std::string("ok, volume ") + std::to_string(model_mesh_stats(*r).volume) : r.error().to_string()));
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/brushes/") != std::string::npos);
    CHECK(r.error().hint.find("1 mm") != std::string::npos);
}
