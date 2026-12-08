// fix_sheet and image.sheet_fix (M81.2): one baseline, one uniform cell, retiming, wrong-facing frames, clean sheets, errors.
// The frames are drawn here, pixel by pixel, so every expectation can be read off the code.
#include <doctest.h>

#include <algorithm>

#include "asset_test_helpers.h"
#include "fa/tooling/sheet_tools.h"

using namespace fa;
using namespace fa::testing;

namespace {

const Rgba kRed{255, 0, 0, 255}, kYellow{255, 255, 0, 255}, kBlue{0, 0, 255, 255}, kClear{0, 0, 0, 0};

// A 20x22 frame with a character whose body stands at columns 6..11 (centre 8.5) and whose feet are on row 15, moved by
// (ox, oy): head and a 3x3 nose (right of the head, or left when `left`), a body, two legs, and an arm in the even phase.
Image walker(int ox, int oy, int phase, bool left = false, int w = 20, int h = 22) {
    Image im = make_image(w, h, kClear);
    const int bx = 3 + ox, by = 2 + oy;
    fill_rect(im, bx + 7, by, 4, 4, kRed);                          // head, columns 7..10
    fill_rect(im, left ? bx + 4 : bx + 11, by + 1, 3, 3, kYellow);  // nose: 11..13 or the mirror 4..6
    fill_rect(im, bx + 6, by + 4, 6, 8, kRed);                      // body 6..11
    fill_rect(im, bx + 6, by + 12, 2, 4, kBlue);                    // legs 6..7 and 10..11, rows 12..15
    fill_rect(im, bx + 10, by + 12, 2, 4, kBlue);
    if (phase == 0) fill_rect(im, bx + 4, by + 6, 2, 2, kYellow);  // an arm
    return im;
}

const int kJitterX[6] = {0, 2, -1, 1, -2, 0};
const int kJitterY[6] = {0, 1, 0, -1, 1, 0};

std::vector<Image> jittery_walk(int mirroredFrame = -1) {
    std::vector<Image> frames;
    for (int i = 0; i < 6; ++i) frames.push_back(walker(kJitterX[i], kJitterY[i], i % 2, i == mirroredFrame));
    return frames;
}

// The lowest row with ink and the middle column of the ink on that row (x2, so it is an integer).
std::pair<int, int> feet_of(const Image& im) {
    for (int y = im.height - 1; y >= 0; --y) {
        int lo = -1, hi = -1;
        for (int x = 0; x < im.width; ++x)
            if (get(im, x, y).a > 8) {
                if (lo < 0) lo = x;
                hi = x;
            }
        if (lo >= 0) return {y, lo + hi};
    }
    return {-1, -1};
}

int ink_count(const Image& im) {
    int n = 0;
    for (std::size_t i = 3; i < im.rgba.size(); i += 4) n += im.rgba[i] > 8 ? 1 : 0;
    return n;
}

// The x of the yellow nose relative to the middle of the cell: > 0 when it faces right.
int nose_side(const Image& im, int anchorX, int baselineY) {
    for (int y = 0; y < im.height; ++y)
        for (int x = 0; x < im.width; ++x)
            if (get(im, x, y).g == 255 && get(im, x, y).r == 255 && get(im, x, y).b == 0 && y < baselineY - 10)
                return x - anchorX;
    return 0;
}

std::string message(const CommandResult& r) { return r.error["message"].get<std::string>(); }
std::string hint(const CommandResult& r) { return r.error.value("hint", std::string()); }

}  // namespace

