// The `tree` operation (model_tree.h): determinism, the presets, the wind channel, the caps and the document side.
#include <doctest.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <cstring>
#include <map>

#include "fa/scene/mesh_store.h"
#include "fa/scene/model_doc.h"
#include "fa/scene/model_tree.h"

using namespace fa;

namespace {

Json J(const char* text) { return parse_json(text, "test").value(); }

ModelTreeResult grow(const char* preset, int seed = 1, const char* extra = "") {
    Json params = J((std::string("{\"preset\":\"") + preset + "\"" + (*extra ? "," : "") + extra + "}").c_str());
    ModelTreeParams p = model_tree_op_read(params);
    p.seed = seed;
    auto r = model_tree(p);
    if (!r.ok()) FAIL(r.error().message);
    return std::move(*r);
}

std::size_t triangles_of(const ModelMesh& m, std::uint32_t part) {
    return std::size_t(std::count(m.triParts.begin(), m.triParts.end(), part));
}

bool same_bits(const ModelMesh& a, const ModelMesh& b) {
    auto eq = [](const auto& x, const auto& y) {
        return x.size() == y.size() && (x.empty() || std::memcmp(x.data(), y.data(), x.size() * sizeof(x[0])) == 0);
    };
    return eq(a.positions, b.positions) && eq(a.normals, b.normals) && eq(a.uvs, b.uvs) && eq(a.colors, b.colors) &&
           eq(a.windData, b.windData) && a.indices == b.indices && a.triParts == b.triParts;
}

void check_clean(const ModelMesh& m) {
    REQUIRE(m.positions.size() == m.normals.size());
    REQUIRE(m.positions.size() == m.uvs.size());
    REQUIRE(m.positions.size() == m.colors.size());
    REQUIRE(m.triParts.size() == m.triangle_count());
    for (std::size_t k = 0; k < m.positions.size(); ++k) {
        const Vec3 p = m.positions[k], n = m.normals[k];
        CHECK((std::isfinite(p.x) && std::isfinite(p.y) && std::isfinite(p.z)));
        CHECK(std::fabs(length(n) - 1.0f) < 1e-3f);
        CHECK((std::isfinite(m.uvs[k].x) && std::isfinite(m.uvs[k].y)));
    }
    for (std::uint32_t i : m.indices) CHECK(i < m.positions.size());
    for (std::uint32_t part : m.triParts) CHECK(part < 4);
    // the triangles face the way their normals say (a few caps and folds may not)
    std::size_t wrong = 0;
    for (std::size_t t = 0; t < m.triangle_count(); ++t) {
        const Vec3 a = m.positions[m.indices[t * 3]], b = m.positions[m.indices[t * 3 + 1]],
                   c = m.positions[m.indices[t * 3 + 2]];
        if (dot(cross(b - a, c - a),
                m.normals[m.indices[t * 3]] + m.normals[m.indices[t * 3 + 1]] + m.normals[m.indices[t * 3 + 2]]) <= 0)
            ++wrong;
    }
    CHECK(wrong * 100 <= m.triangle_count());
}

}  // namespace

TEST_CASE("tree: the same seed gives the same bytes, another seed another tree") {
    for (const char* preset : {"oak", "conifer", "palm", "bush", "dead", "grass"}) {
        CAPTURE(preset);
        const ModelTreeResult a = grow(preset, 7), b = grow(preset, 7), c = grow(preset, 8);
        CHECK(same_bits(a.mesh, b.mesh));
        CHECK_FALSE(same_bits(a.mesh, c.mesh));
        check_clean(a.mesh);
    }
}

// FNV-1a over the bytes of the positions and the indices: the tree must be the same on every compiler and platform (GCC,
// Clang and MSVC evaluate the arguments of a call in another order, so a draw of the random stream inside an argument list
// would change it).
std::uint64_t golden_hash(const ModelMesh& m) {
    std::uint64_t h = 1469598103934665603ull;
    auto feed = [&](const void* data, std::size_t bytes) {
        const auto* p = static_cast<const unsigned char*>(data);
        for (std::size_t i = 0; i < bytes; ++i) h = (h ^ p[i]) * 1099511628211ull;
    };
    feed(m.positions.data(), m.positions.size() * sizeof(m.positions[0]));
    feed(m.indices.data(), m.indices.size() * sizeof(m.indices[0]));
    return h;
}

