// assets.export_gif and assets.import_gif: a sprite sheet out to an animated GIF and an animated GIF in as a sheet.
#include <doctest.h>

#include "asset_test_helpers.h"
#include "fa/core/gif.h"

using namespace fa;
using namespace fa::testing;

namespace {

std::string message(const CommandResult& r) { return r.error["message"].get<std::string>(); }
std::string hint(const CommandResult& r) { return r.error.value("hint", std::string()); }

// A sheet of `frames` 12x10 frames in one row: a coloured square that moves right by 2 px a frame, on a transparent ground.
void write_sheet(AssetsProject& p, const std::string& path, int frames, const Json& clips) {
    Image img = make_image(12 * frames, 10);
    for (int i = 0; i < frames; ++i) fill_rect(img, i * 12 + 1 + 2 * i, 3, 4, 5, {std::uint8_t(40 + 50 * i), 90, 200, 255});
    write_png(p.file(path), img);
    Json sheet = Json::object({{"columns", frames}, {"rows", 1}, {"frameWidth", 12}, {"frameHeight", 10}, {"frames", frames}});
    if (!clips.is_null()) sheet["clips"] = clips;
    write_all(p.file("assets.json"),
              Json::object({{"format", 1}, {"assets", Json::object({{path, Json::object({{"sheet", sheet}})}})}}).dump());
}

Json one_clip(const char* name, int last, double fps, bool loop) {
    return Json::array({Json{{"name", name}, {"firstFrame", 0}, {"lastFrame", last}, {"fps", fps}, {"loop", loop}}});
}

GifAnimation read_gif(const std::filesystem::path& file) {
    const std::string bytes = read_all(file);
    auto gif = decode_gif(reinterpret_cast<const std::uint8_t*>(bytes.data()), bytes.size());
    if (!gif.ok()) FAIL(gif.error().message);
    return *gif;
}

// A GIF made by the encoder: `delays` in ms, one 5x4 frame per delay, the colour of frame i is 60 * i + 30 in red.
std::string made_gif(const std::vector<int>& delays, int loop) {
    GifAnimation gif;
    gif.width = 5;
    gif.height = 4;
    for (std::size_t i = 0; i < delays.size(); ++i) {
        Image f = make_image(5, 4, {std::uint8_t(60 * i + 30), 100, 50, 255});
        fill_rect(f, int(i) % 5, 0, 1, 4, {250, 250, 250, 255});
        gif.frames.push_back(std::move(f));
        gif.delaysMs.push_back(delays[i]);
    }
    gif.loopCount = loop;
    GifEncodeOptions options;
    options.loop = loop;
    auto bytes = encode_gif(gif, options);
    REQUIRE(bytes.ok());
    return std::string(bytes->begin(), bytes->end());
}

}  // namespace

TEST_CASE("assets.export_gif: a clip of a made sheet reads back with decode_gif, frames, delays, loop and pixels") {
    AssetsProject p;
    write_sheet(p, "assets/hero.png", 4, one_clip("walk", 3, 10, true));
    const Json r = p.ok("assets.export_gif", Json{{"sheet", "assets/hero.png"}, {"clip", "walk"}});
    CHECK(r["path"] == "assets/hero_walk.gif");
    CHECK(r["frames"] == 4);
    CHECK(r["width"] == 12);
    CHECK(r["height"] == 10);
    CHECK(r["durationMs"] == 400);
    CHECK(r["loop"] == 0);
    REQUIRE(p.exists("assets/hero_walk.gif"));
    const GifAnimation gif = read_gif(p.file("assets/hero_walk.gif"));
    REQUIRE(gif.frames.size() == 4);
    CHECK(gif.width == 12);
    CHECK(gif.height == 10);
    CHECK(gif.loopCount == 0);
    for (int d : gif.delaysMs) CHECK(d == 100);
    // frame 2: the square is at x = 1 + 4, the ground is transparent
    CHECK(get(gif.frames[2], 5, 4) == Rgba{140, 90, 200, 255});
    CHECK(get(gif.frames[2], 0, 0).a == 0);
    CHECK(get(gif.frames[0], 1, 3) == Rgba{40, 90, 200, 255});
    CHECK(get(gif.frames[0], 6, 4).a == 0);  // where frame 3's square would be
    // assets.json is not touched by an export
    CHECK(p.manifest()["assets"].contains("assets/hero.png"));
    CHECK_FALSE(p.manifest()["assets"].contains("assets/hero_walk.gif"));
}

