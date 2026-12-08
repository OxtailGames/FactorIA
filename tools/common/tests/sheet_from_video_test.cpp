// image.sheet_from_video and the functions under it (best_loop, key_clip_background; fa/tooling/sheet_tools.h, M81).
#include <doctest.h>

#include <algorithm>
#include <cstdint>
#include <filesystem>
#include <vector>

#include "asset_test_helpers.h"
#include "fa/tooling/sheet_tools.h"
#include "fa_test_paths.h"

using namespace fa;
using namespace fa::testing;
namespace stdfs = std::filesystem;

namespace {

// A 6-pixel-wide frame with a 1-pixel red bar at x = i: six different frames that go round.
Image bar_frame(int i) {
    Image img = make_image(6, 4, {0, 0, 0, 255});
    fill_rect(img, i, 0, 1, 4, {255, 0, 0, 255});
    return img;
}

// Deterministic noise of +-amount levels on every colour channel (MPEG block noise stand-in).
std::uint8_t noisy(int value, std::uint32_t& state, int amount) {
    state = state * 1664525u + 1013904223u;
    const int d = int((state >> 24) % std::uint32_t(2 * amount + 1)) - amount;
    return std::uint8_t(std::clamp(value + d, 0, 255));
}

Image green_screen(int w, int h, int subjectX, std::uint32_t seed) {
    Image img = make_image(w, h, {0, 255, 0, 255});
    fill_rect(img, subjectX, 4, 6, 8, {200, 30, 30, 255});
    std::uint32_t state = seed;
    for (std::size_t i = 0; i < img.rgba.size(); i += 4)
        for (std::size_t c = 0; c < 3; ++c) img.rgba[i + c] = noisy(img.rgba[i + c], state, 6);
    return img;
}

struct VideoProject : AssetsProject {
    VideoProject() { write_all(file("assets/video/intro.mpg"), read_all(FA_VIDEO_FIXTURE)); }
    CommandResult sheet(Json args) const {
        if (!args.contains("path")) args["path"] = "assets/video/intro.mpg";
        return call("image.sheet_from_video", args);
    }
    Json ok_sheet(Json args) const {
        CommandResult r = sheet(std::move(args));
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result;
    }
    std::string message(const CommandResult& r) const {
        return r.error.value("message", std::string()) + " | " + r.error.value("hint", std::string());
    }
};

}  // namespace

TEST_CASE("best_loop: a cycle of 6 frames repeated twice gives one cycle with a perfect seam") {
    std::vector<Image> frames;
    for (int round = 0; round < 2; ++round)
        for (int i = 0; i < 6; ++i) frames.push_back(bar_frame(i));
    auto loop = best_loop(frames, 3);
    REQUIRE(loop.ok());
    CHECK(loop->start == 0);
    CHECK(loop->end == 5);
    CHECK(loop->seamError == doctest::Approx(0.0));
}

TEST_CASE("best_loop: three exact cycles still give one cycle") {
    std::vector<Image> frames;
    for (int round = 0; round < 3; ++round)
        for (int i = 0; i < 6; ++i) frames.push_back(bar_frame(i));
    auto loop = best_loop(frames, 3);
    REQUIRE(loop.ok());
    CHECK(loop->end - loop->start + 1 == 6);
    CHECK(loop->start == 0);
    CHECK(loop->seamError == doctest::Approx(0.0));
}

TEST_CASE("best_loop: cycles seen through small noise still give one cycle") {
    std::vector<Image> frames;
    std::uint32_t state = 7u;
    for (int round = 0; round < 3; ++round)
        for (int i = 0; i < 6; ++i) {
            Image f = bar_frame(i);
            for (std::size_t k = 0; k < f.rgba.size(); k += 4)
                for (std::size_t c = 0; c < 3; ++c) f.rgba[k + c] = noisy(f.rgba[k + c], state, 3);
            frames.push_back(f);
        }
    auto loop = best_loop(frames, 3);
    REQUIRE(loop.ok());
    CHECK(loop->end - loop->start + 1 == 6);
    CHECK(loop->seamError < 0.05);
}