TEST_CASE("tree: golden hashes of an oak and a palm with a fixed seed are the same on every platform") {
    CHECK(golden_hash(grow("oak", 7).mesh) == 3395625473304824675ull);
    CHECK(golden_hash(grow("palm", 7).mesh) == 6240471922061361331ull);
}

TEST_CASE("tree: every preset stays within its triangle budget and reports what it made") {
    struct Budget {
        const char* preset;
        std::size_t maxTriangles;
    };
    for (const Budget& b : {Budget{"oak", 24000}, Budget{"conifer", 22000}, Budget{"palm", 1200}, Budget{"bush", 9000},
                            Budget{"dead", 5000}, Budget{"grass", 400}}) {
        CAPTURE(b.preset);
        const ModelTreeResult r = grow(b.preset);
        Vec3 lo, hi;
        r.mesh.bounds(lo, hi);
        MESSAGE(b.preset, ": ", r.mesh.triangle_count(), " triangles, ", r.mesh.vertex_count(), " vertices, box ", lo.x,
                " ", lo.y, " ", lo.z, " to ", hi.x, " ", hi.y, " ", hi.z);
        CHECK(r.mesh.triangle_count() > 20);
        CHECK(r.mesh.triangle_count() <= b.maxTriangles);
        CHECK(r.stats.triangles == r.mesh.triangle_count());
        CHECK(r.stats.vertices == r.mesh.vertex_count());
        // the estimate of the document check is what the grower makes
        ModelTreeParams p;
        p.preset = b.preset;
        const ModelTreeStats e = model_tree_estimate(p);
        CHECK(e.leaves == r.stats.leaves);
        CHECK(e.branches == r.stats.branches);
        CHECK(e.twigs == r.stats.twigs);
        CHECK(e.roots == r.stats.roots);
        CHECK(e.vertices == r.stats.vertices);
        CHECK(e.triangles == r.stats.triangles);
    }
}

TEST_CASE("tree: each preset has its own shape") {
    const ModelTreeResult oak = grow("oak"), conifer = grow("conifer"), palm = grow("palm"), bush = grow("bush"),
                          dead = grow("dead"), grass = grow("grass");
    CHECK(triangles_of(oak.mesh, 0) > 0);
    CHECK(triangles_of(oak.mesh, 1) > 0);
    CHECK(triangles_of(oak.mesh, 2) > 0);
    CHECK(triangles_of(oak.mesh, 3) > 0);
    CHECK(oak.stats.branches == 7 + 7 * 5 + 7 * 5 * 4);
    CHECK(oak.stats.twigs == 7 * 5 * 4 * 3);
    CHECK(oak.stats.roots == 5);
    // the conifer has whorls: 14 of 5 branches, each with 3 short branches, and is taller than wide
    CHECK(conifer.stats.branches == 14 * 5 + 14 * 5 * 3);
    Vec3 cmin, cmax;
    conifer.mesh.bounds(cmin, cmax);
    CHECK(cmax.y > 8.5f);
    CHECK(cmax.x - cmin.x < cmax.y);
    // the palm has a trunk and fronds, no branches, no roots; its crown leans away from the foot
    CHECK(triangles_of(palm.mesh, 0) > 0);
    CHECK(triangles_of(palm.mesh, 1) == 0);
    CHECK(triangles_of(palm.mesh, 3) == 0);
    CHECK(palm.stats.leaves == 14);
    Vec3 pmin, pmax;
    palm.mesh.bounds(pmin, pmax);
    CHECK(pmax.y > 6);
    // the bush has no trunk, the dead tree no leaves, the grass only blades
    CHECK(triangles_of(bush.mesh, 0) == 0);
    CHECK(bush.stats.branches == 10 + 40);
    CHECK(triangles_of(dead.mesh, 2) == 0);
    CHECK(dead.stats.leaves == 0);
    CHECK(triangles_of(grass.mesh, 0) + triangles_of(grass.mesh, 1) + triangles_of(grass.mesh, 3) == 0);
    CHECK(grass.stats.leaves == 36);
    Vec3 gmin, gmax;
    grass.mesh.bounds(gmin, gmax);
    CHECK(gmax.y <= 0.51f);
    CHECK(gmax.y > 0.3f);
}

