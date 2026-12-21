#include <doctest.h>

#include <cmath>

#include "fa/scene/voxel_from_model.h"

using namespace fa;

namespace {

// An axis-aligned box as 12 triangles, appended to `m` with the submesh material index `mat`.
void add_box(MeshData& m, Vec3 lo, Vec3 hi, const Color& color, const std::string& name) {
    const std::uint32_t base = std::uint32_t(m.vertex_count());
    for (int i = 0; i < 8; ++i) {
        m.positions.push_back((i & 1) ? hi.x : lo.x);
        m.positions.push_back((i & 2) ? hi.y : lo.y);
        m.positions.push_back((i & 4) ? hi.z : lo.z);
        m.uvs.push_back(0);
        m.uvs.push_back(0);
    }
    static const int quads[6][4] = {{0, 1, 3, 2}, {4, 6, 7, 5}, {0, 4, 5, 1}, {2, 3, 7, 6}, {0, 2, 6, 4}, {1, 5, 7, 3}};
    MeshSubmesh s;
    s.material.name = name;
    s.material.color = color;
    s.start = std::uint32_t(m.indices.size());
    for (const auto& q : quads) {
        for (int k : {0, 1, 2, 0, 2, 3}) m.indices.push_back(base + std::uint32_t(q[k]));
    }
    s.count = std::uint32_t(m.indices.size()) - s.start;
    m.submeshes.push_back(s);
}

MeshData unit_cube() {
    MeshData m;
    add_box(m, {0, 0, 0}, {1, 1, 1}, Color(1, 0, 0), "red");
    return m;
}

MeshData uv_sphere(float radius, int rings, int segs) {
    MeshData m;
    for (int r = 0; r <= rings; ++r)
        for (int s = 0; s < segs; ++s) {
            const double th = 3.14159265358979 * r / rings, ph = 2 * 3.14159265358979 * s / segs;
            m.positions.push_back(float(radius * std::sin(th) * std::cos(ph)));
            m.positions.push_back(float(radius * std::cos(th)));
            m.positions.push_back(float(radius * std::sin(th) * std::sin(ph)));
            m.uvs.push_back(0);
            m.uvs.push_back(0);
        }
    for (int r = 0; r < rings; ++r)
        for (int s = 0; s < segs; ++s) {
            const std::uint32_t a = std::uint32_t(r * segs + s), b = std::uint32_t(r * segs + (s + 1) % segs);
            const std::uint32_t c = a + std::uint32_t(segs), d = b + std::uint32_t(segs);
            for (std::uint32_t i : {a, c, b, b, c, d}) m.indices.push_back(i);
        }
    MeshSubmesh sm;
    sm.count = kSubmeshToEnd;
    m.submeshes.push_back(sm);
    return m;
}

VoxelizeResult run(const MeshData& m, VoxelizeOptions o, std::map<std::string, std::shared_ptr<const Image>> tex = {}) {
    auto in = voxelize_input_from_mesh(m, tex);
    REQUIRE(in.ok());
    auto r = voxelize(in.value(), o);
    REQUIRE(r.ok());
    return std::move(r.value());
}

VoxelizeOptions res(int n, bool solid = true) {
    VoxelizeOptions o;
    o.resolution = n;
    o.solid = solid;
    return o;
}

}  // namespace

TEST_CASE("voxel_from_model: a unit cube, shell and solid") {
    const MeshData cube = unit_cube();
    auto shell = run(cube, res(4, false));
    CHECK(shell.grid.sx == 4);
    CHECK(shell.grid.sy == 4);
    CHECK(shell.grid.sz == 4);
    CHECK(shell.grid.filled() == 56);
    CHECK(shell.grid.get(1, 1, 1) == 0);
    CHECK(shell.grid.get(0, 0, 0) != 0);
    CHECK(shell.voxelSize == doctest::Approx(0.25f));
    CHECK(shell.stats.triangles == 12);
    CHECK(shell.stats.filledCells == 56);
    CHECK(shell.stats.colorsUsed == 1);
    auto solid = run(cube, res(4));
    CHECK(solid.grid.filled() == 64);
    CHECK(solid.palette[solid.grid.get(1, 2, 1)] == VoxelColor{255, 0, 0, 255});
    // by cell size
    VoxelizeOptions o;
    o.voxelSize = 0.25f;
    CHECK(run(cube, o).grid.filled() == 64);
}

