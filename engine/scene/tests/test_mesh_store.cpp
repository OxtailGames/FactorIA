// fa/scene/mesh_store.h: procedural meshes (validation, normals and tangents, the store, the .glb writer).
#include <doctest.h>

#include <chrono>
#include <cmath>
#include <cstring>
#include <filesystem>
#include <string>

#include "fa/core/fs.h"
#include "fa/scene/gltf_mesh.h"
#include "fa/scene/mesh_geometry.h"
#include "fa/scene/mesh_store.h"
#include "fa/scene/model_doc.h"
#include "fa/scene/model_game_ready.h"
#include "fa/scene/world.h"

using namespace fa;

namespace {

// A unit quad in XY facing +Z: two triangles, counter-clockwise seen from +Z, uv (0,0) top-left.
MeshInput quad() {
    MeshInput in;
    in.positions = {0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 1, 0};
    in.uvs = {0, 1, 1, 1, 1, 0, 0, 0};
    in.indices = {0, 1, 2, 0, 2, 3};
    in.hasIndices = true;
    return in;
}

std::string error_text(const Error& e) { return e.message + " | " + e.hint; }

bool has(const std::string& text, const char* needle) { return text.find(needle) != std::string::npos; }

struct TempProject {
    std::filesystem::path dir, oldRoot;
    TempProject() {
        oldRoot = fs::project_root();
        dir = std::filesystem::temp_directory_path() /
              ("fa_test_meshstore_" + std::to_string(std::chrono::steady_clock::now().time_since_epoch().count()));
        std::filesystem::create_directories(dir);
        fs::set_project_root(dir);
    }
    ~TempProject() {
        fs::set_project_root(oldRoot);
        std::error_code ec;
        std::filesystem::remove_all(dir, ec);
    }
};

}  // namespace

TEST_CASE("mesh data: normals and tangents are computed when missing") {
    auto d = build_mesh_data(quad());
    REQUIRE(d.ok());
    CHECK(d->vertex_count() == 4);
    CHECK(d->triangle_count() == 2);
    for (std::size_t i = 0; i < 4; ++i) {  // the quad faces +Z
        CHECK(d->normals[i * 3] == doctest::Approx(0));
        CHECK(d->normals[i * 3 + 1] == doctest::Approx(0));
        CHECK(d->normals[i * 3 + 2] == doctest::Approx(1));
        // u grows along +X, v (down) along -Y: the tangent is +X and the handedness +1
        CHECK(d->tangents[i * 4] == doctest::Approx(1));
        CHECK(d->tangents[i * 4 + 1] == doctest::Approx(0));
        CHECK(d->tangents[i * 4 + 3] == doctest::Approx(1));
    }
    CHECK(d->bmin.x == 0);
    CHECK(d->bmax.y == 1);
    REQUIRE(d->submeshes.size() == 1);
    CHECK(d->submeshes[0].start == 0);
    CHECK(d->submeshes[0].count == 6);
}

TEST_CASE("mesh data: shared vertices get smooth normals, supplied normals are kept and normalised") {
    // A tent: two triangles sharing the ridge vertices 0 and 1.
    MeshInput in;
    in.positions = {0, 1, 0, 1, 1, 0, 0, 0, 1, 1, 0, 1, 0, 0, -1, 1, 0, -1};
    in.indices = {0, 2, 1, 1, 2, 3, 0, 1, 4, 1, 5, 4};
    in.hasIndices = true;
    auto d = build_mesh_data(in);
    REQUIRE(d.ok());
    CHECK(std::fabs(d->normals[1]) >
          0.7f);  // the ridge normal is the average of two slopes: vertical, not either slope's normal
    CHECK(std::fabs(d->normals[2]) < 0.1f);
    for (std::size_t i = 0; i < d->vertex_count(); ++i) {
        const float l =
            std::sqrt(d->normals[i * 3] * d->normals[i * 3] + d->normals[i * 3 + 1] * d->normals[i * 3 + 1] +
                      d->normals[i * 3 + 2] * d->normals[i * 3 + 2]);
        CHECK(l == doctest::Approx(1.0f).epsilon(1e-4));
    }

    MeshInput given = quad();
    given.normals = {0, 0, 5, 0, 0, 5, 0, 0, 5, 0, 0, 5};
    auto g = build_mesh_data(given);
    REQUIRE(g.ok());
    CHECK(g->normals[2] == doctest::Approx(1.0f));
}

TEST_CASE("mesh data: without indices the vertices form a triangle soup; colors may be rgb or rgba") {
    MeshInput in;
    in.positions = {0, 0, 0, 1, 0, 0, 0, 1, 0};
    in.colors = {1, 0, 0, 0, 1, 0, 0, 0, 1};
    auto d = build_mesh_data(in);
    REQUIRE(d.ok());
    REQUIRE(d->indices.size() == 3);
    CHECK(d->indices[2] == 2);
    REQUIRE(d->colors.size() == 12);
    CHECK(d->colors[3] == 1.0f);
    CHECK(d->colors[4] == 0.0f);
    CHECK(d->colors[5] == 1.0f);
}

