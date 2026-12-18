#include <doctest.h>

#include <cmath>
#include <cstdint>
#include <functional>
#include <vector>

#include "fa/scene/impostor.h"
#include "fa/scene/lod.h"

using namespace fa;

TEST_CASE("impostor: directions are unit, round trip through encode, and the hemi mode stays above the horizon") {
    for (ImpostorMode mode : {ImpostorMode::Octahedral, ImpostorMode::HemiOctahedral}) {
        for (int i = 0; i < 8; ++i)
            for (int j = 0; j < 8; ++j) {
                const Vec3 d = impostor_direction(mode, 8, i, j);
                CHECK(length(d) == doctest::Approx(1.0f).epsilon(1e-4));
                if (mode == ImpostorMode::HemiOctahedral) CHECK(d.y >= -1e-5f);
                float u, v;
                impostor_encode(mode, d, u, v);
                // The edge and the corners of the octahedral grid hold the same direction twice, so compare directions, not cells.
                const float last = 7.0f;
                const Vec3 again = impostor_direction(mode, 8, int(std::lround((u * 0.5f + 0.5f) * last)),
                                                      int(std::lround((v * 0.5f + 0.5f) * last)));
                CHECK(dot(again, d) == doctest::Approx(1.0f).epsilon(1e-4));
            }
    }
    // The centre of the grid looks from straight above, the corners from straight below (octahedral).
    CHECK(impostor_direction(ImpostorMode::Octahedral, 9, 4, 4).y == doctest::Approx(1.0f));
    CHECK(impostor_direction(ImpostorMode::Octahedral, 9, 0, 0).y < -0.5f);
}

TEST_CASE(
    "impostor: the pick holds three frames whose weights add up to 1 and a direction on a frame picks that frame") {
    for (ImpostorMode mode : {ImpostorMode::Octahedral, ImpostorMode::HemiOctahedral}) {
        const int n = 8;
        for (int i = 0; i < n; ++i)
            for (int j = 0; j < n; ++j) {
                const Vec3 d = impostor_direction(mode, n, i, j);
                const ImpostorPick p = impostor_pick(mode, n, d);
                CHECK(p.weight[0] + p.weight[1] + p.weight[2] == doctest::Approx(1.0f).epsilon(1e-4));
                float best = 0.0f;
                int bestFrame = -1;
                for (int k = 0; k < 3; ++k) {
                    CHECK(p.weight[k] >= -1e-4f);
                    CHECK(p.frame[k] >= 0);
                    CHECK(p.frame[k] < n * n);
                    if (p.weight[k] > best) best = p.weight[k], bestFrame = p.frame[k];
                }
                // On an edge of the grid the same direction sits in two cells: the frame picked shows the same direction.
                CHECK(dot(impostor_direction(mode, n, bestFrame % n, bestFrame / n), d) ==
                      doctest::Approx(1.0f).epsilon(1e-4));
                CHECK(best == doctest::Approx(1.0f).epsilon(1e-3));
            }
        // A direction that is between frames weighs its neighbours.
        const Vec3 mid = normalize(impostor_direction(mode, n, 3, 3) + impostor_direction(mode, n, 4, 3));
        const ImpostorPick p = impostor_pick(mode, n, mid);
        CHECK(p.weight[0] + p.weight[1] + p.weight[2] == doctest::Approx(1.0f).epsilon(1e-4));
        int nonZero = 0;
        for (float w : p.weight) nonZero += w > 0.05f;
        CHECK(nonZero >= 2);
    }
}

TEST_CASE("impostor: the basis is orthonormal, up is +y except at the poles") {
    Vec3 r, u;
    impostor_basis(normalize(Vec3{1, 0.3f, 2}), r, u);
    CHECK(length(r) == doctest::Approx(1.0f));
    CHECK(length(u) == doctest::Approx(1.0f));
    CHECK(dot(r, u) == doctest::Approx(0.0f).epsilon(1e-4));
    CHECK(u.y > 0.0f);
    CHECK(r.y == doctest::Approx(0.0f).epsilon(1e-5));
    impostor_basis({0, 1, 0}, r, u);
    CHECK(length(r) == doctest::Approx(1.0f));
    CHECK(dot(r, u) == doctest::Approx(0.0f).epsilon(1e-4));
}

