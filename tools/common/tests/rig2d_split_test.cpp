// rig2d.split: the pixel cut and the extending under (image_extend.h) on a stick figure drawn in code, and the command around it.
#include <doctest.h>

#include <cmath>

#include "asset_test_helpers.h"
#include "image_extend.h"

using namespace fa;
using namespace fa::testing;
using namespace fa::assets_detail;

namespace {

constexpr Rgba kBlue{30, 60, 200, 255};
constexpr Rgba kRed{200, 40, 30, 255};

// An arm lying on its side: the upper arm (blue) from x 10 to 59, the forearm (red) from 60 to 109, `w` px thick around row 50.
Image arm_picture(int w = 10) {
    Image img = make_image(120, 100);
    fill_rect(img, 10, 50 - w / 2, 50, w, kBlue);
    fill_rect(img, 60, 50 - w / 2, 50, w, kRed);
    return img;
}

std::vector<SplitBone> arm_bones() { return {{"upper", -1, 10, 50}, {"fore", 0, 60, 50}}; }

// `src` over `dst`, straight alpha.
Rgba over(Rgba src, Rgba dst) {
    if (src.a == 255 || dst.a == 0) return src;
    if (src.a == 0) return dst;
    const double sa = src.a / 255.0, da = dst.a / 255.0, oa = sa + da * (1 - sa);
    auto mix = [&](int s, int d) { return static_cast<std::uint8_t>(std::lround((s * sa + d * da * (1 - sa)) / oa)); };
    return {mix(src.r, dst.r), mix(src.g, dst.g), mix(src.b, dst.b), static_cast<std::uint8_t>(std::lround(oa * 255))};
}

// The parts drawn in order (parents behind children) with bone i turned `degrees[i]` about its joint, relative to its parent
// (a turned bone carries what hangs from it). Nearest-pixel sampling.
Image bend(const SplitResult& r, const std::vector<SplitBone>& bones, int width, int height,
           const std::vector<double>& degrees) {
    Image out = make_image(width, height);
    auto inverse = [&](auto&& self, int i, double& x, double& y) -> void {
        if (bones[i].parent >= 0) self(self, bones[i].parent, x, y);
        const double rad = degrees[i] * 3.14159265358979 / 180.0, c = std::cos(rad), s = std::sin(rad);
        const double dx = x - bones[i].x, dy = y - bones[i].y;
        x = c * dx + s * dy + bones[i].x;
        y = -s * dx + c * dy + bones[i].y;
    };
    for (std::size_t i = 0; i < r.parts.size(); ++i) {
        const SplitPart& p = r.parts[i];
        if (p.image.empty()) continue;
        for (int y = 0; y < height; ++y)
            for (int x = 0; x < width; ++x) {
                double sx = x + 0.5, sy = y + 0.5;
                inverse(inverse, static_cast<int>(i), sx, sy);
                const int ix = static_cast<int>(std::floor(sx)) - p.x, iy = static_cast<int>(std::floor(sy)) - p.y;
                if (ix < 0 || iy < 0 || ix >= p.image.width || iy >= p.image.height) continue;
                const Rgba c4 = get(p.image, ix, iy);
                if (c4.a > 0) fill_rect(out, x, y, 1, 1, over(c4, get(out, x, y)));
            }
    }
    return out;
}

// Pixels of the picture within `radius` of the joint that the bent figure leaves transparent.
int holes_around(const Image& bent, const Image& original, double jx, double jy, double radius) {
    int holes = 0;
    for (int y = 0; y < bent.height; ++y)
        for (int x = 0; x < bent.width; ++x) {
            const double dx = x + 0.5 - jx, dy = y + 0.5 - jy;
            if (dx * dx + dy * dy <= radius * radius && get(original, x, y).a > 0 && get(bent, x, y).a == 0) ++holes;
        }
    return holes;
}

// Pixels of the picture in the square of half-size `half` around the joint that the bent figure leaves transparent (a square,
// not a disc: its corners are farther than `half` from the joint).
int holes_in_box(const Image& bent, const Image& original, double jx, double jy, double half) {
    int holes = 0;
    for (int y = 0; y < bent.height; ++y)
        for (int x = 0; x < bent.width; ++x) {
            const double dx = x + 0.5 - jx, dy = y + 0.5 - jy;
            if (std::abs(dx) <= half && std::abs(dy) <= half && get(original, x, y).a > 0 && get(bent, x, y).a == 0)
                ++holes;
        }
    return holes;
}

}  // namespace

