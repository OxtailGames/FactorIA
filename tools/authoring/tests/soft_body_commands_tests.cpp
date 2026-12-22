// M116: softbody.outline_from_sprite (tools/authoring/src/soft_body_commands.cpp): the outline of a SoftBody2D traced around the
// opaque pixels of a Sprite, with nothing moving on screen, and the errors for a picture that has no single outline.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <filesystem>
#include <fstream>
#include <functional>
#include <optional>
#include <string>
#include <vector>

#include "fa/authoring/authoring.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/runtime/engine.h"
#include "fa/scene/bounds.h"
#include "fa/scene/components.h"
#include "fa/scene/soft_body2d.h"
#include "fa/scene/world.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

std::string message_of(const CommandResult& r) { return r.error.value("message", std::string()); }
std::string hint_of(const CommandResult& r) { return r.error.value("hint", std::string()); }

struct Project {
    stdfs::path dir;
    Engine e;
    Project() {
        authoring::install();
        dir = fs::make_temp_dir("fa_soft_outline").value();
        stdfs::create_directories(dir / "scenes");
        stdfs::create_directories(dir / "assets");
        std::ofstream(dir / "factoria.json", std::ios::binary)
            << R"({"format":"factoria.project/1","name":"Soft","id":"com.example.soft","mainScene":"scenes/main.scene.json","display":{"width":320,"height":180}})";
        std::ofstream(dir / "scenes/main.scene.json", std::ios::binary)
            << R"({"format": "factoria.scene/1", "entities": []})";
        // 64 x 64 pictures: a disc right of the middle and above it, two squares apart, and nothing.
        picture("disc", [](int x, int y) { return std::hypot(x + 0.5 - 40, y + 0.5 - 24) <= 20; });
        picture("two", [](int x, int y) { return y >= 8 && y < 24 && (x < 16 || x >= 48); });
        picture("none", [](int, int) { return false; });
        // A square with its corners cut 14 pixels along each side.
        picture("notched", [](int x, int y) { return std::min(x, 63 - x) + std::min(y, 63 - y) >= 14; });
        picture("diamond", [](int x, int y) { return std::abs(x + 0.5 - 32) + std::abs(y + 0.5 - 32) <= 32; });
        picture("ring", [](int x, int y) {
            const double d = std::hypot(x + 0.5 - 32, y + 0.5 - 32);
            return (d <= 30 && d >= 20) || d <= 5;  // a dot inside the hole is part of the ring's body
        });
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        c.memoryStorage = true;
        std::string err;
        REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    }
    ~Project() {
        e.shutdown();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void picture(const std::string& name, const std::function<bool(int, int)>& opaque) {
        Image img;
        img.width = img.height = 64;
        img.rgba.assign(64 * 64 * 4, 0);
        for (int y = 0; y < 64; ++y)
            for (int x = 0; x < 64; ++x) {
                std::uint8_t* p = &img.rgba[(std::size_t(y) * 64 + std::size_t(x)) * 4];
                p[0] = 200, p[1] = 80, p[2] = 40;
                p[3] = opaque(x, y) ? 255 : 0;
            }
        const auto png = encode_png(img);
        std::ofstream f(dir / "assets" / (name + ".png"), std::ios::binary);
        f.write(reinterpret_cast<const char*>(png.data()), std::streamsize(png.size()));
    }
    Entity sprite(const std::string& picture, const Json& extra = Json::object()) {
        Json s = Json::object({{"texture", "assets/" + picture + ".png"}});
        for (const auto& [k, v] : extra.items()) s[k] = v;
        const CommandResult r =
            e.commands().call("scene.spawn", Json{{"name", "blob"}, {"components", Json{{"Sprite", s}}}});
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return e.world().find_by_id(r.result.value("id", std::string()));
    }
    CommandResult trace(Entity x, const Json& extra = Json::object()) {
        Json a = Json::object({{"entity", e.world().id_of(x)}});
        for (const auto& [k, v] : extra.items()) a[k] = v;
        return e.commands().call("softbody.outline_from_sprite", a);
    }
};

std::vector<Vec2> outline_of(const SoftBody2D& b) {
    std::vector<Vec2> out;
    for (std::size_t i = 0; i + 1 < b.points.size(); i += 2) out.push_back({b.points[i], b.points[i + 1]});
    return out;
}

bool inside(const std::vector<Vec2>& p, Vec2 q) {
    bool in = false;
    for (std::size_t i = 0, j = p.size() - 1; i < p.size(); j = i++)
        if ((p[i].y > q.y) != (p[j].y > q.y) && q.x < p[i].x + (p[j].x - p[i].x) * (q.y - p[i].y) / (p[j].y - p[i].y))
            in = !in;
    return in;
}

}  // namespace