TEST_CASE("mesh data: errors name the field, the numbers and the fix") {
    {
        MeshInput in;
        auto d = build_mesh_data(in);
        REQUIRE_FALSE(d.ok());
        CHECK(has(error_text(d.error()), "positions"));
    }
    {
        MeshInput in = quad();
        in.positions.pop_back();
        auto d = build_mesh_data(in);
        REQUIRE_FALSE(d.ok());
        CHECK(has(d.error().message, "multiple of 3"));
        CHECK(!d.error().hint.empty());
    }
    {
        MeshInput in = quad();
        in.positions[4] = std::nanf("");
        auto d = build_mesh_data(in);
        REQUIRE_FALSE(d.ok());
        CHECK(has(d.error().message, "NaN"));
        CHECK(has(d.error().message, "vertex 1"));
    }
    {
        MeshInput in = quad();
        in.uvs.pop_back();
        auto d = build_mesh_data(in);
        REQUIRE_FALSE(d.ok());
        CHECK(has(d.error().message, "uvs"));
        CHECK(has(d.error().message, "7 numbers"));
        CHECK(has(d.error().message, "4 vertices"));
        CHECK(has(d.error().message, "expected 8"));
    }
    {
        MeshInput in = quad();
        in.normals = {0, 0, 1};
        auto d = build_mesh_data(in);
        REQUIRE_FALSE(d.ok());
        CHECK(has(d.error().message, "normals"));
    }
    {
        MeshInput in = quad();
        in.indices = {0, 1, 2, 0, 2, 9};
        auto d = build_mesh_data(in);
        REQUIRE_FALSE(d.ok());
        CHECK(has(d.error().message, "entry 5"));
        CHECK(has(d.error().message, "is 9"));
        CHECK(has(d.error().message, "4 vertices"));
        CHECK(has(d.error().message, "0..3"));
    }
    {
        MeshInput in = quad();
        in.indices = {0, 1, 2, 0};
        auto d = build_mesh_data(in);
        REQUIRE_FALSE(d.ok());
        CHECK(has(d.error().message, "multiple of 3"));
    }
    {
        MeshInput in = quad();
        in.submeshes = {{MeshMaterial{}, 0, 3}, {MeshMaterial{}, 3, 6}};
        auto d = build_mesh_data(in);
        REQUIRE_FALSE(d.ok());
        CHECK(has(d.error().message, "submeshes[1]"));
        CHECK(has(d.error().message, "beyond the 6 indices"));
    }
    {
        MeshInput in = quad();
        in.submeshes = {{MeshMaterial{}, 1, 3}};
        auto d = build_mesh_data(in);
        REQUIRE_FALSE(d.ok());
        CHECK(has(d.error().message, "multiples of 3"));
    }
    {
        MeshInput in = quad();
        in.submeshes = {{MeshMaterial{}, 0, 0}};
        REQUIRE_FALSE(build_mesh_data(in).ok());
    }
}

TEST_CASE("mesh data: an update keeps what it does not name and computes normals again") {
    auto first = build_mesh_data(quad());
    REQUIRE(first.ok());
    MeshInput moved;
    moved.positions = {0, 0, 0, 1, 0, 0, 1, 0, 1, 0, 0, 1};  // the quad lies down (in the XZ plane)
    auto d = build_mesh_data(moved, &*first);
    REQUIRE(d.ok());
    CHECK(d->uvs == first->uvs);
    CHECK(d->indices == first->indices);
    CHECK(std::fabs(d->normals[1]) == doctest::Approx(1.0f));  // computed from the new positions
    CHECK(std::fabs(d->normals[2]) < 1e-4f);

    MeshInput fewer;
    fewer.positions = {0, 0, 0, 1, 0, 0, 0, 1, 0};
    auto bad = build_mesh_data(fewer, &*first);
    REQUIRE_FALSE(bad.ok());
    CHECK(has(bad.error().message, "kept from the mesh's previous data"));
}

TEST_CASE("mesh data: a mesh made without uvs can change its vertex count; given uvs must follow it") {
    MeshInput in;
    in.positions = {0, 0, 0, 1, 0, 0, 0, 1, 0};
    auto first = build_mesh_data(in);
    REQUIRE(first.ok());
    CHECK_FALSE(first->hasUvs);
    MeshInput grow;
    grow.positions = {0, 0, 0, 1, 0, 0, 0, 1, 0, 1, 1, 0, 2, 0, 0, 2, 1, 0};
    auto bigger = build_mesh_data(grow, &*first);  // indices (a soup of 3) are kept: still valid
    REQUIRE(bigger.ok());
    CHECK(bigger->uvs.size() == 12);

    MeshInput withUv = in;
    withUv.uvs = {0, 0, 1, 0, 0, 1};
    auto uvd = build_mesh_data(withUv);
    REQUIRE(uvd.ok());
    CHECK(uvd->hasUvs);
    auto bad = build_mesh_data(grow, &*uvd);
    REQUIRE_FALSE(bad.ok());
    CHECK(has(bad.error().message, "uvs"));
}

TEST_CASE("mesh data: an update that changes the indices of a mesh with several submeshes asks for submeshes") {
    MeshInput in = quad();
    in.submeshes = {{MeshMaterial{"a"}, 0, 3}, {MeshMaterial{"b"}, 3, 3}};
    auto first = build_mesh_data(in);
    REQUIRE(first.ok());
    MeshInput upd;
    upd.indices = {0, 1, 2};
    upd.hasIndices = true;
    auto d = build_mesh_data(upd, &*first);
    REQUIRE_FALSE(d.ok());
    CHECK(has(d.error().message, "submeshes"));
}

TEST_CASE("mesh store: ids, update versions, destroy and the teaching errors") {
    MeshStore store;
    auto a = store.create(quad());
    auto b = store.create(quad());
    REQUIRE(a.ok());
    REQUIRE(b.ok());
    CHECK(*a == "mesh:1");
    CHECK(*b == "mesh:2");
    CHECK(MeshStore::is_id(*a));
    CHECK_FALSE(MeshStore::is_id("mesh:"));
    CHECK_FALSE(MeshStore::is_id("mesh:x"));
    CHECK_FALSE(MeshStore::is_id("cube"));
    CHECK(store.size() == 2);

    const auto v1 = store.find(*a)->version;
    MeshInput upd;
    upd.positions = {0, 0, 0, 2, 0, 0, 2, 2, 0, 0, 2, 0};
    REQUIRE(store.update(*a, upd).ok());
    CHECK(store.find(*a)->version == v1 + 1);
    CHECK(store.find(*a)->data.bmax.x == 2);

    REQUIRE(store.destroy(*a).ok());
    CHECK(store.find(*a) == nullptr);
    auto gone = store.get(*a);
    REQUIRE_FALSE(gone.ok());
    CHECK(has(gone.error().message, "mesh:1"));
    CHECK(has(gone.error().message, "does not exist"));
    CHECK(!gone.error().hint.empty());
    CHECK_FALSE(store.update(*a, upd).ok());
    CHECK_FALSE(store.destroy(*a).ok());
    auto notId = store.get("cube");
    REQUIRE_FALSE(notId.ok());
    CHECK(has(notId.error().message, "not a procedural mesh id"));

    store.clear();  // a scene load: the ids are not handed out again
    CHECK(store.size() == 0);
    auto c = store.create(quad());
    REQUIRE(c.ok());
    CHECK(*c == "mesh:3");
}