TEST_CASE("best_loop: starts where the cycle comes round, and honours minLength") {
    std::vector<Image> frames;  // one lead-in frame, then the cycle twice
    frames.push_back(make_image(6, 4, {0, 0, 255, 255}));
    for (int round = 0; round < 2; ++round)
        for (int i = 0; i < 6; ++i) frames.push_back(bar_frame(i));
    auto loop = best_loop(frames, 6);
    REQUIRE(loop.ok());
    CHECK(loop->end - loop->start + 1 >= 6);
    CHECK(loop->seamError == doctest::Approx(0.0));
    CHECK(loop->start >= 1);             // never includes the lead-in
    auto whole = best_loop(frames, 20);  // fewer frames than minLength: the whole run
    REQUIRE(whole.ok());
    CHECK(whole->start == 0);
    CHECK(whole->end == int(frames.size()) - 1);
}

TEST_CASE("best_loop: frames of different sizes, or none, are refused with the fix") {
    std::vector<Image> frames = {bar_frame(0), make_image(5, 4, {0, 0, 0, 255}), bar_frame(1)};
    auto r = best_loop(frames, 2);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("frame 1 is 5x4 but frame 0 is 6x4") != std::string::npos);
    CHECK_FALSE(r.error().hint.empty());
    CHECK_FALSE(best_loop(std::vector<Image>{}, 2).ok());
    CHECK_FALSE(best_loop(std::vector<Image>{bar_frame(0)}, 0).ok());
}

TEST_CASE("key_clip_background: one colour for noisy frames, no flicker, the subject stays") {
    std::vector<Image> frames;
    for (int i = 0; i < 5; ++i) frames.push_back(green_screen(24, 16, 3 + i * 2, 100u + std::uint32_t(i)));
    auto r = key_clip_background(frames);
    REQUIRE(r.ok());
    CHECK(int(r->colour.g) > 245);
    CHECK(int(r->colour.r) < 10);
    CHECK(r->borderShare > 0.95f);
    for (int i = 0; i < 5; ++i) {
        const Image& f = frames[std::size_t(i)];
        CHECK(get(f, 0, 0).a == 0);  // the background is gone, noise included
        CHECK(get(f, 23, 15).a == 0);
        CHECK(get(f, 3 + i * 2 + 2, 7).a == 255);  // the subject is still there
        CHECK(get(f, 3 + i * 2 + 2, 7).r > 150);
    }
    CHECK(r->coverage > 0.6f);
    CHECK(r->coverage < 0.95f);
}

TEST_CASE("key_clip_background: a given colour, a border that is not flat, and mixed sizes") {
    std::vector<Image> frames = {green_screen(24, 16, 5, 1u)};
    ClipBackgroundOptions given;
    given.colour = Rgba8{0, 255, 0, 255};
    REQUIRE(key_clip_background(frames, given).ok());
    CHECK(get(frames[0], 0, 0).a == 0);

    std::vector<Image> stripes;
    Image img = make_image(24, 16, {0, 0, 0, 255});  // a gradient: no colour covers half of the border
    for (int y = 0; y < 16; ++y)
        for (int x = 0; x < 24; ++x) fill_rect(img, x, y, 1, 1, {std::uint8_t(x * 10), std::uint8_t(y * 15), 128, 255});
    stripes.push_back(img);
    auto flat = key_clip_background(stripes);
    REQUIRE_FALSE(flat.ok());
    CHECK(flat.error().message.find("not one flat colour") != std::string::npos);
    CHECK(flat.error().hint.find("background") != std::string::npos);

    std::vector<Image> mixed = {green_screen(24, 16, 5, 1u), green_screen(20, 16, 5, 2u)};
    CHECK_FALSE(key_clip_background(mixed).ok());
    CHECK(mixed[0].width == 24);  // untouched on an error
}

