// video_check: what is wrong with a recording, found from its frames and its sound. The frames come from synthetic AVIs written
// with AviWriter (a black second, a frozen second, text that cannot be read, text at the edge, a loud and a silent stretch, and a
// clean video that must report nothing) and from frame callbacks for the cases that need no file.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <filesystem>
#include <functional>
#include <string>
#include <vector>

#include "fa/core/avi.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/image_tools.h"
#include "fa/render/fonts.h"
#include "test_helpers.h"
#include "video_check.h"

using namespace fa;
using namespace fa::video_check;

namespace {

constexpr int kW = 640, kH = 360;
constexpr double kFps = 10.0;
constexpr int kRate = 16000;

Image flat(int w, int h, std::uint8_t r, std::uint8_t g, std::uint8_t b) {
    Image img;
    img.width = w;
    img.height = h;
    img.rgba.assign(std::size_t(w) * std::size_t(h) * 4, 255);
    for (std::size_t i = 0; i < std::size_t(w) * std::size_t(h); ++i) {
        img.rgba[i * 4] = r;
        img.rgba[i * 4 + 1] = g;
        img.rgba[i * 4 + 2] = b;
    }
    return img;
}

void fill_rect(Image& im, int x0, int y0, int w, int h, std::uint8_t r, std::uint8_t g, std::uint8_t b) {
    for (int y = std::max(0, y0); y < std::min(im.height, y0 + h); ++y)
        for (int x = std::max(0, x0); x < std::min(im.width, x0 + w); ++x) {
            std::uint8_t* p = &im.rgba[(std::size_t(y) * std::size_t(im.width) + std::size_t(x)) * 4];
            p[0] = r;
            p[1] = g;
            p[2] = b;
        }
}

// The text with its top left ink corner at (x, y) (x may be negative: the text then starts outside the picture).
void draw_text(Image& im, const std::string& text, int x, int y, float size, std::uint8_t r, std::uint8_t g,
               std::uint8_t b) {
    auto bitmap = rasterize_text(text, "", size);
    REQUIRE(bitmap.ok());
    for (int by = 0; by < bitmap->height; ++by)
        for (int bx = 0; bx < bitmap->width; ++bx) {
            const int px = x + bx, py = y + by;
            if (px < 0 || py < 0 || px >= im.width || py >= im.height) continue;
            const int a = bitmap->coverage[std::size_t(by) * std::size_t(bitmap->width) + std::size_t(bx)];
            std::uint8_t* p = &im.rgba[(std::size_t(py) * std::size_t(im.width) + std::size_t(px)) * 4];
            p[0] = std::uint8_t((p[0] * (255 - a) + r * a) / 255);
            p[1] = std::uint8_t((p[1] * (255 - a) + g * a) / 255);
            p[2] = std::uint8_t((p[2] * (255 - a) + b * a) / 255);
        }
}

int text_width(const std::string& text, float size) {
    auto bitmap = rasterize_text(text, "", size);
    REQUIRE(bitmap.ok());
    return bitmap->width;
}

// A scene that always moves: a blue backing with a square that travels along the bottom.
Image moving(int i, std::uint8_t br = 60, std::uint8_t bg = 90, std::uint8_t bb = 130) {
    Image im = flat(kW, kH, br, bg, bb);
    const bool pale =
        int(br) + int(bg) + int(bb) > 450;  // a dark square on a pale backing, a bright one on a dark backing
    if (pale)
        fill_rect(im, 20 + (i * 11) % 500, 280, 60, 60, 30, 30, 40);
    else
        fill_rect(im, 20 + (i * 11) % 500, 280, 60, 60, 240, 200, 60);
    return im;
}

using FrameFn = std::function<Image(int)>;
using SampleFn = std::function<double(double)>;  // seconds -> amplitude -1..1 (both channels)

// Writes `frames` frames and, when `sound` is given, as many seconds of stereo 16-bit sound; returns the file.
std::string make_avi(const testing::TempDir& tmp, const std::string& name, int frames, const FrameFn& frame,
                     const SampleFn& sound = {}) {
    const std::string path = tmp.sub(name);
    AviWriter w;
    REQUIRE(w.begin(path, kW, kH, kFps).ok());
    for (int i = 0; i < frames; ++i) REQUIRE(w.add_frame(encode_jpeg(frame(i), 92)).ok());
    std::vector<std::int16_t> pcm;
    const std::size_t n = std::size_t(std::llround(double(frames) / kFps * kRate));
    if (sound) {
        pcm.resize(n * 2);
        for (std::size_t k = 0; k < n; ++k) {
            const double v = std::clamp(sound(double(k) / kRate), -1.0, 1.0);
            const std::int16_t s = std::int16_t(std::lround(v * 32767.0));
            pcm[k * 2] = s;
            pcm[k * 2 + 1] = s;
        }
    }
    REQUIRE(w.finish(sound ? pcm.data() : nullptr, sound ? n : 0, kRate).ok());
    return path;
}

SampleFn tone(double amplitude) {
    return [amplitude](double t) { return amplitude * std::sin(2.0 * 3.14159265358979 * 1000.0 * t); };
}

const Finding* find_kind(const Report& r, const std::string& kind) {
    for (const Finding& f : r.findings)
        if (f.kind == kind) return &f;
    return nullptr;
}
int count_kind(const Report& r, const std::string& kind) {
    int n = 0;
    for (const Finding& f : r.findings) n += f.kind == kind ? 1 : 0;
    return n;
}
std::string kinds(const Report& r) {
    std::string s;
    for (const Finding& f : r.findings) s += (s.empty() ? "" : ", ") + f.kind;
    return s.empty() ? "(none)" : s;
}

// A frame source from a function, with no file.
FrameSource source_of(std::uint64_t count, double fps, std::function<Image(std::uint64_t)> fn) {
    FrameSource s;
    s.count = count;
    s.fps = fps;
    s.frame = [fn](std::uint64_t i) -> Result<Image> { return fn(i); };
    return s;
}

}  // namespace