TEST_CASE("mesh store: the world releases its meshes when the scene is cleared") {
    World w;
    auto id = w.meshes().create(quad());
    REQUIRE(id.ok());
    CHECK(w.meshes().find(*id) != nullptr);
    w.clear();
    CHECK(w.meshes().find(*id) == nullptr);
}

TEST_CASE("mesh store: the geometry follows the version, and mesh_geometry_for picks procedural ids and primitives") {
    MeshStore store;
    auto id = store.create(quad());
    REQUIRE(id.ok());
    auto g1 = store.geometry(*id);
    REQUIRE(g1);
    CHECK(g1->positions.size() == 4);
    CHECK(g1->indices.size() == 6);
    CHECK(g1->bmax.x == 1);
    MeshInput upd;
    upd.positions = {0, 0, 0, 3, 0, 0, 3, 1, 0, 0, 1, 0};
    REQUIRE(store.update(*id, upd).ok());
    auto g2 = store.geometry(*id);
    CHECK(g2->bmax.x == 3);
    CHECK(mesh_geometry_for(store, *id));
    auto cube = mesh_geometry_for(store, "cube");
    REQUIRE(cube);
    CHECK(cube->bmax.x == doctest::Approx(0.5f));
    std::string why;
    CHECK_FALSE(mesh_geometry_for(store, "mesh:99", &why));
    CHECK(has(why, "mesh:99"));
}

TEST_CASE("mesh store: a ray hits the triangles of a mesh, not its box") {
    MeshStore store;
    MeshInput
        tri;  // a triangle in the XY plane whose box is a unit square: the corner (0.9, 0.9) is in the box but not on the triangle
    tri.positions = {0, 0, 0, 1, 0, 0, 0, 1, 0};
    tri.indices = {0, 1, 2};
    tri.hasIndices = true;
    auto id = store.create(tri);
    REQUIRE(id.ok());
    auto g = store.geometry(*id);
    REQUIRE(g);
    float t = -1;
    CHECK(ray_hits_mesh(*g, {0.2f, 0.2f, 5}, {0, 0, -1}, t));
    CHECK(t == doctest::Approx(5.0f));
    CHECK(ray_hits_mesh(*g, {0.2f, 0.2f, -3}, {0, 0, 2}, t));  // from behind, with a direction that is not unit length
    CHECK(t == doctest::Approx(1.5f));
    t = -1;
    CHECK_FALSE(ray_hits_mesh(*g, {0.9f, 0.9f, 5}, {0, 0, -1}, t));
    CHECK(t == -1);
    CHECK_FALSE(ray_hits_mesh(*g, {0.2f, 0.2f, 5}, {0, 0, 1}, t));  // pointing away
}

TEST_CASE("mesh store: the limit of live meshes is a teaching error") {
    MeshStore store;
    for (std::size_t i = 0; i < kMaxProceduralMeshes; ++i) REQUIRE(store.create(quad()).ok());
    auto over = store.create(quad());
    REQUIRE_FALSE(over.ok());
    CHECK(has(over.error().message, std::to_string(kMaxProceduralMeshes).c_str()));
    CHECK(has(over.error().hint, "mesh.destroy"));
}

TEST_CASE("mesh store: the vertices and indices of all the live meshes are a budget, kept exact by create, update and "
          "destroy") {
    MeshStore store;
    store.set_budget(20, 36);  // quad() has 4 vertices and 6 indices
    std::vector<std::string> ids;
    for (int i = 0; i < 5; ++i) {
        auto r = store.create(quad());
        REQUIRE(r.ok());
        ids.push_back(r.value());
    }
    CHECK(store.total_vertices() == 20);
    CHECK(store.total_indices() == 30);
    // the sixth would be 24 vertices: refused, and nothing is counted
    auto over = store.create(quad());
    REQUIRE_FALSE(over.ok());
    CHECK(has(over.error().message, "24 vertices"));
    CHECK(has(over.error().hint, "mesh.destroy"));
    CHECK(store.total_vertices() == 20);
    CHECK(store.size() == 5);
    // an update that grows a mesh past the budget is refused and leaves the mesh as it was
    MeshInput big = quad();
    big.positions.insert(big.positions.end(), {0, 0, 5, 1, 0, 5, 1, 1, 5});
    big.indices.insert(big.indices.end(), {4, 5, 6});
    big.uvs.assign(14, 0.0f);
    const std::uint64_t version = store.find(ids[0])->version;
    auto grown = store.update(ids[0], big);
    REQUIRE_FALSE(grown.ok());
    CHECK(has(grown.error().message, "23 vertices"));
    CHECK(store.find(ids[0])->version == version);
    CHECK(store.total_vertices() == 20);
    // destroying frees the budget, a smaller update too
    REQUIRE(store.destroy(ids[1]).ok());
    CHECK(store.total_vertices() == 16);
    CHECK(store.total_indices() == 24);
    auto shrunk = store.update(ids[0], big);
    REQUIRE(shrunk.ok());
    CHECK(store.total_vertices() == 19);
    CHECK(store.total_indices() == 27);
    store.clear();
    CHECK(store.total_vertices() == 0);
    CHECK(store.total_indices() == 0);
}

