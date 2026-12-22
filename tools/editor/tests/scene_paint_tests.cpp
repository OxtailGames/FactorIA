// Painting in the scene viewport (scene_paint.h): the entity's transform against the model's space, and the side of a surface
// the renderer draws.
#include <doctest.h>

#include <cstdint>

#include "scene_paint.h"

using namespace fa;
using fa::editor::paint_radius_note;
using fa::editor::PaintPlacement;
using fa::editor::raycast_painted;

namespace {

// Two faces of a box, each facing outwards: the front (z = 0.5, facing +z) and the back (z = -0.5, facing -z).
MeshData two_faces(bool doubleSided = false) {
    MeshData mesh;
    for (int face = 0; face < 2; ++face) {
        const float z = face == 0 ? 0.5f : -0.5f;
        const auto base = std::uint32_t(mesh.vertex_count());
        const float u = face == 0 ? 0.05f : 0.55f;
        const float corners[4][4] = {{-0.5f, -0.5f, u, 0.9f},
                                     {0.5f, -0.5f, u + 0.4f, 0.9f},
                                     {0.5f, 0.5f, u + 0.4f, 0.1f},
                                     {-0.5f, 0.5f, u, 0.1f}};
        for (const auto& c : corners) {
            mesh.positions.insert(mesh.positions.end(), {c[0], c[1], z});
            mesh.normals.insert(mesh.normals.end(), {0, 0, face == 0 ? 1.0f : -1.0f});
            mesh.uvs.insert(mesh.uvs.end(), {c[2], c[3]});
        }
        const std::uint32_t front[6] = {0, 1, 2, 0, 2, 3}, back[6] = {0, 2, 1, 0, 3, 2};
        for (const std::uint32_t i : face == 0 ? front : back) mesh.indices.push_back(base + i);
    }
    MeshSubmesh sm;
    sm.count = 12;
    sm.material.doubleSided = doubleSided;
    mesh.submeshes.push_back(sm);
    mesh.hasUvs = true;
    mesh.bmin = {-0.5f, -0.5f, -0.5f};
    mesh.bmax = {0.5f, 0.5f, 0.5f};
    return mesh;
}

// The model point under a ray sent from 5 m along `towards` at where the entity shows `model`.
std::optional<editor::ScenePaintHit> look(const MeshData& mesh, const PaintCanvas& canvas, const PaintPlacement& place,
                                          Vec3 model, Vec3 towards) {
    const Vec3 at = place.to_world(model);
    return raycast_painted(canvas, mesh, place, at - towards * 5.0f, towards);
}

void check_point(const std::optional<editor::ScenePaintHit>& hit, Vec3 expected) {
    REQUIRE(hit.has_value());
    CHECK(hit->hit.point.x == doctest::Approx(expected.x).epsilon(0.001));
    CHECK(hit->hit.point.y == doctest::Approx(expected.y).epsilon(0.001));
    CHECK(hit->hit.point.z == doctest::Approx(expected.z).epsilon(0.001));
}

}  // namespace

TEST_CASE("scene paint: a ray in the world answers the point of the model, whatever the transforms above it") {
    const MeshData mesh = two_faces();
    const auto canvas = PaintCanvas::prepare(mesh, 64, 1);
    REQUIRE(canvas.ok());
    const Vec3 down{0, 0, -1};

    // moved, and stretched unevenly
    const PaintPlacement stretched = PaintPlacement::of(Mat4::trs({10, 2, 0}, {0, 0, 0}, {4, 2, 3}), {});
    CHECK_FALSE(stretched.mirrored);
    auto hit = raycast_painted(*canvas, mesh, stretched, {11, 2.5f, 8}, down);
    check_point(hit, {0.25f, 0.25f, 0.5f});
    CHECK(hit->t == doctest::Approx(8.0f - 1.5f));  // along the world ray

    // a child turned under a parent with an uneven scale: a sheared matrix
    const Mat4 sheared = Mat4::trs({1, 0, 0}, {0, 0, 0}, {3, 1, 1}) * Mat4::trs({0, 1, 0}, {0, 30, 0}, {1, 2, 1});
    const PaintPlacement child = PaintPlacement::of(sheared, {});
    check_point(look(mesh, *canvas, child, {0.2f, -0.3f, 0.5f}, down), {0.2f, -0.3f, 0.5f});

    // the .glb was baked with its origin moved: the entity shows the model's point that much higher
    const PaintPlacement moved = PaintPlacement::of(Mat4::identity(), {0, 0.5f, 0});
    hit = raycast_painted(*canvas, mesh, moved, {0.1f, 0.7f, 5}, down);
    check_point(hit, {0.1f, 0.2f, 0.5f});

    const PaintPlacement flat = PaintPlacement::of(Mat4::trs({0, 0, 0}, {0, 0, 0}, {1, 0, 1}), {});
    CHECK(flat.flat);
    CHECK_FALSE(raycast_painted(*canvas, mesh, flat, {0, 0, 5}, down).has_value());
}

TEST_CASE("scene paint: the brush meets the side the renderer draws") {
    const MeshData mesh = two_faces();
    const auto canvas = PaintCanvas::prepare(mesh, 64, 1);
    REQUIRE(canvas.ok());
    const Vec3 down{0, 0, -1}, at{0.1f, 0.2f, 0};

    const PaintPlacement plain = PaintPlacement::of(Mat4::identity(), {});
    check_point(look(mesh, *canvas, plain, {at.x, at.y, 0.5f}, down), {0.1f, 0.2f, 0.5f});

    // mirrored: the near face is culled, and what shows is the inside of the far one
    const PaintPlacement mirrored = PaintPlacement::of(Mat4::trs({0, 0, 0}, {0, 0, 0}, {-1, 1, 1}), {});
    CHECK(mirrored.mirrored);
    const auto hit = raycast_painted(*canvas, mesh, mirrored, {-0.1f, 0.2f, 5}, down);
    check_point(hit, {0.1f, 0.2f, -0.5f});
    CHECK(hit->t == doctest::Approx(5.5f));
    // mirrored by a parent, twice mirrored is not mirrored
    CHECK_FALSE(PaintPlacement::of(Mat4::trs({0, 0, 0}, {0, 0, 0}, {-1, -1, 1}), {}).mirrored);

    // a double sided material is drawn from both sides, mirrored or not
    const MeshData both = two_faces(true);
    check_point(look(both, *canvas, mirrored, {0.1f, 0.2f, 0.5f}, down), {0.1f, 0.2f, 0.5f});
}

TEST_CASE("scene paint: the window says what the radius covers on a scaled entity") {
    CHECK(paint_radius_note(Mat4::identity(), 0.1f).empty());
    CHECK(paint_radius_note(Mat4::trs({3, 0, 0}, {0, 45, 0}, {1, 1, 1}), 0.1f).empty());
    CHECK(paint_radius_note(Mat4::trs({0, 0, 0}, {0, 0, 0}, {2, 2, 2}), 0.1f).find("covers 0.2 m") !=
          std::string::npos);
    CHECK(paint_radius_note(Mat4::trs({0, 0, 0}, {0, 0, 0}, {2, 1, 1}), 0.1f).find("stretched") != std::string::npos);
}