TEST_CASE("impostor: the json round trips and a bad file says where") {
    ImpostorAtlas a;
    a.mode = ImpostorMode::HemiOctahedral;
    a.views = 6;
    a.frameSize = 64;
    a.albedo = "models/tree.impostor.png";
    a.normal = "models/tree.impostor.normal.png";
    a.center = {0.5f, 2.0f, -1.0f};
    a.radius = 3.5f;
    a.source = "models/tree.glb";
    auto r = impostor_from_json(impostor_to_json(a), "tree.impostor.json");
    REQUIRE(r.ok());
    CHECK(r.value().mode == ImpostorMode::HemiOctahedral);
    CHECK(r.value().views == 6);
    CHECK(r.value().frameSize == 64);
    CHECK(r.value().atlasSize() == 384);
    CHECK(r.value().center.y == doctest::Approx(2.0f));
    CHECK(r.value().radius == doctest::Approx(3.5f));
    CHECK(r.value().albedo == a.albedo);

    auto expectBad = [&](const char* key, const Json& value, const char* pointer) {
        Json j = impostor_to_json(a);
        j[key] = value;
        auto bad = impostor_from_json(j, "tree.impostor.json");
        REQUIRE_FALSE(bad.ok());
        CHECK(bad.error().message.find(std::string("tree.impostor.json") + pointer) != std::string::npos);
        CHECK_FALSE(bad.error().hint.empty());
    };
    expectBad("format", "other/2", "/format");
    expectBad("mode", "sphere", "/mode");
    expectBad("views", 1, "/views");
    expectBad("views", 99, "/views");
    expectBad("frameSize", 4, "/frameSize");
    expectBad("frameSize", 4000, "/frameSize");  // 6 * 4000 > 4096
    expectBad("albedo", "../outside.png", "/albedo");
    expectBad("normal", "/abs/path.png", "/normal");
    expectBad("radius", 0, "/radius");
    expectBad("center", Json::array({1, 2}), "/center");
    CHECK_FALSE(impostor_from_json(Json::array(), "x").ok());
}

TEST_CASE("impostor: it draws from impostorDistance in the unit of lodMode") {
    MeshRenderer mr;
    CHECK_FALSE(impostor_active(mr, 1000.0f, 0.0f));  // no impostor
    mr.impostor = "a.impostor.json";
    CHECK_FALSE(impostor_active(mr, 1000.0f, 0.0f));  // distance 0 = never
    mr.impostorDistance = 50.0f;
    CHECK_FALSE(impostor_active(mr, 49.9f, 1.0f));
    CHECK(impostor_active(mr, 50.0f, 1.0f));
    CHECK_FALSE(impostor_active(mr, NAN, 1.0f));
    mr.lodMode = LodMode::ScreenSize;
    mr.impostorDistance = 0.1f;
    CHECK_FALSE(impostor_active(mr, 1.0f, 0.1f));
    CHECK(impostor_active(mr, 1.0f, 0.09f));
    CHECK_FALSE(impostor_active(mr, 1.0f, NAN));
}

// ---- the cards cut to the silhouettes (M111.4b) ----