TEST_CASE("mesh glb: a saved mesh loads back with its geometry, submesh materials and texture uri") {
    TempProject project;
    MeshInput in;
    in.positions = {0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 1, 0,  //
                    0, 0, 1, 1, 0, 1, 1, 1, 1, 0, 1, 1};
    in.uvs = {0, 1, 1, 1, 1, 0, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0};
    in.indices = {0, 1, 2, 0, 2, 3, 4, 5, 6, 4, 6, 7};
    in.hasIndices = true;
    in.colors = {1, 0, 0, 1, 0, 1, 0, 1, 0, 0, 1, 1, 1, 1, 1, 1, 1, 0, 0, 1, 0, 1, 0, 1, 0, 0, 1, 1, 1, 1, 1, 1};
    MeshMaterial wood;
    wood.name = "wood";
    wood.texture = "assets/textures/wood plank.png";
    wood.color = Color{0.5f, 0.25f, 0.125f, 1};
    wood.metallic = 0.1f;
    wood.roughness = 0.8f;
    MeshMaterial glass;
    glass.name = "glass";
    glass.blend = true;
    glass.doubleSided = true;
    glass.color = Color{0.2f, 0.4f, 0.8f, 0.5f};
    glass.emissive = Color{0.1f, 0.0f, 0.0f, 1};
    in.submeshes = {{wood, 0, 6}, {glass, 6, 6}};
    auto data = build_mesh_data(in);
    REQUIRE(data.ok());

    auto glb = mesh_to_glb(*data, "assets/models/two.glb");
    REQUIRE(glb.ok());
    REQUIRE(fs::write_bytes("assets/models/two.glb", glb->data(), glb->size()).ok());
    const std::string raw(glb->begin(), glb->end());
    CHECK(has(raw, "\"uri\":\"../textures/wood%20plank.png\""));
    CHECK(has(raw, "COLOR_0"));
    CHECK(has(raw, "\"alphaMode\":\"BLEND\""));

    auto names = gltf_material_names("assets/models/two.glb");
    REQUIRE(names.ok());
    REQUIRE(names->size() == 2);
    CHECK((*names)[0] == "wood");
    CHECK((*names)[1] == "glass");

    auto geo = load_mesh_geometry("assets/models/two.glb");
    REQUIRE(geo.ok());
    CHECK((*geo)->positions.size() == 16);  // the loader reads the shared vertex accessor once per primitive
    CHECK((*geo)->indices.size() == 12);
    CHECK((*geo)->positions[2].x == doctest::Approx(1));
    CHECK((*geo)->positions[2].y == doctest::Approx(1));
    CHECK((*geo)->positions[5].z == doctest::Approx(1));
    CHECK((*geo)->indices[11] == 8 + 7);
    CHECK((*geo)->bmax.y == doctest::Approx(1));
}

TEST_CASE("mesh glb: alphaMode clip is glTF MASK with its alphaCutoff, and loads back") {
    MeshInput in = quad();
    MeshMaterial leaf;
    leaf.name = "leaf";
    leaf.clip = true;
    leaf.alphaCutoff = 0.3f;
    leaf.doubleSided = true;
    in.submeshes = {{leaf, 0, 6}};
    auto data = build_mesh_data(in);
    REQUIRE(data.ok());
    auto glb = mesh_to_glb(*data, "assets/models/leaf.glb");
    REQUIRE(glb.ok());
    const std::string raw(glb->begin(), glb->end());
    CHECK(has(raw, "\"alphaMode\":\"MASK\""));
    CHECK(has(raw, "\"alphaCutoff\":0.3"));
    CHECK_FALSE(has(raw, "\"alphaMode\":\"BLEND\""));

    auto back = read_gltf_mesh_bytes(*glb, "assets/models/leaf.glb");
    REQUIRE(back.ok());
    REQUIRE(back->materials.size() == 1);
    CHECK(back->materials[0].clip);
    CHECK_FALSE(back->materials[0].blend);
    CHECK(back->materials[0].alphaCutoff == doctest::Approx(0.3f));

    // An opaque or blended material has no alphaMode MASK, and the cutoff is not kept for it.
    MeshMaterial plain;
    plain.name = "plain";
    plain.alphaCutoff = 0.9f;
    in.submeshes = {{plain, 0, 6}};
    auto data2 = build_mesh_data(in);
    REQUIRE(data2.ok());
    auto glb2 = mesh_to_glb(*data2, "assets/models/plain.glb");
    REQUIRE(glb2.ok());
    CHECK_FALSE(has(std::string(glb2->begin(), glb2->end()), "MASK"));
    auto back2 = read_gltf_mesh_bytes(*glb2, "assets/models/plain.glb");
    REQUIRE(back2.ok());
    CHECK_FALSE(back2->materials[0].clip);
}

TEST_CASE("mesh material json: alphaMode and alphaCutoff") {
    auto clip = mesh_material_from_json(Json::parse(R"({"alphaMode":"clip","alphaCutoff":0.25})"), "/materials/leaf");
    REQUIRE(clip.ok());
    CHECK(clip->clip);
    CHECK_FALSE(clip->blend);
    CHECK(clip->alphaCutoff == doctest::Approx(0.25f));
    auto dflt = mesh_material_from_json(Json::parse(R"({"alphaMode":"clip"})"), "/materials/leaf");
    REQUIRE(dflt.ok());
    CHECK(dflt->alphaCutoff == doctest::Approx(0.5f));
    auto blend = mesh_material_from_json(Json::parse(R"({"alphaMode":"blend"})"), "/materials/glass");
    REQUIRE(blend.ok());
    CHECK(blend->blend);
    CHECK_FALSE(blend->clip);
    auto opaque = mesh_material_from_json(Json::parse(R"({"alphaMode":"opaque"})"), "/materials/a");
    REQUIRE(opaque.ok());
    CHECK_FALSE(opaque->blend);
    CHECK_FALSE(opaque->clip);

    auto typo = mesh_material_from_json(Json::parse(R"({"alphaMode":"clipp"})"), "/materials/leaf");
    REQUIRE_FALSE(typo.ok());
    CHECK(has(typo.error().message, "/materials/leaf"));
    CHECK(has(typo.error().hint, "clip"));
    auto clash = mesh_material_from_json(Json::parse(R"({"alphaMode":"clip","blend":true})"), "/materials/leaf");
    REQUIRE_FALSE(clash.ok());
    CHECK(has(clash.error().message, "blend"));
    auto range = mesh_material_from_json(Json::parse(R"({"alphaMode":"clip","alphaCutoff":1.5})"), "/materials/leaf");
    REQUIRE_FALSE(range.ok());
    CHECK(has(range.error().message, "alphaCutoff"));
    auto lonely = mesh_material_from_json(Json::parse(R"({"alphaCutoff":0.2})"), "/materials/leaf");
    REQUIRE_FALSE(lonely.ok());
    CHECK(has(lonely.error().message, "alphaCutoff"));
}