TEST_CASE("image.sheet_from_video: samples the fixture, bakes a sheet and records one clip") {
    VideoProject p;
    Json r = p.ok("image.sheet_from_video", {{"path", "assets/video/intro.mpg"}, {"fps", 10}, {"minLoopFrames", 3}});
    CHECK(r["written"] == true);
    CHECK(r["out"] == "assets/video/intro_sheet.png");
    CHECK(r["video"]["width"] == 64);
    CHECK(r["sampled"]["frames"].get<int>() >= r["sampled"]["kept"].get<int>());
    CHECK(r["sampled"]["fps"].get<double>() == doctest::Approx(10.0));
    CHECK(r["sampled"]["frames"].get<int>() <= 13);
    const int frames = r["loop"]["frames"].get<int>();
    CHECK(frames >= 3);
    CHECK(r["loop"]["end"].get<int>() - r["loop"]["start"].get<int>() + 1 == frames);
    CHECK(r["sheet"]["frames"] == frames);
    CHECK(r["sheet"]["clips"][0]["name"] == "intro");
    CHECK(r["sheet"]["clips"][0]["lastFrame"] == frames - 1);
    CHECK(r.contains("$image"));
    CHECK(has_text(r["nextSteps"], "assets.preview_sheet"));
    CHECK(has_text(r["nextSteps"], "image.sheet_fix"));
    const Image sheet = read_png(p.file("assets/video/intro_sheet.png"));
    CHECK(sheet.width == r["imageSize"][0].get<int>());
    CHECK(sheet.height == r["imageSize"][1].get<int>());
    CHECK(sheet.width == r["sheet"]["columns"].get<int>() * r["sheet"]["frameWidth"].get<int>());
    const Json entry = p.manifest()["assets"]["assets/video/intro_sheet.png"];
    CHECK(entry["sheet"] == r["sheet"]);
}

TEST_CASE("image.sheet_from_video: from, to, crop, clip, out, columns and dryRun") {
    VideoProject p;
    Json r = p.ok_sheet({{"fps", 10},
                         {"from", 0.2},
                         {"to", 0.7},
                         {"loop", false},
                         {"crop", {{"x", 8}, {"y", 4}, {"w", 40}, {"h", 30}}},
                         {"clip", "spin"},
                         {"out", "assets/spin.png"},
                         {"columns", 2},
                         {"dryRun", true}});
    CHECK(r["dryRun"] == true);
    CHECK(r["written"] == false);
    CHECK(r["wouldWrite"] == "assets/spin.png");
    CHECK_FALSE(p.exists("assets/spin.png"));
    CHECK_FALSE(p.exists("assets.json"));
    CHECK(r["sampled"]["from"].get<double>() == doctest::Approx(0.2));
    CHECK(r["sampled"]["to"].get<double>() == doctest::Approx(0.7));
    CHECK(r["sampled"]["frames"].get<int>() == 5);  // 0.5 s at 10 fps
    CHECK(r["croppedFrom"] == Json::array({40, 30}));
    CHECK(r["loop"]["enabled"] == false);
    CHECK(r["loop"]["frames"].get<int>() == r["sampled"]["kept"].get<int>());
    CHECK(r["sheet"]["columns"].get<int>() <= 2);
    CHECK(r["sheet"]["clips"][0]["name"] == "spin");
    CHECK(r["sheet"]["clips"][0]["loop"] == false);
    CHECK(r["sheet"]["frameWidth"].get<int>() <= 40);
    CHECK(r["sheet"]["frameHeight"].get<int>() <= 30);
}

TEST_CASE("image.sheet_from_video: frames sampled faster than the video repeat and are dropped") {
    VideoProject p;
    Json r = p.ok_sheet({{"fps", 60}, {"loop", false}, {"dryRun", true}});
    const Json s = r["sampled"];
    CHECK(s["duplicatesDropped"].get<int>() > 0);
    CHECK(s["kept"].get<int>() + s["duplicatesDropped"].get<int>() == s["frames"].get<int>());
    // the clip still plays at the speed of the video, not at 60 fps
    CHECK(r["sheet"]["clips"][0]["fps"].get<double>() < 40.0);
}

TEST_CASE("image.sheet_from_video: background auto on a border that is not flat teaches, a given colour is used") {
    VideoProject p;
    // colors.mpg is colour bars: no colour covers half of the border
    CommandResult r = p.sheet({{"background", "auto"}, {"fps", 5}, {"dryRun", true}});
    REQUIRE_FALSE(r.ok);
    CHECK(p.message(r).find("/background") != std::string::npos);
    CHECK(p.message(r).find("not one flat colour") != std::string::npos);
    Json given = p.ok_sheet({{"background", "#00ff00"}, {"fps", 5}, {"dryRun", true}});
    CHECK(given["background"]["colour"] == "#00ff00");
    CHECK(given["background"]["measured"] == false);
}