TEST_CASE("voxel_from_model: a sphere is symmetric and about its volume") {
    const MeshData s = uv_sphere(1.0f, 24, 48);
    auto r = run(s, res(16));
    const VoxelGrid& g = r.grid;
    REQUIRE(g.sx == 16);
    const double expect = 4.0 / 3.0 * 3.14159265 * std::pow(8.0, 3);  // radius 8 cells
    CHECK(double(g.filled()) > expect * 0.8);
    CHECK(double(g.filled()) < expect * 1.35);
    CHECK(g.get(8, 8, 8) != 0);
    CHECK(g.get(0, 0, 0) == 0);
    int asym = 0;
    for (int y = 0; y < g.sy; ++y)
        for (int z = 0; z < g.sz; ++z)
            for (int x = 0; x < g.sx; ++x)
                if ((g.get(x, y, z) != 0) != (g.get(g.sx - 1 - x, y, g.sz - 1 - z) != 0)) ++asym;
    CHECK(asym <= 8);  // the mesh is not exactly symmetric under a mirror of the grid (float rounding on the border)
}

TEST_CASE("voxel_from_model: two materials give two palette entries") {
    MeshData m;
    add_box(m, {0, 0, 0}, {1, 1, 1}, Color(1, 0, 0), "red");
    add_box(m, {1, 0, 0}, {2, 1, 1}, Color(0, 0, 1), "blue");
    auto r = run(m, res(4));
    CHECK(r.grid.sx == 4);
    CHECK(r.grid.sy == 2);
    CHECK(r.stats.colorsUsed == 2);
    const auto left = r.grid.get(0, 0, 0), right = r.grid.get(3, 1, 1);
    CHECK(left != 0);
    CHECK(right != 0);
    CHECK(left != right);
    CHECK(r.palette[left] == VoxelColor{255, 0, 0, 255});
    CHECK(r.palette[right] == VoxelColor{0, 0, 255, 255});
    CHECK(r.palette[0].a == 0);
    CHECK(r.palette[3].a == 0);
}

namespace {
MeshData textured_quad() {
    MeshData m;
    // a quad in the XY plane, uv (x, 1 - y)
    const float p[4][2] = {{0, 0}, {1, 0}, {1, 1}, {0, 1}};
    for (auto& v : p) {
        m.positions.insert(m.positions.end(), {v[0], v[1], 0.0f});
        m.uvs.insert(m.uvs.end(), {v[0], 1 - v[1]});
    }
    m.indices = {0, 1, 2, 0, 2, 3};
    MeshSubmesh s;
    s.material.texture = "t.png";
    s.count = kSubmeshToEnd;
    m.submeshes.push_back(s);
    return m;
}
std::shared_ptr<Image> tex2x2() {
    auto img = std::make_shared<Image>();
    img->width = img->height = 2;
    img->rgba = {255, 0, 0,   255, 0,   255, 0,   255,   // top row: red, green
                 0,   0, 255, 255, 255, 255, 255, 255};  // bottom row: blue, white
    return img;
}
}  // namespace

