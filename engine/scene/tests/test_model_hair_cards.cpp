// The hair_cards operation (model_hair_cards.h) and the strand texture generator (hair_strand_texture.h).
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <string>

#include "fa/scene/hair_strand_texture.h"
#include "fa/scene/model_doc.h"
#include "fa/scene/model_hair_cards.h"
#include "fa/scene/model_kernel.h"

using namespace fa;

namespace {

Json J(const std::string& text) { return parse_json(text, "test").value(); }

// The triangles of the box's top face (every vertex at y = 0.5).
std::vector<char> top_region(const ModelMesh& m) {
    std::vector<char> r(m.triangle_count(), 0);
    for (std::size_t t = 0; t < r.size(); ++t) {
        bool top = true;
        for (std::size_t k = 0; k < 3; ++k) top = top && m.positions[m.indices[t * 3 + k]].y > 0.499f;
        r[t] = top ? 1 : 0;
    }
    return r;
}

ModelHairCardsParams one_guide(float density) {
    ModelHairCardsParams p;
    p.guides = {{{0, 0.5f, 0}, {0, 0.9f, 0}, {0.2f, 1.2f, 0}}};
    p.density = density;
    p.jitter = 0;
    p.seed = 5;
    return p;
}

const std::string kDoc =
    R"({"format":"factoria.model/1","nodes":[{"op":"hair_cards","id":"hair","region":{"by":"normal","direction":"top"},)"
    R"("guides":[[[0,0.5,0],[0,0.9,0],[0.2,1.2,0]]],"density":100,"segments":4,"jitter":0.2,"seed":3,)"
    R"("children":[{"op":"box","size":[1,1,1],"part":"scalp"}]}]})";

ModelBuild build_of(const std::string& text) {
    auto doc = parse_model_doc(J(text), "t.model.json");
    REQUIRE_MESSAGE(doc.ok(), (doc.ok() ? std::string() : doc.error().to_string()));
    auto build = evaluate_model(*doc);
    REQUIRE_MESSAGE(build.ok(), (build.ok() ? std::string() : build.error().to_string()));
    return std::move(*build);
}

}  // namespace

TEST_CASE("hair cards: the count follows the density and the cards grow only on the region") {
    const ModelMesh scalp = model_box({});
    const std::vector<char> region = top_region(scalp);
    auto a = model_hair_cards(scalp, region, one_guide(100));
    auto b = model_hair_cards(scalp, region, one_guide(200));
    REQUIRE(a.ok());
    REQUIRE(b.ok());
    CHECK(a->cardCount == 100);  // the top face is 1 m2
    CHECK(b->cardCount == 200);
    CHECK(a->cards.triangle_count() == 100 * 4 * 2);
    for (std::size_t c = 0; c < a->cardCount; ++c) {
        const Vec3 l = a->cards.positions[c * 10], r = a->cards.positions[c * 10 + 1];  // 5 rows of 2 vertices
        const Vec3 root = (l + r) * 0.5f;
        CHECK(root.y == doctest::Approx(0.5f).epsilon(1e-4));
        CHECK(std::fabs(root.x) <= 0.5001f);
        CHECK(std::fabs(root.z) <= 0.5001f);
    }
}

TEST_CASE("hair cards: a card follows its guide, root to tip, and faces out of the surface") {
    const ModelMesh scalp = model_box({});
    auto made = model_hair_cards(scalp, top_region(scalp), one_guide(50));
    REQUIRE(made.ok());
    const ModelMesh& m = made->cards;
    for (std::size_t c = 0; c < made->cardCount; ++c) {
        const std::size_t base = c * 10;
        const Vec3 root = (m.positions[base] + m.positions[base + 1]) * 0.5f;
        const Vec3 tip = (m.positions[base + 8] + m.positions[base + 9]) * 0.5f;
        CHECK(tip.x - root.x == doctest::Approx(0.2f).epsilon(1e-3));
        CHECK(tip.y - root.y == doctest::Approx(0.7f).epsilon(1e-3));
        CHECK(tip.z - root.z == doctest::Approx(0.0f).epsilon(1e-3));
        // u across, v from the root (0) to the tip (1).
        CHECK(m.uvs[base].y == 0.0f);
        CHECK(m.uvs[base + 8].y == 1.0f);
        CHECK(m.uvs[base + 1].x - m.uvs[base].x == 1.0f);
        // The width goes from `width` to `widthTip`.
        CHECK(length(m.positions[base + 1] - m.positions[base]) == doctest::Approx(0.02f).epsilon(1e-3));
        CHECK(length(m.positions[base + 9] - m.positions[base + 8]) == doctest::Approx(0.005f).epsilon(1e-3));
    }
    // The triangles face the way their normals say (counter-clockwise seen from the front).
    for (std::size_t t = 0; t < m.triangle_count(); ++t) {
        const Vec3 a = m.positions[m.indices[t * 3]], b = m.positions[m.indices[t * 3 + 1]],
                   c = m.positions[m.indices[t * 3 + 2]];
        CHECK_MESSAGE(dot(cross(b - a, c - a), m.normals[m.indices[t * 3]]) > 0,
                      t << " " << dot(cross(b - a, c - a), m.normals[m.indices[t * 3]]));
    }
}