TEST_CASE("video_check: a clean video with readable text and a fitting soundtrack reports nothing") {
    testing::TempDir tmp;
    const std::string path = make_avi(
        tmp, "clean.avi", 40,
        [](int i) {
            Image im = moving(i);
            fill_rect(im, 0, 130, kW, 80, 20, 20, 30);  // a dark plate across the middle
            draw_text(im, "Wishlist now on Steam", 120, 150, 38.0f, 255, 255, 255);
            return im;
        },
        tone(0.2));
    auto report = check_avi(path);
    REQUIRE(report.ok());
    INFO(report->to_json().dump(2));
    CHECK(kinds(*report) == "(none)");
    CHECK(report->frames == 40);
    CHECK(report->duration == doctest::Approx(4.0));
    CHECK(report->framesAnalysed == 40);
    REQUIRE(report->integratedLufs.has_value());
    CHECK(*report->integratedLufs == doctest::Approx(-14.0).epsilon(0.2));
}

TEST_CASE("video_check: a black second is found with its time, and a fade the author listed is not") {
    testing::TempDir tmp;
    const std::string path =
        make_avi(tmp, "black.avi", 60, [](int i) { return i >= 20 && i < 30 ? flat(kW, kH, 0, 0, 0) : moving(i); });
    auto report = check_avi(path);
    REQUIRE(report.ok());
    INFO(report->to_json().dump(2));
    REQUIRE(report->findings.size() == 1);
    const Finding& f = report->findings[0];
    CHECK(f.kind == "black");
    CHECK(f.t0 == doctest::Approx(2.0).epsilon(0.001));
    CHECK(f.t1 == doctest::Approx(3.0).epsilon(0.001));
    CHECK(f.value == doctest::Approx(1.0).epsilon(0.001));
    CHECK(f.limit == doctest::Approx(0.5));
    CHECK(f.frameIndex >= 20);
    CHECK(f.frameIndex < 30);
    CHECK(f.fix.find("intended") != std::string::npos);

    Options o;
    o.intended = {{1.9, 3.1}};
    auto listed = check_avi(path, o);
    REQUIRE(listed.ok());
    CHECK(listed->findings.empty());

    Options half;  // a cut of the black stretch: only the part outside the listed range is reported
    half.intended = {{2.0, 2.4}};
    auto part = check_avi(path, half);
    REQUIRE(part.ok());
    REQUIRE(part->findings.size() == 1);
    CHECK(part->findings[0].t0 == doctest::Approx(2.4).epsilon(0.001));
    CHECK(part->findings[0].value == doctest::Approx(0.6).epsilon(0.01));
}