TEST_CASE("voxel_from_model: a textured quad samples the right texels") {
    const MeshData q = textured_quad();
    CHECK(voxelize_texture_paths(q) == std::vector<std::string>{"t.png"});
    auto r = run(q, res(2), {{"t.png", tex2x2()}});
    REQUIRE(r.grid.sx == 2);
    REQUIRE(r.grid.sy == 2);
    REQUIRE(r.grid.sz == 1);
    auto col = [&](int x, int y) { return r.palette[r.grid.get(x, y, 0)]; };
    CHECK(col(0, 1) == VoxelColor{255, 0, 0, 255});
    CHECK(col(1, 1) == VoxelColor{0, 255, 0, 255});
    CHECK(col(0, 0) == VoxelColor{0, 0, 255, 255});
    CHECK(col(1, 0) == VoxelColor{255, 255, 255, 255});
    // maxColors 2 on this 4-colour mesh
    VoxelizeOptions o = res(2);
    o.maxColors = 2;
    auto two = run(q, o, {{"t.png", tex2x2()}});
    CHECK(two.stats.colorsUsed == 2);
    CHECK(two.palette[1].a == 255);
    CHECK(two.palette[2].a == 255);
    CHECK(two.palette[3].a == 0);
    for (std::uint8_t c : two.grid.cells) CHECK(c <= 2);
    // a fixed palette
    VoxelizeOptions f = res(2);
    VoxelPalette pal{};
    for (auto& c : pal) c.a = 0;
    pal[7] = {250, 10, 10, 255};
    pal[9] = {10, 10, 250, 255};
    f.palette = pal;
    auto fx = run(q, f, {{"t.png", tex2x2()}});
    CHECK(fx.palette == pal);
    CHECK(fx.grid.get(0, 1, 0) == 7);
    CHECK(fx.grid.get(0, 0, 0) == 9);
}

TEST_CASE("voxel_from_model: vertex colours multiply") {
    MeshData m = textured_quad();
    m.submeshes[0].material.texture.clear();
    m.submeshes[0].material.color = Color(0.5f, 1, 1);
    for (int i = 0; i < 4; ++i) m.colors.insert(m.colors.end(), {1.0f, 1.0f, 0.0f, 1.0f});
    auto r = run(m, res(2));
    CHECK(r.palette[r.grid.get(0, 0, 0)] == VoxelColor{128, 255, 0, 255});
}

TEST_CASE("voxel_from_model: bad arguments and caps are refused before allocating") {
    auto in = voxelize_input_from_mesh(unit_cube());
    REQUIRE(in.ok());
    VoxelizeOptions both = res(4);
    both.voxelSize = 0.25f;
    auto r = voxelize(in.value(), both);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/resolution") != std::string::npos);
    CHECK(r.error().message.find("/voxelSize") != std::string::npos);
    CHECK_FALSE(voxelize(in.value(), VoxelizeOptions{}).ok());
    CHECK_FALSE(voxelize(in.value(), res(0)).ok());
    CHECK_FALSE(voxelize(in.value(), res(kVoxelMaxSide + 1)).ok());
    VoxelizeOptions tiny;
    tiny.voxelSize = 1e-6f;
    CHECK_FALSE(voxelize(in.value(), tiny).ok());
    VoxelizeOptions mc = res(4);
    mc.maxColors = 256;
    CHECK_FALSE(voxelize(in.value(), mc).ok());
    // a 1024^3 grid is over kVoxelMaxCells
    CHECK_FALSE(voxelize(in.value(), res(1024)).ok());
    VoxelizeInput empty;
    CHECK_FALSE(voxelize(empty, res(4)).ok());
    MeshData bad = unit_cube();
    bad.indices[0] = 99;
    CHECK_FALSE(voxelize_input_from_mesh(bad).ok());
}

TEST_CASE("voxel_from_model: the output is the same on every run") {
    const MeshData s = uv_sphere(1.0f, 12, 24);
    VoxelizeOptions o = res(20);
    o.maxColors = 3;
    MeshData two = s;
    for (std::size_t i = 0; i < two.positions.size() / 3; ++i) {
        two.colors.insert(two.colors.end(),
                          {float(i % 3) * 0.5f, 1.0f - float(i % 5) * 0.2f, float(i % 7) / 7.0f, 1.0f});
    }
    auto a = run(two, o), b = run(two, o);
    CHECK(a.grid == b.grid);
    CHECK(a.palette == b.palette);
    CHECK(a.stats.colorsUsed <= 3);
}