TEST_CASE("fix_sheet: jittered feet and x offsets end on one baseline and one column") {
    const auto frames = jittery_walk();
    auto r = fix_sheet(frames, {});
    REQUIRE(r.ok());
    const auto& rep = r->report;
    CHECK(rep.changed);
    CHECK(rep.pivot == "feet");
    REQUIRE(r->frames.size() == 6);
    const auto first = feet_of(r->frames[0]);
    for (const Image& f : r->frames) {
        CHECK(f.width == rep.cellWidth);
        CHECK(f.height == rep.cellHeight);
        const auto feet = feet_of(f);
        CHECK(feet.first == rep.baselineY);  // the feet on one baseline
        CHECK(feet.second == first.second);  // the legs centred on one column
        CHECK(feet.second / 2 == rep.anchorX);
    }
    CHECK(rep.mirrored.empty());
    // The jitter is what was moved: frame 1 stood 2 px right and 1 px low.
    CHECK(rep.frames[1].offsetX == -2);
    CHECK(rep.frames[1].offsetY == -1);
    CHECK(rep.cellWidth == 10);   // the arm and the nose reach 4.5 columns from the anchor, so the cell is 10 wide
    CHECK(rep.cellHeight == 16);  // the character is 16 rows tall once the feet are on one row
    CHECK(ink_count(r->frames[2]) == ink_count(frames[2]));  // nothing was lost
    // The same input gives the same output.
    auto again = fix_sheet(frames, {});
    REQUIRE(again.ok());
    CHECK(again->frames[3].rgba == r->frames[3].rgba);
}

TEST_CASE("fix_sheet: keepMotion keeps a real walk across the cell and removes the one-frame jitter") {
    std::vector<Image> frames;
    const int jitter[6] = {0, 1, -1, 0, 1, 0};  // a one-frame wobble on a steady walk of 3 px per frame
    for (int i = 0; i < 6; ++i) frames.push_back(walker(3 * i + jitter[i], 0, i % 2, false, 40, 22));
    SheetFixOptions still;
    SheetFixOptions moving;
    moving.keepMotion = true;
    auto a = fix_sheet(frames, still);
    auto b = fix_sheet(frames, moving);
    REQUIRE(a.ok());
    REQUIRE(b.ok());
    CHECK(feet_of(a->frames[0]).second == feet_of(a->frames[5]).second);           // stands still
    CHECK(feet_of(b->frames[5]).second - feet_of(b->frames[0]).second >= 2 * 10);  // keeps walking
    CHECK(b->report.cellWidth > a->report.cellWidth);
}

TEST_CASE("fix_sheet: frames of uneven sizes become one uniform cell, with padding") {
    std::vector<Image> frames;
    for (auto [w, h] : {std::pair{10, 12}, std::pair{14, 12}, std::pair{12, 16}}) {
        Image im = make_image(w, h, kClear);
        fill_rect(im, 2, 2, 4, h - 3, kRed);
        frames.push_back(im);
    }
    SheetFixOptions o;
    o.padding = 1;
    auto r = fix_sheet(frames, o);
    REQUIRE(r.ok());
    REQUIRE(r->frames.size() == 3);
    for (const Image& f : r->frames) {
        CHECK(f.width == r->report.cellWidth);
        CHECK(f.height == r->report.cellHeight);
    }
    CHECK(r->report.sourceCellWidth == 14);
    CHECK(r->report.sourceCellHeight == 16);
    // The tallest ink is 13 rows (frame 2): the cell holds it, a gutter above and below, and every ink pixel is kept.
    CHECK(r->report.cellHeight ==
          13 + 2);  // the feet are on one row; the tallest ink is 13 rows, plus a pixel above and below
    for (std::size_t i = 0; i < 3; ++i) CHECK(ink_count(r->frames[i]) == ink_count(frames[i]));
    CHECK(feet_of(r->frames[0]).first == feet_of(r->frames[2]).first);
}