TEST_CASE("video_check: a frozen second is found, and the black of a fade is not a freeze") {
    testing::TempDir tmp;
    const std::string path = make_avi(tmp, "frozen.avi", 60, [](int i) { return moving(i >= 20 && i < 38 ? 20 : i); });
    auto report = check_avi(path);
    REQUIRE(report.ok());
    INFO(report->to_json().dump(2));
    REQUIRE(report->findings.size() == 1);
    const Finding& f = report->findings[0];
    CHECK(f.kind == "frozen");
    CHECK(f.t0 == doctest::Approx(2.0).epsilon(0.001));
    CHECK(f.t1 == doctest::Approx(3.8).epsilon(0.001));
    CHECK(f.value == doctest::Approx(1.8).epsilon(0.001));

    // A still picture shorter than the limit is a pause, not a freeze.
    const std::string shortHold =
        make_avi(tmp, "hold.avi", 60, [](int i) { return moving(i >= 20 && i < 25 ? 20 : i); });
    auto held = check_avi(shortHold);
    REQUIRE(held.ok());
    CHECK(held->findings.empty());
}

TEST_CASE("video_check: white text on near-white is found as low contrast, with its rectangle") {
    testing::TempDir tmp;
    const int tw = text_width("Wishlist now on Steam", 40.0f);
    REQUIRE(tw < kW - 40);
    const int tx = (kW - tw) / 2;
    const std::string path = make_avi(tmp, "pale.avi", 40, [tx](int i) {
        Image im = moving(i, 225, 225, 225);
        draw_text(im, "Wishlist now on Steam", tx, 140, 40.0f, 255, 255, 255);
        return im;
    });
    auto report = check_avi(path);
    REQUIRE(report.ok());
    INFO(report->to_json().dump(2));
    REQUIRE(count_kind(*report, "low_contrast") == 1);
    const Finding& f = *find_kind(*report, "low_contrast");
    REQUIRE(f.rect.has_value());
    CHECK(f.rect->x >= tx - 10);
    CHECK(f.rect->x <= tx + 10);
    CHECK(f.rect->y >= 120);
    CHECK(f.rect->y <= 160);
    CHECK(f.rect->w >= tw / 2);
    CHECK(f.value < 3.0);
    CHECK(f.value > 1.0);
    CHECK(f.limit == doctest::Approx(3.0));  // large text: 3:1
    CHECK(f.message.find("contrast") != std::string::npos);
    CHECK(f.fix.find("plate") != std::string::npos);
    // seen in many of the pictures searched and merged into one finding that spans the video
    CHECK(f.t1 > f.t0);
}

TEST_CASE("video_check: text that runs off the frame edge is found as cut off") {
    testing::TempDir tmp;
    const std::string path = make_avi(tmp, "edge.avi", 40, [](int i) {
        Image im = moving(i, 235, 235, 235);
        draw_text(im, "Wishlist now on Steam", 0, 140, 40.0f, 20, 20, 30);
        return im;
    });
    auto report = check_avi(path);
    REQUIRE(report.ok());
    INFO(report->to_json().dump(2));
    REQUIRE(count_kind(*report, "text_cut_off") == 1);
    const Finding& f = *find_kind(*report, "text_cut_off");
    REQUIRE(f.rect.has_value());
    CHECK(f.rect->x == 0);
    CHECK(f.fix.find("title-safe") != std::string::npos);
    CHECK(count_kind(*report, "low_contrast") == 0);
}