namespace {

// An atlas picture of views x views frames of `frame` pixels, each with an opaque disc of `radius` (in frame fractions: 0.5 = the frame) at
// the centre, alpha 0 around it.
std::vector<std::uint8_t> disc_atlas(int views, int frame, float radius) {
    const int side = views * frame;
    std::vector<std::uint8_t> rgba(std::size_t(side) * std::size_t(side) * 4, 0);
    for (int y = 0; y < side; ++y)
        for (int x = 0; x < side; ++x) {
            const float fx = (float(x % frame) + 0.5f) / float(frame) - 0.5f,
                        fy = (float(y % frame) + 0.5f) / float(frame) - 0.5f;
            if (std::sqrt(fx * fx + fy * fy) <= radius)
                rgba[(std::size_t(y) * std::size_t(side) + std::size_t(x)) * 4 + 3] = 255;
        }
    return rgba;
}

ImpostorAtlas cut_atlas(ImpostorMode mode, int views, int frame, float radius, int budget) {
    ImpostorAtlas a;
    a.mode = mode;
    a.views = views;
    a.frameSize = frame;
    a.albedo = "a.png";
    a.normal = "n.png";
    a.radius = 1.0f;
    a.cutBudget = budget;
    const std::vector<std::uint8_t> rgba = disc_atlas(views, frame, radius);
    for (int j = 0; j < views; ++j)
        for (int i = 0; i < views; ++i)
            a.cut.push_back(impostor_frame_polygon(rgba.data(), views * frame, frame, i, j, budget));
    return a;
}

// Is (x, y) inside or on the convex polygon `p` (x, y pairs, counter-clockwise)?
bool inside_convex(const std::vector<float>& p, float x, float y) {
    const std::size_t n = p.size() / 2;
    for (std::size_t k = 0; k < n; ++k) {
        const float ax = p[k * 2], ay = p[k * 2 + 1], bx = p[((k + 1) % n) * 2], by = p[((k + 1) % n) * 2 + 1];
        if ((bx - ax) * (y - ay) - (by - ay) * (x - ax) < -1e-4f) return false;
    }
    return true;
}

}  // namespace

TEST_CASE("impostor cut: a frame's polygon holds every visible pixel within the budget, and a blank frame has none") {
    const std::vector<std::uint8_t> rgba = disc_atlas(2, 32, 0.4f);
    for (int budget : {4, 8, 16}) {
        const std::vector<float> poly = impostor_frame_polygon(rgba.data(), 64, 32, 1, 0, budget);
        REQUIRE(poly.size() >= 8);
        CHECK(poly.size() / 2 <= std::size_t(budget));
        // u, v of the frame, v downwards: every visible pixel centre is inside (the polygon is convex, whichever way it turns)
        float sign = 0.0f;
        for (std::size_t k = 0; k < poly.size() / 2; ++k) {
            const std::size_t m = poly.size() / 2;
            const float ax = poly[k * 2], ay = poly[k * 2 + 1], bx = poly[((k + 1) % m) * 2],
                        by = poly[((k + 1) % m) * 2 + 1], cx = poly[((k + 2) % m) * 2],
                        cy = poly[((k + 2) % m) * 2 + 1];
            const float turn = (bx - ax) * (cy - by) - (by - ay) * (cx - bx);
            if (std::fabs(turn) > 1e-6f) {
                if (sign == 0.0f) sign = turn < 0 ? -1.0f : 1.0f;
                CHECK((turn < 0 ? -1.0f : 1.0f) == sign);
            }
        }
        for (int y = 0; y < 32; ++y)
            for (int x = 0; x < 32; ++x) {
                if (rgba[(std::size_t(y) * 64 + std::size_t(32 + x)) * 4 + 3] == 0) continue;
                const float u = (float(x) + 0.5f) / 32.0f, v = (float(y) + 0.5f) / 32.0f;
                std::vector<float> ccw;  // as x, y pairs counter-clockwise for inside_convex
                for (std::size_t k = 0; k < poly.size() / 2; ++k) {
                    ccw.push_back(poly[k * 2]);
                    ccw.push_back(1.0f - poly[k * 2 + 1]);
                }
                if (sign > 0.0f) {  // the v flip turned it: reverse
                    std::vector<float> rev;
                    for (std::size_t k = ccw.size() / 2; k-- > 0;) rev.insert(rev.end(), {ccw[k * 2], ccw[k * 2 + 1]});
                    ccw = rev;
                }
                REQUIRE(inside_convex(ccw, u, 1.0f - v));
            }
    }
    // the same picture twice gives the same numbers
    CHECK(impostor_frame_polygon(rgba.data(), 64, 32, 1, 0, 8) == impostor_frame_polygon(rgba.data(), 64, 32, 1, 0, 8));
    // a disc of 0.4 of the frame is far from filling it: 8 vertices cut a good part of the corners
    const std::vector<float> eight = impostor_frame_polygon(rgba.data(), 64, 32, 0, 0, 8);
    double area = 0;
    for (std::size_t k = 0; k < eight.size() / 2; ++k) {
        const std::size_t m = eight.size() / 2;
        area += double(eight[k * 2]) * double(eight[((k + 1) % m) * 2 + 1]) -
                double(eight[((k + 1) % m) * 2]) * double(eight[k * 2 + 1]);
    }
    CHECK(std::fabs(area) * 0.5 < 0.75);
    CHECK(std::fabs(area) * 0.5 > 0.5);
    const std::vector<std::uint8_t> blank(64 * 64 * 4, 0);
    CHECK(impostor_frame_polygon(blank.data(), 64, 32, 0, 0, 8).empty());
    CHECK(impostor_frame_polygon(rgba.data(), 64, 32, 2, 0, 8).empty());  // outside the picture
}