TEST_CASE("fix_sheet: one frame that faces the other way is found and flipped") {
    const auto frames = jittery_walk(3);
    auto r = fix_sheet(frames, {});
    REQUIRE(r.ok());
    CHECK(r->report.mirrored == std::vector<int>{3});
    CHECK(r->report.frames[3].mirrored);
    CHECK(r->report.frames[3].mirrorGain > 0);
    for (std::size_t i = 0; i < 6; ++i)
        CHECK(nose_side(r->frames[i], r->report.anchorX, r->report.baselineY) > 0);  // all face right now

    SheetFixOptions off;
    off.mirrorAuto = false;
    auto kept = fix_sheet(frames, off);
    REQUIRE(kept.ok());
    CHECK(kept->report.mirrored.empty());
    CHECK(nose_side(kept->frames[3], kept->report.anchorX, kept->report.baselineY) < 0);

    // A symmetric pose is never flipped, and two frames are too few to judge.
    auto plain = fix_sheet(jittery_walk(), {});
    REQUIRE(plain.ok());
    CHECK(plain->report.mirrored.empty());
    auto two = fix_sheet(std::span<const Image>(frames).first(2), {});
    REQUIRE(two.ok());
    CHECK(two->report.mirrored.empty());
}

TEST_CASE("fix_sheet: holdFrames and durations repeat frames and say where each one starts") {
    const auto frames = jittery_walk();
    SheetFixOptions hold;
    hold.holdFrames = {1, 2, 1, 1, 3, 1};
    auto r = fix_sheet(frames, hold);
    REQUIRE(r.ok());
    CHECK(r->frames.size() == 9);
    CHECK(r->report.firstOutput == std::vector<int>{0, 1, 3, 4, 5, 8});
    CHECK(r->report.frames[4].hold == 3);
    CHECK(r->frames[1].rgba == r->frames[2].rgba);

    SheetFixOptions timed;
    timed.fps = 10;
    timed.durations = {100, 200, 100, 100, 300, 100};
    auto t = fix_sheet(frames, timed);
    REQUIRE(t.ok());
    CHECK(t->frames.size() == 9);
    CHECK(t->report.fps == 10);
    CHECK(t->report.firstOutput == r->report.firstOutput);
}

TEST_CASE("fix_sheet: a clean sheet comes back unchanged") {
    std::vector<Image> frames;
    for (int i = 0; i < 4; ++i) frames.push_back(walker(0, 0, i % 2));
    auto r = fix_sheet(frames, {});
    REQUIRE(r.ok());
    CHECK_FALSE(r->report.changed);
    CHECK(r->report.cellWidth == 20);
    CHECK(r->report.cellHeight == 22);
    REQUIRE(r->frames.size() == 4);
    for (std::size_t i = 0; i < 4; ++i) CHECK(r->frames[i].rgba == frames[i].rgba);
    for (const auto& f : r->report.frames) CHECK((f.offsetX == 0 && f.offsetY == 0));
}

TEST_CASE("fix_sheet: bad options name the JSON pointer and a fix") {
    const auto frames = jittery_walk();
    SheetFixOptions o;
    o.pivot = "feat";
    auto pivot = fix_sheet(frames, o);
    REQUIRE_FALSE(pivot.ok());
    CHECK(pivot.error().message.find("/pivot") != std::string::npos);
    CHECK(pivot.error().hint.find("feet") != std::string::npos);

    SheetFixOptions both;
    both.durations = {100, 100, 100, 100, 100, 100};
    both.holdFrames = {1, 1, 1, 1, 1, 1};
    CHECK_FALSE(fix_sheet(frames, both).ok());

    SheetFixOptions shortList;
    shortList.durations = {100, 100};
    auto s = fix_sheet(frames, shortList);
    REQUIRE_FALSE(s.ok());
    CHECK(s.error().message.find("/durations") != std::string::npos);

    SheetFixOptions badHold;
    badHold.holdFrames = {1, 1, 0, 1, 1, 1};
    auto h = fix_sheet(frames, badHold);
    REQUIRE_FALSE(h.ok());
    CHECK(h.error().message.find("/holdFrames/2") != std::string::npos);

    CHECK_FALSE(fix_sheet(std::span<const Image>(), {}).ok());
    std::vector<Image> blank(3, make_image(8, 8, kClear));
    CHECK_FALSE(fix_sheet(blank, {}).ok());
}