TEST_CASE("video_check: a loud stretch clips and a loud soundtrack is above its target") {
    testing::TempDir tmp;
    // 0.2 everywhere, but from 1.0 s to 2.0 s the tone is driven past full scale and flattened.
    const std::string clipped = make_avi(
        tmp, "clip.avi", 40, [](int i) { return moving(i); },
        [](double t) {
            const double a = t >= 1.0 && t < 2.0 ? 1.8 : 0.2;
            return a * std::sin(2.0 * 3.14159265358979 * 1000.0 * t);
        });
    auto report = check_avi(clipped);
    REQUIRE(report.ok());
    INFO(report->to_json().dump(2));
    REQUIRE(count_kind(*report, "clipping") == 1);
    const Finding& c = *find_kind(*report, "clipping");
    CHECK(c.t0 >= 1.0);
    CHECK(c.t0 < 1.1);
    CHECK(c.t1 > 1.9);
    CHECK(c.t1 <= 2.0 + 1e-6);
    CHECK(c.frame < 0);  // a finding of the sound has no picture
    CHECK(c.value > 100);

    const std::string loud = make_avi(tmp, "loud.avi", 40, [](int i) { return moving(i); }, tone(0.7));
    auto loudReport = check_avi(loud);
    REQUIRE(loudReport.ok());
    INFO(loudReport->to_json().dump(2));
    const Finding* h = find_kind(*loudReport, "loudness_high");
    REQUIRE(h != nullptr);
    CHECK(h->value > -6.0);
    CHECK(h->value < -1.0);
    CHECK(h->limit == doctest::Approx(-12.0));
    CHECK(h->fix.find("dB") != std::string::npos);
    CHECK(count_kind(*loudReport, "clipping") == 0);

    // The same soundtrack is fine for no store but the loud one: broadcast wants -23 and finds it louder still.
    Options b;
    b.store = "broadcast";
    auto broadcast = check_avi(loud, b);
    REQUIRE(broadcast.ok());
    const Finding* bh = find_kind(*broadcast, "loudness_high");
    REQUIRE(bh != nullptr);
    CHECK(bh->limit == doctest::Approx(-21.0));
}

TEST_CASE("video_check: a silent stretch inside the soundtrack is found, a silent soundtrack is one finding") {
    testing::TempDir tmp;
    const std::string path = make_avi(
        tmp, "gap.avi", 40, [](int i) { return moving(i); },
        [](double t) { return t >= 1.0 && t < 3.0 ? 0.0 : 0.2 * std::sin(2.0 * 3.14159265358979 * 1000.0 * t); });
    auto report = check_avi(path);
    REQUIRE(report.ok());
    INFO(report->to_json().dump(2));
    REQUIRE(count_kind(*report, "silence") == 1);
    const Finding& f = *find_kind(*report, "silence");
    CHECK(f.t0 == doctest::Approx(1.0).epsilon(0.05));
    CHECK(f.t1 == doctest::Approx(3.0).epsilon(0.05));
    CHECK(f.value > 1.5);
    CHECK(f.limit == doctest::Approx(1.5));
    CHECK(count_kind(*report, "loudness_low") == 0);

    Options o;
    o.intended = {{0.9, 3.1}};
    auto listed = check_avi(path, o);
    REQUIRE(listed.ok());
    CHECK(count_kind(*listed, "silence") == 0);

    Options off;
    off.checkAudio = false;
    auto noAudio = check_avi(path, off);
    REQUIRE(noAudio.ok());
    CHECK(noAudio->findings.empty());
    CHECK_FALSE(noAudio->integratedLufs.has_value());

    const std::string dead = make_avi(tmp, "dead.avi", 40, [](int i) { return moving(i); }, [](double) { return 0.0; });
    auto deadReport = check_avi(dead);
    REQUIRE(deadReport.ok());
    REQUIRE(deadReport->findings.size() == 1);
    CHECK(deadReport->findings[0].kind == "silence");
    CHECK(deadReport->findings[0].t1 == doctest::Approx(4.0).epsilon(0.01));
}

TEST_CASE("video_check: known rectangles are judged without detecting anything") {
    // A still picture with a pale caption; the rectangles come from the caller (a timeline's cards).
    FrameSource src = source_of(40, 10.0, [](std::uint64_t i) {
        Image im = flat(kW, kH, 230, 230, 230);
        fill_rect(im, 600 + int(i % 3), 30, 20, 20, 0, 0, 0);  // something that moves a little
        draw_text(im, "Coming soon", 100, 100, 40.0f, 244, 244, 244);
        return im;
    });
    Options o;
    o.textFrames = 0;  // no detection: only the known rectangles are checked
    o.known.push_back({0.0, 4.0, 0.14, 0.24, 0.35, 0.18, "text", "title card"});
    auto report = check(src, o);
    REQUIRE(report.ok());
    INFO(report->to_json().dump(2));
    const Finding* f = find_kind(*report, "low_contrast");
    REQUIRE(f != nullptr);
    CHECK(f->message.find("title card") != std::string::npos);
    CHECK(f->t0 == doctest::Approx(0.0));
    CHECK(f->t1 == doctest::Approx(4.0));
    REQUIRE(f->rect.has_value());
    CHECK(f->rect->x == 90);
    CHECK(f->rect->w == 224);
    CHECK(f->value < 1.5);
    CHECK(f->limit == doctest::Approx(3.0));
}