TEST_CASE("tree: fields override the preset") {
    const ModelTreeResult bare = grow("oak", 1, "\"levels\":[],\"rootCount\":0");
    CHECK(bare.stats.branches == 0);
    CHECK(bare.stats.leaves == 0);
    CHECK(triangles_of(bare.mesh, 1) == 0);
    CHECK(triangles_of(bare.mesh, 3) == 0);

    const ModelTreeResult tall = grow("oak", 1, "\"height\":12,\"leaves\":{\"mode\":\"none\"}");
    Vec3 bmin, bmax;
    tall.mesh.bounds(bmin, bmax);
    CHECK(bmax.y > 11.5f);
    CHECK(tall.stats.leaves == 0);

    // cards: two crossed quads (4 triangles) or one (2); a leaf mesh has 4
    const ModelTreeResult crossed = grow("oak"), single = grow("oak", 1, "\"leaves\":{\"cross\":false}"),
                          mesh = grow("oak", 1, "\"leaves\":{\"mode\":\"mesh\"}");
    CHECK(triangles_of(crossed.mesh, 2) == std::size_t(crossed.stats.leaves) * 4);
    CHECK(triangles_of(single.mesh, 2) == std::size_t(single.stats.leaves) * 2);
    CHECK(triangles_of(mesh.mesh, 2) == std::size_t(mesh.stats.leaves) * 4);

    // `count` keeps at most that many leaves, spread over the tree
    const ModelTreeResult few = grow("oak", 1, "\"leaves\":{\"count\":100}");
    CHECK(few.stats.leaves == 100);  // exactly, and the estimate says the same
    ModelTreeParams fewParams = model_tree_op_read(J(R"({"preset":"oak","leaves":{"count":100}})"));
    fewParams.seed = 1;
    CHECK(model_tree_estimate(fewParams).leaves == 100);
    for (int n : {1, 7, 333, 1234}) {
        const ModelTreeResult r = grow("oak", 3, ("\"leaves\":{\"count\":" + std::to_string(n) + "}").c_str());
        CHECK(r.stats.leaves == n);
    }
    CHECK(few.stats.branches == crossed.stats.branches);

    // leaves.cut is kept and does not change the tree
    const ModelTreeResult cut = grow("oak", 1, "\"leaves\":{\"cut\":{\"budget\":12,\"alpha\":0.3}}");
    CHECK(same_bits(cut.mesh, crossed.mesh));
}

TEST_CASE("tree: bark uvs run along the length and the leaves map the whole texture") {
    const ModelTreeResult r = grow("oak");
    float vMax = 0, uMax = 0;
    for (std::size_t t = 0; t < r.mesh.triangle_count(); ++t)
        for (int k = 0; k < 3; ++k) {
            const Vec2 uv = r.mesh.uvs[r.mesh.indices[t * 3 + std::size_t(k)]];
            if (r.mesh.triParts[t] == 0) {
                vMax = std::max(vMax, uv.y);
                uMax = std::max(uMax, uv.x);
            } else if (r.mesh.triParts[t] == 2) {
                CHECK((uv.x >= 0 && uv.x <= 1 && uv.y >= 0 && uv.y <= 1));
            }
        }
    CHECK(vMax > 2);   // metres of trunk over a tile that is as long as it is wide
    CHECK(uMax >= 1);  // whole turns round the trunk
}

TEST_CASE("tree: the wind channel follows the convention and can be left out") {
    const ModelTreeResult r = grow("oak");
    const ModelMesh& m = r.mesh;
    REQUIRE(m.windData.size() == m.positions.size());
    std::vector<std::size_t> order(m.positions.size());
    for (std::size_t k = 0; k < order.size(); ++k) order[k] = k;
    std::sort(order.begin(), order.end(),
              [&](std::size_t a, std::size_t b) { return m.positions[a].y < m.positions[b].y; });
    std::vector<char> isRoot(m.positions.size(), 0);
    for (std::size_t t = 0; t < m.triangle_count(); ++t)
        if (m.triParts[t] == 3)
            for (std::size_t k = 0; k < 3; ++k) isRoot[m.indices[t * 3 + k]] = 1;
    float lastR = 0;
    for (std::size_t k : order) {
        const Vec4 w = m.windData[k];
        if (isRoot[k]) {  // the roots are under the ground and do not move: all four are 0
            CHECK((w.x == 0 && w.y == 0 && w.z == 0 && w.w == 0));
            continue;
        }
        CHECK((w.x >= 0 && w.x <= 1));
        CHECK((w.y >= 0 && w.y <= 1));
        CHECK((w.z >= 0 && w.z <= 1));
        CHECK((w.w >= 0 && w.w < 1));
        CHECK(w.x >= lastR);  // r only grows with the height
        lastR = w.x;
    }
    CHECK(lastR > 0.8f);
    float trunkG = 0, branchG = 0, woodB = 0, leafB = 0, rootWind = 0;
    for (std::size_t t = 0; t < m.triangle_count(); ++t)
        for (int k = 0; k < 3; ++k) {
            const Vec4 w = m.windData[m.indices[t * 3 + std::size_t(k)]];
            switch (m.triParts[t]) {
                case 0:
                    trunkG = std::max(trunkG, w.y);
                    woodB = std::max(woodB, w.z);
                    break;
                case 1:
                    branchG = std::max(branchG, w.y);
                    woodB = std::max(woodB, w.z);
                    break;
                case 2: leafB = std::max(leafB, w.z); break;
                default: rootWind = std::max({rootWind, w.x, w.y, w.z, w.w}); break;
            }
        }
    CHECK(trunkG == 0);     // the trunk only bends with the height
    CHECK(branchG > 0.9f);  // a branch grows to 1 at its tip
    CHECK(woodB == 0);
    CHECK(leafB > 0.9f);
    CHECK(rootWind == 0);
    // one phase per branch: the vertices of one tube share it, different branches differ
    std::map<float, int> phases;
    for (const Vec4& w : m.windData) ++phases[w.w];
    CHECK(phases.size() > 100);

    const ModelTreeResult off = grow("oak", 1, "\"windData\":false");
    CHECK(off.mesh.windData.empty());
}