TEST_CASE("image.sheet_fix: fixes a sheet with a sheet entry, keeps the clip names and moves their ranges") {
    AssetsProject p;
    const auto frames = jittery_walk(3);
    Image sheet = make_image(20 * 6, 22, kClear);
    for (int i = 0; i < 6; ++i)
        for (int y = 0; y < 22; ++y)
            std::copy_n(&frames[std::size_t(i)].rgba[std::size_t(y) * 20 * 4], 20 * 4,
                        &sheet.rgba[(std::size_t(y) * 120 + i * 20) * 4]);
    write_png(p.file("assets/hero.png"), sheet);
    p.ok("assets.slice_sheet", {{"path", "assets/hero.png"}, {"columns", 6}, {"rows", 1}});
    Json manifest = p.manifest();
    manifest["assets"]["assets/hero.png"]["sheet"]["clips"] = Json::array(
        {Json::object({{"name", "walk"}, {"firstFrame", 0}, {"lastFrame", 5}, {"fps", 8}, {"loop", true}})});
    write_all(p.file("assets.json"), manifest.dump(2));

    const Json dry =
        p.ok("image.sheet_fix", {{"path", "assets/hero.png"}, {"holdFrames", {1, 2, 1, 1, 1, 1}}, {"dryRun", true}});
    CHECK(dry["dryRun"] == true);
    CHECK(dry["written"] == false);
    CHECK_FALSE(p.exists("assets/hero_fixed.png"));
    CHECK(p.manifest()["assets"]["assets/hero.png"]["sheet"]["frames"] == 6);

    const Json r =
        p.ok("image.sheet_fix", {{"path", "assets/hero.png"}, {"holdFrames", {1, 2, 1, 1, 1, 1}}, {"fps", 12}});
    CHECK(r["changed"] == true);
    CHECK(r["written"] == true);
    CHECK(r["path"] == "assets/hero_fixed.png");
    CHECK(r["mirrored"] == Json::array({3}));
    CHECK(has_text(r["nextSteps"], "assets.preview_sheet"));
    const Json entry = p.manifest()["assets"]["assets/hero_fixed.png"]["sheet"];
    CHECK(entry == r["sheet"]);
    CHECK(entry["frames"] == 7);
    CHECK(entry["clips"][0]["name"] == "walk");
    CHECK(entry["clips"][0]["lastFrame"] == 6);
    CHECK(entry["clips"][0]["fps"] == 12.0);
    const Image written = read_png(p.file("assets/hero_fixed.png"));
    CHECK(written.width == entry["columns"].get<int>() * entry["frameWidth"].get<int>());
    CHECK(p.manifest()["assets"]["assets/hero.png"]["sheet"]["frames"] == 6);  // the source is kept
}

TEST_CASE("image.sheet_fix: a clean sheet is not rewritten; a plain PNG takes columns and rows") {
    AssetsProject p;
    Image sheet = make_image(20 * 4, 22, kClear);
    for (int i = 0; i < 4; ++i) {
        const Image f = walker(0, 0, i % 2);
        for (int y = 0; y < 22; ++y)
            std::copy_n(&f.rgba[std::size_t(y) * 20 * 4], 20 * 4, &sheet.rgba[(std::size_t(y) * 80 + i * 20) * 4]);
    }
    write_png(p.file("assets/clean.png"), sheet);
    const Json r = p.ok("image.sheet_fix", {{"path", "assets/clean.png"}, {"columns", 4}, {"rows", 1}});
    CHECK(r["changed"] == false);
    CHECK(r["written"] == false);
    CHECK_FALSE(p.exists("assets/clean_fixed.png"));
    CHECK(has_warning(r, "nothing was changed"));
}