TEST_CASE("mesh material json: the hair object sets the hair model and its direction") {
    auto m = mesh_material_from_json(
        Json::parse(
            R"({"hair":{"strength":0.8,"shift":0.1,"secondaryColor":[1,0.5,0.2],"flowMap":true,"rotation":90}})"),
        "/materials/hair");
    REQUIRE(m.ok());
    CHECK(m->layers.hair == doctest::Approx(0.8f));
    CHECK(m->layers.hairShift == doctest::Approx(0.1f));
    CHECK(m->layers.hairFlowMap);
    CHECK(m->layers.anisotropyRotation == doctest::Approx(1.5707964f));
    auto typo = mesh_material_from_json(Json::parse(R"({"hair":{"strenth":1}})"), "/materials/hair");
    REQUIRE_FALSE(typo.ok());
    CHECK(has(typo.error().message, "/materials/hair"));
    CHECK(has(typo.error().hint, "strength"));
    auto range = mesh_material_from_json(Json::parse(R"({"hair":{"strength":2}})"), "/materials/hair");
    REQUIRE_FALSE(range.ok());
    CHECK(has(range.error().message, "strength"));
}

TEST_CASE("mesh material json: the leaf object sets the light through leaves, and a wrong one teaches") {
    auto m = mesh_material_from_json(
        Json::parse(R"({"doubleSided":true,"leaf":{"transmission":0.5,"color":[0.7,0.9,0.3],"falloff":4}})"),
        "/materials/leaf");
    REQUIRE(m.ok());
    CHECK(m->layers.leafTransmission == doctest::Approx(0.5f));
    CHECK(m->layers.leafTransmissionColor[2] == doctest::Approx(0.3f));
    CHECK(m->layers.leafBacklightFalloff == doctest::Approx(4.0f));
    auto typo = mesh_material_from_json(Json::parse(R"({"leaf":{"transmision":1}})"), "/materials/leaf");
    REQUIRE_FALSE(typo.ok());
    CHECK(has(typo.error().message, "/materials/leaf"));
    CHECK(has(typo.error().hint, "transmission"));
    auto range = mesh_material_from_json(Json::parse(R"({"leaf":{"transmission":2}})"), "/materials/leaf");
    REQUIRE_FALSE(range.ok());
    CHECK(has(range.error().message, "leaf.transmission"));
    auto color = mesh_material_from_json(Json::parse(R"({"leaf":{"color":[1,1]}})"), "/materials/leaf");
    REQUIRE_FALSE(color.ok());
    CHECK(has(color.error().message, "leaf.color"));
}

TEST_CASE("mesh glb: a run-time texture cannot be saved, and the error says what to use instead") {
    MeshInput in = quad();
    MeshMaterial m;
    m.name = "live";
    m.texture = "runtime:3";
    in.submeshes = {{m, 0, 6}};
    auto data = build_mesh_data(in);
    REQUIRE(data.ok());
    auto glb = mesh_to_glb(*data, "assets/models/x.glb");
    REQUIRE_FALSE(glb.ok());
    CHECK(has(glb.error().message, "runtime:3"));
    CHECK(has(glb.error().hint, "project-relative"));
}

namespace {
// A flat grid of n x n quads in XZ whose wind data grows with x (r) and z (g), b = 0.5, a = 0.25.
MeshInput wind_grid(int n) {
    MeshInput in;
    for (int z = 0; z <= n; ++z)
        for (int x = 0; x <= n; ++x) {
            const float fx = float(x) / float(n), fz = float(z) / float(n);
            in.positions.insert(in.positions.end(), {fx, 0, fz});
            in.normals.insert(in.normals.end(), {0, 1, 0});
            in.uvs.insert(in.uvs.end(), {fx, fz});
            in.windData.insert(in.windData.end(), {fx, fz, 0.5f, 0.25f});
        }
    for (int z = 0; z < n; ++z)
        for (int x = 0; x < n; ++x) {
            const std::uint32_t a = std::uint32_t(z * (n + 1) + x), b = a + 1, c = a + std::uint32_t(n + 1), d = c + 1;
            in.indices.insert(in.indices.end(), {a, c, b, b, c, d});
        }
    in.hasIndices = true;
    return in;
}
}  // namespace

TEST_CASE("mesh glb: windData is saved as COLOR_1 and read back; a mesh without it has no COLOR_1") {
    auto data = build_mesh_data(wind_grid(2));
    REQUIRE(data.ok());
    REQUIRE(data->windData.size() == data->vertex_count() * 4);
    auto glb = mesh_to_glb(*data, "assets/models/tree.glb");
    REQUIRE(glb.ok());
    CHECK(has(std::string(glb->begin(), glb->end()), "\"COLOR_1\""));
    auto back = read_gltf_mesh_bytes(*glb, "assets/models/tree.glb");
    REQUIRE(back.ok());
    REQUIRE(back->data.windData.size() == data->windData.size());
    for (std::size_t i = 0; i < data->windData.size(); ++i)
        CHECK(back->data.windData[i] == doctest::Approx(data->windData[i]));

    auto plain = build_mesh_data(quad());
    REQUIRE(plain.ok());
    CHECK(plain->windData.empty());
    auto glb2 = mesh_to_glb(*plain, "assets/models/plain.glb");
    REQUIRE(glb2.ok());
    CHECK_FALSE(has(std::string(glb2->begin(), glb2->end()), "COLOR_1"));
    auto back2 = read_gltf_mesh_bytes(*glb2, "assets/models/plain.glb");
    REQUIRE(back2.ok());
    CHECK(back2->data.windData.empty());

    MeshInput bad = wind_grid(1);
    bad.windData.pop_back();
    auto e = build_mesh_data(bad);
    REQUIRE_FALSE(e.ok());
    CHECK(e.error().message.find("windData") != std::string::npos);
}