TEST_CASE("impostor cut: a frame with one visible pixel or a line writes the whole frame, so the file still loads") {
    std::vector<std::uint8_t> rgba(64 * 64 * 4, 0);
    // frame (1, 0): one opaque pixel (x = 40, y = 10), and frame (0, 0): one opaque row of 20 pixels
    const std::size_t one = (std::size_t(10) * 64 + 40) * 4;
    rgba[one] = rgba[one + 1] = rgba[one + 2] = 200;
    rgba[one + 3] = 255;
    for (int x = 4; x < 24; ++x) {
        const std::size_t at = (std::size_t(5) * 64 + std::size_t(x)) * 4;
        rgba[at] = rgba[at + 1] = rgba[at + 2] = 200;
        rgba[at + 3] = 255;
    }
    ImpostorAtlas a;
    a.mode = ImpostorMode::Octahedral;
    a.views = 2;
    a.frameSize = 32;
    a.albedo = "a.png";
    a.normal = "n.png";
    a.radius = 1.0f;
    a.cutBudget = 8;
    for (int j = 0; j < 2; ++j)
        for (int i = 0; i < 2; ++i) a.cut.push_back(impostor_frame_polygon(rgba.data(), 64, 32, i, j, 8));
    for (int f : {0, 1}) {
        REQUIRE(a.cut[std::size_t(f)].size() >= 6);  // at least 3 vertices
    }
    CHECK(a.cut[2].empty());  // nothing visible at all stays empty
    auto back = impostor_from_json(impostor_to_json(a), "t.impostor.json");
    CHECK(back.ok());
}

TEST_CASE("impostor cut: the file holds the polygon with 4 decimals, not the double of the float") {
    const ImpostorAtlas a = cut_atlas(ImpostorMode::HemiOctahedral, 4, 16, 0.3f, 8);
    const std::string text = impostor_to_json(a).dump();
    // a float written as a double has 8 or more digits after the point (0.30000001192...)
    CHECK(text.find("0000001") == std::string::npos);
    CHECK(text.find("9999999") == std::string::npos);
}

TEST_CASE("impostor cut: the polygon grows for a model off the view axis") {
    const ImpostorAtlas a = cut_atlas(ImpostorMode::HemiOctahedral, 9, 128, 0.3f, 8);
    const ImpostorCardCut card = impostor_card_cut(a);
    REQUIRE_FALSE(card.polygon.empty());
    // growth = the frames' own + the 5 degrees of roll (about 0.087) + 12 degrees of tilt (1 / cos - 1 + angle^2 / 2: about 0.044)
    CHECK(card.growth > 0.13f);
}