TEST_CASE("hair cards: the same seed gives the same bytes, another seed another hair") {
    const ModelMesh scalp = model_box({});
    const std::vector<char> region = top_region(scalp);
    ModelHairCardsParams p = one_guide(80);
    p.jitter = 0.5f;
    auto a = model_hair_cards(scalp, region, p);
    auto b = model_hair_cards(scalp, region, p);
    p.seed = 6;
    auto c = model_hair_cards(scalp, region, p);
    REQUIRE(a.ok());
    REQUIRE(b.ok());
    REQUIRE(c.ok());
    CHECK(a->cards.positions == b->cards.positions);
    CHECK(a->cards.indices == b->cards.indices);
    CHECK(a->cards.positions != c->cards.positions);
}

TEST_CASE("hair cards: errors say what to change") {
    const ModelMesh scalp = model_box({});
    const std::vector<char> region = top_region(scalp);
    ModelHairCardsParams p = one_guide(1e7f);  // 1e7 cards: far over the triangle limit
    auto big = model_hair_cards(scalp, region, p);
    REQUIRE_FALSE(big.ok());
    CHECK(big.error().hint.find("Lower `density`") != std::string::npos);
    p = one_guide(10);
    p.guides = {{{0, 0.5f, 0}, {0, 0.5f, 0}}};
    auto flat = model_hair_cards(scalp, region, p);
    REQUIRE_FALSE(flat.ok());
    CHECK(flat.error().message.find("/guides/0") != std::string::npos);
    p.guides.clear();
    CHECK_FALSE(model_hair_cards(scalp, region, p).ok());
    p = one_guide(10);
    p.segments = 99;
    CHECK_FALSE(model_hair_cards(scalp, region, p).ok());
    // An empty region is not an error.
    auto none = model_hair_cards(scalp, std::vector<char>(scalp.triangle_count(), 0), one_guide(10));
    REQUIRE(none.ok());
    CHECK(none->cardCount == 0);
    CHECK_FALSE(none->warnings.empty());
}

TEST_CASE("hair cards: the document operation keeps the scalp and adds the cards as the part `hair`") {
    const ModelBuild build = build_of(kDoc);
    std::size_t scalp = 0, hair = 0;
    for (const ModelPartInfo& part : build.parts) {
        if (part.part == "scalp") scalp = part.triangles;
        if (part.part == "hair") hair = part.triangles;
    }
    CHECK(scalp == 12);
    CHECK(hair == 100 * 4 * 2);
    REQUIRE(build.edits.size() == 1);
    CHECK(build.edits[0].op == "hair_cards");
    CHECK(build.edits[0].matched == 2);  // the two triangles of the top face
    // The same document builds the same bytes.
    const ModelBuild again = build_of(kDoc);
    CHECK(build.data.positions == again.data.positions);
    CHECK(build.data.indices == again.data.indices);
}

TEST_CASE("hair cards: the reader names the pointer of a wrong field") {
    std::string bad = kDoc;
    bad.replace(bad.find("\"density\":100"), 13, "\"density\":100,\"newMaterial\":\"strand\"");
    std::vector<ModelIssue> issues;
    auto doc = parse_model_doc(J(bad), "t.model.json", &issues);
    CHECK_FALSE(doc.ok());
    bool found = false;
    for (const ModelIssue& i : issues) found = found || i.pointer == "/nodes/0/newMaterial";
    CHECK(found);
}