TEST_CASE("mesh windData: kept by merge and LOD reduction") {
    auto data = build_mesh_data(wind_grid(12));
    REQUIRE(data.ok());
    auto merged = model_merge_by_material(*data);
    REQUIRE(merged.ok());
    REQUIRE(merged->windData.size() == merged->vertex_count() * 4);
    // a merge only reorders and welds identical vertices: every vertex keeps the wind data of its place (r = x, g = z)
    for (std::size_t v = 0; v < merged->vertex_count(); ++v) {
        CHECK(merged->windData[v * 4] == doctest::Approx(merged->positions[v * 3]));
        CHECK(merged->windData[v * 4 + 1] == doctest::Approx(merged->positions[v * 3 + 2]));
        CHECK(merged->windData[v * 4 + 3] == doctest::Approx(0.25f));
    }
    ModelLodSpec spec;
    spec.ratio = 0.5;
    spec.lockBorder = false;
    auto lod = model_make_lod(*merged, spec);
    REQUIRE(lod.ok());
    CHECK(lod->triangle_count() < merged->triangle_count());
    REQUIRE(lod->windData.size() == lod->vertex_count() * 4);
    for (std::size_t v = 0; v < lod->vertex_count(); ++v) {
        // weighed like the colours: the data of a survivor stays in 0..1 and follows the surface
        CHECK(lod->windData[v * 4] == doctest::Approx(lod->positions[v * 3]).epsilon(0.02));
        CHECK(lod->windData[v * 4 + 3] == doctest::Approx(0.25f).epsilon(0.05));
    }
}

TEST_CASE("mesh data: a second uv set (lightmap uvs) is checked, kept by an update and written as TEXCOORD_1") {
    MeshInput in = quad();
    in.uvs1 = {0, 0, 0.5f, 0, 0.5f, 0.5f, 0, 0.5f};
    auto data = build_mesh_data(in);
    REQUIRE_MESSAGE(data.ok(), data.error().message);
    CHECK(data->uvs1.size() == 8);
    auto glb = mesh_to_glb(*data, "assets/models/lm.glb");
    REQUIRE(glb.ok());
    CHECK(has(std::string(glb->begin(), glb->end()), "\"TEXCOORD_1\""));
    // An update that names no uvs1 keeps them while the vertex count is the same.
    MeshInput upd = quad();
    auto again = build_mesh_data(upd, &*data);
    REQUIRE(again.ok());
    CHECK(again->uvs1 == data->uvs1);
    // No second set, no attribute.
    auto plain = build_mesh_data(quad());
    REQUIRE(plain.ok());
    auto glb2 = mesh_to_glb(*plain, "assets/models/plain.glb");
    REQUIRE(glb2.ok());
    CHECK_FALSE(has(std::string(glb2->begin(), glb2->end()), "TEXCOORD_1"));
    // A wrong count names the field and the numbers.
    MeshInput bad = quad();
    bad.uvs1 = {0, 0, 1, 1};
    auto r = build_mesh_data(bad);
    REQUIRE_FALSE(r.ok());
    CHECK(has(error_text(r.error()), "uvs1"));
}

TEST_CASE("mesh glb: a material without the other maps writes the same file as before they existed") {
    MeshInput in = quad();
    MeshMaterial wood;
    wood.name = "wood";
    wood.texture = "assets/textures/wood plank.png";
    wood.color = Color{0.5f, 0.25f, 0.125f, 1};
    wood.metallic = 0.5f;
    wood.emissive = Color{0.25f, 0.0f, 0.0f, 1};
    wood.doubleSided = true;
    MeshMaterial plain;
    plain.name = "plain";
    in.submeshes = {{wood, 0, 3}, {plain, 3, 3}};
    auto data = build_mesh_data(in);
    REQUIRE(data.ok());
    auto glb = mesh_to_glb(*data, "assets/models/same.glb");
    REQUIRE(glb.ok());
    std::uint32_t length = 0;
    std::memcpy(&length, glb->data() + 12, sizeof length);
    std::string json(glb->begin() + 20, glb->begin() + 20 + std::ptrdiff_t(length));
    while (!json.empty() && json.back() == ' ') json.pop_back();
    // the JSON chunk the writer made before MeshMaterial had more maps than the base color one
    CHECK(json ==
          R"({"asset":{"version":"2.0","generator":"FactorIA mesh.save"},"scene":0,"scenes":[{"nodes":[0]}],"node)"
          R"(s":[{"mesh":0,"name":"mesh"}],"meshes":[{"name":"mesh","primitives":[{"attributes":{"POSITION":0,"NO)"
          R"(RMAL":1,"TEXCOORD_0":2,"TANGENT":3},"indices":4,"material":0,"mode":4},{"attributes":{"POSITION":0,")"
          R"(NORMAL":1,"TEXCOORD_0":2,"TANGENT":3},"indices":5,"material":1,"mode":4}]}],"materials":[{"pbrMetall)"
          R"(icRoughness":{"baseColorFactor":[0.5,0.25,0.125,1.0],"metallicFactor":0.5,"roughnessFactor":0.600000)"
          R"(0238418579,"baseColorTexture":{"index":0}},"name":"wood","emissiveFactor":[0.25,0.0,0.0],"doubleSide)"
          R"(d":true},{"pbrMetallicRoughness":{"baseColorFactor":[1.0,1.0,1.0,1.0],"metallicFactor":0.0,"roughnes)"
          R"(sFactor":0.6000000238418579},"name":"plain"}],"buffers":[{"byteLength":216}],"bufferViews":[{"buffer)"
          R"(":0,"byteOffset":0,"byteLength":48,"target":34962},{"buffer":0,"byteOffset":48,"byteLength":48,"targ)"
          R"(et":34962},{"buffer":0,"byteOffset":96,"byteLength":32,"target":34962},{"buffer":0,"byteOffset":128,)"
          R"("byteLength":64,"target":34962},{"buffer":0,"byteOffset":192,"byteLength":24,"target":34963}],"acces)"
          R"(sors":[{"bufferView":0,"byteOffset":0,"componentType":5126,"count":4,"type":"VEC3","min":[0.0,0.0,0.)"
          R"(0],"max":[1.0,1.0,0.0]},{"bufferView":1,"byteOffset":0,"componentType":5126,"count":4,"type":"VEC3"})"
          R"(,{"bufferView":2,"byteOffset":0,"componentType":5126,"count":4,"type":"VEC2"},{"bufferView":3,"byteO)"
          R"(ffset":0,"componentType":5126,"count":4,"type":"VEC4"},{"bufferView":4,"byteOffset":0,"componentType)"
          R"(":5125,"count":3,"type":"SCALAR"},{"bufferView":4,"byteOffset":12,"componentType":5125,"count":3,"ty)"
          R"(pe":"SCALAR"}],"images":[{"uri":"../textures/wood%20plank.png"}],"textures":[{"source":0}]})");
}