TEST_CASE("voxel_from_model: a face a float rounding past the last cell is still met") {
    MeshData m;
    add_box(m, {0, 0, 0}, {1, 1, 0.3f}, Color(0, 1, 0), "green");
    auto r = run(m, res(10));
    CHECK(r.grid.sx == 10);
    CHECK(r.grid.sy == 10);
    CHECK(r.grid.sz == 3);
    CHECK(r.grid.filled() == 300);
    CHECK(r.grid.get(5, 5, 1) != 0);
}

TEST_CASE("voxel_from_model: an open mesh leaks and the inside stays empty") {
    MeshData m = unit_cube();
    m.indices.erase(m.indices.begin() + 18, m.indices.begin() + 24);  // the +Y face (quad 3)
    m.submeshes[0].count -= 6;
    auto r = run(m, res(4));
    CHECK(r.grid.filled() == 52);  // the shell without the 4 cells only the top face touched
    CHECK(r.grid.get(1, 1, 1) == 0);
    CHECK(r.grid.get(1, 3, 1) == 0);
}

TEST_CASE("voxel_from_model: degenerate and non-finite triangles") {
    MeshData m = unit_cube();
    m.indices.insert(m.indices.end(), {0, 0, 1});  // a triangle with no area
    m.submeshes[0].count += 3;
    CHECK(run(m, res(4)).grid.filled() == 64);
    MeshData flat;
    flat.positions = {0, 0, 0, 1, 0, 0, 2, 0, 0};
    flat.indices = {0, 1, 2};
    MeshSubmesh s;
    s.count = kSubmeshToEnd;
    flat.submeshes.push_back(s);
    auto in = voxelize_input_from_mesh(flat);
    REQUIRE(in.ok());
    auto r = voxelize(in.value(), res(4));
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("zero area") != std::string::npos);
    MeshData nan = unit_cube();
    nan.positions[4] = std::nanf("");
    auto in2 = voxelize_input_from_mesh(nan);
    REQUIRE(in2.ok());
    auto r2 = voxelize(in2.value(), res(4));
    REQUIRE_FALSE(r2.ok());
    CHECK(r2.error().message.find("/triangles/") != std::string::npos);
}

TEST_CASE("voxel_from_model: a fixed palette never picks an entry of alpha 0") {
    const MeshData q = textured_quad();
    VoxelizeOptions f = res(2);
    VoxelPalette pal{};
    for (auto& c : pal) c = {255, 255, 255, 0};  // would be nearest to white, but unused
    pal[4] = {0, 0, 0, 255};
    f.palette = pal;
    auto fx = run(q, f, {{"t.png", tex2x2()}});
    for (std::uint8_t c : fx.grid.cells) CHECK(c == 4);
    VoxelizeOptions none = res(2);
    VoxelPalette dead{};
    for (auto& c : dead) c.a = 0;
    none.palette = dead;
    auto in = voxelize_input_from_mesh(q);
    REQUIRE(in.ok());
    CHECK_FALSE(voxelize(in.value(), none).ok());
}

TEST_CASE("voxel_from_model: a solid two-material model colours the inside from the nearest surface") {
    MeshData m;
    add_box(m, {0, 0, 0}, {1, 1, 1}, Color(1, 0, 0), "red");
    add_box(m, {1, 0, 0}, {2, 1, 1}, Color(0, 0, 1), "blue");
    auto r = run(m, res(8));
    REQUIRE(r.grid.sx == 8);
    CHECK(r.grid.filled() == 8 * 4 * 4);
    CHECK(r.palette[r.grid.get(1, 1, 1)] == VoxelColor{255, 0, 0, 255});
    CHECK(r.palette[r.grid.get(6, 2, 2)] == VoxelColor{0, 0, 255, 255});
    CHECK(r.stats.colorsUsed == 2);
}