TEST_CASE("video_check: known text too small at the store's view height, outside the safe area, and past the frame") {
    FrameSource src = source_of(20, 10.0, [](std::uint64_t i) {
        Image im = flat(kW, kH, 30, 30, 40);
        fill_rect(im, 100 + int(i), 300, 10, 10, 200, 200, 200);
        return im;
    });
    Options o;
    o.store = "steam";  // viewed 360 px high: a 360 px frame shows its text at its own size
    o.textFrames = 0;
    o.known.push_back({0.0, 2.0, 0.2, 0.4, 0.3, 0.02, "text", "tiny line"});            // 7 px high
    o.known.push_back({0.0, 2.0, 0.01, 0.1, 0.2, 0.08, "text", "near the left edge"});  // x = 6 px of 640: 1 % < 5 %
    o.known.push_back({0.0, 2.0, 0.9, 0.5, 0.2, 0.1, "text", "off the right"});         // reaches 1.1
    o.known.push_back({0.0, 2.0, 0.5, 0.9, 0.2, 0.08, "ui", "health bar"});  // bottom 0.98: inside 5 % action? no
    auto report = check(src, o);
    REQUIRE(report.ok());
    INFO(report->to_json().dump(2));
    const Finding* small = find_kind(*report, "text_too_small");
    REQUIRE(small != nullptr);
    CHECK(small->message.find("tiny line") != std::string::npos);
    CHECK(small->value < 12.0);
    CHECK(small->limit == doctest::Approx(12.0));
    const Finding* title = find_kind(*report, "outside_title_safe");
    REQUIRE(title != nullptr);
    CHECK(title->message.find("left") != std::string::npos);
    const Finding* cut = find_kind(*report, "text_cut_off");
    REQUIRE(cut != nullptr);
    CHECK(cut->message.find("off the right") != std::string::npos);
    const Finding* action = find_kind(*report, "outside_action_safe");
    REQUIRE(action != nullptr);
    CHECK(action->message.find("health bar") != std::string::npos);
    CHECK(action->message.find("bottom") != std::string::npos);
    CHECK(action->limit == doctest::Approx(0.05));
}

TEST_CASE("video_check: options that contradict the source are errors that teach") {
    FrameSource src = source_of(10, 10.0, [](std::uint64_t) { return flat(64, 36, 50, 50, 50); });
    Options o;
    o.store = "yutube";
    auto bad = check(src, o);
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("yutube") != std::string::npos);
    CHECK(bad.error().hint.find("youtube") != std::string::npos);

    Options frames;
    frames.maxFrames = 0;
    CHECK_FALSE(check(src, frames).ok());

    Options known;
    known.known.push_back({0, 1, 0.1, 0.1, 0, 0.1, "text", ""});
    auto zero = check(src, known);
    REQUIRE_FALSE(zero.ok());
    CHECK(zero.error().message.find("/known/0") != std::string::npos);

    FrameSource none;
    none.fps = 10;
    CHECK_FALSE(check(none).ok());
    FrameSource noFps = source_of(3, 0, [](std::uint64_t) { return flat(8, 8, 0, 0, 0); });
    CHECK_FALSE(check(noFps).ok());

    CHECK(find_store_target("youtube") != nullptr);
    CHECK(find_store_target("nope") == nullptr);
    for (const StoreTarget& s : store_targets()) {
        CHECK_FALSE(s.basis.empty());
        CHECK(s.titleSafe.left >= s.actionSafe.left);
    }
    CHECK(find_store_target("broadcast")->published);
    CHECK_FALSE(find_store_target("youtube")->published);
    CHECK(find_store_target("tiktok")->portrait);
}