TEST_CASE("softbody.outline_from_sprite: the outline follows the picture and nothing moves") {
    Project p;
    const Entity x = p.sprite("disc", Json{{"size", {128, 128}}});  // 2 world units a texel
    World& w = p.e.world();
    w.get<Transform>(x)->position = {100, 50, 0};
    const Entity child = w.create("eye");
    w.set_parent(child, x);
    w.get<Transform>(child)->position = {10, 4, 0};

    const CommandResult r = p.trace(x, Json{{"points", 20}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result.value("points", 0) == 20);
    CHECK(r.result.value("added", std::string()) == "SoftBody2D");
    const SoftBody2D* body = w.get<SoftBody2D>(x);
    REQUIRE(body);
    CHECK(body->shape == SoftBody2DShape::Polygon);
    CHECK(body->preset == SoftBody2DPreset::Jelly);
    const std::vector<Vec2> points = outline_of(*body);
    REQUIRE(points.size() == 20);

    // The disc's centre is 8 texels right and 8 up from the picture's: the entity is there now.
    const Vec3 at = w.get<Transform>(x)->position;
    CHECK(at.x == doctest::Approx(116).epsilon(0.02));
    CHECK(at.y == doctest::Approx(66).epsilon(0.03));
    // Pivot and child were taken back by the same.
    const Sprite* s = w.get<Sprite>(x);
    CHECK(s->pivot.x == doctest::Approx(0.5 + (at.x - 100) / 128.0).epsilon(0.001));
    CHECK(s->pivot.y == doctest::Approx(0.5 + (at.y - 50) / 128.0).epsilon(0.001));
    CHECK(w.get<Transform>(child)->position.x + at.x == doctest::Approx(110).epsilon(0.001));
    CHECK(w.get<Transform>(child)->position.y + at.y == doctest::Approx(54).epsilon(0.001));
    // Around the disc (radius 40 world units), and close to it.
    Vec2 mean{};
    for (const Vec2& q : points) {
        mean += q;
        CHECK(length(q) >= 38.0f);
        CHECK(length(q) <= 46.0f);
    }
    CHECK(std::fabs(mean.x) < 0.5f);
    CHECK(std::fabs(mean.y) < 0.5f);
    CHECK(soft_body2d_area(points) > 0.0f);  // counter-clockwise
    CHECK(soft_body2d_outline(*body).size() == 20);
}

TEST_CASE("softbody.outline_from_sprite: flips, regions, holes and an existing body") {
    Project p;
    World& w = p.e.world();
    // flipX shows the disc left of the middle, flipY below it.
    const Entity x = p.sprite("disc", Json{{"flipX", true}, {"flipY", true}});
    w.add<SoftBody2D>(x).preset = SoftBody2DPreset::Slime;
    const CommandResult r = p.trace(x);
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK_FALSE(r.result.contains("added"));
    CHECK(r.result.value("points", 0) == 24);
    CHECK(w.get<SoftBody2D>(x)->preset == SoftBody2DPreset::Slime);
    {
        const Vec3 at = w.get<Transform>(x)->position;
        for (const Vec2& q : outline_of(*w.get<SoftBody2D>(x))) {
            const float d = length(Vec2{at.x + q.x, at.y + q.y} - Vec2{-8, -8});
            CHECK(d >= 18.0f);
            CHECK(d <= 24.0f);
        }
    }

    // A region of one of the two squares: one part. Its 16 x 16 pixels are the whole sprite; long sides get points too.
    const Entity y = p.sprite("two", Json{{"region", {48, 8, 16, 16}}});
    const CommandResult half = p.trace(y, Json{{"points", 8}});
    REQUIRE_MESSAGE(half.ok, half.error.dump());
    const std::vector<Vec2> square = outline_of(*w.get<SoftBody2D>(y));
    REQUIRE(square.size() == 8);
    for (const Vec2& q : square) CHECK(std::max(std::fabs(q.x), std::fabs(q.y)) == doctest::Approx(8));
    CHECK(inside(square, {0, 0}));

    // A ring with a dot in its hole is one body.
    const Entity z = p.sprite("ring");
    const CommandResult ring = p.trace(z);
    REQUIRE_MESSAGE(ring.ok, ring.error.dump());
    CHECK(inside(outline_of(*w.get<SoftBody2D>(z)), {0, 0}));
}

TEST_CASE("softbody.outline_from_sprite: a 9-slice is traced as it is drawn") {
    Project p;
    World& w = p.e.world();
    // Where the top edge of the 200 x 100 sprite's outline starts and ends.
    auto top_edge = [&](const Json& slice, bool flipX) {
        const Entity e = p.sprite("notched", Json{{"size", {200, 100}}, {"slice", slice}, {"flipX", flipX}});
        const CommandResult r = p.trace(e);
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        const Vec3 at = w.get<Transform>(e)->position;
        Vec2 ends{1000, -1000};
        for (const Vec2& q : outline_of(*w.get<SoftBody2D>(e))) {
            if (at.y + q.y < 49) continue;
            ends.x = std::min(ends.x, at.x + q.x);
            ends.y = std::max(ends.y, at.x + q.x);
        }
        return ends;
    };
    // The cut corners are inside the borders, which keep their size: 14 pixels, not the 44 units of a stretched picture.
    const Vec2 sliced = top_edge(Json{16, 16, 16, 16}, false);
    CHECK(sliced.x < -80);
    CHECK(sliced.y > 80);
    // No right border, mirrored: the left of the screen shows it, stretched, and the right keeps the source's left one.
    const Vec2 flipped = top_edge(Json{16, 16, 0, 16}, true);
    CHECK(flipped.x > -66);
    CHECK(flipped.x < -40);
    CHECK(flipped.y > 80);
}

TEST_CASE("softbody.outline_from_sprite: an edge bends where it crosses a 9-slice border") {
    Project p;
    World& w = p.e.world();
    const Entity e = p.sprite("diamond", Json{{"size", {200, 100}}, {"slice", {16, 16, 16, 16}}});
    for (const int points : {8, 24}) {
        CAPTURE(points);
        const CommandResult r = p.trace(e, Json{{"points", points}});
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        CHECK(r.result.value("points", 0) == points);
        const Vec3 at = w.get<Transform>(e)->position;
        // Texel (16, 16) is on the diamond's edge and is drawn 16 units from both sides: (-84, 34). The straight edge between
        // the corners passes at y = 8 there.
        const std::vector<Vec2> outline = outline_of(*w.get<SoftBody2D>(e));
        for (const Vec2 q : {Vec2{-80, 28}, Vec2{80, 28}, Vec2{80, -28}, Vec2{-80, -28}})
            CHECK(inside(outline, {q.x - at.x, q.y - at.y}));
        CHECK_FALSE(inside(outline, {-92 - at.x, 42 - at.y}));
    }
}

TEST_CASE("softbody.outline_from_sprite: the bounds of a deformed 9-slice are those of what is drawn") {
    Project p;
    World& w = p.e.world();
    // The disc leaves 20 texels empty on its left: 20 units through the border, not the 62 of a stretched picture.
    const Entity e =
        p.sprite("disc", Json{{"size", {200, 100}}, {"slice", {20, 16, 16, 16}}, {"region", {0, 0, 64, 64}}});
    REQUIRE(p.trace(e).ok);
    SoftBody2D& body = *w.get<SoftBody2D>(e);
    std::vector<float> dents(body.points.size(), 0.0f);
    dents[0] = 0.01f;
    body.dents.assign(dents.data(), dents.size());
    const std::optional<Rect> box = entity_world_rect(w, e);
    REQUIRE(box);
    CHECK(box->x == doctest::Approx(-100.0f).epsilon(0.01));
    CHECK(box->w == doctest::Approx(200.0f).epsilon(0.01));
}

TEST_CASE("softbody.outline_from_sprite: pictures with no single outline teach and change nothing") {
    Project p;
    World& w = p.e.world();
    const Entity two = p.sprite("two");
    const CommandResult r = p.trace(two);
    CHECK_FALSE(r.ok);
    CHECK(message_of(r).find("2 separate opaque parts") != std::string::npos);
    CHECK(hint_of(r).find("Sprite.region") != std::string::npos);
    CHECK_FALSE(w.has<SoftBody2D>(two));
    CHECK(w.get<Sprite>(two)->pivot == Vec2{0.5f, 0.5f});

    const Entity none = p.sprite("none");
    const CommandResult empty = p.trace(none);
    CHECK_FALSE(empty.ok);
    CHECK(message_of(empty).find("no pixel") != std::string::npos);

    const Entity rigid = p.sprite("disc");
    w.add<RigidBody2D>(rigid);
    const CommandResult conflict = p.trace(rigid);
    CHECK_FALSE(conflict.ok);
    CHECK(message_of(conflict).find("RigidBody2D") != std::string::npos);

    const Entity bare = w.create("bare");
    const CommandResult noSprite = p.trace(bare);
    CHECK_FALSE(noSprite.ok);
    CHECK(hint_of(noSprite).find("Sprite") != std::string::npos);
}