TEST_CASE("impostor cut: the json carries the polygons, an old file has none, a bad one says where") {
    const ImpostorAtlas a = cut_atlas(ImpostorMode::HemiOctahedral, 4, 16, 0.3f, 8);
    const Json j = impostor_to_json(a);
    CHECK(j["cutBudget"] == 8);
    REQUIRE(j["cut"].is_array());
    CHECK(j["cut"].size() == 16);
    auto back = impostor_from_json(j, "t.impostor.json");
    REQUIRE(back.ok());
    CHECK(back->cutBudget == 8);
    REQUIRE(back->cut.size() == 16);
    for (std::size_t k = 0; k < 16; ++k) CHECK(back->cut[k].size() == a.cut[k].size());
    // a file with no `cut` (baked before M111.4b) parses and draws the quad
    ImpostorAtlas plain = a;
    plain.cutBudget = 0;
    plain.cut.clear();
    const Json old = impostor_to_json(plain);
    CHECK_FALSE(old.contains("cut"));
    CHECK_FALSE(old.contains("cutBudget"));
    auto oldBack = impostor_from_json(old, "old.impostor.json");
    REQUIRE(oldBack.ok());
    CHECK(oldBack->cutBudget == 0);
    CHECK(oldBack->cut.empty());
    CHECK(impostor_card_cut(*oldBack).polygon.empty());
    auto expectBad = [&](const std::function<void(Json&)>& edit, const char* pointer) {
        Json bad = j;
        edit(bad);
        auto r = impostor_from_json(bad, "t.impostor.json");
        REQUIRE_FALSE(r.ok());
        CHECK_MESSAGE(r.error().message.find(pointer) != std::string::npos, r.error().message);
    };
    expectBad([](Json& b) { b.erase("cut"); }, "/cut");
    expectBad([](Json& b) { b["cut"].erase(0); }, "/cut");
    expectBad([](Json& b) { b["cutBudget"] = 99; }, "/cutBudget");
    expectBad([](Json& b) { b["cut"][3] = Json::array({0.1, 0.2, 0.3}); }, "/cut/3");
    expectBad([](Json& b) { b["cut"][3] = Json::array({0.1, 0.2, 0.3, 0.4, 0.5, 2.0}); }, "/cut/3/5");
    expectBad([](Json& b) { b["cutBudget"] = 4; }, "/cut/");  // a polygon longer than the budget
}

TEST_CASE("impostor cut: the card polygon covers the frames' silhouettes, grows with the grid, and a coarse grid keeps "
          "the quad") {
    // 9 x 9 frames of a disc of radius 0.3 of the frame (0.6 of the card's half side), seen from above: a polygon smaller than the quad
    const ImpostorAtlas fine = cut_atlas(ImpostorMode::HemiOctahedral, 9, 128, 0.3f, 8);
    const ImpostorCardCut cut = impostor_card_cut(fine);
    INFO("growth " << cut.growth << " area " << cut.areaFraction << " maxUp " << cut.maxUp);
    REQUIRE(cut.polygon.size() >= 8);
    CHECK(cut.polygon.size() / 2 <= 8);
    CHECK(cut.areaFraction < 0.97f);
    CHECK(cut.areaFraction > 0.28f);  // the disc alone is pi * 0.6^2 / 4 = 0.28 of the quad
    CHECK(cut.growth > 0.0f);
    CHECK(cut.maxUp > 0.3f);  // the cameras below about 17 degrees of elevation
    CHECK(cut.maxUp < 1.0f);
    CHECK(cut.growth < 0.6f);
    // the disc of every frame, moved to the card, is inside the polygon: 24 points on its rim
    for (int k = 0; k < 24; ++k) {
        const float t = float(k) * 2.0f * 3.14159265f / 24.0f;
        CHECK(inside_convex(cut.polygon, 0.6f * std::cos(t), 0.6f * std::sin(t)));
    }
    // counter-clockwise, inside the card
    for (std::size_t k = 0; k < cut.polygon.size(); ++k) CHECK(std::fabs(cut.polygon[k]) <= 1.0f + 1e-6f);
    // the same atlas twice: the same polygon
    CHECK(impostor_card_cut(fine).polygon == cut.polygon);
    // the budget is the vertex count
    const ImpostorAtlas sixteen = cut_atlas(ImpostorMode::HemiOctahedral, 9, 128, 0.3f, 16);
    const ImpostorCardCut more = impostor_card_cut(sixteen);
    CHECK(more.polygon.size() / 2 <= 16);
    CHECK(more.areaFraction <= cut.areaFraction + 1e-4f);
    // three frames a side in the whole sphere: the frames are 90 degrees apart, no polygon is safe and the quad stays
    const ImpostorAtlas coarse = cut_atlas(ImpostorMode::Octahedral, 3, 128, 0.3f, 8);
    CHECK(impostor_card_cut(coarse).polygon.empty());
    // a picture that fills the frame has nothing to save
    const ImpostorAtlas full = cut_atlas(ImpostorMode::HemiOctahedral, 9, 128, 0.9f, 8);
    CHECK(impostor_card_cut(full).polygon.empty());
}