TEST_CASE("assets.export_gif: scale, perFrame palette, out, a clip that does not loop and a rounded delay") {
    AssetsProject p;
    write_sheet(p, "assets/hero.png", 3, one_clip("once", 2, 12, false));
    const Json r = p.ok("assets.export_gif", Json{{"sheet", "assets/hero.png"},
                                                   {"scale", 3},
                                                   {"palette", "perFrame"},
                                                   {"out", "assets/out/hero.gif"}});
    CHECK(r["path"] == "assets/out/hero.gif");  // the only clip is used without a name
    CHECK(r["width"] == 36);
    CHECK(r["height"] == 30);
    CHECK(r["loop"] == -1);
    const GifAnimation gif = read_gif(p.file("assets/out/hero.gif"));
    REQUIRE(gif.frames.size() == 3);
    CHECK(gif.width == 36);
    CHECK(gif.loopCount == -1);
    // 12 fps: 8.33 cs a frame, rounded on the running total: 8, 9, 8 cs, 250 ms in all
    CHECK(gif.delaysMs[0] + gif.delaysMs[1] + gif.delaysMs[2] == 250);
    // a pixel of frame 0's square is a 3x3 block
    CHECK(get(gif.frames[0], 3, 9) == Rgba{40, 90, 200, 255});
    CHECK(get(gif.frames[0], 14, 23) == Rgba{40, 90, 200, 255});
    CHECK(get(gif.frames[0], 15, 9).a == 0);
}

TEST_CASE("assets.export_gif: baseline alignment stands a jittering walk still, and the loop seam is a warning") {
    AssetsProject p;
    // four frames of a 4x6 block that stands on rows 2..7 of frame 0 and 1, and 4..9 of frames 2 and 3
    Image img = make_image(12 * 4, 12);
    fill_rect(img, 4, 2, 4, 6, {200, 50, 50, 255});
    fill_rect(img, 12 + 4, 2, 4, 6, {200, 50, 50, 255});
    fill_rect(img, 24 + 4, 4, 4, 6, {200, 50, 50, 255});
    fill_rect(img, 36 + 4, 4, 4, 6, {200, 50, 50, 255});
    write_png(p.file("assets/jit.png"), img);
    write_all(p.file("assets.json"),
              Json::object({{"format", 1},
                            {"assets",
                             Json::object({{"assets/jit.png",
                                            Json::object({{"sheet", Json::object({{"columns", 4},
                                                                                   {"rows", 1},
                                                                                   {"frameWidth", 12},
                                                                                   {"frameHeight", 12},
                                                                                   {"frames", 4}})}})}})}})
                  .dump());
    const Json plain = p.ok("assets.export_gif", Json{{"sheet", "assets/jit.png"}, {"out", "assets/plain.gif"}});
    const GifAnimation a = read_gif(p.file("assets/plain.gif"));
    CHECK(get(a.frames[0], 5, 2).a == 255);
    CHECK(get(a.frames[3], 5, 2).a == 0);  // the block moved down in the sheet
    CHECK(plain["align"] == "none");

    const Json aligned = p.ok("assets.export_gif", Json{{"sheet", "assets/jit.png"}, {"out", "assets/aligned.gif"}, {"align", "baseline"}});
    CHECK(aligned["align"] == "baseline");
    REQUIRE(aligned.contains("alignment"));
    const GifAnimation b = read_gif(p.file("assets/aligned.gif"));
    REQUIRE(b.frames.size() == 4);
    // every frame has its block on the same rows now
    auto top = [&](const Image& im) {
        for (int y = 0; y < im.height; ++y)
            for (int x = 0; x < im.width; ++x)
                if (get(im, x, y).a != 0) return y;
        return -1;
    };
    CHECK(top(b.frames[0]) == top(b.frames[3]));
    CHECK(top(b.frames[1]) == top(b.frames[2]));
    CHECK(top(b.frames[0]) == top(b.frames[2]));
}

TEST_CASE("assets.export_gif: a looping clip whose seam jumps warns") {
    AssetsProject p;
    // frames 0..2 barely change, frame 3 is a different picture: the loop jumps from 3 to 0
    Image img = make_image(10 * 4, 10);
    for (int i = 0; i < 3; ++i) fill_rect(img, i * 10 + 2, 2, 3, 3, {200, 50, 50, 255});
    fill_rect(img, 30, 0, 10, 10, {20, 200, 20, 255});
    write_png(p.file("assets/loop.png"), img);
    write_all(p.file("assets.json"),
              Json::object({{"format", 1},
                            {"assets",
                             Json::object({{"assets/loop.png",
                                            Json::object({{"sheet", Json::object({{"columns", 4},
                                                                                   {"rows", 1},
                                                                                   {"frameWidth", 10},
                                                                                   {"frameHeight", 10},
                                                                                   {"frames", 4},
                                                                                   {"clips", one_clip("spin", 3, 8, true)}})}})}})}})
                  .dump());
    const Json r = p.ok("assets.export_gif", Json{{"sheet", "assets/loop.png"}});
    CHECK(r.contains("warnings"));
    CHECK(has_warning(r, "spin"));
}