TEST_CASE("hair strand texture: same seed same bytes, alpha falls off to the tip, flow is unit length") {
    HairTextureOptions o;
    o.width = 128;
    o.height = 128;
    o.strands = 16;
    o.clumps = 4;
    o.seed = 9;
    auto a = make_hair_strand_texture(o);
    auto b = make_hair_strand_texture(o);
    o.seed = 10;
    auto c = make_hair_strand_texture(o);
    REQUIRE(a.ok());
    REQUIRE(b.ok());
    REQUIRE(c.ok());
    CHECK(a->rgba == b->rgba);
    CHECK(a->rgba != c->rgba);
    CHECK(a->rgba.size() == 128u * 128u * 4u);

    auto row_alpha = [&](int y0, int y1) {
        double sum = 0;
        for (int y = y0; y < y1; ++y)
            for (int x = 0; x < a->width; ++x) sum += a->rgba[(std::size_t(y) * a->width + x) * 4 + 3];
        return sum / double((y1 - y0) * a->width);
    };
    const double root = row_alpha(0, 16), tip = row_alpha(112, 128);
    CHECK(root > 40);
    CHECK(tip < root * 0.25);

    int checked = 0;
    for (std::size_t px = 0; px < a->rgba.size(); px += 4) {
        if (a->rgba[px + 3] < 128) continue;
        const float dx = a->rgba[px] / 255.0f * 2 - 1, dy = a->rgba[px + 1] / 255.0f * 2 - 1;
        CHECK(std::sqrt(dx * dx + dy * dy) == doctest::Approx(1.0f).epsilon(0.03));
        CHECK(dy < 0);  // towards the tip is y < 0: the shader's bitangent points to the root
        ++checked;
    }
    CHECK(checked > 100);
}

TEST_CASE("hair strand texture: options out of range are refused with the fix") {
    HairTextureOptions o;
    o.width = 4;
    auto small = make_hair_strand_texture(o);
    REQUIRE_FALSE(small.ok());
    CHECK(small.error().hint.find("4096") != std::string::npos);
    o = {};
    o.clumps = o.strands + 1;
    CHECK_FALSE(make_hair_strand_texture(o).ok());
    o = {};
    o.strands = 200;  // 256 pixels cannot hold 200 strands of 2 pixels
    CHECK_FALSE(make_hair_strand_texture(o).ok());
    o = {};
    o.tipAlpha = 2;
    CHECK_FALSE(make_hair_strand_texture(o).ok());
}

TEST_CASE("hair strand texture: the flow decoded in the mesh's tangent frame points from the root to the tip") {
    HairTextureOptions o;
    o.wobble = 0;
    auto tex = make_hair_strand_texture(o);
    REQUIRE(tex.ok());
    std::size_t opaque = 0;
    for (std::size_t px = 0; px < tex->rgba.size(); px += 4)
        if (tex->rgba[px + 3] > 200) {
            opaque = px;
            break;
        }
    const float fx = tex->rgba[opaque] / 255.0f * 2 - 1, fy = tex->rgba[opaque + 1] / 255.0f * 2 - 1;

    const ModelBuild build = build_of(kDoc);
    const MeshData& d = build.data;
    // A vertex of the second ring of the first card (cards are the `hair` submesh, after the box): the frame is the renderer's own
    // (mesh tangent, bitangent = cross(n, t) * w), the strand direction is the card's own root -> tip.
    const std::size_t vertexCount = d.positions.size() / 3;
    REQUIRE(vertexCount > 24 + 10);
    const std::size_t v0 =
        vertexCount - 100 * 10;  // the first card's first vertex (cards are the last triangles' vertices, in order)
    auto P = [&](std::size_t v) { return Vec3{d.positions[v * 3], d.positions[v * 3 + 1], d.positions[v * 3 + 2]}; };
    const Vec3 toTip = normalize((P(v0 + 8) + P(v0 + 9)) * 0.5f - (P(v0) + P(v0 + 1)) * 0.5f);
    const std::size_t v = v0 + 2;  // ring 1
    const Vec3 n{d.normals[v * 3], d.normals[v * 3 + 1], d.normals[v * 3 + 2]};
    const Vec3 t{d.tangents[v * 4], d.tangents[v * 4 + 1], d.tangents[v * 4 + 2]};
    const Vec3 b = cross(n, t) * (d.tangents[v * 4 + 3] < 0 ? -1.0f : 1.0f);
    const Vec3 flow = normalize(t * fx + b * fy);
    CHECK(dot(flow, toTip) > 0.8f);
}

TEST_CASE("hair strand texture: the colour picture is the tone as grey with the strand alpha") {
    auto tex = make_hair_strand_texture({});
    REQUIRE(tex.ok());
    const Image colour = make_hair_strand_color_texture(*tex);
    REQUIRE(colour.rgba.size() == tex->rgba.size());
    for (std::size_t px = 0; px < tex->rgba.size(); px += 4) {
        CHECK(colour.rgba[px] == tex->rgba[px + 2]);
        CHECK(colour.rgba[px + 1] == tex->rgba[px + 2]);
        CHECK(colour.rgba[px + 3] == tex->rgba[px + 3]);
    }
}