TEST_CASE("image.sheet_fix: errors teach") {
    AssetsProject p;
    write_png(p.file("assets/plain.png"), make_image(40, 10, kClear));
    auto noEntry = p.call("image.sheet_fix", {{"path", "assets/plain.png"}});
    REQUIRE_FALSE(noEntry.ok);
    CHECK(message(noEntry).find("sheet") != std::string::npos);
    CHECK(hint(noEntry).find("assets.slice_sheet") != std::string::npos);

    auto badGrid = p.call("image.sheet_fix", {{"path", "assets/plain.png"}, {"columns", 3}, {"rows", 1}});
    REQUIRE_FALSE(badGrid.ok);
    CHECK(message(badGrid).find("/columns") != std::string::npos);

    auto missing = p.call("image.sheet_fix", {{"path", "assets/nope.png"}, {"columns", 2}});
    REQUIRE_FALSE(missing.ok);

    auto pivot = p.call("image.sheet_fix", {{"path", "assets/plain.png"}, {"columns", 4}, {"pivot", "feat"}});
    REQUIRE_FALSE(pivot.ok);
    CHECK(hint(pivot).find("feet") != std::string::npos);

    auto key = p.call("image.sheet_fix", {{"path", "assets/plain.png"}, {"columns", 4}, {"fpz", 8}});
    REQUIRE_FALSE(key.ok);
    CHECK(hint(key).find("fps") != std::string::npos);

    auto both = p.call(
        "image.sheet_fix",
        {{"path", "assets/plain.png"}, {"columns", 4}, {"durations", {1, 2, 3, 4}}, {"holdFrames", {1, 1, 1, 1}}});
    REQUIRE_FALSE(both.ok);
}

namespace {

// Writes `frames` side by side (each cell `cw` x `ch`, a transparent gutter of `pad` around every cell) and slices it.
void put_sheet(AssetsProject& p, const std::string& rel, const std::vector<Image>& frames, int pad = 0,
               bool zeroCell = false) {
    const int cw = frames[0].width, ch = frames[0].height, n = int(frames.size());
    const int sw = n * (cw + 2 * pad), sh = ch + 2 * pad;
    Image sheet = make_image(sw, sh, kClear);
    for (int i = 0; i < n; ++i)
        for (int y = 0; y < ch; ++y)
            std::copy_n(&frames[std::size_t(i)].rgba[std::size_t(y) * cw * 4], std::size_t(cw) * 4,
                        &sheet.rgba[(std::size_t(y + pad) * sw + i * (cw + 2 * pad) + pad) * 4]);
    write_png(p.file(rel), sheet);
    p.ok("assets.slice_sheet", {{"path", rel}, {"columns", n}, {"rows", 1}});
    if (zeroCell || pad > 0) {
        Json m = p.manifest();
        Json& e = m["assets"][rel]["sheet"];
        e["padding"] = pad;
        e["frameWidth"] = zeroCell ? 0 : cw;
        e["frameHeight"] = zeroCell ? 0 : ch;
        write_all(p.file("assets.json"), m.dump(2));
    }
}

void set_clips(AssetsProject& p, const std::string& rel, const Json& clips) {
    Json m = p.manifest();
    m["assets"][rel]["sheet"]["clips"] = clips;
    write_all(p.file("assets.json"), m.dump(2));
}

Json clip(const char* name, int a, int b, double fps) {
    return Json::object({{"name", name}, {"firstFrame", a}, {"lastFrame", b}, {"fps", fps}, {"loop", true}});
}

}  // namespace

TEST_CASE("fix_sheet: clips bound the facing check") {
    std::vector<Image> frames;
    for (int i = 0; i < 5; ++i) frames.push_back(walker(0, 0, i % 2, i == 2));
    SheetFixOptions whole;
    auto r0 = fix_sheet(frames, whole);
    REQUIRE(r0.ok());
    CHECK(r0->report.mirrored == std::vector<int>{2});
    SheetFixOptions byClip;
    byClip.clips = {{0, 1}, {2, 2}, {3, 4}};
    auto r1 = fix_sheet(frames, byClip);
    REQUIRE(r1.ok());
    CHECK(r1->report.mirrored.empty());
    SheetFixOptions bad;
    bad.clips = {{0, 9}};
    auto r2 = fix_sheet(frames, bad);
    REQUIRE_FALSE(r2.ok());
    CHECK(r2.error().message.find("/clips/0") != std::string::npos);
}