TEST_CASE("tree: too many leaves or branches are refused with the field to lower") {
    ModelTreeParams p = model_tree_op_read(J(R"({"preset":"oak","leaves":{"density":400}})"));
    p.levels = {};
    ModelTreeLevel l;
    l.count = 20;
    l.children = 8;
    p.levels = {l, l, l};
    p.hasLevels = true;
    const auto problems = model_tree_problems(p);
    REQUIRE(problems.size() == 1);
    CHECK(problems[0].pointer.find("/") == 0);
    auto r = model_tree(p);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("leaves") != std::string::npos);
    CHECK(r.error().hint.find("leaves.density") != std::string::npos);

    // more branches than the cap: the level that passes it is named
    ModelTreeParams q;
    q.levels = {l, l, l, l};
    q.hasLevels = true;
    q.leaves.mode = "none";
    const auto qp = model_tree_problems(q);
    REQUIRE(qp.size() == 1);
    CHECK(qp[0].pointer == "/levels/3/count");  // 20, 400, 8000, then 160000 branches

    // `count` brings the leaves down to the cap
    ModelTreeParams ok = model_tree_op_read(J(R"({"preset":"oak","leaves":{"density":400,"count":2000}})"));
    CHECK(model_tree_problems(ok).empty());

    // a huge density is refused even when `count` would keep few leaves: the grower would still visit them all
    ModelTreeParams huge = model_tree_op_read(J(R"({"preset":"oak","leaves":{"density":1000000,"count":100}})"));
    const auto hp = model_tree_problems(huge);
    REQUIRE(hp.size() == 1);
    CHECK(hp[0].pointer == "/leaves/density");

    // grass with no leaves is nothing
    ModelTreeParams g = model_tree_op_read(J(R"({"preset":"grass","leaves":{"mode":"none"}})"));
    const auto gp = model_tree_problems(g);
    REQUIRE(gp.size() == 1);
    CHECK(gp[0].pointer == "/leaves/mode");
}

