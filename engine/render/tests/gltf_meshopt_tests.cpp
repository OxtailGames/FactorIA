// A glTF with EXT_meshopt_compression and KHR_mesh_quantization (M88.4) through the renderer's decoder: the corpus file of the glTF fuzz
// target is a cube of normalised 16-bit positions and UVs and octahedral-filtered normals stored as four normalised bytes (VEC4), which
// the node (scale 2, translation 10 -2 3) places. No GPU needed.
#include "test_util.h"

#include <cmath>
#include <filesystem>
#include <fstream>
#include <iterator>
#include <string>
#include <vector>

#include "fa_test_paths.h"
#include "render_internal.h"

using namespace fa;
using namespace fa::test;

TEST_CASE("decode_gltf: a compressed, quantised cube has its positions placed, its normals read as xyz and its UVs in 0..1") {
    std::ifstream in(std::filesystem::path(FA_REPO_ROOT) / "tools/fuzz/corpus/gltf/meshopt_quantised_cube.glb", std::ios::binary);
    REQUIRE(in.good());
    const std::vector<std::uint8_t> bytes((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());

    fa::render::PreparedMesh mesh;
    std::string error;
    const bool ok = fa::render::decode_gltf("assets/cube.glb", bytes.data(), bytes.size(), mesh, error);
    INFO(error);
    REQUIRE(ok);
    REQUIRE(mesh.parts.size() == 1);
    const auto& part = mesh.parts[0];
    REQUIRE(part.verts.size() == 8);
    CHECK(part.idx.size() == 36);
    for (std::size_t i = 0; i < 8; ++i) {
        const auto& v = part.verts[i];
        const float cx = (i & 1) ? 1.0f : -1.0f, cy = (i & 2) ? 1.0f : -1.0f, cz = (i & 4) ? 1.0f : -1.0f;
        INFO("corner " << i);
        CHECK(v.px == doctest::Approx(cx * 2.0f + 10.0f).epsilon(1e-4));
        CHECK(v.py == doctest::Approx(cy * 2.0f - 2.0f).epsilon(1e-4));
        CHECK(v.pz == doctest::Approx(cz * 2.0f + 3.0f).epsilon(1e-4));
        CHECK(std::fabs(v.nx - cx * 0.57735027f) < 0.03f);
        CHECK(std::fabs(v.ny - cy * 0.57735027f) < 0.03f);
        CHECK(std::fabs(v.nz - cz * 0.57735027f) < 0.03f);
        CHECK(v.u == doctest::Approx(float(i & 1)).epsilon(1e-4));
        CHECK(v.v == doctest::Approx(float((i >> 1) & 1)).epsilon(1e-4));
    }
    CHECK(mesh.bmin.x == doctest::Approx(8.0f).epsilon(1e-4));
    CHECK(mesh.bmax.z == doctest::Approx(5.0f).epsilon(1e-4));

    // The same file cut short is refused, naming the file.
    fa::render::PreparedMesh cut;
    error.clear();
    CHECK_FALSE(fa::render::decode_gltf("assets/cube.glb", bytes.data(), bytes.size() / 2, cut, error));
    CHECK(error.find("assets/cube.glb") != std::string::npos);
}