TEST_CASE("image.sheet_fix: dryRun resolves out; out equal to path replaces the source") {
    AssetsProject p;
    put_sheet(p, "assets/hero.png", jittery_walk());
    const Json dry =
        p.ok("image.sheet_fix", {{"path", "assets/hero.png"}, {"out", "assets/custom.png"}, {"dryRun", true}});
    CHECK(dry["path"] == "assets/custom.png");
    CHECK_FALSE(p.exists("assets/custom.png"));
    CHECK(p.ok("image.sheet_fix", {{"path", "assets/hero.png"}, {"dryRun", true}})["path"] == "assets/hero_fixed.png");
    auto bad = p.call("image.sheet_fix", {{"path", "assets/hero.png"}, {"out", "assets/x.jpg"}, {"dryRun", true}});
    REQUIRE_FALSE(bad.ok);
    CHECK(message(bad).find("/out") != std::string::npos);
    auto escape = p.call("image.sheet_fix", {{"path", "assets/hero.png"}, {"out", "../x.png"}, {"dryRun", true}});
    CHECK_FALSE(escape.ok);

    const Json same = p.ok("image.sheet_fix", {{"path", "assets/hero.png"}, {"out", "assets/hero.png"}});
    CHECK(same["path"] == "assets/hero.png");
    CHECK(same["written"] == true);
    CHECK_FALSE(p.exists("assets/hero_fixed.png"));
    CHECK(p.manifest()["assets"]["assets/hero.png"]["sheet"] == same["sheet"]);
}

TEST_CASE("image.sheet_fix: clips, holds in a later clip, a gutter and a cell of 0 in the entry") {
    AssetsProject p;
    std::vector<Image> frames = jittery_walk();
    frames[4] = make_image(20, 22, kClear);  // an empty frame
    put_sheet(p, "assets/hero.png", frames, 2, true);
    set_clips(p, "assets/hero.png", Json::array({clip("idle", 0, 1, 4), clip("walk", 2, 5, 8)}));
    const Json r = p.ok("image.sheet_fix", {{"path", "assets/hero.png"}, {"holdFrames", {1, 1, 1, 3, 1, 1}}});
    CHECK(r["changed"] == true);
    CHECK(r["sheet"]["padding"] == 2);
    CHECK(r["frames"][4]["empty"] == true);
    const Json clips = r["sheet"]["clips"];
    CHECK(clips[0]["name"] == "idle");
    CHECK(clips[0]["lastFrame"] == 1);
    CHECK(clips[1]["firstFrame"] == 2);
    CHECK(clips[1]["lastFrame"] == 7);
    CHECK(r["sheet"]["frames"] == 8);
    const Image written = read_png(p.file("assets/hero_fixed.png"));
    const int stride = r["sheet"]["frameWidth"].get<int>() + 4;
    CHECK(written.width == r["sheet"]["columns"].get<int>() * stride);
    // The gutter stays transparent.
    for (int y = 0; y < written.height; ++y) CHECK(get(written, 0, y).a == 0);
}