TEST_CASE("assets.export_gif: a clip name typo gets a did-you-mean, and the other mistakes say what and where") {
    AssetsProject p;
    write_sheet(p, "assets/hero.png", 4,
                Json::array({Json{{"name", "walk"}, {"firstFrame", 0}, {"lastFrame", 1}, {"fps", 8}, {"loop", true}},
                             Json{{"name", "idle"}, {"firstFrame", 2}, {"lastFrame", 3}, {"fps", 2}, {"loop", true}}}));
    CommandResult bad = p.call("assets.export_gif", Json{{"sheet", "assets/hero.png"}, {"clip", "wlak"}});
    REQUIRE_FALSE(bad.ok);
    CHECK(message(bad).find("no clip \"wlak\"") != std::string::npos);
    CHECK(hint(bad).find("walk, idle") != std::string::npos);
    CHECK(hint(bad).find("Did you mean") != std::string::npos);
    CHECK_FALSE(p.exists("assets/hero_wlak.gif"));

    bad = p.call("assets.export_gif", Json{{"sheet", "assets/hero.png"}});  // two clips, none named
    REQUIRE_FALSE(bad.ok);
    CHECK(hint(bad).find("walk, idle") != std::string::npos);

    bad = p.call("assets.export_gif", Json{{"sheet", "assets/hero.png"}, {"clip", "walk"}, {"palette", "gloabl"}});
    REQUIRE_FALSE(bad.ok);
    CHECK(message(bad).find("/palette") != std::string::npos);
    bad = p.call("assets.export_gif", Json{{"sheet", "assets/hero.png"}, {"clip", "walk"}, {"scale", 2.5}});
    REQUIRE_FALSE(bad.ok);
    CHECK(message(bad).find("/scale") != std::string::npos);
    bad = p.call("assets.export_gif", Json{{"sheet", "assets/hero.png"}, {"clip", "walk"}, {"scale", 100000000000LL}});
    REQUIRE_FALSE(bad.ok);
    CHECK(message(bad).find("/scale") != std::string::npos);
    bad = p.call("assets.export_gif", Json{{"sheet", "assets/hero.png"}, {"clip", "walk"}, {"align", "feet"}});
    REQUIRE_FALSE(bad.ok);
    CHECK(message(bad).find("/align") != std::string::npos);
    bad = p.call("assets.export_gif", Json{{"sheet", "assets/hero.png"}, {"clip", "walk"}, {"out", "assets/x.png"}});
    REQUIRE_FALSE(bad.ok);
    CHECK(message(bad).find("/out") != std::string::npos);
    bad = p.call("assets.export_gif", Json{{"sheet", "assets/hero.png"}, {"clip", "walk"}, {"sclae", 2}});
    REQUIRE_FALSE(bad.ok);
    CHECK(hint(bad).find("scale") != std::string::npos);
    bad = p.call("assets.export_gif", Json{{"sheet", "assets/none.png"}});
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error["code"] == "not_found");

    // a PNG with no `sheet` entry
    write_png(p.file("assets/plain.png"), make_image(8, 8, {1, 2, 3, 255}));
    bad = p.call("assets.export_gif", Json{{"sheet", "assets/plain.png"}});
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error["code"] == "no_grid");
}

TEST_CASE("assets.import_gif: a made GIF becomes a sheet PNG, a clip with its fps and the right frame count") {
    AssetsProject p;
    write_all(p.file("walk.gif"), made_gif({100, 100, 100, 100, 100}, 0));
    const Json r = p.ok("assets.import_gif", Json{{"path", "walk.gif"}, {"license", "CC0"}});
    CHECK(r["importer"] == "gif");
    CHECK(r["path"] == "assets/walk.png");
    CHECK(r["details"]["gifFrames"] == 5);
    CHECK(r["details"]["sheetFrames"] == 5);
    CHECK(r["details"]["fps"] == 10.0);
    CHECK(r["details"]["frameDurationsMs"] == Json::array({100, 100, 100, 100, 100}));
    CHECK(r["details"]["clip"] == "walk");
    // 5 frames: 3 columns, 2 rows
    CHECK(r["sheet"]["columns"] == 3);
    CHECK(r["sheet"]["rows"] == 2);
    CHECK(r["sheet"]["frameWidth"] == 5);
    CHECK(r["sheet"]["frameHeight"] == 4);
    CHECK(r["sheet"]["frames"] == 5);
    REQUIRE(r["sheet"]["clips"].size() == 1);
    CHECK(r["sheet"]["clips"][0]["name"] == "walk");
    CHECK(r["sheet"]["clips"][0]["firstFrame"] == 0);
    CHECK(r["sheet"]["clips"][0]["lastFrame"] == 4);
    CHECK(r["sheet"]["clips"][0]["fps"] == 10.0);
    CHECK(r.contains("nextSteps"));

    const Image sheet = read_png(p.file("assets/walk.png"));
    CHECK(sheet.width == 15);
    CHECK(sheet.height == 8);
    CHECK(get(sheet, 0, 0) == Rgba{250, 250, 250, 255});       // frame 0's bright column
    CHECK(get(sheet, 5, 0) == Rgba{90, 100, 50, 255});         // frame 1 is at x 5..9, its colour is 60 + 30
    CHECK(get(sheet, 6, 0) == Rgba{250, 250, 250, 255});       // and its bright column is its column 1
    CHECK(get(sheet, 4, 4) == Rgba{210, 100, 50, 255});        // frame 3 is in row 1, column 0 (x 0..4)
    CHECK(get(sheet, 3, 4) == Rgba{250, 250, 250, 255});       // its bright column is column 3
    const Json m = p.manifest();
    REQUIRE(m["assets"].contains("assets/walk.png"));
    CHECK(m["assets"]["assets/walk.png"]["sheet"]["frames"] == 5);
    CHECK(m["assets"]["assets/walk.png"]["provenance"]["license"] == "CC0");
    // the sheet entry is what assets.export_gif reads: it plays back out as a GIF of five frames
    const Json back = p.ok("assets.export_gif", Json{{"sheet", "assets/walk.png"}});
    CHECK(back["frames"] == 5);
    CHECK(back["path"] == "assets/walk.gif");
}