// ---- Animated atlases (M115.2) ----

namespace {

ImpostorAtlas animated_atlas(int frames, float fps, bool loop) {
    ImpostorAtlas a;
    a.views = 4;
    a.frameSize = 16;
    a.albedo = "a.png";
    a.normal = "n.png";
    a.frames = frames;
    a.fps = fps;
    a.loop = loop;
    a.clip = "walk";
    return a;
}

}  // namespace

TEST_CASE("impostor animation: the layout puts the sheets in a near-square grid and a still atlas is one sheet") {
    const ImpostorLayout still = impostor_layout(8, 128, 1);
    CHECK(still.cols == 1);
    CHECK(still.rows == 1);
    CHECK(still.width == 1024);
    CHECK(still.height == 1024);
    const ImpostorLayout twelve = impostor_layout(4, 32, 12);  // 4 x 3 sheets of 128 pixels
    CHECK(twelve.cols == 4);
    CHECK(twelve.rows == 3);
    CHECK(twelve.width == 512);
    CHECK(twelve.height == 384);
    const ImpostorLayout most = impostor_layout(4, 16, kImpostorMaxFrames);
    CHECK(most.cols == 8);
    CHECK(most.rows == 8);
    // every frame has its own cell, in order
    int col = -1, row = -1;
    impostor_sheet_of(twelve, 0, col, row);
    CHECK((col == 0 && row == 0));
    impostor_sheet_of(twelve, 5, col, row);
    CHECK((col == 1 && row == 1));
    impostor_sheet_of(twelve, 11, col, row);
    CHECK((col == 3 && row == 2));
}

TEST_CASE("impostor animation: an atlas bigger than the cap says the numbers and the resolution that fits") {
    CHECK(impostor_layout_problem(8, 64, 12).empty());  // 4 x 3 sheets of 512
    CHECK(impostor_layout_problem(8, 128, 1).empty());  // a still atlas of 1024
    // 64 frames of 8 x 8 views of 128 pixels: 8 x 8 sheets of 1024 pixels = 8192 on a side
    const std::string why = impostor_layout_problem(8, 128, 64);
    CHECK(why.find("8192") != std::string::npos);
    CHECK(why.find("4096") != std::string::npos);
    CHECK(why.find("resolution of 362") != std::string::npos);
    // within 4096 on each side but over the texel cap
    CHECK(impostor_layout_problem(8, 64, 16).empty());             // 4 x 4 sheets of 512 = 2048 x 2048: fits
    const std::string many = impostor_layout_problem(8, 125, 36);  // 6 x 6 sheets of 1000 = 6000: too wide
    CHECK_FALSE(many.empty());
    // a still atlas keeps its own limit
    CHECK_FALSE(impostor_layout_problem(8, 1000, 1).empty());
}

