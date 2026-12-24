// mesh_to_glb's bytes for one mesh that uses everything it writes. The input is exact literals and the writer does no
// arithmetic on them, so the file is the same on every platform: a changed hash means the output changed.
#include <doctest.h>

#include <vector>

#include "fa/core/hash.h"
#include "fa/scene/mesh_store.h"

using namespace fa;

TEST_CASE("mesh_to_glb: the bytes of a mesh with every attribute, material and morph are pinned") {
    MeshData d;
    d.positions = {0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 1, 0, 2, 0, 0, 2, 1, 0};
    for (int i = 0; i < 6; ++i) {
        d.normals.insert(d.normals.end(), {0, 0, 1});
        d.tangents.insert(d.tangents.end(), {1, 0, 0, 1});
        d.uvs.insert(d.uvs.end(), {0.25f, 0.5f});
        d.uvs1.insert(d.uvs1.end(), {0.75f, 0.125f});
        d.colors.insert(d.colors.end(), {1, 0.5f, 0.25f, 1});
        d.windData.insert(d.windData.end(), {0.5f, 0.25f, 0, 1});
    }
    d.indices = {0, 1, 2, 0, 2, 3, 1, 4, 5, 1, 5, 2};
    d.bmin = {0, 0, 0};
    d.bmax = {2, 1, 0};

    MeshMaterial all;
    all.name = "all";
    all.color = {0.5f, 0.25f, 1, 0.75f};
    all.texture = "assets/tex/a b.png";
    all.metalRoughTexture = "assets/tex/orm.png";
    all.normalTexture = "assets/tex/n.png";
    all.occlusionTexture = "assets/tex/orm.png";
    all.emissiveTexture = "assets/models/e.png";
    all.emissive = {1, 0.5f, 0, 1};
    all.roughness = 0.5f;
    all.normalScale = 0.5f;
    all.occlusionStrength = 0.75f;
    all.doubleSided = true;
    all.clip = true;
    all.alphaCutoff = 0.25f;
    all.layers.clearcoat = 0.5f;
    all.layers.clearcoatRoughness = 0.25f;
    all.layers.sheenColor = {0.5f, 0.25f, 0.125f};
    all.layers.anisotropy = 0.5f;
    all.layers.specular = 0.75f;
    all.layers.transmission = 0.25f;
    all.layers.thickness = 2.0f;
    all.layers.attenuationDistance = 4.0f;
    all.layers.ior = 1.25f;
    all.layers.hair = 0.5f;
    all.layers.leafTransmission = 0.25f;
    MeshMaterial glass;
    glass.name = "glass";
    glass.blend = true;
    d.submeshes = {{all, 0, 6, "left", true}, {glass, 6, 6, "", false}};

    MeshMorphs morphs;
    MeshMorphTarget sparse{"sparse", std::vector<float>(18, 0.0f), std::vector<float>(18, 0.0f), {}, 0.25f};
    sparse.positions[5 * 3 + 2] = 0.5f;
    sparse.normals[5 * 3] = 0.25f;
    MeshMorphTarget dense{"dense", std::vector<float>(18, 0.5f), {}, std::vector<float>(18, 0.25f), 0.0f};
    morphs.targets = {sparse, dense};

    const auto glb = mesh_to_glb(d, "assets/models/all.glb", &morphs);
    REQUIRE(glb.ok());
    CHECK(sha256_hex(glb->data(), glb->size()) == "537d71c5be3f4af51ccc126766d1c17ccaa2cb3d2061923ccc396a23b63ba6f9");
}