TEST_CASE("split_image: every opaque pixel lands in exactly one part, with its own colour") {
    const Image img = arm_picture();
    const SplitResult r = split_image(img, arm_bones(), 6);
    REQUIRE(r.parts.size() == 2);
    CHECK(r.opaque == 100 * 10);
    CHECK(r.parts[0].pixels + r.parts[1].pixels == r.opaque);
    CHECK(r.parts[0].pixels == 50 * 10);
    CHECK(r.jointsOutside.empty());
    CHECK(r.parts[0].pieces == 1);
    long owned = 0;
    for (int y = 0; y < img.height; ++y)
        for (int x = 0; x < img.width; ++x) {
            const int o = r.owner[std::size_t(y) * img.width + x];
            const bool opaque = get(img, x, y).a > 0;
            CHECK((o >= 0) == opaque);
            if (o < 0) continue;
            ++owned;
            const SplitPart& p = r.parts[o];
            CHECK(get(p.image, x - p.x, y - p.y) == get(img, x, y));
            // the parent has a child's pixel only as extension, in the colour of its own edge
            const SplitPart& q = r.parts[1 - o];
            const int qx = x - q.x, qy = y - q.y;
            if (qx >= 0 && qy >= 0 && qx < q.image.width && qy < q.image.height && get(q.image, qx, qy).a > 0)
                CHECK((o == 1 && get(q.image, qx, qy) == kBlue));
        }
    CHECK(owned == r.opaque);
    // The upper arm is carried into the forearm's territory in blue; the forearm has nothing to add.
    CHECK(get(r.parts[0].image, 62 - r.parts[0].x, 50 - r.parts[0].y) == kBlue);
    CHECK(r.parts[0].extended > 0);
    CHECK(r.parts[0].depth == 6);
    CHECK(r.parts[1].extended == 0);
}

TEST_CASE(
    "split_image: a bent joint shows no hole across the whole cut, for thin and thick limbs, ±30 and ±60 degrees") {
    for (const int w : {1, 2, 3, 10, 40}) {
        CAPTURE(w);
        const Image img = arm_picture(w);
        const double radius = w / 2.0 + 1;  // the half of the square that holds the whole cut, corners included
        const SplitResult automatic = split_image(img, arm_bones());
        const SplitResult asked = split_image(img, arm_bones(), w / 2 + 2);
        for (const double deg : {30.0, -30.0, 60.0, -60.0}) {
            CAPTURE(deg);
            CHECK(holes_in_box(bend(automatic, arm_bones(), 120, 100, {0, deg}), img, 60, 50, radius) == 0);
            CHECK(holes_in_box(bend(asked, arm_bones(), 120, 100, {0, deg}), img, 60, 50, radius) == 0);
        }
        // The rest pose is the picture again, extension or not.
        CHECK(diff_images(bend(automatic, arm_bones(), 120, 100, {0, 0}), img).differingPixels == 0);
    }
    // Without extension the wedge is open on the outer side; an extension thinner than the limb leaves its corner open.
    const Image img = arm_picture();
    const SplitResult none = split_image(img, arm_bones(), 0);
    CHECK(none.parts[0].extended == 0);
    CHECK(holes_around(bend(none, arm_bones(), 120, 100, {0, 60}), img, 60, 50, 6) > 0);
    CHECK(holes_around(bend(none, arm_bones(), 120, 100, {0, -60}), img, 60, 50, 6) > 0);
    const SplitResult thin = split_image(img, arm_bones(), 2);
    CHECK(holes_around(bend(thin, arm_bones(), 120, 100, {0, 60}), img, 60, 50, 6) > 0);
}

TEST_CASE("split_image: a wide piece on a short bone: the cut still covers its full width, corners included") {
    // A broad hip (80 px) over a short thigh (20 px): the cut at the thigh's joint is 80 px wide, far more than the search
    // radius the segments alone give.
    Image img = make_image(140, 140);
    fill_rect(img, 30, 20, 80, 40, kBlue);               // the hip, y 20..59
    fill_rect(img, 30, 60, 80, 20, kRed);                // the thigh, y 60..79
    fill_rect(img, 30, 80, 80, 40, {40, 170, 60, 255});  // the shin
    const std::vector<SplitBone> bones = {{"hip", -1, 70, 20}, {"thigh", 0, 70, 60}, {"shin", 1, 70, 80}};
    const SplitResult r = split_image(img, bones);
    REQUIRE(r.parts.size() == 3);
    CHECK(r.parts[0].depth >= 40);  // half of the 80 px cut
    // every column of the cut carries an extension, up to the outer corners
    CHECK(get(r.parts[0].image, 31 - r.parts[0].x, 62 - r.parts[0].y).a == 255);
    CHECK(get(r.parts[0].image, 108 - r.parts[0].x, 62 - r.parts[0].y).a == 255);
    for (const double deg : {30.0, -30.0}) {
        CAPTURE(deg);
        const Image bent = bend(r, bones, 140, 140, {0, deg, 0});
        // the band along the cut, over its whole width
        int holes = 0;
        for (int y = 57; y <= 63; ++y)
            for (int x = 30; x < 110; ++x)
                if (get(img, x, y).a > 0 && get(bent, x, y).a == 0) ++holes;
        CHECK(holes == 0);
    }
}