TEST_CASE("impostor animation: the frame for a time loops, clamps, blends and never leaves 0..frames-1") {
    // 8 frames at 4 fps: a loop of 2 seconds
    const ImpostorAtlas loop = animated_atlas(8, 4.0f, true);
    CHECK(impostor_duration(loop) == doctest::Approx(2.0f));
    ImpostorFrameAt f = impostor_frame_at(loop, 0.0);
    CHECK(f.frame0 == 0);
    CHECK(f.blend == 0.0f);
    f = impostor_frame_at(loop, 0.25);  // exactly frame 1
    CHECK(f.frame0 == 1);
    CHECK(f.blend == 0.0f);
    f = impostor_frame_at(loop, 0.375);  // half way between 1 and 2
    CHECK(f.frame0 == 1);
    CHECK(f.frame1 == 2);
    CHECK(f.blend == doctest::Approx(0.5f));
    f = impostor_frame_at(loop, 1.875);  // between the last frame and the first again
    CHECK(f.frame0 == 7);
    CHECK(f.frame1 == 0);
    f = impostor_frame_at(loop, 2.25);  // wrapped
    CHECK(f.frame0 == 1);
    f = impostor_frame_at(loop, -0.25);  // before the start: the end of the loop
    CHECK(f.frame0 == 7);
    CHECK(f.frame1 == 0);
    // a clip that plays once: 8 frames reach the end at 7 / 4 seconds, then hold
    const ImpostorAtlas once = animated_atlas(8, 4.0f, false);
    f = impostor_frame_at(once, 1.75);
    CHECK(f.frame0 == 7);
    f = impostor_frame_at(once, 50.0);
    CHECK(f.frame0 == 7);
    CHECK(f.frame1 == 7);
    CHECK(f.blend == 0.0f);
    f = impostor_frame_at(once, -3.0);
    CHECK(f.frame0 == 0);
    CHECK(f.blend == 0.0f);
    // a bad time or a still atlas is frame 0
    CHECK(impostor_frame_at(loop, std::nan("")).frame0 == 0);
    CHECK(impostor_frame_at(ImpostorAtlas{}, 3.0).frame0 == 0);
    // any time stays inside the atlas
    for (int k = -40; k < 400; ++k) {
        f = impostor_frame_at(loop, double(k) * 0.0173);
        CHECK((f.frame0 >= 0 && f.frame0 < 8 && f.frame1 >= 0 && f.frame1 < 8));
        CHECK((f.blend >= 0.0f && f.blend < 1.0f));
    }
}

TEST_CASE("impostor animation: the file keeps frames, fps, clip and loop, a still file has none of them, and a bad one "
          "says where") {
    ImpostorAtlas still;
    still.views = 4;
    still.frameSize = 16;
    still.albedo = "a.png";
    still.normal = "n.png";
    const Json stillJson = impostor_to_json(still);
    for (const char* key : {"frames", "fps", "clip", "loop"}) CHECK_FALSE(stillJson.contains(key));
    auto stillBack = impostor_from_json(stillJson, "still.impostor.json");
    REQUIRE(stillBack.ok());
    CHECK(stillBack->frames == 1);
    CHECK_FALSE(stillBack->animated());

    ImpostorAtlas a = animated_atlas(12, 6.0f, false);
    const Json j = impostor_to_json(a);
    CHECK(j["frames"] == 12);
    CHECK(j["clip"] == "walk");
    CHECK(j["loop"] == false);
    auto back = impostor_from_json(j, "walk.impostor.json");
    REQUIRE(back.ok());
    CHECK(back->frames == 12);
    CHECK(back->fps == doctest::Approx(6.0f));
    CHECK(back->clip == "walk");
    CHECK_FALSE(back->loop);
    CHECK(impostor_to_json(*back) == j);

    auto expectBad = [&](const std::function<void(Json&)>& edit, const char* pointer) {
        Json bad = j;
        edit(bad);
        auto r = impostor_from_json(bad, "t.impostor.json");
        REQUIRE_FALSE(r.ok());
        CHECK_MESSAGE(r.error().message.find(pointer) != std::string::npos, r.error().message);
    };
    expectBad([](Json& b) { b["frames"] = 65; }, "/frames");
    expectBad([](Json& b) { b["frames"] = 0; }, "/frames");
    expectBad([](Json& b) { b.erase("fps"); }, "/fps");
    expectBad([](Json& b) { b["fps"] = -1; }, "/fps");
    expectBad([](Json& b) { b["loop"] = "yes"; }, "/loop");
    expectBad(
        [](Json& b) {
            b["frameSize"] = 700;
            b["frames"] = 64;
        },
        "/frames");  // over the cap
    expectBad([](Json& b) { b["cutBudget"] = 8; }, "/cutBudget");
}