TEST_CASE("assets.import_gif: other delays repeat the frames (exact) or average (average); no loop extension is loop false") {
    AssetsProject p;
    write_all(p.file("slow.gif"), made_gif({100, 300, 100}, -1));
    Json r = p.ok("assets.import_gif", Json{{"path", "slow.gif"}, {"name", "hop"}});
    CHECK(r["details"]["timing"] == "exact");
    CHECK(r["details"]["gifFrames"] == 3);
    CHECK(r["details"]["sheetFrames"] == 5);  // 1 + 3 + 1 steps of 100 ms
    CHECK(r["sheet"]["clips"][0]["fps"] == 10.0);
    CHECK(r["sheet"]["clips"][0]["name"] == "hop");
    CHECK(r["sheet"]["clips"][0]["loop"] == false);
    CHECK(r["details"]["frameDurationsMs"] == Json::array({100, 300, 100}));

    r = p.ok("assets.import_gif", Json{{"path", "slow.gif"}, {"out", "assets/avg.png"}, {"timing", "average"}});
    CHECK(r["details"]["timing"] == "average");
    CHECK(r["details"]["sheetFrames"] == 3);
    CHECK(r["sheet"]["clips"][0]["fps"] == 6.0);  // 3 frames in 500 ms
    CHECK(has_warning(r, "average speed"));

    // a delay of 0 is shown at 100 ms by browsers, and the import says so
    write_all(p.file("fast.gif"), made_gif({0, 0}, 0));
    r = p.ok("assets.import_gif", Json{{"path", "fast.gif"}});
    CHECK(r["sheet"]["clips"][0]["fps"] == 10.0);
    CHECK(has_warning(r, "100 ms"));
}

TEST_CASE("assets.import_gif and assets.import of a .gif: the same importer, errors that say what and where") {
    AssetsProject p;
    write_all(p.file("a.gif"), made_gif({100, 100}, 0));
    const Json r = p.ok("assets.import", Json{{"source", "a.gif"}});
    CHECK(r["importer"] == "gif");
    CHECK(r["path"] == "assets/a.png");
    CHECK(r["sheet"]["frames"] == 2);

    CommandResult bad = p.call("assets.import_gif", Json{{"path", "a.gif"}});  // the PNG exists now
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error["code"] == "exists");
    bad = p.call("assets.import_gif", Json{{"path", "a.gif"}, {"out", "assets/b.png"}, {"timing", "exacto"}});
    REQUIRE_FALSE(bad.ok);
    CHECK(message(bad).find("/timing") != std::string::npos);

    std::string cut = made_gif({100, 100, 100}, 0);
    cut.resize(cut.size() / 2);
    write_all(p.file("cut.gif"), cut);
    bad = p.call("assets.import_gif", Json{{"path", "cut.gif"}});
    REQUIRE_FALSE(bad.ok);
    CHECK(message(bad).find("cut.gif") != std::string::npos);
    CHECK(message(bad).find("byte") != std::string::npos);
    CHECK_FALSE(p.exists("assets/cut.png"));

    write_all(p.file("not.gif"), "this is not a gif");
    bad = p.call("assets.import_gif", Json{{"path", "not.gif"}});
    REQUIRE_FALSE(bad.ok);
    CHECK(message(bad).find("byte") != std::string::npos);
}