TEST_CASE("split_image: a chain of three bones: each joint turns without a hole, the turned bone carries its child") {
    Image img = make_image(180, 100);
    fill_rect(img, 10, 45, 50, 10, kBlue);
    fill_rect(img, 60, 45, 50, 10, kRed);
    fill_rect(img, 110, 45, 50, 10, {40, 170, 60, 255});
    const std::vector<SplitBone> bones = {{"a", -1, 10, 50}, {"b", 0, 60, 50}, {"c", 1, 110, 50}};
    const SplitResult r = split_image(img, bones);
    REQUIRE(r.parts.size() == 3);
    CHECK(r.parts[0].pixels == 500);
    CHECK(r.parts[1].pixels == 500);
    CHECK(r.parts[2].pixels == 500);
    CHECK(r.parts[0].extended > 0);  // a under b
    CHECK(r.parts[1].extended > 0);  // b under c
    CHECK(r.parts[2].extended == 0);
    CHECK(diff_images(bend(r, bones, 180, 100, {0, 0, 0}), img).differingPixels == 0);
    for (const double deg : {60.0, -60.0}) {
        CAPTURE(deg);
        CHECK(holes_around(bend(r, bones, 180, 100, {0, deg, 0}), img, 60, 50, 6) == 0);
        CHECK(holes_around(bend(r, bones, 180, 100, {0, 0, deg}), img, 110, 50, 6) == 0);
        CHECK(holes_around(bend(r, bones, 180, 100, {0, deg, deg}), img, 60, 50, 6) == 0);
    }
}

TEST_CASE("split_image: a child shorter than the extension: the parent is carried under the grandchild too") {
    Image img = make_image(120, 100);
    fill_rect(img, 10, 45, 50, 10, kBlue);
    fill_rect(img, 60, 45, 4, 10, kRed);
    fill_rect(img, 64, 45, 46, 10, {40, 170, 60, 255});
    const std::vector<SplitBone> bones = {{"a", -1, 10, 50}, {"b", 0, 60, 50}, {"c", 1, 64, 50}};
    const SplitResult r = split_image(img, bones, 6);
    REQUIRE(r.parts[0].depth == 6);
    CHECK(r.parts[1].pixels == 40);
    // 65 is in the grandchild, 6 pixels from the cut at x = 59
    CHECK(get(r.parts[0].image, 65 - r.parts[0].x, 50 - r.parts[0].y) == kBlue);
    CHECK(get(r.parts[0].image, 66 - r.parts[0].x, 50 - r.parts[0].y).a == 0);
    CHECK(diff_images(bend(r, bones, 120, 100, {0, 0, 0}), img).differingPixels == 0);
}

TEST_CASE("split_image: translucent edges keep the rest pose, and get no extension under them") {
    Image img = arm_picture();
    fill_rect(img, 10, 45, 100, 1,
              {kBlue.r, kBlue.g, kBlue.b, 128});  // the top row of the whole arm is half transparent
    fill_rect(img, 60, 45, 50, 1, {kRed.r, kRed.g, kRed.b, 128});
    fill_rect(img, 10, 54, 100, 1, {kBlue.r, kBlue.g, kBlue.b, 90});
    fill_rect(img, 60, 54, 50, 1, {kRed.r, kRed.g, kRed.b, 90});
    const SplitResult r = split_image(img, arm_bones());
    CHECK(get(r.parts[0].image, 62 - r.parts[0].x, 45 - r.parts[0].y).a == 0);
    CHECK(get(r.parts[0].image, 62 - r.parts[0].x, 50 - r.parts[0].y) == kBlue);
    CHECK(diff_images(bend(r, arm_bones(), 120, 100, {0, 0}), img, 0.0f).differingPixels == 0);
}