namespace {

std::string glb_json(const std::vector<std::uint8_t>& glb) {
    std::uint32_t length = 0;
    std::memcpy(&length, glb.data() + 12, sizeof length);
    return std::string(glb.begin() + 20, glb.begin() + 20 + std::ptrdiff_t(length));
}

// The same .glb with another JSON chunk.
std::vector<std::uint8_t> with_json(const std::vector<std::uint8_t>& glb, std::string json) {
    std::uint32_t old = 0;
    std::memcpy(&old, glb.data() + 12, sizeof old);
    while (json.size() % 4) json += ' ';
    std::vector<std::uint8_t> out(glb.begin(), glb.begin() + 20);
    out.insert(out.end(), json.begin(), json.end());
    out.insert(out.end(), glb.begin() + 20 + std::ptrdiff_t(old), glb.end());
    const std::uint32_t length = std::uint32_t(json.size()), total = std::uint32_t(out.size());
    std::memcpy(out.data() + 8, &total, sizeof total);
    std::memcpy(out.data() + 12, &length, sizeof length);
    return out;
}

MeshMaterial mapped_material() {
    MeshMaterial m;
    m.name = "metal";
    m.texture = "assets/textures/color.png";
    m.metalRoughTexture = "assets/textures/orm.png";
    m.normalTexture = "assets/textures/normal.png";
    m.normalScale = 0.5f;
    m.occlusionTexture = "assets/textures/orm.png";
    m.occlusionStrength = 0.75f;
    m.emissiveTexture = "assets/textures/glow.png";
    m.emissive = Color{1, 0.5f, 0.25f, 1};
    return m;
}

}  // namespace

TEST_CASE("mesh glb: the other maps of a material come back, a picture shared by two of them written once") {
    MeshInput in = quad();
    in.submeshes = {{mapped_material(), 0, 6}};
    auto data = build_mesh_data(in);
    REQUIRE(data.ok());
    auto glb = mesh_to_glb(*data, "assets/models/maps.glb");
    REQUIRE(glb.ok());
    const Json json = Json::parse(glb_json(*glb));
    CHECK(json.at("images").size() == 4);  // color, orm (occlusion and metal-rough), normal, glow
    CHECK(json.at("textures").size() == 4);
    const Json& m = json.at("materials").at(0);
    CHECK(m.at("occlusionTexture").at("index") ==
          m.at("pbrMetallicRoughness").at("metallicRoughnessTexture").at("index"));
    CHECK(m.at("pbrMetallicRoughness").at("metallicFactor") == 1.0);
    CHECK(m.at("pbrMetallicRoughness").at("roughnessFactor") == 1.0);

    auto back = read_gltf_mesh_bytes(*glb, "assets/models/maps.glb");
    REQUIRE(back.ok());
    CHECK(back->warnings.empty());
    REQUIRE(back->data.submeshes.size() == 1);
    const MeshMaterial& got = back->data.submeshes[0].material;
    for (MeshMap map : kMeshMaps) CHECK(mesh_map_path(got, map) == mesh_map_path(mapped_material(), map));
    CHECK(got.normalScale == 0.5f);
    CHECK(got.occlusionStrength == 0.75f);
    CHECK(got.emissive == mapped_material().emissive);
    CHECK(same_mesh_maps(got, mapped_material()));
    MeshMaterial other = got;
    other.occlusionStrength = 1.0f;
    CHECK_FALSE(same_mesh_maps(got, other));
    clear_mesh_textures(other);
    for (MeshMap map : kMeshMaps) CHECK(mesh_map_path(other, map).empty());
    CHECK(other.emissive == Color{0, 0, 0, 1});  // it came with the emissive map
}

