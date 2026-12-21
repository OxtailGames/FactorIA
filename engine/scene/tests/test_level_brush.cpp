// The brush kernel of level documents (M113.1a): the closed solid of each kind, the slots of its faces, the fold of add and subtract
// brushes and the world UVs. Geometry is compared by volume and counts with tolerances, never by exact float bits.
#include <doctest.h>

#include <cmath>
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