TEST_CASE("split_image: a part of several islands counts its pieces; a bone that gets nothing has an empty part") {
    Image img = arm_picture();
    fill_rect(img, 5, 5, 5, 5, kBlue);  // a stray bit far from the arm, nearest to the upper arm
    const SplitResult r = split_image(img, arm_bones(), 4);
    CHECK(r.parts[0].pieces == 2);
    CHECK(r.parts[1].pieces == 1);
    CHECK(r.parts[0].pixels + r.parts[1].pixels == r.opaque);

    // A bone on the joint of another one: the tie goes to the lower index, so it has no pixel of its own.
    const SplitResult t =
        split_image(arm_picture(), {{"upper", -1, 10, 50}, {"fore", 0, 60, 50}, {"twin", 1, 60, 50}}, 4);
    CHECK(t.parts[2].pixels == 0);
    CHECK(t.parts[2].image.empty());
    CHECK(t.parts[0].pixels + t.parts[1].pixels == t.opaque);
}

TEST_CASE("split_image: the same input gives the same bytes; the default extension follows the figure") {
    const Image img = arm_picture();
    const SplitResult a = split_image(img, arm_bones()), b = split_image(img, arm_bones());
    REQUIRE(a.parts.size() == b.parts.size());
    CHECK(a.owner == b.owner);
    CHECK(a.extend == 2);
    CHECK(a.parts[0].depth == 6);  // half the cut's width, more than the default
    for (std::size_t i = 0; i < a.parts.size(); ++i) {
        CHECK(a.parts[i].image.rgba == b.parts[i].image.rgba);
        CHECK(a.parts[i].x == b.parts[i].x);
        CHECK(a.parts[i].y == b.parts[i].y);
    }
    Image tall = make_image(40, 300);
    fill_rect(tall, 10, 0, 20, 200, kBlue);
    CHECK(default_extend(tall) == 8);
    CHECK(default_extend(make_image(4, 4)) == 2);
}

TEST_CASE("split_image: a joint on a transparent pixel is reported") {
    const Image img = arm_picture();
    const SplitResult r = split_image(img, {{"upper", -1, 10, 50}, {"fore", 0, 60, 50}, {"far", 1, 5, 5}}, 4);
    REQUIRE(r.jointsOutside.size() == 1);
    CHECK(r.jointsOutside[0] == "far");
    CHECK(r.parts[0].pixels + r.parts[1].pixels + r.parts[2].pixels == r.opaque);
}

namespace {

// A vertical stick, 10 px wide, rows 10..109, in a 100 x 120 picture.
void write_stick(const AssetsProject& p, const char* rel = "assets/stick.png") {
    Image img = make_image(100, 120);
    fill_rect(img, 45, 10, 10, 100, kBlue);
    fill_rect(img, 45, 60, 10, 50, kRed);
    write_png(p.file(rel), img);
}

Json stick_joints() {
    return Json::array({{{"name", "chain_1"}, {"x", 50}, {"y", 10}}, {{"name", "chain_2"}, {"x", 50}, {"y", 60}}});
}

}  // namespace

TEST_CASE("rig2d.split writes the part PNGs and hands them to the builder") {
    AssetsProject p;
    write_stick(p);
    const CommandResult r = p.call("rig2d.split", {{"image", "assets/stick.png"},
                                                   {"template", "chain"},
                                                   {"joints", stick_joints()},
                                                   {"extend", 6},
                                                   {"out", "prefabs/stick.prefab.json"}});
    // The part PNGs are written before the rig is built; the builder's answer is not this test's business.
    REQUIRE(p.exists("prefabs/stick.parts/chain_1.png"));
    REQUIRE(p.exists("prefabs/stick.parts/chain_2.png"));
    const Image top = read_png(p.file("prefabs/stick.parts/chain_1.png"));
    const Image bottom = read_png(p.file("prefabs/stick.parts/chain_2.png"));
    CHECK(top.height >= 50 + 6);
    CHECK(bottom.height == 50 + 2);  // only the parent is carried under its child
    if (r.ok) {
        CHECK(p.exists("prefabs/stick.prefab.json"));
        CHECK(r.result["split"]["extend"] == 6);
        CHECK(r.result["split"]["parts"].size() == 2);
        CHECK(r.result["split"]["parts"][0]["pixels"].get<long>() +
                  r.result["split"]["parts"][1]["pixels"].get<long>() ==
              100 * 10);
    }

    // The parts are in the way of a second run until `overwrite`.
    // The prefab in the way, without overwrite, is refused before any part is written.
    CHECK(p.exists("prefabs/stick.parts/chain_1.png"));
    const Json again = {{"image", "assets/stick.png"},
                        {"template", "chain"},
                        {"joints", stick_joints()},
                        {"out", "prefabs/stick.prefab.json"}};
    CommandResult second = p.call("rig2d.split", again);
    REQUIRE_FALSE(second.ok);
    CHECK(second.error.dump().find("overwrite") != std::string::npos);
    Json over = again;
    over["overwrite"] = true;
    const CommandResult third = p.call("rig2d.split", over);
    if (!third.ok) CHECK(third.error.dump().find("already there") == std::string::npos);
}