TEST_CASE("mesh glb: pictures inside the file are returned once each, with every map that uses them") {
    MeshInput in = quad();
    in.submeshes = {{mapped_material(), 0, 6}};
    auto data = build_mesh_data(in);
    REQUIRE(data.ok());
    auto glb = mesh_to_glb(*data, "assets/models/maps.glb");
    REQUIRE(glb.ok());
    std::string json = glb_json(*glb);
    const std::string uri = "../textures/orm.png";
    REQUIRE(has(json, uri.c_str()));
    json.replace(json.find(uri), uri.size(), "data:image/png;base64,AAECAw==");
    auto back = read_gltf_mesh_bytes(with_json(*glb, json), "assets/models/maps.glb");
    REQUIRE(back.ok());
    REQUIRE(back->embedded.size() == 1);
    const GltfEmbeddedImage& image = back->embedded[0];
    CHECK(image.maps == std::vector<MeshMap>{MeshMap::MetalRough, MeshMap::Occlusion});
    CHECK_FALSE(image.is(MeshMap::BaseColor));
    CHECK(image.extension == "png");
    CHECK(image.bytes == std::vector<std::uint8_t>{0, 1, 2, 3});
    set_gltf_image_path(*back, image, "assets/models/maps.tex1_mr.png");
    for (const MeshMaterial* m : {&back->materials[0], &back->data.submeshes[0].material}) {
        CHECK(m->metalRoughTexture == "assets/models/maps.tex1_mr.png");
        CHECK(m->occlusionTexture == "assets/models/maps.tex1_mr.png");
        CHECK(m->texture == "assets/textures/color.png");
    }
}

TEST_CASE("mesh glb: an absolute picture path is outside the project, also for a .glb in the project's root") {
    MeshInput in = quad();
    in.submeshes = {{mapped_material(), 0, 6}};
    auto data = build_mesh_data(in);
    REQUIRE(data.ok());
    auto glb = mesh_to_glb(*data, "maps.glb");
    REQUIRE(glb.ok());
    const std::string uri = "\"assets/textures/normal.png\"";
    for (const char* bad : {"\"/home/me/normal.png\"", "\"C:/me/normal.png\"", "\"%2Fhome/normal.png\""}) {
        CAPTURE(bad);
        std::string json = glb_json(*glb);
        REQUIRE(has(json, uri.c_str()));
        json.replace(json.find(uri), uri.size(), bad);
        auto back = read_gltf_mesh_bytes(with_json(*glb, json), "maps.glb");
        REQUIRE(back.ok());
        CHECK(back->data.submeshes[0].material.normalTexture.empty());
        REQUIRE(back->warnings.size() == 1);
        CHECK(has(back->warnings[0], "outside the project"));
    }
}

TEST_CASE("mesh materials: the other maps are read from a document material and refused in a procedural mesh") {
    auto ok = mesh_material_from_json(
        Json::parse(R"({"emissiveTexture":"a.png","normalTexture":"n.png","normalScale":2})"), "material 'm'");
    REQUIRE(ok.ok());
    CHECK(ok->emissive == Color{1, 1, 1, 1});  // no `emissive`: the map shows as it is
    CHECK(ok->normalScale == 2.0f);
    auto black = mesh_material_from_json(Json::parse(R"({"emissiveTexture":"a.png","emissive":[0,0,0]})"), "m");
    REQUIRE(black.ok());
    CHECK(black->emissive == Color{0, 0, 0, 1});
    for (const char* bad : {R"({"normalScale":1})", R"({"occlusionStrength":0.5})",
                            R"({"occlusionTexture":"o.png","occlusionStrength":1.5})"}) {
        CAPTURE(bad);
        CHECK_FALSE(mesh_material_from_json(Json::parse(bad), "material 'm'").ok());
    }

    Json args = Json::parse(R"({"positions":[0,0,0,1,0,0,0,1,0],"indices":[0,1,2],
                                "submeshes":[{"material":{"normalTexture":"n.png"}}]})");
    auto refused = mesh_input_from_json(args);
    REQUIRE_FALSE(refused.ok());
    CHECK(has(refused.error().message, "normalTexture"));
}

TEST_CASE("mesh glb: quads are kept by the writer, the reader and a document that is one mesh node") {
    TempProject project;
    MeshInput in = quad();
    MeshSubmesh sm{{}, 0, 6};
    sm.quads = true;
    in.submeshes = {sm};
    auto data = build_mesh_data(in);
    REQUIRE(data.ok());
    CHECK(data->submeshes[0].quads);
    auto glb = mesh_to_glb(*data, "assets/models/tile.glb");
    REQUIRE(glb.ok());
    CHECK(has(std::string(glb->begin(), glb->end()), "\"quads\":true"));
    auto back = read_gltf_mesh_bytes(*glb, "assets/models/tile.glb");
    REQUIRE(back.ok());
    CHECK(back->data.submeshes[0].quads);

    // triangles that are no longer pairs are not said to be quads
    data->indices = {0, 1, 2, 2, 3, 0};
    auto turned = mesh_to_glb(*data, "assets/models/turned.glb");
    REQUIRE(turned.ok());
    CHECK_FALSE(has(std::string(turned->begin(), turned->end()), "\"quads\""));
    const std::vector<float> at = data->positions;
    CHECK_FALSE(triangles_are_quad_pairs(at, data->indices, 0, 6));
    CHECK_FALSE(triangles_are_quad_pairs(at, data->indices, 0, 3));
    CHECK_FALSE(triangles_are_quad_pairs(at, data->indices, 3, 6));  // past the end

    REQUIRE(fs::write_bytes("assets/models/tile.glb", glb->data(), glb->size()).ok());
    const auto built = [](const char* nodes) {
        auto doc = parse_model_doc(Json::parse(std::string(R"({"format":"factoria.model/1","nodes":[)") + nodes + "]}"),
                                   "assets/models/doc.model.json");
        REQUIRE(doc.ok());
        auto made = evaluate_model(*doc);
        REQUIRE(made.ok());
        return std::move(made->data);
    };
    const std::string mesh = R"({"op":"mesh","source":"assets/models/tile.glb"})";
    CHECK(built(mesh.c_str()).submeshes[0].quads);
    const std::string two = mesh + R"(,{"op":"box","size":[1,1,1],"position":[3,0,0]})";
    for (const MeshSubmesh& s : built(two.c_str()).submeshes) CHECK_FALSE(s.quads);
}