TEST_CASE("video_check: the work is bounded by counts, a long recording is sampled and says so") {
    int reads = 0;
    FrameSource src = source_of(100, 10.0, [&reads](std::uint64_t i) {
        ++reads;
        return moving(int(i));
    });
    Options o;
    o.maxFrames = 10;
    o.textFrames = 2;
    auto report = check(src, o);
    REQUIRE(report.ok());
    CHECK(report->sampleStep == 10);
    CHECK(report->framesAnalysed == 10);
    CHECK(reads <= 14);
    bool noted = false;
    for (const std::string& n : report->notes) noted = noted || n.find("maxFrames") != std::string::npos;
    CHECK(noted);

    // At most maxPerKind findings of a kind are listed, and the report says how many more there were.
    FrameSource still = source_of(40, 10.0, [](std::uint64_t i) {
        Image im = flat(kW, kH, 30, 30, 40);
        fill_rect(im, int(i % 5) * 4, 300, 10, 10, 200, 200, 200);
        return im;
    });
    Options many;
    many.textFrames = 0;
    many.maxPerKind = 3;
    for (int k = 0; k < 8; ++k)
        many.known.push_back(
            {double(k) * 0.4, double(k) * 0.4 + 0.3, 0.3, 0.4, 0.3, 0.08, "text", "line " + std::to_string(k)});
    for (KnownRect& kr : many.known) kr.y = 0.4;
    // every known rect is dark on dark: low contrast, 8 findings
    auto capped = check(still, many);
    REQUIRE(capped.ok());
    INFO(capped->to_json().dump(2));
    CHECK(count_kind(*capped, "low_contrast") == 3);
    bool listed = false;
    for (const std::string& n : capped->notes) listed = listed || n.find("'low_contrast'") != std::string::npos;
    CHECK(listed);

    // A picture that cannot be read is a note, not an error.
    FrameSource broken;
    broken.count = 20;
    broken.fps = 10;
    broken.frame = [](std::uint64_t i) -> Result<Image> {
        if (i % 2) return make_error("the frame is damaged");
        return moving(int(i));
    };
    auto partial = check(broken);
    REQUIRE(partial.ok());
    CHECK(partial->framesAnalysed == 10);
    CHECK_FALSE(partial->notes.empty());
}

TEST_CASE("video_check: a finding's picture is written with its rectangle drawn") {
    testing::TempDir tmp;
    FrameSource src = source_of(20, 10.0, [](std::uint64_t i) {
        Image im = flat(kW, kH, 230, 230, 230);
        fill_rect(im, 600 + int(i % 3), 30, 20, 20, 0, 0, 0);
        return im;
    });
    Options o;
    o.textFrames = 0;
    o.known.push_back({0.0, 2.0, 0.25, 0.25, 0.3, 0.1, "text", "caption"});
    auto report = check(src, o);
    REQUIRE(report.ok());
    const Finding* f = find_kind(*report, "low_contrast");
    REQUIRE(f != nullptr);
    REQUIRE(f->rect.has_value());

    auto path = write_finding_frame(src, *f, 3, tmp.path / std::filesystem::path(u8"carpeta á"));
    REQUIRE(path.ok());
    CHECK(path->find("03_low_contrast_") != std::string::npos);
    auto bytes = fs::read_bytes(*path);
    REQUIRE(bytes.ok());
    auto png = decode_image(bytes->data(), bytes->size());
    REQUIRE(png.ok());
    CHECK(png->width == kW);
    const int y = f->rect->y + f->rect->h / 2;
    const std::uint8_t* p = &png->rgba[(std::size_t(y) * std::size_t(png->width) + std::size_t(f->rect->x - 2)) * 4];
    CHECK(p[0] == 255);
    CHECK(p[1] < 80);  // the red frame
    const std::uint8_t* inside =
        &png->rgba[(std::size_t(y) * std::size_t(png->width) + std::size_t(f->rect->x + 5)) * 4];
    CHECK(inside[0] == 230);  // the picture itself is untouched inside it

    // A finding of the sound has no picture.
    Finding sound;
    sound.kind = "silence";
    auto none = write_finding_frame(src, sound, 1, tmp.path);
    CHECK_FALSE(none.ok());
}

TEST_CASE("video_check: the findings serialise to JSON with the documented fields") {
    FrameSource src = source_of(20, 10.0, [](std::uint64_t) { return flat(kW, kH, 0, 0, 0); });
    auto report = check(src);
    REQUIRE(report.ok());
    REQUIRE(report->findings.size() == 1);
    const Json j = report->to_json();
    CHECK(j["store"].get<std::string>() == "youtube");
    const Json& f = j["findings"][0];
    for (const char* key : {"kind", "t0", "t1", "frame", "value", "limit", "message", "fix"}) CHECK(f.contains(key));
    CHECK_FALSE(f.contains("rect"));
    CHECK(f["kind"].get<std::string>() == "black");
    CHECK(f["t0"].get<double>() == doctest::Approx(0.0));
    CHECK(f["t1"].get<double>() == doctest::Approx(2.0));
}