TEST_CASE("rig2d.split teaches on a wrong joint and writes nothing") {
    AssetsProject p;
    write_stick(p);
    auto call = [&](Json joints, const char* tmpl = "chain") {
        return p.call("rig2d.split", {{"image", "assets/stick.png"},
                                      {"template", tmpl},
                                      {"joints", std::move(joints)},
                                      {"out", "prefabs/s.prefab.json"}});
    };
    CommandResult r =
        call(Json::array({{{"name", "chain_x"}, {"x", 50}, {"y", 10}}, {{"name", "chain_2"}, {"x", 50}, {"y", 60}}}));
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find("/joints/0/name") != std::string::npos);
    CHECK(r.error.dump().find("chain_1") != std::string::npos);  // did you mean

    r = call(Json::array({{{"name", "chain_1"}, {"x", 50}, {"y", 10}}}));
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find("chain_2") != std::string::npos);  // the missing required joint, named

    r = call(Json::array({{{"name", "chain_1"}, {"x", 50}, {"y", 10}}, {{"name", "chain_1"}, {"x", 50}, {"y", 60}}}));
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find("twice") != std::string::npos);

    r = call(Json::array({{{"name", "chain_1"}, {"x", 50}, {"y", 10}}, {{"name", "chain_2"}, {"x", 500}, {"y", 60}}}));
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find("/joints/1") != std::string::npos);
    CHECK(r.error.dump().find("(500, 60)") != std::string::npos);  // the coordinates as given, no trailing zeros

    r = call(Json::array({{{"name", "chain_1"}, {"x", "50"}, {"y", 10}}, {{"name", "chain_2"}, {"x", 50}, {"y", 60}}}));
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find("/joints/0/x") != std::string::npos);

    r = call(stick_joints(), "chains");
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find("chain") != std::string::npos);

    r = p.call("rig2d.split", {{"image", "assets/stick.png"}, {"joints", stick_joints()}, {"out", "prefabs/s.json"}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find(".prefab.json") != std::string::npos);

    CHECK_FALSE(p.exists("prefabs/s.parts/chain_1.png"));
    CHECK_FALSE(p.exists("prefabs/s.prefab.json"));
}

TEST_CASE("rig2d.split reports what the cut found: stray pieces, a bone with no pixel, a joint on nothing") {
    AssetsProject p;
    Image img = make_image(100, 130);
    fill_rect(img, 45, 10, 10, 100, kBlue);
    fill_rect(img, 5, 114, 5, 5, kRed);  // a stray bit
    write_png(p.file("assets/stray.png"), img);
    const CommandResult r =
        p.call("rig2d.split", {{"image", "assets/stray.png"},
                               {"template", "chain"},
                               {"joints", Json::array({{{"name", "chain_1"}, {"x", 50}, {"y", 10}},
                                                       {{"name", "chain_2"}, {"x", 50}, {"y", 60}},
                                                       {{"name", "chain_3"}, {"x", 90}, {"y", 125}}})},
                               {"out", "prefabs/stray.prefab.json"}});
    // The warnings are in the answer when the rig is built, and in the error's hint when it is not (the builder is another package).
    const std::string text = r.ok ? r.result.dump() : r.error.dump();
    CHECK(text.find("separate pieces") != std::string::npos);
    CHECK(text.find("got no pixel") != std::string::npos);
    CHECK(text.find("transparent pixel") != std::string::npos);
    CHECK(p.exists("prefabs/stray.parts/chain_2.png"));
    CHECK_FALSE(p.exists("prefabs/stray.parts/chain_3.png"));
    if (!r.ok) CHECK(text.find("stray.parts") != std::string::npos);

    // A prefab that is already there, without overwrite: refused before a part is written.
    write_all(p.file("prefabs/there.prefab.json"), "{}");
    const CommandResult there = p.call("rig2d.split", {{"image", "assets/stray.png"},
                                                       {"template", "chain"},
                                                       {"joints", stick_joints()},
                                                       {"out", "prefabs/there.prefab.json"}});
    REQUIRE_FALSE(there.ok);
    CHECK(there.error.dump().find("overwrite") != std::string::npos);
    CHECK_FALSE(p.exists("prefabs/there.parts/chain_1.png"));
}