TEST_CASE("image.sheet_fix: padding in the call and the sheet bounds") {
    AssetsProject p;
    put_sheet(p, "assets/hero.png", jittery_walk());
    const Json r = p.ok("image.sheet_fix", {{"path", "assets/hero.png"}, {"padding", 3}, {"dryRun", true}});
    const Json r0 = p.ok("image.sheet_fix", {{"path", "assets/hero.png"}, {"dryRun", true}});
    CHECK(r["cell"][0].get<int>() == r0["cell"][0].get<int>() + 6);
    CHECK(r["cell"][1].get<int>() == r0["cell"][1].get<int>() + 6);
    Json m = p.manifest();
    m["assets"]["assets/hero.png"]["sheet"]["columns"] = 2000000000;
    m["assets"]["assets/hero.png"]["sheet"]["frameWidth"] = 2000000000;
    write_all(p.file("assets.json"), m.dump(2));
    auto big = p.call("image.sheet_fix", {{"path", "assets/hero.png"}});
    REQUIRE_FALSE(big.ok);
    CHECK(message(big).find("outside") != std::string::npos);
    CHECK(hint(big).find("slice_sheet") != std::string::npos);
}

TEST_CASE(
    "image.sheet_fix: warnings for different fps and for columns that replace the entry; holdFrames must be whole") {
    AssetsProject p;
    put_sheet(p, "assets/hero.png", jittery_walk());
    set_clips(p, "assets/hero.png", Json::array({clip("a", 0, 2, 8), clip("b", 3, 5, 12)}));
    const Json d = p.ok("image.sheet_fix",
                        {{"path", "assets/hero.png"}, {"durations", {100, 100, 100, 100, 100, 100}}, {"dryRun", true}});
    CHECK(has_warning(d, "different fps"));
    const Json d2 = p.ok(
        "image.sheet_fix",
        {{"path", "assets/hero.png"}, {"durations", {100, 100, 100, 100, 100, 100}}, {"fps", 10}, {"dryRun", true}});
    CHECK_FALSE(has_warning(d2, "different fps"));
    const Json g =
        p.ok("image.sheet_fix", {{"path", "assets/hero.png"}, {"columns", 6}, {"rows", 1}, {"dryRun", true}});
    CHECK(has_warning(g, "clips and pivot"));
    auto frac = p.call("image.sheet_fix", {{"path", "assets/hero.png"}, {"holdFrames", {1, 1.5, 1, 1, 1, 1}}});
    REQUIRE_FALSE(frac.ok);
    CHECK(message(frac).find("/holdFrames/1") != std::string::npos);
}

TEST_CASE("image.sheet_fix: a fixed copy of a sheet with no provenance says it got none; with one it keeps it") {
    AssetsProject p;
    put_sheet(p, "assets/hero.png", jittery_walk());
    REQUIRE_FALSE(p.manifest()["assets"]["assets/hero.png"].contains("provenance"));
    const Json bare = p.ok("image.sheet_fix", {{"path", "assets/hero.png"}});  // out is hero_fixed.png: a new file
    CHECK(bare["written"] == true);
    CHECK(has_warning(bare, "has no provenance record"));
    CHECK(has_warning(bare, "assets.set_provenance"));
    CHECK_FALSE(p.manifest()["assets"]["assets/hero_fixed.png"].contains("provenance"));

    // replacing the source in place leaves the entry as it is: nothing to warn about
    const Json inPlace = p.ok("image.sheet_fix", {{"path", "assets/hero.png"}, {"out", "assets/hero.png"}});
    CHECK_FALSE(has_warning(inPlace, "has no provenance record"));

    put_sheet(p, "assets/ally.png", jittery_walk());
    Json manifest = p.manifest();
    manifest["assets"]["assets/ally.png"]["provenance"] =
        Json::object({{"origin", "original"}, {"author", "Ana"}, {"license", "CC0-1.0"}});
    write_all(p.file("assets.json"), manifest.dump(2));
    const Json known = p.ok("image.sheet_fix", {{"path", "assets/ally.png"}});
    CHECK_FALSE(has_warning(known, "has no provenance record"));
    const Json copy = p.manifest()["assets"]["assets/ally_fixed.png"]["provenance"];
    CHECK(copy["author"] == "Ana");
    CHECK(copy["notes"].get<std::string>().find("Fixed from assets/ally.png") != std::string::npos);
}