TEST_CASE("tree: in a document the problems carry their pointer and the parts take the bark and leaf materials") {
    std::vector<ModelIssue> issues;
    (void)parse_model_doc(
        J(R"({"format":"factoria.model/1","nodes":[{"op":"tree","levels":[{"count":20,"children":8},{"count":20,"children":8},
        {"count":20,"children":8}],"leaves":{"density":400}}]})"),
        "t.model.json", &issues);
    bool found = false;
    for (const ModelIssue& i : issues)
        found = found || (i.pointer == "/nodes/0/leaves/density" && i.hint.find("density") != std::string::npos);
    CHECK(found);

    issues.clear();
    (void)parse_model_doc(
        J(R"({"format":"factoria.model/1","nodes":[{"op":"tree","leaves":{"cut":{"budget":2,"alpha":0.5}}}]})"),
        "t.model.json", &issues);
    bool cutFound = false, matFound = false;
    for (const ModelIssue& i : issues) cutFound = cutFound || i.pointer == "/nodes/0/leaves/cut/budget";
    CHECK(cutFound);
    issues.clear();
    (void)parse_model_doc(J(R"({"format":"factoria.model/1","nodes":[{"op":"tree","leaves":{"material":"leef"}}]})"),
                          "t.model.json", &issues);
    for (const ModelIssue& i : issues) matFound = matFound || i.pointer == "/nodes/0/leaves/material";
    CHECK(matFound);

    auto doc = parse_model_doc(J(R"({"format":"factoria.model/1","materials":{"bark":{"color":[0.4,0.3,0.2,1]},
        "leaf":{"color":[0.2,0.6,0.2,1],"doubleSided":true}},"nodes":[{"op":"tree","preset":"bush"}]})"),
                               "t.model.json");
    REQUIRE(doc.ok());
    auto built = evaluate_model(*doc);
    REQUIRE(built.ok());
    std::map<std::string, std::string> materialOf;
    for (const ModelPartInfo& p : built->parts) materialOf[p.part] = p.material;
    CHECK(materialOf["branches"] == "bark");
    CHECK(materialOf["leaves"] == "leaf");
    CHECK(materialOf.count("trunk") == 0);  // a bush has no trunk triangles
    REQUIRE(built->trees.size() == 1);
    CHECK(built->trees[0].branches == 50);
    CHECK(built->data.windData.size() == built->data.positions.size() / 3 * 4);
}

TEST_CASE("tree: a uv section keeps the wind data of every vertex it splits") {
    auto doc = parse_model_doc(J(R"({"format":"factoria.model/1","uv":{"method":"unwrap"},
        "nodes":[{"op":"tree","preset":"bush"}]})"),
                               "t.model.json");
    REQUIRE(doc.ok());
    auto flat =
        parse_model_doc(J(R"({"format":"factoria.model/1","nodes":[{"op":"tree","preset":"bush"}]})"), "t.model.json");
    REQUIRE(flat.ok());
    auto withUv = evaluate_model(*doc);
    auto without = evaluate_model(*flat);
    REQUIRE_MESSAGE(withUv.ok(), withUv.error().message);
    REQUIRE(without.ok());
    const MeshData& a = withUv->data;
    REQUIRE(a.windData.size() == a.positions.size() / 3 * 4);
    CHECK(a.positions.size() >= without->data.positions.size());  // a chart edge splits vertices, never merges them
    // every vertex of the unwrapped mesh has the wind data of the vertex of the same place in the plain one
    std::map<std::array<float, 3>, std::array<float, 4>> byPlace;
    const MeshData& b = without->data;
    for (std::size_t v = 0; v < b.positions.size() / 3; ++v)
        byPlace[{b.positions[v * 3], b.positions[v * 3 + 1], b.positions[v * 3 + 2]}] = {
            b.windData[v * 4], b.windData[v * 4 + 1], b.windData[v * 4 + 2], b.windData[v * 4 + 3]};
    std::size_t checked = 0, nonZero = 0;
    for (std::size_t v = 0; v < a.positions.size() / 3; ++v) {
        auto it = byPlace.find({a.positions[v * 3], a.positions[v * 3 + 1], a.positions[v * 3 + 2]});
        if (it == byPlace.end()) continue;
        ++checked;
        CHECK(a.windData[v * 4 + 3] == it->second[3]);
        if (it->second[3] != 0) ++nonZero;
    }
    CHECK(checked > a.positions.size() / 3 / 2);
    CHECK(nonZero > 0);
}

TEST_CASE("tree: an empty barkMaterial or leaves.material means the default, a wrong name is still refused") {
    std::vector<ModelIssue> issues;
    auto doc = parse_model_doc(J(R"({"format":"factoria.model/1","materials":{"bark":{"color":[0.4,0.3,0.2,1]},
        "leaf":{"color":[0.2,0.6,0.2,1]}},"nodes":[{"op":"tree","preset":"bush","barkMaterial":"","leaves":{"material":""}}]})"),
                               "t.model.json", &issues);
    CHECK(issues.empty());
    REQUIRE(doc.ok());
    auto built = evaluate_model(*doc);
    REQUIRE(built.ok());
    std::map<std::string, std::string> materialOf;
    for (const ModelPartInfo& p : built->parts) materialOf[p.part] = p.material;
    CHECK(materialOf["branches"] == "bark");
    CHECK(materialOf["leaves"] == "leaf");
    issues.clear();
    (void)parse_model_doc(
        J(R"({"format":"factoria.model/1","materials":{"bark":{}},"nodes":[{"op":"tree","barkMaterial":"bork"}]})"),
        "t.model.json", &issues);
    CHECK(!issues.empty());
}