TEST_CASE("video_check: a soundtrack is read only as far as asked, 0 reads all of it, and the result is the same") {
    testing::TempDir tmp;
    const std::string path = make_avi(tmp, "six.avi", 60, [](int i) { return moving(i); }, tone(0.2));  // 6 s of sound
    auto avi = AviReader::open(path);
    REQUIRE(avi.ok());
    auto one = source_from_avi(*avi, 1.0);
    REQUIRE(one.ok());
    REQUIRE(one->audio.has_value());
    CHECK(one->audio->frames() == std::uint64_t(kRate));
    auto all = source_from_avi(*avi, 0.0);
    REQUIRE(all.ok());
    REQUIRE(all->audio.has_value());
    CHECK(all->audio->frames() == std::uint64_t(kRate) * 6);
    auto none = source_from_avi(*avi, -1.0);
    REQUIRE(none.ok());
    CHECK_FALSE(none->audio.has_value());
    // A tenth of a second, less than one chunk of the file: still exactly that many samples.
    auto tiny = source_from_avi(*avi, 0.1);
    REQUIRE(tiny.ok());
    REQUIRE(tiny->audio.has_value());
    CHECK(tiny->audio->frames() == std::uint64_t(kRate / 10));
    // The default Options check the first 300 s; 0 checks all of it.
    CHECK(Options{}.maxAudioSeconds == doctest::Approx(300.0));
}

TEST_CASE(
    "video_check: a known rectangle that is not finite or is far outside the frame is an error with its JSON pointer") {
    FrameSource src = source_of(10, 10.0, [](std::uint64_t) { return flat(64, 36, 50, 50, 50); });
    const double nan = std::nan("");
    const double huge = 1e300;
    struct Case {
        KnownRect rect;
        const char* pointer;
    };
    const Case cases[] = {
        {{0, 1, nan, 0.1, 0.5, 0.1, "text", ""}, "/known/0"},    {{0, 1, 0.1, huge, 0.5, 0.1, "text", ""}, "/known/0"},
        {{0, 1, 0.1, 0.1, 0.5, 1e9, "text", ""}, "/known/0"},    {{nan, 1, 0.1, 0.1, 0.5, 0.1, "text", ""}, "/known/0"},
        {{0, huge, 0.1, 0.1, 0.5, 0.1, "text", ""}, "/known/0"},
    };
    for (const Case& c : cases) {
        Options o;
        o.known.push_back({0, 1, 0.1, 0.1, 0.5, 0.1, "text", "fine"});
        o.known.push_back(c.rect);
        auto r = check(src, o);
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find("/known/1") != std::string::npos);
        CHECK_FALSE(r.error().hint.empty());
    }
    Options many;
    for (std::size_t k = 0; k <= kMaxKnownRects; ++k) many.known.push_back({0, 1, 0.1, 0.1, 0.5, 0.1, "text", ""});
    CHECK_FALSE(check(src, many).ok());
}

TEST_CASE(
    "video_check: textFrames, maxFrames and maxAudioSeconds outside their ranges are errors that name the limit") {
    FrameSource src = source_of(10, 10.0, [](std::uint64_t) { return flat(64, 36, 50, 50, 50); });
    Options text;
    text.textFrames = kMaxTextFrames + 1;
    auto t = check(src, text);
    REQUIRE_FALSE(t.ok());
    CHECK(t.error().message.find(std::to_string(kMaxTextFrames)) != std::string::npos);
    Options frames;
    frames.maxFrames = kMaxFramesLimit + 1;
    auto f = check(src, frames);
    REQUIRE_FALSE(f.ok());
    CHECK(f.error().message.find(std::to_string(kMaxFramesLimit)) != std::string::npos);
    Options audio;
    audio.maxAudioSeconds = -1;
    CHECK_FALSE(check(src, audio).ok());
    audio.maxAudioSeconds = std::nan("");
    CHECK_FALSE(check(src, audio).ok());
    Options ok;
    ok.textFrames = kMaxTextFrames;
    ok.maxFrames = kMaxFramesLimit;
    CHECK(check(src, ok).ok());
}