TEST_CASE("image.sheet_from_video: fewer frames than minLoopFrames is the whole run, one frame is one frame") {
    VideoProject p;
    Json few = p.ok_sheet({{"fps", 1}, {"dryRun", true}});  // 2 frames, minLoopFrames 4
    CHECK(few["loop"]["frames"] == 2);
    CHECK(has_text(few["warnings"], "not more than `minLoopFrames`"));
    CHECK_FALSE(has_text(few["warnings"], "No loop shorter"));

    Json one = p.ok_sheet({{"fps", 5}, {"from", 0}, {"to", 0.1}, {"dryRun", true}});
    CHECK(one["sampled"]["kept"] == 1);
    CHECK(one["loop"]["frames"] == 1);
    CHECK(one["sheet"]["frames"] == 1);
    CHECK(one["sheet"]["clips"][0]["lastFrame"] == 0);
}

TEST_CASE("image.sheet_from_video: replacing a sheet that has an entry keeps the entry's other fields and drops its "
          "analysis") {
    VideoProject p;
    p.ok_sheet({{"fps", 5}});
    Json manifest = p.manifest();
    manifest["assets"]["assets/video/intro_sheet.png"]["analysis"] = Json::object({{"opaque", true}});
    manifest["assets"]["assets/video/intro_sheet.png"]["note"] = "keep";
    write_all(p.file("assets.json"), manifest.dump(2));
    Json again = p.ok_sheet({{"fps", 5}});
    CHECK(again["written"] == true);
    const Json entry = p.manifest()["assets"]["assets/video/intro_sheet.png"];
    CHECK_FALSE(entry.contains("analysis"));
    CHECK(entry.value("note", std::string()) == "keep");
    CHECK(entry["sheet"] == again["sheet"]);
}

TEST_CASE("image.sheet_from_video: errors name the argument, the video's size and the fix") {
    VideoProject p;
    CommandResult missing = p.sheet({{"path", "assets/video/nope.mpg"}});
    REQUIRE_FALSE(missing.ok);
    CHECK(p.message(missing).find("assets.import") != std::string::npos);

    CommandResult notMpg = p.sheet({{"path", "assets/video/walk.mp4"}});
    REQUIRE_FALSE(notMpg.ok);
    CHECK(p.message(notMpg).find("/path") != std::string::npos);
    CHECK(p.message(notMpg).find("assets.import") != std::string::npos);

    CommandResult crop = p.sheet({{"crop", {{"x", 40}, {"y", 0}, {"w", 40}, {"h", 10}}}});
    REQUIRE_FALSE(crop.ok);
    CHECK(p.message(crop).find("64x64") != std::string::npos);
    CHECK(p.message(crop).find("/crop") != std::string::npos);

    CommandResult range = p.sheet({{"from", 5.0}});
    REQUIRE_FALSE(range.ok);
    CHECK(p.message(range).find("/from") != std::string::npos);

    CommandResult many = p.sheet({{"fps", 60}, {"from", 0}, {"to", 1.2}, {"minLoopFrames", 300}});
    REQUIRE_FALSE(many.ok);  // minLoopFrames above the cap of 256
    CHECK(p.message(many).find("/minLoopFrames") != std::string::npos);

    CommandResult typo = p.sheet({{"fpss", 10}});
    REQUIRE_FALSE(typo.ok);
    CHECK(p.message(typo).find("fps") != std::string::npos);

    CommandResult badBackground = p.sheet({{"background", "nonsense"}});
    REQUIRE_FALSE(badBackground.ok);
    CHECK(p.message(badBackground).find("/background") != std::string::npos);

    CHECK_FALSE(p.exists("assets/video/intro_sheet.png"));
    CHECK_FALSE(p.exists("assets.json"));
}

TEST_CASE("image.sheet_from_video: a file named .mpg that is not a video is refused") {
    AssetsProject p;
    write_all(p.file("assets/video/fake.mpg"), std::string(4096, 'A'));
    CommandResult r = p.call("image.sheet_from_video", {{"path", "assets/video/fake.mpg"}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error["message"].get<std::string>().find("fake.mpg") != std::string::npos);
}
