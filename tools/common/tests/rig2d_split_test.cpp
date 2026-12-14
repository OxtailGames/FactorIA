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

// An arm lying on its side: the upper arm (blue) from x 10 to 59, the forearm (red) from 60 to 109, 10 px thick (rows 45..54).
Image arm_picture() {
    Image img = make_image(120, 100);
    fill_rect(img, 10, 45, 50, 10, kBlue);
    fill_rect(img, 60, 45, 50, 10, kRed);
    return img;
}

std::vector<SplitBone> arm_bones() { return {{"upper", -1, 10, 50}, {"fore", 0, 60, 50}}; }

// The picture with the forearm turned `degrees` about the elbow (60, 50), over the upper arm: nearest-pixel sampling.
Image bend(const SplitResult& r, int width, int height, double degrees) {
    Image out = make_image(width, height);
    auto over = [&](const SplitPart& p, double deg) {
        const double c = std::cos(deg * 3.14159265358979 / 180.0), s = std::sin(deg * 3.14159265358979 / 180.0);
        for (int y = 0; y < height; ++y)
            for (int x = 0; x < width; ++x) {
                const double dx = x + 0.5 - p.jointX, dy = y + 0.5 - p.jointY;
                const double sx = c * dx + s * dy + p.jointX, sy = -s * dx + c * dy + p.jointY;
                const int ix = static_cast<int>(std::floor(sx)) - p.x, iy = static_cast<int>(std::floor(sy)) - p.y;
                if (ix < 0 || iy < 0 || ix >= p.image.width || iy >= p.image.height) continue;
                const Rgba c4 = get(p.image, ix, iy);
                if (c4.a > 0) fill_rect(out, x, y, 1, 1, c4);
            }
    };
    over(r.parts[0], 0);
    over(r.parts[1], degrees);
    return out;
}

int holes_around_elbow(const Image& bent) {
    int holes = 0;
    for (int y = 0; y < bent.height; ++y)
        for (int x = 0; x < bent.width; ++x) {
            const double dx = x + 0.5 - 60, dy = y + 0.5 - 50;
            if (dx * dx + dy * dy <= 16.0 && get(bent, x, y).a == 0) ++holes;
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
    CHECK(r.parts[1].extended == 0);
}

TEST_CASE("split_image: a forearm bent 60 degrees shows no hole at the elbow with extend, and a hole without") {
    const Image img = arm_picture();
    const SplitResult with = split_image(img, arm_bones(), 8);
    const SplitResult without = split_image(img, arm_bones(), 0);
    CHECK(without.parts[0].extended == 0);
    CHECK(holes_around_elbow(bend(without, 120, 100, 60)) > 0);
    CHECK(holes_around_elbow(bend(without, 120, 100, -60)) > 0);
    CHECK(holes_around_elbow(bend(with, 120, 100, 60)) == 0);
    CHECK(holes_around_elbow(bend(with, 120, 100, -60)) == 0);
    // The rest pose is the picture again, extension or not.
    const Image rest = bend(with, 120, 100, 0);
    CHECK(diff_images(rest, img).differingPixels == 0);
}

TEST_CASE("split_image: the same input gives the same bytes; the default extension follows the figure") {
    const Image img = arm_picture();
    const SplitResult a = split_image(img, arm_bones()), b = split_image(img, arm_bones());
    REQUIRE(a.parts.size() == b.parts.size());
    CHECK(a.owner == b.owner);
    CHECK(a.extend == 2);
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

TEST_CASE("split_image: a joint on a transparent pixel is reported, a bone with no pixels has an empty part") {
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
